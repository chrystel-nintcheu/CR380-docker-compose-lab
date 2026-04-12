@echo off
setlocal
:: =============================================================================
:: CR380 — Provision a Multipass VM for Docker Compose Labs
::         Provisionner une VM Multipass pour les labs Docker Compose
:: =============================================================================
:: Usage: cloud-init\provision-multipass.bat [vm-name]
:: =============================================================================

:: ---------------------------------------------------------------------------
:: Variables
:: ---------------------------------------------------------------------------
set "SCRIPT_DIR=%~dp0"
if "%~1"=="" (set "VM_NAME=cr380-compose-lab") else (set "VM_NAME=%~1")
set "CLOUD_INIT=%SCRIPT_DIR%user-data-fresh.yaml"

:: ---------------------------------------------------------------------------
:: Phase 2 — Prerequisite checks / Verification des prerequis
:: ---------------------------------------------------------------------------
where multipass >nul 2>nul
if errorlevel 1 (
    echo ERREUR / ERROR: multipass n'est pas installe / is not installed.
    echo   Installez-le depuis / Install it from: https://multipass.run
    exit /b 1
)

if not exist "%CLOUD_INIT%" (
    echo ERREUR / ERROR: Fichier cloud-init introuvable / cloud-init file not found:
    echo   %CLOUD_INIT%
    exit /b 1
)

:: ---------------------------------------------------------------------------
:: Phase 3 — VM check + launch / Verification VM + lancement
:: ---------------------------------------------------------------------------
multipass info "%VM_NAME%" >nul 2>nul
if not errorlevel 1 (
    echo ERREUR / ERROR: La VM '%VM_NAME%' existe deja / VM '%VM_NAME%' already exists.
    echo   Pour la supprimer / To delete it:
    echo     multipass delete %VM_NAME% ^&^& multipass purge
    exit /b 1
)

echo ==> Lancement de la VM '%VM_NAME%'... (2-5 minutes, soyez patient / be patient^)
multipass launch 24.04 --name "%VM_NAME%" --cloud-init "%CLOUD_INIT%" --cpus 2 --memory 4G --disk 20G
if errorlevel 1 (
    echo.
    echo ERREUR / ERROR: Le lancement a echoue / Launch failed.
    echo   Si la VM a ete partiellement creee, nettoyez avec / If the VM was partially created, clean up with:
    echo     multipass delete %VM_NAME% ^&^& multipass purge
    exit /b 1
)

echo ==> En attente de cloud-init... / Waiting for cloud-init to complete...
multipass exec "%VM_NAME%" -- cloud-init status --wait
if errorlevel 1 (
    echo.
    echo ERREUR / ERROR: cloud-init a echoue dans la VM / cloud-init failed inside the VM.
    echo   Verifiez les journaux / Check logs:
    echo     multipass exec %VM_NAME% -- cat /var/log/cloud-init-output.log
    exit /b 1
)

:: ---------------------------------------------------------------------------
:: Phase 4 — Success / Succes
:: ---------------------------------------------------------------------------
echo.
echo ==> La VM '%VM_NAME%' est prete! / VM '%VM_NAME%' is ready.
echo.
echo   Connexion / Connect:
echo     multipass shell %VM_NAME%
echo.
echo   Puis executez / Then run:
echo     cd CR380-docker-compose-lab ^&^& sudo bash run-labs.sh --learn
echo.
echo   Monter le repertoire local (optionnel^) / Mount local directory (optional^):
echo     multipass mount "%SCRIPT_DIR%.." %VM_NAME%:/home/ubuntu/CR380-docker-compose-lab

endlocal & exit /b 0
