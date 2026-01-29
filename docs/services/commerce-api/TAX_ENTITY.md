# Tax Entity Documentation

The `Tax` entity manages tax calculation rules and rates for orders, supporting both global and location-specific taxation.

## Schema Definition

### Tax Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Tax name (e.g., "VAT", "Sales Tax", "GST"). |
| `rate` | `number` | Tax rate as percentage. |
| `is_global` | `boolean` | Applied globally (`true`) or location-specific (`false`). |
| `country` | `string` | Country code for location-specific tax (e.g., "US"). |
| `state` | `string` | State/province code for location-specific tax (e.g., "CA"). |
| `zip` | `string` | ZIP/postal code for location-specific tax. |
| `city` | `string` | City name for location-specific tax. |
| `priority` | `number` | Tax application order (higher priority first). |
| `on_shipping` | `boolean` | Whether tax applies to shipping costs. |

---

## Create Tax Payload Samples

### Global Tax (VAT)
```json
{
  "name": "VAT",
  "rate": 20,
  "is_global": true,
  "on_shipping": true
}
```

### Country-Specific Tax
```json
{
  "name": "US Sales Tax",
  "rate": 8.5,
  "is_global": false,
  "country": "US",
  "on_shipping": false,
  "priority": 1
}
```

### State-Specific Tax
```json
{
  "name": "California Sales Tax",
  "rate": 7.25,
  "is_global": false,
  "country": "US",
  "state": "CA",
  "on_shipping": false,
  "priority": 2
}
```

### City-Specific Tax
```json
{
  "name": "Los Angeles Local Tax",
  "rate": 2.25,
  "is_global": false,
  "country": "US",
  "state": "CA",
  "city": "Los Angeles",
  "zip": "90210",
  "on_shipping": false,
  "priority": 3
}
```

## Update Tax Payload Sample

Use this for `PUT /taxes/:id`.

```json
{
  "rate": 21,
  "on_shipping": true
}
```

## Tax Application Rules

1. **Priority**: Taxes with higher `priority` values are applied first.
2. **Location Specificity**: More specific taxes (city > state > country > global) typically have higher priority.
3. **Shipping**: If `on_shipping` is `true`, the tax applies to both product total and shipping costs.
4. **Multiple Taxes**: Multiple taxes can be combined based on location matching.
