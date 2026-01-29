# 🔄 CI/CD Workflow Guide

This document describes the end-to-end process for building, pushing, and deploying updates to the Zone4Food SaaS Platform.

## 🏗️ Build Process (GitHub Actions)

Updates are automatically built and pushed to the GitHub Container Registry (GHCR) whenever changes are pushed to the `main` branch.

### 1. Make Changes
Modify the code in the appropriate directory (e.g., `ui/admin/`, `services/commerce-api/`).

### 2. Commit and Push
Commit your changes and push them to the `main` branch:
```bash
git add .
git commit -m "feat: your change summary"
git push origin main
```

### 3. Automated Build
The GitHub Action defined in `.github/workflows/cd.yml` will trigger. It performs the following:
- Logs into GHCR.
- Builds Docker images for all modified components.
- Pushes the images to `ghcr.io/sanofimbm/zone4food-keycloak/<app-name>:main`.

---

## 🚀 Deployment Process (Manual Trigger)

Currently, the deployment to the Kubernetes cluster is a manual step to ensure control over the production environment.

### 1. Prerequisite: Helm Configuration
Ensure `charts/zone4food/values.yaml` is configured to pull from GHCR for the service you updated. 
Example for `adminUi`:
```yaml
adminUi:
  image:
    repository: ghcr.io/sanofimbm/zone4food-keycloak/admin
    tag: main
    pullPolicy: Always
```

### 2. Run Deployment Script
From the project root, run the deployment script with the `--upgrade` flag:
```bash
./scripts/deploy.sh --upgrade
```

This script will:
- Lint the Helm chart.
- Trigger a Helm upgrade in the `saas-platform` namespace.
- Wait for the new pods to become ready.

---

## 📉 Monitoring Rollout

You can monitor the progress of the deployment using `kubectl`:

### Check Pod Images
Verify that the pods are using the latest registry and tag:
```bash
kubectl get pods -n saas-platform -l app=admin-ui -o jsonpath='{.items[0].spec.containers[0].image}'
```

### View Logs
If a pod is restarting, check the logs for errors:
```bash
kubectl logs -n saas-platform -l app=admin-ui --tail=50
```

---

## 📝 Example: Updating to v3.0
1. Edit `ui/admin/app/page.tsx` -> change header to `v3.0`.
2. Commit and push to `main`.
3. Wait for GitHub Action to finish (check the Actions tab on GitHub).
4. Run `./scripts/deploy.sh --upgrade` on the server.
5. Verify at `https://admin.zone4food.com`.
