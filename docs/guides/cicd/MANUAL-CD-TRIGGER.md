# Manual CD Trigger Instructions

The CD workflow has been updated to support manual triggering for testing purposes.

## How to Manually Deploy

1. **Go to GitHub Actions**:
   - Navigate to your repository on GitHub
   - Click on the "Actions" tab
   - Click on "CD" in the left sidebar

2. **Run the Workflow**:
   - Click the "Run workflow" button (top right)
   - In the dropdown, enter the tag: `commerce-api@2.0.1`
   - Click "Run workflow"

3. **Monitor the Deployment**:
   - Watch the workflow run in the Actions tab
   - It will:
     - Build the Docker image `commerce-api:2.0.1`
     - Push it to GitHub Container Registry
     - SSH into your production server
     - Run `deploy.sh --upgrade --set commerceApi.image.tag=2.0.1`

4. **Verify the Deployment**:
   - Once the workflow completes, check: https://api.zone4food.com/commerce/version
   - It should return `{"version":"2.0.1"}`

## Future Deployments

Once this manual test succeeds, future deployments will work automatically:
1. Create a changeset: `npm run ch`
2. Merge the "Version Packages" PR
3. The tag will be created and CD will trigger automatically

## Troubleshooting

If the manual trigger doesn't work, check:
- The workflow has the latest changes (refresh the Actions page)
- The tag format is correct: `service-name@version` (e.g., `commerce-api@2.0.1`)
- You have the necessary permissions to run workflows
