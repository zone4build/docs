#!/bin/bash

# Script to organize documentation files into Docusaurus structure

DOCS_DIR="/home/odile/workspace/documentation/docs"
SOURCE_DOCS="/home/odile/workspace/docs"
COMMERCE_DOCS="/home/odile/workspace/services/commerce-api/docs"

echo "📚 Organizing documentation files..."

# Create directory structure
mkdir -p "$DOCS_DIR/platform/architecture"
mkdir -p "$DOCS_DIR/platform/deployment"
mkdir -p "$DOCS_DIR/platform/security"
mkdir -p "$DOCS_DIR/platform/monitoring"
mkdir -p "$DOCS_DIR/services/commerce-api"
mkdir -p "$DOCS_DIR/services/auth-api"
mkdir -p "$DOCS_DIR/services/notification-api"
mkdir -p "$DOCS_DIR/services/doc-api"
mkdir -p "$DOCS_DIR/guides/quickstart"
mkdir -p "$DOCS_DIR/guides/development"
mkdir -p "$DOCS_DIR/guides/cicd"
mkdir -p "$DOCS_DIR/guides/database"
mkdir -p "$DOCS_DIR/reference"

# Copy platform architecture docs
echo "📐 Copying architecture docs..."
cp "$SOURCE_DOCS/ARCHITECTURE.md" "$DOCS_DIR/platform/architecture/"
cp "$SOURCE_DOCS/MULTI_TENANCY_ARCHITECTURE.md" "$DOCS_DIR/platform/architecture/"
cp "$SOURCE_DOCS/README-Architecture.md" "$DOCS_DIR/platform/architecture/"
cp "$SOURCE_DOCS/submodule-architecture.md" "$DOCS_DIR/platform/architecture/"

# Copy deployment docs
echo "🚀 Copying deployment docs..."
cp "$SOURCE_DOCS/DEPLOYMENT-GUIDE.md" "$DOCS_DIR/platform/deployment/"
cp "$SOURCE_DOCS/PRODUCTION_DEPLOYMENT.md" "$DOCS_DIR/platform/deployment/"
cp "$SOURCE_DOCS/QUICK_DEPLOY.md" "$DOCS_DIR/platform/deployment/"
cp "$SOURCE_DOCS/DEPLOYMENT-CHECKLIST.md" "$DOCS_DIR/platform/deployment/"
cp "$SOURCE_DOCS/PRODUCTION.md" "$DOCS_DIR/platform/deployment/"

# Copy security docs
echo "🔒 Copying security docs..."
cp "$SOURCE_DOCS/SECURITY.md" "$DOCS_DIR/platform/security/"
cp "$SOURCE_DOCS/SECURITY_AUDIT.md" "$DOCS_DIR/platform/security/"
cp "$SOURCE_DOCS/KEYCLOAK-SETUP-GUIDE.md" "$DOCS_DIR/platform/security/"
cp "$SOURCE_DOCS/KEYCLOAK-README.md" "$DOCS_DIR/platform/security/"

# Copy monitoring docs
echo "📊 Copying monitoring docs..."
cp "$SOURCE_DOCS/MONITORING_GUIDE.md" "$DOCS_DIR/platform/monitoring/"
cp "$SOURCE_DOCS/GRAFANA-GUIDE.md" "$DOCS_DIR/platform/monitoring/"
cp "$SOURCE_DOCS/MONITORING.md" "$DOCS_DIR/platform/monitoring/"

# Copy commerce-api docs
echo "🛒 Copying commerce-api docs..."
cp -r "$COMMERCE_DOCS"/* "$DOCS_DIR/services/commerce-api/" 2>/dev/null || true

# Copy CI/CD docs
echo "⚙️ Copying CI/CD docs..."
cp "$SOURCE_DOCS/CI-CD-WORKFLOW.md" "$DOCS_DIR/guides/cicd/"
cp "$SOURCE_DOCS/GITHUB-WORKFLOW.md" "$DOCS_DIR/guides/cicd/"
cp "$SOURCE_DOCS/TAG-TRIGGERED-CD.md" "$DOCS_DIR/guides/cicd/"
cp "$SOURCE_DOCS/MANUAL-CD-TRIGGER.md" "$DOCS_DIR/guides/cicd/"
cp "$SOURCE_DOCS/cicd-workflow.md" "$DOCS_DIR/guides/cicd/"

# Copy quickstart docs
echo "⚡ Copying quickstart docs..."
cp "$SOURCE_DOCS/QUICKSTART.md" "$DOCS_DIR/guides/quickstart/"
cp "$SOURCE_DOCS/INSTALLATION.md" "$DOCS_DIR/guides/quickstart/"
cp "$SOURCE_DOCS/quick-reference.md" "$DOCS_DIR/guides/quickstart/"

# Copy development docs
echo "💻 Copying development docs..."
cp "$SOURCE_DOCS/LOCAL_DEVELOPMENT_AND_MAINTENANCE.md" "$DOCS_DIR/guides/development/"
cp "$SOURCE_DOCS/TURBOREPO-DEVELOPMENT-GUIDE.md" "$DOCS_DIR/guides/development/"
cp "$SOURCE_DOCS/TURBOREPO-QUICK-REFERENCE.md" "$DOCS_DIR/guides/development/"
cp "$SOURCE_DOCS/MONOREPO-GUIDE.md" "$DOCS_DIR/guides/development/"

# Copy database docs
echo "🗄️ Copying database docs..."
cp "$SOURCE_DOCS/DATABASE-TOOLS.md" "$DOCS_DIR/guides/database/"
cp "$SOURCE_DOCS/database-and-sync-howto.md" "$DOCS_DIR/guides/database/"
cp "$SOURCE_DOCS/tenant_database_configuration.md" "$DOCS_DIR/guides/database/"

echo "✅ Documentation organization complete!"
echo "📁 Files organized in: $DOCS_DIR"
