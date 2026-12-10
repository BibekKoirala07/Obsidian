# Basiq API — actual responses (wire format)

Real shapes returned by Basiq (from debug logs), written as JS objects.
`//` comments show field meaning + other possible values.

---

## GET /users/{id}/consents
```js
{
  type: "list",                          // always "list"
  size: 1,                               // number of items
  data: [
    {
      type: "consent",
      id: "75978b08-a9ca-412b-b316-40b5e843311c", // uuid
      created: "2026-12-10T09:53:37Z",
      updated: "2026-12-10T10:02:31Z",
      expiryDate: "2026-12-22T10:02:31Z", // CDR consents expire; web connections have none
      origin: "user",                     // other: "admin" / "system" (unverified)
      status: "active",                   // other: "revoked", "expired", "pending"
      purpose: {
        primary: {
          title: "Share your financial data",
          description: "We need to connect to your bank to collect some information about your finances",
        },
        other: null,                      // other: object for secondary purposes
      },
      data: {
        retainData: false,                // other: true
        extendedRetention: false,         // other: true
        initialRetrievalDays: 730,        // how far back transactions are pulled
        organisation: null,               // other: object (business consents)
        permissions: [
          {
            scope: "customer.person.detail",
            // other scopes: "account.basic", "account.detail",
            //               "transaction.detail", "payee.detail"
            required: true,              // other: false (optional permission)
            consented: true,             // other: false (user declined optional one)
            entity: "connection",        // other: "account", "transaction"
            information: {
              name: "Name, occupation, contact details",
              description: "This allows access to personally identifiable information. Specifically your name, occupation, address(es) and contact details.",
              attributeList: [
                "Name",
                "Occupation",
                "Phone",
                "Email address",
                "Mail address",
                "Residential address",
              ],
            },
            purpose: {
              title: "Your Details",
              description: "We need to confirm your identity.",
            },
          },
          {
            scope: "account.basic",
            required: true,
            consented: true,
            entity: "account",
            information: {
              name: "Account name, type and balance",
              description: "This allows access to a list of your accounts and their current balance.",
              attributeList: [
                "Name of account",
                "Account number",
                "Type of account",
                "Account balance",
              ],
            },
            purpose: {
              title: "Account name, type and balance",
              description: "We need to capture your list of accounts.",
            },
          },
          // ...+3 more permissions: account.detail, transaction.detail, payee.detail
        ],
        disclosure: [],                   // other: list of third parties data is disclosed to
      },
      links: {
        self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents/75978b08-a9ca-412b-b316-40b5e843311c",
        consentPolicy: "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1",
        latestConsentPolicy: "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1",
      },
    },
  ],
  links: {
    self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents",
  },
};
```

---

## GET /users/{id}/consents/{consentId}
```
GET /users/{id}/consents/{consentId}  →  403 Forbidden

// Blocked for this account. Cannot fetch a single consent.
// If it worked, it would return one object shaped like data[0] above.
```

---

## GET /users/{id}/connections
```js
{
  type: "list",                          // note: no `size` field here (unlike consents)
  data: [
    {
      type: "connection",
      id: "4801cd3d-2042-4e4e-b326-28130d5e3361",
      status: "active",                  // other: "pending", "invalid"
      createdDate: "2026-12-10T10:34:50Z",
      lastUsed: "2026-12-10T10:34:51Z",
      mfaEnabled: true,                  // false for openbanking
      method: "web",                     // other: "openbanking"
      expiryDate: "",                    // "" for web; ISO date for openbanking
      institution: {
        type: "institution",
        id: "AU00002",                   // AU00000 = Hooli test bank (open banking sandbox)
        links: { self: "https://au-api.basiq.io/institutions/AU00002" },
      },
      links: {
        self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/4801cd3d-2042-4e4e-b326-28130d5e3361",
        accounts: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00002')",
        transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00002')",
        institution: "https://au-api.basiq.io/institutions/AU00002",
      },
    },
    {
      type: "connection",
      id: "1a06b094-04ca-43af-b328-2025bac86a32",
      status: "active",
      createdDate: "2026-12-10T09:53:43Z",
      lastUsed: "2026-12-10T10:02:51Z",
      mfaEnabled: false,
      method: "openbanking",
      expiryDate: "2026-12-22T10:02:31Z",
      institution: {
        type: "institution",
        id: "AU00000",
        links: { self: "https://au-api.basiq.io/institutions/AU00000" },
      },
      links: {
        self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/1a06b094-04ca-43af-b328-2025bac86a32",
        accounts: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00000')",
        transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00000')",
        institution: "https://au-api.basiq.io/institutions/AU00000",
      },
    },
  ],
  links: {
    self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections",
  },
};
```

