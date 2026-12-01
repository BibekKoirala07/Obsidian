## Sale
```js
{
  "data": [
    {
      "_metadata": {
        "complete_open_sequence_id": "string", // Register open/close sequence associated with sale completion.
        "has_unsynced_on_account_payments": true, // Whether on-account payments have not yet been synchronized.
        "market_id": "string", // Market associated with the sale.
        "revenue_recognised": true, // Whether revenue has been recognised.
        "revenue_recognition_feature": true, // Whether revenue recognition functionality is enabled.
        "version": 0, // Version number of the sale.
        "xero_reference": "string" // Reference to the corresponding Xero accounting transaction.
      },
      "adjustments": [
        {
          "adjustment_type": "string", // Type of adjustment applied to the sale.
          "name": "string", // Name of the adjustment.
          "tax_components": [
            {
              "rate_id": "string", // ID of the tax rate applied.
              "total_tax": 0 // Total tax associated with this tax component.
            }
          ],
          "total": 0 // Total adjustment amount.
        }
      ],
      "attributes": [
        "string" // Additional sale attributes.
      ],
      "created_at": "string", // Timestamp when the sale was created.
      "customer_id": "UUID", // ID of the customer associated with the sale (can be null when no customer is associated).
      "date": "string", // Business date/time of the sale.
      "deleted_at": "string", // Timestamp when the sale was deleted (can be null if not deleted).
      "ecom_custom_charges": [
        {
          "name": "string", // Name of the additional e-commerce charge.
          "source_id": "string", // External source reference for the charge.
          "tax_components": [
            {
              "rate_id": "string", // Tax rate identifier.
              "total_tax": "string" // Tax amount for this component.
            }
          ],
          "total": 0, // Charge amount excluding tax.
          "total_incl": 0, // Charge amount including tax.
          "total_tax": 0 // Total tax on the charge.
        }
      ],
      "external_applications": [
        {
          "application_id": "string", // ID of the external application.
          "created_at": "string", // When the external application reference was created.
          "external_id": "string", // ID of the corresponding record in that application.
          "updated_at": "string", // When the external application reference was updated.
          "version": 0 // Version of the external application reference.
        }
      ],
      "id": "UUID", // Unique Lightspeed sale ID.
      "invoice_number": "string", // Invoice number associated with the sale.
      "line_items": [
        {
          "_metadata": {
            "is_price_override": true, // Whether the original product price was manually overridden.
            "is_retail_price_tax_inclusive": true, // Whether the retail price includes tax.
            "sequence": 0, // Sequence/order number of the line item.
            "tax_components": [
              {
                "rate_id": "string", // Applied tax rate ID.
                "total_tax": 0 // Total tax for this component.
              }
            ]
          },
          "attributes": [
            {
              "name": "string", // Attribute name.
              "value": "string" // Attribute value.
            }
          ],
          "customizations": [
            {
              "field_type": "string", // Type of customization field.
              "files": [
                {
                  "filename": "string", // Original filename.
                  "id": "string", // File identifier.
                  "provider": "string", // Storage/file provider.
                  "size": 0 // File size.
                }
              ],
              "id": "string", // Customization identifier.
              "name": "string", // Customization name.
              "value": "string" // Selected or entered customization value.
            }
          ],
          "gift_card_number": "string", // Gift card number if the line item represents a gift card.
          "id": "UUID", // Unique line item ID.
          "note": "string", // Note attached to this particular line item.
          "pricing": {
            "cost": 0, // Cost per unit to the retailer.
            "cost_total": 0, // Total cost for the quantity sold.
            "discount": 0, // Discount per unit.
            "discount_total": 0, // Total discount for the line item.
            "loyalty_amount": 0, // Loyalty amount per unit.
            "loyalty_amount_total": 0, // Total loyalty amount.
            "price": 0, // Selling price per unit.
            "total": 0 // Total line item price.
          },
          "product": {
            "handle": "string", // Product handle/slug.
            "id": "UUID", // Product ID.
            "name": "string", // Product name.
            "sku": "string" // Product SKU.
          },
          "promotions": [
            {
              "amount": 0, // Amount contributed by the promotion.
              "id": "string", // Promotion ID.
              "name": "string", // Promotion name.
              "promo_code": "string", // Promotion code.
              "promo_code_id": "string" // ID of the promotion code.
            }
          ],
          "quantity": 0, // Number of units sold.
          "return": {
            "is_return": true, // Whether this line item is a returned item.
            "reason": "string" // Reason for the return.
          },
          "salesperson_id": "UUID", // ID of the salesperson associated with this line item.
          "source": {
            "register_id": "UUID" // Register associated with this line item.
          },
          "status": "string", // Line item status; check the API enum for all possible values.
          "surcharges": [
            {
              "tax_components": [
                {
                  "rate_id": "string", // Tax rate ID.
                  "total_tax": 0 // Tax amount.
                }
              ],
              "value": 0 // Surcharge amount.
            }
          ],
          "tax": {
            "amount": 0, // Tax amount per unit.
            "id": "UUID", // Tax ID.
            "name": "string", // Tax name, e.g. GST.
            "rate": 0, // Tax percentage/rate.
            "total": 0 // Total tax for this line item.
          }
        }
      ],
      "note": "string", // Note attached to the entire sale.
      "payments": [
        {
          "_metadata": {
            "register_open_sequence_id": "UUID" // Register sequence associated with this payment.
          },
          "amount": 0, // Payment amount.
          "billing_address_id": "UUID", // Billing address associated with the payment.
          "date": "string", // Payment date/time.
          "deleted_at": "string", // Payment deletion timestamp, if deleted.
          "external_applications": [
            {
              "application_id": "string", // External application ID.
              "created_at": "string", // Creation timestamp.
              "external_id": "string", // Corresponding external payment ID.
              "updated_at": "string" // Update timestamp.
            }
          ],
          "external_attributes": [
            {
              "card_last_four_digits": "string", // Last four digits of the card.
              "source": "string", // Payment source.
              "transaction_id": "string", // External payment transaction ID.
              "additionalProp": {} // Additional provider-specific information.
            }
          ],
          "id": "UUID", // Unique payment ID.
          "integrations": [
            {
              "card_last4": "string", // Last four card digits.
              "is_authorized": true, // Whether the payment was authorized.
              "receipt_number": "string", // Payment receipt number.
              "source": {
                "id": "string", // Integration source ID.
                "type": "string" // Integration source type.
              },
              "transaction_id": "string" // External transaction ID.
            }
          ],
          "source": {
            "id": "string", // Payment source ID.
            "outlet_id": "UUID", // Outlet where payment originated.
            "register_id": "UUID" // Register where payment originated.
          },
          "surcharge": {
            "amount": 0, // Payment surcharge amount.
            "rule": "string" // Surcharge rule applied.
          },
          "type": {
            "config_id": "UUID", // Payment type configuration ID.
            "id": "string", // Payment type ID.
            "label": "string", // Display label.
            "name": "string" // Payment method name (e.g., Cash, Card, Account).
          }
        }
      ],
      "receipt_number": "string", // Receipt number generated for the sale.
      "return": {
        "is_return": true, // Whether the entire sale is a return.
        "original_sale_id": "string", // ID of the original sale being returned.
        "return_sale_ids": [
          "string" // IDs of sales associated with returns.
        ]
      },
      "short_code": "string", // Short reference code for the sale.
      "source": {
        "author": {
          "id": "UUID", // ID of the staff member who created the sale.
          "name": "string" // Staff member's name.
        },
        "id": "string", // Source reference ID.
        "outlet_id": "UUID", // Outlet where the sale originated.
        "register_id": "UUID", // Register where the sale originated.
        "type": "string" // Origin type of the sale; check the API enum for possible values.
      },
      "state": "parked", // Sale lifecycle state (e.g., parked, closed, voided; check API enum for full list).
      "taxes": [
        {
          "id": "UUID", // Tax ID.
          "name": "string", // Tax name.
          "rate": 0, // Tax rate.
          "tax": 0 // Tax amount.
        }
      ],
      "totals": {
        "loyalty": 0, // Total loyalty amount applied to the sale.
        "price": 0, // Sale total excluding tax.
        "price_incl_tax": 0, // Sale total including tax.
        "surcharge": 0, // Total surcharge.
        "tax": 0 // Total tax across the sale.
      },
      "updated_at": "string" // Last update timestamp of the sale.
    }
  ],
  "version": {
    "max": 0, // Maximum API/data version represented.
    "min": 0 // Minimum API/data version represented.
  }
}
```

