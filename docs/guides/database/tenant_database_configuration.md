# Tenant Database Configuration

## Overview

All services now use dynamic tenant-based database names resolved from the `tenant_master` database.

## Master Database Schema

### Database: `tenant_master`

```sql
CREATE TABLE tenants (
  id SERIAL PRIMARY KEY,
  db_name VARCHAR(255) NOT NULL,
  db_host VARCHAR(255) DEFAULT 'localhost',
  db_port INTEGER DEFAULT 5432,
  db_user VARCHAR(255) DEFAULT 'postgres',
  db_password VARCHAR(255) DEFAULT 'farah',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Example Data

```sql
INSERT INTO tenants (db_name, db_host, db_port, db_user, db_password) VALUES
  ('store111_commerce', 'localhost', 5432, 'postgres', 'farah'),
  ('store111_notification', 'localhost', 5432, 'postgres', 'farah');
```

## Usage

### Commerce API

The commerce API now uses `TenantDatabaseService` to dynamically resolve database names:

```typescript
import tenantDbService from '@/common/services/tenant-database.service';

// Get database configuration for a tenant
const dbConfig = await tenantDbService.getTenantDatabase('store111', 'commerce');
// Returns: { host: 'localhost', port: 5432, user: 'postgres', password: 'farah', database: 'store111_commerce' }

// Get just the database name
const dbName = await tenantDbService.getDatabaseName('store111', 'commerce');
// Returns: 'store111_commerce'
```

### Notification API

The notification API migration script already uses `tenant_master` to discover tenant databases:

```bash
cd /home/odile/workspace/services/notification-api
npm run dbm:latest
```

This will:
1. Run master migrations (if any)
2. Query `tenant_master` for all tenant databases
3. Run tenant-specific migrations for each database

## Adding New Tenants

To add a new tenant:

```sql
-- Add to tenant_master
INSERT INTO tenants (db_name, db_host, db_port, db_user, db_password) VALUES
  ('store112_commerce', 'localhost', 5432, 'postgres', 'farah'),
  ('store112_notification', 'localhost', 5432, 'postgres', 'farah');

-- Create the actual databases
CREATE DATABASE store112_commerce OWNER postgres;
CREATE DATABASE store112_notification OWNER postgres;

-- Run migrations
cd /home/odile/workspace/services/commerce-api
npm run migration:run

cd /home/odile/workspace/services/notification-api
npm run dbm:latest
```

## Production Deployment

For Kubernetes/production:

1. **Update tenant_master in PostgreSQL pod:**
```bash
microk8s kubectl exec -n saas-platform postgresql-0 -- psql -U keycloak -d tenant_master -c "
INSERT INTO tenants (db_name, db_host, db_port, db_user, db_password) VALUES
  ('store111_commerce', 'postgresql-service', 5432, 'keycloak', 'admin'),
  ('store111_notification', 'postgresql-service', 5432, 'keycloak', 'admin');
"
```

2. **Create databases:**
```bash
microk8s kubectl exec -n saas-platform postgresql-0 -- psql -U keycloak -c "
CREATE DATABASE store111_commerce OWNER keycloak;
CREATE DATABASE store111_notification OWNER keycloak;
"
```

3. **Run migrations:**
```bash
# Commerce API migrations
microk8s kubectl exec -n saas-platform <commerce-api-pod> -- npm run migration:run

# Notification API migrations  
microk8s kubectl exec -n saas-platform <notification-api-pod> -- npm run dbm:latest
```

## Benefits

✅ **Dynamic tenant discovery** - No hardcoded database names  
✅ **Centralized configuration** - Single source of truth in `tenant_master`  
✅ **Easy tenant onboarding** - Just add to `tenant_master` and create database  
✅ **Multi-environment support** - Different hosts/credentials per environment  
✅ **Caching** - Database configs are cached for performance  

## Migration Status

### Store111

- ✅ **tenant_master** database created
- ✅ **store111_commerce** - Existing (41 migrations)
- ✅ **store111_notification** - Migrations completed (7 tables)
  - `sms`
  - `firebase_registration`
  - `firebase_message`
  - `notification_templates`
  - `notification`
  - UUID update migrations applied

## Troubleshooting

### Clear tenant cache
```typescript
import tenantDbService from '@/common/services/tenant-database.service';
tenantDbService.clearCache('store111');
```

### Check tenant configuration
```sql
SELECT * FROM tenant_master.tenants WHERE db_name LIKE '%store111%';
```

### Verify migrations
```sql
-- Commerce
SELECT * FROM store111_commerce.knex_migrations ORDER BY id;

-- Notification
SELECT * FROM store111_notification.knex_migrations_tenant ORDER BY id;
```
