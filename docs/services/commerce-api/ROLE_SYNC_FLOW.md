# Commerce-API Role Sync: Detailed Flow

## Overview

The commerce-api automatically syncs user roles from Keycloak to the local database **on every authenticated request**. This happens in the `JwtAuthGuard` before the request reaches your controller.

---

## Complete Flow Diagram

```mermaid
sequenceDiagram
    participant Shop as Shop Frontend
    participant Guard as JwtAuthGuard
    participant Validate as validateToken()
    participant Keycloak as Keycloak JWKS
    participant UserSvc as UsersService
    participant DB as PostgreSQL Database
    participant Controller as Controller/Endpoint

    Shop->>Guard: Request with Authorization: Bearer <token>
    
    Note over Guard: Step 1: Extract Token
    Guard->>Guard: Extract token from header
    
    Note over Guard: Step 2: Validate Token
    Guard->>Validate: validateToken(token)
    Validate->>Validate: Decode token (get issuer & kid)
    Validate->>Keycloak: Fetch public key for kid
    Keycloak-->>Validate: Return signing key
    Validate->>Validate: Verify signature & expiry
    Validate-->>Guard: Return decoded token with claims
    
    Note over Guard: Step 3: Query User
    Guard->>UserSvc: findByKeycloakId(decodedToken.sub)
    UserSvc->>DB: SELECT * FROM users WHERE keycloak_id = ?
    DB-->>UserSvc: Return user with permissions
    UserSvc-->>Guard: Return user object
    
    alt User not found
        Guard->>UserSvc: create({ keycloak_id, email, name })
        UserSvc->>DB: INSERT INTO users
        DB-->>UserSvc: Return new user
        UserSvc-->>Guard: Return new user
    end
    
    Note over Guard: Step 4: Check Role Sync
    Guard->>Guard: Extract realm_access.roles from token
    Guard->>Guard: Compare with user.permissions
    
    alt Roles are different
        Note over Guard: Step 5: Sync Roles
        Guard->>UserSvc: syncPermissions(userId, newRoles)
        UserSvc->>DB: BEGIN TRANSACTION
        UserSvc->>DB: DELETE old permissions not in new list
        UserSvc->>DB: INSERT new permissions
        UserSvc->>DB: COMMIT
        DB-->>UserSvc: Success
        UserSvc-->>Guard: Return sync result
        
        Guard->>UserSvc: findOne(userId) - Refresh user
        UserSvc->>DB: SELECT user with updated permissions
        DB-->>UserSvc: Return updated user
        UserSvc-->>Guard: Return updated user
    end
    
    Note over Guard: Step 6: Attach User to Request
    Guard->>Guard: request.user = user
    Guard-->>Controller: Allow request to proceed
    
    Controller->>Controller: Process request with user context
    Controller-->>Shop: Return response
```

---

## Step-by-Step Code Walkthrough

### Step 1: Request Arrives with Token

When the shop frontend makes a request:

```typescript
// From shop frontend (NextAuth session)
fetch('https://api.zone4build.com/commerce/me', {
  headers: {
    'Authorization': `Bearer ${session.token}`,
    'X-Tenant-ID': 'store411'
  }
})
```

### Step 2: JwtAuthGuard Intercepts Request

