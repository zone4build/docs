# Production Deployment Guide

**Date:** January 14, 2026  
**Environment:** Production  
**Security Level:** HIGH

---

## 🔐 Step 1: Production Tokens (GENERATED)

### Config-API Tokens

```bash
# PRODUCTION INTERNAL_CONFIG_TOKEN (for microservices)
INTERNAL_CONFIG_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd

# PRODUCTION PUBLIC_CONFIG_KEY (for UI applications)
PUBLIC_CONFIG_KEY=217c481e98ffa27082e7b437ac5e6d7f8fb6a728b18139d78eeb98510df03451
```

> [!CAUTION]
> **SECURITY CRITICAL**
> - These tokens are for **PRODUCTION ONLY**
> - Never commit these to version control
> - Store in secure secret management system (Vault, AWS Secrets Manager, etc.)
> - Different from development tokens (as required)
> - Rotate quarterly per security policy

---

## 📋 Step 2: Service Configuration

### 2.1 Config-API Production Environment

**File:** `services/config-api/.env.production` (create this file)

```bash
# Config-API Production Environment
# SECURITY: Store in Kubernetes secrets or secure vault

# Authentication Tokens
INTERNAL_CONFIG_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd
PUBLIC_CONFIG_KEY=217c481e98ffa27082e7b437ac5e6d7f8fb6a728b18139d78eeb98510df03451

# CORS Configuration
# Update with actual production domains
ALLOWED_ORIGINS=https://zone4food.com,https://admin.zone4food.com,https://api.zone4food.com

# Server Configuration
HOST=0.0.0.0
PORT=3009
NODE_ENV=production
```

---

### 2.2 Microservices Production Environment

**For each service:** `services/[service-name]/.env.production`

#### Commerce-API
```bash
# Commerce-API Production
CONFIG_SERVER_URL=http://zone4food-zone4food-saas-platform-config-api:3009
CONFIG_SERVER_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd
NODE_ENV=production
```

#### Auth-API
```bash
# Auth-API Production
CONFIG_SERVER_URL=http://zone4food-zone4food-saas-platform-config-api:3009
CONFIG_SERVER_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd
NODE_ENV=production
```

#### Notification-API
```bash
# Notification-API Production
CONFIG_SERVER_URL=http://zone4food-zone4food-saas-platform-config-api:3009
CONFIG_SERVER_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd
NODE_ENV=production
```

> [!IMPORTANT]
> All microservices must use the **same** INTERNAL_CONFIG_TOKEN as config-api

---

### 2.3 Kubernetes Secrets Configuration

Create Kubernetes secret for production tokens:

```yaml
# config-api-secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: config-api-secrets
  namespace: saas-platform
type: Opaque
stringData:
  INTERNAL_CONFIG_TOKEN: "7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd"
  PUBLIC_CONFIG_KEY: "217c481e98ffa27082e7b437ac5e6d7f8fb6a728b18139d78eeb98510df03451"
  ALLOWED_ORIGINS: "https://zone4food.com,https://admin.zone4food.com,https://api.zone4food.com"
```

Apply secrets:
```bash
kubectl apply -f config-api-secrets.yaml
```

Update deployment to use secrets:

```yaml
# config-api-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: config-api
spec:
  template:
    spec:
      containers:
      - name: config-api
        env:
        - name: INTERNAL_CONFIG_TOKEN
          valueFrom:
            secretKeyRef:
              name: config-api-secrets
              key: INTERNAL_CONFIG_TOKEN
        - name: PUBLIC_CONFIG_KEY
          valueFrom:
            secretKeyRef:
              name: config-api-secrets
              key: PUBLIC_CONFIG_KEY
        - name: ALLOWED_ORIGINS
          valueFrom:
            secretKeyRef:
              name: config-api-secrets
              key: ALLOWED_ORIGINS
        - name: HOST
          value: "0.0.0.0"
        - name: PORT
          value: "3009"
        - name: NODE_ENV
          value: "production"
```

Similar configuration for microservices:

```yaml
# Example: commerce-api-deployment.yaml
env:
- name: CONFIG_SERVER_TOKEN
  valueFrom:
    secretKeyRef:
      name: config-api-secrets
      key: INTERNAL_CONFIG_TOKEN
- name: CONFIG_SERVER_URL
  value: "http://config-api-service:3009"
- name: NODE_ENV
  value: "production"
```

---

## 🧪 Step 3: Staging Environment Testing

### 3.1 Deployment to Staging

