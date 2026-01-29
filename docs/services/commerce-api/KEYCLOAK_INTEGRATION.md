# Keycloak & Commerce API Integration

## Overview

The Commerce API integrates with Keycloak for authentication and user management. This hybrid approach allows:
1. **Centralized Identity**: Keycloak handles user credentials, login, and identity management.
2. **Local Profile Management**: The Commerce API stores user profiles, permissions, and application-specific data.
3. **Synchronization**: Actions in Commerce API (create, update, delete) are automatically synced to Keycloak.

## Architecture

```mermaid
sequenceDiagram
    participant Client
    participant CommerceAPI
    participant Database
    participant Keycloak

    Note over Client, Keycloak: Registration Flow
    Client->>CommerceAPI: POST /register {email, password, permissions}
    CommerceAPI->>Keycloak: POST /user (Create User)
    Keycloak-->>CommerceAPI: User ID (keycloak_id)
    CommerceAPI->>Database: INSERT users (local_id + keycloak_id)
    CommerceAPI->>Database: INSERT permissions (local_id + role)
    CommerceAPI-->>Client: JWT Token + Permissions

    Note over Client, Keycloak: Login Flow
    Client->>CommerceAPI: POST /token {email, password}
    CommerceAPI->>Keycloak: POST /login
    Keycloak-->>CommerceAPI: Access Token
    CommerceAPI->>Database: SELECT permissions
    CommerceAPI-->>Client: Access Token + Permissions
```

## Implementation Details

### 1. User Creation (`/register`)

Located in: `src/auth/auth.service.ts` -> `src/users/users.service.ts`

**Process:**
1. **Check Keycloak**: Attempts to create user in Keycloak via Admin API.
   - If user exists (409 Conflict), fetches existing `keycloak_id`.
   - If user is new, creates and returns new `keycloak_id`.
2. **Create Local User**: Inserts user into `users` table with the `keycloak_id`.
3. **Assign Permissions**: If `permission` field matches a known role (e.g., `admin`), it is inserted into `user_permissions`.
4. **Auto-Login**: Immediately calls Keycloak to get an access token for the new user.

### 2. User Updates (`PUT /users/:id`)

**Process:**
1. Updates local database record.
2. Syncs changes (email, name, status) to Keycloak if `keycloak_id` exists.
   - Fails gracefully if Keycloak is unreachable (logs error but commits local change).

### 3. User Deletion (`DELETE /users/:id`)

**Process:**
1. Deletes user from Keycloak using `keycloak_id`.
2. Deletes user from local database.

### 4. Permissions Sync

- **Local Source of Truth**: Permissions are stored in the `permissions` and `user_permissions` tables locally.
- **Mapping**: The `keycloak_role` column in `permissions` table maps local permission names to Keycloak roles.
- **Assignment**: `usersService.syncPermissions(userId, [roleName])` handles the assignment.

## Configuration

Required environment variables in `config/env/production.json` (or development):

```json
"SYSTEM": {
    "AUTH_API_URL": "http://sp-auth-api:3000",   // Internal network URL
    "AUTH_API_ADMIN_LOGIN": "admin",              // Service account username
    "AUTH_API_ADMIN_PASSWORD": "admin",           // Service account password
    "KEYCLOAK_REALM": "zone4food",                // Target Realm
    "KEYCLOAK_CLIENT_ID": "commerce-api"          // Client ID for Auth
}
```

## Security Mechanism

- **Tenant Isolation**: Uses `x-tenant-id` header to determine target Realm and Database.
- **Service Account**: Uses Admin credentials (`AUTH_API_ADMIN_LOGIN`) to perform privileged operations (create/delete users) on Keycloak.
- **Token Passthrough**: The JWT returned to the client is issued directly by Keycloak.

## Troubleshooting

### "Registration Failed" (409 Conflict)
- **Cause**: User exists in Keycloak but not in local DB.
- **Fix**: The code now handles this by fetching the existing ID and re-creating the local record (Auto-healing).

### "Permissions Empty"
- **Cause**: Permission string in request didn't match logic.
- **Fix**: Ensure `syncPermissions` receives the exact role string (e.g., 'admin') expected by the `keycloak_role` column in the database.
