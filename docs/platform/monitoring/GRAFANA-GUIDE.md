# Grafana: Logs & Metrics Guide

This guide explains how to use the professional observability stack (Loki for logs, Prometheus for metrics) implemented in the `saas-platform` namespace.

## 🚀 Getting Started

### Access
- **URL**: [https://grafana.zone4food.com](https://grafana.zone4food.com)
- **Username**: `admin`
- **Password**: `admin`

---

## 🔍 How to Search Logs

Grafana uses **Loki** as its log aggregation engine. Loki uses a syntax called **LogQL**.

> [!IMPORTANT]
> **Syntax Rule**: You cannot search by just typing the app name (e.g., `commerce-api`). This will cause a `syntax error: unexpected IDENTIFIER`. 
> 
> You **MUST** wrap labels in curly braces: `{app="commerce-api"}`.

### LogQL Quick Start Table
| Goal | Correct LogQL Syntax |
| :--- | :--- |
| **All logs for an app** | `{app="commerce-api"}` |
| **Search for specific text** | `{app="commerce-api"} |= "error"` |
| **Exclude specific text** | `{app="commerce-api"} != "debug"` |
| **Logs for a specific pod** | `{pod="adminer-556b97c75-bsgkf"}` |
| **Logs for a namespace** | `{namespace="saas-platform"}` |

### Step-by-Step Search:
1.  **Open Explore**: Click the **Compass icon (Explore)** in the left sidebar.
2.  **Select Data Source**: Ensure **"Loki"** is selected in the dropdown at the top left.
3.  **Query Builder**: Use the "Label filter" to find specific logs:
    *   `app`: Select the application (e.g., `keycloak`, `commerce-api`).
    *   `pod`: Select a specific pod instance.
    *   `container`: Select a container within the pod.
4.  **Live Tail**: Click the **"Live"** button in the top right to watch logs in real-time.
5.  **Time Range**: Use the time picker to see historical logs (e.g., "Last 1 hour", "Yesterday").

---

## 🛠 Troubleshooting Common Issues

### 1. "No data" in Explore
- Check if **Promtail** is running: `kubectl get pods -n saas-platform -l app=promtail`
- Promtail is the agent that "ships" logs to Loki. If it's down, no logs will appear.

### 2. Password Not Working
- If the password `admin` doesn't work, it's possible the Grafana pod hasn't restarted yet.
- Force a restart: `kubectl delete pod -n saas-platform -l app=grafana`

### 3. Service Not Reachable
- Ensure your DNS for `grafana.zone4food.com` points to the cluster's Ingress IP.
- Check Ingress status: `kubectl get ingress -n saas-platform grafana-ingress`

---

## 💡 Advanced Queries (LogQL)

You can also write manual queries in the "Query" field:

- **Filter by text**: `{app="keycloak"} |= "error"`
- **Count errors over time**: `count_over_time({app="keycloak"} |= "error" [5m])`
- **Regex filter**: `{app=~"sp-.*"} |~ "Failed to.*"`

---

## 📈 How to See Metrics (Prometheus)

While Loki is for **logs** (text), Prometheus is for **metrics** (numbers and graphs).

### Step-by-Step Metrics View:
1.  **Open Explore**: Click the **Compass icon (Explore)** in the left sidebar.
2.  **Select Data Source**: Ensure **"Prometheus"** is selected in the dropdown at the top left (it is usually the default).
3.  **Metric Browser**: Click the **"Metric browser"** button to see all available numbers.
4.  **Common Metrics to try**:
    *   `node_memory_MemAvailable_bytes`: Available RAM on your nodes.
    *   `container_cpu_usage_seconds_total`: CPU usage by container.
    *   `kube_pod_status_phase`: Current status of all pods (Running, Pending, etc.).

---

### ⚠️ Node vs. Pod Metrics (Difference)

It is important to know which "level" you are measuring:

| Metric Type | Example Metric | What it measures |
| :--- | :--- | :--- |
| **Node (Hardware)** | `node_memory_MemAvailable_bytes` | The total memory of the whole server. |
| **Pod (Container)** | `container_memory_usage_bytes` | Memory used by one specific app (e.g., Keycloak). |

> [!CAUTION]
> If you filter a **Node metric** by `namespace`, you are still seeing the memory for the **whole server**, not just that namespace. 

### Useful Pod Metrics:
- **Pod Memory Usage**: `sum(container_memory_usage_bytes{kubernetes_namespace="saas-platform", pod=~"keycloak-.*"})`
- **Pod CPU Usage**: `sum(rate(container_cpu_usage_seconds_total{kubernetes_namespace="saas-platform"}[5m])) by (pod)`

---

## 📊 How to Create a "Cluster Health" Dashboard

To see everything in one view (instead of using "Explore"), you should create a Dashboard.

### Step 1: Create the Dashboard
1.  Click the **"+" (Plus icon)** in the top right or sidebar and select **Dashboard**.
2.  Click **"Add a new panel"**.

### Step 2: Add CPU Usage (%)
1.  In the **Query** field (bottom), ensure **Prometheus** is selected.
2.  Enter this query:
    ```promql
    100 - (avg(irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
    ```
3.  On the right (**Panel options**):
    *   **Title**: "Cluster CPU Usage (%)"
    *   **Unit**: `Misc -> Percent (0-100)`
4.  Click **Apply** (top right).

### Step 3: Add Memory Usage (%)
1.  Click **"Add"** (top right) -> **Visualization**.
2.  Enter this query:
    ```promql
    100 * (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes))
    ```
3.  On the right:
    *   **Title**: "Cluster Memory Usage (%)"
    *   **Unit**: `Misc -> Percent (0-100)`
4.  Click **Apply**.

### Step 4: Add Top Pods by Memory (List)
1.  Click **"Add"** -> **Visualization**.
2.  In the right sidebar, change the **Visualization type** to **Table**.
3.  Enter this query:
    ```promql
    sum(container_memory_usage_bytes{kubernetes_namespace="saas-platform"}) by (pod)
    ```
4.  On the right:
    *   **Title**: "Top Pods by RAM"
    *   **Unit**: `Data (Metric) -> bytes`
5.  Click **Apply**.

### Step 5: Save
1.  Click the **Save icon** (floppy disk) in the top right.
2.  Name it **"Cluster Health Dashboard"**.

---

---

## 🔔 How to Add and Manage Alerts

There are two ways to manage alerts in this cluster:

### 1. Prometheus-managed Alerts (Recommended for Cluster Health)
These are hard-coded in the cluster configuration (in `templates/monitoring/prometheus.yaml`). 
*   **Example included**: `InstanceDown` alert triggers if any service is down for 5 minutes.
*   **How to see them**: In Grafana, click the **Alerting icon (Bell)** -> **Alert rules**. You will see rules managed by the "Prometheus" datasource.

### 2. Grafana-managed Alerts (Easiest for UI users)
You can create alerts directly from any chart you've built.

**Step-by-step UI Alert:**
1.  Open your dashboard and click the **Title** of a chart (e.g., "Memory Usage").
2.  Select **Edit**.
3.  Click the **Alert** tab (next to Query/Transform).
4.  Click **Create alert rule from this panel**.
5.  **Set threshold**: e.g., "When Memory Usage is `Above` 90".
6.  **Set evaluation**: e.g., "Evaluate every `1m` for `5m`".
7.  **Notifications**: Link it to your **Contact point** (Email/Slack/Discord).

### 3. Critical Alert URLs
If you are asked for connection details in the UI:
*   **Prometheus Rules URL**: `http://prometheus-service:9090`
*   **Alertmanager URL**: `http://alertmanager-service:9093`

---

---

## 💬 How to Connect Grafana to Slack

I have already pre-configured the cluster to send critical alerts to Slack. However, if you want to create **manual alerts** from Grafana UI, follow these steps:

### Step 1: Add Slack as a Contact Point
1.  In Grafana, click the **Alerting icon (Bell)** -> **Contact points**.
2.  Click **"Add contact point"**.
3.  **Name**: "Slack-Alerts".
4.  **Integration**: Select **Slack**.

> [!IMPORTANT]
> **If you see `not_allowed_token_type`:**
> This happens if you paste a Webhook URL into the "Token" field.
> 1. Scroll down to the **"Webhook URL"** field.
> 2. Paste your URL `https://hooks.slack.com/services/...` **ONLY** in that field.
> 3. **Leave "Token" empty.**
> 4. Select **"Webhook"** as the Recipient Type (if available).

> [!NOTE]
> **If you are using a Bot Token (`xoxb-...`):**
> 1. Paste it into the **Token** field.
> 2. You **must** invite your Bot to the channel by typing `/invite @YourAppName` in Slack.

6.  Click **"Test"** and check your Slack channel.
7.  Click **"Save contact point"**.

---

## 🏗 Stack Architecture

- **Loki**: The central database for **logs**.
- **Prometheus**: The central database for **metrics**.
- **Promtail**: Agent that sends logs to Loki.
- **Node Exporter**: Agent that sends hardware metrics (CPU/RAM) to Prometheus.
- **Kube-State-Metrics**: Agent that sends Kubernetes object statuses to Prometheus.
- **Grafana**: The frontend UI used to visualize everything.