```bash
# Deploy to staging namespace
kubectl apply -f config-api-secrets.yaml -n staging
kubectl apply -f config-api-deployment.yaml -n staging
kubectl apply -f commerce-api-deployment.yaml -n staging
kubectl apply -f auth-api-deployment.yaml -n staging
kubectl apply -f notification-api-deployment.yaml -n staging

# Wait for rollout
kubectl rollout status deployment/config-api -n staging
kubectl rollout status deployment/commerce-api -n staging
kubectl rollout status deployment/auth-api -n staging
kubectl rollout status deployment/notification-api -n staging
```

### 3.2 Verification Tests

#### Test 1: Config-API Health Check
```bash
STAGING_URL="https://staging-api.zone4food.com"
curl $STAGING_URL/config/
# Expected: {"status":"ONLINE","version":"2.0.0-PRO",...}
```

#### Test 2: Authentication - Invalid Token
```bash
curl -H "x-config-token: wrong-token" \
  $STAGING_URL/config/secret/commerce-api/production
# Expected: 401 {"error":"Unauthorized Secret Access"}
```

#### Test 3: Authentication - Valid Token
```bash
curl -H "x-config-token: 7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd" \
  $STAGING_URL/config/secret/commerce-api/production
# Expected: 200 with merged configuration
```

#### Test 4: CORS Restrictions
```bash
curl -H "Origin: https://malicious-site.com" \
     -H "x-public-key: 217c481e98ffa27082e7b437ac5e6d7f8fb6a728b18139d78eeb98510df03451" \
     $STAGING_URL/config/public/auth-api/production
# Expected: CORS error or blocked
```

#### Test 5: Rate Limiting
```bash
# Rapid requests
for i in {1..150}; do
  curl -s $STAGING_URL/config/ > /dev/null &
done
wait
# Expected: Some requests return 429 Too Many Requests
```

#### Test 6: Service Integration
```bash
# Check commerce-api logs for config fetch
kubectl logs -n staging deployment/commerce-api | grep "Remote config"
# Expected: "✅ Remote config received for commerce-api"

# Check config-api audit logs
kubectl logs -n staging deployment/config-api | grep AUDIT
# Expected: [AUDIT] ... SECRET_ACCESS_SUCCESS: {"serviceName":"commerce-api",...}
```

### 3.3 End-to-End Integration Test

1. Create a test order through commerce-api
2. Verify auth-api authentication works
3. Check notification-api sends notifications
4. Verify all services communicate successfully

---

## 📊 Step 4: Monitoring & Alerts Setup

### 4.1 Prometheus Metrics

Add to config-api (optional enhancement):

```javascript
// Add to server.js
const promClient = require('prom-client');
const register = new promClient.Registry();

// Counter for authentication attempts
const authAttempts = new promClient.Counter({
  name: 'config_api_auth_attempts_total',
  help: 'Total authentication attempts',
  labelNames: ['result', 'endpoint'],
  registers: [register]
});

// Counter for rate limit hits
const rateLimitHits = new promClient.Counter({
  name: 'config_api_rate_limit_hits_total',
  help: 'Number of rate limit hits',
  registers: [register]
});

// Metrics endpoint
fastify.get('/metrics', async (request, reply) => {
  reply.type('text/plain');
  return register.metrics();
});
```

### 4.2 Alert Rules

Create `config-api-alerts.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: config-api-alerts
  namespace: monitoring
data:
  alerts.yml: |
    groups:
    - name: config-api
      rules:
      # Alert on multiple failed auth attempts
      - alert: ConfigAPIAuthFailures
        expr: rate(config_api_auth_attempts_total{result="denied"}[5m]) > 0.1
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High rate of authentication failures"
          description: "Config-API is experiencing {{ $value }} auth failures per second"
      
      # Alert on rate limit hits
      - alert: ConfigAPIRateLimitHit
        expr: rate(config_api_rate_limit_hits_total[5m]) > 0.5
        for: 5m
        labels:
          severity: info
        annotations:
          summary: "Rate limiting active"
          description: "Services are hitting rate limits"
      
      # Alert if config-api is down
      - alert: ConfigAPIDown
        expr: up{job="config-api"} == 0
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Config-API is down"
          description: "Config-API has been down for more than 2 minutes"
```

### 4.3 Log Aggregation

Configure log forwarding to your logging system (ELK, Splunk, etc.):

```yaml
# fluentd-config.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: fluentd-config
data:
  fluent.conf: |
    <match **>
      @type elasticsearch
      host elasticsearch.logging.svc.cluster.local
      port 9200
      index_name config-api-logs
      <buffer>
        @type file
        path /var/log/fluentd-buffers/
        flush_interval 5s
      </buffer>
    </match>
```

### 4.4 Dashboard Creation

Create Grafana dashboard for config-api:

**Panels to include:**
- Authentication success/failure rate
- Rate limit hits
- Request latency
- Configuration fetches by service
- Audit log visualization
- Error rate

---

## 🚀 Step 5: Production Deployment

### 5.1 Pre-Deployment Checklist

