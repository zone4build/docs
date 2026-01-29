# Keycloak Hybrid Authentication Setup Guide

This document explains the unique **hybrid authentication architecture** used in this commerce-api, combining Keycloak SSO with local database storage.

## Architecture Overview

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│   Client    │────────▶│  Commerce    │────────▶│  Keycloak   │
│ (Shop/Admin)│         │     API      │         │   Server    │
└─────────────┘         └──────────────┘         └─────────────┘
                               │
                               │
                               ▼
                        ┌──────────────┐
                        │  PostgreSQL  │
                        │   Database   │
                        └──────────────┘
```

###  Key Principle: **Dual Storage, Single Source of Truth**

- **Keycloak**: Primary authentication & authorization (SSO)
- **Local DB**: User metadata, relationships, and business logic

## Why Hybrid?

1. **SSO Benefits**: Centralized identity management across microservices
2. **Performance**: Local user data for fast queries without Keycloak calls
3. **Flexibility**: Rich user relationships (orders, shops, reviews)
4. **Multi-tenancy**: Tenant-specific authentication via Keycloak realms

## Multi-Tenant Architecture

### Tenant ID Flow

```typescript
Request Header:
x-tenant-id: tenant-shop-123

↓
Commerce API extracts tenantId
↓
Keycloak realm: sp-auth-api/tenant-shop-123
↓
User authenticated in tenant-specific realm
```

Each tenant has its own Keycloak realm, enabling complete isolation.

## Authentication Flow

### 1. **User Registration**

```typescript
POST /register
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "secure123",
  "permission": "customer"
}
```

**Backend Process:**
1. Create user in Keycloak (auth-api call)
2. Keycloak returns `keycloak_id`
3. Create user record in local PostgreSQL
4. Store `keycloak_id` for future sync
5. Auto-login and return JWT

**File**: [`auth.service.ts`](file:///Users/odile/projects/new/zone4food-keycloak/services/commerce-api/src/auth/auth.service.ts) (Line 28-52)

### 2. **User Login**

```typescript
POST /token
{
  "email": "john@example.com",
  "password": "secure123"
}
```

**Backend Process:**
1. Forward credentials to Keycloak auth-api
2. Keycloak validates and returns `access_token`
3. Decode JWT to extract roles from `realm_access.roles`
4. Map Keycloak roles → commerce permissions:
   - `admin` → `super_admin`
   - `owner` → `store_owner`
   - `user` → `customer`
5. Return token + permissions to client

**File**: [`auth.service.ts`](file:///Users/odile/projects/new/zone4food-keycloak/services/commerce-api/src/auth/auth.service.ts) (Line 54-104)

### 3. **Get Current User**

```typescript
GET /me
Headers: Authorization: Bearer <token>
```

**Backend Process:**
1. JWT middleware validates token
2. Extract `keycloak_id` from token
3. Query local DB for full user profile
4. Return user with relationships (shops, orders, etc.)

## Configuration

### Environment Variables

```bash
# Keycloak Configuration
KEYCLOAK_ADMIN_URL=http://auth-api-url
KEYCLOAK_CLIENT_ID=default-tenant
KEYCLOAK_REALM=master
```

### Config File

```typescript
// src/config/appSetting.ts
export const keycloak = {
  admin: {
    url: process.env.KEYCLOAK_ADMIN_URL
  },
  app: {
    clientId: process.env.KEYCLOAK_CLIENT_ID
  }
};
```

## User Entity Structure

```typescript
export class User extends CoreEntity {
  name: string;
  email: string;
  password?: string;           // Deprecated - use Keycloak
  keycloak_id?: string;        // 🔑 Links to Keycloak user
  email_verified?: boolean;    // Synced from Keycloak
  is_active?: boolean;         // Local business logic
}
```

## Synchronization Strategy

### What's Synced

| Field | Source | Direction |
|-------|--------|-----------|
| `keycloak_id` | Keycloak | Keycloak → Local |
| `email` | Both | Bidirectional |
| `email_verified` | Keycloak | Keycloak → Local |
| `name` | Local | Local only |
| `is_active` | Local | Local only |

### When Sync Happens

- **Registration**: Full sync on user creation
- **Login**: Role mapping on every login
- **Manual**: Not implemented (future enhancement)

## Role Mapping

```typescript
Keycloak Roles    →    Commerce Permissions
─────────────────────────────────────────────
admin             →    super_admin
owner             →    store_owner
user              →    customer
(fallback)        →    customer (default)
```

## Security Considerations

### ✅ **Best Practices Implemented**

1. **JWT Validation**: All protected routes validate Keycloak-issued JWTs
2. **Tenant Isolation**: Each tenant uses separate Keycloak realm
3. **Password**: Stored in Keycloak only (local password deprecated)
4. **Role-Based Access**: Permissions extracted from Keycloak roles

### ⚠️ **Important Notes**

- **Do not** store passwords locally - always use Keycloak
- **Do not** modify `keycloak_id` - it's immutable
- **Do** validate tenant ID on all requests
- **Do** handle sync failures gracefully

## Troubleshooting

### Issue: "Invalid credentials"
**Cause**: Keycloak auth-api unavailable or wrong tenant  
**Solution**: Check `KEYCLOAK_ADMIN_URL` and tenant ID header

### Issue: User created but can't login
**Cause**: Email not verified in Keycloak  
**Solution**: Verify email through Keycloak admin or set `email_verified: true`

### Issue: Wrong permissions
**Cause**: Role mapping mismatch  
**Solution**: Check Keycloak realm roles match expected values (admin/owner/user)

## API Endpoints

### Authentication
- `POST /register` - Create user (Keycloak + local DB)
- `POST /token` - Login (Keycloak authentication)
- `GET /me` - Get current user (local DB query)
- `POST /logout` - Logout (client-side token removal)

### Password Management
- `POST /forget-password` - Request reset (stub)
- `POST /reset-password` - Reset password (stub)
- `POST /change-password` - Change password (stub)

> **Note**: Password management should be implemented through Keycloak flows

## Future Enhancements

1. **Active Sync**: Webhook from Keycloak on user updates
2. **SSO Integration**: Social logins through Keycloak
3. **Session Management**: Refresh token handling
4. **Audit Logging**: Track auth events

## References

- **User Entity**: [`user.entity.ts`](file:///Users/odile/projects/new/zone4food-keycloak/services/commerce-api/src/users/entities/user.entity.ts)
- **Auth Service**: [`auth.service.ts`](file:///Users/odile/projects/new/zone4food-keycloak/services/commerce-api/src/auth/auth.service.ts)
- **User Service**: [`users.service.ts`](file:///Users/odile/projects/new/zone4food-keycloak/services/commerce-api/src/users/users.service.ts)
- **User Documentation**: [`USER_ENTITY.md`](file:///Users/odile/projects/new/zone4food-keycloak/services/commerce-api/docs/USER_ENTITY.md)
