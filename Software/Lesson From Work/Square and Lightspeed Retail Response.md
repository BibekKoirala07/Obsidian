## Square Merchant - owner email available. 
```js
{
  "merchant": {
    "id": "MLZR0MZWKWDG0",
    "business_name": "Default Test Account",
    "country": "US",
    "language_code": "en-US",
    "currency": "USD",
    "status": "ACTIVE",
    "main_location_id": "LQB78P44W0KCJ",
    "owner_email": "sandbox-merchant+xjlxjhu5cqende159whitohfxnhdc7vr@squareup.com",
    "created_at": "2026-11-09T05:16:26.261Z"
  }
}
```
## Locations - email and phone available in location level
```js
{
  "locations": [
    {
      "id": "LZF2NXQ966MRH",
      "name": "Bhaktapur",
      "address": {
        "address_line_1": "1600 Pennsylvania Ave Nw",
        "locality": "Kathmandu",
        "administrative_district_level_1": "DC",
        "postal_code": "20500",
        "country": "US"
      },
      "timezone": "Etc/UTC",
      "capabilities": [
        "CREDIT_CARD_PROCESSING",
        "AUTOMATIC_TRANSFERS"
      ],
      "status": "ACTIVE",
      "created_at": "2026-12-03T05:56:46.953Z",
      "merchant_id": "MLZR0MZWKWDG0",
      "country": "US",
      "language_code": "en-US",
      "currency": "USD",
      "phone_number": "+1 212-555-0148",
      "business_name": "Test Account Bhaktapur",
      "type": "PHYSICAL",
      "business_hours": {},
      "business_email": "bibek.koirala.ebpearlsone@gmail.com",
      "mcc": "7299"
    },
    {
      "id": "LQB78P44W0KCJ",
      "name": "Default Test Account",
      "address": {
        "address_line_1": "1600 Pennsylvania Ave Nw",
        "locality": "Washington",
        "administrative_district_level_1": "DC",
        "postal_code": "20500",
        "country": "US"
      },
      "timezone": "Etc/UTC",
      "capabilities": [
        "CREDIT_CARD_PROCESSING",
        "AUTOMATIC_TRANSFERS"
      ],
      "status": "ACTIVE",
      "created_at": "2026-11-09T05:16:26.264Z",
      "merchant_id": "MLZR0MZWKWDG0",
      "country": "US",
      "language_code": "en-US",
      "currency": "USD",
      "phone_number": "+1 339-375-6018",
      "business_name": "Changed Test Account to see",
      "type": "PHYSICAL",
      "business_hours": {},
      "business_email": "bibek.koirala.ebpearlsmainone@gmail.com",
      "mcc": "7299"
    },
    {
      "id": "L40SHSE3K5XJS",
      "name": "Laliltpur",
      "address": {
        "address_line_1": "1600 Pennsylvania Ave Nw",
        "locality": "Washington",
        "administrative_district_level_1": "DC",
        "postal_code": "20500",
        "country": "US"
      },
      "timezone": "Etc/UTC",
      "capabilities": [
        "CREDIT_CARD_PROCESSING",
        "AUTOMATIC_TRANSFERS"
      ],
      "status": "ACTIVE",
      "created_at": "2026-12-03T05:57:14.822Z",
      "merchant_id": "MLZR0MZWKWDG0",
      "country": "US",
      "language_code": "en-US",
      "currency": "USD",
      "phone_number": "+1 512-555-0134",
      "business_name": "Default Test Account",
      "type": "PHYSICAL",
      "business_hours": {},
      "business_email": "bibek.koirala.ebpearlslalitpur@gmail.com",
      "mcc": "7299"
    }
  ]
}
```


