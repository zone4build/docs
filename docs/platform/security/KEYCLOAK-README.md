# Zone4Food SaaS Platform - Keycloak 16.1.1 Setup

This guide covers the complete setup of Keycloak 16.1.1 for the Zone4Food SaaS platform on MicroK8s with Ubuntu 22.04.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Architecture Overview](#architecture-overview)
- [Detailed Setup](#detailed-setup)
- [Keycloak Configuration](#keycloak-configuration)
- [Troubleshooting](#troubleshooting)
- [Security Best Practices](#security-best-practices)

## Prerequisites

- Ubuntu 22.04 LTS
- At least 8GB RAM (16GB recommended)
- 50GB available disk space
- Root or sudo access
- Domain name configured (zone4food.com)

## Quick Start

```bash
# 1. Clone the repository and navigate to the platform directory
cd saas-platform

# 2. Setup MicroK8s (run as sudo)
sudo ./scripts/setup-microk8s.sh

# 3. Source your bashrc or use microk8s directly
source ~/.bashrc

# 4. Deploy the platform
./scripts/deploy.sh

# 5. Check deployment status
kubectl get pods -n saas-platform
kubectl get ingress -n saas-platform
```

## Architecture Overview

### Components

1. **Keycloak 16.1.1**
   - 2 replicas for high availability
   - Kubernetes clustering (KUBE_PING)
   - PostgreSQL backend
   - Ingress at `https://auth.zone4food.com`

2. **PostgreSQL**
   - Dedicated database for Keycloak
   - Persistent storage
   - Configured for optimal Keycloak performance

3. **Realms & Clients**
   - Realm: `zone4food`
   - Clients:
     - `zone4food-frontend` (Public client for web app)
     - `zone4food-admin` (Public client for admin portal)
     - `auth-api` (Confidential client for auth service)
     - `commerce-api` (Confidential client for commerce service)
     - `doc-api` (Confidential client for document service)

### Network Architecture

```
Internet
    ↓
[Nginx Ingress Controller]
    ↓
auth.zone4food.com → [Keycloak Service] → [Keycloak Pods (2 replicas)]
                                              ↓
                                    [PostgreSQL Service] → [PostgreSQL Pod]
```

## Detailed Setup

### Step 1: MicroK8s Installation

```bash
# Install MicroK8s
sudo snap install microk8s --classic --channel=1.28/stable

# Add your user to microk8s group
sudo usermod -a -G microk8s $USER
sudo chown -f -R $USER ~/.kube

# Re-login or run:
newgrp microk8s
```

### Step 2: Enable Required Addons

```bash
# Enable addons
microk8s enable dns storage ingress cert-manager metrics-server helm3

# Verify addons
microk8s status
```

### Step 3: Configure DNS

Add DNS records for your domain:

```
A     auth.zone4food.com      → YOUR_SERVER_IP
A     app.zone4food.com       → YOUR_SERVER_IP
A     admin.zone4food.com     → YOUR_SERVER_IP
A     api.zone4food.com       → YOUR_SERVER_IP
```

### Step 4: Update Configuration

Edit `values.yaml` if needed:

```yaml
# Update domain if different
global:
  domain: zone4food.com
  
# Update credentials (IMPORTANT in production!)
keycloak:
  auth:
    adminUser: admin
    adminPassword: "CHANGE_THIS_PASSWORD"
  
  database:
    password: "CHANGE_THIS_PASSWORD"
```

### Step 5: Deploy

```bash
# Dry run first to check configuration
./scripts/deploy.sh --dry-run

# Deploy for real
./scripts/deploy.sh

# Or upgrade existing deployment
./scripts/deploy.sh --upgrade
```

## Keycloak Configuration

### Accessing Keycloak Admin Console

1. Navigate to: `https://auth.zone4food.com/admin`
2. Login with credentials:
   - Username: `admin`
   - Password: `admin` (change this!)

### Realm Configuration

The `zone4food` realm is automatically configured with:

- **Email verification**: Enabled
- **User registration**: Enabled
- **Password policy**: Min 8 chars, 1 digit, 1 uppercase, 1 lowercase, 1 special char
- **Brute force protection**: Enabled
- **Session timeouts**: 
  - Access token: 5 minutes
  - SSO session idle: 30 minutes
  - SSO session max: 10 hours

### Pre-configured Roles

- `user` - Standard user access
- `admin` - System administrator
- `tenant-admin` - Tenant administrator
- `restaurant-owner` - Restaurant management
- `delivery-driver` - Delivery operations
- `customer` - Customer access

### Client Applications

#### Frontend Client (`zone4food-frontend`)
- Type: Public
- Redirect URIs: `https://app.zone4food.com/*`
- PKCE: Required (S256)
- Use for: Web application authentication

#### Admin Client (`zone4food-admin`)
- Type: Public
- Redirect URIs: `https://admin.zone4food.com/*`
- PKCE: Required (S256)
- Use for: Admin portal authentication

#### API Clients (auth-api, commerce-api, doc-api)
- Type: Confidential
- Service accounts: Enabled
- Direct access grants: Enabled
- Use for: Backend API authentication

### Getting Client Secrets

```bash
# Get client secrets
kubectl get secret keycloak-client-secrets -n saas-platform -o jsonpath='{.data.auth-api-secret}' | base64 -d
kubectl get secret keycloak-client-secrets -n saas-platform -o jsonpath='{.data.commerce-api-secret}' | base64 -d
kubectl get secret keycloak-client-secrets -n saas-platform -o jsonpath='{.data.doc-api-secret}' | base64 -d
```

## Monitoring & Health Checks

### Check Keycloak Status

```bash
# Check pods
kubectl get pods -n saas-platform -l app=keycloak

# Check logs
kubectl logs -n saas-platform -l app=keycloak --tail=100

# Health endpoints
curl https://auth.zone4food.com/health/live
curl https://auth.zone4food.com/health/ready

# Metrics (if enabled)
curl https://auth.zone4food.com/metrics
```

### PostgreSQL Status

```bash
# Check PostgreSQL pod
kubectl get pods -n saas-platform -l app=postgres-keycloak

# Connect to PostgreSQL
kubectl exec -it -n saas-platform postgresql-service-0 -- psql -U keycloak -d keycloak
```

## Troubleshooting

### Keycloak Won't Start

```bash
# Check pod status
kubectl describe pod -n saas-platform -l app=keycloak

# Check logs
kubectl logs -n saas-platform -l app=keycloak

# Common issues:
# 1. Database connection - verify PostgreSQL is running
# 2. Memory limits - increase resources in values.yaml
# 3. Clustering issues - check network policies
```

### Database Connection Issues

```bash
# Test database connectivity
kubectl run -it --rm --restart=Never postgres-client \
  --image=postgres:14 \
  --namespace=saas-platform \
  -- psql postgresql://keycloak:admin@postgresql-service:5432/keycloak

# If fails, check:
# 1. PostgreSQL service is running
# 2. Database credentials in secrets
# 3. Network policies allow connections
```

### SSL/TLS Certificate Issues

```bash
# Check cert-manager
kubectl get certificates -n saas-platform

# Check certificate status
kubectl describe certificate zone4food-wildcard-tls -n saas-platform

# Force certificate renewal
kubectl delete certificate zone4food-wildcard-tls -n saas-platform
# Cert-manager will recreate it
```

### Realm Not Created

```bash
# Check init job
kubectl get jobs -n saas-platform

# Check job logs
kubectl logs -n saas-platform job/zone4food-keycloak-realm-init

# Manually re-run init job
kubectl delete job zone4food-keycloak-realm-init -n saas-platform
helm upgrade zone4food . -n saas-platform
```

## Security Best Practices

### 1. Change Default Passwords

```bash
# Generate strong passwords
openssl rand -base64 32

# Update values.yaml with new passwords
# Then upgrade deployment
./scripts/deploy.sh --upgrade
```

### 2. Use Kubernetes Secrets

For production, use external secret management:

```bash
# Example with sealed-secrets
kubectl create secret generic keycloak-admin-secret \
  --from-literal=password=YOUR_STRONG_PASSWORD \
  --namespace=saas-platform \
  --dry-run=client -o yaml | \
  kubeseal -o yaml > keycloak-admin-sealed.yaml
```

### 3. Enable HTTPS Only

Ensure in `values.yaml`:

```yaml
global:
  tls:
    enabled: true
```

### 4. Configure Firewall

```bash
# Allow only necessary ports
sudo ufw allow 80/tcp   # HTTP (redirects to HTTPS)
sudo ufw allow 443/tcp  # HTTPS
sudo ufw enable
```

### 5. Regular Backups

```bash
# Backup PostgreSQL
kubectl exec -n saas-platform postgresql-service-0 -- \
  pg_dump -U keycloak keycloak > keycloak-backup-$(date +%Y%m%d).sql

# Backup Keycloak configuration
kubectl exec -n saas-platform deployment/zone4food-keycloak -- \
  /opt/keycloak/bin/kc.sh export \
  --dir /tmp/export \
  --realm zone4food
```

### 6. Enable Audit Logging

Add to Keycloak deployment:

```yaml
env:
  - name: KC_LOG_LEVEL
    value: "INFO,org.keycloak.events:DEBUG"
```

## Integration Examples

### Node.js API Integration

```javascript
// Install keycloak-connect
npm install keycloak-connect express-session

// app.js
const session = require('express-session');
const Keycloak = require('keycloak-connect');

const memoryStore = new session.MemoryStore();
const keycloak = new Keycloak({ store: memoryStore }, {
  realm: 'zone4food',
  'auth-server-url': 'https://auth.zone4food.com',
  'ssl-required': 'external',
  'resource': 'auth-api',
  'credentials': {
    'secret': 'YOUR_CLIENT_SECRET'
  }
});

app.use(session({
  secret: 'session-secret',
  resave: false,
  saveUninitialized: true,
  store: memoryStore
}));

app.use(keycloak.middleware());

// Protect routes
app.get('/api/protected', keycloak.protect(), (req, res) => {
  res.json({ message: 'Protected resource' });
});
```

### Next.js Integration

```javascript
// Install next-auth and keycloak provider
npm install next-auth

// pages/api/auth/[...nextauth].js
import NextAuth from 'next-auth';
import KeycloakProvider from 'next-auth/providers/keycloak';

export default NextAuth({
  providers: [
    KeycloakProvider({
      clientId: 'zone4food-frontend',
      clientSecret: '', // Public client, no secret needed
      issuer: 'https://auth.zone4food.com/realms/zone4food',
    })
  ],
  callbacks: {
    async jwt({ token, account }) {
      if (account) {
        token.accessToken = account.access_token;
      }
      return token;
    },
    async session({ session, token }) {
      session.accessToken = token.accessToken;
      return session;
    }
  }
});
```

## Useful Commands

```bash
# Port forward to access Keycloak locally
kubectl port-forward -n saas-platform svc/zone4food-keycloak 8080:8080

# Scale Keycloak replicas
kubectl scale deployment zone4food-keycloak -n saas-platform --replicas=3

# Restart Keycloak
kubectl rollout restart deployment zone4food-keycloak -n saas-platform

# View resource usage
kubectl top pods -n saas-platform
```

## Support & Resources

- Keycloak 16 Documentation: https://www.keycloak.org/docs/16.1/
- MicroK8s Documentation: https://microk8s.io/docs
- Helm Documentation: https://helm.sh/docs/

---

**Note**: This is Keycloak 16.1.1 (released 2021). Consider upgrading to Keycloak 23+ for latest features and security updates when ready.