- [ ] All staging tests passed
- [ ] Production tokens generated and securely stored
- [ ] Kubernetes secrets created
- [ ] Monitoring and alerts configured
- [ ] Rollback procedure documented
- [ ] Team notified of deployment window
- [ ] Database backups current
- [ ] Change management ticket approved

### 5.2 Deployment Commands

```bash
# 1. Create production namespace (if not exists)
kubectl create namespace production

# 2. Apply secrets
kubectl apply -f config-api-secrets.yaml -n production

# 3. Deploy config-api first
kubectl apply -f config-api-deployment.yaml -n production
kubectl rollout status deployment/config-api -n production
kubectl get pods -n production | grep config-api
# Wait for: Running 1/1

# 4. Verify config-api is responding
kubectl port-forward -n production svc/config-api 3009:3009 &
curl http://localhost:3009/
# Expected: {"status":"ONLINE",...}

# 5. Deploy microservices sequentially
kubectl apply -f auth-api-deployment.yaml -n production
kubectl rollout status deployment/auth-api -n production

kubectl apply -f commerce-api-deployment.yaml -n production
kubectl rollout status deployment/commerce-api -n production

kubectl apply -f notification-api-deployment.yaml -n production
kubectl rollout status deployment/notification-api -n production

# 6. Verify all services healthy
kubectl get pods -n production
# All should show Running 1/1

# 7. Check logs for successful config fetch
kubectl logs -n production deployment/commerce-api | tail -20
kubectl logs -n production deployment/auth-api | tail -20
kubectl logs -n production deployment/notification-api | tail -20
# Expected: "✅ Remote config received"

# 8. Check config-api audit logs
kubectl logs -n production deployment/config-api | grep AUDIT
# Expected: Multiple SECRET_ACCESS_SUCCESS entries
```

### 5.3 Post-Deployment Verification

#### Health Checks
```bash
# Check all endpoints
curl https://api.zone4food.com/commerce/health
curl https://api.zone4food.com/sp-auth/health
curl https://api.zone4food.com/sp-notification/health
```

#### Smoke Tests
- Create test user (auth-api)
- Retrieve products (commerce-api)
- Send test notification (notification-api)

#### Monitor for 24 Hours
- Watch error rates
- Monitor authentication failures
- Check rate limiting stats
- Review audit logs

---

## ⚠️ Step 6: Rollback Procedure

If issues occur:

```bash
# 1. Rollback deployments
kubectl rollout undo deployment/config-api -n production
kubectl rollout undo deployment/commerce-api -n production
kubectl rollout undo deployment/auth-api -n production
kubectl rollout undo deployment/notification-api -n production

# 2. Verify rollback successful
kubectl rollout status deployment/config-api -n production
kubectl get pods -n production

# 3. Check services are healthy
kubectl logs -n production deployment/commerce-api | tail -20
```

If rollback fails:
```bash
# Restore from previous deployment
kubectl apply -f previous-deployment-backup/ -n production
```

---

## 📝 Step 7: Post-Deployment Tasks

### Immediate (First 24 Hours)
- [ ] Monitor dashboards continuously
- [ ] Review audit logs hourly
- [ ] Check error rates
- [ ] Verify no authentication issues
- [ ] Confirm rate limiting working

### Short Term (First Week)
- [ ] Review weekly metrics
- [ ] Tune rate limits if needed
- [ ] Optimize CORS settings if needed
- [ ] Document any issues encountered
- [ ] Schedule credential rotation

### Long Term (Quarterly)
- [ ] Rotate production tokens
- [ ] Security audit
- [ ] Performance review
- [ ] Update documentation
- [ ] Train new team members

---

## 🔒 Security Reminders

1. **Never log production tokens** - Update logging to redact sensitive values
2. **Rotate quarterly** - Set calendar reminder for token rotation
3. **Monitor audit logs** - Review daily for suspicious activity
4. **Use secret management** - Store tokens in Vault/AWS Secrets Manager
5. **Restrict access** - Limit who can view production secrets

---

## 📞 Emergency Contacts

**On-Call Team:** [Insert contact info]  
**Security Team:** security@zone4food.com  
**DevOps Lead:** [Insert contact]

---

## 📚 Related Documentation

- [Security Audit Report](file:///Users/odile/.gemini/antigravity/brain/39a1979b-a27d-485b-ba17-4b24a3512b40/security_audit.md)
- [Config-API README](file:///Users/odile/projects/new/zone4food-keycloak/services/config-api/README.md)
- [SECURITY.md](file:///Users/odile/projects/new/zone4food-keycloak/SECURITY.md)

---

**Deployment Status:** 📋 Ready for execution  
**Generated:** January 14, 2026  
**Valid Until:** Token rotation required by April 14, 2026
