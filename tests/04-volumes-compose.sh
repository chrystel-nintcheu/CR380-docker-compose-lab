#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 04 — Volumes avec Compose / Volumes with Compose
# =============================================================================
#
# FR: Comprendre la persistance des données avec les volumes Docker
#     dans un contexte Compose. Couvre: volumes nommés, écriture de
#     données, arrêt/redémarrage, vérification de persistance,
#     suppression de volumes.
#
# EN: Understand data persistence with Docker volumes in a Compose
#     context. Covers: named volumes, writing data, stop/restart,
#     persistence verification, volume removal.
#
# Depends on: 02
#
# =============================================================================

run_test() {
    section_header "04" "Volumes avec Compose / Volumes with Compose" \
        "${GITBOOK_URL_04}"

    check_dependency "02" || { section_summary; return; }

    local COMPOSE_FILE="${COMPOSE_DIR}/nginx-volumes.yaml"
    local SERVICE_NAME="web"
    local CONTAINER_NAME="${CT_COMPOSE_VOLUMES}"
    local PORT="${PORT_COMPOSE_VOLUMES}"
    local VOLUME_NAME
    # Compose prefixes volume names with project name
    local PROJECT_NAME
    PROJECT_NAME=$(basename "${COMPOSE_FILE}" .yaml)
    VOLUME_NAME="${PROJECT_NAME}_webdata"

    # -------------------------------------------------------------------------
    # Step 1: Start the service with a named volume
    # FR: Démarrer le service avec un volume nommé
    # -------------------------------------------------------------------------
    learn_pause \
        "Le fichier compose définit un volume nommé 'webdata' monté\ndans /usr/share/nginx/html.\n\nLes volumes nommés persistent au-delà du cycle de vie\ndes conteneurs. Les données survivent à un 'docker compose down'.\n\nCommande: docker compose -f ${COMPOSE_FILE} up -d" \
        "The compose file defines a named volume 'webdata' mounted\nat /usr/share/nginx/html.\n\nNamed volumes persist beyond the container lifecycle.\nData survives a 'docker compose down'.\n\nCommand: docker compose -f ${COMPOSE_FILE} up -d"

    assert_success \
        "docker compose up -d with volume / Démarrage avec volume" \
        "Vérifiez que le port ${PORT} est libre" \
        docker compose -f "${COMPOSE_FILE}" up -d

    wait_for_container "${CONTAINER_NAME}" "${TIMEOUT_CONTAINER_READY}"
    assert_container_running "${CONTAINER_NAME}"

    # -------------------------------------------------------------------------
    # Step 2: Verify the volume exists
    # FR: Vérifier que le volume a été créé
    # -------------------------------------------------------------------------
    learn_pause \
        "Docker Compose crée les volumes nommés automatiquement.\nLe nom complet est préfixé par le nom du projet.\n\nCommande: docker volume ls" \
        "Docker Compose creates named volumes automatically.\nThe full name is prefixed with the project name.\n\nCommand: docker volume ls"

    assert_volume_exists "${VOLUME_NAME}"

    # -------------------------------------------------------------------------
    # Step 3: Write custom data
    # FR: Écrire des données dans le volume
    # -------------------------------------------------------------------------
    learn_pause \
        "Nous allons écrire une page HTML personnalisée dans le volume\nen utilisant 'docker exec'.\n\nCommande: docker exec ${CONTAINER_NAME} bash -c 'echo ... > /usr/share/nginx/html/test.html'" \
        "We'll write a custom HTML page into the volume\nusing 'docker exec'.\n\nCommand: docker exec ${CONTAINER_NAME} bash -c 'echo ... > /usr/share/nginx/html/test.html'"

    assert_success \
        "Write test.html into volume / Écriture dans le volume" \
        "Le conteneur devrait être en cours d'exécution" \
        docker exec "${CONTAINER_NAME}" bash -c \
            'echo "<h1>CR380 Volume Test</h1>" > /usr/share/nginx/html/test.html'

    # Verify data is accessible via HTTP
    assert_http_reachable "http://localhost:${PORT}/test.html" 200

    assert_output_contains \
        "test.html contains our content / Contenu vérifié" \
        "CR380 Volume Test" \
        "La page test.html devrait contenir 'CR380 Volume Test'" \
        curl -s "http://localhost:${PORT}/test.html"

    # -------------------------------------------------------------------------
    # Step 4: Stop without removing volumes
    # FR: Arrêter sans supprimer les volumes
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose down' (sans -v) supprime les conteneurs\nmais CONSERVE les volumes nommés.\nLes données persistent.\n\nCommande: docker compose -f ${COMPOSE_FILE} down" \
        "'docker compose down' (without -v) removes containers\nbut KEEPS named volumes.\nData persists.\n\nCommand: docker compose -f ${COMPOSE_FILE} down"

    assert_success \
        "docker compose down (keep volumes) / Arrêt (volumes conservés)" \
        "Essayez manuellement: docker compose -f ${COMPOSE_FILE} down" \
        docker compose -f "${COMPOSE_FILE}" down

    assert_container_not_exists "${CONTAINER_NAME}"

    # Verify volume still exists
    assert_volume_exists "${VOLUME_NAME}"

    # -------------------------------------------------------------------------
    # Step 5: Restart and verify persistence
    # FR: Redémarrer et vérifier la persistance
    # -------------------------------------------------------------------------
    learn_pause \
        "Nous allons redémarrer le service. Le volume 'webdata' sera\nréattaché et notre page test.html devrait toujours être là.\n\nC'est la preuve que les volumes nommés persistent.\n\nCommande: docker compose -f ${COMPOSE_FILE} up -d" \
        "We'll restart the service. The 'webdata' volume will be\nreattached and our test.html page should still be there.\n\nThis proves named volumes persist.\n\nCommand: docker compose -f ${COMPOSE_FILE} up -d"

    assert_success \
        "docker compose up -d (restart) / Redémarrage" \
        "Le service devrait redémarrer sans problème" \
        docker compose -f "${COMPOSE_FILE}" up -d

    wait_for_container "${CONTAINER_NAME}" "${TIMEOUT_CONTAINER_READY}"

    # Give nginx a moment to start serving
    local _retries=0
    while (( _retries < 10 )); do
        if curl -s --max-time 2 "http://localhost:${PORT}/" &>/dev/null; then
            break
        fi
        sleep 1
        (( _retries++ )) || true
    done

    assert_output_contains \
        "Data persists after restart / Données persistantes" \
        "CR380 Volume Test" \
        "Le volume devrait conserver les données entre les redémarrages" \
        curl -s "http://localhost:${PORT}/test.html"

    # -------------------------------------------------------------------------
    # Step 6: Clean up with volume removal
    # FR: Nettoyer en supprimant les volumes
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose down -v' supprime les conteneurs ET les volumes.\nAttention: les données sont perdues définitivement!\n\nCommande: docker compose -f ${COMPOSE_FILE} down -v" \
        "'docker compose down -v' removes containers AND volumes.\nWarning: data is permanently lost!\n\nCommand: docker compose -f ${COMPOSE_FILE} down -v"

    cleanup_compose_stack "${COMPOSE_FILE}"

    assert_container_not_exists "${CONTAINER_NAME}"
    assert_volume_not_exists "${VOLUME_NAME}"

    section_summary
}
