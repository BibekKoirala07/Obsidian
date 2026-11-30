Stores

```
abc-shoes.myshopify.com
```

| Term              | Meaning                                                   |
| ----------------- | --------------------------------------------------------- |
| App               | Your software that integrates with Shopify                |
| App installation  | Merchant connects your app to their store                 |
| Authorization     | Merchant grants your app permission                       |
| Access token      | Credential your app uses to call Shopify APIs             |
| Scopes            | Permissions your app requests                             |
| Webhook           | Shopify sends your server an event when something happens |
| API               | Interface your app uses to communicate with Shopify       |
| Fulfillment       | Process of preparing and shipping an order                |
| Refund            | Returning money to a customer                             |
| Checkout          | Process where a customer completes a purchase             |
| Cart              | Collection of products a customer intends to purchase     |
| SKU               | Merchant-defined identifier for a product variant         |
| Metafield         | Custom data attached to Shopify resources                 |
| Metaobject        | A reusable custom data structure                          |
| Storefront        | The customer-facing shopping website                      |
| Admin             | The merchant-facing management dashboard                  |
| POS               | Point of Sale; in-person selling system                   |
| Headless commerce | Using Shopify's commerce backend with your own frontend   |


it is the store connect and not the organization connect, Each store will have access token. 
Each store will have it's own access token

In Shopify there is organization

## Organization
have one owner and team of users. many apps can be created and also many stores can be created. 
#### Apps

#### Stores
Each store can't have more than one owners. 


#### CreateShopifyInstallUrl
 Builds a **signed `state`** containing merchant ID, shop, and timestamp, signed with HMAC using your Shopify secret. This is how we'll later know _who_ started the install without storing anything in the DB. . Returns Shopify's OAuth URL (`https://shop/admin/oauth/authorize?...`) with your client ID, scopes, redirect URI and the state.
#### Shopify Callback to our controller
**`GET /shopify/callback`** (controller) → **`handleCallback`** → **`completeCallback`**
Shopify redirects the merchant's browser here with `shop`, `code`, `state`, `hmac`. `handleCallback` is a wrapper: it runs `completeCallback` and then always redirects the browser back to your web portal with `?shopify=connected` or `?shopify=error`.

Inside `completeCallback`, in order:

