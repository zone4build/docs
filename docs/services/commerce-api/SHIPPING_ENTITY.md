# Shipping Entity Documentation

The `Shipping` entity manages delivery methods and shipping costs for orders.

## Schema Definition

### Shipping Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Display name (e.g., "Standard Delivery", "Express Shipping"). |
| `amount` | `number` | Shipping cost (fixed amount or percentage value). |
| `is_global` | `boolean` | Whether this shipping method is available globally (`true`) or region-specific (`false`). |
| `type` | `ShippingType` | Shipping cost calculation type: `fixed`, `percentage`, or `free`. |

### Shipping Types

- **fixed**: Fixed shipping cost (e.g., $5.00)
- **percentage**: Percentage-based shipping cost (e.g., 10% of order total)
- **free**: Free shipping (amount is ignored)

---

## Create Shipping Payload Samples

### Fixed Shipping Cost
```json
{
  "name": "Standard Delivery",
  "amount": 5.00,
  "is_global": true,
  "type": "fixed"
}
```

### Percentage-Based Shipping
```json
{
  "name": "Premium Shipping",
  "amount": 10,
  "is_global": false,
  "type": "percentage"
}
```

### Free Shipping
```json
{
  "name": "Free Delivery",
  "amount": 0,
  "is_global": true,
  "type": "free"
}
```

## Update Shipping Payload Sample

Use this for `PUT /shippings/:id`.

```json
{
  "name": "Express Delivery",
  "amount": 10.00,
  "is_global": false
}
```

## Global vs Regional Shipping

- **Global (`is_global: true`)**: Available for all regions/countries
- **Regional (`is_global: false`)**: Restricted to specific regions (additional region configuration may be required separately)
