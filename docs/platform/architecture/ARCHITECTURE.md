# 🏗️ Architecture Zone4Food Keycloak

Documentation technique de l'architecture complète du système d'authentification Zone4Food.

## 📋 Table des Matières

- [Vue d'ensemble](#vue-densemble)
- [Architecture Infrastructure](#architecture-infrastructure)
- [Architecture Applicative](#architecture-applicative)
- [Architecture Réseau](#architecture-réseau)
- [Architecture Sécurité](#architecture-sécurité)
- [Architecture Données](#architecture-données)
- [Architecture Multi-Tenant](#architecture-multi-tenant)
- [Architecture Stockage Cloud](#architecture-stockage-cloud)
- [Flux d'authentification](#flux-dauthentification)
- [Scalabilité](#scalabilité)
- [Résilience](#résilience)

---

## 🎯 Vue d'ensemble

### Stack Technologique
```
┌─────────────────────────────────────────────────────────┐
│                    INFRASTRUCTURE                        │
├─────────────────────────────────────────────────────────┤
│  OS          │ Ubuntu 22.04 LTS                          │
│  Container   │ Docker 24.0+                              │
│  Orchestration│ Kubernetes (MicroK8s 1.28)               │
│  Ingress     │ Nginx Ingress Controller                  │
│  Cert Manager│ cert-manager (Let's Encrypt)             │
├─────────────────────────────────────────────────────────┤
│                     APPLICATION                          │
├─────────────────────────────────────────────────────────┤
│  Auth Server │ Keycloak 16.1.1                          │
│  Database    │ PostgreSQL 15                             │
│  Protocol    │ OpenID Connect / OAuth 2.0               │
├─────────────────────────────────────────────────────────┤
│                      FRONTEND                            │
├─────────────────────────────────────────────────────────┤
│  Theme       │ Custom Zone4Food Theme                    │
│  CSS         │ CSS Variables + Custom                    │
│  JS          │ Vanilla JavaScript                        │
│  Templates   │ FreeMarker (FTL)                         │
└─────────────────────────────────────────────────────────┘
```

---

## 🏛️ Architecture Infrastructure

### Diagramme complet
```
                          ┌─────────────┐
                          │   Internet  │
                          └──────┬──────┘
                                 │
                                 │ HTTPS (443)
                                 │
                    ┌────────────▼────────────┐
                    │    DNS (Route53 / CF)   │
                    │  auth.zone4food.com     │
                    └────────────┬────────────┘
                                 │
                                 │
              ┌──────────────────▼──────────────────┐
              │     Load Balancer (Cloud/HW)        │
              │       IP: XX.XX.XX.XX               │
              └──────────────────┬──────────────────┘
                                 │
                                 │
         ┌───────────────────────▼───────────────────────┐
         │           Kubernetes Cluster                   │
         │              (MicroK8s)                        │
         │                                                │
         │  ┌─────────────────────────────────────────┐  │
         │  │    Nginx Ingress Controller             │  │
         │  │    - SSL Termination (TLS 1.3)          │  │
         │  │    - Rate Limiting                      │  │
         │  │    - Request Routing                    │  │
         │  └──────────────┬──────────────────────────┘  │
         │                 │                              │
         │                 │                              │
         │  ┌──────────────▼──────────────────────────┐  │
         │  │         Service (ClusterIP)             │  │
         │  │    keycloak-service:8080                │  │
         │  └──────────────┬──────────────────────────┘  │
         │                 │                              │
         │        ┌────────┴────────┐                     │
         │        │                 │                     │
         │  ┌─────▼─────┐    ┌─────▼─────┐              │
         │  │ Keycloak  │    │ Keycloak  │              │
         │  │   Pod 1   │    │   Pod 2   │              │
         │  │           │    │           │              │
         │  │ Replica 1 │◄──►│ Replica 2 │              │
         │  │           │    │           │              │
         │  │ JGroups   │    │ JGroups   │              │
         │  │ Cluster   │    │ Cluster   │              │
         │  └─────┬─────┘    └─────┬─────┘              │
         │        │                 │                     │
         │        └────────┬────────┘                     │
         │                 │                              │
         │                 │ JDBC                         │
         │                 │                              │
         │  ┌──────────────▼──────────────────────────┐  │
         │  │    PostgreSQL StatefulSet               │  │
         │  │                                          │  │
         │  │    ┌──────────────────────────────┐    │  │
         │  │    │   PersistentVolume (20GB)    │    │  │
         │  │    │   Storage: Local/NFS/Ceph    │    │  │
         │  │    └──────────────────────────────┘    │  │
         │  └─────────────────────────────────────────┘  │
         │                                                │
         └────────────────────────────────────────────────┘
```

### Composants détaillés

#### Namespace: saas-platform
```yaml
Namespace: saas-platform
├── Deployments
│   └── keycloak (2 replicas)
│       ├── Container: keycloak
│       │   ├── Image: zone4food-keycloak:16.1.1-custom
│       │   ├── Port: 8080 (HTTP)
│       │   ├── Port: 8443 (HTTPS)
│       │   ├── Port: 7600 (JGroups)
│       │   └── Resources:
│       │       ├── CPU: 500m-1000m
│       │       └── Memory: 1Gi-2Gi
│       └── Volumes:
│           └── keycloak-data (PVC)
├── StatefulSets
│   └── postgresql (1 replica)
│       ├── Container: postgres
│       │   ├── Image: postgres:15
│       │   ├── Port: 5432
│       │   └── Resources:
│       │       ├── CPU: 250m-500m
│       │       └── Memory: 512Mi-1Gi
│       └── VolumeClaimTemplates:
│           └── postgresql-data (20Gi)
├── Services
│   ├── keycloak-service (ClusterIP)
│   │   └── Port: 8080 → targetPort: 8080
│   └── postgresql-service (ClusterIP)
│       └── Port: 5432 → targetPort: 5432
├── Ingress
│   └── keycloak-ingress
│       ├── Host: auth.zone4food.com
│       ├── TLS: keycloak-tls (Let's Encrypt)
│       └── Backend: keycloak-service:8080
├── Secrets
│   ├── keycloak-admin-secret
│   ├── keycloak-db-secret
│   └── keycloak-tls
└── ConfigMaps
    └── keycloak-realm-config
```

---

## 🔐 Architecture Applicative

### Architecture Keycloak
```
┌───────────────────────────────────────────────────────┐
│                  KEYCLOAK SERVER                      │
├───────────────────────────────────────────────────────┤
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │           Frontend (Themes)                 │    │
│  │  ┌────────────────────────────────────┐     │    │
│  │  │  Login Theme (zone4food)           │     │    │
│  │  │  - login.ftl                       │     │    │
│  │  │  - register.ftl                    │     │    │
│  │  │  - CSS (variables, base, rtl, etc)│     │    │
│  │  │  - JS (language, theme, tenant)    │     │    │
│  │  └────────────────────────────────────┘     │    │
│  └─────────────────────────────────────────────┘    │
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │         Protocol Layer                      │    │
│  │  ┌──────────────┐  ┌──────────────┐        │    │
│  │  │ OpenID       │  │ SAML 2.0     │        │    │
│  │  │ Connect      │  │              │        │    │
│  │  └──────────────┘  └──────────────┘        │    │
│  └─────────────────────────────────────────────┘    │
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │         Authentication Layer                │    │
│  │  ┌──────────────┐  ┌──────────────┐        │    │
│  │  │ Username/    │  │ Social Login │        │    │
│  │  │ Password     │  │ (Google, FB) │        │    │
│  │  └──────────────┘  └──────────────┘        │    │
│  │  ┌──────────────┐  ┌──────────────┐        │    │
│  │  │ OTP / 2FA    │  │ LDAP / AD    │        │    │
│  │  └──────────────┘  └──────────────┘        │    │
│  └─────────────────────────────────────────────┘    │
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │         Authorization Layer                 │    │
│  │  - Roles                                    │    │
│  │  - Groups                                   │    │
│  │  - Permissions                              │    │
│  │  - Policies                                 │    │
│  └─────────────────────────────────────────────┘    │
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │         Session Management                  │    │
│  │  - User Sessions                            │    │
│  │  - Client Sessions                          │    │
│  │  - Offline Sessions                         │    │
│  │  - Token Management                         │    │
│  └─────────────────────────────────────────────┘    │
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │         Clustering Layer (JGroups)          │    │
│  │  - Session Replication                      │    │
│  │  - Cache Synchronization                    │    │
│  │  - KUBE_PING Discovery                      │    │
│  └─────────────────────────────────────────────┘    │
│                                                       │
│  ┌─────────────────────────────────────────────┐    │
│  │         Data Layer (JPA)                    │    │
│  │  - User Store                               │    │
│  │  - Client Store                             │    │
│  │  - Realm Store                              │    │
│  └──────────────────┬──────────────────────────┘    │
│                     │                                │
└─────────────────────┼────────────────────────────────┘
                      │
                      │ JDBC
                      ▼
              ┌───────────────┐
              │  PostgreSQL   │
              │               │
              │  - users      │
              │  - clients    │
              │  - sessions   │
              │  - tokens     │
              └───────────────┘
```

### Modèle de données
```sql
-- Schéma simplifié

REALM
├── id (PK)
├── name (zone4food)
├── display_name
└── enabled

USER
├── id (PK)
├── realm_id (FK)
├── username
├── email
├── first_name
├── last_name
└── enabled

CLIENT
├── id (PK)
├── realm_id (FK)
├── client_id (zone4food-frontend)
├── protocol (openid-connect)
├── public_client
└── redirect_uris

ROLE
├── id (PK)
├── realm_id (FK)
├── client_id (FK)
└── name

USER_ROLE_MAPPING
├── user_id (FK)
└── role_id (FK)

USER_SESSION
├── id (PK)
├── user_id (FK)
├── realm_id (FK)
├── ip_address
└── last_session_refresh
```

---

## 🌐 Architecture Réseau

### Flux réseau
```
┌─────────────────┐
│   Client Web    │
│  (Browser)      │
└────────┬────────┘
         │
         │ 1. HTTPS GET /auth/realms/zone4food/account
         │
         ▼
┌────────────────────────────┐
│    Internet Gateway        │
│    Firewall (443, 80)      │
└────────┬───────────────────┘
         │
         │ 2. Forward to Ingress
         │
         ▼
┌────────────────────────────┐
│  Nginx Ingress Controller  │
│  - SSL Termination         │
│  - Rate Limiting (100/min) │
└────────┬───────────────────┘
         │
         │ 3. HTTP to Service
         │
         ▼
┌────────────────────────────┐
│  Kubernetes Service        │
│  Type: ClusterIP           │
│  Port: 8080                │
└────────┬───────────────────┘
         │
         │ 4. Load Balance
         │
    ┌────┴────┐
    │         │
    ▼         ▼
┌────────┐ ┌────────┐
│ Pod 1  │ │ Pod 2  │
└────┬───┘ └───┬────┘
     │         │
     └────┬────┘
          │
          │ 5. Database Query
          │
          ▼
    ┌──────────┐
    │PostgreSQL│
    └──────────┘
```

### Configuration réseau
```yaml
Network Policies:
├── Allow Ingress → Keycloak (8080)
├── Allow Keycloak → PostgreSQL (5432)
├── Allow Keycloak ↔ Keycloak (7600) # JGroups
└── Deny All Other Traffic

Service Mesh (Optional):
└── Istio / Linkerd
    ├── mTLS between services
    ├── Traffic monitoring
    └── Circuit breaking
```

### Ports utilisés

| Port | Protocol | Usage | Exposition |
|------|----------|-------|------------|
| 80 | HTTP | Redirect to HTTPS | External |
| 443 | HTTPS | Main access | External |
| 8080 | HTTP | Keycloak HTTP | Internal |
| 8443 | HTTPS | Keycloak HTTPS | Internal |
| 7600 | TCP | JGroups cluster | Internal |
| 5432 | TCP | PostgreSQL | Internal |

---

## 🔒 Architecture Sécurité

### Couches de sécurité
```
┌───────────────────────────────────────────────────┐
│  Layer 1: Network Security                        │
├───────────────────────────────────────────────────┤
│  - Firewall (UFW / iptables)                      │
│  - Network Policies (Kubernetes)                  │
│  - VPC / Private Network                          │
│  - DDoS Protection                                │
└───────────────────────────────────────────────────┘
                      │
                      ▼
┌───────────────────────────────────────────────────┐
│  Layer 2: Transport Security                      │
├───────────────────────────────────────────────────┤
│  - TLS 1.3 (Let's Encrypt)                        │
│  - Perfect Forward Secrecy                        │
│  - HSTS Headers                                   │
│  - Certificate Pinning                            │
└───────────────────────────────────────────────────┘
                      │
                      ▼
┌───────────────────────────────────────────────────┐
│  Layer 3: Application Security                    │
├───────────────────────────────────────────────────┤
│  - OAuth 2.0 / OpenID Connect                     │
│  - JWT Tokens (RS256)                             │
│  - CSRF Protection                                │
│  - XSS Protection                                 │
│  - Rate Limiting                                  │
│  - Input Validation                               │
└───────────────────────────────────────────────────┘
                      │
                      ▼
┌───────────────────────────────────────────────────┐
│  Layer 4: Authentication Security                 │
├───────────────────────────────────────────────────┤
│  - Password Policy (8+ chars, complexity)         │
│  - Account Lockout (5 failed attempts)            │
│  - 2FA / MFA                                      │
│  - Session Timeout (30 min)                       │
│  - Password Hashing (bcrypt)                      │
└───────────────────────────────────────────────────┘
                      │
                      ▼
┌───────────────────────────────────────────────────┐
│  Layer 5: Data Security                           │
├───────────────────────────────────────────────────┤
│  - Encryption at Rest (PostgreSQL)                │
│  - Encrypted Volumes (LUKS)                       │
│  - Secrets Management (Kubernetes Secrets)        │
│  - Database Access Control                        │
│  - Audit Logging                                  │
└───────────────────────────────────────────────────┘
```

### Flux d'authentification sécurisé
```
User              Browser           Keycloak         Resource Server
 │                   │                  │                    │
 │ 1. Access App     │                  │                    │
 ├──────────────────►│                  │                    │
 │                   │ 2. Redirect      │                    │
 │                   ├─────────────────►│                    │
 │                   │                  │                    │
 │ 3. Login Form     │                  │                    │
 │◄──────────────────┼──────────────────┤                    │
 │                   │                  │                    │
 │ 4. Submit Creds   │                  │                    │
 │   (HTTPS + CSRF)  │                  │                    │
 ├──────────────────►│─────────────────►│                    │
 │                   │                  │ 5. Validate        │
 │                   │                  │    - Username      │
 │                   │                  │    - Password      │
 │                   │                  │    - 2FA (if req)  │
 │                   │                  │                    │
 │                   │ 6. Auth Code     │                    │
 │◄──────────────────┼──────────────────┤                    │
 │                   │                  │                    │
 │ 7. Exchange Code  │                  │                    │
 │   for Tokens      │                  │                    │
 │──────────────────►│─────────────────►│                    │
 │                   │                  │ 8. Generate Tokens │
 │                   │                  │    - Access Token  │
 │                   │                  │    - Refresh Token │
 │                   │                  │    - ID Token      │
 │                   │                  │                    │
 │  9. JWT Tokens    │                  │                    │
 │◄──────────────────┼──────────────────┤                    │
 │                   │                  │                    │
 │ 10. API Call      │                  │                    │
 │    + Access Token │                  │                    │
 ├──────────────────────────────────────┼───────────────────►│
 │                   │                  │                    │
 │                   │                  │ 11. Validate Token │
 │                   │                  │◄───────────────────┤
 │                   │                  │                    │
 │ 12. Protected     │                  │                    │
 │     Resource      │                  │                    │
 │◄─────────────────────────────────────┼────────────────────┤
```

---

## 📊 Architecture Données

### Stratégie de stockage
```
┌─────────────────────────────────────────────┐
│         Storage Architecture                 │
├─────────────────────────────────────────────┤
│                                              │
│  ┌────────────────────────────────────┐    │
│  │   PostgreSQL Data                  │    │
│  │   ┌──────────────────────────┐     │    │
│  │   │  PersistentVolume        │     │    │
│  │   │  - Storage: 20GB         │     │    │
│  │   │  - Type: SSD (preferred) │     │    │
│  │   │  - Backup: Daily         │     │    │
│  │   │  - Retention: 30 days    │     │    │
│  │   └──────────────────────────┘     │    │
│  └────────────────────────────────────┘    │
│                                              │
│  ┌────────────────────────────────────┐    │
│  │   Keycloak Cache (Infinispan)      │    │
│  │   ┌──────────────────────────┐     │    │
│  │   │  In-Memory Cache         │     │    │
│  │   │  - Sessions              │     │    │
│  │   │  - Users                 │     │    │
│  │   │  - Clients               │     │    │
│  │   │  - Replicated across pods│     │    │
│  │   └──────────────────────────┘     │    │
│  └────────────────────────────────────┘    │
│                                              │
│  ┌────────────────────────────────────┐    │
│  │   Logs Storage                     │    │
│  │   ┌──────────────────────────┐     │    │
│  │   │  EFK / ELK Stack         │     │    │
│  │   │  - Elasticsearch         │     │    │
│  │   │  - Retention: 7 days     │     │    │
│  │   └──────────────────────────┘     │    │
│  └────────────────────────────────────┘    │
└─────────────────────────────────────────────┘
```

### Stratégie de backup
```bash
# Backup quotidien automatique
0 2 * * * /scripts/backup-keycloak-db.sh

# Script backup
#!/bin/bash
BACKUP_DIR="/backups/keycloak"
DATE=$(date +%Y%m%d_%H%M%S)
kubectl exec -n saas-platform postgresql-0 -- \
  pg_dump -U keycloak keycloak | \
  gzip > $BACKUP_DIR/keycloak-$DATE.sql.gz

# Retention: 30 jours
find $BACKUP_DIR -name "*.sql.gz" -mtime +30 -delete
```

---

## ⚡ Scalabilité

### Horizontal Pod Autoscaling (HPA)
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: keycloak-hpa
  namespace: saas-platform
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: keycloak
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
      - type: Percent
        value: 50
        periodSeconds: 60
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
      - type: Percent
        value: 100
        periodSeconds: 15
      - type: Pods
        value: 2
        periodSeconds: 15
      selectPolicy: Max
```

### Performance benchmarks
```
Configuration: 2 Keycloak pods (1Gi RAM, 1 CPU)

Concurrent Users: 100
├── Login Requests: 50 req/s
├── Token Refresh: 200 req/s
└── Average Response Time: 150ms

Concurrent Users: 1000
├── Login Requests: 200 req/s
├── Token Refresh: 800 req/s
└── Average Response Time: 350ms

Maximum Throughput (10 pods):
├── Login Requests: 1000 req/s
├── Token Refresh: 4000 req/s
└── Average Response Time: 200ms
```

---

## 🛡️ Résilience

### High Availability
```
┌──────────────────────────────────┐
│      Availability Zones          │
├──────────────────────────────────┤
│                                  │
│  Zone A          Zone B          │
│  ┌────────┐     ┌────────┐      │
│  │ Pod 1  │     │ Pod 2  │      │
│  └────────┘     └────────┘      │
│                                  │
│  Anti-Affinity Rules:            │
│  - Different nodes               │
│  - Different zones               │
└──────────────────────────────────┘

Database Replication:
┌──────────────────────────────────┐
│  PostgreSQL Master (Write)       │
│          │                       │
│          ├─► Replica 1 (Read)    │
│          └─► Replica 2 (Read)    │
└──────────────────────────────────┘
```

### Disaster Recovery (RTO/RPO)

| Scenario | RTO | RPO | Strategy |
|----------|-----|-----|----------|
| Pod Failure | 30s | 0 | Auto restart |
| Node Failure | 2min | 0 | Pod rescheduling |
| Zone Failure | 5min | 0 | Multi-zone deployment |
| Database Corruption | 30min | 1h | Restore from backup |
| Complete Cluster Loss | 4h | 24h | Rebuild from IaC + backup |

### Health Checks
```yaml
livenessProbe:
  httpGet:
    path: /auth/
    port: 8080
  initialDelaySeconds: 300
  periodSeconds: 30
  timeoutSeconds: 5
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /auth/realms/master
    port: 8080
  initialDelaySeconds: 60
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3
```

---

## 📈 Monitoring & Observability

### Stack de monitoring
```
┌─────────────────────────────────────┐
│         Metrics (Prometheus)        │
│  - CPU, Memory, Network             │
│  - Request Rate, Latency            │
│  - Error Rate                       │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│      Visualization (Grafana)        │
│  - Dashboards                       │
│  - Alerts                           │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│        Logging (EFK/ELK)            │
│  - Application Logs                 │
│  - Access Logs                      │
│  - Audit Logs                       │
└─────────────────────────────────────┘
```

### Métriques clés
```
SLIs (Service Level Indicators):
├── Availability: > 99.9%
├── Latency (p95): < 500ms
├── Error Rate: < 0.1%
└── Throughput: > 100 req/s

SLOs (Service Level Objectives):
├── Uptime mensuel: 99.9% (43min downtime/mois)
├── Time to Recovery: < 5min
└── Data Loss: 0
```

---

## 🔄 CI/CD Pipeline
```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐
│   Git   │────►│  Build  │────►│  Test   │────►│ Deploy  │
│  Commit │     │  Docker │     │   K8s   │     │  Prod   │
└─────────┘     └─────────┘     └─────────┘     └─────────┘
     │               │               │               │
     │               │               │               │
     ▼               ▼               ▼               ▼
 Trigger         Build Image    Integration    Rolling Update
 Pipeline        + Theme        Tests          Zero Downtime
```

---

**Version**: 1.0.0  
**Date**: 24 Décembre 2024  
**Auteur**: Zone4Food Technical Team
