# Lab 06 — Variables d'environnement / Environment Variables

## Objectif / Objective

Comprendre l'injection de variables d'environnement dans les conteneurs via Docker Compose.
Understand environment variable injection into containers via Docker Compose.

## Deux méthodes / Two Methods

### 1. `env_file` — Fichier externe / External file

```yaml
services:
  app:
    env_file:
      - ../env-files/app.env
```

Fichier `env-files/app.env` :
```
APP_ENV=production
APP_DEBUG=false
APP_PORT=8087
APP_GREETING=Hello from CR380
```

### 2. `environment` — Inline dans le YAML

```yaml
services:
  app:
    environment:
      - APP_VERSION=1.0.0
      - NGINX_ENTRYPOINT_QUIET_LOGS=1
```

## Priorité des variables / Variable Priority

Du plus fort au plus faible / Strongest to weakest:

1. `environment:` dans le YAML
2. Variables du shell hôte / Host shell variables
3. `env_file`
4. `ENV` dans le Dockerfile

## Commandes / Commands

```bash
# Voir la config résolue / See resolved config
docker compose -f compose-files/app-env.yaml config

# Démarrer / Start
docker compose -f compose-files/app-env.yaml up -d

# Vérifier les variables / Check variables
docker exec cr380-app-env env

# Nettoyer / Clean up
docker compose -f compose-files/app-env.yaml down
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 06
```
