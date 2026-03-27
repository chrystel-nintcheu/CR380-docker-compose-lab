# Lab 01 — Installation de Docker Compose

## Objectif / Objective

Installer et vérifier le plugin Docker Compose v2.
Install and verify the Docker Compose v2 plugin.

## Concepts clés / Key Concepts

### Docker Compose v1 vs v2

| | v1 | v2 |
|---|---|---|
| Commande | `docker-compose` (tiret) | `docker compose` (espace) |
| Installation | Binaire séparé | Plugin Docker |
| Package | `docker-compose` | `docker-compose-plugin` |

## Commandes / Commands

```bash
# Vérifier la version / Check version
docker compose version

# Installer si manquant / Install if missing
sudo apt-get update
sudo apt-get install -y docker-compose-plugin
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 01
```
