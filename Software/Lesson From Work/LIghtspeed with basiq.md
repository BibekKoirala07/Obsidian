You can't know for certain, because no shared ID exists. A Basiq transaction is a bank-statement line, and a Lightspeed payment is a sale record. Linking them is **reconciliation**, and it is almost always probabilistic matching plus a manual-confirm fallback.

## Why it's hard

- **Settlements are batched.** If the store uses a card processor (Tyro, Square, Stripe, Lightspeed Payments, etc.), the bank sees one deposit per day or batch, not one per sale.
- **Amounts are net.** The deposit is gross sales minus processor fees, minus refunds.
- **Timing differs.** Deposits usually arrive T+1 to T+3, and later over weekends and public holidays.
- **Cash and other tenders** never appear until someone banks them, and then as one lump deposit.
- **Bank descriptions** are messy and processor-specific.

So you are matching _expected settlement_ against _actual deposit_, not one sale against one transaction.

## Data model

Don't write Basiq data into the same table as Lightspeed payments. Keep three things separate:

```typescript
// 1. What Lightspeed said happened (you already have this)
PosPayment { integrationId, saleId, tenderType, amount, paidAt, ... }

// 2. What the bank said happened (raw Basiq, stored as-is, immutable)
BankTransaction {
  basiqTransactionId,   // unique index
  basiqAccountId,
  merchantId,           // YOUR business entity, not the user
  amount, direction,    // credit/debit
  postDate, description, status,
}

// 3. The link between them
ReconciliationMatch {
  bankTransactionId,
  posPaymentIds: [],    // many-to-one is normal
  expectedAmount, actualAmount, feeAmount,
  confidence, status,   // SUGGESTED | CONFIRMED | REJECTED
  matchedBy,            // AUTO | USER
}
```

The match table lets you re-run, correct and audit matching without touching raw data from either side.

## Prerequisite: tie both integrations to the same merchant

Right now the Lightspeed connection belongs to one user and Basiq was set up by another user on another platform. You need a shared **merchant/business ID** that both attach to. Also let the owner explicitly choose which bank account is the **settlement account** for that store. Never match against every account Basiq returns, or you'll create false matches and leak data between merchants.

## Matching algorithm

1. **Only use posted transactions.** Pending ones can change, so ignore them until they post.
2. **Build expected settlements** from Lightspeed. Group payments by merchant, by tender type (card/EFTPOS only, since cash is a separate flow) and by business day, and sum them.
3. **Candidates:** bank **credits** on the settlement account, posted within roughly T+0 to T+4 days after the sales day.
4. **Score each candidate:**
    - Amount: exact is best. Otherwise allow a tolerance for fees, e.g. 0.5–3% below the gross.
    - Date proximity.
    - Description contains the processor name or terminal/merchant ID.
    - Basiq enrichment (merchant/category), if present.
5. **Decide by threshold:**
    - High confidence: auto-confirm.
    - Medium confidence: `SUGGESTED`, and the user confirms in the UI.
    - Low confidence: unmatched.
6. **Handle many-to-one.** If a deposit equals the sum of several days (weekend batches), try combinations of consecutive days.
7. **Learn the pattern.** Once a store's matches are confirmed, remember its processor description string and typical fee rate. Later matches become far more reliable.

A sketch of the scoring step:

```typescript
function score(expected: Settlement, tx: BankTransaction): number {
  let s = 0;
  const diff = expected.gross - tx.amount;
  if (diff === 0) s += 50;
  else if (diff > 0 && diff / expected.gross <= 0.03) s += 35; // fee-adjusted
  else return 0;

  const days = businessDaysBetween(expected.date, tx.postDate);
  s += days <= 1 ? 25 : days <= 3 ? 15 : 0;

  if (matchesProcessorDescriptor(tx.description, expected.processor)) s += 25;
  return s;
}
```

## Practical points

- **Idempotency:** upsert Basiq transactions by `basiqTransactionId`, and never create a duplicate match for an already-confirmed one.
- **Refunds and chargebacks** show up as negative amounts or debits. Match them separately.
- **Unmatched is a valid state.** Show it in the UI, since it often reveals real problems like missing deposits.
- **Consent and privacy:** Basiq data is CDR/banking data. Restrict it to the owning merchant and don't expose raw descriptions more widely than necessary.
- **Run reconciliation as a background job** that triggers when either side syncs (new Lightspeed sales or new Basiq transactions), not inside a request.

The best next step is to find out what payment processor the stores use. If it's one with a settlement report API (Stripe, Square, Tyro), you can match against the **payout ID**, which is deterministic and far better than fuzzy matching. Lightspeed Payments or other processors may or may not expose this, so check what Lightspeed returns on each payment (processor reference, terminal ID, batch ID) before designing around amount and date matching alone.


Yes, `transactionDate` can be null in Basiq, so don't depend on it. Use `postDate` as the day anchor and treat `transactionDate` as a bonus. Lightspeed has `date` on both the sale and each payment. The schema doesn't promise they're always filled, so use the payment `date` and fall back to the sale `date`.

## What "matched" needs

Everything below must hold:

|Check|Basiq side|Lightspeed side|
|---|---|---|
|Merchant|`enrich.merchant.ABN` (or `website`) equals the ABN/domain on the merchant's Nimbus profile|the connected store|
|Location (extra)|`enrich.location.postalCode` equals the outlet's|outlet|
|Direction/status|`direction: debit`, `status: posted`|sale `state` is closed, payment `deleted_at` is null|
|Tender|card payment only|`payments[].type` is a card type|
|Amount|`amount`|`payments[].amount` + `surcharge.amount`|
|Date|`postDate` is 0 to 3 days after the payment `date`|payment `date`|
|Unique|exactly one candidate||
|Identity anchor|the customer's own account|`customer_id` matches the Nimbus user, **or** a receipt claim, **or** `card_last4` agrees|

