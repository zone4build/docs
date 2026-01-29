# Settings Entity Documentation

The `Settings` entity in `commerce-api` is a centralized configuration store for the application. It uses a flexible JSONB structure to store various configuration groups.

## Database Schema

- **Table Name**: `settings`
- **Primary Key**: `id` (Integer)
- **Configuration Column**: `options` (JSONB) - Contains all application settings.
- **Timestamps**: `created_at`, `updated_at`

## `options` Structure Details

The `options` column contains several key configuration blocks:

### 1. SEO (`seo`)
Configuration for Search Engine Optimization and Social Sharing.
| Field | Type | Description |
|-------|------|-------------|
| `ogImage` | String \| null | Image for Open Graph (Facebook/LinkedIn). |
| `ogTitle` | String \| null | Title for Open Graph sharing. |
| `metaTags` | String \| null | Global meta tags. |
| `metaTitle` | String \| null | Default meta title for the site. |
| `canonicalUrl` | String \| null | Primary URL for SEO indexing. |
| `metaDescription` | String \| null | Default site description. |

### 2. Branding & Site Info
| Field | Type | Description |
|-------|------|-------------|
| `logo` | Object | Site logo details (id, original URL, thumbnail). |
| `collapseLogo` | Object | Smaller version of the logo for collapsed sidebars. |
| `siteTitle` | String | The main title of the website (e.g., "Pickbazar"). |
| `siteSubtitle` | String | Secondary title or tagline. |
| `siteLink` | String | The public URL of the storefront. |
| `copyrightText` | String | Footer copyright information. |

### 3. Localization & Currency
| Field | Type | Description |
|-------|------|-------------|
| `currency` | String | ISO currency code (e.g., "USD"). |
| `currencyOptions` | Object | Formatting options (locale, decimals). |
| `currencyToWalletRatio` | Number | Conversion rate for loyalty points. |
| `deliveryTime` | Array | List of available delivery slots/estimates. |

### 4. Features & Toggles
| Field | Type | Description |
|-------|------|-------------|
| `useAi` | Boolean | Enable AI-related features. |
| `defaultAi` | String | Preferred AI provider (e.g., "openai"). |
| `useOtp` | Boolean | Force One-Time Password for login. |
| `enableTerms` | Boolean | Show Terms & Conditions during checkout. |
| `enableCoupons` | Boolean | Enable coupon/promo code fields. |
| `guestCheckout` | Boolean | Allow orders without creating an account. |
| `isPromoPopUp` | Boolean | Enable the marketing promo popup. |
| `isUnderMaintenance` | Boolean | Toggle full-site maintenance mode. |

### 5. Maintenance Mode (`maintenance`)
Detailed settings for when the site is down for updates.
| Field | Type | Description |
|-------|------|-------------|
| `title` | String | Heading for the maintenance page. |
| `description` | String | Detailed explanation for users. |
| `start` / `until` | ISO Date | Window for scheduled maintenance. |
| `image` | Object | Background image for the maintenance screen. |

### 6. Notifications & Events
| Field | Type | Description |
|-------|------|-------------|
| `smsEvent` | Object | Toggle SMS alerts for Admin, Vendor, and Customer on order events. |
| `emailEvent` | Object | Toggle Email alerts for same roles and events. |
| `pushNotification`| Object | Global toggles for web/app push notifications. |

---

## API Usage

### Get Global Settings
`GET /settings`

**Response Example:**
```json
{
  "id": 1,
  "options": {
    "siteTitle": "Pickbazar",
    "currency": "USD",
    "maintenance": { "isUnderMaintenance": false },
    ...
  }
}
```

### Update Settings
`POST /settings` (or `PUT /settings/:id` depending on implementation)
Submit the full or partial `options` object to update site configurations.
