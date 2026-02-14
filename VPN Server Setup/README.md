# 🚀 Projet VPN Server Setup

Infrastructure complète de serveur VPN OpenVPN avec monitoring, DNS filtrant et ad-blocking. Ce projet déploie une solution de VPN sécurisée avec surveillance intégrée utilisant Prometheus et Grafana.

![Architecture](stucture_image.png)

## 📋 Table des matières

- [Vue d'ensemble](#vue-densemble)
- [Architecture](#architecture)
- [Prérequis](#prérequis)
- [Installation](#installation)
- [Configuration](#configuration)
- [Gestion des clients VPN](#gestion-des-clients-vpn)
- [Monitoring](#monitoring)
- [Services inclus](#services-inclus)
- [Sécurité](#sécurité)
- [Dépannage](#dépannage)

## 🎯 Vue d'ensemble

Ce projet fournit une infrastructure VPN complète avec :

- **Serveur OpenVPN** : Connexions VPN sécurisées avec chiffrement AES-128-GCM
- **Pi-hole** : Serveur DNS avec ad-blocking intégré
- **Monitoring complet** : Surveillance via Prometheus et Grafana
- **OpenVPN Exporter** : Métriques spécifiques pour les connexions VPN
- **Node Exporter** : Métriques système de l'hôte

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Réseau VPN (10.10.0.0/24)                │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │   VPN        │  │   Pi-hole    │  │   Test       │         │
│  │   Server     │  │   (DNS)      │  │   Server     │         │
│  │  10.10.0.10  │  │  10.10.0.22  │  │  10.10.0.100 │         │
│  │   :1194/udp  │  │              │  │    :80       │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Monitoring Network                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ Prometheus   │  │   Grafana    │  │   OpenVPN    │         │
│  │   :9090      │  │   :3000      │  │   Exporter   │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## 📦 Prérequis

- Docker Engine 20.10+
- Docker Compose 2.0+
- Ports disponibles : 1194/udp, 3000, 9090, 8080
- Au moins 2 Go de RAM disponibles
- Système Linux (testé sur Ubuntu 24.04)

## 🚀 Installation

### 1. Cloner le projet

```bash
cd "VPN Server Setup"
```

### 2. Créer le volume pour les logs

```bash
docker volume create shared-openvpn-logs
```

### 3. Démarrer l'infrastructure VPN

```bash
docker-compose up -d
```

### 4. Vérifier le statut des conteneurs

```bash
docker-compose ps
```

### 5. Démarrer le monitoring (optionnel)

```bash
cd monitoring
docker-compose up -d
cd ..
```

## ⚙️ Configuration

### Variables d'environnement VPN

Le serveur VPN est configuré avec les paramètres suivants (modifiables dans `setup-server.sh`) :

```bash
SERVER_NAME="vpnserver"
KEY_NAME="serverVPN"
COUNTRY="FR"
PROVINCE="IDF"
CITY="Paris"
ORG="LabDocker"
EMAIL="admin@lab.local"
OU="IT"
```

### Configuration Pi-hole

Modifier les variables dans `docker-compose.yml` :

```yaml
environment:
  TZ: "Europe/Berlin"              # Fuseau horaire
  FTLCONF_webserver_api_password: "password"  # À CHANGER
  FTLCONF_dns_listeningMode: "all"
  FTLCONF_dns_upstreams: "1.1.1.1;8.8.8.8"
```

### Configuration Monitoring

**Grafana** (monitoring/docker-compose.yml) :
```yaml
environment:
  - GF_SECURITY_ADMIN_USER: admin
  - GF_SECURITY_ADMIN_PASSWORD: admin  # À CHANGER EN PROD
```

## 👥 Gestion des clients VPN

### Créer un nouveau client

```bash
./create-client.sh <nom_du_client> [ip_serveur]
```

**Exemples :**

```bash
# Créer un client nommé "alice"
./create-client.sh alice

# Créer un client avec IP spécifique du serveur
./create-client.sh bobo 192.168.1.100
```

Le script va :
1. Générer les certificats client via EasyRSA
2. Créer le fichier `.ovpn` dans le dossier `shared/`
3. Afficher les instructions pour tester la connexion

### Tester la connexion (depuis le client Docker)

```bash
docker exec openvpn-client openvpn --config /shared/<client>.ovpn
```

### Fichiers clients générés

Les fichiers de configuration des clients sont stockés dans `shared/` :
- [`shared/alice.ovpn`](shared/alice.ovpn)
- [`shared/bobo.ovpn`](shared/bobo.ovpn)

## 📊 Monitoring

### Accès aux services de monitoring

| Service | URL | Identifiants |
|---------|-----|--------------|
| **Prometheus** | http://localhost:9090 | - |
| **Grafana** | http://localhost:3000 | admin/admin |
| **OpenVPN Exporter** | http://localhost:9176/metrics | - |

### Métriques collectées

**Node Exporter** :
- CPU, Mémoire, Disque, Réseau
- Charges système
- Informations matérielles

**OpenVPN Exporter** :
- Nombre de clients connectés
- Octets reçus/émis par client
- Temps de connexion des clients

### Dashboards Grafana

![Grafana OpenVPN](grafana_openvpn.png)
![Prometheus Node Exporter](prometheus_node_exporter.png)

Un dashboard pré-configuré est disponible dans [`monitoring/grafana/dashboards/dashboard.json`](monitoring/grafana/dashboards/dashboard.json)

### Lancer le monitoring

```bash
cd monitoring
docker-compose up -d
```

### Arrêter le monitoring

```bash
cd monitoring
docker-compose down
```

## 🧩 Services inclus

### VPN Server
- **Image** : Custom Ubuntu 24.04 avec OpenVPN
- **Port** : 1194/udp
- **IP** : 10.10.0.10
- **Chiffrement** : AES-128-GCM, SHA256
- **Rôle** : Serveur VPN principal

### VPN Client (test)
- **Image** : Custom Ubuntu 24.04 avec OpenVPN
- **IP** : 10.10.0.20
- **Rôle** : Client de test interne

### Pi-hole
- **Image** : pihole/pihole:latest
- **IP** : 10.10.0.22
- **Rôle** : DNS + Ad-blocking
- **Interface** : http://localhost:8080/admin (après configuration)

### Test Server
- **Image** : nginx:alpine
- **IP** : 10.10.0.100
- **Port** : 8080:80
- **Rôle** : Serveur HTTP de test

### Prometheus
- **Image** : quay.io/prometheus/prometheus:latest
- **Port** : 9090
- **Rôle** : Collecte et stockage des métriques

### Grafana
- **Image** : grafana/grafana:latest
- **Port** : 3000
- **Rôle** : Visualisation des métriques

### OpenVPN Exporter
- **Image** : ghcr.io/b4dcats/openvpn_exporter:latest
- **Port** : 9176
- **Rôle** : Exportateur de métriques OpenVPN

### Node Exporter
- **Image** : quay.io/prometheus/node-exporter:latest
- **Mode** : host
- **Rôle** : Métriques système

## 🔒 Sécurité

⚠️ **Important** : Pour un environnement de production :

### À modifier impérativement

1. **Mots de passe par défaut** :
   - Grafana : `admin/admin` → modifier dans [`monitoring/docker-compose.yml`](monitoring/docker-compose.yml)
   - Pi-hole : `password` → modifier dans [`docker-compose.yml`](docker-compose.yml)

2. **Certificats** : Le script `setup-server.sh` utilise des paramètres de démonstration. Personnalisez-les pour la production.

3. **Ports exposés** :
   - Limiter l'accès aux ports 3000, 9090, 8080 avec un firewall
   - Utiliser un reverse proxy (nginx/traefik) pour HTTPS

4. **Réseau VPN** :
   - Modifier le subnet par défaut (10.10.0.0/24)
   - Utiliser des clés avec mot de passe pour les clients

### Bonnes pratiques

```bash
# Lister les clients connectés
docker exec openvpn-server cat /etc/openvpn/status.log

# Révoquer un client (via EasyRSA)
docker exec openvpn-server bash -c "cd /root/openvpn-ca && ./easyrsa revoke <client> && ./easyrsa gen-crl"
```

## 🔧 Dépannage

### Logs des conteneurs

```bash
# Logs du serveur VPN
docker logs openvpn-server

# Logs Pi-hole
docker logs pihole

# Logs monitoring
cd monitoring && docker-compose logs [service]
```

### Problèmes courants

**Le serveur VPN ne démarre pas :**
```bash
docker-compose logs vpn-server
# Vérifier que le volume shared-openvpn-logs existe
docker volume ls
```

**Un client ne peut pas se connecter :**
```bash
# Vérifier le statut du serveur
docker exec openvpn-server cat /etc/openvpn/status.log

# Tester la configuration depuis le conteneur client
docker exec openvpn-client openvpn --config /shared/<client>.ovpn
```

**Prometheus ne scrape pas les métriques :**
```bash
# Vérifier la configuration
cd monitoring
docker exec prometheus cat /etc/prometheus/prometheus.yml

# Tester l'accès à l'exporter
curl http://localhost:9176/metrics
```

### Recréer l'infrastructure from scratch

```bash
# Arrêter et détruire les conteneurs
docker-compose down -v
cd monitoring && docker-compose down -v

# Recréer le volume
docker volume create shared-openvpn-logs

# Redémarrer
docker-compose up -d
cd monitoring && docker-compose up -d
```

## 📁 Structure du projet

```
VPN Server Setup/
├── docker-compose.yml           # Infrastructure principale
├── Dockerfile                   # Image OpenVPN personnalisée
├── setup-server.sh             # Configuration du serveur VPN
├── create-client.sh            # Création de clients VPN
├── server.conf                 # Configuration OpenVPN
├── shared/                     # Fichiers .ovpn des clients
│   ├── alice.ovpn
│   └── bobo.ovpn
├── pihole/                     # Données persistantes Pi-hole
├── monitoring/                 # Infrastructure de monitoring
│   ├── docker-compose.yml
│   ├── prometheus/
│   │   └── prometheus.yml
│   ├── grafana/
│   │   ├── dashboards/
│   │   └── provisioning/
│   └── node_exporter/
└── README.md                   # Ce fichier
```

## 📝 Licence

Ce projet est fourni à des fins éducatives et de développement.

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à ouvrir une issue ou un pull request.

---

**Auteur** : Projet DevOps Roadmap
**Date de création** : 2025
**Version** : 1.0.0
This project is part of [roadmap.sh](https://roadmap.sh/projects/vpn-server-setup) DevOps projects.