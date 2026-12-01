## **1. What Square data matters for Nimbus?**

| Square resource | What it represents                         | Importance |
| --------------- | ------------------------------------------ | ---------- |
| **Payments**    | Actual payments processed through Square   | Critical   |
| **Orders**      | Items purchased, totals, taxes, discounts  | Critical   |
| **Customers**   | Customer identity and contact information  | Critical   |
| **Refunds**     | Money returned to customers                | Critical   |
| **Locations**   | Store/outlet associated with a transaction | High       |
| **Catalog**     | Products, categories, and product metadata | Optional   |
| **Merchants**   | Connected Square merchant information      | High       |
## Orders
```js

const squareOrder = {
  id: "DdAqB2EA809TH2vfUL6ulwMxM4ZZY", // square Id
  location_id: "LQB78P44W0KCJ", // Square location/store where the order was created. Multiple locations can belong to the same merchant
  customer_id: "6G33C2M1DC7SCWJ0BWB6STHGNM", // can be null
  state: "COMPLETED", // Possible values: OPEN, COMPLETED, CANCELED, DRAFT.
  created_at: "2026-11-09T08:30:07.621Z",  // When Square initially created the order. May differ from the actual payment timestamp.
  updated_at: "2026-11-09T08:30:08.513Z", // When Square last updated the order.
  // Useful for incremental synchronization.
  closed_at: "2026-11-09T08:30:08.526Z",   // When the order was closed. Usually present on completed orders.
  version: 3, // Order version, incremented when the order changes. Useful for detecting updates.
  source: { // Source application used to create the order.Example: Virtual Terminal, Square POS, other integrations.
    name: "Virtual Terminal"
  },
  created_by_team_member_id: "TMUMnXRAbpT5eDUr",// Square team member who created the order. Not the customer ID.
  line_items: [ //items
    {
      uid: "44bbd316-5e10-5d16-c31d-3d470133b3e6", // Unique identifier of this line within the order.
      quantity: "1",

      // Type of item.
      // CUSTOM_AMOUNT means a manually entered amount.
      // ITEM means a catalog-backed item.
      item_type: "CUSTOM_AMOUNT",

      // Unit price before line-level adjustments.
      // Square uses integer minor currency units.
      // 23100 USD cents = $231.00.
      base_price_money: {
        amount: 23100,
        currency: "USD"
      },
      // Gross amount before discounts.
      gross_sales_money: {
        amount: 23100,
        currency: "USD"
      },
      // Tax applied to this line item.
      total_tax_money: {
        amount: 0,
        currency: "USD"
      },
      // Total discount applied to this line item.
      total_discount_money: {
        amount: 0,
        currency: "USD"
      },
      // Final amount for this line item.
      total_money: {
        amount: 23100,
        currency: "USD"
      },
      // Total price associated with item variations.
      variation_total_price_money: {
        amount: 23100,
        currency: "USD"
      },
      // Service charges allocated to this line item.
      total_service_charge_money: {
        amount: 0,
        currency: "USD"
      },
      // Card surcharges allocated to this line item.
      total_card_surcharge_money: {
        amount: 0,
        currency: "USD"
      },
      // Additional item-specific notes.
      // Not reliable for determining transaction category.
      note: "this si escond one for second email",
      // Square pricing exclusion configuration.
      // Empty object in your sample.
      pricing_blocklists: {}
    }
  ],
  // Total tax charged for the entire order.
  total_tax_money: {
    amount: 0,
    currency: "USD"
  },
  // Total discount applied to the order.
  total_discount_money: {
    amount: 0,
    currency: "USD"
  },
  // Total tip associated with the order.
  total_tip_money: {
    amount: 0,
    currency: "USD"
  },
  // Total service charges applied to the order.
  total_service_charge_money: {
    amount: 0,
    currency: "USD"
  },
  // Total card surcharge charged for the order.
  total_card_surcharge_money: {
    amount: 0,
    currency: "USD"
  },
  // Total order amount, including applicable charges.
  // This is the purchase amount, not necessarily
  // the amount of any individual payment.
  total_money: {
    amount: 23100,
    currency: "USD"
  },
  // Amount still owed on this order.
  // Zero means no remaining amount is due.
  net_amount_due_money: {
    amount: 0,
    currency: "USD"
  },
  // Net financial amounts associated with the order.
  // Useful for refunds, returns, and reconciliation.
  net_amounts: {
    total_money: {
      amount: 23100,
      currency: "USD"
    },
    tax_money: {
      amount: 0,
      currency: "USD"
    },
    discount_money: {
      amount: 0,
      currency: "USD"
    },
    tip_money: {
      amount: 0,
      currency: "USD"
    },
    service_charge_money: {
      amount: 0,
      currency: "USD"
    },
    card_surcharge_money: {
      amount: 0,
      currency: "USD"
    }
  },
  // Payment tenders associated with this order.
  // One order may contain multiple tenders.
  // Important for matching Square payments with Basiq.
  tenders: [ // how order was paid
    {
      // Unique identifier for this tender.
      id: "cr9NF95KndQlOmXrzy3pqITFlRFZY",
      // Square location where payment was accepted.
      location_id: "LQB78P44W0KCJ",
      // Legacy transaction reference.
      // In your sample, it matches the order ID.
      // Do not assume this always happens.
      transaction_id: "DdAqB2EA809TH2vfUL6ulwMxM4ZZY",
      // When the tender was created.
      // May differ from order created_at or closed_at.
      created_at: "2026-11-09T08:30:08.264Z",
      // Amount paid using this tender.
      // 23100 cents = $231.00 USD.
      amount_money: {
        amount: 23100,
        currency: "USD"
      },
      // Payment method.
      // Examples: CARD, CASH, OTHER, SQUARE_GIFT_CARD.
      type: "CARD",
      // Associated Square Payment API ID.
      // Use this to fetch the full Payment object.
      payment_id: "cr9NF95KndQlOmXrzy3pqITFlRFZY",
      // Additional payment note.
      note: "this si escond one for second email",
      // Card details, present for card tenders.
      // Not available for every payment type.
      card_details: {
        // Card payment processing state.
        // CAPTURED means the card payment was captured.
        status: "CAPTURED",
        card: {
          // Card network.
          // Examples: VISA, MASTERCARD, AMERICAN_EXPRESS.
          card_brand: "VISA",
          // Last four digits of the card.
          // Useful for payment method display.
          // Not sufficient to identify a customer.
          last_4: "1111",
          // Card expiry month (1-12).
          exp_month: 11,
          // Card expiry year.
          exp_year: 2026,
          // Square-generated card fingerprint.
          // Can help identify repeated use of a card.
          // Must not be used alone to merge customers.
          fingerprint:
            "sq-1-yrrYXfcck5Z3u_yGJjRVpnoWzxwFaI2r2LexazGaamNZk9bmGh-KTVXWo3agzPxK1g",
          // Card funding type.
          // Examples: CREDIT, DEBIT, UNKNOWN.
          card_type: "CREDIT",

          // Whether the card is prepaid.
          // Examples: PREPAID, NOT_PREPAID, UNKNOWN.
          prepaid_type: "NOT_PREPAID",

          // First six digits of card number.
          // Identifies issuer range, not cardholder.
          bin: "411111"
        },

        // How the card information was entered.
        // Examples: KEYED, SWIPED, EMV, CONTACTLESS.
        entry_method: "KEYED"
      }
    }
  ],

  // Automatic pricing settings for this order.
  pricing_options: {
    // Whether eligible discounts are applied automatically.
    auto_apply_discounts: false,
    // Whether applicable taxes are applied automatically.
    auto_apply_taxes: true
  }
};


const order = {
  id: "ORDER_ID", // YES: Unique Square order ID.

  location_id: "LOCATION_ID", // YES: Seller's Square location.

  reference_id: "YOUR_REFERENCE_ID", // OPTIONAL: Your system's order ID.

  source: {
    name: "Square POS" // CONDITIONAL: Latest application/source that modified the order.
  },

  customer_id: "CUSTOMER_ID", // OPTIONAL: Associated Square customer ID. Beta.

  line_items: [
    {
      uid: "LINE_ITEM_UID", // CONDITIONAL: Unique identifier for this line item.
      name: "Coffee", // YES: Product name.
      quantity: "2", // YES: Quantity as a string.
      catalog_object_id: "ITEM_VARIATION_ID", // CONDITIONAL: Catalog item variation ID.
      catalog_version: 123456789, // CONDITIONAL: Catalog version used.
      variation_name: "Large", // CONDITIONAL: Variation name.
      note: "Extra hot", // OPTIONAL: Item-specific note.

      base_price_money: {
        amount: 500, // CONDITIONAL: Original unit price in smallest currency unit.
        currency: "USD" // CONDITIONAL: Currency code.
      },

      modifiers: [], // CONDITIONAL: Selected modifiers/add-ons.

      applied_taxes: [], // CONDITIONAL: Taxes applied to this item.
      applied_discounts: [], // CONDITIONAL: Discounts applied to this item.

      total_money: {
        amount: 1000, // CONDITIONAL: Total line item amount.
        currency: "USD"
      }
    }
  ],

  taxes: [], // CONDITIONAL: Taxes applied to the order.

  discounts: [], // CONDITIONAL: Order-level or line-item discounts.

  service_charges: [], // CONDITIONAL: Additional service charges.

  fulfillments: [
    {
      uid: "FULFILLMENT_UID", // CONDITIONAL: Fulfillment identifier.
      type: "PICKUP", // CONDITIONAL: PICKUP, DELIVERY, SHIPMENT, etc.
      state: "PROPOSED", // CONDITIONAL: Fulfillment status.
      pickup_details: {} // CONDITIONAL: Pickup-specific information.
    }
  ],

  returns: [], // CONDITIONAL: Returned items and related information. Beta.

  return_amounts: {}, // CONDITIONAL: Aggregated returned amounts. Beta.

  net_amounts: {}, // CONDITIONAL: Net amounts after returns. Beta.

  rounding_adjustment: {}, // CONDITIONAL: Cash rounding adjustment. Beta.

  tenders: [], // CONDITIONAL: Payment tenders associated with this order. Beta.
  refunds: [], // CONDITIONAL: Refunds associated with this order.

  metadata: {}, // OPTIONAL: Your custom key-value data. Beta.

  created_at: "2026-12-01T10:00:00Z", // YES: Creation timestamp.

  updated_at: "2026-12-01T10:05:00Z", // CONDITIONAL: Last update timestamp.

  closed_at: "2026-12-01T10:05:00Z", // CONDITIONAL: When order reached a terminal state.

  state: "COMPLETED", // YES: OPEN, COMPLETED, CANCELED.

  version: 1, // CONDITIONAL: Version number; API-created orders.

  total_money: {
    amount: 1000, // YES: Total order amount.
    currency: "USD"
  },

  total_tax_money: {
    amount: 0, // YES: Total tax amount.
    currency: "USD"
  },

  total_discount_money: {
    amount: 0, // YES: Total discount amount.
    currency: "USD"
  },

  total_tip_money: {
    amount: 0, // YES: Total tip amount.
    currency: "USD"
  },

  total_service_charge_money: {
    amount: 0, // YES: Total service charge amount.
    currency: "USD"
  },

  ticket_name: "Table 5", // OPTIONAL: Short order identifier. Beta.

  pricing_options: {}, // CONDITIONAL: Pricing calculation options.

  rewards: [], // CONDITIONAL: Rewards applied to this order. Beta.

  net_amount_due_money: {
    amount: 0, // CONDITIONAL: Remaining amount due after payments.
    currency: "USD"
  }
};

```

