# 🏗️ Zone4Food Monorepo Guide

This repository has been migrated to a **Monorepo** structure managed by [Turborepo](https://turbo.build/).

## 🌟 Benefits
- **Parallel Builds**: Services and UI apps build simultaneously.
- **Caching**: Rebuilds are instant if code hasn't changed.
- **Unified Workflow**: Single commands to manage the entire stack.

## 📂 Structure
The project is organized into workspaces:
- `ui/*`: Frontend applications (Admin, Client, Tenant1)
- `services/*`: Backend API services

## 🛠️ Usage

### Installation
Install all dependencies for all services from the root:
```bash
npm install
```

### Development
Start all services in development mode (parallel):
```bash
npx turbo run dev
```

### Building
Build all services:
```bash
npx turbo run build
```

### Cleaning
Clean all `node_modules` and build artifacts:
```bash
npx turbo run clean
```

## 🔄 Migration Notes
- **Root package.json**: Defines the workspaces.
- **turbo.json**: Defines the build pipelines.
- **Legacy Scripts**: `build-all-services.sh` is no longer required but kept for reference.

## 📝 Adding New Services
1. Create a new folder in `services/`.
2. Add a `package.json` to that folder.
3. Run `npm install` in the root to link it.

## 🐳 Docker Builds
> [!WARNING]
> The previous `Dockerfile` setup (copying `package.json` locally) WILL NOT WORK because dependencies are now hoisted to the root.

### The Fix: Multi-Stage Builds with Turbo Prune
To build a specific app (e.g., `ui/admin`) in a monorepo, use `turbo prune`:

1.  **Prune**: Isolate only what is needed for the specific app.
    ```bash
    npx turbo prune --scope=ui/admin --docker
    ```
    This creates a folder `out/` with:
    - `json/`: All necessary package.json files.
    - `full/`: The source code.

2.  **Build**: Use a Dockerfile that copies from `out/`.

**Example Dockerfile Pattern:**
```dockerfile
FROM node:18-alpine AS base

FROM base AS builder
WORKDIR /app
COPY out/json/ .
COPY out/package-lock.json ./
RUN npm install
COPY out/full/ .
RUN npx turbo run build --filter=ui/admin
```
