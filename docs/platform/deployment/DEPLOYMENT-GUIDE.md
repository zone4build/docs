# Deployment Guide for Zone4Food API Services

## Pre-Deployment Checklist

Before deploying, ensure you have:

1. ✅ Kubernetes cluster running
2. ✅ `saas-platform` namespace exists
3. ⚠️ Container images built and available
4. ⚠️ Secrets updated (currently using placeholder values)

## Quick Deploy (Development/Testing)

For development/testing with placeholder images, you can deploy immediately:

```bash
# Upgrade existing Helm release
helm upgrade zone4food . \
  --namespace saas-platform \
  --timeout 10m \
  --wait

# Speedy deployment (Dev only)
./scripts/speedy-deploy.sh [service-name]
```

> [!TIP]
> Use `./scripts/speedy-deploy.sh commerce-api` to quickly apply changes and restart the commerce-api service without waiting for other pods.

# Or install fresh
helm install zone4food-platform . \
  --namespace saas-platform \
  --create-namespace \
  --timeout 10m \
  --wait
```

## Production Deployment

### Step 1: Build Container Images

You need to build Docker images for each service. Here's a template Dockerfile for Node.js services:

```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 3000

CMD ["node", "index.js"]
```

Build and push images:

```bash
# Build commerce-api
docker build -t your-registry/commerce-api:v1.0.0 ./path/to/commerce-api
docker push your-registry/commerce-api:v1.0.0

# Repeat for other services
docker build -t your-registry/sp-auth-api:v1.0.0 ./path/to/sp-auth-api
docker push your-registry/sp-auth-api:v1.0.0

docker build -t your-registry/sp-doc-api:v1.0.0 ./path/to/sp-doc-api
docker push your-registry/sp-doc-api:v1.0.0

docker build -t your-registry/sp-notification-api:v1.0.0 ./path/to/sp-notification-api
docker push your-registry/sp-notification-api:v1.0.0

docker build -t your-registry/sp-bebe-api:v1.0.0 ./path/to/sp-bebe-api
docker push your-registry/sp-bebe-api:v1.0.0
```

### Step 2: Create Production Values File

Create `production-values.yaml`:

```yaml
global:
  domain: zone4food.com
  environment: production

commerceApi:
  image:
    repository: your-registry/commerce-api
    tag: v1.0.0
    pullPolicy: Always

spAuthApi:
  image:
    repository: your-registry/sp-auth-api
    tag: v1.0.0
    pullPolicy: Always

spDocApi:
  image:
    repository: your-registry/sp-doc-api
    tag: v1.0.0
    pullPolicy: Always

spNotificationApi:
  image:
    repository: your-registry/sp-notification-api
    tag: v1.0.0
    pullPolicy: Always

spBebeApi:
  image:
    repository: your-registry/sp-bebe-api
    tag: v1.0.0
    pullPolicy: Always
```

### Step 3: Update Secrets

Create secure secrets:

```bash
# Generate secure passwords
DB_PASS=$(openssl rand -base64 32)
ADMIN_PASS=$(openssl rand -base64 32)
JWT_SECRET=$(openssl rand -base64 64)

# Update secrets in values file or use kubectl
kubectl create secret generic commerce-api-secrets \
  --from-literal=db-password="$DB_PASS" \
  --from-literal=jwt-secret="$JWT_SECRET" \
  --namespace=saas-platform \
  --dry-run=client -o yaml | kubectl apply -f -
```

### Step 4: Deploy

```bash
helm upgrade zone4food . \
  --namespace saas-platform \
  --values production-values.yaml \
  --timeout 15m \
  --wait
```

## Deployment Without Container Images (Mock Deployment)

If you want to deploy without actual container images (for testing Kubernetes manifests), you can use a simple nginx image as a placeholder:

```bash
# Create a temporary values file with nginx as placeholder
cat > test-values.yaml <<EOF
commerceApi:
  image:
    repository: nginx
    tag: alpine
    pullPolicy: IfNotPresent

spAuthApi:
  image:
    repository: nginx
    tag: alpine
    pullPolicy: IfNotPresent

spDocApi:
  image:
    repository: nginx
    tag: alpine
    pullPolicy: IfNotPresent

spNotificationApi:
  image:
    repository: nginx
    tag: alpine
    pullPolicy: IfNotPresent

spBebeApi:
  image:
    repository: nginx
    tag: alpine
    pullPolicy: IfNotPresent
EOF

# Deploy with test values
helm upgrade zone4food . \
  --namespace saas-platform \
  --values test-values.yaml \
  --timeout 10m \
  --wait
```

## Verification Commands

```bash
# Check all pods
kubectl get pods -n saas-platform

# Check services
kubectl get svc -n saas-platform

# Check ingress
kubectl get ingress -n saas-platform

# View logs for a specific service
kubectl logs -n saas-platform -l app=commerce-api --tail=50

# Describe a pod
kubectl describe pod -n saas-platform -l app=commerce-api

# Check events
kubectl get events -n saas-platform --sort-by='.lastTimestamp'
```

## Rollback

If something goes wrong:

```bash
# Rollback to previous release
helm rollback zone4food -n saas-platform

# Or rollback to specific revision
helm rollback zone4food 7 -n saas-platform
```

## Troubleshooting

### Pods not starting
```bash
# Check pod status
kubectl get pods -n saas-platform

# View pod logs
kubectl logs -n saas-platform <pod-name>

# Describe pod for events
kubectl describe pod -n saas-platform <pod-name>
```

### Image pull errors
- Verify image names and tags
- Check image registry credentials
- Ensure images are pushed to registry

### Database connection errors
- Verify PostgreSQL is running
- Check database credentials in secrets
- Verify service names and ports
