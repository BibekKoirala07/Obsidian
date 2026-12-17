enrich access should be enabled by Basiq. it isn't enabled by default at all. 

Here it is enrich transacton with merchant name. https://api.basiq.io/v2.1/reference/enrich-api-1?utm_source=chatgpt.com
## Institution
Basiq supports different kinds of financial services like banks, Retirement Fund, Credit Union. 
```js
{
  "type": "institution", // could be credit union. 
  "id": "AU01001",
  "name": "National Australia Bank Limited",
  "shortName": "NAB",
  "institutionType": "Bank",
  "country": "Australia",
  "serviceName": "NAB Connect",
  "serviceType": "Personal Banking", // could be Card Access, Business Banking
  "authorization": "user",
  "stage": "live", // beta, alpha
  "status": "operational"
}
```
How the user will be connected to customer will not be decided by basiq but that financial institution.

There are two different way of obtaining financial data. 
- Web connector DDC approach
- Open Banking

Now imagine Bank provides an official API that allows authorised third-party applications to access customer-approved financial information..Open Banking means basiq is able to communicate with bank's official API. In Australia, Open Banking operates under the Consumer Data Right (CDR) framework.
## Authentication
## Users
## Consents
Received GraphQL query 'getCurrentUser'
```
=== CONSENTS ===
{
  "type": "list",
  "size": 1,
  "data": [
    {
      "type": "consent",
      "id": "75978b08-a9ca-412b-b316-40b5e843311c",
      "created": "2026-12-10T09:53:37Z",
      "updated": "2026-12-10T10:02:31Z",
      "expiryDate": "2026-12-22T10:02:31Z",
      "origin": "user",
      "status": "active",
      "purpose": {
        "primary": {
          "title": "Share your financial data",
          "description": "We need to connect to your bank to collect some information about your finances"
        },
        "other": null
      },
      "data": {
        "retainData": false,
        "extendedRetention": false,
        "initialRetrievalDays": 730,
        "organisation": null,
        "permissions": [
          {
            "scope": "customer.person.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Name, occupation, contact details",
              "description": "This allows access to personally identifiable information. Specifically your name, occupation, address(es) and contact details.",
              "attributeList": [
                "Name",
                "Occupation",
                "Phone",
                "Email address",
                "Mail address",
                "Residential address"
              ]
            },
            "purpose": {
              "title": "Your Details",
              "description": "We need to confirm your identity."
            }
          },
          {
            "scope": "account.basic",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account name, type and balance",
              "description": "This allows access to a list of your accounts and their current balance.",
              "attributeList": [
                "Name of account",
                "Account number",
                "Type of account",
                "Account balance"
              ]
            },
            "purpose": {
              "title": "Account name, type and balance",
              "description": "We need to capture your list of accounts."
            }
          },
          {
            "scope": "account.detail",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account numbers and features",
              "description": "This allows access to detailed information of your accounts. It includes basic account information plus account identifiers and product information. It does not include transaction data.",
              "attributeList": [
                "Type of account",
                "Account number",
                "Account holder",
                "Interest rates",
                "Fees",
                "Discounts",
                "Account terms",
                "Account mail address"
              ]
            },
            "purpose": {
              "title": "Account numbers and features",
              "description": "We need to capture your account details."
            }
          },
          {
            "scope": "transaction.detail",
            "required": true,
            "consented": true,
            "entity": "transaction",
            "information": {
              "name": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data.",
              "attributeList": [
                "Incoming and outgoing transactions",
                "Amounts",
                "Dates",
                "Descriptions of transactions",
                "Status of transactions",
                "Type of transactions",
                "Who you have sent money to and received money from"
              ]
            },
            "purpose": {
              "title": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data."
            }
          },
          {
            "scope": "payee.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…).",
              "attributeList": [
                "Names of accounts you have saved",
                "Details of accounts you have saved (BSB, account number…)"
              ]
            },
            "purpose": {
              "title": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…)."
            }
          }
        ],
        "disclosure": []
      },
      "links": {
        "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents/75978b08-a9ca-412b-b316-40b5e843311c",
        "consentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1",
        "latestConsentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1"
      }
    }
  ],
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents"
  }
}

// After consent is removed i got this
Received GraphQL query 'getCurrentUser'

=== CONSENTS ===
{
  "type": "list",
  "size": 1,
  "data": [
    {
      "type": "consent",
      "id": "75978b08-a9ca-412b-b316-40b5e843311c",
      "created": "2026-12-10T09:53:37Z",
      "updated": "2026-12-10T11:33:03Z",
      "expiryDate": "2026-12-22T10:02:31Z",
      "origin": "user",
      "status": "revoked",
      "purpose": {
        "primary": {
          "title": "Share your financial data",
          "description": "We need to connect to your bank to collect some information about your finances"
        },
        "other": null
      },
      "data": {
        "retainData": false,
        "extendedRetention": false,
        "initialRetrievalDays": 730,
        "organisation": null,
        "permissions": [
          {
            "scope": "customer.person.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Name, occupation, contact details",
              "description": "This allows access to personally identifiable information. Specifically your name, occupation, address(es) and contact details.",
              "attributeList": [
                "Name",
                "Occupation",
                "Phone",
                "Email address",
                "Mail address",
                "Residential address"
              ]
            },
            "purpose": {
              "title": "Your Details",
              "description": "We need to confirm your identity."
            }
          },
          {
            "scope": "account.basic",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account name, type and balance",
              "description": "This allows access to a list of your accounts and their current balance.",
              "attributeList": [
                "Name of account",
                "Account number",
                "Type of account",
                "Account balance"
              ]
            },
            "purpose": {
              "title": "Account name, type and balance",
              "description": "We need to capture your list of accounts."
            }
          },
          {
            "scope": "account.detail",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account numbers and features",
              "description": "This allows access to detailed information of your accounts. It includes basic account information plus account identifiers and product information. It does not include transaction data.",
              "attributeList": [
                "Type of account",
                "Account number",
                "Account holder",
                "Interest rates",
                "Fees",
                "Discounts",
                "Account terms",
                "Account mail address"
              ]
            },
            "purpose": {
              "title": "Account numbers and features",
              "description": "We need to capture your account details."
            }
          },
          {
            "scope": "transaction.detail",
            "required": true,
            "consented": true,
            "entity": "transaction",
            "information": {
              "name": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data.",
              "attributeList": [
                "Incoming and outgoing transactions",
                "Amounts",
                "Dates",
                "Descriptions of transactions",
                "Status of transactions",
                "Type of transactions",
                "Who you have sent money to and received money from"
              ]
            },
            "purpose": {
              "title": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data."
            }
          },
          {
            "scope": "payee.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…).",
              "attributeList": [
                "Names of accounts you have saved",
                "Details of accounts you have saved (BSB, account number…)"
              ]
            },
            "purpose": {
              "title": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…)."
            }
          }
        ],
        "disclosure": []
      },
      "revoked": "2026-12-10T11:33:03Z",
      "links": {
        "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents/75978b08-a9ca-412b-b316-40b5e843311c",
        "consentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1",
        "latestConsentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1"
      }
    }
  ],
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents"
  }
}

// After two banks are connected 
Received GraphQL query 'getCurrentUser'

=== CONSENTS ===
{
  "type": "list",
  "size": 2,
  "data": [
    {
      "type": "consent",
      "id": "356655df-d15b-430b-98bb-568a8beffb96",
      "created": "2026-12-10T11:37:27Z",
      "updated": "2026-12-10T11:37:27Z",
      "expiryDate": "2026-12-22T11:37:27Z",
      "origin": "user",
      "status": "active",
      "purpose": {
        "primary": {
          "title": "Share your financial data",
          "description": "We need to connect to your bank to collect some information about your finances"
        },
        "other": null
      },
      "data": {
        "retainData": false,
        "extendedRetention": false,
        "initialRetrievalDays": 730,
        "organisation": null,
        "permissions": [
          {
            "scope": "customer.person.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Name, occupation, contact details",
              "description": "This allows access to personally identifiable information. Specifically your name, occupation, address(es) and contact details.",
              "attributeList": [
                "Name",
                "Occupation",
                "Phone",
                "Email address",
                "Mail address",
                "Residential address"
              ]
            },
            "purpose": {
              "title": "Your Details",
              "description": "We need to confirm your identity."
            }
          },
          {
            "scope": "account.basic",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account name, type and balance",
              "description": "This allows access to a list of your accounts and their current balance.",
              "attributeList": [
                "Name of account",
                "Account number",
                "Type of account",
                "Account balance"
              ]
            },
            "purpose": {
              "title": "Account name, type and balance",
              "description": "We need to capture your list of accounts."
            }
          },
          {
            "scope": "account.detail",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account numbers and features",
              "description": "This allows access to detailed information of your accounts. It includes basic account information plus account identifiers and product information. It does not include transaction data.",
              "attributeList": [
                "Type of account",
                "Account number",
                "Account holder",
                "Interest rates",
                "Fees",
                "Discounts",
                "Account terms",
                "Account mail address"
              ]
            },
            "purpose": {
              "title": "Account numbers and features",
              "description": "We need to capture your account details."
            }
          },
          {
            "scope": "transaction.detail",
            "required": true,
            "consented": true,
            "entity": "transaction",
            "information": {
              "name": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data.",
              "attributeList": [
                "Incoming and outgoing transactions",
                "Amounts",
                "Dates",
                "Descriptions of transactions",
                "Status of transactions",
                "Type of transactions",
                "Who you have sent money to and received money from"
              ]
            },
            "purpose": {
              "title": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data."
            }
          },
          {
            "scope": "payee.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…).",
              "attributeList": [
                "Names of accounts you have saved",
                "Details of accounts you have saved (BSB, account number…)"
              ]
            },
            "purpose": {
              "title": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…)."
            }
          }
        ],
        "disclosure": []
      },
      "links": {
        "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents/356655df-d15b-430b-98bb-568a8beffb96",
        "consentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1",
        "latestConsentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1"
      }
    },
    {
      "type": "consent",
      "id": "75978b08-a9ca-412b-b316-40b5e843311c",
      "created": "2026-12-10T09:53:37Z",
      "updated": "2026-12-10T11:33:03Z",
      "expiryDate": "2026-12-22T10:02:31Z",
      "origin": "user",
      "status": "revoked",
      "purpose": {
        "primary": {
          "title": "Share your financial data",
          "description": "We need to connect to your bank to collect some information about your finances"
        },
        "other": null
      },
      "data": {
        "retainData": false,
        "extendedRetention": false,
        "initialRetrievalDays": 730,
        "organisation": null,
        "permissions": [
          {
            "scope": "customer.person.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Name, occupation, contact details",
              "description": "This allows access to personally identifiable information. Specifically your name, occupation, address(es) and contact details.",
              "attributeList": [
                "Name",
                "Occupation",
                "Phone",
                "Email address",
                "Mail address",
                "Residential address"
              ]
            },
            "purpose": {
              "title": "Your Details",
              "description": "We need to confirm your identity."
            }
          },
          {
            "scope": "account.basic",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account name, type and balance",
              "description": "This allows access to a list of your accounts and their current balance.",
              "attributeList": [
                "Name of account",
                "Account number",
                "Type of account",
                "Account balance"
              ]
            },
            "purpose": {
              "title": "Account name, type and balance",
              "description": "We need to capture your list of accounts."
            }
          },
          {
            "scope": "account.detail",
            "required": true,
            "consented": true,
            "entity": "account",
            "information": {
              "name": "Account numbers and features",
              "description": "This allows access to detailed information of your accounts. It includes basic account information plus account identifiers and product information. It does not include transaction data.",
              "attributeList": [
                "Type of account",
                "Account number",
                "Account holder",
                "Interest rates",
                "Fees",
                "Discounts",
                "Account terms",
                "Account mail address"
              ]
            },
            "purpose": {
              "title": "Account numbers and features",
              "description": "We need to capture your account details."
            }
          },
          {
            "scope": "transaction.detail",
            "required": true,
            "consented": true,
            "entity": "transaction",
            "information": {
              "name": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data.",
              "attributeList": [
                "Incoming and outgoing transactions",
                "Amounts",
                "Dates",
                "Descriptions of transactions",
                "Status of transactions",
                "Type of transactions",
                "Who you have sent money to and received money from"
              ]
            },
            "purpose": {
              "title": "Transaction details",
              "description": "This allows access to transaction data for your accounts. It includes all account transaction data."
            }
          },
          {
            "scope": "payee.detail",
            "required": true,
            "consented": true,
            "entity": "connection",
            "information": {
              "name": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…).",
              "attributeList": [
                "Names of accounts you have saved",
                "Details of accounts you have saved (BSB, account number…)"
              ]
            },
            "purpose": {
              "title": "Saved payees detail",
              "description": "This allows access to a list of accounts you have saved. Specifically their name, description, type and other details (BSB, account number, BPAY CRN, Biller code…)."
            }
          }
        ],
        "disclosure": []
      },
      "revoked": "2026-12-10T11:33:03Z",
      "links": {
        "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents/75978b08-a9ca-412b-b316-40b5e843311c",
        "consentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1",
        "latestConsentPolicy": "https://au-api.basiq.io/policies/3addbfdd-d51e-4f98-9286-57e4e93498b1"
      }
    }
  ],
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/consents"
  }
}
```
## Each Consent
```js
=== CONSENT 75978b08-a9ca-412b-b316-40b5e843311c FAILED ===
Request failed with status code 403

// After two banks was connected

=== CONSENT 356655df-d15b-430b-98bb-568a8beffb96 FAILED ===
Request failed with status code 403

=== CONSENT 75978b08-a9ca-412b-b316-40b5e843311c FAILED ===
Request failed with status code 403
GraphQL query 'getCurrentUser' processed.
```
## Connections
```js
// When no bank was linked
=== CONNECTIONS ===
{
  "type": "list",
  "data": [],
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections"
  }
}

// When two bank were linked. 
{
  "type": "list",
  "data": [
    {
      "type": "connection",
      "id": "4a7aa294-fdc7-492e-a8d0-5418b7aec282",
      "status": "active",
      "createdDate": "2026-12-10T11:37:32Z",
      "lastUsed": "2026-12-10T11:37:54Z",
      "mfaEnabled": false,
      "method": "openbanking",
      "expiryDate": "2026-12-22T11:37:27Z",
      "institution": {
        "type": "institution",
        "id": "AU00000",
        "links": {
          "self": "https://au-api.basiq.io/institutions/AU00000"
        }
      },
      "links": {
        "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/4a7aa294-fdc7-492e-a8d0-5418b7aec282",
        "accounts": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00000')",
        "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00000')",
        "institution": "https://au-api.basiq.io/institutions/AU00000"
      }
    },
    {
      "type": "connection",
      "id": "22b31f65-6460-4ad5-8703-82f49f8982bb",
      "status": "active",
      "createdDate": "2026-12-10T11:38:23Z",
      "lastUsed": "2026-12-10T11:38:24Z",
      "mfaEnabled": true,
      "method": "web",
      "expiryDate": "",
      "institution": {
        "type": "institution",
        "id": "AU00002",
        "links": {
          "self": "https://au-api.basiq.io/institutions/AU00002"
        }
      },
      "links": {
        "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/22b31f65-6460-4ad5-8703-82f49f8982bb",
        "accounts": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00002')",
        "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00002')",
        "institution": "https://au-api.basiq.io/institutions/AU00002"
      }
    }
  ],
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections"
  }
}

```
## Each Connections
```js // with two banks connected. 

=== CONNECTION 4a7aa294-fdc7-492e-a8d0-5418b7aec282 ===
{
  "type": "connection",
  "id": "4a7aa294-fdc7-492e-a8d0-5418b7aec282",
  "status": "active",
  "createdDate": "2026-12-10T11:37:32Z",
  "lastUsed": "2026-12-10T11:37:54Z",
  "mfaEnabled": false,
  "method": "openbanking",
  "expiryDate": "2026-12-22T11:37:27Z",
  "profile": {
    "fullName": "Gavin Belson",
    "firstName": "Gavin",
    "lastName": "Belson",
    "middleName": "",
    "phoneNumbers": [
      "0490000000"
    ],
    "emailAddresses": [
      "gavinbelson@h0tmail.com"
    ],
    "physicalAddresses": [
      {
        "addressLine1": " ",
        "addressLine2": null,
        "addressLine3": null,
        "postcode": "6525",
        "city": "Yardarino",
        "state": "WA",
        "country": "Australia",
        "countryCode": "AU",
        "formattedAddress": "Yardarino WA 6525, Australia"
      }
    ]
  },
  "institution": {
    "type": "institution",
    "id": "AU00000",
    "links": {
      "self": "https://au-api.basiq.io/institutions/AU00000"
    }
  },
  "accounts": {
    "type": "list",
    "data": [
      {
        "type": "account",
        "id": "0d0c8bde-a7bc-40e9-9058-e77f7e77748d",
        "accountNo": "000001004381",
        "name": "Low Fee Credit Card",
        "currency": "AUD",
        "class": {
          "type": "credit-card",
          "product": "Hooli Low Fee Credit Card"
        },
        "balance": "-10532.59",
        "availableFunds": "-10532.59",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/0d0c8bde-a7bc-40e9-9058-e77f7e77748d",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('0d0c8bde-a7bc-40e9-9058-e77f7e77748d')"
        }
      },
      {
        "type": "account",
        "id": "32f25959-59bf-4b0c-83ee-fc023bebb2fc",
        "accountNo": "000001002955",
        "name": "Loan Account",
        "currency": "AUD",
        "class": {
          "type": "loan",
          "product": "Personal Loan"
        },
        "balance": "-47600.00",
        "availableFunds": "-47600.00",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/32f25959-59bf-4b0c-83ee-fc023bebb2fc",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('32f25959-59bf-4b0c-83ee-fc023bebb2fc')"
        }
      },
      {
        "type": "account",
        "id": "72f3ace4-a983-429c-9a18-28c85099177f",
        "accountNo": "000001000002",
        "name": "Transaction Account",
        "currency": "AUD",
        "class": {
          "type": "transaction",
          "product": "Cheque Account"
        },
        "balance": "10269.86",
        "availableFunds": "10269.86",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/72f3ace4-a983-429c-9a18-28c85099177f",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('72f3ace4-a983-429c-9a18-28c85099177f')"
        }
      },
      {
        "type": "account",
        "id": "fe86fa28-fc39-4448-a067-efdebd64b108",
        "accountNo": "000001002935",
        "name": "Savings Account",
        "currency": "AUD",
        "class": {
          "type": "savings",
          "product": "Personal Savings Account"
        },
        "balance": "12000.00",
        "availableFunds": "12000.00",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/fe86fa28-fc39-4448-a067-efdebd64b108",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('fe86fa28-fc39-4448-a067-efdebd64b108')"
        }
      }
    ]
  },
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/4a7aa294-fdc7-492e-a8d0-5418b7aec282",
    "accounts": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00000')",
    "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00000')",
    "user": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999"
  }
}

=== CONNECTION 22b31f65-6460-4ad5-8703-82f49f8982bb ===
{
  "type": "connection",
  "id": "22b31f65-6460-4ad5-8703-82f49f8982bb",
  "status": "active",
  "createdDate": "2026-12-10T11:38:23Z",
  "lastUsed": "2026-12-10T11:38:24Z",
  "mfaEnabled": true,
  "method": "web",
  "expiryDate": "",
  "profile": {
    "fullName": "Richard Birtles",
    "firstName": "Richard",
    "lastName": "Birtles",
    "middleName": "",
    "phoneNumbers": [
      "0482000000"
    ],
    "emailAddresses": [
      "r.birtles@tetlerjones.c0m.au"
    ],
    "physicalAddresses": [
      {
        "addressLine1": "51 Dabinett Road",
        "addressLine2": null,
        "addressLine3": null,
        "postcode": "5238",
        "city": "Ponde",
        "state": "SA",
        "country": "Australia",
        "countryCode": "AU",
        "formattedAddress": "51 Dabinett Rd, Ponde SA 5238, Australia"
      }
    ]
  },
  "institution": {
    "type": "institution",
    "id": "AU00002",
    "links": {
      "self": "https://au-api.basiq.io/institutions/AU00002"
    }
  },
  "accounts": {
    "type": "list",
    "data": [
      {
        "type": "account",
        "id": "5adfb507-6ebc-4b3a-b191-bd3a92f1eb2b",
        "accountNo": "000001077379",
        "name": "Master Account",
        "currency": "AUD",
        "class": {
          "type": "credit-card",
          "product": "Master Account"
        },
        "balance": "-10532.59",
        "availableFunds": "-10532.59",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/5adfb507-6ebc-4b3a-b191-bd3a92f1eb2b",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('5adfb507-6ebc-4b3a-b191-bd3a92f1eb2b')"
        }
      },
      {
        "type": "account",
        "id": "69509ce5-471c-40f0-ae79-d8dddf0495a7",
        "accountNo": "000001077381",
        "name": "MasterCard",
        "currency": "AUD",
        "class": {
          "type": "credit-card",
          "product": "MasterCard"
        },
        "balance": "7163.25",
        "availableFunds": "7163.25",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/69509ce5-471c-40f0-ae79-d8dddf0495a7",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('69509ce5-471c-40f0-ae79-d8dddf0495a7')"
        }
      },
      {
        "type": "account",
        "id": "8290c55b-056e-4396-a078-7dc5b667c6fd",
        "accountNo": "000001077380",
        "name": "My super",
        "currency": "AUD",
        "class": {
          "type": "savings",
          "product": "Superannuation Plus"
        },
        "balance": "27745.86",
        "availableFunds": "27745.86",
        "lastUpdated": "2026-12-09T13:00:00Z",
        "status": "available",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts/8290c55b-056e-4396-a078-7dc5b667c6fd",
          "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=account.id.eq('8290c55b-056e-4396-a078-7dc5b667c6fd')"
        }
      }
    ]
  },
  "links": {
    "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/22b31f65-6460-4ad5-8703-82f49f8982bb",
    "accounts": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/accounts?filter=institution.id.eq('AU00002')",
    "transactions": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=institution.id.eq('AU00002')",
    "user": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999"
  }
}
GraphQL query 'getCurrentUser' processed.
[Nest] 271709  - 12/10/2026, 5:32:46 PM     LOG [MemoryInterceptor] Memory Leaked: [GraphQL] Operation: GetCurrentUser, Total Leaked:10.47 MB, Threshold is 1 MB
Final Memory: 139.74 MB

```
## Jobs
## Accounts
## Events
List all the events that took place. 
```js // one example only
 {
      "type": "event",
      "id": "d70d86514e067ba214a8f51eca04891476f950c87da2b89a6ba7e21cb9df63b7",
      "createdDate": "2026-12-10T10:34:58Z",
      "entity": "transactions",
      "eventType": "updated",
      "userId": "7af6e09f-07f3-4842-8b11-a63d86402999",
      "dataRef": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions",
      "data": {
        "connection": {
          "id": "4801cd3d-2042-4e4e-b326-28130d5e3361",
          "links": {
            "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/connections/4801cd3d-2042-4e4e-b326-28130d5e3361"
          },
          "type": "connection"
        },
        "count": "554",
        "links": {
          "self": "https://au-api.basiq.io/users/7af6e09f-07f3-4842-8b11-a63d86402999/transactions?filter=connection.id.eq('4801cd3d-2042-4e4e-b326-28130d5e3361')"
        },
        "type": "transactions"
      },
      "links": {
        "self": "https://au-api.basiq.io/events/d70d86514e067ba214a8f51eca04891476f950c87da2b89a6ba7e21cb9df63b7"
      }
    },
```
## Events Types
Returns a list of event types.
## Transactions
```js
- ✅ always present
- ⚠️ key present but the value can be null or empty
- ❓ optional, the key may be missing entirely

{
✅ "type": "list",
✅ "count": 100, // total in this list (verify: this page vs all pages)
✅ "size": 500, // max allowed per page
✅ "data": [
    {
✅    "type": "transaction", // transactions always
✅    "id": "d3de1ca1", // id of transaction
✅    "status": "posted", // posted | pending, pending becomes posted later
✅    "description": "string", // supplied by financial institution
⚠️    "reference": "string", // not guaranteed to identify the merchants
✅    "amount": "123.12",
✅    "currency": "AUD",
⚠️    "balance": "123.12", // account balance after transaction is applied, some banks don't supply it
✅    "direction": "debit", // debit | credit
✅    "class": "payment", // what kind of financial activity it was (see tables below)

      // ---- class table ----
      // payment         | A payment for goods or services          | Paying at a restaurant
      // transfer        | Money moved between accounts             | Transferring $500 to savings
      // cash-withdrawal | Cash withdrawn                           | ATM withdrawal
      // bank-fee        | Fee charged by the bank                  | Monthly account fee
      // loan-interest   | Interest charged on a loan               | Monthly loan interest
      // direct-credit   | Money deposited directly into an account | Salary payment
      // refund          | Money returned from a previous purchase  | Refund from Amazon

✅    "account": "d3de1ca1", // particular bank account, could be savings also
✅    "institution": "AU00000", // bank
✅    "connection": "d3de1ca1", // a linked banking connection
⚠️    "transactionDate": null, // when customer made the transaction, could be null
❓    "paymentDetails": { // how payment was done, only present for some transactions
❓      "bpay": { // BPAY payments only
❓        "billerCode": "string", // identifies the company
❓        "billerName": "string", // company name
❓        "crn": "string" // customer reference number
      },
❓      "apcaNumber": "string" // direct debit originator ID
    },
✅    "postDate": "2018-11-02T00:00:00Z", // when bank recorded the transaction, could be days after transactionDate (verify for pending)
⚠️    "subClass": { // more detailed view of class, can be null, only for payment
⚠️      "code": 722,
⚠️      "title": "Cafes and Restaurants"
    },
❓    "enrich": { // whole block can be missing or partial
❓      "location": { // not always available
❓        "country": "Australia",
❓        "formattedAddress": "1/39 E Esplanade, Manly NSW 2095",
❓        "geometry": {
❓          "lat": "-33.79988520000001",
❓          "lng": "151.2858021"
        },
❓        "postalCode": "2095",
❓        "route": "E Esplanade",
❓        "routeNo": "29",
❓        "state": "NSW",
❓        "suburb": "Manly"
      },
❓      "cleanDescription": "string", // clean version of description above. Bank descriptions are often messy: unnecessary spaces, abbreviated names, terminal identifiers, transaction references, location codes.
❓      "tags": [
        "conduct:dishonour" // tag_name:tag_value
        // tag_name could be card, conduct, governmentPayment, income, liability, mortgage and even third party tags such as apple pay, google, paypal and so on
      ],
❓      "merchant": {
❓        "id": "ae4a051c-4791-11e8-8750-0a87c0279fe8", // identifier for the merchant
❓        "businessName": "Garfish Manly", // trimmed by banks. 
❓        "ABN": "90065628864", // not every merchant has one
❓        "logoMaster": "https://enrich-enrichmerchantslogobucket-x62p53eh5ld9.s3-ap-southeast-2.amazonaws.com/officeworks-master.png", // merchant main logo
❓        "logoThumb": "https://enrich-enrichmerchantslogobucket-x62p53eh5ld9.s3-ap-southeast-2.amazonaws.com/officeworks-thumb.png", // smaller logo image
❓        "phoneNumber": {
❓          "international": "+61 2 9977 0707",
❓          "local": "(02) 9977 0707"
        },
❓        "website": "http://garfish.com.au/garfish-manly/"
      },
❓      "category": {
❓        "matchType": "merchantfull",
❓        "matchScore": "1.0", // match confidence, 1.0 = highest
❓        "mcc": {
❓          "code": "txMccCode-25028",
⚠️          "title": "" // can be empty
        },
❓        "anzsic": {
❓          "division": {
❓            "title": "Accommodation and Food Services",
❓            "code": "H"
          },
❓          "subdivision": {
❓            "code": "45",
❓            "title": "Food and Beverage Services"
          },
❓          "group": {
❓            "code": "451",
❓            "title": "Cafes, Restaurants and Takeaway Food Services"
          },
❓          "class": {
❓            "title": "Cafes and Restaurants",
❓            "code": "4511"
          },
❓          "subclass": {
❓            "title": "Cafes and Restaurants",
❓            "code": "451100"
          }
        }
      }
    },
✅    "links": {
✅      "account": "https://au-api.basiq.io/users/6a52015e/accounts/31eb30a0",
✅      "institution": "https://au-api.basiq.io/institutions/AU00000",
✅      "self": "https://au-api.basiq.io/users/6a52015e/transactions/2082c765"
    }
  }
],
✅ "links": { // navigation links including pagination
✅   "self": "https://au-api.basiq.io/users/ea3a81/transactions",
❓   "next": "https://au-api.basiq.io/users/6a52015e/transactions?next=bf1ec9d4" // only when more pages exist
  }
}
```

