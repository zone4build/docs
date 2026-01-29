# 📊 Grafana & Prometheus Cheat Sheet

Here are the essential PromQL queries to monitor your Kubernetes cluster and Server resources. You can paste these directly into Grafana's "Explore" view or use them to build new dashboards.

## 🖥️ Server (Node) Metrics
*These queries use **node-exporter** metrics to show physical server/node statistics.*

### 1. CPU Usage % (Total per Node)
Calculates the total CPU usage percentage (100% - Idle %).
```promql
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

### 2. RAM Usage %
Calculates the percentage of persistent memory used.
```promql
(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100
```
**Absolute Value (Bytes):**
```promql
node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes
```

### 3. Storage Usage % (Root Partition)
Disk usage percentage for the root filesystem/mount.
```promql
100 - ((node_filesystem_avail_bytes{mountpoint="/"} * 100) / node_filesystem_size_bytes{mountpoint="/"})
```
**Total Disk Space Available (Bytes):**
```promql
node_filesystem_avail_bytes{mountpoint="/"}
```

---

## 📦 Pod/Container Metrics
*These queries use standard cAdvisor/Kubelet metrics to show resource usage for specific Pods (e.g., Keycloak).*

### 4. Pod CPU Usage (Cores)
Shows how many CPU cores a specific pod is actively using.
```promql
sum(rate(container_cpu_usage_seconds_total{namespace="saas-platform", image!=""}[5m])) by (pod)
```
*To filter for Keycloak specifically:*
```promql
sum(rate(container_cpu_usage_seconds_total{namespace="saas-platform", pod=~"zone4food.*keycloak.*", image!=""}[5m])) by (pod)
```

### 5. Pod RAM Usage (Bytes)
Shows the current working set memory (RSS + Cache) for pods.
```promql
sum(container_memory_working_set_bytes{namespace="saas-platform", image!=""}) by (pod)
```

### 6. JVM Memory Usage (Keycloak Specific)
Since metrics are enabled in Keycloak (via internal endpoints or JMX exporter if configured), checking heap usage:
```promql
jvm_memory_bytes_used{area="heap"}
```
*(Note: Requires Metrics Subsystem to be enabled and scraped, which we disabled to fix the crash. Use Pod RAM Usage #5 instead for now.)*
