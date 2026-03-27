#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 02 — Premier fichier Compose / First Compose File
# =============================================================================
#
# FR: Apprendre le cycle de vie de base d'un service Docker Compose.
#     Couvre: docker compose config, up, ps, logs, down.
#     Utilise un seul service nginx (nginx-basic.yaml).
#
# EN: Learn the basic lifecycle of a Docker Compose service.
#     Covers: docker compose config, up, ps, logs, down.
#     Uses a single nginx service (nginx-basic.yaml).
#
# Depends on: 01
#
# =============================================================================

run_test() {
    section_header "02" "Premier fichier Compose / First Compose File" \
        "${GITBOOK_URL_02}"

    check_dependency "01" || { section_summary; return; }

    local COMPOSE_FILE="${COMPOSE_DIR}/nginx-basic.yaml"
    local SERVICE_NAME="web"
    local CONTAINER_NAME="${CT_COMPOSE_NGINX}"
    local PORT="${PORT_COMPOSE_NGINX}"

    # -------------------------------------------------------------------------
    # Step 1: Validate the compose file
    # FR: Valider le fichier YAML avant de déployer
    # -------------------------------------------------------------------------
    learn_pause \
        "Avant de déployer, il est bonne pratique de valider le fichier\nYAML avec 'docker compose config'.\nCela vérifie la syntaxe et affiche la configuration résolue.\n\nCommande: docker compose -f ${COMPOSE_FILE} config" \
        "Before deploying, it's good practice to validate the YAML file\nwith 'docker compose config'.\nThis checks syntax and shows the resolved configuration.\n\nCommand: docker compose -f ${COMPOSE_FILE} config"

    assert_success \
        "docker compose config validates YAML / Validation YAML" \
        "Vérifiez la syntaxe du fichier ${COMPOSE_FILE}" \
        docker compose -f "${COMPOSE_FILE}" config

    # -------------------------------------------------------------------------
    # Step 2: Start the service
    # FR: Démarrer le service en mode détaché
    # -------------------------------------------------------------------------
    learn_pause \
        "Nous allons démarrer le service en mode détaché (-d).\nCela lance le conteneur en arrière-plan.\n\nCommande: docker compose -f ${COMPOSE_FILE} up -d" \
        "We'll start the service in detached mode (-d).\nThis launches the container in the background.\n\nCommand: docker compose -f ${COMPOSE_FILE} up -d"

    assert_success \
        "docker compose up -d succeeds / Démarrage réussi" \
        "Vérifiez que Docker est en cours d'exécution et que le port ${PORT} est libre" \
        docker compose -f "${COMPOSE_FILE}" up -d

    # Wait for container to be ready
    wait_for_container "${CONTAINER_NAME}" "${TIMEOUT_CONTAINER_READY}"

    # -------------------------------------------------------------------------
    # Step 3: Check running services
    # FR: Vérifier les services en cours d'exécution
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose ps' montre l'état des services du fichier Compose.\nC'est l'équivalent de 'docker ps' mais filtré par projet.\n\nCommande: docker compose -f ${COMPOSE_FILE} ps" \
        "'docker compose ps' shows the state of services in the Compose file.\nIt's equivalent to 'docker ps' but filtered by project.\n\nCommand: docker compose -f ${COMPOSE_FILE} ps"

    assert_compose_service_running "${COMPOSE_FILE}" "${SERVICE_NAME}"

    assert_container_running "${CONTAINER_NAME}"

    # -------------------------------------------------------------------------
    # Step 4: View logs
    # FR: Consulter les journaux du service
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose logs' affiche les journaux de tous les services.\nAvec le nom du service, on filtre un seul service.\n\nCommande: docker compose -f ${COMPOSE_FILE} logs ${SERVICE_NAME}" \
        "'docker compose logs' shows logs for all services.\nWith the service name, we filter to a single service.\n\nCommand: docker compose -f ${COMPOSE_FILE} logs ${SERVICE_NAME}"

    assert_success \
        "docker compose logs produces output / Journaux disponibles" \
        "Le service devrait produire des logs même en mode idle" \
        docker compose -f "${COMPOSE_FILE}" logs "${SERVICE_NAME}"

    # -------------------------------------------------------------------------
    # Step 5: Test HTTP response
    # FR: Tester la réponse HTTP
    # -------------------------------------------------------------------------
    learn_pause \
        "Nginx écoute sur le port ${PORT} de l'hôte (mappé au port 80 du conteneur).\nNous allons vérifier qu'il répond avec un code HTTP 200.\n\nCommande: curl -s -o /dev/null -w '%{http_code}' http://localhost:${PORT}" \
        "Nginx listens on host port ${PORT} (mapped to container port 80).\nWe'll verify it responds with HTTP 200.\n\nCommand: curl -s -o /dev/null -w '%{http_code}' http://localhost:${PORT}"

    assert_http_reachable "http://localhost:${PORT}" 200

    # -------------------------------------------------------------------------
    # Step 6: Stop and remove
    # FR: Arrêter et supprimer les conteneurs
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose down' arrête et supprime les conteneurs,\nles réseaux créés par 'up', mais conserve les volumes\n(sauf avec --volumes).\n\nCommande: docker compose -f ${COMPOSE_FILE} down" \
        "'docker compose down' stops and removes containers,\nnetworks created by 'up', but keeps volumes\n(unless --volumes is used).\n\nCommand: docker compose -f ${COMPOSE_FILE} down"

    assert_success \
        "docker compose down succeeds / Arrêt réussi" \
        "Vérifiez qu'aucun processus ne bloque les conteneurs" \
        docker compose -f "${COMPOSE_FILE}" down

    # Verify container is gone
    assert_container_not_exists "${CONTAINER_NAME}"

    section_summary
}