1. **Verify authenticity:**
    - shop domain is valid
    - Shopify's `hmac` on the query is valid (proves Shopify sent it)
    - your own `state` signature is valid and not older than 10 minutes, and its shop matches (proves it's the install _we_ started)
2. **Re-check** `assertCanConnect` for the merchant extracted from state.
3. **Exchange the `code` for an access token** by calling Shopify's `/oauth/access_token`. You get an access token (plus a refresh token and expiry, since you request expiring tokens).
4. **Save to `PosIntegration`** (`posIntegrationService.connect`): this claims the merchant's POS slot, marks it `CONNECTED`, and clears old sync state.
5. **Save to `ShopifyShop`** (upsert): stores merchantId, scope, status `active`, and the **encrypted** tokens. Any old `bulkSync` run is cleared.
6. **`syncPosIntegration`**: copies the tokens into the POS integration record too (decrypted, since the POS schema has its own encryption).
7. **`registerWebhooks`**: subscribes to the topics: orders create/update, customers create/update, app uninstalled, bulk operations finish.
8. **`startBulkSync`** fires in the background (not awaited), so the merchant isn't kept waiting.

# Shopify Integration: Bird's-Eye Flow

## The big picture

A merchant on your website clicks "Connect Shopify". They get sent to Shopify to approve your app, Shopify sends them back, and your backend then stores their credentials, registers webhooks, and pulls in all their customers and orders. After that, Shopify keeps pushing live updates to you via webhooks.

```
Merchant clicks Connect
   → createShopifyInstallUrl  (we build a signed link)
   → Merchant approves on Shopify
   → /shopify/callback        (Shopify sends them back to us)
   → handleCallback / completeCallback
        ├─ verify everything
        ├─ exchange code for access token
        ├─ save integration + shop
        ├─ register webhooks
        └─ startBulkSync (background)
   → Shopify webhooks keep arriving afterwards
```

---

## Phase 1: Starting the install


## Phase 2: Merchant approves, Shopify calls back





---

## Phase 3: Initial data sync (`startBulkSync`)

This imports the shop's history. Steps:

1. **Find the connected integration.** If none, error.
2. **Reconcile a stuck sync** (if status is already `SYNCING`): check with Shopify whether the earlier bulk operation is still running (block with Conflict), completed (ingest it), or abandoned/expired (release it as FAILED). Then continue.
3. **Claim the sync** in a Mongo transaction: set the integration to `SYNCING` and write a `bulkSync` run record (runId, connectedAt, startedAt) on the shop. This prevents two syncs running at once.
4. **`syncCustomers`**: pages through customers via GraphQL (100 at a time), upserts into `ShopifyCustomer`, then syncs each into your merchant customer system (`merchantCustomerSync`).
5. **Check the run is still valid** (not disconnected or replaced in the meantime).
6. **Submit a Shopify Bulk Operation** for all orders (named `NimbusSync_<runId>` so it can be identified later), including line items, shipping lines, and discounts.
7. **Save the `operationId`** on the run, then **stop and wait**. The sync status stays `SYNCING`.

If anything fails before submission, it's marked `FAILED`. If failure happens _during_ submission (uncertain), it stays `SYNCING` deliberately so a webhook or manual retry can recover.

---

## Phase 4: Shopify finishes the bulk job (webhook)

Shopify processes the bulk export on its side, then POSTs **`bulk_operations/finish`** to `/shopify/webhooks`.

**Controller (`webhooks`):**

1. Verifies the HMAC signature on the raw body (else 401).
2. For bulk finish, calls `prepareBulkSyncWebhook` _synchronously_, which checks there's a matching connected, syncing integration and a matching run/operation, and asks Shopify for the operation's status. This is done before replying so the binding is durable.
3. Replies `200` immediately, then runs `handleWebhook` **in the background** (Shopify has a short deadline).

**`handleWebhook` → `bulk_operations/finish`:**

- If the operation is `COMPLETED`: `ingestBulkResult` downloads the result file (JSONL), streams it line by line, groups child rows (line items, shipping lines, discounts) under their parent order, and writes orders in batches of 500 via `toUpsert`. Then `finishBulkSync(COMPLETED)` sets `syncStatus=COMPLETED` and `lastSyncedAt`.
- If failed/cancelled/expired: `finishBulkSync(FAILED)`.
- If still running: ignore for now.

`finishBulkSync` removes the run record and updates integration status together in one transaction.

---

## Phase 5: Ongoing live updates (webhooks)

After the initial sync, Shopify pushes events. All go through the same endpoint, verified by HMAC, then handled in background:

|Topic|What happens|
|---|---|
|`orders/create`, `orders/updated`|Save the webhook payload immediately (so nothing is lost), then fetch the full order via GraphQL (to get product type etc.) and upsert again|
|`customers/create`, `customers/update`|Fetch customer via GraphQL, upsert, sync to merchant customers|
|`app/uninstalled`|Mark integration `DISCONNECTED`, shop `uninstalled`, wipe tokens|
|`customers/redact`|GDPR: remove/anonymize that customer's data|
|`shop/redact`|GDPR: delete all data for the shop|
|`customers/data_request`|Just logs a warning (manual fulfilment)|

---

## Supporting pieces

- **`gql()`**: the single helper for all Shopify GraphQL calls. Retries on throttling and marks the integration as `ERROR` (`SHOPIFY_AUTH_FAILED`) on auth failures.
- **`tokenFor()` / `refreshToken()`**: gives a valid access token; if it expires within 5 minutes, refreshes it (one refresh per shop at a time, since refresh tokens are single-use).
- **`toUpsert()` / `toCustomerUpsert()`**: normalize Shopify data (GraphQL _or_ REST webhook shapes) into your DB documents.

## Resolver endpoints (merchant-facing)

- `createShopifyInstallUrl`: starts the flow (Phase 1)
- `shopifyConnections`: lists the merchant's connected shops
- `shopifyOrders`: lists synced orders (max 200)
- `syncShopify`: manually re-triggers `startBulkSync`
- `disconnectShopify`: marks integration disconnected, clears tokens, marks shop uninstalled

---

## Order of events, in one line

**Install URL created → merchant approves → callback verified → token exchanged → saved → webhooks registered → customers synced → bulk order export submitted → (wait) → `bulk_operations/finish` webhook → orders ingested → status `COMPLETED` → live order/customer webhooks keep data fresh → uninstall/disconnect cleans up.**

One thing worth knowing: `forceSyncFailure` in the service is a temporary testing flag. It should stay `false` in production.