**File:** [jwt-auth.guard.ts](file:///home/odile/workspace/services/commerce-api/src/auth/jwt-auth.guard.ts#L65-L96)

```typescript
async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const authHeader = request.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
        throw new UnauthorizedException('No authorization token provided');
    }

    const token = authHeader.split(' ')[1]; // Extract token
    // ... continues to validation
}
```

### Step 3: Token Validation

**File:** [jwt-auth.guard.ts](file:///home/odile/workspace/services/commerce-api/src/auth/jwt-auth.guard.ts#L176-L223)

```typescript
private validateToken(token: string): Promise<any> {
    return new Promise((resolve, reject) => {
        // 1. Decode token to get issuer and key ID
        const decoded: any = jwt.decode(token, { complete: true });
        
        // Example decoded token:
        // {
        //   header: { kid: "abc123", alg: "RS256" },
        //   payload: {
        //     sub: "keycloak-user-id-123",
        //     email: "user@example.com",
        //     iss: "https://auth.zone4build.com/auth/realms/store411",
        //     realm_access: {
        //       roles: ["customer", "delivery"]
        //     }
        //   }
        // }

        const issuer = decoded.payload.iss;
        
        // 2. Get JWKS client for this issuer (cached)
        const client = this.getJwksClient(issuer);
        
        // 3. Fetch public key from Keycloak
        client.getSigningKey(decoded.header.kid, (err, key) => {
            const signingKey = key.getPublicKey();
            
            // 4. Verify token signature
            jwt.verify(token, signingKey, { issuer }, (err, verifiedDecoded) => {
                if (err) return reject(err);
                resolve(verifiedDecoded); // Returns the payload
            });
        });
    });
}
```

### Step 4: User Lookup by Keycloak ID

**File:** [jwt-auth.guard.ts](file:///home/odile/workspace/services/commerce-api/src/auth/jwt-auth.guard.ts#L100-L130)

```typescript
try {
    // Validate token and get decoded payload
    const decodedToken: any = await this.validateToken(token);
    
    // Example decodedToken:
    // {
    //   sub: "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    //   email: "admin@store411.com",
    //   realm_access: { roles: ["admin", "customer"] },
    //   iss: "https://auth.zone4build.com/auth/realms/store411",
    //   exp: 1738116018
    // }

    // Query user by keycloak_id (sub claim)
    let user = await this.usersService.findByKeycloakId(decodedToken.sub);

    if (!user) {
        // JIT (Just-In-Time) user creation
        console.log(`User ${email} valid in Keycloak but missing locally. Syncing...`);
        
        user = await this.usersService.create({
            email: decodedToken.email,
            name: decodedToken.name || decodedToken.email,
            keycloak_id: decodedToken.sub,
            is_active: true,
            email_verified: decodedToken.email_verified || false,
        });
    }
}
```

**Database Query:**
```sql
SELECT users.*, 
       json_agg(permissions.*) as permissions
FROM users
LEFT JOIN user_permissions ON users.id = user_permissions.user_id
LEFT JOIN permissions ON user_permissions.permission_id = permissions.id
WHERE users.keycloak_id = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'
GROUP BY users.id;
```

### Step 5: Role Comparison and Sync Decision

**File:** [jwt-auth.guard.ts](file:///home/odile/workspace/services/commerce-api/src/auth/jwt-auth.guard.ts#L132-L151)

```typescript
// Sync roles if present in token
if (decodedToken.realm_access?.roles) {
    const newKCRoles = decodedToken.realm_access.roles;
    // Example: ["admin", "customer"]
    
    const currentKCRoles = user.permissions?.map(p => p.keycloak_role).filter(Boolean) || [];
    // Example: ["customer"] (user only has customer role in DB)

    // Check if roles are different
    const isDifferent =
        newKCRoles.length !== currentKCRoles.length ||
        newKCRoles.some(role => !currentKCRoles.includes(role));

    if (isDifferent) {
        console.log(`🔄 Roles changed for user ${user.email}. Syncing with Keycloak roles: ${JSON.stringify(newKCRoles)}`);
        
        // SYNC HAPPENS HERE
        await this.usersService.syncPermissions(user.id, newKCRoles);
        
        // Refresh user to get updated permissions
        user = await this.usersService.findOne(user.id);
    }
}
```

### Step 6: Role Sync Implementation

**File:** [users.service.ts](file:///home/odile/workspace/services/commerce-api/src/users/users.service.ts#L351-L362)

```typescript
async syncPermissions(userId: number, roles: string[]) {
    // roles = ["admin", "customer"]
    
    Log.info(`🔄 Syncing local permissions for user ${userId} with Keycloak roles: ${JSON.stringify(roles)}`);
    
    const { result } = await usersRepository.syncUserPermissions(userId, roles);
    return result;
}
```

**File:** [users.ts (repository)](file:///home/odile/workspace/services/commerce-api/infra/postgres/repositories/users.ts#L361-L411)

```typescript
export const syncUserPermissions = async (userId: number, roleNames: string[]) => {
    const knex = getKnexInstance();

    try {
        // 1. Map Keycloak role names to permission IDs
        const permissions = await knex('permissions')
            .whereIn('keycloak_role', roleNames)
            .select('id');
        
        // Example query result:
        // [{ id: 1 }, { id: 3 }] for roles ["admin", "customer"]
        
        const permissionIds = permissions.map(p => p.id);

        // 2. Perform sync in transaction
        await knex.transaction(async (tr) => {
            // 2a. Delete old permissions NOT in the new list
            const deleteQuery = tr('user_permissions')
                .where('user_id', userId);

            if (permissionIds.length > 0) {
                deleteQuery.whereNotIn('permission_id', permissionIds);
            }

            await deleteQuery.delete();
            
            // SQL: DELETE FROM user_permissions 
            //      WHERE user_id = 123 
            //      AND permission_id NOT IN (1, 3)

            // 2b. Insert new permissions (ignore if already exists)
            if (permissionIds.length > 0) {
                const userPermissions = permissionIds.map(id => ({
                    user_id: userId,
                    permission_id: id,
                    synced_at: knex.fn.now()
                }));

                await tr('user_permissions')
                    .insert(userPermissions)
                    .onConflict(['user_id', 'permission_id'])
                    .ignore();
                
                // SQL: INSERT INTO user_permissions (user_id, permission_id, synced_at)
                //      VALUES (123, 1, NOW()), (123, 3, NOW())
                //      ON CONFLICT (user_id, permission_id) DO NOTHING
            }
        });

        return { result: { synced: permissions.length } };
    } catch (error) {
        throw new ServerError({ ... });
    }
};
```

### Step 7: Request Proceeds with Updated User

**File:** [jwt-auth.guard.ts](file:///home/odile/workspace/services/commerce-api/src/auth/jwt-auth.guard.ts#L153-L155)

```typescript
// Attach user to request
request.user = user; // User now has updated permissions
return true; // Allow request to proceed
```

Now the controller can access the user:

```typescript
@Get('me')
@UseGuards(JwtAuthGuard)
me(@CurrentUser() user: User) {
    // user.permissions is now synced with Keycloak
    return this.authService.me(user);
}
```

---

## When Does Role Sync Happen?

### ✅ Role Sync DOES Happen:

1. **Every authenticated request** - If roles in token differ from database
2. **First login** - User created with roles from token
3. **After role change in Keycloak** - Next request syncs new roles
4. **JIT user creation** - User created locally with default customer role

### ❌ Role Sync DOES NOT Happen:

1. **Public routes** - No authentication, no sync
2. **Roles are identical** - Skip sync if no changes detected
3. **Token missing `realm_access.roles`** - No roles to sync
4. **Invalid/expired token** - Request rejected before sync

---

## Example Scenarios

### Scenario 1: Admin Login

```typescript
// 1. Admin logs in via shop frontend
POST /auth/store411/login
{ "login": "admin@store411.com", "password": "..." }

// 2. Auth-API returns token with roles
{
  "access_token": "eyJhbGc...",
  "token_payload": {
    "sub": "admin-keycloak-id",
    "email": "admin@store411.com",
    "realm_access": {
      "roles": ["admin", "customer"]
    }
  }
}

// 3. Shop calls /me endpoint
GET /commerce/me
Authorization: Bearer eyJhbGc...

// 4. JwtAuthGuard processes:
// - Validates token ✓
// - Finds user by keycloak_id ✓
// - Compares roles: ["admin", "customer"] vs current DB roles
// - Syncs if different ✓
// - Returns user with permissions ✓
```

### Scenario 2: Role Changed in Keycloak

```typescript
// 1. User has "customer" role in database
// 2. Admin adds "delivery" role in Keycloak
// 3. User's next request has updated token:
{
  "realm_access": {
    "roles": ["customer", "delivery"]
  }
}

// 4. JwtAuthGuard detects difference:
// - Current DB: ["customer"]
// - Token: ["customer", "delivery"]
// - isDifferent = true

// 5. Sync executes:
console.log("🔄 Roles changed for user user@example.com. Syncing with Keycloak roles: [\"customer\",\"delivery\"]")

// 6. Database updated:
// INSERT INTO user_permissions (user_id, permission_id)
// VALUES (123, 4) -- delivery permission
```

### Scenario 3: New User First Login

```typescript
// 1. New user registers in Keycloak
// 2. User logs in via shop frontend
// 3. Token has keycloak_id not in database

// 4. JwtAuthGuard creates user:
console.log("User newuser@example.com valid in Keycloak but missing locally. Syncing with name: New User...")

// 5. User created with roles from token:
INSERT INTO users (email, name, keycloak_id, is_active)
VALUES ('newuser@example.com', 'New User', 'new-kc-id', true)

// 6. Roles synced immediately after creation
```

---

## Database Schema

### Permissions Table
```sql
SELECT * FROM permissions;
```

| id | name     | keycloak_role | description           |
|----|----------|---------------|-----------------------|
| 1  | admin    | admin         | Platform admin        |
| 2  | owner    | owner         | Shop owner            |
| 3  | customer | customer      | Standard customer     |
| 4  | delivery | delivery      | Delivery personnel    |

### User Permissions Table
```sql
SELECT * FROM user_permissions WHERE user_id = 123;
```

| id | user_id | permission_id | synced_at           |
|----|---------|---------------|---------------------|
| 1  | 123     | 1             | 2026-01-29 03:00:00 |
| 2  | 123     | 3             | 2026-01-29 03:00:00 |

---

## Logging Output

When role sync happens, you'll see logs like:

```
[JwtAuthGuard] Validating token from issuer: https://auth.zone4build.com/auth/realms/store411, kid: abc123
🔄 Roles changed for user admin@store411.com. Syncing with Keycloak roles: ["admin","customer"]
🔄 Syncing local permissions for user 123 with Keycloak roles: ["admin","customer"]
```

---

## Summary

**Role sync happens automatically on every authenticated request when:**
1. Token is valid
2. User is found (or created)
3. Roles in token differ from database

**The sync is:**
- ✅ Automatic - No manual intervention needed
- ✅ Transactional - All-or-nothing database updates
- ✅ Efficient - Only syncs when roles actually changed
- ✅ Logged - Console output for debugging
