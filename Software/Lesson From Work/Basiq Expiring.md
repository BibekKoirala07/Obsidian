The biggest gap is that you never handle consent expiry. Your enum defines `CONSENT_EXPIRED`, `CONSENT_WARNING` and `CONSENT_REMINDER`, but the `switch` in `handleWebhookEvent` ignores all three, so they fall through silently.

## When does Basiq consent expire?

Under Australia's CDR, consents expire at the latest 12 months after they are given or amended (7 years for certain business-consumer consents). Basiq's lifecycle events are:

- `consent.reminder` fires when a consent has been active for 90 days since its last update.
- `consent.warning` fires 7 days before expiry, and Basiq expects you to notify the user.
- `consent.expired` fires when the consent period lapses, and the expected action is to delete or de-identify the data Basiq and the partner hold for that user.

Basiq itself automatically deletes the accounts and transactions from its side when consent expires. Non-CDR connections may behave differently, so check Basiq's docs for your connection types.

## What's missing

**1. Expiry handling.** When consent expires today, `currentBasiqConnectionConsent` stays `true` forever, which breaks things in several ways:

- The user can't start `INITIAL_CONSENT` again, because `startLink` throws "consent already granted".
- Connections stay `CONNECTED` until some other webhook happens to resync them.
- The `EXPIRED` status exists in your enum, but nothing ever sets it from a date.
- No warning goes to the user before expiry, so they lose bank data without notice.

**2. Data deletion on revoke and expiry.** `handleConsentRevoked` has numbered TODO comments (record revocation, dedupe, apply retention/deletion policy) that were never implemented. It only flips the flag and reconciles connections. The transactions in `basiq-transactions` and the unified transactions stay in place, including `rawData` and `enrich`, which contain personal data. The CDR expectation is to delete or de-identify, so this is a compliance issue rather than a nice-to-have.

**3. Idempotency and concurrency.** `webhook-id` is the same on resends, but you never dedupe on it. The handler also runs `void handleWebhookEvent(...)` with no lock. `connection.created`, `consent.created` and `transactions.updated` often arrive together, so several syncs can run at once for the same user and race on `lastSyncedAt`. Basiq documents no retry schedule, so you also can't rely on webhooks alone.

**4. No safety net.** There's no cron job to catch missed webhooks. It should mark connections whose `consentExpiresAt` has passed as `EXPIRED`, and occasionally reconcile with Basiq.

**5. Smaller issues:**

- `syncTransactionsForUser` checks the connection status but not the user's consent flag.
- `user.deleted` and `account.updated` aren't handled.
- The consent logic is copy-pasted four times (`syncConnectionsForUser`, `handleConnectionCreated`, `handleConsentCreated`, `handleConsentRevoked`). Extract one private method.
- `getClientAccessToken` exists but `startLink` duplicates it inline.
- You use `console.*` in places instead of `this.logger`.
- Your incremental filter uses `transaction.postDate.gt(...)`. I believe pending transactions have no `postDate`, so after the first sync they may not be fetched until they post. Please verify this against Basiq's docs or sandbox. The same goes for pending transactions getting a new ID when they post, which could leave stale pending rows.
- The temporary `mockEnrich` fallback persists fake data into the database, so make sure it's off before production.

## What I'd do

1. **Store consent state on the user**, not just a boolean. For example, add `basiqConsentExpiresAt`, `basiqConsentStatus` (`ACTIVE | EXPIRED | REVOKED`) and `basiqConsentRevokedAt`. Your `connection.expiryDate` may not equal the consent expiry, so confirm which Basiq field is authoritative.
2. **Handle the missing events:**

```typescript
case BasiqWebhookEventType.CONSENT_WARNING:
case BasiqWebhookEventType.CONSENT_REMINDER:
  await this.notifyConsentExpiring(appUser); // push/email: "renew your bank connection"
  break;

case BasiqWebhookEventType.CONSENT_EXPIRED:
  await this.handleConsentEnded(appUser, "EXPIRED");
  break;

case BasiqWebhookEventType.CONSENT_REVOKED:
  await this.handleConsentEnded(appUser, "REVOKED");
  break;
```