## Lightspeed Retail - no email and phone at retail level
```js
{
  "data": {
    "id": "02a1177e-2397-11f1-ecbf-ea1b2e92f23e",
    "domain_prefix": "developerdemo6awyu6",
    "store_url": "https://developerdemo6awyu6.retail.lightspeed.app",
    "account_status": "trialing",
    "account_type": "multi-outlet",
    "name": "Developer Demo 6awyu6", // Unique name for retailer
    "version": "57908715196",
    "auto_detect_ls_vertical": null,
    "signup_industry_vertical": "Other",
    "market_segment": "Other retail",
    "market_code": "NZ",
    "discount_product_id": "06aabfee-7e38-11f1-f32a-ea1b307fd304",
    "no_tax_group_id": "06aabfee-7e38-11f1-f32a-ea1b2e9f4132",
    "loyalty": {
      "enabled": false,
      "ratio": null,
      "claim_url": null,
      "send_welcome_email": false,
      "signup_bonus": null,
      "offer_signup_bonus": false
    },
    "has_web_register": true,
    "sku_sequence": {
      "enabled": true,
      "value": 10000
    },
    "require_password_on_user_switch": "greater_privilege",
    "enabled_platform_apps": [],
    "subscription_plan_version": 7,
    "culture": "en-NZ",
    "timezone": "Pacific/Auckland",
    "tax_exclusive": false,
    "country": "NZ",
    "currency": {
      "code": "NZD",
      "symbol": "$",
      "denomination": [0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 50, 100]
    },
    "default_weight_unit": "KG",
    "default_dimensions_unit": "CM",
    "subscription": {
      "state": "trialing",
      "trial_expires_at": "2026-12-27T00:00:00+00:00"
    },
    "store_credit": true,
    "lightspeed_unique_id": null,
    "enabled_integrations": [],
    "gift_cards": {
      "enabled": false,
      "never_enabled": true
    },
    "label_printer_format": "5x1",
    "terms_and_conditions": {
      "accepted": false,
      "terms_version": 1,
      "effective_date": "2018-05-16"
    },
    "register_migration_date": null,
    "disable_onboarding_tour": false,
    "embedded_barcode_option": "none",
    "created_at": "2026-11-27T04:29:49Z",
    "activated_at": null,
    "default_tax_id": "06aabfee-7e38-11f1-f32a-ea1b2ea11e05",
    "create_customer_by_email_receipt": "1",
    "enable_line_item_consolidation": true,
    "cross_location_fulfilment_enabled": true,
    "on_account": {
      "default_limit": null
    },
    "sso_enabled": false,
    "ecwid_onboarding_survey_state": null,
    "restriction_state": null,
    "restriction_state_reason": null
  }
}

// from the real world done
{
  "data": {
    "id": "02a1177e-2397-11f1-ecbf-ea1b2e92f23e",
    "domain_prefix": "developerdemo6awyu6",
    "store_url": "https://developerdemo6awyu6.retail.lightspeed.app",
    "name": "Developer Demo 6awyu6",
    "account_status": "trialing",
    "account_type": "multi-outlet",
    "version": "57749054001",
    "market_code": "NZ",
    "market_segment": "Other retail",
    "signup_industry_vertical": "Other",
    "country": "NZ",
    "culture": "en-NZ",
    "timezone": "Pacific/Auckland",
    "tax_exclusive": false,
    "default_tax_id": "06aabfee-7e38-11f1-f32a-ea1b2ea11e05",
    "no_tax_group_id": "06aabfee-7e38-11f1-f32a-ea1b2e9f4132",
    "discount_product_id": "06aabfee-7e38-11f1-f32a-ea1b307fd304",
    "currency": {
      "code": "NZD",
      "symbol": "$",
      "denomination": [0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 50, 100]
    },
    "default_weight_unit": "KG",
    "default_dimensions_unit": "CM",
    "subscription": {
      "state": "trialing",
      "trial_expires_at": "2026-12-27T00:00:00+00:00"
    },
    "subscription_plan_version": 7,
    "loyalty": {
      "enabled": false,
      "ratio": null,
      "claim_url": null,
      "send_welcome_email": false,
      "signup_bonus": null,
      "offer_signup_bonus": false
    },
    "gift_cards": { "enabled": false, "never_enabled": true },
    "store_credit": true,
    "has_web_register": true,
    "sku_sequence": { "enabled": true, "value": 10000 },
    "enabled_platform_apps": [],
    "enabled_integrations": [],
    "cross_location_fulfilment_enabled": true,
    "enable_line_item_consolidation": true,
    "create_customer_by_email_receipt": "1",
    "on_account": { "default_limit": null },
    "require_password_on_user_switch": "greater_privilege",
    "sso_enabled": false,
    "terms_and_conditions": {
      "accepted": false,
      "terms_version": 1,
      "effective_date": "2018-05-16"
    },
    "embedded_barcode_option": "none",
    "label_printer_format": "5x1",
    "disable_onboarding_tour": false,
    "created_at": "2026-11-27T04:29:49Z",
    "activated_at": null,
    "restriction_state": null,
    "restriction_state_reason": null
  }
}
```

