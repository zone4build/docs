# 24-Hour Post-Deployment Monitoring Guide

## 📊 What Is 24-Hour Monitoring?

After deploying the secure config-api to production, you need to actively watch your system for the first 24 hours to ensure:
- Security changes work correctly
- No authentication issues
- Services communicate properly
- No unexpected errors or performance degradation

---

## 🔍 What to Monitor

### 1. Service Health & Uptime
**Check:** Are all services running without crashes?

```bash
# Every hour, check pod status
kubectl get pods -n production

# Expected: All pods show "Running 1/1"
# Alert if: Any pod crashes or restarts frequently
```

### 2. Authentication Success Rate
**Check:** Are services successfully authenticating with config-api?

```bash
# Check audit logs
kubectl logs -n production deployment/config-api | grep AUDIT

# Look for: SECRET_ACCESS_SUCCESS messages
# Alert if: You see SECRET_ACCESS_DENIED (wrong token)
```

### 3. Error Rates
**Check:** Are there more errors than usual?

```bash
# Check for errors in last hour
kubectl logs -n production deployment/config-api --since=1h | grep -i error
kubectl logs -n production deployment/commerce-api --since=1h | grep -i error

# Alert if: Error rate > 1% of requests
```

### 4. Rate Limiting
**Check:** Are legitimate requests being blocked?

```bash
# Check for 429 (Too Many Requests) responses
kubectl logs -n production deployment/config-api | grep "429"

# Alert if: Legitimate traffic is being rate-limited
```

### 5. CORS Issues
**Check:** Are UI applications able to access APIs?

```bash
# Check for CORS denials
kubectl logs -n production deployment/config-api | grep "ACCESS_DENIED"

# Check browser console for CORS errors
# Alert if: Legitimate origins are being blocked
```

### 6. Configuration Loading
**Check:** Are services successfully fetching config?

```bash
# Check service startup logs
kubectl logs -n production deployment/commerce-api | grep "Remote config"
kubectl logs -n production deployment/auth-api | grep "Remote config"
kubectl logs -n production deployment/notification-api | grep "Remote config"

# Look for: "✅ Remote config received for [service-name]"
# Alert if: Services fail to get configuration
```

---

## 📋 Hour-by-Hour Checklist

### Hour 0 (Immediately After Deployment)
```bash
# 1. Verify all pods running
kubectl get pods -n production

# 2. Check initial config fetch
kubectl logs -n production deployment/commerce-api | tail -20
kubectl logs -n production deployment/auth-api | tail -20
kubectl logs -n production deployment/notification-api | tail -20

# 3. Verify config-api audit logs
kubectl logs -n production deployment/config-api | grep AUDIT | tail -20

# 4. Test one API endpoint manually
curl https://api.zone4food.com/commerce/health
```

### Hours 1-2
```bash
# Check for errors in last hour
kubectl logs -n production deployment/config-api --since=1h | grep -i error

# Check authentication failures
kubectl logs -n production deployment/config-api --since=1h | grep "ACCESS_DENIED"

# Monitor rate limiting
kubectl logs -n production deployment/config-api --since=1h | grep "429"
```

### Hours 3-6 (Peak Traffic)
- Review dashboards (if available)
- Check error rates in monitoring system
- Test a few manual API calls
- Review any user reports or support tickets

### Hours 7-12 (Overnight/Off-peak)
- Check during low traffic periods
- Monitor response times
- Verify no memory leaks or resource issues

### Hours 13-24 (Second Day)
- Continue periodic checks every 2-3 hours
- Look for any gradual issues
- Review full day's metrics
- Document any anomalies

---

## 🛠️ Automated Monitoring Script

Create a simple monitoring script to automate checks:

