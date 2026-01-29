# Reviews Entity Documentation

The `Review` entity manages user-generated product ratings and feedback.

## Schema Definition

### Review Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `comment` | `string` | User's written review text. |
| `rating` | `number` | Star rating from 1 to 5. |
| `product_id` | `number` | ID of the reviewed product. |
| `user_id` | `number` | ID of the user who wrote the review (optional for guest reviews). |
| `shop_id` | `number` | ID of the shop/seller. |
| `created_at` | `Date` | Timestamp when review was created. |
| `updated_at` | `Date` | Timestamp when review was last updated. |

---

## Create Review Payload Sample

Use this as a template for `POST /reviews`.

```json
{
  "comment": "Great product! Highly recommend.",
  "rating": 5,
  "product_id": 1,
  "user_id": 1,
  "shop_id": 1
}
```

## Update Review Payload Sample

Use this for `PUT /reviews/:id`.

```json
{
  "comment": "Updated: Still a great product!",
  "rating": 5
}
```

## Rating System

- **5 stars**: Excellent
- **4 stars**: Good
- **3 stars**: Average
- **2 stars**: Below Average
- **1 star**: Poor

Reviews help build trust and provide valuable feedback to both customers and sellers.