## Lightspeed Outlets - email and phone at outlet available
```js
{
  "data": [
    {
      "id": "06aabfee-7e38-11f1-f32a-ea1b2ea2fe86",
      "name": "Main Outlet",
      "default_tax_id": "06aabfee-7e38-11f1-f32a-ea1b2ea11e05",
      "currency": "NZD",
      "display_prices": "inclusive",
      "time_zone": "Pacific/Auckland",
      "physical_suburb": "",
      "physical_city": "Austin",
      "physical_postcode": "",
      "physical_state": "",
      "email": "bibek.koirala.ebpearlsmainoutlet@gmail.com",
      "phone": "9841158113",
      "deleted_at": null,
      "latitude": "31.4323763",
      "longitude": "-86.9429939",
      "version": 57908715200,
      "physical_address_1": "123 Main Street (or 742 Evergreen Terrace)",
      "physical_address_2": "",
      "physical_country_id": "US",
      "attributes": [
        { "key": "low_stock_warning", "value": "1" },
        { "key": "order_reference", "value": "1" },
        { "key": "order_reference_prefix", "value": "MAI" },
        { "key": "return_reference", "value": "1" },
        { "key": "return_reference_prefix", "value": "MAI" }
      ],
      "currency_symbol": "$"
    },
    {
      "id": "06aabfee-7e38-11f1-f32a-eee3ed73f02b",
      "name": "Sub OUtlet",
      "default_tax_id": "06aabfee-7e38-11f1-f32a-ea1b2ea11e05",
      "currency": "NZD",
      "display_prices": "inclusive",
      "time_zone": "America/New_York",
      "physical_suburb": "",
      "physical_city": "Gold Hill",
      "physical_postcode": "97525",
      "physical_state": "US-OR",
      "email": "bibek.koirala.ebpearlsoutletone@gmail.com",
      "phone": "212-555-0194",
      "deleted_at": null,
      "latitude": "42.4326087",
      "longitude": "-123.0477575",
      "version": 57908715202,
      "physical_address_1": "350 5th Ave",
      "physical_address_2": "",
      "physical_country_id": "US",
      "attributes": [
        { "key": "add_customer_prompt", "value": "1" },
        { "key": "order_reference", "value": "1" },
        { "key": "order_reference_prefix", "value": "SUB" },
        { "key": "return_reference", "value": "1" },
        { "key": "return_reference_prefix", "value": "SUB" }
      ],
      "currency_symbol": "$"
    }
  ],
  "version": {
    "min": 57908715200,
    "max": 57908715202
  }
}
```

## Shopify Shop - We do get email and phone
```js
{
  "memoryLog": {
    "tokenFragment": "vbSIsInQiOjE3OTYyODU5OTI1OTJ9.1a0ca4000daa0b7ecb50785f3daa0af5f1cea30d1ece3b4f776a0fca350c38c2",
    "timestamp": 1796285995,
    "totalLeakedMb": 4.62,
    "thresholdMb": 1,
    "finalMemoryMb": 90.38
  },
  "shopify": {
    "queryParamShop": "fake-store-frviwpfq.myshopify.com",
    "shop": {
      "id": "gid://shopify/Shop/101547114801",
      "name": "Changed Streo",
      "email": "bibek.koirala.ebpearls@gmail.com",
      "contactEmail": "bibek.koirala.ebpearls@gmail.com",
      "description": null,
      "myshopifyDomain": "fake-store-frviwpfq.myshopify.com",
      "url": "https://fake-store-frviwpfq.myshopify.com",
      "primaryDomain": {
        "host": "fake-store-frviwpfq.myshopify.com",
        "url": "https://fake-store-frviwpfq.myshopify.com",
        "sslEnabled": true
      },
      "createdAt": "2026-10-28T09:02:57Z",
      "updatedAt": "2026-12-03T08:11:36Z",
      "currencyCode": "USD",
      "enabledPresentmentCurrencies": ["USD"],
      "currencyFormats": {
        "moneyFormat": "${{amount}}",
        "moneyWithCurrencyFormat": "${{amount}} USD"
      },
      "ianaTimezone": "America/New_York",
      "timezoneAbbreviation": "EST",
      "timezoneOffset": "-0500",
      "unitSystem": "IMPERIAL_SYSTEM",
      "weightUnit": "POUNDS",
      "taxesIncluded": false,
      "taxShipping": false,
      "billingAddress": {
        "address1": null,
        "address2": null,
        "city": null,
        "province": null,
        "provinceCode": null,
        "country": "United States",
        "countryCodeV2": "US",
        "zip": null,
        "phone": "9841158113",
        "company": "",
        "latitude": null,
        "longitude": null,
        "formatted": ["United States"]
      },
      "plan": {
        "displayName": "Basic App Development",
        "partnerDevelopment": true,
        "shopifyPlus": false
      },
      "checkoutApiSupported": true,
      "setupRequired": false,
      "shipsToCountries": ["US"],
      "transactionalSmsDisabled": false,
      "marketingSmsConsentEnabledAtCheckout": false,
      "resourceLimits": {
        "locationLimit": 10,
        "maxProductVariants": 2048,
        "maxProductOptions": 3,
        "redirectLimitReached": false
      },
      "features": {
        "storefront": true,
        "branding": "SHOPIFY",
        "giftCards": true,
        "reports": true,
        "bundles": {
          "eligibleForBundles": true,
          "sellsBundles": false,
          "ineligibilityReason": null
        }
      },
      "paymentSettings": {
        "supportedDigitalWallets": []
      }
    }
  }
}
```