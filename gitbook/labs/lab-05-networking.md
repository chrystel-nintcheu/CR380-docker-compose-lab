# Lab 05 — Mise en réseau / Networking

## Objectif / Objective

Déployer une pile multi-services sur un réseau bridge personnalisé et comprendre la résolution DNS Docker.
Deploy a multi-service stack on a custom bridge network and understand Docker DNS resolution.

## Architecture

```
┌─────────────────────────────────────────────┐
│               drupalnet (bridge)            │
│                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │ drupal   │  │ mariadb  │  │ adminer  │  │
│  │ :8085    │  │ :3306    │  │ :8086    │  │
│  └──────────┘  └──────────┘  └──────────┘  │
│                                             │
│  DNS: drupal ↔ mariadb ↔ adminer           │
└─────────────────────────────────────────────┘
```

## Fichier Compose / Compose File

```yaml
# compose-files/drupal.yaml
name: drupal

volumes:
  mariadb_data:
    driver: local
  drupal_data:
    driver: local

networks:
  drupalnet:
    driver: bridge

services:
  drupal:
    image: drupal:latest
    container_name: cr380-drupal
    ports:
      - "8085:80"
    volumes:
      - drupal_data:/var/www/html
    networks:
      - drupalnet

  mariadb:
    image: mariadb:latest
    container_name: cr380-mariadb
    ports:
      - "3306:3306"
    environment:
      MYSQL_ROOT_PASSWORD: cr380secret
      MYSQL_DATABASE: drupal
    volumes:
      - mariadb_data:/var/lib/mysql
    networks:
      - drupalnet

  adminer:
    image: adminer:latest
    container_name: cr380-adminer
    ports:
      - "8086:8080"
    networks:
      - drupalnet
```

## Concepts clés / Key Concepts

- **Réseau bridge personnalisé** : isolation + DNS automatique
- **Custom bridge network**: isolation + automatic DNS
- **Résolution DNS** : les conteneurs se résolvent par nom de service
- **DNS resolution**: containers resolve each other by service name
- **`docker network inspect`** : voir les conteneurs connectés et leurs IP

## Commandes / Commands

```bash
docker compose -f compose-files/drupal.yaml up -d
docker compose -f compose-files/drupal.yaml ps
docker exec cr380-drupal ping -c 2 mariadb
docker network inspect drupal_drupalnet
docker compose -f compose-files/drupal.yaml down -v
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 05
```