## Payment
```js

const squarePayment = {
  created_at: "2026-11-09T08:30:08.264Z",
  // Changes may occur after authorization, capture, or refund.
  updated_at: "2026-11-09T08:30:09.312Z",
  // Original payment amount, in the currency's minor units.
  // USD 23100 cents = $231.00.
  // This excludes any separately recorded tip.
  amount_money: {
    amount: 23100,
    currency: "USD"
  },
  // Current payment lifecycle status.
  // Possible: APPROVED, PENDING, COMPLETED, CANCELED, FAILED.
  // COMPLETED means the payment has completed processing.
  // Nimbus: Use to classify completed payments.
  status: "COMPLETED",
  // Duration Square allows before delayed capture handling.
  // ISO 8601 duration: PT168H = 168 hours (7 days).
  // Relevant primarily to delayed-capture payments.
  // Not the actual payment processing time.
  delay_duration: "PT168H",
  // Source used to fund the payment.
  // Examples: CARD, CASH, EXTERNAL, WALLET, BANK_ACCOUNT.
  // Nimbus: Payment method, not spending category.
  source_type: "CARD",
  // Card-specific payment information.
  // May be absent for non-card payment methods.
  card_details: {
    // Card payment processing status.
    // CAPTURED indicates a captured card payment.
    // Other card states can occur during authorization.
    // Not a replacement for the top-level payment status.
    status: "CAPTURED",
    // Card metadata; does not contain the full card number.
    card: {

      // Payment card network.
      // Examples: VISA, MASTERCARD, AMERICAN_EXPRESS,
      // DISCOVER, JCB, UNIONPAY, OTHER_BRAND.
      card_brand: "VISA",

      // Last four digits of the payment card.
      // Suitable for display: Visa •••• 1111.
      // Not a unique customer or payment identifier.
      last_4: "1111",

      // Card expiration month (1 through 12).
      exp_month: 11,

      // Card expiration year.
      exp_year: 2026,

      // Square-generated fingerprint for this card.
      // Can indicate repeated use of the same card
      // within Square's applicable fingerprinting scope.
      // Nimbus: Do not merge customers or transactions
      // using this fingerprint alone.
      fingerprint:
        "sq-1-yrrYXfcck5Z3u_yGJjRVpnoWzxwFaI2r2LexazGaamNZk9bmGh-KTVXWo3agzPxK1g",

      // Card funding classification.
      // Examples: CREDIT, DEBIT, UNKNOWN.
      card_type: "CREDIT",

      // Whether the card is a prepaid card.
      // Examples: PREPAID, NOT_PREPAID, UNKNOWN.
      prepaid_type: "NOT_PREPAID",

      // Bank Identification Number (BIN).
      // Identifies the card issuer/range.
      // Not the customer's bank account number.
      // Nimbus: Usually unnecessary for transaction display.
      bin: "411111"
    },
    // How card details were captured.
    // KEYED = manually entered.
    // Other examples: SWIPED, EMV, CONTACTLESS,
    // ON_FILE, ECOMMERCE, depending on payment flow.
    entry_method: "KEYED",
    // Card Verification Value check result.
    // CVV_ACCEPTED means the CVV verification passed.
    // Other outcomes include rejected or unavailable.
    cvv_status: "CVV_ACCEPTED",
    // Address Verification Service check result.
    // AVS_ACCEPTED means the address verification passed.
    // Other outcomes include rejected or unavailable.
    avs_status: "AVS_ACCEPTED",
    // Description that may appear on the cardholder's
    // bank statement.
    // Important for merchant-name matching with Basiq.
    // Not guaranteed to match Basiq's final description.
    statement_description: "SQ *DEFAULT TEST ACCOUNT",
    // Card authorization and capture timestamps.
    card_payment_timeline: {
      // When the payment was authorized.
      // Authorization is not necessarily final settlement.
      authorized_at: "2026-11-09T08:30:08.391Z",
      // When Square captured the authorized payment.
      // Useful for payment timing and reconciliation.
      captured_at: "2026-11-09T08:30:08.499Z"
    }
  },
  // Square location where this payment was processed.
  // One merchant can have multiple Square locations.
  // Nimbus: Map to the correct merchant/outlet.
  location_id: "LQB78P44W0KCJ",
  // Associated Square order identifier.
  // Connects the payment to the order and its items.
  // Multiple payments may reference the same order.
  // Can be absent for some payment scenarios.
  // Nimbus: Essential for purchase-level grouping.
  order_id: "DdAqB2EA809TH2vfUL6ulwMxM4ZZY",
  // Square's payment risk assessment.
  // Primarily relevant to fraud/risk processing.
  // Usually unnecessary for customer-facing history.
  risk_evaluation: {
    // When the risk evaluation was generated.
    created_at: "2026-11-09T08:30:08.391Z",
    // Risk classification assigned by Square.
    // Examples: NORMAL, MODERATE, HIGH.
    // Do not interpret as proof of fraud.
    risk_level: "NORMAL"
  }
  // Processing fees charged by Square to the merchant.
  // These are NOT extra amounts paid by the customer.
  // Can contain multiple fee entries.
  processing_fee: [
    {
      // When this fee became effective.
      effective_at: "2026-11-09T10:30:09.000Z",

      // Fee classification.
      // INITIAL = initial processing fee.
      // Other fee types may be returned.
      type: "INITIAL",

      // Fee amount in minor currency units.
      // 824 cents = $8.24 USD.
      // Nimbus: Do not add to customer transaction amount.
      amount_money: {
        amount: 824,
        currency: "USD"
      }
    }
  ],
  // Merchant-entered payment note.
  // Free text; may be empty or absent.
  // Not a reliable identifier or spending category.
  note: "this si escond one for second email",
  // Square customer associated with the payment.
  // Can be absent.
  // Not necessarily the cardholder or Nimbus user.
  // Nimbus: Requires verified customer association.
  customer_id: "6G33C2M1DC7SCWJ0BWB6STHGNM",
  // Total amount associated with this payment,
  // including any applicable tip.
  // Here it equals amount_money because no tip exists.
  // Nimbus: Useful when matching the bank debit amount.
  total_money: {
    amount: 23100,
    currency: "USD"
  },
  // Amount approved for this payment.
  // Can differ from the final captured/total amount
  // in payment flows involving adjustments.
  approved_money: {
    amount: 23100,
    currency: "USD"
  },
  // Square employee associated with the payment.
  // May be absent in other payment flows.
  // Not a customer identifier.
  employee_id: "TMUMnXRAbpT5eDUr",
  // Short receipt reference generated by Square.
  // Useful for displaying or searching receipts.
  // Not a replacement for the unique payment ID.
  receipt_number: "cr9N",
  // URL of the Square-hosted receipt.
  // This sample points to Square Sandbox.
  // Nimbus: Optional receipt-viewing functionality.
  receipt_url:
    "https://squareupsandbox.com/receipt/preview/cr9NF95KndQlOmXrzy3pqITFlRFZY",
  // Action Square takes when delayed capture expires.
  // Example: CANCEL.
  // Relevant mainly to authorization/capture flows.
  // Does not mean this completed payment was canceled.
  delay_action: "CANCEL",
  // Deadline for delayed capture.
  // Not the transaction date or settlement date.
  // Can remain populated on a completed payment.
  delayed_until: "2026-11-16T08:30:08.264Z",
  // Team member associated with the payment.
  // May match employee_id, as it does in this sample.
  team_member_id: "TMUMnXRAbpT5eDUr",
  // Information about the application that created
  // or processed the payment.
  application_details: {

    // Square product responsible for the payment.
    // VIRTUAL_TERMINAL = Square Virtual Terminal.
    // Other Square products/integrations may appear.
    square_product: "VIRTUAL_TERMINAL",

    // Square application identifier.
    // This example is a sandbox application.
    // Not a customer, merchant, or transaction ID.
    application_id:
      "sandbox-sq0idb-BbZvlaIkgSYnVUI4rpSedg"
  },
  // Opaque Square version token for this payment.
  // Used for supported version-aware update operations.
  // Not a timestamp or monetary value.
  // Nimbus: Preserve if needed; don't parse its contents.
  version_token:
    "sDwhN94GH1j44ySL2w6S66xeEFjUzvwXiTIxEnGDmlP6o"
};



const payment = {
  id: "cr9NF95KndQlOmXrzy3pqITFlRFZY", // YES: Unique Square payment ID.
  created_at: "2026-12-01T10:05:00Z", // YES: Payment creation timestamp.
  updated_at: "2026-12-01T10:05:00Z", // YES: Last payment update timestamp.
  amount_money: {
    amount: 1000, // YES: Payment amount, excluding tip.
    currency: "USD"
  },
  tip_money: {
    amount: 0, // CONDITIONAL: Tip amount.
    currency: "USD"
  },
  total_money: {
    amount: 1000, // YES: Payment amount including tip.
    currency: "USD"
  },
  app_fee_money: {
    amount: 0, // OPTIONAL: Application's processing/platform fee.
    currency: "USD"
  },
  source_type: "CARD", // YES: CARD, CASH, BANK_ACCOUNT, WALLET, EXTERNAL, etc.
  card_details: {
    status: "CAPTURED", // CONDITIONAL: Card payment status.
    card: {
      card_brand: "VISA", // CONDITIONAL: Visa, Mastercard, etc.
      last_4: "1234", // CONDITIONAL: Last four digits.
      exp_month: 12, // CONDITIONAL: Expiration month.
      exp_year: 2028, // CONDITIONAL: Expiration year.
      card_type: "CREDIT", // CONDITIONAL: Credit/debit/prepaid.
      fingerprint: "CARD_FINGERPRINT", // CONDITIONAL: Card identifier.
      cardholder_name: "John Doe", // CONDITIONAL: Cardholder name.
      customer_id: "CUSTOMER_ID", // CONDITIONAL: Associated customer.
      merchant_id: "MERCHANT_ID", // CONDITIONAL: Card's merchant ID.
      enabled: true, // CONDITIONAL: Whether card is enabled.
      card_co_brand: "VISA" // CONDITIONAL: Co-brand information.
    },
    entry_method: "CHIP", // CONDITIONAL: How card information was entered.
    cvv_status: "CVV_ACCEPTED", // CONDITIONAL: CVV verification result.
    avs_status: "AVS_ACCEPTED", // CONDITIONAL: Address verification result.
    statement_description: "COFFEE SHOP", // CONDITIONAL: Card statement description.
    auth_result_code: "AUTH_CODE", // CONDITIONAL: Authorization result code.
    application_identifier: "A0000000031010", // CONDITIONAL: EMV application identifier.
    application_name: "VISA CREDIT", // CONDITIONAL: EMV application name.
    verification_method: "SIGNATURE", // CONDITIONAL: Card verification method.
    verification_results: "SUCCESS" // CONDITIONAL: Card verification result.
  },
  cash_details: {}, // CONDITIONAL: Populated for CASH payments.
  bank_account_details: {}, // CONDITIONAL: Populated for BANK_ACCOUNT payments.
  electronic_money_details: {}, // CONDITIONAL: Populated for supported electronic money.
  external_details: {}, // CONDITIONAL: Populated for EXTERNAL payments.
  wallet_details: {}, // CONDITIONAL: Populated for WALLET payments.
  buy_now_pay_later_details: {}, // CONDITIONAL: Populated for BNPL payments.
  square_account_details: {}, // CONDITIONAL: Populated for SQUARE_ACCOUNT payments.
  location_id: "LOCATION_ID", // YES: Square location associated with payment.
  order_id: "ORDER_ID", // CONDITIONAL: Associated Square order ID.
  reference_id: "YOUR_REFERENCE_ID", // OPTIONAL: Your system's reference ID.
  customer_id: "CUSTOMER_ID", // CONDITIONAL: Associated customer ID.
  employee_id: "EMPLOYEE_ID", // OPTIONAL: Deprecated. Use team_member_id.
  team_member_id: "TEAM_MEMBER_ID", // OPTIONAL: Employee/team member who took payment.
  refund_ids: [], // YES: IDs of refunds associated with payment.
  risk_evaluation: {}, // CONDITIONAL: Risk assessment. Beta.
  terminal_checkout_id: "TERMINAL_CHECKOUT_ID", // CONDITIONAL: Associated Terminal checkout. Beta.

  buyer_email_address: "john@example.com", // OPTIONAL: Buyer's email.

  billing_address: {}, // OPTIONAL: Buyer's billing address.

  shipping_address: {}, // OPTIONAL: Buyer's shipping address.

  note: "Coffee purchase", // OPTIONAL: Payment note.

  statement_description_identifier: "COFFEE", // CONDITIONAL: Extra card statement identifier.

  capabilities: [
    "EDIT_AMOUNT_UP",
    "EDIT_AMOUNT_DOWN"
  ], // CONDITIONAL: Actions allowed on this payment.

  receipt_number: "1234", // CONDITIONAL: Receipt number; absent for canceled payments.

  receipt_url: "https://squareup.com/receipt/...", // CONDITIONAL: Populated for COMPLETED payments.

  device_details: {}, // CONDITIONAL: Device that accepted the payment.

  application_details: {} // CONDITIONAL: Application that processed the payment.
};


const paymentDetails = {
  // CASH
  cash_details: {
    buyer_supplied_money: {
      amount: 2000, // CONDITIONAL: Amount physically supplied by buyer.
      currency: "USD" // CONDITIONAL: Currency supplied.
    },
    change_back_money: {
      amount: 1000, // CONDITIONAL: Change returned to buyer.
      currency: "USD" // CONDITIONAL: Currency of change.
    }
  },

  // BANK ACCOUNT
  bank_account_details: {
    bank_name: "Chase Bank", // CONDITIONAL: Name of buyer's bank.
    transfer_type: "ACH", // CONDITIONAL: ACH or UNKNOWN.
    account_ownership_type: "INDIVIDUAL", // CONDITIONAL: INDIVIDUAL, COMPANY, ACCOUNT_TYPE_UNKNOWN.
    fingerprint: "BANK_FINGERPRINT", // CONDITIONAL: Unique bank account identifier.
    country: "US", // CONDITIONAL: Bank account country.
    statement_description: "COFFEE PURCHASE", // CONDITIONAL: Description sent to bank.

    ach_details: {
      routing_number: "123456789", // CONDITIONAL: Bank routing number.
      account_number_suffix: "1234", // CONDITIONAL: Last digits of account number.
      account_type: "CHECKING" // CONDITIONAL: CHECKING, SAVINGS, UNKNOWN.
    },

    errors: [] // CONDITIONAL: Errors encountered during payment.
  },

  // ELECTRONIC MONEY (BETA)
  electronic_money_details: {
    felica_details: {
      // CONDITIONAL: FeliCa-specific payment details.
    }
  },

  // EXTERNAL PAYMENT
  external_details: {
    type: "CHECK", // YES: CHECK, BANK_TRANSFER, OTHER_GIFT_CARD, CRYPTO, SQUARE_CASH, SOCIAL, EXTERNAL, EMONEY, CARD, STORED_BALANCE, FOOD_VOUCHER, OTHER.
    source: "External Payment Provider", // YES: Description of external payment source.
    source_id: "EXTERNAL_SOURCE_ID", // OPTIONAL: ID of originating external payment.
    source_fee_money: {
      amount: 100, // OPTIONAL: Fee charged by external source.
      currency: "USD"
    }
  },

  // DIGITAL WALLET
  wallet_details: {
    status: "CAPTURED", // CONDITIONAL: AUTHORIZED, CAPTURED, VOIDED, FAILED.
    brand: "CASH_APP", // CONDITIONAL: CASH_APP, PAYPAY, ALIPAY, RAKUTEN_PAY, AU_PAY, D_BARAI, MERPAY, WECHAT_PAY, LIGHTNING, UNKNOWN.

    cash_app_details: {
      buyer_full_name: "John Doe", // CONDITIONAL: Cash App account holder's name.
      buyer_country_code: "US", // CONDITIONAL: Account holder's country.
      buyer_cashtag: "$johndoe" // CONDITIONAL: Cash App username.
    },

    lightning_details: {
      payment_url: "https://example.com/invoice" // CONDITIONAL: Lightning payment invoice URL.
    },

    errors: [] // CONDITIONAL: Wallet payment errors.
  },

  // BUY NOW PAY LATER
  buy_now_pay_later_details: {
    // The object represents BNPL payment details.
    // For Afterpay, Square exposes the following detail:
    afterpay_details: {
      email_address: "john@example.com" // CONDITIONAL: Buyer's Afterpay account email.
    }
  },

  // SQUARE ACCOUNT
  square_account_details: {
    payment_source_token: "PAYMENT_SOURCE_TOKEN" // CONDITIONAL: Unique payment source token.
  }
};


```
## Customers
```js
const customer = {
  id: "CUSTOMER_ID", // YES: Unique Square customer ID.
  created_at: "2026-12-01T10:00:00Z", // YES: Customer creation timestamp.

  updated_at: "2026-12-01T10:05:00Z", // YES: Last update timestamp.

  given_name: "John", // OPTIONAL: Customer's first name.

  family_name: "Doe", // OPTIONAL: Customer's last name.

  nickname: "Johnny", // OPTIONAL: Customer's nickname.

  company_name: "ABC Company", // OPTIONAL: Associated business name.

  email_address: "john@example.com", // OPTIONAL: Customer's email address.

  address: {
    address_line_1: "123 Main Street", // CONDITIONAL: Primary street address.
    address_line_2: "Apartment 4", // OPTIONAL: Additional address.
    address_line_3: "Building B", // OPTIONAL: Further address information.
    locality: "New York", // OPTIONAL: City or locality.
    sublocality: "Manhattan", // OPTIONAL: District or sublocality.
    sublocality_2: "Midtown", // OPTIONAL: Additional sublocality.
    sublocality_3: "West Side", // OPTIONAL: Additional sublocality.
    administrative_district_level_1: "NY", // OPTIONAL: State/province.
    administrative_district_level_2: "New York County", // OPTIONAL: County or district.
    administrative_district_level_3: "District 1", // OPTIONAL: Further administrative area.
    postal_code: "10001", // OPTIONAL: ZIP/postal code.
    country: "US", // OPTIONAL: ISO 3166-1 country code.
    first_name: "John", // OPTIONAL: Address recipient's first name.
    last_name: "Doe" // OPTIONAL: Address recipient's last name.
  },

  phone_number: "+12125554240", // OPTIONAL: Customer's phone number.

  birthday: "1998-09-21", // OPTIONAL: Customer's birthday (YYYY-MM-DD).

  reference_id: "YOUR_CUSTOMER_REFERENCE", // OPTIONAL: Your system's customer ID.

  note: "Regular customer", // OPTIONAL: Custom note.

  preferences: {
    email_unsubscribed: false // YES: Whether customer opted out of marketing emails.
  },

  creation_source: "THIRD_PARTY", // YES: How customer profile was created.

  group_ids: [
    "CUSTOMER_GROUP_ID"
  ], // CONDITIONAL: IDs of customer groups.

  segment_ids: [
    "CUSTOMER_SEGMENT_ID"
  ], // CONDITIONAL: IDs of customer segments.

  version: 1, // YES: Square customer profile version.

  tax_ids: {
    eu_vat: "VAT_NUMBER", // CONDITIONAL: EU VAT identification number.
    uk_vat: "UK_VAT_NUMBER" // CONDITIONAL: UK VAT identification number.
  } // CONDITIONAL: Tax identification details; EU/UK sellers only.
};

```

| Method                         | Category source                           | Reliability                         |
| ------------------------------ | ----------------------------------------- | ----------------------------------- |
| Square Catalog                 | Categories assigned to purchased products | High when available                 |
| Square merchant classification | Merchant's business type                  | Broad classification                |
| Basiq                          | Category of a matched bank transaction    | Useful, but requires reconciliation |

Then, if Nimbus later matches that payment with a Basiq transaction that has a category, you can use the Basiq category as an enrichment source.

Alternatively, you can classify the merchant using verified business information.

**My recommendation:** Don't require product-category lookups for every Square payment. Use a category fallback strategy:

**Square Catalog → verified merchant category → matched Basiq category → Uncategorized.**

The ordering between merchant and Basiq categories can be adjusted based on reliability, but never silently treat an inferred category as one supplied directly by Square.