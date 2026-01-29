# User Entity Documentation

The `User` entity manages customer and staff identity with **hybrid authentication** using Keycloak SSO and local fallback.

## Architecture Overview

### Keycloak Hybrid Authentication
This system uses a **dual authentication approach**:
- **Primary**: Keycloak SSO for centralized identity management
- **Fallback**: Local password-based authentication (deprecated)

When a user authenticates via Keycloak:
1. Keycloak provides a unique `keycloak_id`
2. User record is created/updated in the local database
3. `email_verified` status is synced from Keycloak
4. JWT tokens are issued for API access

## Schema Definition

### User Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique local identifier. |
| `name` | `string` | User's full name. |
| `email` | `string` | User's email address (unique). |
| `password` | `string` | Hashed password (deprecated, use Keycloak). |
| `keycloak_id` | `string` | Keycloak user UUID for SSO authentication. |
| `email_verified` | `boolean` | Email verification status from Keycloak. |
| `shop_id` | `number` | ID of associated shop (for vendors). |
| `profile` | `Profile` | Extended user profile information. |
| `shops` | `Shop[]` | Shops owned by this user. |
| `managed_shop` | `Shop` | Shop managed by this user. |
| `is_active` | `boolean` | Account active status (default: true). |
| `address` | `Address[]` | User's shipping/billing addresses. |

### Profile Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `avatar` | `Attachment` | Profile picture. |
| `bio` | `string` | User biography/description. |
| `socials` | `Social[]` | Social media links. |
| `contact` | `string` | Contact phone number. |

### Social Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `type` | `string` | Platform name (e.g., "twitter", "facebook"). |
| `link` | `string` | URL to social media profile. |

---

## Authentication Endpoints

### Register (Keycloak)
`POST /register`
```json
{
  "name": "John Doe",
  "email": "john.doe@example.com",
  "password": "securePassword123"
}
```

### Login (Keycloak)
`POST /token`
```json
{
  "email": "john.doe@example.com",
  "password": "securePassword123"
}
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "permissions": ["customer"]
}
```

### Get Current User
`GET /me`

**Headers:**
```
Authorization: Bearer <token>
```

**Response:**
```json
{
  "id": 1,
  "name": "John Doe",
  "email": "john.doe@example.com",
  "keycloak_id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "email_verified": true,
  "is_active": true,
  "profile": {
    "bio": "Passionate foodie",
    "contact": "+1234567890"
  }
}
```

## User Management

The following operations have been implemented with Keycloak integration:

✅ **Create**: Register user in both Keycloak and local DB  
✅ **Login**: Authenticate via Keycloak, issue JWT  
✅ **Delete**: Remove from both Keycloak and local DB  

## Keycloak Synchronization

User data is synchronized between Keycloak and the local database:
- `keycloak_id`: Maps local user to Keycloak identity
- `email_verified`: Synced from Keycloak email verification
- `is_active`: Can be managed locally for business logic

## Best Practices

1. **Always use Keycloak** for new user authentication
2. **Sync carefully** when updating user data that exists in both systems
3. **Leverage JWT tokens** provided by the authentication endpoints
4. **Use `keycloak_id`** as the primary identifier for SSO flows
