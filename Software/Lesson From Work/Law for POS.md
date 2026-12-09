Let me pull the actual requirements text from Shopify's page instead of relying on the forum quote.

Shopify doesn't say "your admin can't see merchant customer data." Shopify gives your app the data, and the restriction is on how you handle it internally. Nothing in this page says "no admin access", so what you'd be reading is a limit on staff access.

The page is **"Work with protected customer data"** (https://shopify.dev/docs/apps/launch/protected-customer-data), in the **Requirements** section. These are the lines that matter for your CMS admin:

**Level 2, item 4 (the closest match).** It's titled "Limit staff access to protected customer data." Its explanation says the point is to reduce the risk that the data is improperly accessed, exfiltrated, or processed. Level 2 applies to you because name, email, phone and address fall in that tier.

**Level 2, item 6.** You must keep an access log for protected customer data and review it often. Logs give an audit trail of data access and show whether security controls work. This is why I suggested logging every admin access.

**Level 1, items 1 and 3.** You may process only the minimum personal data needed for the app's functionality, and only for the stated purposes. If "admin browses merchant customers" isn't one of your stated purposes, it falls outside what Shopify approved.

**Level 1, item 2.** You must tell merchants which personal data you process and why. If admin access is a purpose, it has to be disclosed to merchants.

**Level 1, item 7.** You need privacy or data protection agreements with your merchants. That's where admin access would be written down.

- **"Limit" isn't defined.** Shopify doesn't say who counts as staff or what "limit" means. A super admin who can see every merchant's customers by default is hard to defend against it, but limited, justified, logged access (break-glass for support) is consistent with it.
- **This page isn't the whole contract.** It says the page doesn't replace the Shopify Partner Program Agreement and the Shopify API License and Terms of Use, which are legally binding. I haven't read those two, so a lawyer should check them.
- **Review depends on app type.** Public apps need review for Level 1 and 2, while custom apps are always available. Shopify also says it may run data protection reviews, and apps with more records and more approved fields are likelier to be picked.

If you tell me whether Nimbus will be a public App Store app or custom per-merchant apps, I can say which of these will actually be checked.


**Level 1, items 1 and 3: "stated purposes"**

When you ask Shopify for access to customer data, the Dev Dashboard makes you pick which data you need and **write down your reasons** for using it. You also tell merchants what you do with the data, usually in your privacy policy or data protection agreement. Those written reasons are your "stated purposes."

Shopify approves your app for those purposes, and Level 1 item 3 says you can only use the data for them.

For Nimbus, you might write:

- "Show the merchant their own customers and transactions in the web app"
- "Show each customer their own transactions in the mobile app"

Both are covered. Now suppose a Nimbus super admin opens the CMS and browses all merchants' customers "just to look around". That isn't in either sentence, so you'd be processing personal data for a purpose you never declared. It's a breach of your own stated purposes, and possibly of Shopify's rules.

There are two ways to handle admin access:

1. **Don't give admins access by default.** Then the purposes stay as written.
2. **Add a purpose and disclose it**, for example "Nimbus support staff may view specific records when the merchant requests help." Then admin access is covered, but it has to be real: limited, logged, and only on request.

**What "access log" means**

Shopify says to keep an access log of who accessed protected customer data, and to review it often. It doesn't say where the log must be stored or whether it must appear in an admin portal. Its stated goal is an audit trail, plus checking whether your security controls work.

An access log is **not** a normal application or error log. It records who looked at personal data. Each entry should say:

- **Who:** the user or staff ID and their role
- **What:** which merchant, customer or record
- **When:** the timestamp
- **Why:** the reason or support ticket number
- **How:** view, export or edit

Some practical points on where it goes:

- **Storage:** Don't leave it only in your main database where admins could edit or delete it. Make it append-only or tamper-resistant, ideally in a separate store (a separate table with write-only permissions, or a logging service). It should be retained for a set period.
- **Admin portal:** This isn't required, but it helps. A page in the CMS lets a security or compliance role review access. Shopify says to review the logs often, and a screen makes that easier than querying the database. Keep it visible only to that role, and don't let the people being audited manage it.
- **Merchant view:** Optionally, show merchants "Nimbus staff accessed your data on this date for this reason". It isn't required, but it builds trust and supports your transparency promises.
- **No personal data in ordinary logs:** Don't put customer names, emails or card details in normal debug or error logs. Use IDs or masked values.

If you like, I can sketch a simple audit log table and the CMS screens for it.


Requirements

To help apps safely process protected customer data, you must implement the following requirements in your development practices and in your apps. These requirements reflect the minimum acceptable handling of protected customer data and help apps support merchants with increasingly strict privacy and security requirements. You might need to consult with a privacy or legal professional for help applying these requirements to your business.

If you're using only protected customer data, then you must meet the level 1 requirements.

If you're using protected customer data including name, address, phone, or email fields, then you must meet all of the level 1 and 2 requirements.

**Level 1 requirements**:

1. **Process only the minimum personal data required to provide app functionality to merchants.**
    
    Processing personal data comes with legal and regulatory requirements to secure, monitor, manage, and communicate about the data. Using the minimum data required helps minimize the time and effort spent complying with these requirements, and limits the potential damage of a data breach or unauthorized access.
    
2. **Inform merchants what personal data you process and your reason for processing it.**
    
    Transparency with merchants about what personal data is processed and why helps merchants manage what processing occurs on their behalf. This information is often included in your privacy policy or data protection agreement.
    
3. **Limit your processing of personal data to the stated purposes.**
    
    Processing must be limited to the stated purposes to ensure that merchants and customers are correctly informed about how their data is used.
    
4. **Where applicable, respect and apply customer consent decisions.**
    
    Customer consent is a critical mechanism for customers to participate in their data processing and might be required depending on the type of processing your app performs.
    
5. **Where applicable, respect and apply customer decisions to opt out of any data sharing such as a ‘data sale’ or similar concept under applicable laws or regulations.**
    
    Merchants must comply with applicable laws and regulations around sharing of personal data and this requirement helps ensure you are prepared to support them.
    
6. **If you use personal data for automated decision-making and those decisions might have legal or significant effects, then you must allow customers to opt out.**
    
    Automated decision-making can include personal data processing such as profiling, analyzing, predicting, or scoring algorithms. Automated decisions with legal or significant effects are those that have a material impact on people's lives and it's important to give customers the option to have their data manually processed.
    
7. **Make privacy and data protection agreements with your merchants.**
    
    Data protection agreements or privacy policies represent an agreement about personal data processing and are an important tool for formal and safe data privacy practices. They often include details such as data transfer mechanisms, scope of data processed, legal roles and responsibilities, retention, and definition of terms.
    
8. **Apply retention periods to make sure that personal data isn’t kept for longer than needed.**
    
    Personal data must not be kept longer than necessary for the stated processing purposes. Retaining personal data longer than necessary increases the security risk of unauthorized access or inappropriate processing.
    
9. **Encrypt data at rest and in transit.**
    
    Encrypting data when stored and as it transits various networks helps to prevent bad actors from gaining access to it even if they have access to the application. It also reduces the consequences of unintentionally disclosing the data set to the general public.
    

**Level 2 requirements**:

9. **Encrypt your data backups.**
    
    Data backups can contain personal data and should be treated with the same level of concern and consideration as production data in order to prevent unauthorized access.
    
10. **Keep test and production data separate.**
    
    Strict separation of environments prevents personal data from production from leaking into less secure environments where it could become exposed.
    
11. **Have a data loss prevention strategy.**
    
    A data loss prevention strategy is a combination of technical controls, policies, and standards that protect an organization from the possibility of a bad actor extracting data for nefarious purposes.
    
12. **Limit staff access to protected customer data.**
    
    Limiting staff access to protected customer data minimizes the risk that data will be improperly accessed, exfiltrated, or processed.
    
13. **Require strong passwords for staff accounts.**
    
    Strong password requirements often include minimum length and a mixture of numbers, letters, and special characters.
    
14. **Keep an access log to protected customer data.**
    
    Keeping logs and reviewing them frequently allows an organization to not only keep an audit trail of activity related to data access, but also assess whether their security controls are working effectively.
    
15. **Implement a security incident response policy.**
    
    A security incident response policy helps organizations respond appropriately to security incidents and/or data breaches. These policies often include incident severity scales, roles and responsibilities, escalation paths, evidence collection, and required actions.
    
    
    
Technically the super admin can see it if you build it that way, but under the rules above it shouldn't by default, and this case is the strictest one.

**Why this case is stricter**

That customer has no relationship with Nimbus. They never signed up, accepted your terms, or saw your privacy policy. They shopped at the merchant, and the merchant's store (the controller) is the only party they have a relationship with. Nimbus is a processor holding that data on the merchant's behalf.

That means:

- **Your only authority over the record is the merchant's instruction.** The merchant asked Nimbus to show the data to the merchant, and later to the customer if they join. Nothing covers an admin browsing it.
- **Shopify's rules apply directly.** The data may be used only for your stated purposes, and staff access must be limited and logged. A non-user's record is the clearest case of "personal data you process only for the merchant."
- **The customer has no idea Nimbus holds their data.** If a Nimbus admin views it, there's no consent from the customer and no declared purpose.

**What the admin can and can't see**

|Admin action|Verdict|
|---|---|
|Browse the record by default|No|
|See counts like "1,240 customers imported, sync OK"|Yes (metadata)|
|See sync errors with masked data, e.g. `j***@gmail.com`|Yes|
|View the full record to fix a bug the merchant reported|Only break-glass: merchant request, time-limited, reason recorded, logged|
|Export, analyze, or use for marketing or product analytics|No, unless the merchant's contract explicitly allows it|

**What happens when that customer later joins the mobile app**

- Nimbus becomes a controller for their **mobile account** (login, profile, device), because they now have a direct relationship with you.
- Nimbus is still only a processor for the **merchant-imported transaction data**. Don't merge the two so that admins see everything about them in one view.
- Before the app shows them any merchant data, verify they are that person, for example with email or phone verification that matches the record.
- If they delete their Nimbus account, that doesn't delete the merchant's records in Shopify. Your deletion process needs to separate "remove my Nimbus account" from "remove my data at this merchant", and the second goes through the merchant.

**What to do in the system**

- Mark imported-but-unclaimed customers (e.g. `status = imported`, no `user_id`), and exclude that status from all CMS queries by default.
- Give support a "request access" flow instead of a browse screen. The merchant approves it, access expires after a few hours, and the access log records it.
- Store only the fields you need. If the mobile app only shows transactions, you may not need to import phone or address at all, which also helps with Shopify's minimum-data rule.

I'm not a lawyer, and local privacy law (GDPR, CCPA, and others) adds its own requirements for people who never signed up with you. Raise this exact scenario with a lawyer when they review your DPA.

Shopify has specific rules for this, so I'll check them first.

Yes, delete the merchant-sourced data when the merchant disconnects, and that includes the transactions, whether or not they're linked to a Nimbus user. Linking a customer to a Nimbus account gives Nimbus a relationship with that person, but it doesn't make Nimbus the owner of the merchant's records.

**What the platforms say**

- **Shopify** (App Store apps): 48 hours after a store owner uninstalls your app, Shopify sends a `shop/redact` request so you can erase that store's data from your database. For individual customers, `customers/redact` asks you to delete that customer's data, and you must complete the action within 30 days of the request, unless you're legally required to retain the data. These webhooks are mandatory for apps distributed through the App Store, so a public Nimbus app would be rejected without them.
- **Square**: Square staff on their developer forum listed deleting data if authorization is revoked as something to pay close attention to. Check this against the actual terms, since that was a forum reply.
- **Lightspeed**: the terms I found limit retention to 60 days, unless the merchant expressly permits longer. Confirm this applies to your API version.

**What to do with each type of data**

|Data|On merchant disconnect|
|---|---|
|Imported customers (not Nimbus users)|Delete|
|Imported transactions (linked or unlinked)|Delete, and they disappear from the customer's mobile app|
|The link between a Nimbus user and a merchant customer|Delete (it's meaningless without the record)|
|The customer's Nimbus account (login, profile, device)|Keep, since it's Nimbus-controlled|
|Tokens and API credentials|Revoke and delete immediately|
|Audit logs of who accessed what|Usually keep for a set period. They hold IDs and reasons, not full customer records, so mask or minimize personal data in them|
|Billing records between you and the merchant|Keep as needed for accounting and tax law|

**The mixed case (some transactions linked, some not)**

Treat them the same way. Linked and unlinked transactions came from the same merchant source, so the deletion rule is the same.

For a customer who linked their Nimbus account, the effect is that their mobile app no longer shows transactions from that merchant, while their account and any other merchants' data remain. Tell them before it happens, for example "This merchant disconnected, so their history is no longer available."

A "keep my history" option is risky. If you let customers keep a copy of merchant transactions after the merchant leaves, you'd be holding merchant-sourced data without the merchant's authorization. Only offer it if the merchant agreement allows it, and ask a lawyer first. A safer alternative is to let the customer export their own data while the merchant is still connected.

**Design suggestions**

- **Cascade delete from a single key:** tag every imported row with `merchant_id` and `integration_id`, so one disconnect job removes customers, transactions and links.
- **Short grace period, if any:** you can hide the data immediately and hard-delete after a few days, in case the merchant disconnected by mistake. Keep the window short and well inside the platform deadlines (Shopify's 48 hours, Lightspeed's 60 days), and tell merchants about it in your terms.
- **Backups:** deleted data may survive in backups. Shopify's Level 2 rules require encrypted backups, and you should define how long backups keep deleted data and rotate them out.
- **Reconnect means a fresh import:** if the merchant reconnects, re-import and re-run customer matching and verification. Don't restore from old copies.
- **Log the deletion:** record that the deletion ran, when, and for which merchant, without keeping the deleted personal data.
- **Disconnect vs uninstall:** a merchant might disconnect inside Nimbus without uninstalling the Shopify app, or the other way round. Treat both as triggers, and don't rely on Shopify's webhook alone.

Retention periods and legal holds (for example, tax or dispute records) vary by country, so confirm these with a lawyer when they review your DPA. If you want, I can draft the disconnect-and-purge flow as a step list for your backend team.