# Turborepo Quick Reference

**Essential commands for daily development**

---

## 🚀 Most Used Commands

```bash
# Development
npm run dev                              # Start all dev servers
turbo run dev --filter=sp-auth-api      # Start specific service

# Building
npm run build                            # Build everything
turbo run build --filter=sp-auth-api    # Build one service
turbo run build --filter='./services/*' # Build all services

# Testing & Linting
turbo run test                           # Run all tests
npm run lint                             # Lint everything
npm run format                           # Format code

# Changesets (Versioning)
npx changeset                            # Create version changeset
npx changeset version                    # Apply changesets
npm run release                          # Tag releases
```

---

## 📦 Working with Specific Services

```bash
# Filter by service name
turbo run build --filter=sp-auth-api
turbo run dev --filter=commerce-api
turbo run test --filter=sp-notification-api

# Multiple services
turbo run build --filter=sp-auth-api --filter=commerce-api

# All services (not UI)
turbo run build --filter='./services/*'

# All UI apps
turbo run build --filter='./ui/*'
```

---

## 🐳 Docker Commands

```bash
# Build from root (same as CI/CD)
docker build -t [service]:local -f services/[service]/Dockerfile .

# Examples
docker build -t sp-auth-api:local -f services/sp-auth-api/Dockerfile .
docker build -t admin-ui:local -f ui/admin/Dockerfile .

# Test image
docker run --rm [image]:local npm run

# Run container
docker run -p 3000:3000 [image]:local
```

---

## 🔄 Git & Changesets Workflow

```bash
# 1. Create feature branch
git checkout -b feature/new-feature

# 2. Make changes
# ... edit files ...

# 3. Create changeset (for version tracking)
npx changeset
# Select packages → Choose version bump → Write summary

# 4. Commit everything
git add .
git commit -m "feat: your feature description"

# 5. Push
git push origin feature/new-feature
```

---

## 🧹 Cleanup & Cache

```bash
# Clean build artifacts
npm run clean

# Clear Turbo cache
rm -rf .turbo

# Force rebuild (ignore cache)
turbo run build --force

# Clean and reinstall
rm -rf node_modules package-lock.json
npm install
```

---

## 🔍 Debugging

```bash
# Check workspace configuration
npm ls --workspaces

# See what Turbo will run
turbo run build --dry-run

# Verbose output
turbo run build --verbose

# Check changeset status
npx changeset status
```

---

## ⚡ Advanced Filters

```bash
# Build with dependencies
turbo run build --filter=sp-auth-api...

# Build with dependents
turbo run build --filter=...sp-auth-api

# Build changed since last commit
turbo run build --filter=[HEAD^1]

# Build changed since main
turbo run build --filter=[origin/main]
```

---

## 📋 Pre-Push Checklist

```bash
# Full CI simulation
npm ci
turbo run build test lint

# Test Docker build
docker build -f services/[service]/Dockerfile .

# Format code
npm run format

# Create changeset (if needed)
npx changeset
```

---

## 🚨 Common Issues

### "Cannot find module"
```bash
npm install
```

### "Turbo command not found"
```bash
npx turbo run build
```

### Docker build fails
```bash
# Always build from root
docker build -f services/[service]/Dockerfile .
```

### Changes not detected
```bash
turbo run build --force
```

---

## 📁 Important Files

- [`package.json`](file:///home/user/projects/zone4food-keycloak/package.json) - Root workspace config
- [`turbo.json`](file:///home/user/projects/zone4food-keycloak/turbo.json) - Turborepo pipeline
- [`.changeset/config.json`](file:///home/user/projects/zone4food-keycloak/.changeset/config.json) - Changeset config

---

## 📚 Full Documentation

See [TURBOREPO-DEVELOPMENT-GUIDE.md](./TURBOREPO-DEVELOPMENT-GUIDE.md) for complete guide.

---

**Remember:** Always work from repository root!
