# Order Entity Documentation

The `Order` entity tracks customer purchases through the complete transaction lifecycle, from cart checkout to delivery.

## Schema Definition

### Order Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `tracking_number` | `string` | Unique order tracking code (e.g., "ORD-2024-001"). |
| `customer_id` | `number` | ID of the customer who placed the order. |
| `customer_contact` | `string` | Customer phone number. |
| `status_id` | `number` | ID of the current order status. |
| `amount` | `number` | Subtotal before tax and fees. |
| `sales_tax` | `number` | Tax amount. |
| `total` | `number` | Grand total including tax and delivery fee. |
| `paid_total` | `number` | Amount actually paid by customer. |
| `payment_gateway` | `PaymentGatewayType` | Payment method: `stripe` or `cod` (cash on delivery). |
| `payment_id` | `string` | Payment gateway transaction ID (for Stripe payments). |
| `shop_id` | `number` | ID of the shop fulfilling this order. |
| `coupon_id` | `number` | ID of applied coupon (if any). |
| `discount` | `number` | Discount amount from coupon. |
| `delivery_fee` | `number` | Shipping/delivery cost. |
| `delivery_time` | `string` | Estimated delivery time (e.g., "90 min"). |
| `billing_address_id` | `number` | ID of billing address. |
| `shipping_address_id` | `number` | ID of delivery address. |

### OrderStatus Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Status name (e.g., "Processing", "Shipped", "Completed"). |
| `color` | `string` | Hex color code for UI display. |
| `serial` | `number` | Sort order in status workflow. |

---

## Create Order Payload Sample

Use this as a template for `POST /orders`.

```json
{
  "tracking_number": "ORD-2024-001",
  "customer_id": 1,
  "customer_contact": "+1234567890",
  "status_id": 1,
  "amount": 100.00,
  "sales_tax": 10.00,
  "total": 115.00,
  "paid_total": 115.00,
  "payment_gateway": "stripe",
  "payment_id": "pi_1234567890",
  "shop_id": 1,
  "delivery_fee": 5.00,
  "billing_address_id": 1,
  "shipping_address_id": 1,
  "products": [
    {
      "product_id": 1,
      "order_quantity": 2,
      "unit_price": 50.00,
      "subtotal": 100.00
    }
  ]
}
```

## Update Order Payload Sample

Use this for `PUT /orders/:id` to update order status.

```json
{
  "status_id": 2,
  "payment_id": "pi_updated_1234567890"
}
```

## Payment Gateway Types

- **stripe**: Credit card payment via Stripe
- **cod**: Cash on delivery