---

## GET /users/{id}/connections/{connectionId}  (detail)

Same as list item PLUS `profile` and `accounts`, and `links.user`.

### Connection 1 — method "web" (AU00002)
```js
{
  type: "connection",
  id: "4801cd3d-2042-4e4e-b326-28130d5e3361",
  status: "active",
  createdDate: "2026-12-10T10:34:50Z",
  lastUsed: "2026-12-10T10:34:51Z",
  mfaEnabled: true,
  method: "web",
  expiryDate: "",
  profile: {                             // the bank's record of the person
    fullName: "Richard Birtles",
    firstName: "Richard",
    lastName: "Birtles",
    middleName: "",                     // empty string when absent
    phoneNumbers: ["0482000000"],
    emailAddresses: ["r.birtles@tetlerjones.c0m.au"],
    physicalAddresses: [
      {
        addressLine1: "51 Dabinett Road", // can be " " (blank space) as in Gavin's
        addressLine2: null,             // null when absent
        addressLine3: null,
        postcode: "5238",
        city: "Ponde",
        state: "SA",
        country: "Australia",
        countryCode: "AU",
        formattedAddress: "51 Dabinett Rd, Ponde SA 5238, Australia",
      },
    ],
  },
  institution: {
    type: "institution",
    id: "AU00002",
    links: { self: "https://au-api.basiq.io/institutions/AU00002" },
  },
  accounts: {
    type: "list",
    data: [
      {
        type: "account",
        id: "0d70337c-a25a-4f90-9d88-28626ed8400e",
        accountNo: "000001077380",
        name: "My super",
        currency: "AUD",
        class: {
          type: "savings",              // other: "transaction", "credit-card", "loan",
                                        //        "mortgage", "investment", "term-deposit",
                                        //        "travel-card", "foreign"
          product: "Superannuation Plus", // free text from the bank
        },
        balance: "27745.86",            // STRING, not number. Negative = owed (cards/loans)
        availableFunds: "27745.86",     // STRING. Same as balance in sandbox
        lastUpdated: "2026-12-09T13:00:00Z",
        status: "available",            // other: "unavailable"
        links: {
          self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/0d70337c-a25a-4f90-9d88-28626ed8400e",
          transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('0d70337c-a25a-4f90-9d88-28626ed8400e')",
        },
      },
      {
        type: "account",
        id: "410a5c46-e36d-4015-b0da-f1ab1e00a600",
        accountNo: "000001077379",
        name: "Master Account",
        currency: "AUD",
        class: {
          type: "credit-card",
          product: "Master Account",
        },
        balance: "-10532.59",          // negative = owed
        availableFunds: "-10532.59",
        lastUpdated: "2026-12-09T13:00:00Z",
        status: "available",
        links: {
          self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/410a5c46-e36d-4015-b0da-f1ab1e00a600",
          transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('410a5c46-e36d-4015-b0da-f1ab1e00a600')",
        },
      },
      // ...+1 more account: MasterCard (credit-card)
    ],
  },
  links: {
    self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/4801cd3d-2042-4e4e-b326-28130d5e3361",
    accounts: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00002')",
    transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00002')",
    user: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999",
  },
};
```

