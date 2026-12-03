# Bird's-eye view

```
Client                         Server                              Storage
──────                         ──────                              ───────
1. pick image
   createReceiptUpload ───────► validate, create draft ───────────► Mongo: receiptDrafts (insert)
                      ◄─────── presigned URL
2. PUT image directly ─────────────────────────────────────────────► S3: temp/receipts/...
3. run OCR on device
   extractReceipt(rawText) ───► lock draft ──────────────────────► Mongo: draft → "extracting"
                                verify + copy image ─────────────► S3: receipt-originals/...
                                call OpenAI
                                save result ─────────────────────► Mongo: draft → "ready", users counter +1
                      ◄─────── review data (values + warnings)
4. user reviews/edits
   previewReceipt (optional) ─► merge in memory ── no writes
5. createReceipt ─────────────► validate, diff
                                save ────────────────────────────► Mongo: receipts (insert),
                                                                    transactions (insert),
                                                                    receiptDrafts (delete)
                                try auto-match ──────────────────► Mongo: transactions (update/delete)
                      ◄─────── saved receipt
6. later: updateReceipt, confirmReceiptMatch, bank sync
```

The OCR step is my inference from the code. The server only receives `rawText`, so something on the client must produce it.

# When DB writes happen, and what is written

**1. `createReceiptUpload` → one insert into the drafts collection**

- `_id`, `userId`, `idempotencyKey`
- `temporaryImageKey` (`temp/receipts/{userId}/{id}.jpg`)
- `originalFilename`, `contentType`, `sizeBytes`
- `status` is presumably defaulted to `awaiting_upload` by the draft schema, which I haven't seen.

If the same `idempotencyKey` is sent again, it returns the existing draft and writes nothing.

**2. `extractReceipt` → three writes, in two stages**

_Stage A (before the slow work), the lock:_

- Draft: `status: "extracting"`, `extractionToken` (random), `extractionStartedAt`. This is a conditional update, so only one request can win.

_Between the stages (no DB writes):_ the server verifies the image in S3, copies it to the permanent key `receipt-originals/{userId}/{draftId}/{sha256}.jpg`, and calls OpenAI.

_Stage B (one transaction, `completeExtraction`):_

- Draft: `status: "ready"`, `imageKey`, `imageSha256`, `uploadedAt`, `rawOcrText`, `modelOutput` (raw LLM JSON), `model`, `extractionSchemaVersion`, `extractedAt`, `originalValues` (the mapped receipt fields and items), `warnings`, and `extractionToken: null`.
- User document: `receiptExtractionCount` incremented.

_On failure:_ the draft is set to `status: "failed"` with a null token, so the client can retry.

**3. `getReceiptReview` and `previewReceipt` → no writes**

They only read the draft and generate a presigned image URL. Preview merges the user's edits in memory.

**4. `createReceipt` → the main write, in one transaction (`saveReceipt`)**

- **Receipts (insert):** a copy of the evidence from the draft (`imageKey`, `imageSha256`, `rawOcrText`, `modelOutput`, `originalValues`, and so on), plus `values` (the user-confirmed version), `edited`, `editHistory` (revision 1 if edits were made), and `sourceDraftId`.
- **Transactions (insert):** a unified entry for the receipt with `merchantName`, `amount` (the total), `currency`, `transactionDate`, `edited`, and a source pointing to the receipt (type MANUAL).
- **Drafts (delete):** the draft is removed. `sourceDraftId` on the receipt lets a retry find it.

If you changed anything and `confirmEdits` is false, nothing is written. It returns `confirmationRequired: true`.

_Right after the save, in a separate transaction, `refreshReceipt` tries auto-matching. Its writes depend on the outcome:_

- **One HIGH-confidence bank match:** the receipt's own transaction entry is deleted, and the receipt is attached to the bank transaction, which gets a merged summary. Other pending receipts are then re-evaluated.
- **Otherwise:** the transaction's `matchingStatus` is set to `NEEDS_REVIEW` (some candidates) or `UNMATCHED` (none).

**5. After that**

