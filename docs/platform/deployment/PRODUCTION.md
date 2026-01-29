# Production Deployment Guide 🚀

This guide describes how to deploy the Zone4Food SaaS Platform to a **Production** environment using MicroK8s, Helm, and Let's Encrypt SSL.

## 📋 Prerequisites

1.  **MicroK8s Cluster**: A running MicroK8s cluster (v1.28+ recommended).
    ```bash
    microk8s status --wait-ready
    ```
2.  **Addons Enabled**:
    ```bash
    microk8s enable dns ingress cert-manager helm3 hostpath-storage registry
    ```
3.  **DNS Configuration**: You must own a domain (e.g., `zone4food.com`) and configure valid DNS records.

## 🌍 DNS Configuration (Flat Domain Strategy)

For production, we use a **Flat Domain** structure for better isolation and SSL management.
You must create **A Records** (or CNAMEs) pointing to your cluster's Public IP for EACH service:

| Service | Domain | Description |
| :--- | :--- | :--- |
| **Keycloak** | `auth-production.zone4food.com` | Authentication Service |
| **Admin UI** | `admin-production.zone4food.com` | Administrative Dashboard |
| **Client UI** | `app-production.zone4food.com` | Customer/Client App |
| **Tenant1 UI** | `tenant1-production.zone4food.com` | Demo Tenant |
| **API** | `api-production.zone4food.com` | Backend APIs (shared) |
| **Grafana** | `grafana-production.zone4food.com` | Monitoring Dashboard |
| **DB Admin** | `db-production.zone4food.com` | Adminer (Database UI) |
| **Mongo UI** | `mongo-production.zone4food.com` | Mongo Express |

> ⚠️ **Important:** Ensure all these domains resolve to your server before deploying, or SSL generation will fail.

## ⚙️ Configuration (`values-production.yaml`)

The production configuration is located at `charts/zone4food/values-production.yaml`.
Key settings:
- **Replicas**: Increased for High Availability (e.g., `replicaCount: 2`).
- **Resources**: Higher CPU/Memory limits.
- **SSL**: Enabled with `letsencrypt-prod`.
- **Monitoring**: Enabled (Grafana + Loki + Prometheus).
- **Backups**: Enabled schedules for PostgreSQL and MongoDB.

## 🚀 Deployment

We provide a dedicated script for production deployment that handles namespace creation and dependency checks.

1.  **Run the Deployment Script:**
    ```bash
    ./scripts/deploy-production.sh
    ```
    *This script effectively runs:*
    ```bash
    microk8s helm3 upgrade --install zone4food-prod ./charts/zone4food \
      --namespace production \
      --create-namespace \
      --values ./charts/zone4food/values-production.yaml \
      --wait \
      --timeout 10m0s
    ```

2.  **Verify Deployment:**
    ```bash
    microk8s kubectl get pods -n production
    ```
    Ensure all pods are `Running`.

## 🔒 SSL Certificates (Multi-Domain)

We use a **Multi-Domain Certificate** strategy because HTTP-01 validation (required for our setup) does not support Wildcards.

1.  **Apply the Certificate Resource:**
    (This is usually done once, or if domains change)
    ```bash
    microk8s kubectl apply -f charts/zone4food/multi-domain-certificate.yaml -n production
    ```

2.  **Check Status:**
    ```bash
    microk8s kubectl get certificate -n production
    ```
    Wait for `READY` to be `True`.

3.  **Troubleshooting SSL:**
    - If `Ready` is `False`, check status:
      ```bash
      microk8s kubectl describe certificate -n production
      microk8s kubectl get challenges -n production
      ```
    - **Handshake Failure (552/525)**: Usually means Cloudflare/Client cannot talk to the Origin. Check if `curl -k https://localhost` works on the server. If yes, it's a Cloudflare propagation issue. Wait 5-10 mins.

## 📊 Monitoring & Maintenance

- **Grafana**: Access at `https://grafana-production.zone4food.com` (Default user: `admin` / Password: in values file).
- **Logs**:
    ```bash
    microk8s kubectl logs -n production -l app=keycloak
    ```
- **Updates**: Modify `values-production.yaml` and re-run `./scripts/deploy-production.sh`.

## 🛑 Common Issues & Fixes

### 1. "ClusterRole ... exists and cannot be imported"
**Cause:** Conflicting global resources (like `promtail` ClusterRole) from another deployment.
**Fix:** We have disabled `promtail` and `nodeExporter` in production config to avoid this. If it persists, ensure no other conflicting releases exist (`helm list -A`).

### 2. "SSL Handshake Failure"
**Cause:** Certificate not ready or Cloudflare cache.
**Fix:** Verify `kubectl get certificate` is Ready. Then purge Cloudflare cache or wait.

### 3. "Ingress 404 Not Found"
**Cause:** Ingress not created or Hostname mismatch.
**Fix:** Check `kubectl get ingress -n production`. Ensure your browser URL matches the HOST exactly.
