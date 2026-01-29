# 🏛️ Multi-Tenancy Architecture (Service-Aware Isolation)

This project utilizes a **State-of-the-Art Multi-Tenant, Multi-Database Architecture** (Option B) for maximum scalability and production reliability.

## 🏗️ Architecture Overview

The system transitions from a "shared database" model to a "central switchboard" model where each microservice can reside on its own dedicated physical database server.

### 1. Central Registry (`tenant_master`)
A dedicated database that acts as the source of truth for all tenant configurations across all microservices.
- **Table**: `tenants`
- **Primary Key**: `(tenant_id, service_type)`

### 2. Local Registry Management (`db-master`)
Each service manages its own portion of the central registry via a `db-master` folder at its root:
- **Location**: `services/[service-name]/db-master/`
- **Contents**: 
  - `knexfile.js`: Configured to connect specifically to the `tenant_master` database.
  - `migrations/`: Registry schema definitions.
  - `seeds/`: Service-specific tenant entries.

### 3. Service Data Separation
Each microservice is physically isolated at the database level:
- **Commerce API**: Connects to `zone4food_commerce`.
- **Notification API**: Connects to `zone4food_notification`.

## 🛰️ How Routing Works

Every request identifies the tenant via the `x-tenant-id` header (or `clientid`). The middleware then performs the following steps:

1.  **Registry Lookup**: Queries `tenant_master` for the entry where `tenant_id = [x-tenant-id]` AND `service_type = [current_service]`.
2.  **Dynamic Connection**: Builds a dedicated Knex connection pool using the `db_host`, `db_name`, and credentials returned from the registry.
3.  **Isolation**: For the duration of that request, all database queries are scoped to that specific tenant's physical database and protected by a session-level `app.tenant_id`.

### Adding a New Tenant or Service Pointer
To add a new tenant or move a service to a new server:
1.  **Spin up the database** on the target server.
2.  **Update the Seed**: Add the new tenant details to `services/[service-name]/db-master/seeds/`.
3.  **Deploy to Registry**: Run the management command from the service root:
    ```bash
    npx knex seed:run --knexfile db-master/knexfile.js
    ```
4.  **Sync Schema**: Run the sync utility to apply migrations to the new database (and all others):
    ```bash
    node sync-tenants.js
    ```
5.  **Zero Downtime**: The APIs immediately begin routing traffic to the new location without needing a restart or code change.

## 🔄 Syncing All Tenants (The "Fleet" Update)

As your project grows to 100+ databases, you need a way to keep them all in sync. I have provided a `sync-tenants.js` script in the root of both `Commerce` and `Notification`.

**How it works:**
- It connects to `tenant_master`.
- It finds every **Active** tenant for that specific service.
- It iterates through each physical database and runs `knex migrate:latest`.

**When to use it:**
- After you add a new tenant to the registry.
- After you create a new migration for your service and want to apply it to **all developers/clients** at once.

---

## ✅ Core Benefits
- **Physical Isolation**: A bug in one service cannot affect another's data.
- **Hardware Optimization**: Scale your Commerce database horizontally while keeping Notifications on a smaller, cheaper instance.
- **Multi-Region Ready**: Move specific tenants to databases in different geographic regions at the click of a button in the registry.

**Status**: 🟢 Fully Implemented | **Version**: 2.0.0 (Service-Aware)
