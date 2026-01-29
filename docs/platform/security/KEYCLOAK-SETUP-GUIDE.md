# 🔐 Guide Complet d'Installation Keycloak pour Zone4Food

Documentation complète pour déployer Keycloak 16.1.1 avec thème personnalisé multi-tenant, support RTL (arabe), mode sombre et responsive sur Kubernetes (MicroK8s).

## 📋 Table des Matières

- [Vue d'ensemble](#vue-densemble)
- [Prérequis](#prérequis)
- [Architecture](#architecture)
- [Installation](#installation)
  - [1. Installation de MicroK8s](#1-installation-de-microk8s)
  - [2. Configuration du Cluster](#2-configuration-du-cluster)
  - [3. Déploiement de PostgreSQL](#3-déploiement-de-postgresql)
  - [4. Déploiement de Keycloak](#4-déploiement-de-keycloak)
  - [5. Configuration du Thème](#5-configuration-du-thème)
- [Configuration Keycloak](#configuration-keycloak)
  - [Création du Realm](#création-du-realm)
  - [Configuration des Clients](#configuration-des-clients)
  - [Configuration des Thèmes](#configuration-des-thèmes)
  - [Configuration Multilingue](#configuration-multilingue)
- [Fonctionnalités du Thème](#fonctionnalités-du-thème)
- [Administration](#administration)
- [Dépannage](#dépannage)
- [Sécurité](#sécurité)
- [Maintenance](#maintenance)

---

## 🎯 Vue d'ensemble

Ce guide décrit l'installation complète d'une infrastructure d'authentification pour Zone4Food basée sur :

- **Keycloak 16.1.1** : Serveur d'authentification OpenID Connect / OAuth2
- **PostgreSQL 15** : Base de données backend
- **Kubernetes (MicroK8s)** : Orchestration de conteneurs
- **Nginx Ingress** : Reverse proxy avec SSL/TLS
- **Thème personnalisé** : Interface utilisateur brandée Zone4Food

### Caractéristiques

✅ **Multi-tenant** : Support de plusieurs clients avec branding personnalisé  
✅ **Multilingue** : Anglais, Français, Arabe (avec RTL)  
✅ **Mode sombre** : Interface jour/nuit avec persistance  
✅ **Responsive** : Optimisé mobile, tablette et desktop  
✅ **Haute disponibilité** : 2 réplicas Keycloak en cluster  
✅ **Sécurisé** : HTTPS avec Let's Encrypt, mots de passe chiffrés  

---

## 📦 Prérequis

### Système

- **OS** : Ubuntu 20.04+ (ou Debian 11+)
- **RAM** : 8 GB minimum (16 GB recommandé)
- **CPU** : 4 cores minimum
- **Disque** : 50 GB minimum
- **Réseau** : Accès Internet pour téléchargements

### Logiciels requis
```bash
# Installer les dépendances
sudo apt update
sudo apt install -y curl wget git docker.io

# Vérifier les versions
docker --version
```

### Nom de domaine

- Domaine configuré : `zone4food.com`
- Sous-domaine Keycloak : `auth.zone4food.com`
- DNS pointant vers votre serveur

---

## 🏗️ Architecture
```
┌─────────────────────────────────────────────────┐
│                  Internet                        │
└───────────────────┬─────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────┐
│          Nginx Ingress Controller               │
│         (SSL/TLS - Let's Encrypt)               │
└───────────────────┬─────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────┐
│    Kubernetes Service (ClusterIP)               │
└───────────────────┬─────────────────────────────┘
                    │
        ┌───────────┴───────────┐
        ▼                       ▼
┌──────────────┐      ┌──────────────┐
│  Keycloak    │◄────►│  Keycloak    │
│  Pod 1       │      │  Pod 2       │
│              │      │              │
│  (Cluster)   │      │  (Cluster)   │
└──────┬───────┘      └──────┬───────┘
       │                     │
       └──────────┬──────────┘
                  ▼
         ┌─────────────────┐
         │   PostgreSQL    │
         │   StatefulSet   │
         │                 │
         │   (Persistent)  │
         └─────────────────┘
```

### Composants

| Composant | Rôle | Réplicas |
|-----------|------|----------|
| Keycloak | Authentification | 2 |
| PostgreSQL | Base de données | 1 |
| Nginx Ingress | Reverse proxy | 1 |
| Cert-Manager | Certificats SSL | 1 |

---

## �� Installation

### 1. Installation de MicroK8s
```bash
# Installer MicroK8s
sudo snap install microk8s --classic --channel=1.28/stable

# Ajouter l'utilisateur au groupe microk8s
sudo usermod -a -G microk8s $USER
sudo chown -f -R $USER ~/.kube
newgrp microk8s

# Vérifier le statut
microk8s status --wait-ready

# Activer les addons nécessaires
microk8s enable dns
microk8s enable storage
microk8s enable ingress
microk8s enable cert-manager

# Créer un alias kubectl (optionnel)
alias kubectl='microk8s kubectl'
```

### 2. Configuration du Cluster
```bash
# Créer le namespace
microk8s kubectl create namespace saas-platform

# Vérifier le namespace
microk8s kubectl get namespaces
```

### 3. Déploiement de PostgreSQL

Créer le fichier `postgresql.yaml` :
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgresql
  namespace: saas-platform
spec:
  serviceName: postgresql-service
  replicas: 1
  selector:
    matchLabels:
      app: postgresql
  template:
    metadata:
      labels:
        app: postgresql
    spec:
      containers:
      - name: postgresql
        image: postgres:15
        ports:
        - containerPort: 5432
        env:
        - name: POSTGRES_DB
          value: keycloak
        - name: POSTGRES_USER
          value: keycloak
        - name: POSTGRES_PASSWORD
          value: "CHANGE_ME_IN_PRODUCTION"
        - name: PGDATA
          value: /var/lib/postgresql/data/pgdata
        volumeMounts:
        - name: postgresql-data
          mountPath: /var/lib/postgresql/data
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
  volumeClaimTemplates:
  - metadata:
      name: postgresql-data
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 20Gi
---
apiVersion: v1
kind: Service
metadata:
  name: postgresql-service
  namespace: saas-platform
spec:
  type: ClusterIP
  ports:
  - port: 5432
    targetPort: 5432
  selector:
    app: postgresql
```

Déployer :
```bash
microk8s kubectl apply -f postgresql.yaml

# Vérifier le déploiement
microk8s kubectl get pods -n saas-platform
microk8s kubectl get pvc -n saas-platform
```

### 4. Déploiement de Keycloak

#### Structure du projet
```bash
mkdir -p ~/projects/zone4food-keycloak
cd ~/projects/zone4food-keycloak

# Structure
zone4food-keycloak/
├── Chart.yaml
├── values.yaml
├── templates/
│   ├── namespace.yaml
│   ├── keycloak/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── ingress.yaml
│   │   ├── configmap.yaml
│   │   └── secrets.yaml
│   └── database/
│       └── postgresql.yaml
├── themes/
│   └── zone4food/
│       ├── login/
│       ├── account/
│       └── email/
└── scripts/
    ├── deploy.sh
    └── health-check.sh
```

#### Chart.yaml
```yaml
apiVersion: v2
name: zone4food-saas-platform
description: Zone4Food SaaS Platform with Keycloak
version: 1.0.0
type: application
maintainers:
  - name: Zone4Food Team
    email: tech@zone4food.com
```

#### values.yaml
```yaml
# Global Configuration
global:
  domain: zone4food.com
  environment: production

# Namespace
namespace:
  create: true
  name: saas-platform

# Keycloak Configuration
keycloak:
  replicas: 2
  image:
    repository: quay.io/keycloak/keycloak
    tag: "16.1.1"
    pullPolicy: IfNotPresent
  
  resources:
    requests:
      memory: "1Gi"
      cpu: "500m"
    limits:
      memory: "2Gi"
      cpu: "1000m"
  
  database:
    vendor: postgres
    host: postgresql-service
    port: 5432
    database: keycloak
    user: keycloak
    password: "CHANGE_ME"
  
  auth:
    adminUser: admin
    adminPassword: "CHANGE_ME"
  
  service:
    type: ClusterIP
    port: 8080
  
  clustering:
    enabled: true
    discoveryProtocol: kubernetes.KUBE_PING

# Ingress
ingress:
  enabled: true
  className: nginx
  annotations:
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
  hosts:
    - host: auth.zone4food.com
      paths:
        - path: /
          pathType: Prefix
  tls:
    - secretName: keycloak-tls
      hosts:
        - auth.zone4food.com
```

#### Déployer avec Helm
```bash
# Linter le chart
microk8s helm3 lint .

# Installer
microk8s helm3 install zone4food . -n saas-platform --wait

# Vérifier
microk8s kubectl get pods -n saas-platform
microk8s kubectl get svc -n saas-platform
microk8s kubectl get ingress -n saas-platform
```

### 5. Configuration du Thème

#### Créer le thème personnalisé
```bash
cd ~/projects/zone4food-keycloak
mkdir -p themes/zone4food/login/{resources/{css,js,img},messages}
```

#### Structure du thème
```
themes/zone4food/
├── login/
│   ├── theme.properties
│   ├── login.ftl
│   ├── register.ftl
│   ├── template.ftl
│   ├── resources/
│   │   ├── css/
│   │   │   ├── variables.css
│   │   │   ├── base.css
│   │   │   ├── components.css
│   │   │   ├── rtl.css
│   │   │   ├── dark-mode.css
│   │   │   └── mobile.css
│   │   ├── js/
│   │   │   ├── language-detector.js
│   │   │   ├── theme-switcher.js
│   │   │   └── tenant-branding.js
│   │   └── img/
│   │       ├── logo.png
│   │       └── favicon.ico
│   └── messages/
│       ├── messages_en.properties
│       ├── messages_fr.properties
│       └── messages_ar.properties
├── account/
└── email/
```

#### Créer l'image Docker avec le thème
```dockerfile
# Dockerfile
FROM quay.io/keycloak/keycloak:16.1.1

USER root
COPY themes/zone4food /opt/jboss/keycloak/themes/zone4food
RUN chown -R jboss:root /opt/jboss/keycloak/themes/zone4food
USER jboss
```
```bash
# Builder l'image
docker build -t zone4food-keycloak:16.1.1-custom .

# Importer dans MicroK8s
docker save zone4food-keycloak:16.1.1-custom | microk8s ctr image import -

# Mettre à jour values.yaml
# Changer:
# repository: quay.io/keycloak/keycloak
# En:
# repository: zone4food-keycloak
# tag: "16.1.1-custom"
# pullPolicy: Never

# Redéployer
microk8s helm3 upgrade zone4food . -n saas-platform
```

---

## ⚙️ Configuration Keycloak

### Accès à l'Admin Console
```
URL: https://auth.zone4food.com/auth/admin
Username: admin
Password: [votre mot de passe]
```

### Création du Realm

1. Cliquez sur **"Master"** (en haut à gauche)
2. Cliquez sur **"Add realm"**
3. **Name** : `zone4food`
4. **Enabled** : ON
5. Cliquez **"Create"**

### Configuration des Clients

#### Client Frontend (Public)
```
Client ID: zone4food-frontend
Client Protocol: openid-connect
Access Type: public
Valid Redirect URIs: https://app.zone4food.com/*
Web Origins: https://app.zone4food.com
```

#### Client Backend (Confidential)
```
Client ID: auth-api
Client Protocol: openid-connect
Access Type: confidential
Service Accounts Enabled: ON
Authorization Enabled: ON
Valid Redirect URIs: https://api.zone4food.com/*
```

### Configuration des Thèmes

1. Sélectionnez le realm **zone4food**
2. Menu gauche : **Realm Settings**
3. Onglet **Themes**
4. Configurez :
   - **Login Theme** : `zone4food`
   - **Account Theme** : `zone4food`
   - **Email Theme** : `zone4food`
5. Cliquez **Save**

### Configuration Multilingue

1. **Realm Settings** > **Localization**
2. **Internationalization Enabled** : ON
3. **Supported Locales** : 
   - ✅ `en` (English)
   - ✅ `fr` (Français)
   - ✅ `ar` (العربية)
4. **Default Locale** : `en`
5. Cliquez **Save**

---

## 🎨 Fonctionnalités du Thème

### Multi-langue avec RTL

Le thème supporte 3 langues :

| Langue | Code | Direction | Font |
|--------|------|-----------|------|
| Anglais | en | LTR | Inter |
| Français | fr | LTR | Inter |
| Arabe | ar | RTL | Noto Sans Arabic |

**Test URLs** :
```
English:  ?kc_locale=en
Français: ?kc_locale=fr
العربية:   ?kc_locale=ar
```

### Mode Sombre

- **Activation** : Cliquez sur le bouton 🌙 en haut à droite
- **Persistance** : Le choix est sauvegardé dans localStorage
- **Auto-détection** : Détecte `prefers-color-scheme: dark`

**Variables CSS** :
```css
[data-theme="dark"] {
    --bg-body: #1a1d2e;
    --bg-card: #252941;
    --text-primary: #e9ecef;
}
```

### Multi-Tenant Branding

Support de branding différent par client :

| Client | Couleur Primaire | Couleur Secondaire |
|--------|------------------|-------------------|
| client1 | #FF6B35 (Orange) | #004E89 (Bleu) |
| client2 | #6A4C93 (Violet) | #1982C4 (Bleu clair) |
| client3 | #00B4D8 (Cyan) | #0077B6 (Bleu foncé) |

**Utilisation** :
```
https://auth.zone4food.com/auth/realms/zone4food/account?tenant=client1
```

### Responsive Design

- **Mobile** : < 480px
- **Tablet** : 481px - 768px
- **Desktop** : > 768px

Breakpoints CSS :
```css
@media (max-width: 768px) { /* Tablet */ }
@media (max-width: 480px) { /* Mobile */ }
```

---

## 👨‍💼 Administration

### Commandes Utiles
```bash
# Voir les pods
microk8s kubectl get pods -n saas-platform

# Voir les logs Keycloak
microk8s kubectl logs -n saas-platform -l app=keycloak -f

# Redémarrer Keycloak
microk8s kubectl rollout restart deployment -l app=keycloak -n saas-platform

# Voir les événements
microk8s kubectl get events -n saas-platform --sort-by='.lastTimestamp'

# Shell dans un pod
POD_NAME=$(microk8s kubectl get pods -n saas-platform -l app=keycloak -o jsonpath='{.items[0].metadata.name}')
microk8s kubectl exec -it -n saas-platform $POD_NAME -- bash
```

### Backup de la Base de Données
```bash
# Créer un backup
microk8s kubectl exec -n saas-platform postgresql-0 -- \
  pg_dump -U keycloak keycloak > backup-$(date +%Y%m%d).sql

# Restaurer un backup
cat backup-20250124.sql | microk8s kubectl exec -i -n saas-platform postgresql-0 -- \
  psql -U keycloak keycloak
```

### Scaling
```bash
# Augmenter le nombre de réplicas Keycloak
microk8s kubectl scale deployment -n saas-platform -l app=keycloak --replicas=3

# Vérifier
microk8s kubectl get pods -n saas-platform -l app=keycloak
```

---

## 🔧 Dépannage

### Problème : Pods en CrashLoopBackOff
```bash
# Voir les logs
microk8s kubectl logs -n saas-platform <pod-name>

# Vérifier les events
microk8s kubectl describe pod -n saas-platform <pod-name>

# Causes communes:
# - Base de données non accessible
# - Mémoire insuffisante
# - Configuration incorrecte
```

### Problème : Thème non trouvé
```bash
# Vérifier que le thème est dans le pod
POD_NAME=$(microk8s kubectl get pods -n saas-platform -l app=keycloak -o jsonpath='{.items[0].metadata.name}')
microk8s kubectl exec -n saas-platform $POD_NAME -- ls -la /opt/jboss/keycloak/themes/

# Reconstruire l'image si nécessaire
docker build -t zone4food-keycloak:16.1.1-custom .
docker save zone4food-keycloak:16.1.1-custom | microk8s ctr image import -
microk8s kubectl delete pods -n saas-platform -l app=keycloak
```

### Problème : Certificat SSL invalide
```bash
# Vérifier cert-manager
microk8s kubectl get certificaterequest -n saas-platform
microk8s kubectl get certificate -n saas-platform

# Forcer le renouvellement
microk8s kubectl delete certificate keycloak-tls -n saas-platform
```

### Problème : Langue arabe affiche des "?"

**Cause** : Fichiers de traduction mal encodés

**Solution** :
```bash
# Les fichiers .properties doivent utiliser Unicode escapes
# Exemple: العربية = \u0627\u0644\u0639\u0631\u0628\u064a\u0629

# Vérifier le fichier
cat themes/zone4food/login/messages/messages_ar.properties

# Reconstruire l'image
docker build --no-cache -t zone4food-keycloak:16.1.1-custom .
```

---

## 🔒 Sécurité

### Bonnes Pratiques

1. **Changez les mots de passe par défaut**
```bash
   # Admin Keycloak
   # Base de données PostgreSQL
```

2. **Activez HTTPS obligatoire**
```yaml
   # Dans values.yaml
   ingress:
     annotations:
       nginx.ingress.kubernetes.io/ssl-redirect: "true"
       nginx.ingress.kubernetes.io/force-ssl-redirect: "true"
```

3. **Limitez l'accès réseau**
```yaml
   # NetworkPolicy pour PostgreSQL
   apiVersion: networking.k8s.io/v1
   kind: NetworkPolicy
   metadata:
     name: postgresql-policy
   spec:
     podSelector:
       matchLabels:
         app: postgresql
     ingress:
     - from:
       - podSelector:
           matchLabels:
             app: keycloak
```

4. **Activez 2FA pour les admins**
   - Realm Settings > Authentication
   - Required Actions > Configure OTP

5. **Politique de mots de passe forte**
```
   Minimum 8 caractères
   1 majuscule
   1 minuscule
   1 chiffre
   1 caractère spécial
```

### Secrets Kubernetes
```bash
# Créer un secret pour PostgreSQL
microk8s kubectl create secret generic postgresql-secret \
  --from-literal=password='STRONG_PASSWORD_HERE' \
  -n saas-platform

# Utiliser dans le deployment
env:
- name: POSTGRES_PASSWORD
  valueFrom:
    secretKeyRef:
      name: postgresql-secret
      key: password
```

---

## 🔄 Maintenance

### Mise à jour de Keycloak
```bash
# 1. Backup de la base de données
microk8s kubectl exec -n saas-platform postgresql-0 -- \
  pg_dump -U keycloak keycloak > backup-pre-upgrade.sql

# 2. Mettre à jour l'image dans values.yaml
tag: "16.1.2"  # Nouvelle version

# 3. Upgrade Helm
microk8s helm3 upgrade zone4food . -n saas-platform

# 4. Vérifier
microk8s kubectl rollout status deployment -n saas-platform -l app=keycloak
```

### Monitoring
```bash
# Installer Prometheus (optionnel)
microk8s enable prometheus

# Métriques Keycloak
https://auth.zone4food.com/auth/realms/master/metrics
```

### Logs
```bash
# Logs en temps réel
microk8s kubectl logs -n saas-platform -l app=keycloak -f --tail=100

# Recherche d'erreurs
microk8s kubectl logs -n saas-platform -l app=keycloak | grep -i error

# Exporter les logs
microk8s kubectl logs -n saas-platform -l app=keycloak > keycloak-logs.txt
```

---

## 📚 Ressources

### Documentation Officielle

- [Keycloak Documentation](https://www.keycloak.org/documentation)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [MicroK8s Documentation](https://microk8s.io/docs)

### URLs Importantes

| Service | URL |
|---------|-----|
| Admin Console | https://auth.zone4food.com/auth/admin |
| Account Console | https://auth.zone4food.com/auth/realms/zone4food/account |
| OpenID Configuration | https://auth.zone4food.com/auth/realms/zone4food/.well-known/openid-configuration |
| Health Check | https://auth.zone4food.com/auth/ |

### Codes d'erreur courants

| Code | Signification | Solution |
|------|---------------|----------|
| 404 | Realm non trouvé | Vérifier le nom du realm |
| 401 | Non authentifié | Vérifier credentials |
| 403 | Non autorisé | Vérifier les rôles/permissions |
| 500 | Erreur serveur | Consulter les logs |

---

## 📝 Changelog

### Version 1.0.0 (2024-12-24)

- ✅ Installation initiale Keycloak 16.1.1
- ✅ Thème Zone4Food avec multi-langue
- ✅ Support RTL pour l'arabe
- ✅ Mode sombre
- ✅ Multi-tenant branding
- ✅ Responsive design
- ✅ Haute disponibilité (2 réplicas)
- ✅ PostgreSQL backend
- ✅ Ingress avec SSL/TLS

---

## 👥 Support

Pour toute question ou problème :

- **Email** : tech@zone4food.com
- **Documentation** : https://docs.zone4food.com
- **Issue Tracker** : https://github.com/zone4food/keycloak

---

## 📄 Licence

Copyright © 2024 Zone4Food. Tous droits réservés.

---

**Date de dernière mise à jour** : 24 Décembre 2024  
**Version** : 1.0.0  
**Auteur** : Zone4Food Technical Team
