# 📦 Zone4Food Keycloak - Complete Installation Guide

This document provides a comprehensive, step-by-step guide to installing, configuring, and deploying the Zone4Food Keycloak platform. It includes details on all available scripts and troubleshooting tips.

---

## 📋 1. Prerequisites

Before you begin, ensure your environment meets the following requirements:

- **Operating System**: Linux (Ubuntu 22.04 LTS recommended)
- **Resources**: Minimum 4GB RAM, 2 CPUs for a smooth experience (Keycloak + Databases + MicroK8s)
- **Tools**:
  - `curl`
  - `git`
  - `docker` (optional, for building images if not using MicroK8s build)
  - `microk8s` (installed via script below)

---

## 🚀 2. Quick Start

If you want to get up and running as fast as possible:

1.  **Setup Environment** (Installs MicroK8s and dependencies):
    ```bash
    ./scripts/setup-microk8s.sh
    source ~/.bashrc  # Refresh shell to pick up microk8s aliases
    ```

2.  **Deploy Platform**:
    ```bash
    ./scripts/deploy.sh
    ```

3.  **Verify**:
    ```bash
    ./scripts/health-check.sh
    ```

---

## 🛠️ 3. Detailed Installation & Deployment

Follow these steps for a complete understanding of the deployment process.

### Step 1: Environment Setup
We use MicroK8s as our Kubernetes distribution. The setup script installs MicroK8s, enables necessary addons (dns, storage, ingress, registry), and configures aliases.

```bash
# Run the setup script
./scripts/setup-microk8s.sh

# IMPORTANT: Reload your shell configuration
source ~/.bashrc
```

### Step 2: Build Service Images
The platform consists of several microservices and UI components. You need to build their Docker images.

```bash
# Build all services and UI components
./build-all-services.sh
```
*This script iterates through `services/` and `ui/` directories, building Docker images for each.*

### Step 3: Build & Deploy Keycloak Theme
The custom Zone4Food theme needs to be packaged into the Keycloak image.

**Option A: Full Rebuild (Recommended)**
Builds the custom Keycloak image, verifies translations, and imports it into MicroK8s.
```bash
./final-rebuild.sh
```

**Option B: Theme Only**
If you only changed the theme files (CSS/HTML) and want a quick update:
```bash
./build-and-deploy-theme.sh
```

### Step 4: Deploy to Kubernetes
Deploy the Helm chart to the cluster.

```bash
./scripts/deploy.sh
```
*This script uses `helm upgrade --install` to deploy the `zone4food-keycloak` chart with the configuration in `values.yaml`.*

---

## 📜 4. Script Reference

This repository contains various scripts to automate development and operations.

### Deployment & Build Scripts
| Script | Description |
|--------|-------------|
| `scripts/setup-microk8s.sh` | Installs MicroK8s, enables addons, and sets up aliases. |
| `scripts/deploy.sh` | Deploys the Helm chart to the `saas-platform` namespace. |
| `build-all-services.sh` | Builds Docker images for all APIs and Frontends. |
| `final-rebuild.sh` | Builds the custom Keycloak image with themes and imports it to MicroK8s. |
| `build-and-deploy-theme.sh` | Quickly builds and updates just the theme component. |
| `deploy-complete-theme.sh` | Orchestrates a full theme deployment (build + deploy). |
| `import-to-microk8s.sh` | Helper to save a local Docker image and import it into MicroK8s CTR. |
| `import-images.sh` | Batch imports common images into MicroK8s. |

### Diagnostic & Maintenance Scripts
| Script | Description |
|--------|-------------|
| `scripts/health-check.sh` | Checks the status of Pods, Services, and Ingress in the namespace. |
| `diagnose-arabic.sh` | Specific diagnostic tool for debugging Arabic localization issues. |
| `test-theme.sh` | Runs tests to verify theme integrity. |
| `fix_values.py` | Python script to programmatically adjust `values.yaml`. |
| `install-theme-manual.sh` | Manual fallback script for installing themes if automation fails. |

### Database Tools (`scripts/`)
| Script | Description |
|--------|-------------|
| `scripts/db-cli.sh` | Opens a psql shell inside the PostgreSQL pod. |
| `scripts/db-port-forward.sh`| Forwards PostgreSQL port (5432) to localhost. |
| `scripts/mongo-cli.sh` | Opens a mongosh shell inside the MongoDB pod. |
| `scripts/mongo-port-forward.sh` | Forwards MongoDB port (27017) to localhost. |

---

## ❓ 5. Troubleshooting

### "ImagePullBackOff" or "ErrImageNeverPull"
- **Cause**: MicroK8s cannot find the image locally and `imagePullPolicy` is set to `Never` or `IfNotPresent`.
- **Fix**: Ensure you imported the image:
  ```bash
  docker save <image-name> | microk8s ctr image import -
  ```
  Or use the helper: `./import-to-microk8s.sh <image-name>`

### Database Connection Failed
- **Cause**: Kubernetes secrets might not match `values.yaml` or the database pod isn't ready.
- **Fix**:
  1. Check database pods: `kubectl get pods -n saas-platform`
  2. Verify secrets: `kubectl get secrets -n saas-platform`

### Ingress 502/503 Errors
- **Cause**: The backend service is not ready or failing health checks.
- **Fix**: Check logs of the specific service:
  ```bash
  kubectl logs -n saas-platform -l app=<service-name>
  ```

### "Permission Denied" in Scripts
- **Cause**: Scripts might not have execution bits set.
- **Fix**:
  ```bash
  chmod +x *.sh scripts/*.sh
  ```
