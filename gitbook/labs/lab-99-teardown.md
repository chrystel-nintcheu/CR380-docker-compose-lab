# Lab 99 — Nettoyage / Teardown

## Objectif / Objective

Supprimer tous les conteneurs, images, volumes et réseaux créés durant les labs.
Remove all containers, images, volumes, and networks created during the labs.

## Ce qui est nettoyé / What is cleaned

1. Toutes les piles Compose / All Compose stacks (`down -v`)
2. Conteneurs nommés CR380 / Named CR380 containers
3. Images personnalisées / Custom images (`dogrecognition:alpha`, `cr380-healthcheck:latest`)
4. `docker system prune -f`
5. `docker volume prune -f` (en mode validate uniquement / validate mode only)

## Exécution / Run

```bash
sudo bash run-labs.sh --validate --lab 99
```

## Nettoyage manuel / Manual Cleanup

```bash
# Arrêter tous les conteneurs cr380-*
docker ps -a --filter "name=cr380-" --format '{{.Names}}' | xargs -r docker rm -f

# Supprimer les images
docker rmi -f dogrecognition:alpha cr380-healthcheck:latest

# Nettoyage système
docker system prune -f
docker volume prune -f
```
