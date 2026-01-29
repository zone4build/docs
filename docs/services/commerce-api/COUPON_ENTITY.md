# Coupon Entity Documentation

The `Coupon` entity manages discount codes for orders, supporting multiple discount types and temporal validity rules.

## Schema Definition

### Coupon Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `code` | `string` | Unique coupon code (e.g., "SAVE20", "FREESHIP"). |
| `description` | `string` | Optional description of the coupon offer. |
| `type` | `CouponType` | Discount type: `fixed`, `percentage`, or `free_shipping`. |
| `amount` | `number` | Discount value (percentage 1-100 or fixed amount). |
| `is_valid` | `boolean` | Manual toggle to enable/disable coupon. |
| `active_from` | `string` | ISO 8601 datetime when coupon becomes active. |
| `expire_at` | `string` | ISO 8601 datetime when coupon expires. |
| `image` | `Attachment` | Optional promotional image for the coupon. |

### Coupon Types

- **fixed**: Fixed amount discount (e.g., $10 off)
- **percentage**: Percentage-based discount (e.g., 20% off)
- **free_shipping**: Free delivery (amount is ignored)

---

## Create Coupon Payload Samples

### Fixed Amount Coupon
```json
{
  "code": "SAVE10",
  "description": "Get $10 off your order",
  "type": "fixed",
  "amount": 10.00,
  "is_valid": true,
  "active_from": "2024-01-01T00:00:00Z",
  "expire_at": "2024-12-31T23:59:59Z"
}
```

### Percentage Coupon
```json
{
  "code": "SAVE20",
  "description": "Get 20% off your order",
  "type": "percentage",
  "amount": 20,
  "is_valid": true,
  "active_from": "2024-01-01T00:00:00Z",
  "expire_at": "2024-12-31T23:59:59Z"
}
```

### Free Shipping Coupon
```json
{
  "code": "FREESHIP",
  "description": "Free delivery on all orders",
  "type": "free_shipping",
  "amount": 0,
  "is_valid": true,
  "active_from": "2024-01-01T00:00:00Z",
  "expire_at": "2024-12-31T23:59:59Z"
}
```

## Update Coupon Payload Sample

Use this for `PUT /coupons/:id` to deactivate or extend expiration.

```json
{
  "is_valid": false,
  "expire_at": "2025-12-31T23:59:59Z"
}
```

## Validity Rules

A coupon is valid when **all** of the following conditions are met:
1. `is_valid` is `true`
2. Current datetime is greater than or equal to `active_from`
3. Current datetime is less than or equal to `expire_at`