3. **Write one `handleConsentEnded`.** It should:
    - set the consent flag to false and record the status
    - mark all connections `EXPIRED` or `DISCONNECTED`
    - delete or de-identify the user's Basiq transactions and the matching unified transactions
    - clear `basiqUserId` if you want to start fresh next time
4. **Dedupe on `webhook-id`.** Use a small collection with a TTL index, or at least a per-user in-process lock.
5. **Add a daily cron.** It should expire consents past `consentExpiresAt`, send warnings for those within 7 days (as a backup to the webhook), and run `syncConnectionsForUser` for active users.
6. **Fix the UX path.** If consent is expired or revoked, `startLink` should allow `INITIAL_CONSENT` again, and the GraphQL response should expose the expiry date so the app can show "expires in X days".

Do you want me to write the `handleConsentEnded` method and the cron job against your repositories? I'd need to see `UnifiedTransactionService` and your user schema to do the deletion step correctly.

### 1. Consent vs. Connection (Why `expiryDate` is empty in your log)

Basiq separates **Consent** (user permission to your app, up to 12 months under CDR) from **Connection** (the technical link to a specific bank):

- **Open Banking (**`**method: "open-banking"**`**):** Connections carry a CDR arrangement expiry, so `connection.expiryDate` is populated.
    
- **Web / Digital Data Capture (**`**method: "web"**` **— what Hooli Bank used in your log):** `connection.expiryDate` is intentionally returned as `""`. It stays active until the user revokes consent, changes their bank password/MFA, or the bank invalidates the session. (Note: the **User** **Consent** object itself still has an expiry date configured in your Basiq dashboard's Consent Policy.)

  
### 1. Consent vs. Connection (Why `expiryDate` is empty in your log)

Basiq separates **Consent** (user permission to your app, up to 12 months under CDR) from **Connection** (the technical link to a specific bank):

  

- **Open Banking (****`method: "open-banking"`****):** Connections carry a CDR arrangement expiry, so `connection.expiryDate` is populated.
    
- **Web / Digital Data Capture (****`method: "web"`** **— what Hooli Bank used in your log):** `connection.expiryDate` is intentionally returned as `""`. It stays active until the user revokes consent, changes their bank password/MFA, or the bank invalidates the session. (Note: the **User Consent** object itself still has an expiry date configured in your Basiq dashboard's Consent Policy.)
    

---

### 2. Gaps in Your Current Webhook & Link Flow

Looking at your `handleWebhookEvent` and `startLink`, there are three things to add so expiry doesn't leave users stuck:

  

1. **Handle** **`consent.expired`** **in** **`handleWebhookEvent`****:** Right now you handle `CONSENT_REVOKED`, but Basiq emits a separate `consent.expired` webhook when the consent window lapses (which also wipes/de-identifies data on Basiq's side). Route `consent.expired` to the same cleanup logic as `CONSENT_REVOKED` (setting `currentBasiqConnectionConsent: false` and marking local connections disconnected).
    
2. **Optional** **`consent.warning`** **/** **`consent.reminder`** **webhooks:** Basiq fires `consent.warning` 7 days before expiry. You can catch this to notify the user to extend their consent before access cuts off.
    
3. **Add an** **`EXTEND`** **(or** **`REAUTHORISE`****) action in** **`startLink`****:**
    
    - When consent is **nearing expiry** (still active), redirect the user to the Consent UI with `action=extend` so they can prolong access without re-linking every bank from scratch.
        
    - Once consent has **already expired**, `currentBasiqConnectionConsent` flips back to `false`, so your existing `INITIAL_CONSENT` (omitting `action`) naturally handles re-consenting.
        
    - If a single bank connection drops (`connection.invalidated`, e.g., expired MFA/password), `action=reauthorise` lets them re-authenticate that bank.
        

### 3. Quick Note on `extractAccountIds`

In your log, `accounts` came back `[]` because Basiq's `/connections` endpoint returns a `links.accounts` URL rather than an embedded `accounts` array—you'll populate account IDs when querying `/users/{id}/accounts` during `CONNECTION_ACTIVATED` / `syncAllForUser`.

  

**Sources**

1. [Basiq Connections Api - APIs](https://apis.apievangelist.com/store/basiq-connections-api/)
2. [Frequently asked questions - Basiq API](https://api.basiq.io/docs/frequently-asked-questions)
3. [Consent Management - Basiq API](https://api.basiq.io/docs/consent)
4. [Consent Events - Basiq API](https://api.basiq.io/docs/consent-events)
5. [Consent Actions - Basiq API](https://api.basiq.io/docs/consent-actions)
   
   
   Basiq gives you two ways to connect to a user's bank: **Open Banking (****`open-banking`****)** and **Digital Data Capture (****`web`****)**. Both return the exact same JSON format from Basiq's API, so your transaction/account sync code stays the same, but how they connect behind the scenes is completely different.

  

|**Feature**|**Open Banking (`method: "open-banking"`)**|**Digital Data Capture (`method: "web"`)**|
|---|---|---|
|**How it connects**|Official government-regulated CDR APIs using OAuth + One-Time Password (OTP).|Automated encrypted browser session (screen-scraping / direct connector) using the user's bank login.|
|**Credentials shared?**|**No.** User logs in directly on their bank's own portal/app and approves a token.|**Yes.** User types their internet banking username and password into Basiq's Consent UI.|
|**Regulatory requirement**|Strict — requires CDR accreditation or an approved Basiq CDR access model + security audit.|Lighter — available out-of-the-box in Basiq without full CDR accreditation.|
|**Reliability & Speed**|High — direct bank API, unaffected by bank website UI updates.|Moderate — can break temporarily when a bank changes its login page or adds new MFA prompts.|
|**Expiry behavior**|Has a strict `expiryDate` (up to 12 months) enforced by the bank under CDR rules.|`expiryDate` is empty (`""`) — stays active until revoked, password changes, or MFA expires.|
|**Bank coverage**|All major and mid-tier Australian banks (CDR mandate), fewer non-bank lenders/super funds.|Broader coverage across smaller credit unions, non-bank lenders, and NZ institutions.|

**When to use which:**

- **Use** **`web`** **(DDC)** during early development, sandbox testing, or for institutions that aren't live on CDR yet.
    
- **Use** **`open-banking`** for production Australian consumer banking once your CDR access model is approved—it is faster, more stable, and avoids asking users for their bank passwords.
  
  The 12-month maximum comes from **Australian federal Consumer Data Right (CDR) law**, which governs Open Banking—not a general Basiq platform restriction.

  

There are **two separate levels** of expiry in Basiq:

  

### 1. Basiq User-Level Consent (Your App's Consent Policy)

- **Where it lives:** Attached to the Basiq User (`GET /users/{id}/consents`), governed by the **Consent Policy** you configure in your Basiq Dashboard.
    
- **How it works:** When a user first goes through your Consent UI (`INITIAL_CONSENT`), they accept your app's Consent Policy (which sets the maximum sharing duration—up to 12 months—along with data scopes and retention rules).
    
- **Applies to both methods:** Even when a user connects via `web` (DDC), Basiq still creates a User Consent object under your Consent Policy. When that user-level consent expires or is revoked, Basiq triggers `consent.expired` / `consent.revoked` and deletes/de-identifies the user's data across the board.
    

### 2. Institution-Level Connection / CDR Arrangement (`connection.expiryDate`)

- **Where it lives:** On each individual bank connection (`GET /users/{id}/connections/{connectionId}`), which corresponds to a specific **Data Holder (bank) authorisation**.
    
- **Why it's institution-level in Open Banking:** Under CDR rules, each bank independently enforces its own authorisation window—capped at **12 months maximum** from the moment the user authorises that specific bank (or shorter if the user selects a shorter period on the bank's consent screen). If a user links CommBank in January and NAB in March, each bank connection has its own separate `expiryDate`.
    
- **Why** **`web`** **(DDC) leaves** **`connection.expiryDate`** **blank:** Non-CDR `web` connections don't create a regulated bank CDR arrangement, so the bank does not enforce a 12-month clock—the connection simply stays active until the user's session/MFA breaks or the user-level Consent Policy expires.
    

### Summary of the Hierarchy

- **CDR Law (12-month ceiling):** Mandates that Open Banking sharing cannot exceed 12 months without renewal.
    
- **Basiq Level (****`User Consent`****):** Covers the user's overall agreement with your app (governed by your Consent Policy).
    
- **Institution Level (****`Connection`****):** Tracks the individual bank's token/authorisation (`expiryDate` is populated for `open-banking`, empty for `web`).
    

**Sources**

1. [Open Banking in Australia: How CDR Data Sharing Works - acsiss](https://acsiss.com.au/open-banking-in-australia/)
2. [Consent Management - Basiq API](https://api.basiq.io/docs/consent)
   
   
   Your understanding is spot-on. There are two levels of expiry, and you can test both in the sandbox using `startBasiqLink`.

  

---

### 1. Is Extending Each Bank Connection Necessary?

Yes—for **CDR (****`open-banking`****)** banks, extending the Basiq-level consent alone does **not** extend the bank connection:

  

- **Basiq-level User Consent (****`action=extend`****):** Extends the user's permission for _your app_ to hold and process their data. If this expires (`consent.expired`), Basiq deletes/de-identifies all user data.
    
- **Bank-level Connection (****`action=reauthorise`****):** Extends the bank's OAuth/CDR token (`connection.expiryDate`). If a specific bank's `expiryDate` lapses while the Basiq consent is still active, that bank connection goes `invalid` and stops syncing new transactions until renewed—even though the user's other banks keep working.
    
- **For** **`web`** **(DDC) banks:** There is no bank-level `expiryDate`, so only the Basiq-level extension (`action=extend`) applies.
    

---

### 2. How to Get Both Expiry Dates in Your Backend

You already store `consentExpiresAt` per connection from `connection.expiryDate`. To get the **Basiq-level User Consent** expiry date, call Basiq's user consents endpoint inside `handleConsentCreated` (and `consent.updated`):

  

```http
GET https://au-api.basiq.io/users/{basiqUserId}/consents
Authorization: Bearer {SERVER_ACCESS_TOKEN}
basiq-version: 3.0
```

Look at the active consent item in `data[]`—it returns `expiryDate` (and `status`), which you can save on your `UserDocument` (e.g., `basiqConsentExpiresAt`).

  

**When to prompt the user:**

  

- **Basiq-level warning:** Listen for the `consent.warning` webhook (Basiq fires this 7 days before the user consent expires), or check `basiqConsentExpiresAt` on app open.
    
- **Bank-level warning:** Run a daily cron checking `BasiqConnection` records where `consentExpiresAt` is within 7–14 days, or listen for `connection.invalidated` when a bank token actually expires.
    

---

### 3. Updating `startBasiqLink` to Support Extension

Add two new enum values (`EXTEND` and `REAUTHORISE`) to `BasiqLinkAction` in your `startLink` method:

  

```ts
if (action === BasiqLinkAction.CONNECT) {
  consentUrl.searchParams.set("action", "connect");
} else if (action === BasiqLinkAction.MANAGE) {
  consentUrl.searchParams.set("action", "manage");
} else if (action === BasiqLinkAction.EXTEND) {
  // Extends Basiq-level user consent (no bank login needed)
  consentUrl.searchParams.set("action", "extend");
} else if (action === BasiqLinkAction.REAUTHORISE) {
  // Extends bank-level CDR connection (redirects to bank OTP)
  consentUrl.searchParams.set("action", "reauthorise");
  if (input.basiqConnectionId) {
    consentUrl.searchParams.set("connectionId", input.basiqConnectionId);
  }
}
```

_(Both_ _`EXTEND`_ _and_ _`REAUTHORISE`_ _require_ _`appUser.currentBasiqConnectionConsent === true`__, just like_ _`CONNECT`_ _and_ _`MANAGE`__.)_

  

---

### 4. How to Test This in the Sandbox

1. **Switch Hooli OB (****`AU00000`****) to Open Banking:** In your **Basiq Dashboard** -> **Customize UI** -> **Institutions**, set **Hooli OB (****`AU00000`****)** to **`open-banking`**.
    
2. **Shorten Consent Duration for Quick Testing (Optional):** In **Customize UI** -> **Consent** -> **Data**, you can inspect or adjust the consent duration (in days) so you can observe the expiry timestamps returned by the API.
    
3. **Create a Fresh Link (****`INITIAL_CONSENT`****):** Call `startBasiqLink` on a user without an existing `web` connection for `AU00000`, open the URL, approve the consent, and log into Hooli OB with Member Number **`374829`** and OTP **`227470`**.
    
    - Verify `GET /users/{id}/consents` returns the Basiq-level `expiryDate`.
        
    - Verify `GET /users/{id}/connections` returns `"method": "open-banking"` and a populated bank-level `expiryDate`.
        
4. **Test Basiq-Level Extension (****`EXTEND`****):** Call `startBasiqLink(input: { action: EXTEND })` and open the URL. You will see the Consent UI screen asking to extend sharing duration with your app—confirming it updates the `expiryDate` in `GET /users/{id}/consents`.
    
5. **Test Bank-Level Extension (****`REAUTHORISE`****):** Call `startBasiqLink(input: { action: REAUTHORISE, basiqConnectionId: "<connection-id>" })` and open the URL. Click **Renew** next to Hooli OB, enter **`374829`** / **`227470`** again, and confirm that `connection.expiryDate` updates to a new future date.
    
6. **Simulate Webhook Events:** Because you don't want to wait days for `consent.warning` or `consent.expired` to fire naturally in sandbox, use the **Webhooks -> Test / Send Event** feature in your Basiq Dashboard (or `POST` a mock payload matching your webhook signature/structure to your webhook endpoint) to verify your handler updates `currentBasiqConnectionConsent` and notifies the user properly.
    

**Sources**

1. [Consent Actions - Basiq API](https://api.basiq.io/docs/consent-actions)
2. [Consent Events - Basiq API](https://api.basiq.io/docs/consent-events)
   
   ### 1. What is `basiqConnectionId`?

It is Basiq's UUID for **one specific bank link** belonging to a user—the `connection.id` field you already save in your `BasiqConnection` collection.

  

- Example from your earlier log: `"bb53eb5e-6209-43a6-bba0-9b61ce3d299a"` (for Hooli Bank `AU00000`).
    
- If a user connects 3 banks, they have **1** `basiqUserId` and **3** distinct `basiqConnectionId` values.
    

---

### 2. Does adding it create errors in other flows?

**No.** Adding an optional `basiqConnectionId` field to `StartBasiqLinkInput` will not break `INITIAL_CONSENT`, `CONNECT`, `MANAGE`, or `EXTEND` because:

  

- In GraphQL, `nullable: true` with `@IsOptional()` makes it completely optional for existing mobile/frontend callers.
    
- In `startLink`, `connectionId` is only appended to `consentUrl` inside the `REAUTHORISE` branch—all other actions generate the exact same URL as before.
    

---

### 3. Can `connectionId` be omitted, and what should you do?

**Yes, it can be omitted.** How Basiq's Consent UI behaves depends on whether you include it:

  

|**Approach**|**URL Built**|**Consent UI Behavior**|**Best When**|
|---|---|---|---|
|**Omit** **`connectionId`**|`...?token=...&action=reauthorise`|Opens a list of all connections expiring within 7 days (under an **"Expiring soon"** section), and the user picks which bank to renew.|User taps a general "Renew expiring banks" banner or push notification.|
|**Pass** **`connectionId`**|`...?token=...&action=reauthorise&connectionId=...`|Jumps straight into the reauthorisation flow for that specific bank.|User taps **"Renew"** on a specific bank card in your `getConnectedBanks` list.|

**Recommendation:** Keep `basiqConnectionId` **optional** in `StartBasiqLinkInput`. That single mutation then covers both UX flows cleanly:

  

- From your **Connected Banks screen** (which returns each bank's `basiqConnectionId` from your `BasiqConnection` collection), pass `basiqConnectionId` so the user skips the bank picker.
    
- From a **general notification or dashboard alert**, omit `basiqConnectionId` so Basiq's UI shows all connections due for renewal.
    

---

### 4. Where to get `basiqConnectionId`

You already store it in MongoDB during `handleConsentCreated` (`basiqConnection.basiqConnectionId = connection.id`). Expose `basiqConnectionId` (and `consentExpiresAt`) on each bank item returned by your `getConnectedBanks` query so the frontend can pass it back into `startBasiqLink` whenever a bank's status is `INVALID` / `EXPIRED` or `consentExpiresAt` is approaching.


You do not have to guess or rely on webhooks alone—Basiq exposes an endpoint specifically for the user-level consent, and saving that expiry date on your `User` document is the cleanest way to track both levels in your app.

  

### 1. How to Fetch the Basiq-Level Expiry Date

Call `GET /users/{basiqUserId}/consents` with your `SERVER_ACCESS` token:

  

```ts
async fetchBasiqUserConsent(basiqUserId: string): Promise<{
  status: string;
  expiryDate: Date | null;
} | null> {
  const { data } = await firstValueFrom(
    this.httpService.get(`${BASIQ_URL}/users/${basiqUserId}/consents`, {
      headers: {
        Authorization: `Bearer ${await this.getServerToken()}`,
        "basiq-version": BASIQ_VERSION,
      },
    }),
  );

  // Pick the active consent (or the latest one if none is active)
  const consents = data?.data ?? [];
  const active =
    consents.find((c) => c.status === "active") ?? consents[0];

  if (!active) return null;

  return {
    status: active.status,
    expiryDate: active.expiryDate ? new Date(active.expiryDate) : null,
  };
}
```

### 2. Where to Save & Sync It

Add a `basiqConsentExpiresAt: Date | null` field on your `User` schema right next to `currentBasiqConnectionConsent`, and refresh it whenever consent is created, updated, or extended:

  

- **`CONSENT_CREATED`** **(****`handleConsentCreated`****):** Call `fetchBasiqUserConsent(basiqUserId)` and save `basiqConsentExpiresAt`.
    
- **`CONSENT_UPDATED`** **(****`handleConsentUpdated`****):** When the user completes `action=extend` in the Consent UI, Basiq updates the consent's `expiryDate` and fires `consent.updated`. Re-fetch `fetchBasiqUserConsent(basiqUserId)` inside that webhook handler so `basiqConsentExpiresAt` immediately reflects the new extended date.
    
- **`CONSENT_REVOKED`** **/** **`CONSENT_EXPIRED`****:** Set `currentBasiqConnectionConsent: false` and `basiqConsentExpiresAt: null`.
    
- **Fallback on Redirect Return:** When the mobile app returns from the Consent UI webview/browser after `action=extend`, you can also trigger a lightweight sync query/mutation that calls `fetchBasiqUserConsent` so the UI updates immediately even if the webhook takes a couple of seconds.
    

### 3. How Both Levels Look in Your App Now

With both stored in MongoDB, your app has complete visibility without extra Basiq API calls on every screen load:

- **App / Basiq Level (****`User.basiqConsentExpiresAt`****):** Shows when the user's overall data-sharing agreement with Nimbus expires (and triggers your "Extend App Consent" banner via `action=extend`).
    
- **Bank / Institution Level (****`BasiqConnection.consentExpiresAt`****):** Already returned in `getConnectedBanks` for each bank card (and triggers "Renew Bank Connection" via `action=reauthorise` + `basiqConnectionId`).

Basiq supports **6 total** **`action`** **modes** in its Consent UI (`[https://consent.basiq.io/home?token=...&action=](https://consent.basiq.io/home?token=...&action=)...`). The only one missing from your list is **`action=update`**.

  

### 1. All 6 Basiq Consent `action` Values

|**`action` Value**|**What It Does**|**When to Use It**|
|---|---|---|
|**Omitted /** **`null`** (`INITIAL_CONSENT`)|Shows your app's Consent Policy first, then lets the user link banks.|First-time onboarding, or re-consenting after `consent.expired` / `consent.revoked`.|
|**`connect`**|Skips the Consent Policy screen and goes straight to the bank picker.|User already has active app consent and wants to link another bank.|
|**`manage`**|Opens a dashboard showing current consent details, expiry dates, linked institutions, and buttons to delete a bank or revoke consent.|User taps "Manage Connections / Data Sharing" in your app settings.|
|**`extend`**|Extends the duration of the user's app-level Consent Policy without re-logging into banks.|`basiqConsentExpiresAt` is approaching expiry.|
|**`reauthorise`**|Re-authenticates the user with their bank (via OTP) to renew an Open Banking CDR connection.|A bank's `consentExpiresAt` is nearing expiry or its status becomes `INVALID`.|
|**`update`** _(the 6th one)_|Prompts the user to review and re-approve changes when you edit your app's Consent Policy (e.g., adding new data scopes or changing purpose/duration in the Basiq Dashboard).|Only needed if you publish a new version of your Consent Policy in the Basiq Dashboard and want existing users to accept the updated terms.|

---

### 2. Other Useful Query Parameters Basiq Accepts Alongside `action`

Beyond `token` and `action`, Basiq's Consent UI URL also accepts optional parameters to skip steps or track sessions:

  

- **`connectionId`****:** Targets a specific existing bank link. With `action=reauthorise` (or on Open Banking connections), it jumps straight into that bank's reauthorisation/account-selection flow; on `web` connections, it opens the credential-update flow.
    
- **`institutionId`****:** Pre-selects a specific bank (e.g., `AU00000`) during initial consent, `connect`, or `update` flows so the user skips searching the institution list.
    
- **`state`****:** A URL-encoded string you pass in that Basiq echoes back on your redirect URL when the user finishes, useful for returning the user to a specific screen in your app.
    

**Do you need** **`UPDATE`** **right now?** Probably not unless you plan to change your Consent Policy scopes in the Basiq Dashboard after users have already onboarded—adding `UPDATE` to your `BasiqLinkAction` enum later takes two lines if you ever revise your policy.

  

**Sources**

1. [Consent Parameters - Basiq API](https://api.basiq.io/docs/consent-parameters)
   
   
   Correct — institutionId likely won't help the manage/disconnect path. Basiq docs list institutionId for creating consent, connecting institutions, updating consent — not manage. So for "disconnect a specific bank" the right lever is connectionId (or an explicit Basiq connection-delete), not institutionId. Passing it to action=manage risks being ignored.
Last change touched 3 files, 4 bits:
1. start-basiq-link.input.ts — added institutionId field.
2. basiq.service.ts — guard rejecting institutionId unless MANAGE.
3. basiq.service.ts — consentUrl.searchParams.set("institutionId", ...) for MANAGE.
4. en/common.json — added basiq_institution_id_only_for_manage.
Your "just passing institution Id" is ambiguous to me. Two options:
- A (recommended, full undo): remove all 4 bits. startBasiqLink goes back to action=manage only. Cleanest if institutionId is useless here.
- B (keep passthrough only): keep field + URL set, drop the guard + i18n key. i.e. "just pass institutionId" whenever provided, let Basiq ignore if unsupported.
Which do you want — A (remove entirely) or B (pass through, no guard)? And do you actually need per-bank disconnect to land on that bank? If so, the real fix is exposing connectionId for manage (or a real disconnect mutation via Basiq DELETE /connections/{id}), not institutionId.


Here is what those two responses represent purely in terms of **`expiryDate`** and why the first list has `size: 1`:

  

### 1. Why the First List (`GET /users/{id}/consents`) Is Always 1 Active Item

- **One active Collection Consent per user:** A Basiq user can only have **one** active app-level consent (`status: "active"`) at a time—it represents their single agreement to your app's Consent Policy (`policies/3addbfdd-...`).
    
- **When** **`size`** **can exceed 1:** `GET /users/{id}/consents` returns **historical** consents too (`status: "revoked"` or `"expired"`). So if a user consented in January, revoked it in March, and consented again in December, `data` contains multiple historical records—**but at most one will have** **`status: "active"`**.
    
- **What its** **`expiryDate`** **(****`2026-12-22T10:02:31Z`****) means:** That is the master deadline for your app to hold/collect _any_ data for this user. Once `2026-12-22T10:02:31Z` passes, **every** connection under that user stops working, regardless of individual bank expiry dates.
    

---

### 2. What `expiryDate` Means in the Second List (`GET /users/{id}/connections`)

A user can link **multiple banks**, so `data` holds one item per bank connection, and each item's `expiryDate` depends strictly on its `method`:

|**Connection Item**|**`method`**|**`expiryDate` Value**|**What It Means**|
|---|---|---|---|
|**`4801cd3d-...`** **(****`AU00002`****)**|`"web"`|`""` (empty string)|**No bank-level expiry.** Web-scraped connections do not use CDR tokens, so they stay valid indefinitely until the parent User Consent (`2026-12-22T10:02:31Z`) expires or the user changes their bank password.|
|**`1a06b094-...`** **(****`AU00000`****)**|`"openbanking"`|`"2026-12-22T10:02:31Z"`|**Bank-level CDR expiry.** The bank's data-sharing authorisation expires at this exact timestamp (here, matching the parent consent's `2026-12-22T10:02:31Z` because both were approved in the same session, though another CDR bank connected later can have its own independent `expiryDate`).|

### How Both `expiryDate` Fields Work Together in Your Code

- **Master gate (****`consents`** **-> active item's** **`expiryDate`****):** Stored on `User.basiqConsentExpiresAt`. If `now >= User.basiqConsentExpiresAt`, **both** `AU00002` (`web`) and `AU00000` (`openbanking`) are invalid.
    
- **Per-bank gate (****`connections`** **-> each item's** **`expiryDate`****):** Stored on `BasiqConnection.consentExpiresAt` (`null` when `expiryDate === ""`). Only checked when `consentExpiresAt !== null` (`openbanking` connections).

To see the exact difference between **`action=extend`** and **`action=reauthorise`** in your own setup, run a side-by-side before/after check against those two Basiq endpoints:

  

### 1. Capture Your Baseline First

Call both endpoints (or log their JSON) before opening the Consent UI:

  

- **Basiq-level consent:** `GET /users/{basiqUserId}/consents` -> note `data[0].updated` and `data[0].expiryDate`.
    
- **Bank-level connections:** `GET /users/{basiqUserId}/connections` -> note `data[].expiryDate` and `data[].lastUsed` for your `openbanking` bank (`AU00000`).
    

---

### 2. Test A: Run `action=extend`

Open `https://consent.basiq.io/home?token={token}&action=extend` and complete the prompt, then check:

  

- **Webhook logs:** You will see **`consent.updated`**.
    
- **`GET /users/{basiqUserId}/consents`****:** `updated` and `expiryDate` move forward by your configured extension window.
    
- **`GET /users/{basiqUserId}/connections`****:** Neither `AU00000` (`openbanking`) nor `AU00002` (`web`) changes its `expiryDate`—because `extend` only extends Basiq-level user consent.
    

---

### 3. Test B: Run `action=reauthorise&connectionId={AU00000_connectionId}`

Open `https://consent.basiq.io/home?token={token}&action=reauthorise&connectionId={connId}` and complete the bank flow, then check:

  

- **Webhook logs:** You will see `consent.updated` (from Basiq's Consent UI saving the session) and—if the connection was `invalid` or pending—`connection.activated`.
    
- **`GET /users/{basiqUserId}/connections`****:** `AU00000`'s `expiryDate` and `lastUsed` update to the new bank-authorisation expiry.
    
- **`GET /users/{basiqUserId}/consents`****:** Compare `expiryDate` against your Step 1 baseline—if you didn't change the duration in the UI, `expiryDate` stays identical even though `updated` ticked forward.
    

---

### 4. What Your Code Should Assert From Both Tests

1. **`reconcileConsentWithBasiq(appUser)`** reads **only** `GET /users/{id}/consents` (`status === "active"`) to set `User.currentBasiqConnectionConsent` and `User.basiqConsentExpiresAt`.
    
2. **`syncConnectionsForUser(appUser)`** reads **only** `GET /users/{id}/connections` to set each bank's `status` and `BasiqConnection.consentExpiresAt` (`null` when `expiryDate === ""`).
    
3. **Never cross-copy dates:** Never write a connection's `expiryDate` onto `User.basiqConsentExpiresAt`, and never copy `User.basiqConsentExpiresAt` onto a `web` connection's `consentExpiresAt`.
    

For a visual walkthrough of how Basiq's Consent UI screens and durations behave across these flows, check out [Customise and configure your applications consent UI via the Basiq dashboard](https://www.youtube.com/watch?v=xLAV0i5GIII).

  

**Sources**

1. [Consent Actions - Basiq API](https://api.basiq.io/docs/consent-actions)
2. [Consent Parameters - Basiq API](https://api.basiq.io/docs/consent-parameters)
3. [Customise and configure your applications consent UI via the Basiq](https://www.youtube.com/watch?v=xLAV0i5GIII)