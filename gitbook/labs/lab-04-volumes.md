# Lab 04 — Volumes avec Compose / Volumes with Compose

## Objectif / Objective

Comprendre la persistance des données avec les volumes Docker dans un contexte Compose.
Understand data persistence with Docker volumes in a Compose context.

## Concepts clés / Key Concepts

| Concept | Description FR | Description EN |
|---------|---------------|----------------|
| Volume nommé | Persiste au-delà du conteneur | Persists beyond the container |
| `down` | Supprime conteneurs, garde volumes | Removes containers, keeps volumes |
| `down -v` | Supprime conteneurs ET volumes | Removes containers AND volumes |

## Fichier Compose / Compose File

```yaml
# compose-files/nginx-volumes.yaml
name: nginx-volumes

services:
  web:
    image: nginx:latest
    ports:
      - "8081:80"
    volumes:
      - webdata:/usr/share/nginx/html
    container_name: cr380-nginx-volumes

volumes:
  webdata: {}
```

## Démonstration / Demonstration

```bash
# 1. Démarrer / Start
docker compose -f compose-files/nginx-volumes.yaml up -d

# 2. Écrire des données / Write data
docker exec cr380-nginx-volumes bash -c \
  'echo "<h1>CR380 Volume Test</h1>" > /usr/share/nginx/html/test.html'

# 3. Vérifier / Verify
curl http://localhost:8081/test.html

# 4. Arrêter (garder volumes) / Stop (keep volumes)
docker compose -f compose-files/nginx-volumes.yaml down

# 5. Redémarrer / Restart
docker compose -f compose-files/nginx-volumes.yaml up -d

# 6. Données persistantes! / Data persists!
curl http://localhost:8081/test.html

# 7. Nettoyer tout / Clean up everything
docker compose -f compose-files/nginx-volumes.yaml down -v
```

## Exécution / Run

```bash
sudo bash run-labs.sh --learn --lab 04
```