`direction`
Is money coming in or going out?
`class`
What financial activity happened?
`subClass`
What more specific transaction type is this?
`category`
What industry or spending category does it belong to?
`merchant`
Which business received or sent the money?

before learning category, we need to understand MCC and ANZSIC.
MCC is used in card payment system. It ia about classification of business into industries based on type of goods or service they provide. 
like 5411 = Gorcery
5812 = Restaurants. 

Suppose a customer purchases something from McDonalds. Payment network may classify merchant as a restaurant using MCC. So a standard. but not every transaction comes with MCC. A bank purchase might not have MCC or bank transfer might not or what else right. 

ANZSIC is industry classification used in Australia, It provides a hierachy.

Basiq's Enrich documentation explains that the service first classifies the financial transaction, then derives merchant, location and industry categorization where applicable.

So never make category mandatory in table. 
## Enrich
## Webhooks
## Affordability
## Production
CDR is Australia's regulatory framework that allows consumers to securely share their financial data with accredited or authorized organizations.

For example:
1. A customer wants to connect their Commonwealth Bank account to your application.
2. Your application uses Basiq to initiate the connection.
3. Basiq facilitates access to the customer's banking data.
4. The data is retrieved under Australia's CDR requirements.

But because this involves sensitive financial information, your organization's infrastructure and security practices must satisfy the applicable requirements.

