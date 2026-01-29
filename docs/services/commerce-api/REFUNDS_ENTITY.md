# Refunds Entity Documentation

The `Refund` entity manages product return processing and refund approvals.

## Schema Definition

### Refund Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `amount` | `string` | Refund amount. |
| `status` | `RefundStatus` | Current refund status. |
| `shop` | `Shop` | Shop processing the refund. |
| `order` | `Order` | Original order being refunded. |
| `customer` | `User` | Customer requesting the refund. |

### Refund Status
- **Pending**: Awaiting review
- **Processing**: Being processed
- **Approved**: Refund approved, payment initiated
- **Rejected**: Refund request denied

---

## Create Refund Payload Sample

```json
{
  "amount": "50.00",
  "status": "Pending",
  "order_id": 123,
  "customer_id": 1
}
```

## Refund Workflow

1. Customer requests refund
2. Shop reviews request (`Pending`)
3. Shop processes (`Processing`)
4. Final decision (`Approved` or `Rejected`)
