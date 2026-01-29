# GitHub Workflow Guide

This guide explains how to use GitHub templates and workflows for the Zone4Food Keycloak project.

## Table of Contents
1. [Pull Request Workflow](#pull-request-workflow)
2. [Issue Templates](#issue-templates)
3. [Branch Protection](#branch-protection)

---

## Pull Request Workflow

### Creating a Pull Request

We use a feature branch workflow. **Never push directly to `main`**.

#### Step 1: Create a Feature Branch
```bash
# Create and switch to a new branch
git checkout -b feature/your-feature-name

# Or for bug fixes
git checkout -b fix/bug-description
```

#### Step 2: Make Your Changes
```bash
# Make your code changes
# ...

# Stage and commit
git add .
git commit -m "feat: Your descriptive commit message"
```

#### Step 3: Push to GitHub
```bash
git push origin feature/your-feature-name
```

#### Step 4: Create Pull Request
1. Go to the repository on GitHub
2. Click "Compare & pull request"
3. Fill out the PR template (it will auto-populate)
4. Request reviewers
5. Submit the PR

### PR Template Sections

The PR template includes:
- **Description**: Brief overview of changes
- **Type of Change**: Bug fix, feature, breaking change, etc.
- **Related Issues**: Link to issues using `#issue_number`
- **Changes Made**: Bullet list of main changes
- **Testing**: Test steps and checklist
- **Deployment Notes**: Any special deployment considerations
- **Checklist**: Pre-merge verification items

---

## Issue Templates

When creating a new issue, you'll be prompted to choose a template:

### 🐛 Bug Report

Use this template to report bugs or unexpected behavior.

**Key sections:**
- Bug description
- Steps to reproduce
- Expected vs actual behavior
- Environment details (service, deployment, versions)
- Screenshots/logs

**Example:**
```markdown
## Bug Description
The sp-auth-api returns 500 error when creating users

## Steps to Reproduce
1. POST to /api/v1/auth/zone4food/user
2. With payload: {...}
3. Observe 500 error

## Environment
- Service: sp-auth-api
- Deployment: Production
- Helm Chart Version: revision 73
```

### ✨ Feature Request

Use this template to propose new features or enhancements.

**Key sections:**
- Feature description
- Problem statement
- Proposed solution
- Use cases
- Priority level

**Example:**
```markdown
## Feature Description
Add rate limiting to authentication endpoints

## Problem Statement
Currently, there's no protection against brute force attacks

## Priority
- [x] High - Important for upcoming release
```

### 📝 Documentation Update

Use this template to request documentation improvements.

**Key sections:**
- Documentation issue
- Type of documentation
- Current state vs proposed changes
- Affected files

**Example:**
```markdown
## Documentation Issue
API testing guide is missing group management examples

## Type of Documentation
- [x] API Documentation

## Affected Files
- docs/AUTH-API-TESTING.md
```

---

## Branch Protection

The `main` branch is protected to ensure code quality.

### Protection Rules

- ✅ Pull requests required before merging
- ✅ Code review required
- ✅ Conversation resolution required
- ⚠️ **Note**: Full enforcement requires GitHub Team/Enterprise for private repos

### Workflow Best Practices

1. **Always use feature branches**
   ```bash
   git checkout -b feature/my-feature
   ```

2. **Keep branches focused**
   - One feature/fix per branch
   - Small, reviewable changes

3. **Write descriptive commits**
   ```bash
   git commit -m "feat: Add user authentication endpoint"
   git commit -m "fix: Resolve memory leak in Prometheus scraper"
   git commit -m "docs: Update deployment guide"
   ```

4. **Keep your branch updated**
   ```bash
   git checkout main
   git pull origin main
   git checkout feature/my-feature
   git rebase main
   ```

5. **Delete branches after merge**
   ```bash
   git branch -d feature/my-feature
   git push origin --delete feature/my-feature
   ```

---

## Commit Message Convention

We follow conventional commits:

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `style:` Code style changes (formatting)
- `refactor:` Code refactoring
- `test:` Adding or updating tests
- `chore:` Maintenance tasks

**Examples:**
```bash
feat: Add Prometheus RBAC for pod metrics
fix: Resolve 500 error in user creation endpoint
docs: Add API testing guide
chore: Update dependencies
```

---

## Getting Help

- 💬 **Questions**: Use [GitHub Discussions](https://github.com/sanofiMbm/zone4food-keycloak/discussions)
- 🔒 **Security**: Report vulnerabilities via [Security Advisories](https://github.com/sanofiMbm/zone4food-keycloak/security/advisories/new)
- 📖 **Documentation**: Check the [docs](../docs/) directory

---

## Quick Reference

### Common Commands
```bash
# Start new feature
git checkout -b feature/my-feature

# Commit changes
git add .
git commit -m "feat: Description"

# Push to GitHub
git push origin feature/my-feature

# Update from main
git checkout main && git pull
git checkout feature/my-feature && git rebase main

# Clean up after merge
git branch -d feature/my-feature
git push origin --delete feature/my-feature
```

### PR Checklist
- [ ] Feature branch created
- [ ] Changes committed with descriptive messages
- [ ] Tests added/updated
- [ ] Documentation updated
- [ ] PR template filled out
- [ ] Reviewers assigned
- [ ] CI checks passing
