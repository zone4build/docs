# Submodule Architecture Guide

## Overview

This workspace uses **git submodules** to manage independent modules. Each module is a separate repository that can be developed, versioned, and deployed independently.

## 🏗️ Architecture

### Main Workspace
- **Repository**: `https://github.com/zone4build/workspace`
- **Purpose**: Orchestrates all submodules, shared CI/CD, and infrastructure
- **Does NOT contain**: Application code (moved to submodules)

### Submodules (9 total)

#### UI Modules (4)
| Module | Repository | Purpose |
|--------|-----------|---------|
| `ui/admin` | [zone4build/admin](https://github.com/zone4build/admin) | Admin dashboard |
| `ui/shop` | [zone4build/shop](https://github.com/zone4build/shop) | E-commerce shop |
| `ui/client` | [zone4build/client](https://github.com/zone4build/client) | Client application |
| `ui/tenant1` | [zone4build/tenant1](https://github.com/zone4build/tenant1) | Tenant application |

#### Service Modules (5)
| Module | Repository | Purpose |
|--------|-----------|---------|
| `services/commerce-api` | [zone4build/commerce-api](https://github.com/zone4build/commerce-api) | E-commerce API |
| `services/auth-api` | [zone4build/auth-api](https://github.com/zone4build/auth-api) | Authentication API |
| `services/doc-api` | [zone4build/doc-api](https://github.com/zone4build/doc-api) | Document management API |
| `services/notification-api` | [zone4build/notification-api](https://github.com/zone4build/notification-api) | Notification service |
| `services/bebe-api` | [zone4build/bebe-api](https://github.com/zone4build/bebe-api) | Baby tracking API |

## 🔄 Working with Submodules

### Cloning the Workspace

```bash
# Clone with all submodules
git clone --recurse-submodules https://github.com/zone4build/workspace.git

# Or if already cloned
git submodule update --init --recursive
```

### Updating Submodules

```bash
# Update all submodules to latest
git submodule update --remote

# Update specific submodule
git submodule update --remote ui/admin

# Check status
git submodule status
```

### Making Changes to a Submodule

```bash
# 1. Navigate to submodule
cd ui/admin

# 2. Create a new branch
git checkout -b feature/my-feature

# 3. Make changes
# ... edit files ...

# 4. Create changeset
npx changeset

# 5. Commit and push
git add .
git commit -m "feat: add new feature"
git push origin feature/my-feature

# 6. Create PR in submodule repo
# ... merge PR ...

# 7. Update main workspace to point to new commit
cd ../..
git add ui/admin
git commit -m "chore: update admin to latest"
git push origin main
```

## 📦 Versioning Strategy

### Semantic Versioning
All modules follow [Semantic Versioning](https://semver.org/):
- **Major** (1.0.0 → 2.0.0): Breaking changes
- **Minor** (1.0.0 → 1.1.0): New features
- **Patch** (1.0.0 → 1.0.1): Bug fixes

### Using Changesets

Each submodule uses `@changesets/cli` for version management:

```bash
cd ui/admin
npx changeset        # Create changeset
npx changeset version # Bump version
npx changeset tag    # Create git tag
```

See [Changeset Guide](./changeset-guide.md) for details.

## 🚀 Deployment

### CI/CD Workflow

The main workspace contains CI/CD workflows that:
1. Detect version tags (e.g., `admin@1.2.0`)
2. Build Docker images
3. Push to container registry
4. Deploy to Kubernetes

### Triggering Deployments

```bash
# In a submodule
cd ui/admin

# Version and tag
npx changeset version
git add .
git commit -m "chore: release v1.2.0"
git push origin main

# Create tag
npx changeset tag
git push --follow-tags

# CI/CD will automatically deploy
```

## 🐳 Docker Images

Each submodule has two Dockerfiles:
- `Dockerfile` - Original (for monorepo context)
- `Dockerfile.standalone` - Standalone build

The CI/CD uses `Dockerfile.standalone` for independent builds.

## 📁 Directory Structure

```
workspace/
├── .github/
│   └── workflows/
│       └── cd.yml           # CI/CD workflow
├── docs/                    # Documentation
│   ├── README.md           # This file
│   ├── changeset-guide.md
│   ├── changeset-setup.md
│   └── cleanup-guide.md
├── scripts/
│   ├── setup-changesets.sh # Setup changesets
│   └── cleanup.sh          # Cleanup script
├── charts/                  # Helm charts
├── themes/                  # Keycloak themes
├── ui/                      # UI submodules
│   ├── admin/              # → zone4build/admin
│   ├── shop/               # → zone4build/shop
│   ├── client/             # → zone4build/client
│   └── tenant1/            # → zone4build/tenant1
└── services/               # Service submodules
    ├── commerce-api/       # → zone4build/commerce-api
    ├── auth-api/           # → zone4build/auth-api
    ├── doc-api/            # → zone4build/doc-api
    ├── notification-api/   # → zone4build/notification-api
    └── bebe-api/           # → zone4build/bebe-api
```

## 🔧 Development Workflow

### 1. Feature Development

```bash
# Clone workspace
git clone --recurse-submodules https://github.com/zone4build/workspace.git
cd workspace

# Work on a submodule
cd ui/admin
git checkout -b feature/new-feature

# Make changes, test locally
npm install
npm run dev

# Create changeset
npx changeset

# Commit and push
git add .
git commit -m "feat: add new feature"
git push origin feature/new-feature
```

### 2. Release Process

```bash
# In submodule
cd ui/admin

# Merge feature branch to main
git checkout main
git pull origin main

# Version
npx changeset version
git add .
git commit -m "chore: release v1.2.0"

# Tag and push
npx changeset tag
git push --follow-tags

# Update main workspace
cd ../..
git add ui/admin
git commit -m "chore: update admin to v1.2.0"
git push origin main
```

## 🛠️ Maintenance

### Regular Tasks

**Weekly:**
```bash
# Update all submodules
git submodule update --remote

# Check for updates
git submodule status
```

**Monthly:**
```bash
# Clean build artifacts
./scripts/cleanup.sh

# Update dependencies in submodules
cd ui/admin && npm update
cd ../shop && npm update
# ... etc
```

## 📚 Additional Resources

- [Changeset Setup](./changeset-setup.md)
- [Changeset Usage Guide](./changeset-guide.md)
- [Cleanup Guide](./cleanup-guide.md)
- [Git Submodules Documentation](https://git-scm.com/book/en/v2/Git-Tools-Submodules)

## ❓ Troubleshooting

### Submodule is empty
```bash
git submodule update --init --recursive
```

### Submodule shows uncommitted changes
```bash
cd <submodule>
git status
git checkout main
```

### Update workspace after submodule changes
```bash
git add <submodule-path>
git commit -m "chore: update submodule"
git push origin main
```
