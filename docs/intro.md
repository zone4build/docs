---
sidebar_position: 1
slug: /
---

# Zone4Build Platform Documentation

Welcome to the **Zone4Build Platform Documentation**. This comprehensive guide covers everything you need to know about our multi-tenant SaaS e-commerce platform.

## 🚀 Quick Links

- **[Quickstart Guide](./guides/quickstart/QUICKSTART.md)** - Get started in minutes
- **[Architecture Overview](./platform/architecture/ARCHITECTURE.md)** - Understand the platform design
- **[Deployment Guide](./platform/deployment/DEPLOYMENT-GUIDE.md)** - Deploy to production
- **[Commerce API](./services/commerce-api/API_COOKBOOK.md)** - API reference and cookbook

## 📚 Documentation Sections

### Platform Documentation

Learn about the core platform architecture, multi-tenancy design, security, and monitoring:

- **[Architecture](./platform/architecture/ARCHITECTURE.md)** - System design and multi-tenant architecture
- **[Deployment](./platform/deployment/DEPLOYMENT-GUIDE.md)** - Production deployment and scaling
- **[Security](./platform/security/SECURITY.md)** - Authentication, authorization, and Keycloak integration
- **[Monitoring](./platform/monitoring/MONITORING_GUIDE.md)** - Grafana, logging, and observability

### Services Documentation

Detailed documentation for each microservice:

- **[Commerce API](./services/commerce-api/API_COOKBOOK.md)** - E-commerce backend service
  - [Role Sync Flow](./services/commerce-api/ROLE_SYNC_FLOW.md)
  - [Keycloak Integration](./services/commerce-api/KEYCLOAK_INTEGRATION.md)
  - [Entity Reference](./services/commerce-api/USER_ENTITY.md)

### Guides

Step-by-step guides for common tasks:

- **[Quickstart](./guides/quickstart/QUICKSTART.md)** - Installation and setup
- **[Development](./guides/development/LOCAL_DEVELOPMENT_AND_MAINTENANCE.md)** - Local development workflow
- **[CI/CD](./guides/cicd/CI-CD-WORKFLOW.md)** - Continuous integration and deployment
- **[Database](./guides/database/DATABASE-TOOLS.md)** - Database management and tools

## 🏗️ Platform Overview

Zone4Build is a **multi-tenant SaaS e-commerce platform** built with:

- **Microservices Architecture** - Scalable, independent services
- **Kubernetes Deployment** - Container orchestration and auto-scaling
- **Multi-tenant Database** - Isolated data per tenant with PgBouncer
- **Keycloak Authentication** - Enterprise SSO and role-based access control
- **Next.js Storefronts** - Fast, SEO-friendly shop frontends
- **NestJS/Fastify APIs** - High-performance backend services

## 🎯 Key Features

- ✅ **Multi-tenant isolation** - Each tenant has dedicated database and realm
- ✅ **Dynamic JWT validation** - Support for multiple Keycloak realms
- ✅ **Automatic role sync** - Keycloak roles synced to local database
- ✅ **JSONB translations** - Native multi-language support
- ✅ **Wallet & Loyalty** - Built-in points and currency system
- ✅ **Order fulfillment** - Delivery personnel workflow
- ✅ **Real-time notifications** - WebSocket and push notifications

## 🔧 Technology Stack

### Frontend
- Next.js 13+ (App Router)
- React 18
- TypeScript
- TailwindCSS

### Backend
- NestJS (Commerce, Auth APIs)
- Fastify (Notification, Doc APIs)
- PostgreSQL 15
- Redis
- PgBouncer

### Infrastructure
- Kubernetes
- Docker
- Nginx Ingress
- Cert-Manager (Let's Encrypt)
- Grafana + Prometheus

## 📖 Getting Started

1. **[Install Prerequisites](./guides/quickstart/INSTALLATION.md)**
2. **[Clone and Setup](./guides/quickstart/QUICKSTART.md)**
3. **[Local Development](./guides/development/LOCAL_DEVELOPMENT_AND_MAINTENANCE.md)**
4. **[Deploy to Production](./platform/deployment/DEPLOYMENT-GUIDE.md)**

## 🤝 Contributing

This documentation is continuously updated. If you find any issues or have suggestions, please contact the development team.

---

**Last Updated:** January 2026  
**Platform Version:** 2.0  
**Documentation Site:** https://docs.zone4build.com
