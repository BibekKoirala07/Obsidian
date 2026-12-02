These are mostly the same thing. When a business signs up for Square, it gets a **seller account**, which the API calls a **Merchant**. It is the top-level entity and the owner of everything else.

- **Merchant ID** is what you get back as `token.merchant_id`. It is stable and unique, which is why your code uses it as `externalAccountId`.
- **Merchant object** (`GET /v2/merchants/{id}`): `id`, `business_name`, `country`, `currency`, `language_code`, `status`, `main_location_id`, `created_at`.

The OAuth authorization is granted by the seller to your application, so the access token belongs to the merchant, not to a store.

### Location (what you'd call a "store")

Square has no "store" object. The equivalent is a **Location**, a physical shop, a mobile/food-truck operation, or an online business. One merchant can have many locations.

- **Location object** (`GET /v2/locations`): `id`, `name`, `business_name`, `address`, `timezone`, `currency`, `status` (ACTIVE/INACTIVE), `type` (PHYSICAL/MOBILE), `capabilities`, `phone_number`, `business_hours`, `merchant_id`.
- Locations matter because **payments and orders are tied to a `location_id`**. To pull orders, you must pass `location_ids` to the Search Orders endpoint. A single merchant-level call is not enough.
### Customers

Customers live in the merchant's **Customer Directory**, shared across all locations (not per location).

- Fields: `id`, `given_name`, `family_name`, `email_address`, `phone_number`, `address`, `company_name`, `reference_id`, `created_at`, `creation_source`, `birthday`, `segment_ids`, `note`.
- Many payments have no customer attached, because guests can pay without being in the directory.
### Orders

These are the itemized record of a sale: `line_items`, `taxes`, `discounts`, `total_money`, `tenders`, `state` (OPEN/COMPLETED/CANCELED), `location_id`, `customer_id`, `created_at`, `source`

### Payments

These are the money movement for an order: `id`, `amount_money`, `tip_money`, `status`, `source_type` (CARD, CASH, etc.), `card_details`, `order_id`, `location_id`, `customer_id`, `receipt_url`, `created_at`. Refunds are a separate object.

Think of a Square account like a house, and the owner (the merchant) has the keys. When he clicks "Connect Square" on your site, he is not handing over the house or the keys. He is telling Square: _"Give this app a limited-access pass to my house, so it can look at specific rooms."_

# How your Square integration works

Think of it as four stories: **connect**, **sync**, **stay fresh**, and **disconnect**. Everything in the code serves one of these.

## The big picture

Your app is a platform where **merchants** link their Square account. Once linked, you pull their customers, orders, and payments into your own MongoDB, then keep them updated through webhooks.

```
Merchant ──(GraphQL)──> Resolver ──> SquareService ──> Square API
                                          │
Square ──(webhook POST)──> Controller ────┘
                                          │
                                          └──> MongoDB (integration, customers, orders, payments)
```

- **Resolver** is the front door for your frontend (GraphQL).
- **Controller** is the front door for Square itself (webhooks only).
- **Service** is the brain. Both doors lead to it.
- **Module** just wires these pieces together.

## 1. Connecting (OAuth)

OAuth lets the merchant grant you access without giving you their password. It takes two steps.

**Step A, `squareAuthUrl`:** Your backend builds a Square authorization link. It includes your app ID, the permissions you want (read customers, orders, payments, merchant profile), and a random **state** value. You store only the _hash_ of that state in `SquareOAuthState`, tied to the user, with a 10-minute expiry. The frontend redirects the merchant to that link.

**Step B, `connectSquare`:** The merchant approves on Square's site and gets sent back to your redirect URL with a `code` and your `state`. The frontend passes both to your backend, which then:

1. Checks the state is valid, unused, and belongs to this user. `consume` deletes it, so it works exactly once. This blocks CSRF attacks, where someone tricks a merchant into linking the wrong account.
2. Exchanges the `code` for an **access token** and **refresh token**.
3. Checks that this Square account isn't already connected to a _different_ tenant, since webhooks need an unambiguous owner.
4. Fetches the merchant's business name for display.
5. Saves the integration with status `CONNECTED` and sync status `SYNCING`.
6. Kicks off the first sync in the background (`void this.startSync`) and returns immediately, so the merchant doesn't wait.

