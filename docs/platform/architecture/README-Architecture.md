# Zone4Food SaaS Platform - Keycloak 16.1.1 Complete Setup

> **Production-ready Keycloak authentication for your Zone4Food SaaS platform on MicroK8s + Ubuntu 22.04**

## 📦 What's Included

This package contains everything you need to deploy Keycloak 16.1.1 for your Zone4Food platform:

- ✅ Complete Helm chart with all Kubernetes manifests
- ✅ Automated setup and deployment scripts
- ✅ Pre-configured `zone4food` realm with 5 clients
- ✅ High availability (2 replicas) with clustering
- ✅ PostgreSQL database backend
- ✅ SSL/TLS certificates via Let's Encrypt
- ✅ Health checks and monitoring ready
- ✅ Comprehensive documentation

## 🚀 Quick Start (10 Minutes)

```bash
# 1. Setup MicroK8s
sudo ./scripts/setup-microk8s.sh

# 2. Reload your shell
source ~/.bashrc

# 3. Deploy everything
./scripts/deploy.sh

# 4. Verify deployment
./scripts/health-check.sh
```

**Access Keycloak:** https://auth.zone4food.com/admin  
**Credentials:** admin / admin (⚠️ change immediately!)

## 📚 Documentation

We've created extensive documentation to help you:

| Document | What's Inside | When to Read |
|----------|--------------|--------------|
| **[QUICKSTART.md](QUICKSTART.md)** | 3-step deployment guide | Start here! |
| **[SETUP-SUMMARY.md](SETUP-SUMMARY.md)** | Complete overview & troubleshooting | After deployment |
| **[KEYCLOAK-README.md](KEYCLOAK-README.md)** | Detailed setup & integration guides | For customization |
| **[DEPLOYMENT-CHECKLIST.md](DEPLOYMENT-CHECKLIST.md)** | Step-by-step checklist | During deployment |
| **[ARCHITECTURE.md](ARCHITECTURE.md)** | System diagrams & architecture | For understanding |

## 🏗️ Architecture

```
Internet → NGINX Ingress → Keycloak (2 replicas) → PostgreSQL
              ↓
    auth.zone4food.com
```

**Key Components:**
- Keycloak 16.1.1 (2 pods, HA)
- PostgreSQL 14.5 (1 pod, persistent)
- Kubernetes clustering (KUBE_PING)
- Let's Encrypt SSL certificates
- Session affinity for clustering

## 🔐 Pre-Configured Clients

Your Keycloak comes with 5 clients ready to use:

1. **zone4food-frontend** - Web application (Public)
2. **zone4food-admin** - Admin portal (Public)
3. **auth-api** - Auth microservice (Confidential)
4. **commerce-api** - Commerce microservice (Confidential)
5. **doc-api** - Document microservice (Confidential)

## 📁 Project Structure

```
zone4food-keycloak/
├── Chart.yaml                      # Helm chart definition
├── values.yaml                     # Your configuration
├── templates/
│   ├── _helpers.tpl               # Template helpers
│   └── keycloak/                  # Keycloak manifests (7 files)
├── charts/
│   └── keycloak/values.yaml       # Keycloak values
├── scripts/
│   ├── setup-microk8s.sh         # MicroK8s setup
│   ├── deploy.sh                  # Deploy platform
│   └── health-check.sh            # Health checks
└── docs/ (this is the docs!)
    ├── QUICKSTART.md
    ├── SETUP-SUMMARY.md
    ├── KEYCLOAK-README.md
    ├── DEPLOYMENT-CHECKLIST.md
    └── ARCHITECTURE.md
```

## ⚙️ Prerequisites

- Ubuntu 22.04 LTS
- 8GB RAM minimum (16GB recommended)
- 50GB disk space
- Root/sudo access
- Domain configured (*.zone4food.com)

## 🔧 Configuration

All configuration is in `values.yaml`. Key settings:

```yaml
global:
  domain: zone4food.com              # Your domain
  
keycloak:
  auth:
    adminUser: admin
    adminPassword: "admin"           # ⚠️ CHANGE THIS!
  
  database:
    host: postgresql-service
    database: keycloak
    user: keycloak
    password: "admin"                # ⚠️ CHANGE THIS!
```

## 🛠️ Common Operations

### Check Status
```bash
kubectl get pods -n saas-platform
./scripts/health-check.sh
```

### View Logs
```bash
kubectl logs -n saas-platform -l app=keycloak --tail=100
```

### Scale Replicas
```bash
kubectl scale deployment zone4food-keycloak -n saas-platform --replicas=3
```

