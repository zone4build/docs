# 🚀 Production Deployment Quick Reference

## Production Tokens (Generated)

```bash
# Config-API Internal Token (for microservices)
INTERNAL_CONFIG_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd

# Config-API Public Key (for UI applications)
PUBLIC_CONFIG_KEY=217c481e98ffa27082e7b437ac5e6d7f8fb6a728b18139d78eeb98510df03451
```

⚠️ **Store securely** - Never commit to git!

---

## Quick Deploy Commands

### 1. Create Kubernetes Secrets
```bash
kubectl create secret generic config-api-secrets \
  --from-literal=INTERNAL_CONFIG_TOKEN=7eaf62ab8d6c984f32156b09e47d23c89a0f5e712b4d38ca6e1f90d5c2a847bd \
  --from-literal=PUBLIC_CONFIG_KEY=217c481e98ffa27082e7b437ac5e6d7f8fb6a728b18139d78eeb98510df03451 \
  --from-literal=ALLOWED_ORIGINS=https://zone4food.com,https://admin.zone4food.com \
  -n production
```

### 2. Deploy Services
```bash
# Config-API first
kubectl apply -f config-api-deployment.yaml -n production
kubectl rollout status deployment/config-api -n production

# Then microservices
kubectl apply -f commerce-api-deployment.yaml -n production
kubectl apply -f auth-api-deployment.yaml -n production
kubectl apply -f notification-api-deployment.yaml -n production
```

### 3. Verify
```bash
# Check pods
kubectl get pods -n production

# Check logs
kubectl logs -n production deployment/commerce-api | grep "Remote config"
kubectl logs -n production deployment/config-api | grep AUDIT
```

---

## Critical Reminders

✅ All services use **SAME** token (INTERNAL_CONFIG_TOKEN)  
✅ Production tokens **different** from development  
✅ Update ALLOWED_ORIGINS with actual domains  
✅ Test in staging first  
✅ Monitor for 24 hours after deployment  
✅ Rotate tokens quarterly (April 14, 2026)

---

**Full Guide:** See production_deployment_guide.md
