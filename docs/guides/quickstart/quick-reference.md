# Quick Reference Guide

## 🚀 Common Commands

### Submodule Management

```bash
# Clone workspace with submodules
git clone --recurse-submodules https://github.com/zone4build/workspace.git

# Update all submodules
git submodule update --remote

# Check submodule status
git submodule status

# Initialize submodules (if not cloned with --recurse-submodules)
git submodule update --init --recursive
```

### Changeset Workflow

```bash
# Create changeset
cd ui/admin
npx changeset

# Version and release
npx changeset version
git add .
git commit -m "chore: release v1.2.0"
npx changeset tag
git push --follow-tags
```

### Development

```bash
# Install dependencies in a submodule
cd ui/admin
npm install

# Run dev server
npm run dev

# Build
npm run build
```

### Docker

```bash
# Build standalone image
cd ui/admin
docker build -f Dockerfile.standalone -t admin:latest .

# Run container
docker run -p 3000:3000 admin:latest
```

### Cleanup

```bash
# Run cleanup script
./scripts/cleanup.sh

# Manual cleanup
rm -rf node_modules
find . -name ".DS_Store" -delete
find ui -name ".next" -type d -exec rm -rf {} +
```

## 📁 Directory Structure

```
workspace/
├── ui/                    # UI submodules
│   ├── admin/            # Admin dashboard
│   ├── shop/             # E-commerce shop
│   ├── client/           # Client app
│   └── tenant1/          # Tenant app
├── services/             # Service submodules
│   ├── commerce-api/     # E-commerce API
│   ├── auth-api/         # Auth API
│   ├── doc-api/          # Document API
│   ├── notification-api/ # Notification service
│   └── bebe-api/         # Baby tracking API
├── docs/                 # Documentation
├── scripts/              # Utility scripts
└── .github/workflows/    # CI/CD
```

## 🔗 Repository Links

| Module | Repository |
|--------|-----------|
| Workspace | [zone4build/workspace](https://github.com/zone4build/workspace) |
| Admin | [zone4build/admin](https://github.com/zone4build/admin) |
| Shop | [zone4build/shop](https://github.com/zone4build/shop) |
| Client | [zone4build/client](https://github.com/zone4build/client) |
| Tenant1 | [zone4build/tenant1](https://github.com/zone4build/tenant1) |
| Commerce API | [zone4build/commerce-api](https://github.com/zone4build/commerce-api) |
| Auth API | [zone4build/auth-api](https://github.com/zone4build/auth-api) |
| Doc API | [zone4build/doc-api](https://github.com/zone4build/doc-api) |
| Notification API | [zone4build/notification-api](https://github.com/zone4build/notification-api) |
| Bebe API | [zone4build/bebe-api](https://github.com/zone4build/bebe-api) |

## 📚 Documentation

- [Submodule Architecture](./submodule-architecture.md) - Architecture overview
- [CI/CD Workflow](./cicd-workflow.md) - Deployment guide
- [Changeset Guide](./changeset-guide.md) - Version management
- [Changeset Setup](./changeset-setup.md) - Setup walkthrough
- [Cleanup Guide](./cleanup-guide.md) - Maintenance guide

## 🎯 Workflows

### Adding a Feature

1. Navigate to submodule: `cd ui/admin`
2. Create branch: `git checkout -b feature/my-feature`
3. Make changes
4. Create changeset: `npx changeset`
5. Commit: `git commit -m "feat: my feature"`
6. Push: `git push origin feature/my-feature`
7. Create PR and merge
8. Update workspace: `git add ui/admin && git commit -m "chore: update admin"`

### Releasing a Version

1. Navigate to submodule: `cd ui/admin`
2. Version: `npx changeset version`
3. Commit: `git commit -m "chore: release v1.2.0"`
4. Tag: `npx changeset tag`
5. Push: `git push --follow-tags`
6. CI/CD deploys automatically

### Troubleshooting

**Submodule empty?**
```bash
git submodule update --init --recursive
```

**Build failing?**
```bash
cd <submodule>
npm install
npm run build
```

**Deployment not triggering?**
```bash
# Check tag format
git tag
# Should be: module@version
```

## 💡 Tips

- Use `npx changeset` for all version changes
- Test Docker builds locally before pushing
- Keep submodules updated regularly
- Document breaking changes in CHANGELOG
- Use semantic versioning consistently
