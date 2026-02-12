# Infrastructure de surveillance avec Prometheus et Grafana

Ce projet met en place une infrastructure complète de surveillance avec les composants suivants :
- **Prometheus** : Système de surveillance et d'alerte
- **Grafana** : Plateforme de visualisation et de monitoring
- **Node Exporter** : Exportateur de métriques système

## Prérequis

- Docker et Docker Compose installés sur votre machine
- Accès à un terminal
- Ports 9090 (Prometheus) et 3000 (Grafana) disponibles

## Architecture

```
Prometheus (port 9090) ──┬─> Stockage des métriques
                        └─> Source de données pour Grafana

Grafana (port 3000) ─────> Visualisation des tableaux de bord

Node Exporter ──────────> Collecte des métriques système
```

## Configuration

### Fichiers de configuration

- `docker-compose.yml` : Définit les services et leur configuration
- `prometheus/` : Contient la configuration de Prometheus
- `grafana/` : Contient la configuration de Grafana
- `node_exporter/` : Configuration de Node Exporter

### Identifiants par défaut

- **Grafana** :
  - Utilisateur : `admin`
  - Mot de passe : `admin`

## Installation et démarrage

1. Clonez ce dépôt
2. Lancez les conteneurs avec la commande suivante :
   ```bash
   docker-compose up -d
   ```

## Accès aux services

- **Prometheus** : http://localhost:9090
- **Grafana** : http://localhost:3000

## Fonctionnalités

- Surveillance des métriques système via Node Exporter
- Tableaux de bord prédéfinis dans Grafana
- Persistance des données entre les redémarrages
- Redémarrage automatique des conteneurs en cas d'échec

## Arrêt des services

Pour arrêter tous les services :
```bash
docker-compose down
```

## Personnalisation

### Prometheus
Modifiez le fichier `prometheus/prometheus.yml` pour ajouter de nouvelles cibles de surveillance.

### Grafana
Connectez-vous à l'interface Grafana et importez de nouveaux tableaux de bord ou créez les vôtres.

## Sécurité

⚠️ **Important** : Ce projet utilise des identifiants par défaut. Pour un environnement de production :
- Modifiez les variables d'environnement dans le fichier `docker-compose.yml`
- Mettez en place un reverse proxy avec authentification
- Limitez l'accès aux ports exposés

## Dépannage

- Vérifiez les logs des conteneurs :
  ```bash
  docker-compose logs [nom_du_service]
  ```
- Vérifiez que les ports nécessaires sont disponibles
- Assurez-vous que les volumes ont les bonnes permissions

## Licence

Ce projet est sous licence MIT.
# prometheus_graphana