- **`updateReceipt`:** updates `values` and `edited` on the receipt and pushes a revision onto `editHistory`. It also updates the receipt's transaction summary. It is blocked once matched or in review.
- **`confirmReceiptMatch`:** the user manually picks the bank transaction. It deletes the receipt's transaction entry and attaches the receipt to the bank one.
- **`refreshAfterBasiqSync`:** after new bank data arrives, it re-runs matching for all unmatched receipts.

# Where the data finally lives

|Thing|Location|
|---|---|
|Image|S3 `receipt-originals/...` (the temp copy is meant to be cleaned up by a lifecycle rule)|
|Receipt data (AI original + user's version + history)|`receipts` collection|
|The unified "transaction" the app lists|`transactions` collection|
|Draft|Exists only between steps 1 and 4, then deleted|

I can also draw the draft's status lifecycle if that would help.


# Draft status lifecycle

```
                  createReceiptUpload
                         │
                         ▼
               ┌──────────────────┐
               │  awaiting_upload │
               └────────┬─────────┘
                        │ extractReceipt (lock acquired)
                        ▼
   ┌──────────────►┌────────────┐◄───────────────┐
   │               │ extracting │                │
   │               └─────┬──────┴──┐             │
   │ extractReceipt      │         │             │ lease older than 2 min:
   │ (retry)             │ success │ any error   │ another request can take
   │                     ▼         ▼             │ over (new token)
   │              ┌─────────┐  ┌────────┐        │
   │              │  ready  │  │ failed │────────┘
   │              └────┬────┘  └───┬────┘   (this arrow is the takeover
   │                   │           │         loop on "extracting")
   │                   │           │
   └───────────────────┼───────────┘
                       │ createReceipt (saved)
                       ▼
                  draft deleted
          (receipt lives on, linked by sourceDraftId)
```

The takeover arrow above is hard to draw cleanly, so here is the same thing as a table.

|From|Trigger|To|Condition|
|---|---|---|---|
|(none)|`createReceiptUpload`|`awaiting_upload`|New idempotency key (status is presumably the schema default)|
|`awaiting_upload`|`extractReceipt`|`extracting`|Atomic update sets a new `extractionToken` and `extractionStartedAt`|
|`failed`|`extractReceipt` (retry)|`extracting`|Same atomic update|
|`extracting`|`extractReceipt`|`extracting`|Only if `extractionStartedAt` is more than 2 minutes old (stale lease), and it gets a new token|
|`extracting`|extraction succeeds|`ready`|Only if the token still matches|
|`extracting`|any error|`failed`|Only if the token still matches|
|`ready`|`extractReceipt` with the same `rawText`|`ready`|Returns the existing review, no change|
|`ready`|`extractReceipt` with different `rawText`|`ready`|Throws `draft_already_processed`|
|`ready`|`createReceipt`|deleted|Deleted inside the save transaction|

## Why the token matters

The token is what makes the lock safe. Suppose request A stalls for 3 minutes, request B takes over the stale lease and gets a new token, and then A wakes up and finishes:

- A's `completeExtraction` filters on its **old** token, so it matches nothing and throws a `ConflictException`.
- A's catch block also filters on the old token, so it can't overwrite B's state with `failed`.

So only the current lease holder can move the draft forward, and a slow or zombie request can't corrupt it.

## What the client sees at each status

- `awaiting_upload`: the image may or may not be uploaded yet. If `extractReceipt` runs before the upload finishes, the server returns `upload_incomplete`. The status then goes to `failed`, and the client can retry.
- `extracting`: other calls to `extractReceipt` get `extraction_in_progress`.
- `ready`: `getReceiptReview`, `previewReceipt` and `createReceipt` all work.
- `failed`: safe to retry `extractReceipt`.

`previewReceipt` and `createReceipt` both reject any status other than `ready` with `draft_not_ready`.

## Gaps

- **Abandoned drafts never get cleaned up.** A draft that is `ready` but never saved stays in Mongo forever. The code also has a comment saying the S3 `temp/` prefix needs a lifecycle rule. A TTL index or a cleanup job on drafts would close this.
- **Failed reasons aren't recorded.** `failed` doesn't say why, so debugging means checking logs. A `failureReason` field would help.