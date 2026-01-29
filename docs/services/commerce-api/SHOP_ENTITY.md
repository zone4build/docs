# Shop Entity Documentation

The `Shop` entity represents a vendor or store in the marketplace. This document outlines its structure, especially the nested `settings` and `balance` objects.

## Entity Structure

The `Shop` entity inherits from `CoreEntity` and includes the following main fields:

- `owner_id`: ID of the user who owns the shop.
- `name`: Name of the shop.
- `slug`: Unique URL-friendly identifier.
- `description`: Optional description of the shop.
- `is_active`: Boolean flag indicating if the shop is active.
- `address`: The physical address of the shop (of type `UserAddress`).
- `cover_image`: Main imagery for the shop profile.
- `logo`: Shop branding logo.
- `settings`: Configuration object for social links, contact, and location.
- `balance`: Financial data including earnings and commission rates.

---

## Shop Settings (`ShopSettings`)

The `settings` field is a JSONB object that controls the shop's public presence and contact details.

### Properties
| Property | Type | Description |
| :--- | :--- | :--- |
| `contact` | `string` | Primary contact phone number. |
| `website` | `string` | Official website URL. |
| `socials` | `ShopSocials[]` | Array of social media links with icons. |
| `location` | `Location` | Geographic coordinates and formatted address. |

### Example
```json
{
  "contact": "21342121221",
  "website": "https://redq.io/",
  "socials": [
    {
      "url": "https://www.instagram.com/",
      "icon": "InstagramIcon"
    }
  ],
  "location": {
    "lat": 40.757272,
    "lng": -74.089508,
    "city": "Kearny",
    "state": "NJ",
    "country": "United States",
    "formattedAddress": "New Jersey Turnpike, Kearny, NJ, USA"
  }
}
```

---

## Shop Balance (`Balance`)

The `balance` field tracks the shop's economic state.

### Properties
| Property | Type | Description |
| :--- | :--- | :--- |
| `admin_commission_rate` | `number` | The percentage taken by the marketplace admin. |
| `total_earnings` | `number` | Lifetime earnings of the shop. |
| `withdrawn_amount` | `number` | Amount already paid out to the vendor. |
| `current_balance` | `number` | Funds available for withdrawal. |
| `payment_info` | `PaymentInfo` | Bank account details for payouts. |

---

## Create Shop Payload Sample

Use this as a template for `POST /shops`.

```json
{
  "owner_id": 1,
  "name": "My New Shop",
  "slug": "my-new-shop",
  "description": "A wonderful shop for everything.",
  "address": {
    "zip": "08753",
    "city": "East Dover",
    "state": "New Jersey",
    "country": "USA",
    "street_address": "123 Main Street"
  },
  "cover_image": {
    "original": "https://example.com/cover.jpg",
    "thumbnail": "https://example.com/cover-thumb.jpg"
  },
  "logo": {
    "original": "https://example.com/logo.png",
    "thumbnail": "https://example.com/logo-thumb.png"
  },
  "settings": {
    "contact": "123456789",
    "website": "https://myshop.com",
    "socials": [
      {
        "url": "https://facebook.com/myshop",
        "icon": "FacebookIcon"
      }
    ],
    "location": {
      "lat": 40.7128,
      "lng": -74.0060,
      "city": "New York",
      "state": "NY",
      "country": "USA",
      "formattedAddress": "New York, NY, USA"
    }
  }
}
```
