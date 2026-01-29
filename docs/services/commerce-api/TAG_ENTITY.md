# Tag Entity Documentation

Tags provide searchable keywords and hierarchical categorization for products beyond the main category tree.

## Schema Definition

### Tag Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Display name of the tag (e.g., "Organic", "Vegan"). |
| `slug` | `string` | URL-friendly unique identifier. |
| `type_id` | `number` | ID of the marketplace Type (e.g., Grocery). |
| `details` | `string` | Optional description of the tag. |
| `image` | `Attachment` | Optional promotional image for the tag. |
| `icon` | `string` | Optional icon identifier. |
| `parent` | `number` | ID of the parent tag (if hierarchical). |

---

## Create Tag Payload Sample

Use this as a template for `POST /tags`.

```json
{
  "name": "Gluten Free",
  "slug": "gluten-free",
  "type_id": 1,
  "details": "Products certified gluten-free",
  "icon": "gluten-free-icon"
}
```

## Update Tag Payload Sample

Use this for `PUT /tags/:id`.

```json
{
  "details": "Verified gluten-free and celiac safe products"
}
```
