# Attribute Entity Documentation

Attributes (e.g., Color, Size) allow vendors to define variations for their products. Each attribute can have multiple `AttributeValue` objects (e.g., Red, Blue, XL, Large).

## Schema Definition

### Attribute Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Display name of the attribute (e.g., "Color"). |
| `slug` | `string` | URL-friendly unique identifier (e.g., "color"). |
| `shop_id` | `number` | ID of the shop that owns this attribute. |
| `values` | `AttributeValue[]` | List of possible values for this attribute. |

### AttributeValue Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `value` | `string` | The actual value (e.g., "Red"). |
| `meta` | `string` | Optional metadata (e.g., hex code `#FF0000`). |
| `attribute` | `Attribute` | The parent attribute object. |

---

## Create Attribute Payload Sample

Use this as a template for `POST /attributes`. You can create an attribute and its values in a single request.

```json
{
  "name": "Size",
  "shop_id": 1,
  "values": [
    { "value": "Small", "meta": "S" },
    { "value": "Medium", "meta": "M" },
    { "value": "Large", "meta": "L" }
  ]
}
```

## Update Attribute Payload Sample

Use this for `PUT /attributes/:id`.

```json
{
  "name": "Format",
  "values": [
    { "id": 10, "value": "Hardcover" },
    { "id": 11, "value": "Paperback" }
  ]
}
```
