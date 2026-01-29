# Keycloak 16.1.1 Deployment Checklist

## Pre-Deployment ✅

- [ ] Ubuntu 22.04 server with 8GB+ RAM
- [ ] Domain DNS configured (A records for *.zone4food.com)
- [ ] Ports 80 and 443 open in firewall
- [ ] Root/sudo access available

## Initial Setup ⚙️

- [ ] Run `sudo ./scripts/setup-microk8s.sh`
- [ ] Verify MicroK8s: `microk8s status`
- [ ] Source bashrc: `source ~/.bashrc` or re-login
- [ ] Verify kubectl: `kubectl version`

## Configuration 📝

- [ ] Review `values.yaml` for your domain
- [ ] **IMPORTANT:** Change admin password in `values.yaml`
- [ ] **IMPORTANT:** Change database password in `values.yaml`
- [ ] Update client secrets if needed
- [ ] Verify storage class settings

## Deployment 🚀

- [ ] Test with dry-run: `./scripts/deploy.sh --dry-run`
- [ ] Deploy: `./scripts/deploy.sh`
- [ ] Wait for pods to be ready (5-10 minutes)
- [ ] Run health check: `./scripts/health-check.sh`

## Verification ✔️

- [ ] Check all pods running: `kubectl get pods -n saas-platform`
- [ ] Check services: `kubectl get svc -n saas-platform`
- [ ] Check ingress: `kubectl get ingress -n saas-platform`
- [ ] Access Keycloak: https://auth.zone4food.com/admin
- [ ] Login with admin credentials
- [ ] Verify `zone4food` realm exists
- [ ] Check all clients are configured
- [ ] Test health endpoints:
  - https://auth.zone4food.com/health/live
  - https://auth.zone4food.com/health/ready

## Post-Deployment Security 🔐

- [ ] Change admin password in Keycloak UI
- [ ] Rotate database passwords
- [ ] Get and store client secrets:
  ```bash
  kubectl get secret keycloak-client-secrets -n saas-platform -o yaml > client-secrets-backup.yaml
  ```
- [ ] Enable firewall: `sudo ufw enable`
- [ ] Set up SSL certificates (auto via cert-manager)
- [ ] Configure backup cron job
- [ ] Set up monitoring/alerting

## Integration Testing 🧪

- [ ] Test frontend authentication flow
- [ ] Test API authentication with client credentials
- [ ] Verify token generation and validation
- [ ] Test user registration (if enabled)
- [ ] Test password reset flow
- [ ] Verify session management

## Monitoring Setup 📊

- [ ] Check Keycloak logs: `kubectl logs -n saas-platform -l app=keycloak`
- [ ] Monitor resource usage: `kubectl top pods -n saas-platform`
- [ ] Set up alerts for pod failures
- [ ] Configure log aggregation
- [ ] Enable Keycloak metrics endpoint

## Backup & Recovery 💾

- [ ] Test PostgreSQL backup:
  ```bash
  kubectl exec -n saas-platform postgresql-service-0 -- \
    pg_dump -U keycloak keycloak > keycloak-backup.sql
  ```
- [ ] Backup realm configuration
- [ ] Document recovery procedure
- [ ] Test restore process in dev environment

## Documentation 📚

- [ ] Document custom realm settings
- [ ] Save client credentials securely
- [ ] Document integration endpoints
- [ ] Create runbook for common issues
- [ ] Share access URLs with team

## Optional Enhancements 🌟

- [ ] Set up custom Keycloak theme
- [ ] Configure email server for notifications
- [ ] Enable social login providers
- [ ] Set up user federation (LDAP/AD)
- [ ] Configure advanced password policies
- [ ] Enable audit logging
- [ ] Set up Prometheus metrics
- [ ] Create Grafana dashboards

## Troubleshooting Commands 🔧

```bash
# View all resources
kubectl get all -n saas-platform

# Check pod logs
kubectl logs -n saas-platform -l app=keycloak --tail=100

# Describe problematic pod
kubectl describe pod -n saas-platform <pod-name>

# Check events
kubectl get events -n saas-platform --sort-by='.lastTimestamp'

# Port forward for local access
kubectl port-forward -n saas-platform svc/zone4food-keycloak 8080:8080

# Restart Keycloak
kubectl rollout restart deployment zone4food-keycloak -n saas-platform

# Scale replicas
kubectl scale deployment zone4food-keycloak -n saas-platform --replicas=2
```

## Known Issues & Solutions 🐛

### Pods stuck in Pending
- Check PVC status: `kubectl get pvc -n saas-platform`
- Verify storage provisioner: `kubectl get storageclass`

### Database connection errors
- Verify PostgreSQL is running: `kubectl get pods -n saas-platform -l app=postgresql`
- Check database credentials in secrets

### Ingress not accessible
- Verify cert-manager: `kubectl get certificates -n saas-platform`
- Check ingress controller: `kubectl get pods -n ingress`
- Verify DNS resolution

### Realm not created
- Check init job: `kubectl get jobs -n saas-platform`
- View job logs: `kubectl logs -n saas-platform job/zone4food-keycloak-realm-init`

## Success Criteria ✨

Your deployment is successful when:
- ✅ All pods are Running and Ready
- ✅ Keycloak admin console accessible at https://auth.zone4food.com/admin
- ✅ `zone4food` realm visible in admin console
- ✅ All 5 clients configured correctly
- ✅ Health endpoints returning 200 OK
- ✅ SSL certificates issued and valid
- ✅ Can create and authenticate test users

---

**Deployment Date:** _______________
**Deployed By:** _______________
**Environment:** Production / Staging / Development
**Notes:** _______________________________________________________________