The `SquareOAuthState` schema's TTL index (`expireAfterSeconds: 0` on `expiresAt`) makes MongoDB auto-delete expired states.

## 2. Syncing (the "all at once" flow)

`sync` is the one that matters for you. It pulls everything:

1. Mark integration `SYNCING`.
2. Fetch the merchant's **locations**.
3. Pull **all customers** (paginated, 100 at a time, following cursors).
4. Pull **orders**, in batches of up to 10 locations (Square's limit).
5. Pull **payments** (with `begin_time` from 1970 so you get full history, not just the last year).
6. Each record is **upserted** (insert or update by Square ID) into its collection.
7. Mark `COMPLETED` with `lastSyncedAt`, and clear any old error code. If anything throws, mark `FAILED` and set an error code.

Safeguards:

- **Deduplication:** `syncs` is a map keyed by integration. If a sync is already running, a second request joins the existing one instead of starting another.
- **Generation key:** The key includes `connectedAt`, so if a merchant disconnects and reconnects, an old in-flight sync can't write into the new connection.
- **BigInt parsing:** Square uses int64 values that JavaScript numbers can't hold safely, so the custom JSON parser preserves them and they're stored as strings.
- **`rawData`:** Every record stores the full original Square payload, plus mapped fields. `fieldCoverage` tracks which Square fields you haven't explicitly mapped yet.

## 3. Staying fresh

**Token refresh:** Square access tokens expire. Before each API call, `access` checks whether the token expires within 5 minutes. If so, it refreshes using the refresh token. Concurrent callers share one refresh via the `refreshes` map. Without that, two parallel refreshes could invalidate each other.

**Error detection:** If Square returns 401/403 or codes like `ACCESS_TOKEN_REVOKED`, the integration is flagged `ERROR` so the merchant knows to reconnect.

**Webhooks:** After the initial sync, Square pushes events (`customer.created`, `order.updated`, `payment.updated`, etc.) to your controller. The service:

1. Verifies the **HMAC signature** using your webhook key, your URL, and the raw body. This proves the request really came from Square. It's why the raw body is needed rather than a parsed one.
2. Maps the event type to a resource.
3. Finds which integration owns that Square `merchant_id`.
4. Upserts the changed record. For orders, it re-fetches the full order from Square, since the webhook only carries a summary.

The controller's `GET` returning `{}` is just so Square (or you) can check the endpoint is alive.

## 4. Disconnecting

`disconnectSquare` revokes the tokens at Square (so they're dead everywhere), then marks your integration `DISCONNECTED` and wipes tokens. If the integration was already in `ERROR` state, revocation failure is tolerated, since the tokens were probably already invalid and the merchant shouldn't be stuck.

## The integration's lifecycle

|Status|Meaning|
|---|---|
|`CONNECTED`|Working normally|
|`ERROR`|Auth broke; merchant must reconnect|
|`DISCONNECTED`|Intentionally removed|

Alongside that, `syncStatus` runs `SYNCING → COMPLETED` or `FAILED`.

## Things worth knowing

- **It's pointed at the sandbox** (`connect.squareupsandbox.com`). Production needs `connect.squareup.com`.

- **Every merchant-facing method** first checks the user has the `MERCHANT` role.
- **Reads** (`squareCustomers`, etc.) only query your own database, never Square live. Data is only as fresh as the last sync or webhook.


Yes, the first sync is triggered at the end of `connectSquare`.

Right after saving the integration, it runs `void this.startSync(integration)`. The `void` means it's fire-and-forget: the backend responds "connected" immediately, and the sync (locations, then customers, orders, payments) runs in the background.

After that, data stays current in three ways:

1. **Webhooks**: when Square sends `customer.updated`, `order.created`, `payment.updated`, etc., only that one record is upserted. This is the normal way data stays fresh.
2. **Manual sync**: the `syncSquare` mutation runs the full sync again. A "Sync now" button in your frontend would call this.
3. **Nothing automatic or scheduled**: there is no cron job. If a webhook is missed, the data stays stale until someone triggers a manual sync.

So the full sync happens on connect and on demand, while webhooks handle everything in between.

No problem, my previous answer already covered `syncSquare`, so nothing changes there. A quick recap of just that mutation:

**What it does:** the frontend calls `syncSquare`, the backend finds the merchant's `CONNECTED` integration, and runs the full sync (locations, then customers, orders, payments). It waits for the sync to finish before responding "synced".

**Sync states during it:**

- Starts: `SYNCING`
- Success: `COMPLETED` and `lastSyncedAt` updated
- Failure: `FAILED` and `errorCode = SQUARE_SYNC_FAILED`, and the request throws an error to the frontend

**Two things to watch:**

- If a sync is already running (for example the initial one after connecting), `syncSquare` joins it instead of starting a second, so clicking the button repeatedly is safe.
- Because it waits for the whole sync, the request can be slow for merchants with lots of data. If you hit timeouts, change it to fire-and-forget like `connectSquare` does (`void this.startSync(...)`) and let the frontend poll `syncStatus`.

One more catch: it only works for `CONNECTED` integrations. If the integration is in `ERROR` (auth broke), `syncSquare` fails with "not connected" and the merchant has to reconnect via OAuth first.

I can't see the Lightspeed code, only Square, so I'm assuming you mean Lightspeed already does incremental sync (fetching only what changed since the last run). If so, the Square integration should probably follow the same pattern so both providers behave consistently.

Here's how it would map onto Square:

- **Payments:** the easiest change. `begin_time` is already in the request, so set it to the last sync time instead of 1970.
- **Orders:** the search request accepts a filter on `updated_at`, so you pass the last sync time as the start of the range.
- **Customers:** the list endpoint has no "changed since" option, so you switch to Square's customer _search_ endpoint, which supports an `updated_at` filter.

A few details to get right:

- **Save the start time, not the end time.** Record the time when the sync _begins_ and store that as the next checkpoint. Otherwise anything that changes while the sync is running gets missed.
- **Overlap a little.** Subtract a few minutes when you use the checkpoint. Upserts make duplicates harmless.
- **Keep a full resync.** If `lastSyncedAt` is empty (first connect) or the merchant clicks "resync everything", do the full fetch as now.
- **Deletes are still not handled**, so incremental sync doesn't fix that.

If you paste the Lightspeed sync code, I can show you exactly how its approach would translate to Square.


Yes, your understanding is right.

**The flow:**

1. Frontend calls `squareAuthUrl` and gets back a Square link.
2. Frontend redirects the merchant to that link, and Square shows its consent screen.
3. The merchant clicks "Allow", and Square redirects the browser to your `SQUARE_REDIRECT_URL` with `?code=...&state=...`.
4. That page (on your frontend) reads `code` and `state` from the URL and calls `connectSquare(code, state)`.

**What happens inside `connectSquare`, in order:**

1. Verifies the `state` (one-time, belongs to this user)
2. Exchanges the `code` for access and refresh tokens
3. Checks the Square account isn't already linked to another tenant
4. Fetches the business name
5. Saves the integration as `CONNECTED` with `syncStatus = SYNCING`
6. Starts the initial sync in the background (customers, orders, payments)
7. Responds "connected" right away

So the initial sync starts automatically after `connectSquare` succeeds, without the frontend doing anything extra.

**One thing to double-check:** `SQUARE_REDIRECT_URL` must be a **frontend page** (not a backend endpoint), and it must exactly match the redirect URL registered in your Square app dashboard. If it points to the backend, `connectSquare` would never be called, because it's a GraphQL mutation that needs the logged-in user's auth.

After step 7 the frontend can show "connected" and poll the integration's `syncStatus` to display a spinner until it becomes `COMPLETED`.

## Mental model in one sentence

_Merchant authorizes via OAuth → you store tokens → one big sync fills your database → webhooks keep it current → tokens auto-refresh → disconnect revokes everything._

If you want, I can draw a sequence diagram of the OAuth flow or the webhook path.

Yes. What you're describing is Square's **OAuth flow**: your Nimbus users click "Connect Square" in settings, approve access on Square's site, and your backend gets a token to pull their data. Here's the overall shape.

## 1. Set up your Square app

- Create an application in the [Square Developer Dashboard](https://developer.squareup.com/apps).
- Note your **Application ID** and **Application Secret**.
- Under **OAuth**, add your **redirect URL** (e.g. `https://app.nimbus.com/integrations/square/callback`).
- Use the **Sandbox** while building, then switch to Production.

## 2. The connect flow (in your settings page)

1. **User clicks "Connect Square"** and you redirect them to:
    
    ```
    https://connect.squareup.com/oauth2/authorize
      ?client_id=YOUR_APP_ID
      &scope=CUSTOMERS_READ ORDERS_READ PAYMENTS_READ MERCHANT_PROFILE_READ
      &session=false
      &state=RANDOM_STRING_TIED_TO_USER
    ```
    
    Sandbox uses `connect.squareupsandbox.com`.
    
2. **The user logs in to Square and approves.** Square redirects back to your callback with `?code=...&state=...`.
    
3. **Verify `state`** matches what you stored (this prevents CSRF), then exchange the code on your **backend**:
    
    ```
    POST https://connect.squareup.com/oauth2/token
    {
      "client_id": "...",
      "client_secret": "...",
      "code": "...",
      "grant_type": "authorization_code"
    }
    ```
    
4. **Store the response securely**, encrypted and tied to that Nimbus user or organization:
    
    - `access_token`
    - `refresh_token`
    - `expires_at` (access tokens last about 30 days)
    - `merchant_id`
    
    Never expose these to the frontend.
    
5. **Refresh before expiry** with `grant_type: "refresh_token"`. Handle revocation too: if calls start returning 401, mark the integration as disconnected and prompt a reconnect.
    

## 3. Pulling the data

Send `Authorization: Bearer <access_token>` and a `Square-Version` header on every call.

|Data|Endpoint|
|---|---|
|Locations (needed for orders)|`GET /v2/locations`|
|Customers|`GET /v2/customers` or `POST /v2/customers/search`|
|Orders|`POST /v2/orders/search` (requires `location_ids`)|
|Transactions / payments|`GET /v2/payments` (filter by `begin_time`/`end_time`)|

All of these are **paginated** via a `cursor`, so loop until it's empty. Orders belong to locations, so fetch the merchant's locations first.

## 4. Keeping data in sync

- **Initial import:** after connecting, run a background job that backfills customers, orders, and payments.
- **Ongoing:** subscribe to **webhooks** (`customer.created`, `order.updated`, `payment.updated`, etc.) so you don't have to poll. Verify the webhook signature and make handlers idempotent.
- Use `updated_at` filters for incremental syncs as a fallback.

## 5. Things to plan for

- **Multi-tenancy:** one Square connection per Nimbus user or org, so store tokens per tenant.
- **Rate limits and retries:** use exponential backoff on 429/5xx responses.
- **Disconnect button:** call `POST /oauth2/revoke` and delete the stored tokens.
- **Least privilege:** only request the scopes you need.

Square has an official SDK for Node, Python, Java, and others if you'd rather not hand-roll the HTTP calls. Check Square's docs for the latest API version and scope names before shipping.

To give you actual code, which backend stack is Nimbus using (Node, Python, Laravel, etc.)? I can write the OAuth callback and a sync job for it.




Because the redirect only proves the merchant approved. It doesn't connect anything yet.

## What the redirect gives you

When Square sends the browser back to `https://dev-web.nimbusreceipt.com.au/?code=...&state=...`, the only thing you have is a **temporary authorization code**. It's not an access token. It can't call any Square API, and it expires quickly (about 5 minutes).

## What `connectSquare` does with it

1. **Checks `state`.** It confirms the `state` belongs to this logged-in merchant and hasn't expired or been used, which prevents CSRF.
2. **Exchanges the code for tokens.** It sends `code` plus your `client_secret` to `/oauth2/token`. The secret lives only on your backend, so this can't happen in the browser.
3. **Saves the integration.** It stores `access_token`, `refresh_token`, `expires_at` and `merchant_id` against that merchant.
4. **Starts the first sync** of customers, orders and payments.

Until this runs, your database has no tokens, so `syncSquare`, `squareCustomers` and the other queries have nothing to work with. They'd fail with "not connected".

## So who calls it?

Your **frontend**, automatically. The browser lands on your site, and the page there should:

1. Read `code` and `state` from the URL.
2. Call `connectSquare(code, state)` with the merchant's login token.
3. On success, show "Square connected" and remove the params from the URL.

For testing now, copy `code` and `state` from the address bar and run the mutation manually in your GraphQL playground, as in my last message. Do it quickly, since the code is short-lived and the state is single-use.

## For the real flow

Add a dedicated callback route in your frontend, such as `/integrations/square/callback`. It runs the steps above. Then update `SQUARE_REDIRECT_URL` and the Sandbox Redirect URL in the dashboard to that path. Landing on the root domain works for testing, but the root page may redirect and lose the `code`.


## Order vs transaction in Shopify

**Order** is the sale itself: who bought, what they bought, and what it cost. It holds:

- the customer
- line items (product, variant, quantity, price)
- discounts, taxes and shipping
- totals
- fulfillment and payment status

**Transaction** is a money event attached to an order: an authorization, capture, sale or refund against a payment. One order can have several, for example a payment, then a partial refund. Each has an amount, status, gateway and card details such as brand and last 4 digits.

Shopify's order is closest to Square's **order**, and Shopify's transaction is closest to Square's **payment**. Your Square code already stores both, so the structure carries over.

## What's most useful in your case

Your domain is `nimbusreceipt`, and you have merchants and customers. If the product is receipts, the data you need, roughly in order of value, is:

1. **Orders with line items.** A receipt without items, quantities, prices, tax and discounts is just a total. This is the most important data. Your Square sync stores the order in `rawData`, but you only extract the total and state. You'll likely want to pull the line items out into proper fields.
2. **Payments or transactions.** These give you the payment method (card brand and last 4), the status, and on Square a `receipt_url` and `receipt_number`.
3. **Customers.** These matter because they link a purchase to a Nimbus customer user. Match on verified email or phone. Without that link, customers can't see their own receipts.
4. **Refunds.** A receipt system needs to show returns and adjusted totals. Square has refund events and Shopify has refund transactions. Your current code doesn't handle `refund.created` or `refund.updated`.
5. **Locations and merchant profile.** You need the business name, address, tax ID and the store location for the receipt header.
6. **Products and catalog** are lower priority. They're only worth syncing if you want product-level analytics or images on receipts, because line items already carry names and prices.

Inventory, payouts and staff data aren't relevant unless you plan analytics or accounting features.

## If you add Shopify

- You'd use the same OAuth pattern, but with Shopify's own flow (per-shop domain, HMAC-verified callback, `X-Shopify-Hmac-Sha256` on webhooks).
- The scopes would be `read_orders` and `read_customers`. By default, Shopify only exposes about the last 60 days of orders, so you need to request the `read_all_orders` scope to backfill older history. Check Shopify's current docs on this before building.
- Your `PosProvider` enum and the `PosIntegration` model already support multiple providers. I'd keep one shared normalized shape (customer, order with line items, payment) and write a small mapper per provider, rather than separate collections per POS.

If you'd like, I can sketch that normalized receipt model, or update your Square `upsert` to extract line items and refunds.



So the fix is on the frontend and in config, not in the backend:

1. Add a frontend page, e.g. `/square/callback`, which reads `code` and `state` and calls `connectSquare`.
2. In the Square dashboard, update the Sandbox Redirect URL to `https://dev-web.nimbusreceipt.com.au/square/callback`.
3. Set `SQUARE_REDIRECT_URL` in `.env` to exactly the same value, and restart the backend.