#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 03 — Build avec Compose / Build with Compose
# =============================================================================
#
# FR: Construire une image Docker via un Dockerfile multi-étapes et
#     Docker Compose. Couvre: build, config, up, images, down.
#     Application: dog breed recognition (nginx + clone Git).
#
# EN: Build a Docker image via a multi-stage Dockerfile and
#     Docker Compose. Covers: build, config, up, images, down.
#     Application: dog breed recognition (nginx + Git clone).
#
# Depends on: 02
#
# =============================================================================

run_test() {
    section_header "03" "Build avec Compose / Build with Compose" \
        "${GITBOOK_URL_03}"

    check_dependency "02" || { section_summary; return; }

    local COMPOSE_FILE="${COMPOSE_DIR}/iac.app.dogrecognition.yaml"
    local SERVICE_NAME="mlapp"
    local CONTAINER_NAME="${CT_COMPOSE_DOGRECOGNITION}"
    local IMAGE_NAME="${IMG_DOGRECOGNITION}"
    local PORT="${PORT_COMPOSE_DOGRECOGNITION}"

    # -------------------------------------------------------------------------
    # Step 1: Examine the Dockerfile
    # FR: Comprendre le Dockerfile multi-étapes
    # -------------------------------------------------------------------------
    learn_pause \
        "Le Dockerfile utilise un build multi-étapes (multi-stage):\n\n  Stage 1 (tmpBuilder): Debian + git clone du code source\n  Stage 2: Nginx + copie du code depuis le builder\n\nCela produit une image finale légère basée sur nginx,\nsans les outils de build (git, apt).\n\nFichier: dockerfiles/dockerfile-app.dogrecognition" \
        "The Dockerfile uses a multi-stage build:\n\n  Stage 1 (tmpBuilder): Debian + git clone of source code\n  Stage 2: Nginx + copy code from builder\n\nThis produces a lightweight final image based on nginx,\nwithout build tools (git, apt).\n\nFile: dockerfiles/dockerfile-app.dogrecognition"

    # -------------------------------------------------------------------------
    # Step 2: Validate the compose file
    # FR: Valider le fichier compose
    # -------------------------------------------------------------------------
    assert_success \
        "docker compose config validates YAML / Validation YAML" \
        "Vérifiez la syntaxe du fichier ${COMPOSE_FILE}" \
        docker compose -f "${COMPOSE_FILE}" config

    # -------------------------------------------------------------------------
    # Step 3: Build the image
    # FR: Construire l'image via compose
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose build' construit les images définies dans le\nfichier compose qui ont une section 'build:'.\n\nCela exécute les deux stages du Dockerfile.\nLe clone Git peut prendre un moment.\n\nCommande: docker compose -f ${COMPOSE_FILE} build" \
        "'docker compose build' builds images defined in the compose\nfile that have a 'build:' section.\n\nThis executes both Dockerfile stages.\nThe Git clone may take a moment.\n\nCommand: docker compose -f ${COMPOSE_FILE} build"

    run_cmd "docker compose build" "${TIMEOUT_BUILD}" \
        docker compose -f "${COMPOSE_FILE}" build || true

    if (( CMD_EXIT_CODE == 0 )); then
        pass "docker compose build succeeds / Build réussi"
    else
        fail "docker compose build failed" \
             "exit code 0" "exit code ${CMD_EXIT_CODE}" \
             "Vérifiez le Dockerfile et votre connexion Internet (git clone)"
    fi

    # -------------------------------------------------------------------------
    # Step 4: Verify image was created
    # FR: Vérifier que l'image a été créée
    # -------------------------------------------------------------------------
    assert_image_exists "${IMAGE_NAME}"

    # -------------------------------------------------------------------------
    # Step 5: Start the service
    # FR: Démarrer le service
    # -------------------------------------------------------------------------
    learn_pause \
        "L'image est construite. Nous allons maintenant démarrer le service.\nLe fichier compose mappe le port ${PORT} vers le port 80 du conteneur.\n\nCommande: docker compose -f ${COMPOSE_FILE} up -d" \
        "The image is built. We'll now start the service.\nThe compose file maps port ${PORT} to container port 80.\n\nCommand: docker compose -f ${COMPOSE_FILE} up -d"

    assert_success \
        "docker compose up -d succeeds / Démarrage réussi" \
        "Vérifiez que le port ${PORT} est libre" \
        docker compose -f "${COMPOSE_FILE}" up -d

    wait_for_container "${CONTAINER_NAME}" "${TIMEOUT_CONTAINER_READY}"

    # -------------------------------------------------------------------------
    # Step 6: Verify running
    # FR: Vérifier que le service fonctionne
    # -------------------------------------------------------------------------
    assert_container_running "${CONTAINER_NAME}"

    assert_http_reachable "http://localhost:${PORT}" 200

    # -------------------------------------------------------------------------
    # Step 7: Clean up
    # FR: Nettoyer (conteneurs + volumes)
    # -------------------------------------------------------------------------
    learn_pause \
        "'docker compose down -v' supprime les conteneurs ET les volumes.\nSans -v, les volumes nommés sont conservés.\n\nCommande: docker compose -f ${COMPOSE_FILE} down -v" \
        "'docker compose down -v' removes containers AND volumes.\nWithout -v, named volumes are kept.\n\nCommand: docker compose -f ${COMPOSE_FILE} down -v"

    cleanup_compose_stack "${COMPOSE_FILE}"

    assert_container_not_exists "${CONTAINER_NAME}"

    section_summary
}
