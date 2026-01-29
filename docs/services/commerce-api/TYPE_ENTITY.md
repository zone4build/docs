# Type Entity Documentation

The `Type` entity represents a high-level marketplace category (e.g., Grocery, Furniture, Bakery). It defines the layout, branding, and promotional elements for specific sections of the marketplace.

## Schema Definition

### Type Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `name` | `string` | Display name (e.g., "Grocery"). |
| `slug` | `string` | Unique URL-friendly identifier (e.g., "grocery"). |
| `image` | `Attachment` | Primary image for the type. |
| `icon` | `string` | Icon name (e.g., "FruitsIcon"). |
| `banners` | `Banner[]` | Array of promotional banners. |
| `promotional_sliders` | `Attachment[]` | Images for top-level sliders. |
| `settings` | `TypeSettings` | Layout and display configurations. |
| `categories` | `Category[]` | Categories associated with this type (Rich relation). |

### Banner Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `title` | `string` | Banner headline. |
| `description` | `string` | Secondary banner text. |
| `image` | `Attachment` | Banner background/foreground image. |

### TypeSettings Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `isHome` | `boolean` | Flag to indicate if this is the home type. |
| `layoutType` | `string` | UI layout style (e.g., "classic", "standard"). |
| `productCard` | `string` | Product card design style. |

---

## Create Type Payload Sample

Use this as a template for `POST /types`.

```json
{
  "name": "Grocery",
  "slug": "grocery",
  "icon": "FruitsIcon",
  "image": {
    "original": "https://pickbazarlaravel.s3.ap-southeast-1.amazonaws.com/883/Untitled-6.jpg",
    "thumbnail": "https://pickbazarlaravel.s3.ap-southeast-1.amazonaws.com/883/conversions/Untitled-6-thumbnail.jpg"
  },
  "banners": [
    {
      "id": 1,
      "title": "Fresh Groceries",
      "description": "Get fresh groceries delivered to your door.",
      "image": {
        "original": "https://example.com/banner.jpg"
      }
    }
  ],
  "promotional_sliders": [
    {
      "original": "https://example.com/slider1.jpg"
    }
  ],
  "settings": {
    "isHome": true,
    "layoutType": "classic",
    "productCard": "helium"
  }
}
```

## Update Type Payload Sample

Use this for `PUT /types/:id`. You only need to include fields you want to change.

```json
{
  "name": "Fresh Grocery",
  "settings": {
    "layoutType": "modern"
  }
}
```
