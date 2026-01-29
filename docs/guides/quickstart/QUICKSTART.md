# Quick Start: Deploy Your First Shop

## Step 1: Set GitHub Token

```bash
# Replace with your actual GitHub token
export GITHUB_TOKEN="ghp_your_actual_token_here"

# Optional: Make it permanent
echo 'export GITHUB_TOKEN="ghp_your_actual_token_here"' >> ~/.bashrc
source ~/.bashrc
```

**Get your token here**: https://github.com/settings/tokens
- Click "Generate new token (classic)"
- Select scopes: `repo`, `workflow`
- Copy the token

## Step 2: Deploy a Shop

```bash
# Deploy myelectro3 shop with gadget products
REALM_NAME=myelectro3 SEED_TYPE=gadget ./setup_platform-github-netlify.sh
```

That's it! The script will:
1. ✅ Create Keycloak realm `myelectro3`
2. ✅ Create databases (`myelectro3_commerce`, `myelectro3_notification`)
3. ✅ Create GitHub repo: `https://github.com/zone4build/shop-myelectro3`
4. ✅ Deploy to Netlify: `https://shop-myelectro3.netlify.app`

## Step 3: Wait for Build (~2-5 minutes)

Check build status:
- Netlify Dashboard: https://app.netlify.com/sites/shop-myelectro3/deploys
- Or wait for the script to complete

## Step 4: Test Your Shop

```bash
# Test the deployed shop
curl https://shop-myelectro3.netlify.app

# Test the API
curl -H "x-tenant-id: myelectro3" https://api.zone4build.com/commerce/products
```

## Deploy More Shops

```bash
# Deploy toys shop
REALM_NAME=toys SEED_TYPE=grocery ./setup_platform-github-netlify.sh

# Deploy fashion shop
REALM_NAME=fashion SEED_TYPE=grocery ./setup_platform-github-netlify.sh

# Deploy electronics shop
REALM_NAME=electronics SEED_TYPE=gadget ./setup_platform-github-netlify.sh
```

## What You Get

Each shop deployment creates:
- ✅ GitHub repository: `https://github.com/zone4build/shop-{name}`
- ✅ Netlify site: `https://shop-{name}.netlify.app`
- ✅ Keycloak realm with test users
- ✅ Database with seed products
- ✅ Automatic deployments on git push

## Default Configuration

- **GitHub Organization**: `zone4build` (already configured)
- **Netlify Token**: Already configured in script
- **API URL**: `https://api.zone4build.com`
- **Auth URL**: `https://auth.zone4build.com`

## Troubleshooting

### Error: "GITHUB_TOKEN environment variable not set"

```bash
export GITHUB_TOKEN="ghp_your_token_here"
```

### Check if token is set

```bash
echo $GITHUB_TOKEN
# Should print: ghp_...
```

### View all deployed shops

```bash
# GitHub repos
gh repo list zone4build --limit 100 | grep "^shop-"

# Netlify sites
netlify sites:list | grep "shop-"
```

## Cost

- **GitHub**: Free (public repos)
- **Netlify Pro**: $19/month (unlimited shops)
- **Total**: $19/month for 300+ shops

## Next Steps

1. Deploy your first shop (see Step 2 above)
2. Wait for build to complete
3. Test the shop URL
4. Deploy 299 more shops! 🚀
