# Tag-Triggered Deployment Workflow

## Overview
The deployment system uses two workflows:
1. **CD Workflow** - Builds and pushes versioned Docker images when tags are created
2. **Deploy to Production** - Deploys the images to your server

## How It Works

### Step 1: Create a Changeset
```bash
npm run ch
```
Select the service you changed and describe the changes.

### Step 2: Merge "Version Packages" PR
When you push to `main`, the Release workflow creates a "Version Packages" PR. Merge it.

### Step 3: Automatic Image Build
When the PR is merged, the Release workflow creates a tag (e.g., `commerce-api@2.0.1`), which triggers the **CD workflow** to:
- Build the Docker image with the version tag
- Push it to GitHub Container Registry

### Step 4: Deploy to Production
After the CD workflow completes, manually trigger the **Deploy to Production** workflow:
1. Go to Actions → "Deploy to Production"
2. Click "Run workflow"
3. Select "production" environment
4. Click "Run workflow"

The deployment script will automatically pull the latest image tags.

## Manual Testing

You can manually trigger the CD workflow to build a specific version:
1. Go to Actions → "CD"
2. Click "Run workflow"
3. Enter the tag (e.g., `commerce-api@2.0.1`)
4. Click "Run workflow"

## Verify Deployment

After deployment completes, verify the version:
```bash
curl https://api.zone4food.com/commerce/version
```

Should return: `{"version":"2.0.1"}`
