# Category Entity Documentation

The `Category` entity represents a grouping for products. Categories can be organized hierarchically (parent/child) and are associated with a specific marketplace `Type`.

## Schema Definition

### Category Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Display name (e.g., "Fruits & Vegetables"). |
| `slug` | `string` | Unique URL-friendly identifier (e.g., "fruits-vegetables"). |
| `parent_id` | `number` | ID of the parent category (null for top-level). |
| `type_id` | `number` | ID of the associated marketplace `Type`. |
| `details` | `string` | Detailed description of the category. |
| `image` | `Attachment` | Representative image for the category. |
| `icon` | `string` | Icon name (e.g., "FruitsIcon"). |
| `parent` | `Category` | The parent category object (Rich relation). |
| `children` | `Category[]` | List of sub-categories (Rich relation). |
| `type` | `Type` | The associated marketplace type object. |

---

## Create Category Payload Sample

Use this as a template for `POST /categories`.

```json
{
  "name": "Organic Fruits",
  "slug": "organic-fruits",
  "type_id": 1,
  "parent_id": 5,
  "details": "A wide variety of fresh organic fruits.",
  "icon": "FruitsIcon",
  "image": {
    "original": "https://example.com/organic-fruits.jpg",
    "thumbnail": "https://example.com/organic-fruits-thumb.jpg"
  }
}
```

## Update Category Payload Sample

Use this for `PUT /categories/:id`. You only need to include fields you want to change.

```json
{
  "name": "Fresh Organic Fruits",
  "details": "Only the best seasonal organic fruits."
}
```
