# Local Development and Maintenance Guide

This guide documents the local development workflow using the MicroK8s registry (`localhost:32000`) and provides a reference for common maintenance tasks and troubleshooting commands used to resolve recent issues (Notification API migration, Commerce API database, etc.).

## 1. Local Docker Registry Setup

Instead of exporting/importing tarballs, we use the built-in MicroK8s registry for faster iteration.

### Prerequisites
Ensure the registry is enabled:
```bash
microk8s enable registry
```
This starts a registry at `localhost:32000`.

## 2. Building and Pushing Images

When you modify code, you must build the image, tag it for the local registry, and push it.

### Generic Workflow
1.  **Build**: `docker build -t localhost:32000/zone4build/<service-name>:local -f services/<service-name>/Dockerfile .`
2.  **Push**: `docker push localhost:32000/zone4build/<service-name>:local`
3.  **Deploy**: Run Helm upgrade (see Section 3).

### Specific Build Commands
Run these from the root `workspace/` directory:

**Notification API:**
```bash
# Note: Use service directory context for Notification API
docker build --no-cache -t localhost:32000/zone4build/notification-api:local -f services/notification-api/Dockerfile .
docker push localhost:32000/zone4build/notification-api:local
```

**Commerce API:**
```bash
docker build --no-cache -t localhost:32000/zone4build/commerce-api:local -f services/commerce-api/Dockerfile .
docker push localhost:32000/zone4build/commerce-api:local
```

**Auth API:**
```bash
docker build --no-cache -t localhost:32000/zone4build/auth-api:local -f services/auth-api/Dockerfile .
docker push localhost:32000/zone4build/auth-api:local
```

**Config API:**
```bash
docker build --no-cache -t localhost:32000/zone4build/config-api:local -f services/config-api/Dockerfile .
docker push localhost:32000/zone4build/config-api:local
```

**Doc API:**
```bash
docker build --no-cache -t localhost:32000/zone4build/doc-api:local -f services/doc-api/Dockerfile .
docker push localhost:32000/zone4build/doc-api:local
```

## 3. Deployment (Helm)

To apply changes (image updates, config changes), use `helm upgrade`. This will restart pods and trigger hooks (migrations/seeders).

```bash
microk8s helm upgrade saas-platform ./charts/zone4food \
  -n saas-platform \
  -f charts/zone4food/values-prod.yaml
```

**Note**: Ensure `values-prod.yaml` is configured to use your local images:
```yaml
image:
  repository: localhost:32000/zone4build/notification-api
  tag: local
  pullPolicy: Always  # Important for picking up new pushes
```

## 4. Maintenance & Troubleshooting Commands

### Database Credentials Fix (Tenant Master)
If `tenant_master` credentials revert to `postgres`/`farah` (causing `KnexTimeoutError`), reset them to `keycloak`/`admin`:

```bash
microk8s kubectl exec -n saas-platform postgresql-0 -- bash -c "PGPASSWORD=admin psql -U keycloak -d tenant_master -c \"UPDATE tenants SET db_user='keycloak', db_password='admin';\""
```

**Verification**:
```bash
microk8s kubectl exec -n saas-platform postgresql-0 -- bash -c "PGPASSWORD=admin psql -U keycloak -d tenant_master -c \"SELECT * FROM tenants;\""
```

### Dealing with Stuck Jobs
If a migration or seeder job hangs or fails, you must delete it before Helm can retry it.

**Delete Migration Job:**
```bash
microk8s kubectl delete job saas-platform-notification-api-mig -n saas-platform
```

**Delete Seeder Job:**
```bash
microk8s kubectl delete job saas-platform-notification-api-seed -n saas-platform
```

### Viewing Logs
**Notification API Logs:**
```bash
microk8s kubectl logs -n saas-platform -l app.kubernetes.io/name=zone4food-saas-platform-notification-api -f
```

**Migration Job Logs:**
```bash
microk8s kubectl logs -n saas-platform -l job-name=saas-platform-notification-api-mig -f
```

### Rollback Failed Deployment
If a Helm upgrade gets stuck or breaks something:
```bash
microk8s helm rollback saas-platform <REVISION_NUMBER> -n saas-platform
# Example: microk8s helm rollback saas-platform 35 -n saas-platform
```

## 5. Recent Fixes Reference

- **Notification Migrations**: Fixed ESM syntax (`export const`) to CommonJS (`exports.xxx`) in `.cjs` files.
- **Connecton Timeouts**: Increased `acquireTimeoutMillis` to 60000.
- **Seeders**: Updated `commerce-api` and `notification-api` seeders to use `keycloak`/`admin` credentials to prevent overwriting `tenant_master` with incorrect defaults.
