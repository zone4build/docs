import type { SidebarsConfig } from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  tutorialSidebar: [
    'intro',
    {
      type: 'category',
      label: 'Platform',
      items: [
        {
          type: 'category',
          label: 'Architecture',
          items: [
            'platform/architecture/ARCHITECTURE',
            'platform/architecture/MULTI_TENANCY_ARCHITECTURE',
            'platform/architecture/README-Architecture',
            'platform/architecture/submodule-architecture',
          ],
        },
        {
          type: 'category',
          label: 'Deployment',
          items: [
            'platform/deployment/DEPLOYMENT-GUIDE',
            'platform/deployment/PRODUCTION_DEPLOYMENT',
            'platform/deployment/QUICK_DEPLOY',
            'platform/deployment/DEPLOYMENT-CHECKLIST',
            'platform/deployment/PRODUCTION',
          ],
        },
        {
          type: 'category',
          label: 'Security',
          items: [
            'platform/security/SECURITY',
            'platform/security/SECURITY_AUDIT',
            'platform/security/KEYCLOAK-SETUP-GUIDE',
            'platform/security/KEYCLOAK-README',
          ],
        },
        {
          type: 'category',
          label: 'Monitoring',
          items: [
            'platform/monitoring/MONITORING_GUIDE',
            'platform/monitoring/GRAFANA-GUIDE',
            'platform/monitoring/MONITORING',
          ],
        },
      ],
    },
  ],

  servicesSidebar: [
    {
      type: 'category',
      label: 'Commerce API',
      items: [
        'services/commerce-api/API_COOKBOOK',
        'services/commerce-api/ROLE_SYNC_FLOW',
        'services/commerce-api/KEYCLOAK_INTEGRATION',
        'services/commerce-api/MULTI_TENANT_ARCHITECTURE',
        {
          type: 'category',
          label: 'Entities',
          items: [
            'services/commerce-api/USER_ENTITY',
            'services/commerce-api/PRODUCT_ENTITY',
            'services/commerce-api/ORDER_ENTITY',
            'services/commerce-api/CATEGORY_ENTITY',
            'services/commerce-api/SHOP_ENTITY',
          ],
        },
      ],
    },
  ],

  guidesSidebar: [
    {
      type: 'category',
      label: 'Quickstart',
      items: [
        'guides/quickstart/QUICKSTART',
        'guides/quickstart/INSTALLATION',
        'guides/quickstart/quick-reference',
      ],
    },
    {
      type: 'category',
      label: 'Development',
      items: [
        'guides/development/LOCAL_DEVELOPMENT_AND_MAINTENANCE',
        'guides/development/TURBOREPO-DEVELOPMENT-GUIDE',
        'guides/development/TURBOREPO-QUICK-REFERENCE',
        'guides/development/MONOREPO-GUIDE',
      ],
    },
    {
      type: 'category',
      label: 'CI/CD',
      items: [
        'guides/cicd/CI-CD-WORKFLOW',
        'guides/cicd/GITHUB-WORKFLOW',
        'guides/cicd/TAG-TRIGGERED-CD',
        'guides/cicd/MANUAL-CD-TRIGGER',
      ],
    },
    {
      type: 'category',
      label: 'Database',
      items: [
        'guides/database/DATABASE-TOOLS',
        'guides/database/database-and-sync-howto',
        'guides/database/tenant_database_configuration',
      ],
    },
  ],
};

export default sidebars;
