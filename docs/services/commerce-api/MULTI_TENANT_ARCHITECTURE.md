# Multi-Tenant Architecture & Database Configuration

## Overview

The Commerce API implements a **multi-tenant architecture** where each tenant has its own isolated database. The tenant is identified by the `x-tenant-id` HTTP header, which determines which database the application connects to for that request.

## Architecture

### Request Flow

```
HTTP Request
    ↓
Header: x-tenant-id: zone4food
    ↓
TenantMiddleware
    ↓
Database Connection: postgres://.../{tenantId}
    ↓
Execute Query on Tenant Database
    ↓
Return Response
```

### Key Components

1. **TenantMiddleware** (`src/common/middleware/tenant.middleware.ts`)
   - Extracts `x-tenant-id` from request headers
   - Creates/retrieves database connection for the tenant
   - Stores connection in request context using AsyncLocalStorage

2. **DatabaseConfig** (`src/infra/adapters/postgresAdapter/utils/db/DatabaseConfig.ts`)
   - Initializes database connections
   - Builds connection string using tenant ID as database name
   - Sets up connection pooling

3. **Request Context** (`src/common/utils/request-context.ts`)
   - Stores tenant-specific data using AsyncLocalStorage
   - Makes tenant context available throughout the request lifecycle

## Configuration

### Environment Variables

```json
{
  "DB": {
    "postgres": {
      "POSTGRES_USERNAME": "postgres",
      "POSTGRES_PASSWORD": "your_password",
      "POSTGRES_HOST": "0.0.0.0",
      "POSTGRES_PORT": 5432,
      "POSTGRES_DATABASE": "zone4food"  // Default database/tenant
    }
  },
  "SYSTEM": {
    "KEYCLOAK_CLIENT_ID": "zone4food"  // Default tenant for auth API
  }
}
```

### Database Naming Convention

- Each tenant has a separate PostgreSQL database
- Database name MUST match the tenant ID
- Example: `x-tenant-id: zone4food` → Database: `zone4food`

## Tenant Header

### Required Header

All API requests must include the tenant identifier:

```http
x-tenant-id: zone4food
```

### Fallback Behavior

If no `x-tenant-id` header is provided:
- Uses `POSTGRES_DATABASE` from configuration as default tenant
- Connects to the default database

## Database Setup

### Creating a New Tenant Database

To add a new tenant, create a database with the tenant ID as the name:

```sql
-- Create new tenant database
CREATE DATABASE tenant_name OWNER postgres;

-- Copy schema from existing tenant (optional)
CREATE DATABASE new_tenant WITH TEMPLATE zone4food OWNER postgres;
```

### Required Schema

Each tenant database must have the following tables:
- `users` - User accounts (linked to Keycloak)
- `profiles` - User profile data
- `permissions` - User permissions
- `orders` - Order data
- `products` - Product catalog
- And other application tables...

## Common Issues & Solutions

### Issue 1: Database Not Found Error

**Symptom:**
```
500 Internal Server Error
Database "tenant_name" does not exist
```

**Cause:**
- Sending `x-tenant-id` header with a tenant ID that doesn't have a corresponding database

**Solution:**
```sql
-- Create the missing database
CREATE DATABASE tenant_name WITH TEMPLATE zone4food OWNER postgres;
```

### Issue 2: Invalid Schema Error

**Symptom:**
```
500 Internal Server Error
Schema "commerce" does not exist
```

**Cause:**
- DatabaseConfig trying to set search_path to non-existent schema

**Solution:**
- Ensure `search_path` is not set to invalid schema in DatabaseConfig
- Use default `public` schema or create the required schema

### Issue 3: Wrong Default Tenant

**Symptom:**
- Requests without `x-tenant-id` header fail
- Error: "Realm does not exist" from auth API

**Cause:**
- `POSTGRES_DATABASE` or `KEYCLOAK_CLIENT_ID` set to non-existent tenant

**Solution:**
- Update configuration to use valid tenant ID
- Ensure database exists for the default tenant

## Auth API Integration

The `x-tenant-id` header serves dual purposes:

1. **Database Selection**: Determines which tenant database to connect to
2. **Auth API Routing**: Used in auth API URLs for Keycloak realm routing

### Auth API Endpoints

All auth API calls use the tenant ID in the URL:

```
POST https://api.zone4food.com/sp-auth/{tenantId}/login
POST https://api.zone4food.com/sp-auth/{tenantId}/user
GET  https://api.zone4food.com/sp-auth/{tenantId}/user?email={email}
PUT  https://api.zone4food.com/sp-auth/{tenantId}/user/{id}
DELETE https://api.zone4food.com/sp-auth/{tenantId}/user/{id}
```