The ABN has to be entered by the merchant in Nimbus, because Lightspeed doesn't reliably give it to you.

## What "needs review" means

The merchant and amount line up, but one thing is missing or ambiguous:

- Two or more payments with the same amount fit, with no anchor to tell them apart.
- There is no identity anchor at all (no `customer_id`, no receipt claim).
- `transactionDate` is null and `postDate` is several days after the sale, so the date is loose.
- The debit is off by a small amount, which could be a tip or surcharge.
- The merchant matched only by website or postcode, not by ABN.

The customer sees a candidate and confirms or rejects it.

## What "no match" means

No merchant was identified, or no card payment at that merchant fits the amount and date window.

## Dummy objects (best case)

Nimbus merchant profile:

```json
{ "merchantId": "m_001", "name": "Garfish Manly", "abn": "90065628864",
  "website": "garfish.com.au", "outletPostcode": "2095" }
```

Lightspeed sale (trimmed). A $100 sale, $40 cash and $60 card:

```json
{
  "id": "sale_9f1",
  "state": "closed",
  "receipt_number": "R-1042",
  "customer_id": "ls_cust_77",
  "date": "2026-12-01T12:30:00Z",
  "totals": { "price_incl_tax": 100.0 },
  "payments": [
    { "id": "pay_a", "type": { "name": "Cash" }, "amount": 40.0,
      "date": "2026-12-01T12:30:00Z", "deleted_at": null },
    { "id": "pay_b", "type": { "name": "Credit Card" }, "amount": 60.0,
      "surcharge": { "amount": 0 },
      "date": "2026-12-01T12:30:00Z", "deleted_at": null,
      "integrations": [{ "card_last4": "4242", "transaction_id": "tx_88" }] }
  ]
}
```

Nimbus user (customer), with the link to Lightspeed:

```json
{ "userId": "u_55", "email": "sam@example.com", "lightspeedCustomerLink": "ls_cust_77" }
```

Basiq debit (best case, enrichment present, `transactionDate` null):

```json
{
  "id": "bq_2082", "status": "posted", "direction": "debit", "class": "payment",
  "amount": "60.00", "currency": "AUD",
  "transactionDate": null,
  "postDate": "2026-12-02T00:00:00Z",
  "enrich": {
    "merchant": { "businessName": "Garfish Manly", "ABN": "90065628864",
                  "website": "http://garfish.com.au/garfish-manly/" },
    "location": { "postalCode": "2095" }
  }
}
```

Result:

```json
{
  "status": "MATCHED",
  "basiqTransactionId": "bq_2082",
  "lightspeedPaymentId": "pay_b",
  "lightspeedSaleId": "sale_9f1",
  "evidence": ["abn_equal", "postcode_equal", "amount_equal_60.00",
               "card_tender", "post_date_plus_1_day", "single_candidate",
               "customer_id_linked"],
  "customerSees": "You paid $60.00 of this $100.00 sale"
}
```

The same case, but it needs review. If the sale had no `customer_id`, and a second $60 card payment existed that day at the same store, you would get:

```json
{
  "status": "NEEDS_REVIEW",
  "basiqTransactionId": "bq_2082",
  "candidates": ["pay_b", "pay_c"],
  "evidence": ["abn_equal", "amount_equal_60.00", "card_tender", "post_date_plus_1_day"],
  "missing": ["identity_anchor", "unique_candidate"]
}
```

The customer picks the right one, for example by recognising the items or the time. Once they confirm, it becomes `MATCHED` with `matchedBy: USER`.

Here is the matching logic only, from one Basiq transaction to one Lightspeed payment.

## Step 1: Filter the Basiq transaction

Only try to match if all of these hold:

- `status` is `posted`
- `direction` is `debit`
- `enrich.merchant` exists (ABN or website)

Otherwise the result is **no match**.

## Step 2: Find the merchant

Compare `enrich.merchant.ABN` (or `website`) with the ABN/website stored for the merchant in Nimbus. If nothing matches, it's **no match**. If it matches, you now have that merchant's Lightspeed store.

## Step 3: Find candidate payments

From that store's Lightspeed sales, take every payment where:

- the sale `state` is closed and the payment `deleted_at` is null
- the payment type is card (not cash)
- `payments[].amount` (plus `surcharge.amount`, if present) equals the Basiq `amount`
- the payment `date` falls 0 to 3 days before Basiq `postDate`

Compare by **day**, because `postDate` has no time and `transactionDate` is often null. If `transactionDate` is present, use it to narrow the window.

## Step 4: Decide by candidate count

|Candidates|Result|
|---|---|
|0|**No match**|
|1|Go to step 5|
|2 or more|**Needs review** (the customer picks)|

## Step 5: Check the identity anchor

You have one candidate, but is it this customer's? Check in order:

1. The sale's `customer_id` is linked to this Nimbus user.
2. The customer claimed the receipt (`receipt_number` or QR).
3. `card_last4` equals the card the customer registered.

If any one holds, the result is **Matched**. If none holds, it's **Needs review**, because the merchant, amount and date fit but nothing proves the sale was theirs.

## Summary

```
Basiq debit
 → enrich ABN/website  = which store
 → amount + day window = which payment
 → customer_id / receipt / card_last4 = whose payment
```

- **Matched:** one candidate and an identity anchor.
- **Needs review:** candidate(s) fit, but no anchor or more than one candidate.
- **No match:** no merchant, or no payment fits.

Even in the best case, step 5 is what makes it trustworthy. Without it, a single candidate is still only a guess, so keep it at needs review.