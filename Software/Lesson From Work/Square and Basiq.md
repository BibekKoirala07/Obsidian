# Mapping Square payments to Basiq enriched merchants

**Yes, they can be mapped, but not automatically.** Square and Basiq share no common ID, so you match them using details they both describe: name, address, phone, website, and ideally ABN.

## The two systems see different sides of the same sale

- **Square** sees the sale from the seller's side. It knows the merchant, the location, and the exact payment.
- **Basiq** sees the sale from the bank statement side. A customer's card statement might say something like "SQ *GARFISH MANLY", and Basiq cleans that up into a business name, ABN, address, phone, and website.

So the Basiq "merchant" is the place that took the money, which is the same thing Square calls a **location**.

## Business or location?

**The connection is to the business.** The user approves your app for his whole Square account, and all his locations come with it.

**A sale belongs to one location.** Every Square payment and order carries a location ID. It rolls up to the business, but it happened at a specific shop.

Basiq's record for "Garfish Manly" is a specific branch (it has a street address in Manly), while the ABN belongs to the legal business. So:

|Concept|Square|Basiq|
|---|---|---|
|The legal business|Merchant|ABN|
|The specific shop|Location|The enriched merchant with an address|

One ABN can cover several locations, and each location can show up as a separate Basiq merchant.

## The happy case

1. The user connects Square, and you receive his **merchant ID**.
2. You pull his **locations**, for example "Garfish Manly" at 1/39 E Esplanade, Manly NSW 2095, with a phone number and website.
3. You ask the user for his **ABN** in your app. Square won't reliably give it to you, but it is the strongest matching key because Basiq returns it.
4. You compare each Square location with Basiq's merchant data:
    - ABN matches
    - Business name is similar
    - Address, suburb, and postcode match
    - Phone and website match
5. When enough of these agree, you save the link: **this Square location = this Basiq merchant ID**.
6. From then on, every payment from that location is automatically tied to that Basiq merchant, because you already mapped the location.

Do the matching once per location, not once per payment.

## Where it gets harder

- **Names differ.** "Garfish Manly" on Square may be "Garfish Restaurant Pty Ltd" elsewhere, so a fuzzy match on name alone is risky.
- **Optional fields.** Square's phone, website, and address may be empty or typed differently.
- **Matching individual payments.** Basiq sees bank transactions, which often have only a date, not an exact time, and card payments may be batched or delayed. If you want to match one specific Square payment to one specific bank line, you'd use amount plus date, and it won't always be exact.
- **Seller payouts.** If Basiq reads the _seller's_ bank account, the deposits usually appear as Square payouts that bundle many sales, not one line per sale.
- **No Basiq data without a bank connection.** Basiq only enriches transactions from a bank feed your app has access to. Square data alone has nothing to match against.

## What your app should do

- Treat the **merchant ID** as the business's identity and the **location ID** as the shop's identity.
- Ask the user for his **ABN** during setup.
- Match at the **location** level, with a manual confirmation step ("Is this Garfish Manly, ABN 90 065 628 864?") when the match is uncertain.

# Who gives consent, and what comes from Square

**The consent is for the whole business (the Square seller account), not for one store.**

## Who is consenting

A **person** clicks "Allow", usually the owner or an admin of the Square account. But what they approve is access to the **entire business account**. Square's approval screen does not say "which shops?" The approval covers all locations under that account, including ones opened later.

So the layers are:

- **The person** clicks Allow (your app's user).
- **The business** (merchant) is what gets connected.
- **The shops** (locations) come along automatically. You can choose to ignore some of them in your own app, but Square doesn't let the owner pick them during consent.

## What comes from Square, and what doesn't

|Info|From Square?|
|---|---|
|Merchant ID|**Yes**, always|
|Business name|**Yes**|
|Country, currency|**Yes**|
|Shop names and addresses|**Yes**, per location|
|Shop phone, website, email|**Maybe**, only if the owner filled them in|
|**ABN**|**No**, don't expect it. In Australia Square doesn't reliably expose it through the API|
|Owner's personal email or phone|**No**|

I'm confident about the first rows. For ABN, I'd treat it as unavailable. You can check the location fields in a sandbox account to confirm for yourself.

## So your ABN question

Yes, your app should **ask your user for the ABN**. You already know:

- Who the user is on your app (they signed up)
- Which Square business they connected (merchant ID)
- Their shops' names and addresses (from Square)

The ABN is the missing piece that links all this to Basiq's merchant data. Square won't supply it, so the user types it into your app. You can also check it against the public Australian Business Register (ABN Lookup) to confirm the business name and that the ABN is active.

## Simple summary

1. The user connects, so the business is connected, with all its shops.
2. Square tells you the merchant ID, name, and the shop list.
3. The user tells you the ABN.
4. You use ABN + shop address/name to match with Basiq.

# Square login vs. business contact details

## 1. Yes, an email (or phone) is used to log in

The person who opens the Square app or dashboard signs in with an **email address** (or sometimes a phone number) plus a password or code. That is the **login of a person**, and it lives on Square's side.

- Your app never sees it. Square does not pass it to you in the OAuth connection.
- It is not the business's public contact detail. It's just how that person gets into the account.
- One account can have several people (owner, managers, staff), each with their own login.

So the answer to "is no email used?" is: an email is used to sign in, but it belongs to the person, and Square keeps it private from your app.

## 2. Are phone, website, and email location specific?

**Mostly yes.** These contact fields are stored on each **location**, not on the business as a whole. Each shop can have its own:

- Phone number
- Business email
- Website
- Address
- Business hours

So "Garfish Manly" could have one phone number and website, and a second branch could have completely different ones.

## 3. Is there a common business-level email or phone?

**Not reliably.** The merchant profile (business level) gives you things like business name, country, currency, and status. It doesn't include a dependable shared email or phone for the whole business.

Some Square accounts may expose an owner or business email in certain contexts, but you shouldn't count on it. The safe assumption is:

|Level|Has contact details?|
|---|---|
|Person (login)|Email/phone, **private**, not shared with your app|
|Business (merchant)|Name, country, currency. **No dependable email or phone**|
|Location (shop)|Phone, email, website, address, **if the owner filled them in**|

## What this means for you

- If you need a **contact email or phone for the business owner**, collect it from your user during signup. You already have the email they used to register on your app, which is likely the best contact you'll have.
- If you need contact details **per shop**, read them from each Square location, and handle empty values gracefully.
- For matching with Basiq, the location's phone and website are useful clues when present, but don't depend on them.