## Lightspeed payment

```js
{
  "merchantId": "673c51b2e2a91d1a7a101001", // our mongoDB
  "integrationId": "673c51b2e2a91d1a7a102001", // our mongoDB
  "externalId": "pay-ls-1001", // unique payment lightspeed id
  "saleExternalId": "sale-ls-5001", // sales Id
  "customerExternalId": "customer-ls-3001", // customer Id for lightspeed
  "registerId": "register-ls-01", // lightspeed register where payment was recorded
  "registerOpenSequenceId": "session-ls-001", // Identifier of the register's opening session.
  "outletId": "outlet-ls-01", // Lightspeed outlet/store identifier
  "retailerPaymentTypeId": "retailer-payment-card-01", // Merchant-configured payment type identifier.
  "paymentTypeId": "2", // Lightspeed system payment type identifier. 1 for CASH
  "name": "Card", // Display name of the payment method. Cash, Card, Visa
  "amount": "100.00", // Amount recorded for this payment, not the total sale. could be null. 
  "paymentDate": "2026-11-18T10:30:00.000Z", // transactionDate
  "lightspeedDeletedAt": null, // Provider deletion timestamp, when present
  "externalAttributes": [],
  "externalApplications": [],
  "surcharge": null, // Payment surcharge information
  "sourceId": null, // Source reference associated with the payment.
  "billingAddressId": null, // Billing address reference.
}

```
### Customers
```js
const customer = {
  // ─── Identity ──────────────────────────────────────────

  id: "CUSTOMER_UUID", // YES: Unique customer ID (UUID).
  customer_code: "Customer-AVIP", // YES: Customer code; can be used for loyalty identification.
  name: "John Doe", // YES: Customer's full/display name.
  first_name: "John", // OPTIONAL: First name.
  last_name: "Doe", // OPTIONAL: Last name.
  company_name: "ABC Company", // OPTIONAL: Company name.

  // ─── Contact information ───────────────────────────────

  email: "john@example.com", // OPTIONAL: Email address.
  phone: "+977-1-5555555", // OPTIONAL: Phone number.
  mobile: "+977-9800000000", // OPTIONAL: Mobile number.
  fax: null, // OPTIONAL: Fax number.
  twitter: null, // OPTIONAL: Twitter handle.
  website: "https://example.com", // OPTIONAL: Website URL.

  // ─── Personal information ──────────────────────────────

  gender: "M", // OPTIONAL: Gender; documented values are M, F, or null.
  date_of_birth: "1998-09-21", // OPTIONAL: Date of birth (date string).

  // ─── Physical address ──────────────────────────────────

  physical_address_1: "Street 1", // OPTIONAL: Physical address, first line.
  physical_address_2: "Apartment 2", // OPTIONAL: Physical address, second line.
  physical_suburb: "Baneshwor", // OPTIONAL: Physical address suburb.
  physical_city: "Kathmandu", // OPTIONAL: Physical address city.
  physical_postcode: "44600", // OPTIONAL: Physical address postal code.
  physical_state: "Bagmati", // OPTIONAL: Physical address state/province.
  physical_country_id: "NP", // OPTIONAL: Physical address country code.

  // ─── Postal address ───────────────────────────────────

  postal_address_1: "Street 1", // OPTIONAL: Postal address, first line.
  postal_address_2: null, // OPTIONAL: Postal address, second line.
  postal_suburb: "Baneshwor", // OPTIONAL: Postal address suburb.
  postal_city: "Kathmandu", // OPTIONAL: Postal address city.
  postal_postcode: "44600", // OPTIONAL: Postal address postal code.
  postal_state: "Bagmati", // OPTIONAL: Postal address state/province.
  postal_country_id: "NP", // OPTIONAL: Postal address country code.

  // ─── Customer group ────────────────────────────────────

  customer_group_id: "CUSTOMER_GROUP_UUID", // OPTIONAL: Primary customer group ID.
  customer_group_ids: [
    "CUSTOMER_GROUP_UUID_1",
    "CUSTOMER_GROUP_UUID_2"
  ], // OPTIONAL: IDs of customer groups associated with this customer.
  // ─── Financial information ─────────────────────────────
  year_to_date: 12500.50, // YES: Customer's year-to-date sales total.
  balance: 500.00, // YES: Customer's outstanding account balance.
  on_account_limit: 1000.00, // OPTIONAL: Maximum permitted on-account balance.
  // ─── Loyalty information ───────────────────────────────
  loyalty_balance: 250.50, // YES: Customer's current loyalty balance.
  enable_loyalty: true, // YES: Whether loyalty is enabled for this customer.
  loyalty_email_sent: false, // YES: Whether the loyalty email has been sent.
  // ─── Communication preferences ────────────────────────
  do_not_email: false, // YES: Whether the customer has opted out of email.
  enable_promotional_sms: false, // YES: Whether the customer has opted in to promotional SMS.
  // ─── Other information ─────────────────────────────────
  note: "Regular customer", // OPTIONAL: Notes about the customer.
  tax_id: "TAX-123456", // OPTIONAL: Customer's tax identification number.
  // ─── Custom fields ─────────────────────────────────────
  custom_field_1: "Custom value 1", // OPTIONAL: First retailer-defined custom field.
  custom_field_2: null, // OPTIONAL: Second retailer-defined custom field.
  custom_field_3: null, // OPTIONAL: Third retailer-defined custom field.
  custom_field_4: null, // OPTIONAL: Fourth retailer-defined custom field.

  // ─── System information ────────────────────────────────

  created_at: "2026-01-15T10:30:00+00:00", // YES: Customer creation timestamp.
  updated_at: "2026-01-20T12:00:00+00:00", // YES: Last update timestamp.
  deleted_at: null, // YES: Deletion timestamp; null if not deleted.
  version: 158291, // YES: Version number; useful for incremental syncing.
  time_until_deletion: null, // OPTIONAL: Time remaining until permanent deletion, when applicable.
};
```

