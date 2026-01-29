# Zone4Build Documentation Site

Comprehensive documentation for the Zone4Build multi-tenant SaaS e-commerce platform.

## 🚀 Quick Start

### Local Development

```bash
cd /home/odile/workspace/documentation
npm start
```

Visit `http://localhost:3000` to view the documentation site locally.

### Build Static Site

```bash
npm run build
```

The static site will be built to the `build/` directory.

### Serve Built Site

```bash
npm run serve
```

## 📦 Deployment to Kubernetes

### Prerequisites

- Docker installed and configured
- kubectl configured for your cluster
- Access to push to `zone4build` Docker registry

### Step 1: Build Docker Image

```bash
cd /home/odile/workspace/documentation
docker build -t zone4build/docs:latest .
docker push zone4build/docs:latest
```

Or use the Makefile:

```bash
make docker-build
```

### Step 2: Deploy to Kubernetes

```bash
kubectl apply -f k8s-deployment.yaml
```

Or use the Makefile:

```bash
make deploy
```

### Step 3: Verify Deployment

```bash
# Check deployment status
kubectl get deployment docs

# Check pods
kubectl get pods -l app=docs

# Check service
kubectl get svc docs

# Check ingress
kubectl get ingress docs
```

### Step 4: Access Documentation

Once deployed, the documentation will be available at:
- **https://docs.zone4build.com**

The ingress is configured with:
- SSL/TLS via cert-manager (Let's Encrypt)
- Automatic HTTPS redirect
- Health check endpoint at `/health`

## 🔧 Configuration

### Update Site Configuration

Edit `docusaurus.config.ts` to change:
- Site title and tagline
- URL and base path
- Navbar items
- Footer content
- Theme settings

### Update Sidebar Navigation

Edit `sidebars.ts` to modify the documentation structure.

### Add New Documentation

1. Add markdown files to the appropriate directory in `docs/`
2. Update `sidebars.ts` to include the new files
3. Rebuild and redeploy

## 📁 Documentation Structure

```
docs/
├── intro.md                          # Landing page
├── platform/
│   ├── architecture/                 # Platform architecture docs
│   ├── deployment/                   # Deployment guides
│   ├── security/                     # Security and Keycloak
│   └── monitoring/                   # Monitoring and observability
├── services/
│   └── commerce-api/                 # Commerce API documentation
├── guides/
│   ├── quickstart/                   # Getting started guides
│   ├── development/                  # Development workflows
│   ├── cicd/                         # CI/CD documentation
│   └── database/                     # Database management
└── reference/                        # API reference (future)
```

## 🛠️ Maintenance

### Update Documentation

To update documentation from source:

```bash
cd /home/odile/workspace/documentation
./organize-docs.sh
```

This script copies the latest markdown files from:
- `/home/odile/workspace/docs`
- `/home/odile/workspace/services/commerce-api/docs`

### Rebuild and Redeploy

```bash
make build-deploy
```

This will:
1. Build the Docker image
2. Push to registry
3. Deploy to Kubernetes

## 🐛 Troubleshooting

### Build Errors

If you encounter MDX compilation errors:
1. Check the markdown file for invalid JSX syntax
2. Escape special characters like `<`, `>`, `{`, `}` in code blocks
3. Use proper code fencing with language identifiers

### Deployment Issues

```bash
# View pod logs
kubectl logs -l app=docs

# Describe deployment
kubectl describe deployment docs

# Check ingress configuration
kubectl describe ingress docs
```

### SSL Certificate Issues

```bash
# Check certificate status
kubectl get certificate docs-tls

# View cert-manager logs
kubectl logs -n cert-manager deployment/cert-manager
```

## 📊 Monitoring

### Health Check

```bash
curl https://docs.zone4build.com/health
```

Should return: `healthy`

### Resource Usage

```bash
# Check resource usage
kubectl top pods -l app=docs
```

## 🔄 CI/CD Integration

To set up automatic deployments:

1. Add GitHub Actions workflow
2. Configure Docker registry credentials
3. Set up kubectl access in CI/CD
4. Trigger builds on documentation changes

Example GitHub Actions workflow:

```yaml
name: Deploy Docs

on:
  push:
    branches: [main]
    paths:
      - 'documentation/**'
      - 'docs/**'
      - 'services/*/docs/**'

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build and push Docker image
        run: |
          cd documentation
          docker build -t zone4build/docs:latest .
          docker push zone4build/docs:latest
      - name: Deploy to Kubernetes
        run: |
          kubectl apply -f documentation/k8s-deployment.yaml
```

## 📝 License

Copyright © 2026 Zone4Build. All rights reserved.
