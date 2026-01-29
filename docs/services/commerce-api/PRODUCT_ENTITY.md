# Product Entity Documentation

The `Product` entity is the core of the marketplace. It supports multiple types (Simple, Variable), pricing strategies, and deep relationships with Shops, Categories, and Tags.

## Schema Definition

### Product Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Display name of the product. |
| `slug` | `string` | URL-friendly unique identifier. |
| `type_id` | `number` | ID of the marketplace Type (e.g., Grocery). |
| `shop_id` | `number` | ID of the vendor shop. |
| `product_type` | `string` | `simple` or `variable`. |
| `status` | `string` | `publish` or `draft`. |
| `price` | `number` | Base price. |
| `sale_price` | `number` | Discounted price. |
| `quantity` | `number` | Stock quantity. |
| `in_stock` | `boolean` | Availability flag. |
| `is_taxable` | `boolean` | Tax application flag. |
| `image` | `Attachment` | Primary product image. |
| `gallery` | `Attachment[]` | Additional product images. |
| `categories` | `Category[]` | Associated categories (Rich relation). |
| `tags` | `Tag[]` | Searchable tags (Rich relation). |
| `variation_options` | `Variation[]` | Options for variable products. |

---

## Simple Product Payload Sample

Use this as a template for `POST /products` for a basic item.

```json
{
  "name": "Red Apples",
  "slug": "red-apples",
  "type_id": 1,
  "shop_id": 1,
  "product_type": "simple",
  "description": "Crunchy and sweet red apples.",
  "price": 2.50,
  "quantity": 50,
  "unit": "1kg",
  "status": "publish",
  "in_stock": true,
  "categories": [1, 5],
  "image": {
    "original": "https://example.com/apple.jpg",
    "thumbnail": "https://example.com/apple-thumb.jpg"
  }
}
```

## Variable Product Payload Sample

Use this for items with variants like Size or Color.

```json
{
  "name": "Nike Running Shoes",
  "product_type": "variable",
  "type_id": 5,
  "shop_id": 2,
  "description": "Premium running shoes with multiple sizes.",
  "unit": "1 Pair",
  "status": "publish",
  "quantity": 100,
  "variation_options": [
    {
      "title": "Size: 42, Color: Blue",
      "price": 120,
      "sku": "NIKE-42-BLU",
      "quantity": 20,
      "is_disable": false,
      "options": [
        { "name": "Size", "value": "42" },
        { "name": "Color", "value": "Blue" }
      ]
    },
    {
      "title": "Size: 44, Color: Blue",
      "price": 120,
      "sku": "NIKE-44-BLU",
      "quantity": 15,
      "is_disable": false,
      "options": [
        { "name": "Size", "value": "44" },
        { "name": "Color", "value": "Blue" }
      ]
    }
  ],
  "categories": [10, 12]
}
```
