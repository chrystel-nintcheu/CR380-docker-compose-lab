# Lab 02 — Premier fichier Compose / First Compose File

## Objectif / Objective

Apprendre le cycle de vie de base d'un service Docker Compose avec un seul service nginx.
Learn the basic Docker Compose service lifecycle with a single nginx service.

## Fichier Compose / Compose File

> **`name:`** définit le nom du projet Compose. Sans cette clé, Docker Compose utilise le nom du dossier parent, ce qui peut causer des conflits entre les labs.
> **`name:`** sets the Compose project name. Without it, Docker Compose uses the parent folder name, which can cause conflicts between labs.

```yaml
# compose-files/nginx-basic.yaml
name: nginx-basic

services:
  web:
    image: nginx:latest
    ports:
      - "8080:80"
    container_name: cr380-nginx-basic
```

## Cycle de vie / Lifecycle

```bash
# 1. Valider / Validate
docker compose -f compose-files/nginx-basic.yaml config

# 2. Démarrer / Start
docker compose -f compose-files/nginx-basic.yaml up -d

# 3. État / Status
docker compose -f compose-files/nginx-basic.yaml ps

# 4. Journaux / Logs
docker compose -f compose-files/nginx-basic.yaml logs web

# 5. Tester / Test
curl http://localhost:8080

# 6. Arrêter / Stop
docker compose -f compose-files/nginx-basic.yaml down
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 02
```
