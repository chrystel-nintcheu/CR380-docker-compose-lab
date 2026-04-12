# Plan v3: Port provision-multipass.sh to Hardened .bat + README update

5 atomic phases. Each phase is self-contained (restates all needed variables/paths/conventions).

## Decisions
- Default VM name: `cr380-compose-lab` (matches shell script)
- Ubuntu version: `24.04` (deliberate upgrade; cloud-init YAML compatible)
- `cloud-init status --wait`: included (matches shell behavior)
- `setlocal` without `enabledelayedexpansion` (prevents `!` corruption in paths)
- Mount hint: included as NEW addition (not in shell, added for Windows users)
- Status messages use `==>` prefix (matches shell convention)
- All user-facing messages are bilingual FR/EN (matches repo convention)

## Phase 1 — Script skeleton + argument handling
**File:** `cloud-init/provision-multipass.bat` (new)
**Ports:** shell lines 1–11

1. Create file with `@echo off` + `setlocal` (no enabledelayedexpansion)
2. Bilingual FR/EN comment block: "CR380 — Provision a Multipass VM / Provisionner une VM Multipass". Include `Usage: cloud-init\provision-multipass.bat [vm-name]`
3. `set "SCRIPT_DIR=%~dp0"` — bat's own directory, trailing backslash
4. `if "%~1"=="" (set "VM_NAME=cr380-compose-lab") else (set "VM_NAME=%~1")`
5. `set "CLOUD_INIT=%SCRIPT_DIR%user-data-fresh.yaml"`

**Gate:** `cd C:\Temp && "C:\...\provision-multipass.bat"` — SCRIPT_DIR echoes as `...\cloud-init\`, CLOUD_INIT ends with `cloud-init\user-data-fresh.yaml`. Add temp echo lines, remove after.

## Phase 2 — Prerequisite checks
**File:** `cloud-init/provision-multipass.bat`
**Variables:** `%CLOUD_INIT%` = full path to YAML, `%VM_NAME%` = VM name
**Ports:** shell lines 13–22

6. `where multipass >nul 2>nul` → if errorlevel 1 → bilingual error + https://multipass.run + exit /b 1
7. `if not exist "%CLOUD_INIT%"` → bilingual error showing full path + exit /b 1

**Gate:** Rename multipass / rename YAML → confirm clean error messages and `echo %ERRORLEVEL%` = 1.

## Phase 3 — VM conflict check + launch with failure handling
**File:** `cloud-init/provision-multipass.bat`
**Variables:** `%VM_NAME%` = VM name, `%CLOUD_INIT%` = full path to YAML
**Ports:** shell lines 24–34 + new guards

8. `multipass info "%VM_NAME%" >nul 2>nul` → if NOT errorlevel 1 → bilingual "already exists" + delete/purge instructions + exit /b 1
9. Timing warning: `echo ==> Lancement... (2-5 minutes, soyez patient / be patient)`
10. `multipass launch 24.04 --name "%VM_NAME%" --cloud-init "%CLOUD_INIT%" --cpus 2 --memory 4G --disk 20G`
11. if errorlevel 1 → bilingual "launch failed" + cleanup commands + exit /b 1
12. `echo ==> En attente de cloud-init... / Waiting for cloud-init...`
13. `multipass exec "%VM_NAME%" -- cloud-init status --wait`
14. if errorlevel 1 → bilingual "cloud-init failed" + log check command + exit /b 1

**Gate:** Pre-create VM → conflict detected, exit 1. Full launch → completes.

## Phase 4 — Success message + clean exit
**File:** `cloud-init/provision-multipass.bat`
**Variables:** `%VM_NAME%` = VM name, `%SCRIPT_DIR%` = bat's directory (trailing \)

15. Bilingual success block with `==>` prefix:
    - `multipass shell %VM_NAME%`
    - `cd CR380-docker-compose-lab && sudo bash run-labs.sh --learn`
    - Mount hint: `multipass mount "%SCRIPT_DIR%.." %VM_NAME%:/home/ubuntu/CR380-docker-compose-lab`
16. `endlocal & exit /b 0`

**Gate:** Run from C:\Temp → mount path resolves to project root, not C:\Temp.

## Phase 5 — Update README.md
**File:** `README.md` (project root)
**Sections to modify:** VM Provisioning (~line 97), File Structure tree (~line 135)

17. After "### Avec Multipass" block, add "### Avec Multipass sur Windows / Multipass on Windows" with .bat usage examples
18. In file structure tree, add `provision-multipass.bat` under `cloud-init/`

**Gate:** `git diff README.md` — only 2 sections changed. Visual inspection confirms both .sh and .bat listed.

## Relevant files
- `cloud-init/provision-multipass.sh` — Source (lines 1–38)
- `cloud-init/user-data-fresh.yaml` — Validated at runtime
- `cloud-init/provision-multipass.bat` — New file
- `README.md` — Update sections: VM Provisioning, File Structure
- `.gitignore` — No changes needed (.bat should be tracked)

## End-to-end verification
1. Run from different CWD → paths correct
2. No multipass → bilingual error, exit code 1
3. No YAML → error with full path, exit code 1
4. Full run → VM launches, cloud-init completes, correct mount path
5. Re-run → "already exists" + delete instructions, exit code 1
6. delete+purge → cleanup works
7. `git diff README.md` → only expected sections changed

## Scope
- IN: Batch port (5 phases), README.md updates, bilingual messages, hardened error handling
- OUT: PowerShell, Hyper-V detection, admin checks, .gitattributes, /? help flag