### Connection 2 — method "openbanking" (AU00000)
```js
{
  type: "connection",
  id: "1a06b094-04ca-43af-b328-2025bac86a32",
  status: "active",
  createdDate: "2026-12-10T09:53:43Z",
  lastUsed: "2026-12-10T10:02:51Z",
  mfaEnabled: false,
  method: "openbanking",
  expiryDate: "2026-12-22T10:02:31Z",
  profile: {
    fullName: "Gavin Belson",
    firstName: "Gavin",
    lastName: "Belson",
    middleName: "",
    phoneNumbers: ["0490000000"],
    emailAddresses: ["gavinbelson@h0tmail.com"],
    physicalAddresses: [
      {
        addressLine1: " ",              // blank space here (not null!)
        addressLine2: null,
        addressLine3: null,
        postcode: "6525",
        city: "Yardarino",
        state: "WA",
        country: "Australia",
        countryCode: "AU",
        formattedAddress: "Yardarino WA 6525, Australia",
      },
    ],
  },
  institution: {
    type: "institution",
    id: "AU00000",
    links: { self: "https://au-api.basiq.io/institutions/AU00000" },
  },
  accounts: {
    type: "list",
    data: [
      {
        type: "account",
        id: "788ef25b-e1ab-4556-9548-cdf12ccf98f7",
        accountNo: "000001002935",
        name: "Savings Account",
        currency: "AUD",
        class: {
          type: "savings",
          product: "Personal Savings Account",
        },
        balance: "12000.00",
        availableFunds: "12000.00",
        lastUpdated: "2026-12-09T13:00:00Z",
        status: "available",
        links: {
          self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/788ef25b-e1ab-4556-9548-cdf12ccf98f7",
          transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('788ef25b-e1ab-4556-9548-cdf12ccf98f7')",
        },
      },
      {
        type: "account",
        id: "93f880b0-f8cb-480a-a82e-4a26980b4a5f",
        accountNo: "000001002955",
        name: "Loan Account",
        currency: "AUD",
        class: {
          type: "loan",
          product: "Personal Loan",
        },
        balance: "-47600.00",          // negative = owed
        availableFunds: "-47600.00",
        lastUpdated: "2026-12-09T13:00:00Z",
        status: "available",
        links: {
          self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/93f880b0-f8cb-480a-a82e-4a26980b4a5f",
          transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('93f880b0-f8cb-480a-a82e-4a26980b4a5f')",
        },
      },
      // ...+2 more accounts: Transaction Account (transaction), Low Fee Credit Card (credit-card)
    ],
  },
  links: {
    self: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/1a06b094-04ca-43af-b328-2025bac86a32",
    accounts: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00000')",
    transactions: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00000')",
    user: "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999",
  },
};
```

---

## GET /events?filter=user.id.eq('...')  (last 7 days, summary)
```js
{
  size: 11,                              // 11 events in last 7 days
  data: [
    {
      id: "d70d86514e067ba214a8f51eca04891476f950c87da2b89a6ba7e21cb9df63b7", // 64-char hash
      eventTypeId: "event",              // BUG: this is e.type, not the real event type.
                                          //      real value = one of the event types below
      created: "2026-12-10T10:34:58Z",
      // eventEntity: missing, links.eventEntity doesn't exist on these events
    },
    { id: "26aaca08b9aca66c3ddf1b31951604176db0281e490f08344d114fb86ae19e2b", eventTypeId: "event", created: "2026-12-10T10:34:51Z" },
    // ...+9 more events (all eventTypeId:"event", same shape)
  ],
};
```

---

## GET /events/types
```js
{
  type: "list",
  count: 15,
  size: 15,
  data: [
    { type: "eventType", id: "consent.created",      description: "when a consent is created",                              links: { self: "https://au-api.basiq.io/events/types/consent.created" } },
    { type: "eventType", id: "consent.updated",      description: "when a consent is updated",                              links: { self: "https://au-api.basiq.io/events/types/consent.updated" } },
    // ...+13 more ids: consent.revoked, consent.reminder, consent.warning, consent.expired,
    //   connection.created, connection.deleted, connection.invalidated, connection.activated,
    //   user.created, user.updated, user.deleted, account.updated, transactions.updated
  ],
  links: {
    self: "https://au-api.basiq.io/events/types",
  },
};
```