### Upgrade Deployment
```bash
./scripts/deploy.sh --upgrade
```

### Access Locally
```bash
kubectl port-forward -n saas-platform svc/zone4food-keycloak 8080:8080
# Then access: http://localhost:8080
```

## 🔐 Security Checklist

Before production:

- [ ] Change admin password
- [ ] Change database password  
- [ ] Rotate client secrets
- [ ] Configure firewall (ports 80, 443)
- [ ] Verify SSL certificates
- [ ] Set up backups
- [ ] Enable monitoring
- [ ] Review network policies

## 📊 Resource Requirements

**Minimum:**
- Memory: 3GB
- CPU: 1.5 cores
- Storage: 30GB

**Recommended:**
- Memory: 8GB+
- CPU: 4 cores
- Storage: 50GB+

## 🔍 Troubleshooting

### Pods not starting?
```bash
kubectl describe pod -n saas-platform <pod-name>
kubectl get events -n saas-platform --sort-by='.lastTimestamp'
```

### Database connection issues?
```bash
kubectl get pods -n saas-platform -l app=postgresql
kubectl logs -n saas-platform -l app=postgresql
```

### Ingress not working?
```bash
kubectl get ingress -n saas-platform
kubectl describe ingress -n saas-platform
kubectl get certificates -n saas-platform
```

See **[KEYCLOAK-README.md](KEYCLOAK-README.md)** for detailed troubleshooting.

## 🔄 Backup & Recovery

### Backup Database
```bash
kubectl exec -n saas-platform postgresql-service-0 -- \
  pg_dump -U keycloak keycloak > keycloak-backup-$(date +%Y%m%d).sql
```

### Backup Configuration
```bash
kubectl get configmap zone4food-keycloak-config -n saas-platform -o yaml > realm-backup.yaml
kubectl get secret -n saas-platform -o yaml > secrets-backup.yaml
```

## 🔌 Integration Examples

### Node.js Backend
```javascript
const Keycloak = require('keycloak-connect');

const keycloak = new Keycloak({}, {
  realm: 'zone4food',
  'auth-server-url': 'https://auth.zone4food.com',
  'ssl-required': 'external',
  'resource': 'auth-api',
  'credentials': {
    'secret': 'YOUR_CLIENT_SECRET'
  }
});

app.use(keycloak.middleware());
app.get('/api/protected', keycloak.protect(), (req, res) => {
  res.json({ message: 'Protected resource' });
});
```

### Next.js Frontend
```javascript
import NextAuth from 'next-auth';
import KeycloakProvider from 'next-auth/providers/keycloak';

export default NextAuth({
  providers: [
    KeycloakProvider({
      clientId: 'zone4food-frontend',
      issuer: 'https://auth.zone4food.com/realms/zone4food',
    })
  ]
});
```

See **[KEYCLOAK-README.md](KEYCLOAK-README.md)** for complete integration examples.

## 📈 What's Next?

After deployment:

1. **Secure your setup** - Change passwords, rotate secrets
2. **Customize realm** - Add themes, configure email
3. **Integrate apps** - Connect your frontends and APIs
4. **Set up monitoring** - Enable metrics, configure alerts
5. **Plan backups** - Schedule regular database backups
6. **Test thoroughly** - Verify all authentication flows

## 🆘 Support

- **Full Documentation:** See all markdown files in this directory
- **Keycloak 16 Docs:** https://www.keycloak.org/docs/16.1/
- **MicroK8s Docs:** https://microk8s.io/docs

## ⚠️ Important Notes

1. **Keycloak 16.1.1** is from 2021. Consider upgrading to Keycloak 23+ for latest features
2. **Default passwords** must be changed before production
3. **DNS configuration** is required for domain access
4. **SSL certificates** auto-issue via Let's Encrypt (DNS must be configured)

## 📝 License

Apache 2.0

## 👥 Maintainers

Zone4Food Team - admin@zone4food.com

---

## 🎉 Ready to Deploy?

Follow these steps:

1. Read **[QUICKSTART.md](QUICKSTART.md)** (2 minutes)
2. Review **[DEPLOYMENT-CHECKLIST.md](DEPLOYMENT-CHECKLIST.md)** (5 minutes)
3. Run deployment (10 minutes)
4. Celebrate! 🎊

**Need help?** Check **[KEYCLOAK-README.md](KEYCLOAK-README.md)** for detailed guides.

---

**Last Updated:** December 2024  
**Keycloak Version:** 16.1.1  
**Platform:** MicroK8s on Ubuntu 22.04
# zone4food-keycloak
