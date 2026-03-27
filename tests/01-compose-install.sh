#!/usr/bin/env bash
# =============================================================================
# CR380 - Lab 01 — Installation de Docker Compose / Compose Installation
# =============================================================================
#
# FR: Vérifier et installer le plugin Docker Compose.
#     Couvre: vérification de la version, installation via APT,
#     distinction entre docker-compose v1 et docker compose v2.
#
# EN: Verify and install the Docker Compose plugin.
#     Covers: version check, APT installation,
#     distinction between docker-compose v1 and docker compose v2.
#
# Depends on: 00
#
# =============================================================================

run_test() {
    section_header "01" "Installation de Docker Compose / Compose Installation" \
        "${GITBOOK_URL_01}"

    check_dependency "00" || { section_summary; return; }

    # -------------------------------------------------------------------------
    # Step 1: Check if Docker Compose plugin is already installed
    # FR: Vérifier si le plugin est déjà installé
    # -------------------------------------------------------------------------
    learn_pause \
        "Historiquement, 'docker-compose' (avec un tiret) s'installait\nindépendamment de Docker. C'était la version 1.\n\nDepuis Docker v2, 'docker compose' (avec un espace) est un\nplugin intégré qui s'installe avec Docker ou via APT.\n\nCommande: docker compose version" \
        "Historically, 'docker-compose' (with a hyphen) was installed\nseparately from Docker. That was version 1.\n\nSince Docker v2, 'docker compose' (with a space) is an\nintegrated plugin installed with Docker or via APT.\n\nCommand: docker compose version"

    local compose_installed=false
    if docker compose version &>/dev/null; then
        compose_installed=true
        pass "Docker Compose plugin already installed / Plugin déjà installé"
        # Show version info
        assert_output_contains \
            "docker compose version returns version info" \
            "Docker Compose version" \
            "Essayez: docker compose version" \
            docker compose version
    else
        skip "Docker Compose plugin not yet installed / Plugin pas encore installé" \
             "Installation will be attempted next"
    fi

    # -------------------------------------------------------------------------
    # Step 2: Install if missing
    # FR: Installer le plugin via APT si absent
    # -------------------------------------------------------------------------
    if [[ "${compose_installed}" == "false" ]]; then
        learn_pause \
            "Le plugin Docker Compose n'est pas installé.\nNous allons l'installer via APT.\n\nCommande: sudo apt-get update && sudo apt-get install -y docker-compose-plugin" \
            "The Docker Compose plugin is not installed.\nWe'll install it via APT.\n\nCommand: sudo apt-get update && sudo apt-get install -y docker-compose-plugin"

        # Update package index
        run_cmd "apt-get update" "${TIMEOUT_APT}" \
            sudo apt-get -o DPkg::Lock::Timeout=60 update || true

        if (( CMD_EXIT_CODE == 0 )); then
            pass "apt-get update succeeded / Mise à jour des index réussie"
        else
            fail "apt-get update failed" \
                 "exit code 0" "exit code ${CMD_EXIT_CODE}" \
                 "Vérifiez votre connexion et les dépôts APT"
        fi

        # Install the plugin
        run_cmd "Install docker-compose-plugin" "${TIMEOUT_APT}" \
            sudo apt-get -o DPkg::Lock::Timeout=60 install -y docker-compose-plugin || true

        if (( CMD_EXIT_CODE == 0 )); then
            pass "docker-compose-plugin installed / docker-compose-plugin installé"
        else
            fail "docker-compose-plugin installation failed" \
                 "exit code 0" "exit code ${CMD_EXIT_CODE}" \
                 "Essayez manuellement: sudo apt-get install -y docker-compose-plugin"
        fi
    fi

    # -------------------------------------------------------------------------
    # Step 3: Verify installation
    # FR: Vérifier que l'installation a réussi
    # -------------------------------------------------------------------------
    learn_pause \
        "Vérifions que le plugin est maintenant fonctionnel.\nCommande: docker compose version" \
        "Let's verify the plugin is now functional.\nCommand: docker compose version"

    assert_output_contains \
        "Docker Compose version confirmed / Version confirmée" \
        "Docker Compose version" \
        "Le plugin docker compose devrait être installé. Essayez: sudo apt-get install docker-compose-plugin" \
        docker compose version

    # -------------------------------------------------------------------------
    # Step 4: Verify compose subcommands
    # FR: Vérifier les sous-commandes de compose
    # -------------------------------------------------------------------------
    learn_pause \
        "Docker Compose offre plusieurs sous-commandes essentielles:\n  up     — Démarrer les services\n  down   — Arrêter et supprimer\n  ps     — Lister les services en cours\n  logs   — Voir les journaux\n  build  — Construire les images\n  config — Valider le fichier YAML" \
        "Docker Compose offers several essential subcommands:\n  up     — Start services\n  down   — Stop and remove\n  ps     — List running services\n  logs   — View logs\n  build  — Build images\n  config — Validate YAML file"

    assert_output_contains \
        "docker compose --help lists subcommands" \
        "up" \
        "La commande docker compose devrait lister ses sous-commandes" \
        docker compose --help

    section_summary
}
