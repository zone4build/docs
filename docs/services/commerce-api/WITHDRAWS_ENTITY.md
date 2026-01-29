# Withdraws Entity Documentation

The `Withdraw` entity manages vendor payout requests and processing.

## Schema Definition

### Withdraw Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `amount` | `number` | Withdrawal amount. |
| `status` | `WithdrawStatus` | Current status. |
| `shop_id` | `number` | Shop requesting payout. |
| `shop` | `Shop` | Shop entity. |
| `payment_method` | `string` | Payout method (e.g., "bank_transfer", "paypal"). |
| `details` | `string` | Payment details (account info). |
| `note` | `string` | Additional notes. |

### Withdraw Status
- **Pending**: Awaiting approval
- **Processing**: Payment being processed
- **Approved**: Payout approved
- **On hold**: Temporarily paused
- **Rejected**: Request denied

---

## Create Withdraw Payload Sample

```json
{
  "amount": 500.00,
  "status": "Pending",
  "shop_id": 1,
  "payment_method": "bank_transfer",
  "details": "Bank: Chase, Account: ****1234",
  "note": "Monthly payout"
}
```

## Payout Workflow

1. Vendor requests withdrawal
2. Admin reviews (`Pending`)
3. Payment processing (`Processing`)
4. Final status (`Approved`, `On hold`, or `Rejected`)
