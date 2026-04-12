# CR380 — Docker Compose Lab / Mise en réseau et orchestration

> **FR** : Labs progressifs d'initiation à Docker Compose et au réseau Docker.
> **EN** : Progressive labs for Docker Compose and Docker networking introduction.

---

## Architecture du projet / Project Architecture

```mermaid
graph TD
    A[run-labs.sh] --> B[tests/_common.sh]
    A --> C[config.env]
    A --> D[tests/00-preflight.sh]
    A --> E[tests/01-compose-install.sh]
    A --> F[tests/02-first-compose.sh]
    A --> G[tests/03-build-with-compose.sh]
    A --> H[tests/04-volumes-compose.sh]
    A --> I[tests/05-networking.sh]
    A --> J[tests/06-environment-variables.sh]
    A --> K[tests/07-depends-healthcheck.sh]
    A --> L[tests/99-teardown.sh]
    F --> M[compose-files/nginx-basic.yaml]
    G --> N[compose-files/iac.app.dogrecognition.yaml]
    G --> O[dockerfiles/dockerfile-app.dogrecognition]
    H --> P[compose-files/nginx-volumes.yaml]
    I --> Q[compose-files/drupal.yaml]
    J --> R[compose-files/app-env.yaml]
    J --> S[env-files/app.env]
    K --> T[compose-files/app-healthcheck.yaml]
    K --> U[dockerfiles/dockerfile-healthcheck]
```

## Labs

| # | Nom / Name | Concepts |
|---|-----------|----------|
| 00 | Preflight | OS, Docker, Compose plugin, outils |
| 01 | Compose Install | Installation docker-compose-plugin, v1 vs v2 |
| 02 | First Compose | `up`, `down`, `ps`, `logs`, `config`, HTTP |
| 03 | Build with Compose | Multi-stage Dockerfile, `build`, images |
| 04 | Volumes | Named volumes, persistance, `down -v` |
| 05 | Networking | Custom bridge, DNS, multi-service stack (Drupal) |
| 06 | Environment Variables | `env_file`, `environment`, `config` |
| 07 | Healthchecks & depends_on | `HEALTHCHECK`, `depends_on: condition` |
| 99 | Teardown | Nettoyage complet / Full cleanup |

## Modes d'exécution / Execution Modes

### Mode apprentissage / Learn Mode (étudiants / students)
```bash
sudo bash run-labs.sh --learn
sudo bash run-labs.sh --learn --lab 02   # un seul lab / single lab
```
Pause interactive entre chaque étape avec explications bilingues FR/EN.

### Mode validation / Validate Mode (enseignant / teacher)
```bash
sudo bash run-labs.sh --validate
sudo bash run-labs.sh --validate --lab 05
```
Exécution rapide sans pauses. Génère un rapport JSON dans `results/`.

### Validation enseignant / Teacher Batch Validation
```bash
sudo bash run-teacher-validation.sh
```

### Autres options / Other Options
```bash
sudo bash run-labs.sh --quick            # Labs 00–07 sans teardown
sudo bash run-labs.sh --reset 05         # Réinitialiser le lab 05
sudo bash run-labs.sh --diff             # Comparer deux rapports
sudo bash run-labs.sh --verbose          # Sortie détaillée
```

## Prérequis / Prerequisites

- Ubuntu 22.04+ (ou compatible)
- Docker Engine installé
- Accès sudo
- Connexion Internet (pull d'images, git clone)
- ≥ 10 Go d'espace disque

## Provisionnement VM / VM Provisioning

### Avec Multipass
```bash
bash cloud-init/provision-multipass.sh
```

### Avec Multipass sur Windows / Multipass on Windows
```bat
cloud-init\provision-multipass.bat
cloud-init\provision-multipass.bat my-custom-vm
```

### Cloud-init direct
Utilisez `cloud-init/user-data-fresh.yaml` comme user-data pour votre VM cloud ou locale.

## Structure des fichiers / File Structure

```
CR380-docker-compose-lab/
├── config.env                          # Configuration centrale
├── run-labs.sh                         # Runner principal
├── run-teacher-validation.sh           # Validation enseignant
├── .gitbook.yaml                       # GitBook configuration
├── tests/
│   ├── _common.sh                      # Framework de test
│   ├── 00-preflight.sh                 # Lab 00 — Vérification
│   ├── 01-compose-install.sh           # Lab 01 — Installation
│   ├── 02-first-compose.sh             # Lab 02 — Premier Compose
│   ├── 03-build-with-compose.sh        # Lab 03 — Build
│   ├── 04-volumes-compose.sh           # Lab 04 — Volumes
│   ├── 05-networking.sh                # Lab 05 — Réseau
│   ├── 06-environment-variables.sh     # Lab 06 — Variables
│   ├── 07-depends-healthcheck.sh       # Lab 07 — Healthchecks
│   └── 99-teardown.sh                  # Lab 99 — Nettoyage
├── compose-files/
│   ├── nginx-basic.yaml                # Lab 02
│   ├── iac.app.dogrecognition.yaml     # Lab 03
│   ├── nginx-volumes.yaml              # Lab 04
│   ├── drupal.yaml                     # Lab 05
│   ├── app-env.yaml                    # Lab 06
│   └── app-healthcheck.yaml            # Lab 07
├── dockerfiles/
│   ├── dockerfile-app.dogrecognition   # Lab 03
│   └── dockerfile-healthcheck          # Lab 07
├── env-files/
│   └── app.env                         # Lab 06
├── gitbook/                            # Documentation GitBook
│   ├── README.md                       # Introduction
│   ├── SUMMARY.md                      # Table des matières
│   └── labs/                           # Pages des labs
│       ├── lab-00-preflight.md
│       ├── lab-01-compose-install.md
│       ├── lab-02-first-compose.md
│       ├── lab-03-build-with-compose.md
│       ├── lab-04-volumes.md
│       ├── lab-05-networking.md
│       ├── lab-06-environment-variables.md
│       ├── lab-07-healthchecks.md
│       └── lab-99-teardown.md
├── cloud-init/
│   ├── user-data-fresh.yaml
│   ├── provision-multipass.sh
│   └── provision-multipass.bat          # Windows
├── results/                            # Rapports JSON (git-ignored)
└── logs/                               # Journaux (git-ignored)
```

## Référence du cours / Course Reference

📖 [CR380 — Introduction aux conteneurs (GitBook)](https://polytechnique-montreal.gitbook.io/cr380/)

## Licence / License

GPL-3.0 — Voir [LICENSE](LICENSE)
