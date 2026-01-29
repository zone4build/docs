# Address Entity Documentation

The `Address` entity manages user shipping and billing locations for orders.

## Schema Definition

### Address Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `title` | `string` | User-friendly name (e.g., "Home", "Office"). |
| `default` | `boolean` | Whether this is the default address for its type. |
| `address` | `UserAddress` | Embedded address details. |
| `type` | `AddressType` | Address type: `billing` or `shipping`. |
| `customer` | `User` | User who owns this address. |

### UserAddress Object (Embedded)
| Property | Type | Description |
| :--- | :--- | :--- |
| `street_address` | `string` | Street address with apartment/unit. |
| `country` | `string` | Country code (e.g., "US"). |
| `city` | `string` | City name. |
| `state` | `string` | State/province code. |
| `zip` | `string` | ZIP/postal code. |

### Address Types
- **billing**: Billing address for payment
- **shipping**: Delivery address for order fulfillment

---

## Create Address Payload Sample

Use this as a template for `POST /address`.

### Shipping Address
```json
{
  "title": "Home Address",
  "default": true,
  "type": "shipping",
  "address": {
    "street_address": "123 Main Street, Apt 4B",
    "country": "US",
    "city": "Los Angeles",
    "state": "CA",
    "zip": "90210"
  }
}
```

### Billing Address
```json
{
  "title": "Work Address",
  "default": false,
  "type": "billing",
  "address": {
    "street_address": "456 Corporate Blvd, Suite 200",
    "country": "US",
    "city": "New York",
    "state": "NY",
    "zip": "10001"
  }
}
```

## Update Address Payload Sample

Use this for `PUT /address/:id`.

```json
{
  "title": "Updated Home Address",
  "default": true,
  "address": {
    "street_address": "789 New Street, Apt 10C",
    "zip": "90211"
  }
}
```

## Address Management

### Default Address Behavior
- Users can have **one default shipping address** and **one default billing address**
- Setting a new address as `default: true` automatically un-sets the previous default for that type
- If no default is set, the most recently created address is used

### Use Cases
- **Shipping**: Used for order delivery
- **Billing**: Used for payment processor and invoicing
- **Multiple Addresses**: Users can save multiple addresses for convenience

### Best Practices
1. Always validate `zip` format for the specified `country`
2. Require both shipping and billing addresses before checkout
3. Allow users to use the same address for both billing and shipping