```bash
#!/bin/bash
# monitor-deployment.sh

echo "Starting 24-hour monitoring for config-api deployment..."
echo "Started at: $(date)"

while true; do
  echo ""
  echo "=== Checkpoint: $(date) ==="
  
  # 1. Pod Status
  echo "📦 Pod Status:"
  kubectl get pods -n production | grep -E 'config-api|commerce-api|auth-api|notification-api'
  
  # 2. Recent Errors (last 5 minutes)
  echo ""
  echo "❌ Recent Errors:"
  error_count=$(kubectl logs -n production deployment/config-api --since=5m 2>/dev/null | grep -i error | wc -l)
  echo "Config-API errors: $error_count"
  
  # 3. Authentication Failures
  echo ""
  echo "🔐 Auth Failures:"
  auth_fail=$(kubectl logs -n production deployment/config-api --since=5m 2>/dev/null | grep "ACCESS_DENIED" | wc -l)
  echo "Failed auth attempts: $auth_fail"
  
  # 4. Rate Limit Hits
  echo ""
  echo "⚡ Rate Limit:"
  rate_limit=$(kubectl logs -n production deployment/config-api --since=5m 2>/dev/null | grep "429" | wc -l)
  echo "Rate limit hits: $rate_limit"
  
  # 5. Config Fetch Success
  echo ""
  echo "✅ Config Fetches:"
  success_count=$(kubectl logs -n production deployment/config-api --since=5m 2>/dev/null | grep "SECRET_ACCESS_SUCCESS" | wc -l)
  echo "Successful fetches: $success_count"
  
  echo ""
  echo "Next check in 5 minutes..."
  sleep 300  # Check every 5 minutes
done
```

**Usage:**
```bash
chmod +x monitor-deployment.sh
./monitor-deployment.sh > monitoring-log.txt 2>&1 &
```

---

## 🚨 Common Issues & Solutions

| Issue | Symptoms | Solution |
|-------|----------|----------|
| **Services can't fetch config** | "❌ FATAL: CONFIG_SERVER_TOKEN required" | Verify tokens match in all services |
| **Authentication failures** | ACCESS_DENIED in logs | Check CONFIG_SERVER_TOKEN = INTERNAL_CONFIG_TOKEN |
| **High error rate** | Many 5xx errors | Review logs, may need rollback |
| **CORS errors** | Blocked by CORS policy | Update ALLOWED_ORIGINS in config-api |
| **Rate limiting blocks users** | Many 429 responses | Increase rate limit or investigate attack |
| **Pod crashes** | Pod restarts frequently | Check logs for memory/resource issues |

---

## ⏰ Why 24 Hours?

**Full Coverage:**
- ✅ Includes all traffic patterns (peak hours, off-hours)
- ✅ Covers different time zones
- ✅ Surfaces memory leaks (appear after hours)
- ✅ Tests cache expiration behaviors
- ✅ Builds confidence in stability

**Early Detection:**
- Catches issues before they impact many users
- Allows quick rollback if needed
- Identifies gradual degradation

---

## ✅ Success Criteria (After 24 Hours)

Consider deployment successful if:

- ✅ All services running without crashes
- ✅ No authentication failures (< 0.1% of requests)
- ✅ Error rate same or better than before
- ✅ No CORS issues reported
- ✅ Rate limiting works but doesn't block real users
- ✅ No user complaints or support tickets
- ✅ All config fetches successful
- ✅ Performance metrics stable

If all criteria met: Reduce monitoring to normal frequency (daily instead of hourly).

---

## 📊 Monitoring Tools

### Option 1: Command Line (Basic)
Use the monitoring script above or manual kubectl commands.

### Option 2: Kubernetes Dashboard
1. Access your Kubernetes dashboard
2. Navigate to production namespace
3. Watch deployments, pods, and logs in real-time

### Option 3: Grafana (Recommended)
Create dashboard with panels for:
- Service uptime
- Request rate
- Error rate
- Authentication success/failure
- Rate limit hits

---

## 📱 Set Up Alerts

**Don't manually check constantly!** Automate alerts:

```yaml
# Example: Alert on auth failures
- alert: ConfigAPIAuthFailures
  expr: rate(auth_failures[5m]) > 0.1
  for: 5m
  annotations:
    summary: "Multiple authentication failures"
  # Sends to: Slack, PagerDuty, Email
```

**With alerts, you only act when notified**, making 24-hour monitoring sustainable.

---

## 📝 Post-Monitoring Report

After 24 hours, document:
1. Total requests processed
2. Error rate (%)
3. Authentication failure rate (%)
4. Any issues encountered and how resolved
5. Performance comparison (before vs after)
6. Recommendations for tuning

**Example:**
```
24-Hour Monitoring Report - Config-API Deployment
Date: January 14-15, 2026

✅ Total Requests: 1,245,678
✅ Error Rate: 0.02% (247 errors)
✅ Auth Failures: 0% (0 failures)
✅ Uptime: 100%
✅ Issues: None
✅ Recommendation: Deployment successful, reduce to normal monitoring
```

---

**Remember:** 24-hour monitoring is standard practice for major deployments. It ensures your security improvements work correctly before declaring victory!