**Important**: The tenant ID must match both:
- The database name in PostgreSQL
- The realm/client ID in Keycloak

## Testing

### Test with Specific Tenant

```bash
curl -X GET http://localhost:3001/users \
  -H "x-tenant-id: zone4food"
```

### Test with Default Tenant

```bash
# Uses POSTGRES_DATABASE from config
curl -X GET http://localhost:3001/users
```

### Verify Database Connection

```bash
# Check if tenant database exists
docker exec zone4food-postgres psql -U postgres -l | grep tenant_name

# Test connection to tenant database
docker exec zone4food-postgres psql -U postgres -d tenant_name -c "SELECT 1;"
```

## Connection Pooling

The middleware implements connection caching:

```typescript
const knexCache = new Map();
const MAX_CACHE_SIZE = 5;
```

- Connections are cached per tenant
- Maximum 5 tenant connections cached simultaneously
- Cache is cleared when limit is exceeded
- Each connection has its own pool (min: 2, max: 120)

## Security Considerations

1. **Tenant Isolation**: Each tenant's data is completely isolated in separate databases
2. **Connection Validation**: Middleware validates tenant ID before creating connections
3. **SQL Injection**: Use parameterized queries; tenant ID is used in connection string, not queries
4. **Access Control**: Implement proper authentication/authorization per tenant

## Migration Guide

### Migrating from Single Database to Multi-Tenant

1. **Create tenant databases**:
   ```sql
   CREATE DATABASE tenant1 WITH TEMPLATE original_db OWNER postgres;
   CREATE DATABASE tenant2 WITH TEMPLATE original_db OWNER postgres;
   ```

2. **Update configuration**:
   ```json
   {
     "POSTGRES_DATABASE": "tenant1"  // Set default tenant
   }
   ```

3. **Test each tenant**:
   ```bash
   curl -H "x-tenant-id: tenant1" http://localhost:3001/users
   curl -H "x-tenant-id: tenant2" http://localhost:3001/users
   ```

### Migrating Data Between Tenants

```bash
# Export from source tenant
docker exec zone4food-postgres pg_dump -U postgres source_tenant > backup.sql

# Import to target tenant
docker exec -i zone4food-postgres psql -U postgres target_tenant < backup.sql
```

## Monitoring

### Check Active Connections

```sql
SELECT datname, count(*) 
FROM pg_stat_activity 
WHERE datname IN ('zone4food', 'tenant2', 'tenant3')
GROUP BY datname;
```

### Check Database Sizes

```sql
SELECT datname, pg_size_pretty(pg_database_size(datname)) 
FROM pg_database 
WHERE datname LIKE 'zone4food%'
ORDER BY pg_database_size(datname) DESC;
```

## Best Practices

1. **Consistent Naming**: Use same identifier for database name, tenant ID, and Keycloak realm
2. **Database Templates**: Use `WITH TEMPLATE` when creating new tenant databases
3. **Regular Backups**: Backup each tenant database separately
4. **Connection Limits**: Monitor connection pool usage per tenant
5. **Error Handling**: Always validate tenant ID before processing requests

## Troubleshooting

### Enable Debug Logging

Add logging to TenantMiddleware:

```typescript
console.log('Tenant ID:', tenantId);
console.log('Database:', databaseName);
console.log('Connection String:', connectionString);
```

### Check Middleware Execution

Verify middleware is applied:

```typescript
// In app.module.ts
consumer.apply(TenantMiddleware).forRoutes('*');
```

### Verify Database Connection

```bash
# From application directory
node -e "
const knex = require('knex');
const db = knex({
  client: 'pg',
  connection: 'postgres://postgres:password@0.0.0.0:5432/zone4food'
});
db.raw('SELECT 1').then(() => console.log('✅ Connected')).catch(err => console.error('❌', err));
"
```

## Related Files

- [tenant.middleware.ts](src/common/middleware/tenant.middleware.ts) - Tenant middleware implementation
- [DatabaseConfig.ts](src/infra/adapters/postgresAdapter/utils/db/DatabaseConfig.ts) - Database initialization
- [request-context.ts](src/common/utils/request-context.ts) - Request context management
- [appSetting.ts](src/config/appSetting.ts) - Configuration settings
- [developpement.json](config/env/developpement.json) - Development configuration

## Support

For issues or questions about multi-tenant setup:
1. Check database exists: `\l` in psql
2. Verify configuration matches tenant ID
3. Check middleware logs for connection errors
4. Ensure Keycloak realm matches tenant ID
