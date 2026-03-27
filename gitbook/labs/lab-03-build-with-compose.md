# Lab 03 — Build avec Compose / Build with Compose

## Objectif / Objective

Construire une image Docker via un Dockerfile multi-étapes et Docker Compose.
Build a Docker image via a multi-stage Dockerfile and Docker Compose.

## Architecture multi-étapes / Multi-stage Architecture

```
Stage 1 (tmpBuilder)          Stage 2 (Final)
┌─────────────────────┐      ┌─────────────────────┐
│ debian:latest       │      │ nginx:latest        │
│ + git               │──►   │ + code source       │
│ + clone du code     │ COPY │ (léger / lightweight)│
└─────────────────────┘      └─────────────────────┘
```

## Dockerfile

```dockerfile
# dockerfiles/dockerfile-app.dogrecognition
FROM debian:latest AS tmpBuilder
ENV CODE_SRC=https://github.com/chrystel-nintcheu/dog-breed-recognition.git
RUN apt-get update && apt-get -y install git
WORKDIR /src
RUN git clone ${CODE_SRC} .

FROM nginx:latest
RUN apt-get update && apt-get -y install --no-install-recommends tree vim \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /usr/share/nginx/html
COPY --from=tmpBuilder /src /usr/share/nginx/html
EXPOSE 80
```

## Fichier Compose / Compose File

```yaml
# compose-files/iac.app.dogrecognition.yaml
name: dogrecognition

services:
  mlapp:
    build:
      context: ../dockerfiles
      dockerfile: dockerfile-app.dogrecognition
    image: dogrecognition:alpha
    ports:
      - "8090:80"
    volumes:
      - logs:/var/log/nginx
    container_name: cr380-dogrecognition

volumes:
  logs: {}
```

## Commandes / Commands

```bash
docker compose -f compose-files/iac.app.dogrecognition.yaml config
docker compose -f compose-files/iac.app.dogrecognition.yaml build
docker compose -f compose-files/iac.app.dogrecognition.yaml up -d
curl http://localhost:8090
docker compose -f compose-files/iac.app.dogrecognition.yaml down -v
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 03
```
