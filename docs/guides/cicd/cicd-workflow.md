# CI/CD Workflow Guide

## Overview

The workspace uses GitHub Actions for continuous deployment. The workflow automatically builds and deploys modules when version tags are pushed.

## 🔄 How It Works

### Trigger
The CD workflow triggers on:
- **Tag push**: `<module>@<version>` (e.g., `admin@1.2.0`)
- **Manual dispatch**: Via GitHub Actions UI

### Workflow Steps
1. **Extract metadata** from tag
2. **Checkout submodules**
3. **Build Docker image** using `Dockerfile.standalone`
4. **Push to registry** (ghcr.io)
5. **Deploy to Kubernetes**

## 📝 Tag Format

Tags must follow this format:
```
<module-name>@<version>
```

Examples:
- `admin@1.2.0`
- `shop@2.0.1`
- `commerce-api@1.5.3`

## 🚀 Deployment Process

### Automated (Recommended)

Using changesets:

```bash
# 1. Navigate to submodule
cd ui/admin

# 2. Version (creates tag)
npx changeset version
git add .
git commit -m "chore: release v1.2.0"

# 3. Create and push tags
npx changeset tag
git push --follow-tags

# CI/CD automatically deploys
```

### Manual

```bash
# 1. Navigate to submodule
cd ui/admin

# 2. Create tag
git tag admin@1.2.0

# 3. Push tag
git push origin admin@1.2.0

# CI/CD automatically deploys
```

## 🏗️ Build Process

### Docker Build

The workflow uses `Dockerfile.standalone` for each module:

```yaml
- name: Build and push Docker image
  uses: docker/build-push-action@v5
  with:
    context: ./ui/admin
    file: ./ui/admin/Dockerfile.standalone
    push: true
    tags: ghcr.io/zone4build/admin:1.2.0
```

### Build Arguments

For Next.js apps (shop, admin, client, tenant1):
```yaml
build-args: |
  NEXT_PUBLIC_API_URL=${{ secrets.NEXT_PUBLIC_API_URL }}
  NEXT_PUBLIC_STRIPE_KEY=${{ secrets.NEXT_PUBLIC_STRIPE_KEY }}
  # ... other env vars
```

## 🔐 Required Secrets

Configure these in GitHub repository settings:

### For UI Modules
- `NEXT_PUBLIC_API_URL`
- `NEXT_PUBLIC_STRIPE_KEY`
- `NEXT_PUBLIC_GOOGLE_MAP_API_KEY`
- (Add others as needed)

### For Services
- Database credentials
- API keys
- Service URLs

## 📊 Monitoring Deployments

### GitHub Actions
1. Go to repository → Actions tab
2. View workflow runs
3. Check logs for build/deploy status

### Kubernetes
```bash
# Check deployment status
kubectl get deployments -n production

# View pods
kubectl get pods -n production

# Check logs
kubectl logs -f <pod-name> -n production
```

## 🛠️ Workflow Configuration

### Current Setup

Location: `.github/workflows/cd.yml`

Key features:
- ✅ Automatic Docker builds
- ✅ Multi-architecture support
- ✅ Container registry push
- ✅ Kubernetes deployment

### Module Mapping

The workflow maps module names to paths:

```yaml
if [[ "$APP" == "admin" ]]; then
  PATH="ui/admin"
  IMAGE_SUFFIX="admin"
elif [[ "$APP" == "shop" ]]; then
  PATH="ui/shop"
  IMAGE_SUFFIX="shop"
# ... etc
fi
```

## 🔄 Updating the Workflow

### Adding a New Module

1. Add mapping in workflow:
```yaml
elif [[ "$APP" == "new-module" ]]; then
  PATH="ui/new-module"
  IMAGE_SUFFIX="new-module"
fi
```

2. Add build args if needed:
```yaml
build-args: |
  NEXT_PUBLIC_API_URL=${{ secrets.NEXT_PUBLIC_API_URL }}
```

3. Update Helm values for deployment

## 📋 Deployment Checklist

Before deploying:
- [ ] Code reviewed and merged
- [ ] Tests passing
- [ ] Changeset created
- [ ] Version bumped
- [ ] CHANGELOG updated
- [ ] Secrets configured
- [ ] Dockerfile.standalone tested locally

## 🐛 Troubleshooting

### Build Fails

**Check:**
1. Dockerfile.standalone syntax
2. Build context path
3. Required secrets configured
4. Dependencies installed

**Fix:**
```bash
# Test locally
cd ui/admin
docker build -f Dockerfile.standalone -t admin:test .
```

### Deployment Fails

**Check:**
1. Kubernetes cluster access
2. Namespace exists
3. Resources available
4. Image pull secrets configured

**Fix:**
```bash
# Check cluster
kubectl cluster-info

# Verify deployment
kubectl describe deployment admin -n production
```

### Tag Not Triggering

**Check:**
1. Tag format correct (`module@version`)
2. Tag pushed to remote
3. Workflow file syntax

**Fix:**
```bash
# List tags
git tag

# Push specific tag
git push origin admin@1.2.0
```

## 📚 Best Practices

1. **Always use changesets** for versioning
2. **Test locally** before pushing tags
3. **Monitor deployments** in GitHub Actions
4. **Use semantic versioning** consistently
5. **Document breaking changes** in CHANGELOG
6. **Keep secrets updated** in GitHub settings

## 🔗 Related Documentation

- [Submodule Architecture](./submodule-architecture.md)
- [Changeset Guide](./changeset-guide.md)
- [Cleanup Guide](./cleanup-guide.md)
