# Database & User Sync Technical Guide

This guide details how to manage the PostgreSQL database and synchronize users from external sources.

## 1. Prerequisites
- **PostgreSQL** running on port `5432`.
- **Commerce API** running on port `3001`.
- **Auth API (Keycloak)** running on port `3000`.

## 2. Database Commands (from `commerce-api` root)

### Run Migrations
```bash
npm run db:migrate
```

### Rollback Last Batch
```bash
npm run db:rollback
```

### Seed Default Permissions
```bash
npm run db:seed
```

---

## 3. User Sync Tools

### Initial Migration (JSON to DB)
If you have a `users.json` and want to import it into the new PostgreSQL tables:
```bash
npx ts-node scripts/migrate-users-to-db.ts
```

### External Mock & Keycloak Sync
To fetch fresh users from the mock API and sync them into both Keycloak and PostgreSQL:
```bash
# This script is idempotent (safe to run multiple times)
npx ts-node scripts/sync-users-from-mock.ts
```

### Sync Health Check
To verify that all users in PostgreSQL match their records in Keycloak:
```bash
npx ts-node scripts/check-sync-status.ts
```
This script will cross-reference emails, keycloak_ids, and active status, reporting any discrepancies.

---

## 4. Troubleshooting

### Port Conflicts
If port `3000` is busy, check for other node processes:
```bash
lsof -i :3000
kill -9 <PID>
```

### Keycloak Auth Failure (401/400)
Ensure the `KEYCLOAK_ADMIN_USER` and `KEYCLOAK_ADMIN_PASSWORD` in `commerce-api/scripts/sync-users-from-mock.ts` are correct and match your Keycloak admin credentials.

---

## 5. User Roles & Permissions

Current mapping between Keycloak and local DB:

| Keycloak Realm Role | Local Permission Name | Access Level |
| :--- | :--- | :--- |
| `admin` | `super_admin` | Global Management |
| `user` | `customer` | Standard Buying |
| `store_owner` | `store_owner` | Shop Management |
