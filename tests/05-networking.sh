#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 05 — Mise en réseau / Networking
# =============================================================================
#
# FR: Déployer une pile multi-services (Drupal + MariaDB + Adminer)
#     sur un réseau bridge personnalisé. Couvre: réseaux Docker Compose,
#     résolution DNS inter-conteneurs, inspection réseau.
#
# EN: Deploy a multi-service stack (Drupal + MariaDB + Adminer)
#     on a custom bridge network. Covers: Docker Compose networks,
#     inter-container DNS resolution, network inspection.
#
# Depends on: 02
#
# =============================================================================

run_test() {
    section_header "05" "Mise en réseau / Networking" \
        "${GITBOOK_URL_05}"

    check_dependency "02" || { section_summary; return; }

    local COMPOSE_FILE="${COMPOSE_DIR}/drupal.yaml"
    local CT_DRUPAL="${CT_COMPOSE_DRUPAL}"
    local CT_MARIA="${CT_COMPOSE_MARIADB}"
    local CT_ADMIN="${CT_COMPOSE_ADMINER}"
    local PORT_DRUPAL="${PORT_COMPOSE_DRUPAL}"
    local PORT_ADMINER="${PORT_COMPOSE_ADMINER}"
    local PROJECT_NAME
    PROJECT_NAME=$(basename "${COMPOSE_FILE}" .yaml)
    local NETWORK_NAME="${PROJECT_NAME}_drupalnet"

    # -------------------------------------------------------------------------
    # Step 1: Validate the compose file
    # FR: Valider le fichier YAML
    # -------------------------------------------------------------------------
    learn_pause \
        "Ce fichier compose définit 3 services sur un réseau bridge\npersonnalisé appelé 'drupalnet':\n\n  • drupal  — CMS (port ${PORT_DRUPAL})\n  • mariadb — Base de données\n  • adminer — Interface web DB (port ${PORT_ADMINER})\n\nTous les services partagent le même réseau.\nDocker Compose fournit la résolution DNS automatique\navec les noms de service." \
        "This compose file defines 3 services on a custom bridge\nnetwork called 'drupalnet':\n\n  • drupal  — CMS (port ${PORT_DRUPAL})\n  • mariadb — Database\n  • adminer — DB web interface (port ${PORT_ADMINER})\n\nAll services share the same network.\nDocker Compose provides automatic DNS resolution\nusing service names."

    assert_success \
        "docker compose config validates YAML / Validation YAML" \
        "Vérifiez la syntaxe du fichier ${COMPOSE_FILE}" \
        docker compose -f "${COMPOSE_FILE}" config

    # -------------------------------------------------------------------------
    # Step 2: Deploy the stack
    # FR: Déployer la pile de services
    # -------------------------------------------------------------------------
    learn_pause \
        "Nous allons démarrer les 3 services simultanément.\nDocker Compose crée le réseau 'drupalnet' automatiquement.\n\nCommande: docker compose -f ${COMPOSE_FILE} up -d" \
        "We'll start all 3 services simultaneously.\nDocker Compose creates the 'drupalnet' network automatically.\n\nCommand: docker compose -f ${COMPOSE_FILE} up -d"

    run_cmd "docker compose up -d (3 services)" "${TIMEOUT_PULL}" \
        docker compose -f "${COMPOSE_FILE}" up -d || true

    if (( CMD_EXIT_CODE == 0 )); then
        pass "docker compose up -d (3 services) / Déploiement (3 services)"
    else
        fail "docker compose up -d failed" \
             "exit code 0" "exit code ${CMD_EXIT_CODE}" \
             "Vérifiez que les ports ${PORT_DRUPAL}, 3306, ${PORT_ADMINER} sont libres"
    fi

    # Wait for containers (drupal can be slow to start)
    wait_for_container "${CT_DRUPAL}" 60
    wait_for_container "${CT_MARIA}" 60
    wait_for_container "${CT_ADMIN}" 60

    # -------------------------------------------------------------------------
    # Step 3: Verify all services are running
    # FR: Vérifier que tous les services fonctionnent
    # -------------------------------------------------------------------------
    assert_container_running "${CT_DRUPAL}"
    assert_container_running "${CT_MARIA}"
    assert_container_running "${CT_ADMIN}"

    assert_compose_services_up "${COMPOSE_FILE}" 3

    # -------------------------------------------------------------------------
    # Step 4: Verify the custom network
    # FR: Vérifier le réseau personnalisé
    # -------------------------------------------------------------------------
    learn_pause \
        "Docker Compose a créé un réseau bridge personnalisé.\nLe nom complet est préfixé par le nom du projet.\n\nCommande: docker network ls\nCommande: docker network inspect ${NETWORK_NAME}" \
        "Docker Compose created a custom bridge network.\nThe full name is prefixed with the project name.\n\nCommand: docker network ls\nCommand: docker network inspect ${NETWORK_NAME}"

    assert_network_exists "${NETWORK_NAME}"

    # -------------------------------------------------------------------------
    # Step 5: Test DNS resolution between containers
    # FR: Tester la résolution DNS entre conteneurs
    # -------------------------------------------------------------------------
    learn_pause \
        "Sur un réseau bridge personnalisé, les conteneurs peuvent\nse résoudre par nom de service (DNS intégré Docker).\n\nExemple: depuis drupal, on peut 'ping mariadb'.\nCeci ne fonctionne PAS sur le réseau bridge par défaut.\n\nCommande: docker exec ${CT_DRUPAL} ping -c 2 mariadb" \
        "On a custom bridge network, containers can resolve\neach other by service name (Docker built-in DNS).\n\nExample: from drupal, we can 'ping mariadb'.\nThis does NOT work on the default bridge network.\n\nCommand: docker exec ${CT_DRUPAL} ping -c 2 mariadb"

    # Install ping if not available, then test DNS
    docker exec "${CT_DRUPAL}" bash -c "command -v ping >/dev/null || (apt-get update -qq && apt-get install -y -qq iputils-ping >/dev/null 2>&1)" 2>/dev/null || true

    assert_success \
        "DNS: drupal can ping mariadb / Résolution DNS mariadb" \
        "Les conteneurs devraient communiquer via le réseau drupalnet" \
        docker exec "${CT_DRUPAL}" ping -c 2 -W 5 mariadb

    assert_success \
        "DNS: drupal can ping adminer / Résolution DNS adminer" \
        "Les conteneurs devraient communiquer via le réseau drupalnet" \
        docker exec "${CT_DRUPAL}" ping -c 2 -W 5 adminer

    # -------------------------------------------------------------------------
    # Step 6: Test HTTP access
    # FR: Tester l'accès HTTP
    # -------------------------------------------------------------------------
    learn_pause \
        "Drupal démarre sur le port ${PORT_DRUPAL} et Adminer sur le port ${PORT_ADMINER}.\nNote: Drupal peut prendre un moment à s'initialiser.\n\nCommandes:\n  curl http://localhost:${PORT_DRUPAL}\n  curl http://localhost:${PORT_ADMINER}" \
        "Drupal starts on port ${PORT_DRUPAL} and Adminer on port ${PORT_ADMINER}.\nNote: Drupal may take a moment to initialize.\n\nCommands:\n  curl http://localhost:${PORT_DRUPAL}\n  curl http://localhost:${PORT_ADMINER}"

    # Adminer should respond quickly
    assert_http_reachable "http://localhost:${PORT_ADMINER}" 200

    # Drupal may redirect (302) or serve (200) depending on init state
    local drupal_code
    drupal_code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "http://localhost:${PORT_DRUPAL}" 2>/dev/null) || drupal_code="000"
    if [[ "${drupal_code}" =~ ^(200|302|303)$ ]]; then
        pass "Drupal responds (HTTP ${drupal_code}) on port ${PORT_DRUPAL}"
    else
        fail "Drupal HTTP check" \
             "HTTP 200/302/303" "HTTP ${drupal_code}" \
             "Drupal peut prendre du temps à démarrer. Attendez et réessayez."
    fi

    # -------------------------------------------------------------------------
    # Step 7: Inspect network details
    # FR: Inspecter les détails du réseau
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker network inspect' montre les détails du réseau:\n  • Driver (bridge, overlay, etc.)\n  • Sous-réseau et passerelle\n  • Conteneurs connectés et leurs IP\n\nCommande: docker network inspect ${NETWORK_NAME}" \
        "'docker network inspect' shows network details:\n  • Driver (bridge, overlay, etc.)\n  • Subnet and gateway\n  • Connected containers and their IPs\n\nCommand: docker network inspect ${NETWORK_NAME}"

    assert_output_contains \
        "Network inspect shows containers / Inspection réseau" \
        "${CT_DRUPAL}" \
        "Le réseau devrait contenir les conteneurs de la pile" \
        docker network inspect "${NETWORK_NAME}"

    # -------------------------------------------------------------------------
    # Step 8: Clean up
    # FR: Nettoyer
    # -------------------------------------------------------------------------
    learn_pause \
        "Nettoyons la pile complète avec 'docker compose down -v'.\nCela supprime les conteneurs, volumes ET le réseau personnalisé.\n\nCommande: docker compose -f ${COMPOSE_FILE} down -v" \
        "Let's clean up the full stack with 'docker compose down -v'.\nThis removes containers, volumes AND the custom network.\n\nCommand: docker compose -f ${COMPOSE_FILE} down -v"

    cleanup_compose_stack "${COMPOSE_FILE}"

    assert_container_not_exists "${CT_DRUPAL}"
    assert_container_not_exists "${CT_MARIA}"
    assert_container_not_exists "${CT_ADMIN}"
    assert_network_not_exists "${NETWORK_NAME}"

    section_summary
}