For sales and payment there is no category, there is category for product. and category is merchant classified, one merchant can classify tshirt for clothing but other might do it for apparel. category could be missing, it might change. 

Correct, mate. **Lightspeed Retail X-Series payments do not have a native spending category** such as Groceries, Shopping, Clothing, Food, or Entertainment.

A payment contains information about **how much was paid, when it was paid, and how it was paid**, rather than what the customer purchased.

|Field|Example|Available in payment?|
|---|---|---|
|Payment ID|`payment-001`|Yes|
|Amount|`100.00`|Yes|
|Payment date|`2026-11-18`|Yes|
|Payment method|Card, Cash|Yes|
|Spending category|Clothing, Groceries|**No**|
|Product category|T-shirts, Electronics|**No**|

### **How can Nimbus get a category?**

You have three options:

1. **From Lightspeed products:** Use the parent sale's line items, retrieve their product categories, and derive a category for the payment.
    
2. **From merchant category:** Classify the merchant as Groceries, Retail, Restaurant, etc., and apply that category to purchases at that merchant.
    
3. **From Basiq:** If the payment is reliably matched to a Basiq transaction, use Basiq's available transaction categorization and map it to your Nimbus categories.
    

### **My recommendation for Nimbus**

Since you don't want to process individual products just to get categories, I would recommend **merchant-based categorization as the default**, with Basiq categorization used as an additional signal when available.

For example:

```
{
  "paymentId": "payment-001",
  "amount": "100.00",
  "paymentMethod": "Card",
  "category": "Shopping",
  "categorySource": "MERCHANT_CLASSIFICATION"
}
```

Here, `category` and `categorySource` are **Nimbus-generated fields**, not native Lightspeed payment fields.

One important rule: if a Basiq transaction is matched to a Lightspeed payment, don't automatically assume Basiq's category is correct. Keep the category source and allow for conflicting classifications.

**Bottom line:** Lightspeed payment = no spending category. You must derive the category from the sale's products, the merchant's business type, or a matched Basiq transaction.