The security assessment examines things like:
- How you store sensitive customer information.
- Encryption at rest and in transit.
- Authentication and authorization.
- API security.
- Access controls.
- Logging and monitoring.
- Incident response procedures.
- Infrastructure and cloud security.

Think of MSA as the formal contract between your organization and Basiq.

It establishes things like:

- Commercial terms.
- Responsibilities of each party.
- Data handling obligations.
- Liability.
- Service availability.
- Legal obligations.

You can think of it this way:

CDR Security Assessment = Are your systems sufficiently secure?

MSA = Are both organizations legally and commercially agreeing to work together?

#### 3. CDR Setup

This is where regulatory approval comes into play.

Basiq works with the ACCC (Australian Competition and Consumer Commission) to establish your CDR access.

The important distinction:

Basiq being integrated into your application does not automatically mean your organization is authorized to access live CDR data.

There are regulatory requirements that must be satisfied.

The ACCC is involved in Australia's CDR regulatory framework, including accreditation and authorization arrangements.

Don't assume that completing Basiq's security assessment automatically makes your company a CDR-accredited organization.

My recommendation: Since you're implementing Basiq as a backend developer, ask your team whether the MSA, security assessment, and CDR setup are already underway. Meanwhile, continue building and testing your transaction synchronization pipeline using sandbox data.
## Pricing
I'll read that as: what does it mean for you, in plain terms. One caution first: I can't verify that text. Some of it matches what I found on Basiq's pricing pages (the $0.50 and $0.25 per user, the $250 startup plan, billing per user, not per connection). Other parts I didn't find, namely the sandbox caps (500 connections, 100 enrichment requests a month), the $2,000 to $3,500 platform fee, and the 12-month contract. Treat those as unconfirmed until Basiq says so.

