#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 99 — Nettoyage / Teardown
# =============================================================================
#
# FR: Supprimer tous les conteneurs, images, volumes et réseaux
#     créés durant les labs. Exécuter un system prune final.
#
# EN: Remove all containers, images, volumes, and networks
#     created during the labs. Run a final system prune.
#
# Depends on: none (always runs)
#
# =============================================================================

run_test() {
    section_header "99" "Nettoyage / Teardown" ""

    # =========================================================================
    # All compose stacks — bring down with volumes
    # =========================================================================
    local ALL_COMPOSE_FILES=(
        "${COMPOSE_DIR}/app-healthcheck.yaml"
        "${COMPOSE_DIR}/app-env.yaml"
        "${COMPOSE_DIR}/drupal.yaml"
        "${COMPOSE_DIR}/nginx-volumes.yaml"
        "${COMPOSE_DIR}/iac.app.dogrecognition.yaml"
        "${COMPOSE_DIR}/nginx-basic.yaml"
    )

    for cf in "${ALL_COMPOSE_FILES[@]}"; do
        if [[ -f "${cf}" ]]; then
            local stack_name
            stack_name=$(basename "${cf}" .yaml)
            docker compose -f "${cf}" down -v --remove-orphans 2>/dev/null && \
                pass "Stack '${stack_name}' torn down / Pile supprimée" || \
                skip "Stack '${stack_name}' was not running / Pile non active"
        fi
    done

    # =========================================================================
    # Named containers that may still be running
    # =========================================================================
    local ALL_CONTAINERS=(
        "${CT_COMPOSE_BACKEND}"
        "${CT_COMPOSE_FRONTEND}"
        "${CT_COMPOSE_APP_ENV}"
        "${CT_COMPOSE_DRUPAL}"
        "${CT_COMPOSE_MARIADB}"
        "${CT_COMPOSE_ADMINER}"
        "${CT_COMPOSE_VOLUMES}"
        "${CT_COMPOSE_DOGRECOGNITION}"
        "${CT_COMPOSE_NGINX}"
    )

    for ct in "${ALL_CONTAINERS[@]}"; do
        if docker inspect "${ct}" &>/dev/null; then
            docker rm -f "${ct}" 2>/dev/null && \
                pass "Container '${ct}' removed / Conteneur supprimé" || \
                fail "Failed to remove '${ct}'" "removed" "still exists" ""
        fi
    done

    pass "All named containers cleaned / Tous les conteneurs nettoyés"

    # =========================================================================
    # Custom images
    # =========================================================================
    local ALL_IMAGES=(
        "${IMG_DOGRECOGNITION}"
        "${IMG_HEALTHCHECK}"
    )

    for img in "${ALL_IMAGES[@]}"; do
        if [[ -n "${img}" ]] && docker image inspect "${img}" &>/dev/null; then
            docker rmi -f "${img}" 2>/dev/null && \
                pass "Image '${img}' removed / Image supprimée" || \
                skip "Image '${img}' could not be removed"
        fi
    done

    pass "All custom images cleaned / Toutes les images personnalisées nettoyées"

    # =========================================================================
    # Dangling cr380- containers (catch-all)
    # =========================================================================
    local dangling
    dangling=$(docker ps -a --filter "name=cr380-" --format '{{.Names}}' 2>/dev/null)
    if [[ -n "${dangling}" ]]; then
        echo "${dangling}" | xargs -r docker rm -f 2>/dev/null
        pass "Dangling cr380-* containers removed / Conteneurs orphelins supprimés"
    fi

    # =========================================================================
    # System prune (non-interactive)
    # =========================================================================
    learn_pause \
        "'docker system prune -f' supprime:\n  • Conteneurs arrêtés\n  • Réseaux non utilisés\n  • Images pendantes (dangling)\n  • Cache de build\n\nCela libère de l'espace disque." \
        "'docker system prune -f' removes:\n  • Stopped containers\n  • Unused networks\n  • Dangling images\n  • Build cache\n\nThis frees disk space."

    docker system prune -f 2>/dev/null && \
        pass "System prune completed / Nettoyage système terminé" || \
        skip "System prune had warnings (non-critical)"

    # =========================================================================
    # Volume prune (optional, in validate mode only)
    # =========================================================================
    if [[ "${MODE}" == "validate" ]]; then
        docker volume prune -f 2>/dev/null && \
            pass "Volume prune completed / Nettoyage volumes terminé" || \
            skip "Volume prune had warnings (non-critical)"
    fi

    section_summary
}
