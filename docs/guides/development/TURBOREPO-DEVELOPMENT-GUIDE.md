# Turborepo Development Guide

**Complete guide for working with Zone4Food monorepo using Turborepo**

---

## Table of Contents

- [Overview](#overview)
- [Monorepo Structure](#monorepo-structure)
- [Root-Based Development Approach](#root-based-development-approach)
- [Turborepo Commands](#turborepo-commands)
- [Docker Build Strategy](#docker-build-strategy)
- [Changesets & Versioning](#changesets--versioning)
- [Development Workflow](#development-workflow)
- [CI/CD Integration](#cicd-integration)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

---

## Overview

This monorepo uses **Turborepo** for orchestrating builds, tests, and development across multiple services and UI applications. All operations should be run from the **repository root**.

### Key Technologies

- **Turborepo**: Build orchestration and caching
- **npm Workspaces**: Dependency management
- **Changesets**: Version management and changelogs
- **Docker**: Multi-stage builds from root context
- **GitHub Actions**: Automated CI/CD

---

## Monorepo Structure

```
zone4food-keycloak/
├── package.json              # Root package with workspace configuration
├── turbo.json               # Turborepo pipeline configuration
├── .changeset/              # Changeset configuration
│   └── config.json
├── services/                # Backend services
│   ├── commerce-api/
│   ├── sp-auth-api/
│   ├── sp-bebe-api/
│   ├── sp-doc-api/
│   └── sp-notification-api/
├── ui/                      # Frontend applications
│   ├── admin/
│   ├── client/
│   └── tenant1/
├── charts/                  # Helm charts
├── scripts/                 # Deployment scripts
└── docs/                    # Documentation
```

### Workspace Configuration

**Root [`package.json`](file:///home/user/projects/zone4food-keycloak/package.json):**
```json
{
  "name": "zone4food-monorepo",
  "private": true,
  "workspaces": [
    "ui/*",
    "services/*"
  ],
  "scripts": {
    "build": "turbo run build",
    "dev": "turbo run dev",
    "lint": "turbo run lint",
    "clean": "turbo run clean",
    "format": "prettier --write \"**/*.{ts,tsx,md}\"",
    "release": "changeset tag"
  }
}
```

---

## Root-Based Development Approach

### ✅ **ALWAYS Work from Root**

All commands should be executed from the repository root (`/home/user/projects/zone4food-keycloak`).

#### Why Root-Based?

1. **Turborepo orchestration** - Manages task dependencies across workspaces
2. **Shared caching** - Reuses build artifacts across services
3. **Parallel execution** - Runs tasks concurrently when possible
4. **Docker builds** - Context is set to root in CI/CD
5. **Consistent workflow** - Same approach for all developers

### ❌ **Don't Do This:**

```bash
# ❌ WRONG - Running from service directory
cd services/sp-auth-api
npm run build
npm run dev
```

### ✅ **Do This Instead:**

```bash
# ✅ CORRECT - Running from root
npm run build              # Build all workspaces
npm run dev                # Run all dev servers
turbo run build --filter=sp-auth-api  # Build specific service
```

---

## Turborepo Commands

### Configuration

**[`turbo.json`](file:///home/user/projects/zone4food-keycloak/turbo.json):**
```json
{
  "$schema": "https://turbo.build/schema.json",
  "tasks": {
    "build": {
      "dependsOn": ["^build"],
      "outputs": [".next/**", "dist/**", "build/**"]
    },
    "lint": {},
    "test": {},
    "dev": {
      "cache": false,
      "persistent": true
    },
    "clean": {
      "cache": false
    }
  }
}
```

### Common Commands

#### 1. **Build All Workspaces**

```bash
# Build everything
npm run build

# Or explicitly with turbo
turbo run build
```

**What it does:**
- Builds all services and UI apps in dependency order
- Caches outputs for faster subsequent builds
- Runs in parallel where possible

#### 2. **Build Specific Workspace**

```bash
# Build single service
turbo run build --filter=sp-auth-api

# Build multiple services
turbo run build --filter=sp-auth-api --filter=commerce-api

# Build all services (not UI)
turbo run build --filter='./services/*'

# Build all UI apps
turbo run build --filter='./ui/*'
```

#### 3. **Development Mode**

```bash
# Run all dev servers
npm run dev

# Run specific service in dev mode
turbo run dev --filter=sp-auth-api

# Run multiple services
turbo run dev --filter=sp-auth-api --filter=commerce-api
```

#### 4. **Linting**

```bash
# Lint all workspaces
npm run lint

# Lint specific workspace
turbo run lint --filter=sp-auth-api

# Format code
npm run format
```

#### 5. **Testing**

```bash
# Run all tests
turbo run test

# Run tests for specific workspace
turbo run test --filter=sp-auth-api

# Run tests with coverage
turbo run test -- --coverage
```

#### 6. **Clean Build Artifacts**

```bash
# Clean all workspaces
npm run clean

# Clean specific workspace
turbo run clean --filter=sp-auth-api

# Clear Turbo cache
turbo run build --force
```

### Advanced Filtering

```bash
# Build workspace and its dependencies
turbo run build --filter=sp-auth-api...

# Build workspace and its dependents
turbo run build --filter=...sp-auth-api

# Build changed workspaces since last commit
turbo run build --filter=[HEAD^1]

# Build changed workspaces since main branch
turbo run build --filter=[origin/main]
```

---

## Docker Build Strategy

### Root Context Builds

All Docker builds use the **repository root** as the build context. This is critical for CI/CD.

#### Dockerfile Pattern for Services

**Example: [`services/sp-notification-api/Dockerfile`](file:///home/user/projects/zone4food-keycloak/services/sp-notification-api/Dockerfile)**

```dockerfile
FROM node:16

# Working directory
WORKDIR /usr/src/app

# Copy package files from SERVICE directory (not root)
COPY services/sp-notification-api/package*.json ./

# Install dependencies
RUN npm install --legacy-peer-deps

ENV NODE_ENV="production"

# Copy entire service directory
COPY services/sp-notification-api/ ./

EXPOSE 3000
CMD [ "npm", "start" ]
```

**Key Points:**
- ✅ Build context: Repository root (`.`)
- ✅ COPY from: `services/[service-name]/`
- ✅ WORKDIR: Service-specific (e.g., `/usr/src/app`)

#### Building Locally

```bash
# Build from root (same as CI/CD)
docker build -t sp-notification-api:local -f services/sp-notification-api/Dockerfile .

# Test the image
docker run --rm sp-notification-api:local npm run

# Run the container
docker run -p 3000:3000 sp-notification-api:local
```

#### CI/CD Build Configuration

**[`.github/workflows/cd.yml`](file:///home/user/projects/zone4food-keycloak/.github/workflows/cd.yml):**
```yaml
- name: Build and push Docker image
  uses: docker/build-push-action@v5
  with:
    context: .                                    # Root context
    file: services/sp-notification-api/Dockerfile # Service Dockerfile
    push: true
    no-cache: true
    tags: ${{ steps.meta.outputs.tags }}
```

---

## Changesets & Versioning

### What are Changesets?

Changesets help manage versioning and changelogs in monorepos. They track which packages changed and generate appropriate version bumps.

### Current Configuration

**[`.changeset/config.json`](file:///home/user/projects/zone4food-keycloak/.changeset/config.json):**
```json
{
  "$schema": "https://unpkg.com/@changesets/config/schema.json",
  "changelog": "@changesets/cli/changelog",
  "commit": false,
  "fixed": [],
  "linked": [],
  "access": "public",
  "baseBranch": "main",
  "updateInternalDependencies": "patch",
  "ignore": []
}
```

### Using Changesets

#### 1. **Create a Changeset**

```bash
# From root, create a new changeset
npx changeset
```

**Interactive prompts:**
1. Select which packages changed
2. Choose version bump type (major/minor/patch)
3. Write a summary of changes

**Example:**
```bash
$ npx changeset
🦋  Which packages would you like to include?
  ◉ sp-auth-api
  ◯ sp-notification-api
  ◯ commerce-api

🦋  What kind of change is this for sp-auth-api?
  ◯ major
  ◉ minor
  ◯ patch

🦋  Please enter a summary for this change:
  Added new authentication endpoints for OAuth2
```

This creates a file in `.changeset/` with your changes.

#### 2. **Version Packages**

```bash
# Apply changesets and update package versions
npx changeset version
```

This will:
- Update `package.json` versions
- Generate/update `CHANGELOG.md` files
- Remove consumed changeset files

#### 3. **Publish/Release**

```bash
# Tag releases
npm run release

# Or manually
npx changeset tag
```

### Changeset Workflow

```bash
# 1. Make code changes
git checkout -b feature/new-auth-endpoint

# 2. Create changeset
npx changeset
# Select packages, version bump, write summary

# 3. Commit changeset with code
git add .changeset/
git commit -m "feat: add new auth endpoint"

# 4. Push and create PR
git push origin feature/new-auth-endpoint

# 5. After merge, CI can auto-version and release
```

### Fixing Changeset Issues

If changesets aren't working as expected:

```bash
# Reinitialize changesets
npx changeset init

# Check changeset status
npx changeset status

# Verify configuration
cat .changeset/config.json
```

---

## Development Workflow

### Daily Development

```bash
# 1. Pull latest changes
git pull origin main

# 2. Install dependencies (if package.json changed)
npm install

# 3. Start development
npm run dev

# 4. Make changes to specific service
# Edit files in services/sp-auth-api/

# 5. Build and test
turbo run build --filter=sp-auth-api
turbo run test --filter=sp-auth-api

# 6. Lint and format
npm run lint
npm run format

# 7. Create changeset (if needed)
npx changeset

# 8. Commit and push
git add .
git commit -m "feat: your changes"
git push origin your-branch
```

### Adding a New Service

```bash
# 1. Create service directory
mkdir -p services/new-service

# 2. Initialize package.json
cd services/new-service
npm init -y

# 3. Update package.json name
# Set "name": "new-service"

# 4. Add scripts
# Add "build", "dev", "test" scripts

# 5. Return to root
cd ../..

# 6. Install dependencies
npm install

# 7. Verify workspace
npm run build --filter=new-service
```

### Adding a New UI App

```bash
# 1. Create Next.js app from root
npx create-next-app@latest ui/new-app

# 2. Update package.json
# Set "name": "new-app"

# 3. Install dependencies
npm install

# 4. Test
turbo run dev --filter=new-app
```

---

## CI/CD Integration

### GitHub Actions Workflow

**Build & Deploy Pipeline:**

1. **CI Workflow** (`.github/workflows/ci.yml`):
   ```bash
   npm ci                    # Install dependencies
   turbo run build test      # Build and test all
   ```

2. **CD Workflow** (`.github/workflows/cd.yml`):
   ```bash
   # Build Docker images for all services
   docker build -f services/[service]/Dockerfile .
   # Push to GHCR
   docker push ghcr.io/...
   ```

3. **Deploy Workflow** (`.github/workflows/deploy.yml`):
   ```bash
   # SSH to server
   git pull origin main
   ./scripts/deploy.sh --upgrade
   ```

### Local Testing Before Push

```bash
# Test what CI will run
npm ci
turbo run build test

# Test Docker build
docker build -t test-image -f services/sp-auth-api/Dockerfile .
docker run --rm test-image npm run

# Lint check
npm run lint
```

---

## Best Practices

### 1. **Always Use Root Commands**

```bash
# ✅ Good
npm run build
turbo run dev --filter=sp-auth-api

# ❌ Bad
cd services/sp-auth-api && npm run build
```

### 2. **Use Filters for Specific Work**

```bash
# Work on single service
turbo run dev --filter=sp-auth-api

# Work on related services
turbo run build --filter=sp-auth-api --filter=commerce-api
```

### 3. **Leverage Turbo Cache**

```bash
# First build (slow)
turbo run build

# Second build (instant if no changes)
turbo run build

# Force rebuild
turbo run build --force
```

### 4. **Keep Dockerfiles Consistent**

All service Dockerfiles should follow the same pattern:
- Build context: root (`.`)
- COPY from: `services/[name]/`
- Use service-specific WORKDIR

### 5. **Use Changesets for Versioning**

```bash
# Always create changeset for user-facing changes
npx changeset

# Document breaking changes
# Choose "major" for breaking changes
```

### 6. **Test Locally Before Pushing**

```bash
# Full CI simulation
npm ci
turbo run build test lint

# Docker build test
docker build -f services/[service]/Dockerfile .
```

### 7. **Keep Dependencies Updated**

```bash
# Update all workspaces
npm update

# Update specific workspace
npm update --workspace=sp-auth-api

# Check for outdated packages
npm outdated
```

---

## Troubleshooting

### Issue: "Cannot find module"

**Cause:** Dependencies not installed or workspace not recognized

**Solution:**
```bash
# From root
npm install

# Verify workspaces
npm ls --workspaces
```

### Issue: "Turbo command not found"

**Cause:** Turbo not installed globally

**Solution:**
```bash
# Use npx
npx turbo run build

# Or install globally
npm install -g turbo
```

### Issue: Docker build fails with "no such file"

**Cause:** Building from wrong context or incorrect COPY path

**Solution:**
```bash
# Always build from root
docker build -f services/[service]/Dockerfile .

# Check COPY paths in Dockerfile
# Should be: COPY services/[service]/ ./
```

### Issue: Changes not detected by Turbo

**Cause:** Turbo cache not invalidated

**Solution:**
```bash
# Force rebuild
turbo run build --force

# Clear cache
rm -rf .turbo
turbo run build
```

### Issue: Changeset not working

**Cause:** Configuration issue or not in git repository

**Solution:**
```bash
# Verify git repo
git status

# Reinitialize changesets
npx changeset init

# Check status
npx changeset status
```

### Issue: Workspace dependencies not resolving

**Cause:** Incorrect workspace configuration

**Solution:**
```bash
# Verify package.json workspaces
cat package.json | grep -A 5 workspaces

# Reinstall
rm -rf node_modules package-lock.json
npm install
```

---

## Quick Reference

### Essential Commands

```bash
# Development
npm run dev                              # Run all dev servers
turbo run dev --filter=sp-auth-api      # Run specific service

# Building
npm run build                            # Build all
turbo run build --filter=sp-auth-api    # Build specific

# Testing
turbo run test                           # Test all
turbo run test --filter=sp-auth-api     # Test specific

# Linting
npm run lint                             # Lint all
npm run format                           # Format all

# Changesets
npx changeset                            # Create changeset
npx changeset version                    # Version packages
npm run release                          # Tag releases

# Docker
docker build -f services/[service]/Dockerfile .
docker run --rm [image] npm run

# Cleanup
npm run clean                            # Clean build artifacts
turbo run build --force                  # Force rebuild
rm -rf .turbo                            # Clear cache
```

### File Locations

- Root config: [`package.json`](file:///home/user/projects/zone4food-keycloak/package.json)
- Turbo config: [`turbo.json`](file:///home/user/projects/zone4food-keycloak/turbo.json)
- Changeset config: [`.changeset/config.json`](file:///home/user/projects/zone4food-keycloak/.changeset/config.json)
- Services: `services/*/`
- UI apps: `ui/*/`
- Scripts: `scripts/`
- Docs: `docs/`

---

## Additional Resources

- [Turborepo Documentation](https://turbo.build/repo/docs)
- [npm Workspaces](https://docs.npmjs.com/cli/v7/using-npm/workspaces)
- [Changesets Documentation](https://github.com/changesets/changesets)
- [Docker Multi-stage Builds](https://docs.docker.com/build/building/multi-stage/)
- [Monorepo Guide](file:///home/user/projects/zone4food-keycloak/docs/MONOREPO-GUIDE.md)

---

**Last Updated:** 2025-12-31  
**Maintained by:** Zone4Food Development Team