**In plain terms**

| Stage                              | What you pay                                                                                                                                                          |
| ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Building and testing (sandbox)** | $0. Per that text, there's a free tier that even includes 100 Enrich requests a month.                                                                                |
| **Startup program**                | About $250/month for up to 6 months, if you qualify (small, new company, under 250 users)                                                                             |
| **Production**                     | A fixed platform fee (the text says it could be $2,000+/month, but it's "quoted on contact"), plus $0.50 per user/month, plus $0.25 per user/month if you want Enrich |

For example, with 200 users on Enrich in production, usage is 200 × $0.75 = $150/month. The platform fee would be most of your bill, so ask what it is before you plan around Basiq.

**What it means for you right now**

1. You're in sandbox, which is free. You don't need to pay anything to test.
2. If that text is right and the free sandbox includes 100 Enrich requests a month, that's good news, because Basiq may be willing to enable Enrich on your sandbox apps at no cost. That's why your request to them is worth sending.
3. You don't need to decide anything about production pricing today.

**Add this to your message to Basiq**

> Does the sandbox plan include Enrich requests (I've seen 100/month mentioned)? If so, please enable it on my sandbox applications. Also, what is the platform access fee and the minimum contract term for production?

That one message gets you Enrich on sandbox and the real production numbers, so you're not relying on my summaries or on that pasted text.

**Meanwhile**

If you meant something different by "make it understand me" (for example, writing the message to Basiq in your own words), tell me and I'll do that instead.

So for 50 customers who each connect a bank, production would be 50 users × $0.50 = $25/month, plus $0.25 each ($12.50) with Enrich.


### Events
###### consent.created
```js
{
  "eventId": "144916f6ed9b2a5ddacf7ede8bf15a3e50b36ce1d1de2989b92c83a5313e0521",
  "eventTypeId": "consent.created",
  "links": {
    "event": "https://au-api.basiq.io/events/144916f6ed9b2a5ddacf7ede8bf15a3e50b36ce1d1de2989b92c83a5313e0521",
    "eventEntity": "https://au-api.basiq.io/users/f3f6ed4b-a91c-4a28-aa17-35148ca835fa/consents/d1cf25d3-27ed-4480-8e41-46c6620b35fc"
  }
}
```
###### Connection.Created
```js
{
  "eventId": "fb4e3d9c9fd154889feae3213ea3ac46808abc9dbb271b301237f6bf2c23be78",
  "eventTypeId": "connection.created",
  "links": {
    "event": "https://au-api.basiq.io/events/fb4e3d9c9fd154889feae3213ea3ac46808abc9dbb271b301237f6bf2c23be78",
    "eventEntity": "https://au-api.basiq.io/users/f3f6ed4b-a91c-4a28-aa17-35148ca835fa/connections/27800068-bbb9-4c8a-80f1-27c6c9f922be"
  }
}

```
###### connection.deleted
```js
  {
    "eventId": "b3cfe3302b0ce543fdc2ee91fa14ec4ebce060b92d01b09cc4c68886f0b3563a",
    "eventTypeId": "connection.deleted",
    "links": {
      "event": "https://au-api.basiq.io/events/b3cfe3302b0ce543fdc2ee91fa14ec4ebce060b92d01b09cc4c68886f0b3563a",
      "eventEntity": "https://au-api.basiq.io/users/f3f6ed4b-a91c-4a28-aa17-35148ca835fa/connections/7534b0dc-a7b9-4eaa-808f-102740659ee4"
    }
  }
```
###### Consent.revoked
```js
  {
    "eventId": "999dc298a2651d2084c784ebec1bec8eeb367dbcbaa9929ee390109c499a6c52",
    "eventTypeId": "consent.revoked",
    "links": {
      "event": "https://au-api.basiq.io/events/999dc298a2651d2084c784ebec1bec8eeb367dbcbaa9929ee390109c499a6c52",
      "eventEntity": "https://au-api.basiq.io/users/f3f6ed4b-a91c-4a28-aa17-35148ca835fa/consents/a8d841d4-6b15-40a6-a89-d995049a07e7"
    }
  }
```

The Basiq sandbox ==lets you simulate Consumer Data Right (CDR) Open Banking connections, consent flows, and API calls without using real consumer financial data==, which you can explore further on the [Basiq API Frequently Asked Questions](https://api.basiq.io/docs/frequently-asked-questions). [[1](https://api.basiq.io/docs/frequently-asked-questions)]

Key Details for Testing CDR Connections in Basiq

- **Simulated Data & Flows:** Test user interactions, API calls, and response scenarios (such as transaction history, pending/posted items, and permitted financial fields) using mock/test bank flows rather than live data. [[1](https://apps.odoo.com/apps/modules/18.0/cr_basiq_bank_statement_sync), [2](https://api.basiq.io/docs/frequently-asked-questions)]

- **Consent & Access Models:** Open Banking under CDR relies on consumer authorisation through a consent portal and supports access arrangements like Principal Representative Model (PRM), Sponsor Affiliate (SA), Outsourced Service Provider (OSP), and Trusted Advisor (TA). [[1](https://www.basiq.io/guides/basiq-enabling-open-banking.pdf), [2](https://api.basiq.io/docs/frequently-asked-questions), [3](https://apps.odoo.com/apps/modules/18.0/cr_basiq_bank_statement_sync)]

- **Business Accounts via CDR:** Sharing accounts owned by business entities (sole traders, partnerships, companies, trusts) is opt-in under CDR and requires online banking enablement plus authority granted by controlling parties/directors to select the business profile during the bank's data-sharing flow. [[1](https://api.basiq.io/docs/connecting-business-accounts-via-cdr)]

- **Connection Limits & Behaviour:** Per the platform guide, data retrieval can be done up to 20 times per day per consumer, and multi-account linking/reauthorisation on an already-connected institution matters because CDR rules only allow one active CDR connection per institution. [[1](https://reconcile-help.zoneandco.com/hc/en-us/articles/59238168970267-Release-5-31-2), [2](https://www.basiq.io/guides/basiq-enabling-open-banking.pdf)]

Review the [Basiq Open Banking Guide](https://www.basiq.io/guides/basiq-enabling-open-banking.pdf) for CDR access models and connection limits, and check the [Basiq Business CDR Connection Guide](https://api.basiq.io/docs/connecting-business-accounts-via-cdr) for business entity authorisation steps. [[1](https://www.basiq.io/guides/basiq-enabling-open-banking.pdf), [2](https://api.basiq.io/docs/connecting-business-accounts-via-cdr)]

If you tell me **what you are trying to set up or debug** (such as consent UI flow, test bank login/persona details, business account sharing, or a specific API error), I can give you targeted steps for that scenario.