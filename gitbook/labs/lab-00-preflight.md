# Lab 00 — Preflight / Vérification de l'environnement

## Objectif / Objective

Vérifier que l'environnement est prêt pour les labs Docker Compose.
Verify the environment is ready for Docker Compose labs.

## Ce qui est vérifié / What is checked

| Check | Description |
|-------|------------|
| OS | Ubuntu détecté / Ubuntu detected |
| sudo | Accès sudo disponible / Sudo access available |
| Internet | Connectivité vers hub.docker.com |
| Disque / Disk | ≥ 10 Go disponibles / ≥ 10 GB available |
| Docker | Docker Engine installé et fonctionnel |
| Compose | Plugin `docker compose` disponible |
| Outils / Tools | `curl`, `jq`, `git` installés |

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 00
```
