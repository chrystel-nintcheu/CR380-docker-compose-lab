#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 06 — Variables d'environnement / Environment Variables
# =============================================================================
#
# FR: Comprendre l'injection de variables d'environnement dans les
#     conteneurs via Docker Compose. Couvre: env_file, environment,
#     docker compose config, docker exec env.
#
# EN: Understand environment variable injection into containers
#     via Docker Compose. Covers: env_file, environment,
#     docker compose config, docker exec env.
#
# Depends on: 02
#
# =============================================================================

run_test() {
    section_header "06" "Variables d'environnement / Environment Variables" \
        "${GITBOOK_URL_06}"

    check_dependency "02" || { section_summary; return; }

    local COMPOSE_FILE="${COMPOSE_DIR}/app-env.yaml"
    local CONTAINER_NAME="${CT_COMPOSE_APP_ENV}"
    local PORT="${PORT_COMPOSE_APP_ENV}"

    # -------------------------------------------------------------------------
    # Step 1: Examine the env_file
    # FR: Examiner le fichier de variables
    # -------------------------------------------------------------------------
    learn_pause \
        "Docker Compose supporte deux méthodes d'injection de variables:\n\n  1. env_file: charge un fichier .env (clé=valeur par ligne)\n  2. environment: définit des variables directement dans le YAML\n\nLe fichier env-files/app.env contient:\n  APP_ENV=production\n  APP_DEBUG=false\n  APP_PORT=8087\n  APP_GREETING=Hello from CR380" \
        "Docker Compose supports two methods for injecting variables:\n\n  1. env_file: loads a .env file (key=value per line)\n  2. environment: defines variables directly in YAML\n\nThe file env-files/app.env contains:\n  APP_ENV=production\n  APP_DEBUG=false\n  APP_PORT=8087\n  APP_GREETING=Hello from CR380"

    # -------------------------------------------------------------------------
    # Step 2: Validate with docker compose config
    # FR: Valider avec docker compose config
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose config' résout et affiche la configuration\nfinale, y compris les variables d'environnement injectées.\nC'est utile pour déboguer les problèmes de variables.\n\nCommande: docker compose -f ${COMPOSE_FILE} config" \
        "'docker compose config' resolves and displays the final\nconfiguration, including injected environment variables.\nUseful for debugging variable issues.\n\nCommand: docker compose -f ${COMPOSE_FILE} config"

    assert_success \
        "docker compose config validates YAML / Validation YAML" \
        "Vérifiez la syntaxe du fichier ${COMPOSE_FILE} et que app.env existe" \
        docker compose -f "${COMPOSE_FILE}" config

    # Verify env_file variables appear in resolved config
    assert_output_contains \
        "config shows APP_ENV from env_file" \
        "APP_ENV" \
        "La variable APP_ENV devrait apparaître dans la config résolue" \
        docker compose -f "${COMPOSE_FILE}" config

    assert_output_contains \
        "config shows APP_VERSION from environment" \
        "APP_VERSION" \
        "La variable APP_VERSION devrait apparaître dans la config résolue" \
        docker compose -f "${COMPOSE_FILE}" config

    # -------------------------------------------------------------------------
    # Step 3: Start the service
    # FR: Démarrer le service
    # -------------------------------------------------------------------------
    assert_success \
        "docker compose up -d / Démarrage" \
        "Vérifiez que le port ${PORT} est libre" \
        docker compose -f "${COMPOSE_FILE}" up -d

    wait_for_container "${CONTAINER_NAME}" "${TIMEOUT_CONTAINER_READY}"
    assert_container_running "${CONTAINER_NAME}"

    # -------------------------------------------------------------------------
    # Step 4: Verify variables inside container
    # FR: Vérifier les variables dans le conteneur
    # -------------------------------------------------------------------------
    learn_pause \
        "Nous allons vérifier que les variables sont bien injectées\ndans le conteneur avec 'docker exec ... env'.\n\nCommande: docker exec ${CONTAINER_NAME} env" \
        "We'll verify the variables are properly injected\ninto the container with 'docker exec ... env'.\n\nCommand: docker exec ${CONTAINER_NAME} env"

    # Variables from env_file
    assert_output_contains \
        "Container has APP_ENV=production" \
        "APP_ENV=production" \
        "La variable APP_ENV devrait être 'production'" \
        docker exec "${CONTAINER_NAME}" env

    assert_output_contains \
        "Container has APP_DEBUG=false" \
        "APP_DEBUG=false" \
        "La variable APP_DEBUG devrait être 'false'" \
        docker exec "${CONTAINER_NAME}" env

    assert_output_contains \
        "Container has APP_GREETING" \
        "APP_GREETING=Hello from CR380" \
        "La variable APP_GREETING devrait être définie" \
        docker exec "${CONTAINER_NAME}" env

    # Variables from environment section
    assert_output_contains \
        "Container has APP_VERSION=1.0.0" \
        "APP_VERSION=1.0.0" \
        "La variable APP_VERSION devrait être '1.0.0'" \
        docker exec "${CONTAINER_NAME}" env

    # -------------------------------------------------------------------------
    # Step 5: Demonstrate environment override
    # FR: Démontrer la priorité des variables
    # -------------------------------------------------------------------------
    learn_pause \
        "Ordre de priorité des variables (du plus fort au plus faible):\n  1. environment: dans le compose YAML\n  2. Variables du shell hôte\n  3. env_file\n  4. Dockerfile (ENV)\n\nSi une même variable est définie dans env_file ET environment,\nla valeur de 'environment:' gagne." \
        "Variable priority order (strongest to weakest):\n  1. environment: in compose YAML\n  2. Host shell variables\n  3. env_file\n  4. Dockerfile (ENV)\n\nIf the same variable is defined in env_file AND environment,\nthe 'environment:' value wins."

    pass "Environment variable priority explained / Priorité des variables expliquée"

    # -------------------------------------------------------------------------
    # Step 6: Clean up
    # FR: Nettoyer
    # -------------------------------------------------------------------------
    cleanup_compose_stack "${COMPOSE_FILE}"
    assert_container_not_exists "${CONTAINER_NAME}"

    section_summary
}
