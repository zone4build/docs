# Walkthrough - Database Access Tools

I have added several tools to help you manage the database in your cluster.

## New Utility Scripts
I've added two scripts in the `scripts/` directory to make it easy to connect to the database from your terminal.

### 1. Port Forwarding
Use this script to access the PostgreSQL database using your local database client (e.g., DBeaver, TablePlus, or `psql`).

**Command:**
```bash
./scripts/db-port-forward.sh
```
It will map the cluster's PostgreSQL service to `localhost:5432`.

### 2. Direct CLI Access
Use this script to open an interactive `psql` shell directly inside the database pod.

**Command:**
```bash
./scripts/db-cli.sh
```

## Web-based Database UI (Adminer)
I have integrated **Adminer** into the Helm chart. Adminer is a lightweight, single-file database management tool.

### Configuration
Added to `values.yaml`:
```yaml
adminer:
  enabled: true
  host: db.zone4food.com
  ...
```

### External Access & DNS Configuration
To access Adminer externally at `https://db.zone4food.com`, you need to ensure your DNS is configured:

1.  **DNS Record**: Create a CNAME or A record for `db.zone4food.com` pointing to your cluster's Ingress controller (likely the same IP/hostname as `admin.zone4food.com`).
2.  **SSL/TLS**: The Ingress is configured to use `cert-manager` with the `letsencrypt-prod` issuer. It will automatically attempt to provision a certificate once the DNS is propagated.
3.  **Cloudflare**: If you are using Cloudflare, ensure the "Orange Cloud" (Proxy) is enabled if you want Cloudflare's protection/SSL, or disabled ("Grey Cloud") if you want direct access to the cluster's certificates.

### Accessing the UI
Once DNS is set, visit: [https://db.zone4food.com](https://db.zone4food.com)

**Login Details:**
- **System:** PostgreSQL
- **Server:** `postgresql-service` (automatically filled)
- **Username:** `keycloak`
- **Password:** `admin` (Check your `values.yaml` if you changed it)
- **Database:** `keycloak`


## MongoDB Tools

I've added similar tools for MongoDB to help you manage your NoSQL data.

### 1. MongoDB Port Forwarding
Use this script to access MongoDB using your local client (e.g., MongoDB Compass).

**Command:**
```bash
./scripts/mongo-port-forward.sh
```
It will map the cluster's MongoDB service to `mongodb://localhost:27017`.

### 2. MongoDB Direct CLI Access
Use this script to open an interactive `mongosh` shell directly inside the MongoDB pod.

**Command:**
```bash
./scripts/mongo-cli.sh
```

## Web-based MongoDB UI (Mongo Express)

I have integrated **Mongo Express** into the Helm chart.

### Configuration
Added to `values.yaml`:
```yaml
mongoExpress:
  enabled: true
  host: mongo.zone4food.com
  ...
```

## Logging Tools (Loki + Grafana)

I've added a professional logging stack to aggregate and search through logs from all pods.

### Web-based Log UI (Grafana)

Accessible at: [https://grafana.zone4food.com](https://grafana.zone4food.com)

**How to use:**
1.  Log in with the credentials below.
2.  Click on the **"Explore"** icon (compass) in the left sidebar.
3.  Ensure "Loki" is selected as the data source.
4.  Use the query builder to filter by `app`, `namespace`, or `pod`.

**Login Details:**
- **User:** `admin`
- **Password:** `admin`

**Documentation**: For more details on searching and filtering logs, see [GRAFANA-GUIDE.md](file:///home/user/projects/zone4food-keycloak/GRAFANA-GUIDE.md).

**Configuration:**
- **Loki**: Stores the logs.
- **Promtail**: Automatically collects logs from every container in the cluster.


## 📈 Metrics Monitoring (Prometheus)

The system now collects real-time performance metrics from all nodes and pods.

**Dashboards available in Grafana:**
1.  **Kubernetes Cluster**: CPU/RAM/Node health.
2.  **PostgreSQL Overview**: Query performance and DB health.
3.  **MongoDB Overview**: Operations/s and storage usage.

---

## 💾 Automated Backups

Your data is automatically backed up daily to ensure you never lose information.

**Schedule:**
- **PostgreSQL**: Daily at 02:00 AM (Retained for 7 days).
- **MongoDB**: Daily at 03:00 AM (Retained for 7 days).

**Storage Location:**
Backups are stored in a dedicated Persistent Volume (`database-backups-pvc`) within the cluster.

### 🔍 How to verify and check your backups
Since the backups are stored inside the cluster, you can list them by running a temporary pod:

```bash
kubectl run backup-check -n saas-platform --image=busybox --restart=Never --rm -it --overrides='
{
  "spec": {
    "containers": [
      {
        "name": "backup-check",
        "image": "busybox",
        "command": ["ls", "-lh", "/backups"],
        "volumeMounts": [{"name": "vol", "mountPath": "/backups"}]
      }
    ],
    "volumes": [{"name": "vol", "persistentVolumeClaim": {"claimName": "database-backups-pvc"}}]
  }
}'
```

### 📥 How to download a backup to your computer
1. Start a temporary "sleeping" pod to hold the volume open:
   ```bash
   kubectl run backup-helper -n saas-platform --image=busybox --restart=Never --overrides='{"spec":{"containers":[{"name":"helper","image":"busybox","command":["sleep","3600"],"volumeMounts":[{"name":"vol","mountPath":"/backups"}]}],"volumes":[{"name":"vol","persistentVolumeClaim":{"claimName":"database-backups-pvc"}}]}}'
   ```
2. Download the file using `kubectl cp`:
   ```bash
   kubectl cp saas-platform/backup-helper:/backups/NAME_OF_YOUR_BACKUP.sql.gz ./local_backup.sql.gz
   ```
3. Remove the helper pod:
   ```bash
   kubectl delete pod backup-helper -n saas-platform
   ```

---

## External Access
To access any of these UIs externally, remember to point your DNS (CNAME/A records) for `db.zone4food.com`, `mongo.zone4food.com`, and `grafana.zone4food.com` to your Ingress IP.

To access Mongo Express externally at `https://mongo.zone4food.com`, follow the same DNS steps as for Adminer (CNAME/A record pointing to your Ingress).

**Login Details:**
- **System:** MongoDB
- **Server:** `mongodb-service` (automatically handled)
- **Basic Auth User:** `admin`
- **Basic Auth Pass:** `admin`

## Verification
The templates for PostgreSQL (Adminer) and MongoDB (Mongo Express) are ready and include the necessary Ingress rules for external access.
