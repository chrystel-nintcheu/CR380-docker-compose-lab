#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 07 — Healthchecks et depends_on / Healthchecks & depends_on
# =============================================================================
#
# FR: Comprendre les healthchecks Docker et le démarrage ordonné
#     avec depends_on + condition: service_healthy.
#     Couvre: HEALTHCHECK dans Dockerfile, healthcheck dans compose,
#     depends_on avec condition, docker compose ps (état healthy).
#
# EN: Understand Docker healthchecks and ordered startup with
#     depends_on + condition: service_healthy.
#     Covers: HEALTHCHECK in Dockerfile, healthcheck in compose,
#     depends_on with condition, docker compose ps (healthy state).
#
# Depends on: 02
#
# =============================================================================

run_test() {
    section_header "07" "Healthchecks et depends_on / Healthchecks & depends_on" \
        "${GITBOOK_URL_07}"

    check_dependency "02" || { section_summary; return; }

    local COMPOSE_FILE="${COMPOSE_DIR}/app-healthcheck.yaml"
    local CT_BACKEND="${CT_COMPOSE_BACKEND}"
    local CT_FRONTEND="${CT_COMPOSE_FRONTEND}"
    local PORT_BACKEND="${PORT_COMPOSE_BACKEND}"
    local PORT_FRONTEND="${PORT_COMPOSE_FRONTEND}"
    local IMAGE_HEALTHCHECK="${IMG_HEALTHCHECK}"

    # -------------------------------------------------------------------------
    # Step 1: Explain healthchecks
    # FR: Expliquer les healthchecks
    # -------------------------------------------------------------------------
    learn_pause \
        "Un HEALTHCHECK permet à Docker de vérifier périodiquement\nsi un conteneur fonctionne correctement.\n\nParamètres:\n  --interval   : fréquence du test (10s)\n  --timeout    : durée max du test (3s)\n  --start-period: délai avant le premier test (5s)\n  --retries    : nb d'échecs avant 'unhealthy' (3)\n\nÉtats: starting → healthy | unhealthy" \
        "A HEALTHCHECK lets Docker periodically verify\nif a container is working correctly.\n\nParameters:\n  --interval   : test frequency (10s)\n  --timeout    : max test duration (3s)\n  --start-period: delay before first test (5s)\n  --retries    : failures before 'unhealthy' (3)\n\nStates: starting → healthy | unhealthy"

    # -------------------------------------------------------------------------
    # Step 2: Validate compose file
    # FR: Valider le fichier compose
    # -------------------------------------------------------------------------
    assert_success \
        "docker compose config validates YAML / Validation YAML" \
        "Vérifiez la syntaxe du fichier ${COMPOSE_FILE}" \
        docker compose -f "${COMPOSE_FILE}" config

    # -------------------------------------------------------------------------
    # Step 3: Build the healthcheck image
    # FR: Construire l'image avec healthcheck
    # -------------------------------------------------------------------------
    learn_pause \
        "Le Dockerfile installe curl et configure un HEALTHCHECK.\nL'image est construite via 'docker compose build'.\n\nCommande: docker compose -f ${COMPOSE_FILE} build" \
        "The Dockerfile installs curl and configures a HEALTHCHECK.\nThe image is built via 'docker compose build'.\n\nCommand: docker compose -f ${COMPOSE_FILE} build"

    run_cmd "docker compose build" "${TIMEOUT_BUILD}" \
        docker compose -f "${COMPOSE_FILE}" build || true

    if (( CMD_EXIT_CODE == 0 )); then
        pass "Build healthcheck image / Construction image healthcheck"
    else
        fail "Build healthcheck image failed" \
             "exit code 0" "exit code ${CMD_EXIT_CODE}" \
             "Vérifiez le Dockerfile et votre connexion Internet"
    fi

    assert_image_exists "${IMAGE_HEALTHCHECK}"

    # -------------------------------------------------------------------------
    # Step 4: Deploy and observe ordered startup
    # FR: Déployer et observer le démarrage ordonné
    # -------------------------------------------------------------------------
    learn_pause \
        "'depends_on' avec 'condition: service_healthy' force Docker\nCompose à attendre que le backend soit 'healthy' avant de\ndémarrer le frontend.\n\nSans condition, depends_on attend seulement que le\nconteneur soit démarré (pas forcément prêt).\n\nCommande: docker compose -f ${COMPOSE_FILE} up -d" \
        "'depends_on' with 'condition: service_healthy' forces Docker\nCompose to wait for the backend to be 'healthy' before\nstarting the frontend.\n\nWithout condition, depends_on only waits for the\ncontainer to start (not necessarily ready).\n\nCommand: docker compose -f ${COMPOSE_FILE} up -d"

    run_cmd "docker compose up -d" "${TIMEOUT_BUILD}" \
        docker compose -f "${COMPOSE_FILE}" up -d || true

    if (( CMD_EXIT_CODE == 0 )); then
        pass "docker compose up -d (ordered startup) / Démarrage ordonné"
    else
        fail "docker compose up -d failed" \
             "exit code 0" "exit code ${CMD_EXIT_CODE}" \
             "Vérifiez que les ports ${PORT_BACKEND} et ${PORT_FRONTEND} sont libres"
    fi

    # Wait for backend to become healthy
    learn_pause \
        "Attendons que le backend devienne 'healthy'.\nDocker exécute le healthcheck toutes les 10 secondes.\nAprès le start_period (5s) + un test réussi, l'état\npasse de 'starting' à 'healthy'." \
        "Let's wait for the backend to become 'healthy'.\nDocker runs the healthcheck every 10 seconds.\nAfter the start_period (5s) + a passing test, the\nstate changes from 'starting' to 'healthy'."

    wait_for_compose_healthy "${COMPOSE_FILE}" "backend" 60

    # -------------------------------------------------------------------------
    # Step 5: Verify both services are running
    # FR: Vérifier que les deux services fonctionnent
    # -------------------------------------------------------------------------
    assert_container_running "${CT_BACKEND}"
    assert_container_running "${CT_FRONTEND}"

    # -------------------------------------------------------------------------
    # Step 6: Check health status
    # FR: Vérifier l'état de santé
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker inspect' montre l'état du healthcheck.\n'docker compose ps' montre l'état global des services.\n\nCommande: docker inspect --format='{{.State.Health.Status}}' ${CT_BACKEND}" \
        "'docker inspect' shows the healthcheck state.\n'docker compose ps' shows the overall service state.\n\nCommand: docker inspect --format='{{.State.Health.Status}}' ${CT_BACKEND}"

    assert_output_contains \
        "Backend is healthy / Backend en bonne santé" \
        "healthy" \
        "Le backend devrait être en état 'healthy'" \
        docker inspect --format='{{.State.Health.Status}}' "${CT_BACKEND}"

    # -------------------------------------------------------------------------
    # Step 7: Test HTTP responses
    # FR: Tester les réponses HTTP
    # -------------------------------------------------------------------------
    assert_http_reachable "http://localhost:${PORT_BACKEND}" 200
    assert_http_reachable "http://localhost:${PORT_FRONTEND}" 200

    # -------------------------------------------------------------------------
    # Step 8: Clean up
    # FR: Nettoyer
    # -------------------------------------------------------------------------
    cleanup_compose_stack "${COMPOSE_FILE}"

    assert_container_not_exists "${CT_BACKEND}"
    assert_container_not_exists "${CT_FRONTEND}"

    section_summary
}
