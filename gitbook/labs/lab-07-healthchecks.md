# Lab 07 — Healthchecks & depends\_on

## Objectif / Objective

Comprendre les healthchecks Docker et le démarrage ordonné avec `depends_on`.
Understand Docker healthchecks and ordered startup with `depends_on`.

## Healthcheck — Paramètres / Parameters

```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost/"]
  interval: 10s      # Fréquence du test / Test frequency
  timeout: 3s        # Durée max / Max duration
  start_period: 5s   # Délai initial / Initial delay
  retries: 3         # Échecs avant unhealthy / Failures before unhealthy
```

## États / States

```
Container start → starting → healthy   (tests pass)
                           → unhealthy (retries exceeded)
```

## depends_on avec condition / with condition

```yaml
services:
  frontend:
    depends_on:
      backend:
        condition: service_healthy   # Attend que backend soit healthy
```

Sans `condition`, `depends_on` attend seulement le **démarrage** du conteneur, pas qu'il soit **prêt**.
Without `condition`, `depends_on` only waits for container **start**, not for it to be **ready**.

## Fichier Compose / Compose File

```yaml
# compose-files/app-healthcheck.yaml
name: app-healthcheck

services:
  backend:
    build:
      context: ../dockerfiles
      dockerfile: dockerfile-healthcheck
    image: cr380-healthcheck:latest
    container_name: cr380-backend
    ports:
      - "8088:80"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost/"]
      interval: 10s
      timeout: 3s
      start_period: 5s
      retries: 3

  frontend:
    image: nginx:latest
    container_name: cr380-frontend
    ports:
      - "8089:80"
    depends_on:
      backend:
        condition: service_healthy
```

## Commandes / Commands

```bash
docker compose -f compose-files/app-healthcheck.yaml build
docker compose -f compose-files/app-healthcheck.yaml up -d
docker compose -f compose-files/app-healthcheck.yaml ps
docker inspect --format='{{.State.Health.Status}}' cr380-backend
docker compose -f compose-files/app-healthcheck.yaml down
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 07
```
