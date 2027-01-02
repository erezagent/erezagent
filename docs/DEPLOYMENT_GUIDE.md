# ErezAgent -- Deployment Guide

**Version: v5.3.0**

This guide covers deploying ErezAgent in production environments: single-server Docker, reverse proxy with SSL, cloud VM, and multi-tenant setup.

> **Version note**: This guide's deployment mechanics (Docker Compose, reverse proxy, upgrade flow) apply unchanged across releases and are not tied to any single version. For the full version-by-version feature history, see `CHANGELOG.md`. The Web Installer Wizard is the recommended installation method for all platforms -- download it from the release folder `https://downloads.erezagent.com/releases/<version>/`.

---

## Quickest Path: Web Installer Wizard

For a new deployment on any platform, the easiest method is the **Web Installer Wizard** -- a real, CI-built binary (Windows/macOS/Linux), not a script you have to configure by hand.

1. Download the installer for your OS from the release folder `https://downloads.erezagent.com/releases/<version>/` (for example `https://downloads.erezagent.com/releases/4.120.0/`):
   - `ErezAgent-Setup-<version>.exe` -- Windows 10 (22H2), Windows 11, Windows Server 2022 and 2025 (x64)
   - `ErezAgent-Setup-<version>-macos-apple-silicon` -- macOS 13+ on Apple Silicon (M1 and later)
   - `ErezAgent-Setup-<version>-macos-intel` -- macOS 13+ on Intel
   - `ErezAgent-Setup-<version>-linux` -- Ubuntu 22.04+, Debian 12+, current Fedora (x86_64, glibc 2.35 or newer); on RHEL, AlmaLinux and Rocky Linux 9 use `install.sh` instead

   The folder also holds `SHA256SUMS`, so you can check a download, the installer archive `erezagent-deploy-<version>.zip` and `manifest.json`, the release information signed by the vendor. The archive's `docs/` folder holds the product overview (`README.md`), the setup checklist (`SETUP.md`), the Kubernetes guide (`KUBERNETES.md`), the release notes (`CHANGELOG.md`) and the trademark notice (`TRADEMARK.md`); every guide can also be read in the product under **Docs** and on https://erezagent.com/docs/. The installer program is not signed yet, so Windows SmartScreen or macOS Gatekeeper may ask you to confirm the first time you open it: in SmartScreen choose **More info**, then **Run anyway**; on a Mac right-click the installer and choose **Open**, or choose **Open Anyway** in **System Settings > Privacy & Security**.
2. Run it. A browser wizard opens automatically at the first free address from `http://localhost:7373` to `http://localhost:7380`. The address carries a random token for this run, so use the link the installer opens rather than typing the address. If all eight ports are busy, the installer says so.
   **On Windows** the wizard starts with **Prepare this computer**: it checks the computer, shows what will happen and asks once for administrator rights. It then turns on WSL 2 if needed and creates ErezAgent's own Linux distribution with Docker Engine inside it (Docker Desktop is not needed; see "Windows" under "Deployment -- Step by Step"). You can give a **Settings file to start from** (an earlier installation's `.env`, or one prepared for this computer) and a **Data folder** on a drive with at least 60 GB free. If Windows must restart, sign in again afterwards: the preparation continues by itself and the wizard opens again. The usual steps below then open in a new browser tab; when ErezAgent is running, come back to the first tab and select **Finish** so it starts with Windows.
3. Follow the 8 guided steps: **Docker** check, **License** (a starting plan preference; the 30-day trial starts at first login), **AI & Owner** (identity, domain, AI provider and API keys, voice, backup destination), **Secrets** (generated in-browser, never sent to any server), **.env** review, **Launch** (pulls images, starts the stack, repairs data-volume ownership where needed), **Health** check, and **Foundation** (Company Foundation setup).
   When the install folder already holds a settings file (`.env`), the wizard asks whether to keep it or start over, as the scripts do (see "Installing over an existing `.env`" below).
4. On first login, click **Start Trial** to activate your 30-day evaluation period. If you already have a purchased license, you can paste it in Settings -> Platform License instead.
   While the trial runs, a banner and reminders by email and Telegram start 14 days before it ends (at 14, 7, 3 and 1 days; a 14-day trial shows the banner throughout and is not sent the 14-day reminder). Email needs a provider: choose SendGrid (API key and a verified sender address) in the installer's optional email step, or set `EMAIL_PROVIDER`, `SENDGRID_API_KEY` and `EMAIL_FROM_ADDRESS` in `.env` later; without one, reminders appear in the app and on Telegram only. When it ends the app is locked until a license is entered; data is kept untouched. To renew, send the machine fingerprint (shown in Settings -> Platform License) to `VENDOR_CONTACT_EMAIL`, or visit `VENDOR_RENEWAL_URL`; both have defaults and rarely need changing.

Once complete, ErezAgent is running at `http://localhost:3000` (if you left the domain blank) or `https://your-domain` (with automatic HTTPS via Caddy, if you set one in step 3).

The wizard automates every step below. Continue reading only if you prefer a manual/scripted installation, need a headless server flow, or want to understand what it's doing under the hood.

---

## Before You Start -- Pre-Deployment Checklist

Complete every item in this section **before** running any installer. Missing a step here causes failures mid-installation that are harder to debug than getting it right up front.

### Step 1 -- Choose your deployment type

| Type | Where Docker runs | Recommended for |
|---|---|---|
| **Local** | Your own Windows computer (Docker Engine in ErezAgent's own WSL 2 distribution, set up by the installer) or Mac (Docker Desktop) | Personal use, daily operator |
| **Windows server** | Windows Server 2022 or 2025 (Docker Engine in ErezAgent's own WSL 2 distribution, set up by the installer) | A company server you already run |
| **Cloud server** | Remote VPS (Hetzner, DigitalOcean, EC2, Azure) | Production, selling to customers |

### Step 2 -- Gather your API keys

Have these ready before running the installer. You cannot complete setup without the required ones.

| Key | Required | Where to get it |
|---|---|---|
| `ANTHROPIC_API_KEY` | **Required** | console.anthropic.com -> API Keys |
| `ADMIN_PASSWORD` | **Required** | Choose a strong password now (or let the installer generate one) |
| `OPENAI_API_KEY` | Recommended | platform.openai.com -> API Keys (used for memory embeddings) |
| `TELEGRAM_BOT_TOKEN` | Optional | @BotFather on Telegram -> /newbot |
| `TELEGRAM_OWNER_CHAT_ID` | Optional, no longer needed | Since v4.107.0 each owner links their own chat in Settings, Assistant. When set, it serves only the single owner of a single-workspace installation until a chat is linked |
| `PERPLEXITY_API_KEY` | Optional | perplexity.ai -> API (used for morning briefing and research features) |
| `OPENWEATHERMAP_API_KEY` | Optional | openweathermap.org -> free tier API key |
| `GITHUB_TOKEN` | Optional | GitHub -> Settings -> Developer settings -> Personal access tokens |
| `ANTHROPIC_ADMIN_API_KEY` | Optional (v4.77.0) | console.anthropic.com -> Settings -> Admin API Keys -- separate from `ANTHROPIC_API_KEY` above; enables real 30-day spend visibility on the AI Resources page |
| `OPENAI_ADMIN_API_KEY` | Optional (v4.77.0) | platform.openai.com -> Settings -> Admin keys -- separate from `OPENAI_API_KEY` above; enables real 30-day spend visibility |
| `XAI_MANAGEMENT_API_KEY` / `XAI_TEAM_ID` | Optional (v4.77.0) | xAI Console -> Settings -> Management Keys / Team -- enables a real remaining prepaid balance, not just spend |

### Step 3 -- Provision your server (cloud deployments only)

For a local installation on your own Windows computer or Mac, skip to Step 4. A Windows computer needs the same minimum as the table below: 8 GB of memory (16 GB recommended), 4 processor cores and 60 GB free on the drive that holds ErezAgent's data.

**Server spec:**

Sized around the real per-container CPU/memory limits `docker-compose.yml` now ships with
(`API_CPU_LIMIT`/`API_MEM_LIMIT_MB` and the matching `WORKER_*`/`POSTGRES_*`/`REDIS_*` pairs in
`env.example`), not a guess -- those are hard ceilings each container can reach individually, and
this table leaves comfortable headroom for the rest of the stack (connector/security services,
sandbox-executor, frontend, and the observability containers) running alongside them.

| Component | Minimum | Recommended | Large |
|---|---|---|---|
| CPU | 4 cores | 8 cores | 16 cores |
| RAM | 8 GB | 16 GB | 32 GB |
| Disk | 60 GB SSD | 100 GB SSD | 250 GB SSD |
| OS | Ubuntu 22.04 / Debian 12 | Ubuntu 24.04 LTS | Ubuntu 24.04 LTS |
| Docker | 24.x | 26.x | 26.x |
| Docker Compose | v2.17 or newer | v2.17 or newer | v2.17 or newer |

The install and upgrade scripts (`install.sh`, `install.ps1`, `upgrade.sh`, `upgrade.ps1`), the web installer and `setup.py` check the Docker Compose version (`docker compose version --short`) before they change anything and stop with a short message when it is older than 2.17.0. On Linux update the `docker-compose-plugin` package, on a Mac update Docker Desktop. On Windows the installer sets up a current Docker Engine itself. A version that cannot be read only produces a warning.

- **Minimum** -- personal use, evaluating ErezAgent, or a light workload with few missions running
  at once. Evaluating with the mock model provider (`MODEL_PROVIDER_OVERRIDE=mock`) is comfortable here.
- **Recommended** -- a real single-operator company with regular mission activity and several
  connectors active. This is what the Web Installer Wizard's own defaults assume.
- **Large** -- multiple active ventures/customers, frequent concurrent missions, or the add-ons
  below.

**If you also want...** (add to the Recommended tier, not the Minimum one):

| Add-on | Add this much |
|---|---|
| Local voice (Voicebox -- Settings > Voice Profiles, `TTS_PROVIDER=voicebox`/`STT_PROVIDER=voicebox`) | +4 GB RAM, +2 CPU cores. Voicebox is a separate app you run yourself (desktop app or its own deployment) -- ErezAgent only connects to it over HTTP, so this is capacity on top of the table above, not inside it. A GPU speeds it up substantially but isn't required. |
| Android Customer Delivery (building native Android apps for customers) | +11 GB disk for the build image (downloaded when first needed); see the note right below this table for the full detail. |
| Running several missions with many concurrent agent steps | +2-4 CPU cores, +4-8 GB RAM per tier above what's shown -- the container limits above are hard ceilings per service, so more true concurrency benefits from more host capacity to actually use them. |

**Open ports:**

| Port | Purpose |
|---|---|
| 22 | SSH (your IP only) |
| 80 | HTTP (SSL certificate verification) |
| 443 | HTTPS (production); also 443/udp for HTTP/3 |

Only ports 80 and 443 (Caddy) are public. The API (8000) and the frontend (3000) are bound to `127.0.0.1`; use an SSH tunnel if you need plain-HTTP access before SSL is set up.

**Recommended providers, sized to the Recommended tier above (8 cores / 16 GB):** Hetzner CCX33 or
CPX51, a DigitalOcean 16 GB Droplet, or AWS/Azure's 8-vCPU/16+ GB general-purpose tier (e.g.
`m5.2xlarge`/`Standard_D8s_v5`). For the Minimum tier (4 cores / 8 GB), step down one size on any
of the same providers (e.g. Hetzner CX32, a DigitalOcean 8 GB Droplet, `t3.xlarge`) -- comfortable
for evaluating ErezAgent or light personal use, not for the Large tier's concurrent-mission load.

> **Android Customer Delivery:** add ~11 GB disk if you plan to build native Android apps for customers.
> The Android build image (`erezagent-sandbox-android`, about 4 GB to download and 11 GB on disk) is no longer
> downloaded on every install or upgrade: it is downloaded on request (`--with-android` / `-WithAndroid`, or the
> install prompt), when it is already in use, or automatically the first time an Android app is built, and it is
> not downloaded again while its toolchain is unchanged. If the host cannot reach the registry, it is built
> locally instead the first time it is needed (10-20 minutes). If the disk has room for everything except this image,
> the installer continues without it and says so.
> Since 5.3.0 the image targets Expo SDK 58 (Android API 37); a local image from an earlier release is
> detected as out of date and rebuilt the same way.
> Real hardware-accelerated emulator verification needs `/dev/kvm` on the host, which most bare-metal
> Linux servers have and most non-bare-metal cloud VMs (including the providers above, on their standard
> tiers) do not expose. Without it, Android builds still work -- emulator verification runs a slower,
> real software-rendering fallback instead. Both installers print an honest status line either way;
> check it yourself anytime with:
> `docker run --rm --device /dev/kvm alpine:3.20 true && echo available || echo unavailable`.

### Step 4 -- Point your domain (if using SSL)

Before starting the installer:
1. Buy or use an existing domain.
2. Create an A record pointing `yourdomain.com` (or `admin.yourdomain.com`) -> your server IP.
3. Wait for DNS to propagate (check with `dig yourdomain.com`).

ErezAgent uses Caddy for automatic Let's Encrypt SSL. Caddy fails to get a certificate if the domain is not already pointing at the server when Docker starts.

---

## Deployment -- Step by Step

### 1. Install Docker

**Linux:** `bash install.sh --check` prints a read-only readiness report (including whether ErezAgent will start again after a restart), and `bash install.sh --install-docker` installs Docker Engine from Docker's official package repository after showing the plan and asking. It supports Debian, Ubuntu and the RHEL family (Fedora, Rocky, Alma, CentOS Stream) on x86_64. Distributions are matched by their family, so Linux Mint or Pop!_OS count as Ubuntu. The minimum versions are Ubuntu 22.04, Debian 12, the RHEL family (RHEL, Rocky Linux, AlmaLinux, CentOS Stream) 9 and Fedora 40; below a minimum the installer says so and stops before changing anything. On other systems follow [Docker's own instructions](https://docs.docker.com/engine/install/) for your distribution (the official repository steps). Rootless Docker, Docker installed from snap, a `podman` stand-in for the `docker` command, Docker Engine older than 24 and ARM machines are not supported; the installer names the reason when it finds one. After installing Docker yourself, add your account to the `docker` group (`sudo usermod -aG docker $USER`, then sign out and in again).

The Linux checks (memory, processor cores, disk, ports, `sudo` and processor type) run before anything is installed. `sudo` is checked without asking for a password, `openssl` is installed together with Docker under the same consent, and `apt` waits for another package manager to finish. On Windows use the Windows installer described below, which prepares WSL 2 for you; `install.sh` in a WSL 2 distribution you set up yourself still recognizes where it runs (if `systemd` is not enabled it names the exact setting to add, `systemd=true` under `[boot]` in `/etc/wsl.conf`).

Verify:
```bash
docker --version
docker compose version
```

**Local AI server on the same Linux computer (Ollama).** ErezAgent's containers reach a program on the computer itself at `host.docker.internal` (the default `OLLAMA_BASE_URL` is `http://host.docker.internal:11434`). A local AI server that listens only on `127.0.0.1` cannot be reached that way; the installer and the upgrade script say so when they find one. To use it, let it listen on all addresses and keep it closed to other computers with your firewall:

```bash
sudo systemctl edit ollama
# add these two lines, then save:
#   [Service]
#   Environment=OLLAMA_HOST=0.0.0.0
sudo systemctl restart ollama
```

If a firewall runs on the computer, allow the port (11434) from Docker's networks only.

**Windows:** you do not install Docker yourself. ErezAgent runs inside WSL 2, the Linux that is part of Windows, in a Linux distribution of its own named **ErezAgent**, with Docker Engine inside it. The installer (the web installer `ErezAgent-Setup-<version>.exe`, or `install.ps1`) sets all of this up. Docker Desktop is not needed.

Supported: Windows 10 version 22H2, Windows 11, Windows Server 2022 and Windows Server 2025, on an x64 (Intel or AMD) processor with virtualization turned on. In a virtual machine, nested virtualization must be turned on for it on its host. Windows on ARM is not supported. The computer needs at least 8 GB of memory (16 GB recommended), 4 processor cores and 60 GB free on the drive that holds ErezAgent's data. Windows Server 2022 needs its updates first (KB5014678 or later); the installer says so when they are missing.

What the installer does, in this order:

1. **Checks the computer** and changes nothing yet: Windows version, processor, virtualization, memory, processor cores, free space on the data drive, and the ports ErezAgent publishes (80 and 443 among them). If something is in the way, it says what and how to fix it, and nothing is changed.
2. **Shows its plan** and asks once to continue. Windows asks once for administrator rights (a normal PowerShell window opens a new administrator window and continues there).
3. **Turns on WSL 2** if it is not on yet, and updates WSL to version 2.5.4 or newer when it is older. Updating WSL briefly stops everything that runs in WSL at that moment, for example the containers of Docker Desktop if it is installed. The installer names them and warns you before you agree; in an unattended run it does not update WSL while they run, and asks you to run `wsl --update --web-download` in PowerShell as Administrator at a time that suits you, then run the installer again.
4. **Restarts Windows if needed.** Turning on WSL 2 for the first time can need one restart. After the restart, sign in again with the same account: the installation continues by itself in a new window.
5. **Sets the WSL settings** of the installing Windows account (`.wslconfig` in the account's profile folder): it keeps WSL running when no window is open and, on a computer where WSL's default share of memory (half) is below 8 GB, raises the memory WSL may use: Windows keeps 4 GB, or 2 GB on a computer with less than 12 GB, so an 8 GB computer gives about 6 GB to ErezAgent. It never lowers a value that is already there, keeps a copy of the earlier file, and the settings apply to every WSL distribution of that account, Docker Desktop's included. When nothing else runs in WSL, WSL is restarted at once so the new memory applies; when another distribution runs (for example Docker Desktop's), the installer leaves it running and tells you to close it, run `wsl --shutdown` and start the installer again.
6. **Creates the ErezAgent distribution** (Ubuntu 24.04, downloaded from Microsoft) in the data folder, installs Docker Engine in it and installs ErezAgent in `/opt/erezagent` inside it, asking the same questions as on Linux in the same window.
7. **Sets ErezAgent to start with Windows** and, unless you say no, **makes it reachable from other devices** on your network (the phone app, other computers): see "Windows: how ErezAgent runs" below.

The data folder is `%ProgramData%\ErezAgent\wsl` unless you choose another one: `-DataLocation D:\ErezAgent` with `install.ps1`, or the **Data folder** field of the web installer. Choose a drive with at least 60 GB free. When you install again on a computer where ErezAgent's Linux environment already exists, the space its disk already uses counts as available: the installer warns about a low figure and continues.

**Docker Desktop on the same computer.** You can keep Docker Desktop and the programs it runs: ErezAgent's distribution is separate and has its own Docker Engine, and the installer checks first that the ports ErezAgent needs are free (it stops and names the port when Docker Desktop or another program holds 80 or 443). An ErezAgent installation that already runs on Docker Desktop keeps working as it is; see "An installation that already runs on Docker Desktop" below.

**Mac:** Install Docker Desktop from docker.com (Apple Silicon or Intel) and enable Docker Compose v2 in its settings. macOS 13 or newer.

The installers check the Docker engine itself: Docker Engine 24 or newer and Docker Compose 2.17 or newer. No particular Docker Desktop version number is required on a Mac.

### 2. Get the installer

```bash
curl -fLO https://downloads.erezagent.com/releases/<version>/erezagent-deploy-<version>.zip
unzip erezagent-deploy-<version>.zip
cd erezagent-deploy-<version>
```

On Windows, download `erezagent-deploy-<version>.zip` from the same folder (for example with `Invoke-WebRequest <address> -OutFile erezagent-deploy.zip`) and extract it to a folder on a drive of the computer, for example `C:\ErezAgent-Deploy` (`Expand-Archive erezagent-deploy.zip C:\ErezAgent-Deploy`). A folder on a network share cannot be used, because WSL must be able to read it.

### 3. Run the interactive installer

```bash
# Linux / Mac
chmod +x install.sh
./install.sh

# Windows (PowerShell as Administrator, in the extracted release folder)
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

On Windows, `install.ps1` first prepares the computer (see "Windows" under step 1), then runs the same installer as on Linux inside ErezAgent's distribution, in the same window. Useful options:

| Option | What it does |
|---|---|
| `-DataLocation D:\ErezAgent` | Keep ErezAgent's data in this folder (default `%ProgramData%\ErezAgent\wsl`); the drive needs at least 60 GB free |
| `-EnvFile C:\saved\.env` | Start from this settings file (see "Starting from an existing `.env`" below); a `.env` next to `install.ps1` is used the same way |
| `-NoExpose` | Do not make ErezAgent reachable from other devices on the network (otherwise you are asked; an unattended run makes it reachable) |
| `-RestartWhenNeeded` | Unattended: restart Windows by itself when turning on WSL needs it |
| `-PrepareOnly` | Prepare WSL and the distribution with Docker Engine, then stop without installing ErezAgent |
| `-NonInteractive -Yes` | Unattended: ask nothing and agree to the plan |
| `-AcceptEula -AcceptedBy "<name>"` | Unattended: accept the License Agreement for the person or company named (on Linux and Mac `--accept-eula --accepted-by "<name>"`); without it an unattended run stops before changing anything |
| `-ActivationCode <code>` | Connect the installation to the license you bought in the customer portal (license.erezagent.com) with its one-time activation code; on Linux and Mac use `bash install.sh --activation-code <code>`. The code is not shown in the output; you can also enter it later on the license screen |

On Windows the options are written with one dash, as in the table (`-SkipHardwareCheck`, not `--skip-hardware-check`). An option the script does not know stops it before anything is changed, and the message names the Windows spelling when you typed the Linux one; the same holds for `upgrade.ps1`, `rollback.ps1` and `harden-env.ps1`.

`install.ps1` ends with code 0 when it is done, 1 when it stopped with a message (and changed nothing more), 2 when an option was not recognized, and 3010 when Windows must restart first (the installation continues after the next sign-in).

**Accepting the License Agreement (v5.0.2).** Before anything is installed or recovered, every installer (`install.sh`, `install.ps1`, `setup.py` and the web installer) shows the License Agreement with its version and a link to read that exact version (`https://erezagent.com/docs/eula/<version>/`), and asks you to accept it: type `yes` in a terminal, or tick the box in the web installer. For an installation without a person at the screen, a provider adds `--accept-eula --accepted-by "<name>"` (Linux and Mac) or `-AcceptEula -AcceptedBy "<name>"` (Windows), naming the person or company that accepts. An unattended run without these options stops before changing anything and ends with code 2. The acceptance is written to `.env` (`EREZAGENT_EULA_ACCEPTED_VERSION`, `EREZAGENT_EULA_ACCEPTED_AT`, `EREZAGENT_EULA_ACCEPTED_BY`, `EREZAGENT_EULA_ACCEPTED_CHANNEL` and, from 5.0.4, `EREZAGENT_EULA_ACCEPTED_SHA256`, the fingerprint of the accepted text) and recorded by the application at its first start; the **License Agreement** section of **Settings** shows it.

The installer:
- Checks Docker, Docker Compose, hardware and port availability, and stops if another ErezAgent installation on the same Docker engine is found (see below)
- Asks for your API keys (have Step 2 keys ready)
- Generates secure random secrets (DB/Redis passwords, JWT signing key, API key, encryption key, sandbox and doc-renderer internal tokens)
- Writes a complete `.env` file and hardens its file permissions (on a re-run that keeps your existing `.env`, any newly introduced settings are appended with safe defaults and existing values are never changed, except the few the API refuses to start with: `LICENSE_MODE=dev`, `DISABLE_AUTH=true`, signing secrets under 32 characters or placeholders, and the vendor contact defaults of an earlier release, which become `billing@erezagent.com` and the customer portal)
- Pulls Docker images from GHCR (including the Android sandbox image -- see the Step 3 note above)
- Starts all containers
- Runs database migrations automatically
- Validates health of all services; if the API does not start, it prints the API's own reason

**Installing over an existing `.env`.** When the folder already holds a settings file, `install.sh`, `install.ps1`, `setup.py` and the web installer ask at the start: **1) Keep my settings and review them** (the default) or **2) Start over with a new file**. Keeping asks every question again with the value from your file as the answer: Enter keeps it, a new value replaces it, and a single `-` clears an optional one. Keys and tokens are shown only as `[set, ends in xxxx]`. Passwords and keys the installer generated (database, Redis, JWT, API key, credential encryption key, admin password, internal tokens, Grafana) are never asked and never replaced. Only the keys you changed are written, in place; comments, other keys, order and line endings stay, the file keeps owner-only permissions, and the summary names the changed keys only. `API_BASE_URL`, `ALLOWED_ORIGINS`, `VITE_OWNER_NAME`, `VAPID_EMAIL` and `ACME_EMAIL` follow the answer they come from only while the file still holds the value the installer derived from the old answer; a value you edited by hand is kept. Starting over saves the old file as `.env.backup-<date and time>`; credentials stored under its `CREDENTIAL_ENCRYPTION_KEY` cannot be read with a new key, so keep that copy. If this computer already holds the database volume of the Docker project, you must type the project name to start over (the database keeps the password it was created with). `bash install.sh --non-interactive` and `.\install.ps1 -NonInteractive` keep the existing file without asking. At the end the installer says the sign-in password is the `ADMIN_PASSWORD` line of `.env`; it is never printed.

**Another installation on the same Docker engine.** Before anything is changed, the installers look for an `erezagent_*` container (even a stopped one) of a different Docker project, or for another project's data volumes when this project has none. If one is found the installer stops, says what it found and offers three choices: run the installer from that installation's folder, remove it first (`docker compose down` in its folder, and remove its volumes only when you no longer need its data), or install on another computer or another Docker engine. Running an installer again over its own project is never blocked.

**Checks before anything starts.** The installer names any port it needs that another program is using (80 and 443, and the others ErezAgent publishes) and stops before changing anything. It needs at least 8 GB of RAM (16 GB recommended), 4 CPU cores and 60 GB of free disk space. The backup folder you choose is the folder backups really use, and the installation keeps its Docker project name (`COMPOSE_PROJECT_NAME` in `.env`), so a moved or renamed install folder never starts on empty data. The web installer also stops when an image cannot be downloaded, checks image signatures when `cosign` is installed, has a **Quit installer** button and writes a log file whose path it shows at the bottom of the page.

| Flag (support override) | Linux / macOS | Windows |
|---|---|---|
| Skip the RAM and CPU check | `--skip-hardware-check` | `-SkipHardwareCheck` |
| Skip the free-disk floor | `--force` | `-Force` |
| Skip the port check | `--skip-port-check` | `-SkipPortCheck` |
| Continue on an unsupported Windows version | n/a | `-AllowUnsupportedWindows` |

#### Starting from an existing `.env`

You can start an installation from a settings file you already have: the `.env` of an earlier installation, or one prepared for this computer. This works for a new installation and for a reinstall.

- **Windows:** give the file in the web installer's **Settings file to start from** field, or run `.\install.ps1 -EnvFile <path of the file>`, or put the file next to `install.ps1` as `.env`.
- **Linux and macOS:** copy the file as `.env` into the install folder before you run `install.sh`.

A copy is used; the original file is never changed. On a new installation (no ErezAgent data on that computer yet), every value the file sets is kept, and anything it leaves out or leaves blank is filled in, with new passwords and keys where needed. A file with no AI key starts in test mode (no real answers) until you add a key: set `ANTHROPIC_API_KEY` in `.env`, clear `MODEL_PROVIDER_OVERRIDE` and start the services again. On Windows the copy is also adapted to Linux: line endings, the version of this release, and a backup folder given as a Windows path such as `D:\Backups` (a folder on a network share is asked again). The file must be plain text in UTF-8; if Notepad saved it in another encoding, the installer says so (choose **Save as** with the encoding UTF-8). An installation that already holds data keeps its own passwords and keys; they are never replaced.

The settings file holds settings only. Users, connected apps, documents and everything made inside the app live in the database, so an installation started from a kept `.env` starts with empty data unless you restore a recovery point (see the Recovery Guide). The owner account is created again, an installed license is installed again, and a new trial period starts. Keep the `.env` of an installation whose data you may want back: its `CREDENTIAL_ENCRYPTION_KEY` is needed to read stored credentials.

#### Installers under a partner's name

A partner package can show its own product name in every installer. Before you run the installer, put a plain-text
file named `brand.env` into the release folder (beside `install.sh`, `install.ps1` and `docker-compose.yml`), or beside
the web installer program:

```
BRAND_NAME=Acme Operations
BRAND_SHORT_NAME=Acme
```

- The installer, the upgrade, rollback and recovery scripts and the web installer then use that name in their
  messages, questions and pages. `BRAND_SHORT_NAME` is optional.
- A name has at most 40 characters: letters A to Z, digits, spaces and `. _ + & -`, starting with a letter or digit.
  Any other value is not used; the installer says so once and keeps its own name. The file is only read, never run.
- Leave the file in the folder: upgrades keep it, and on Windows it is copied along into the Linux environment and the
  start-up task.
- Folder names, the Windows distribution and task names, Docker names and the settings in `.env` do not change.

The name inside the application is set in **Settings > Branding** after the installation.

#### Windows: how ErezAgent runs

- **Starting with Windows.** ErezAgent starts when Windows starts, through a scheduled task named **ErezAgent** that runs as the installing account and stores no password. The installer starts the task at once, so ErezAgent runs right after installation. It keeps the distribution running and starts it again if it stops. A Windows restart stops ErezAgent's database cleanly and keeps every saved change; the services come back by themselves, with no window to open.
- **Reaching it from other devices.** When you allow it (the default), Windows forwards ports 80 and 443 to ErezAgent and opens them in Windows Firewall for Domain and Private networks, and on Windows Server also for Public networks. On a laptop whose network is set to Public, set the network to Private in Windows Settings, or run `erezagent-host.ps1 expose on -PublicNetworks:$true`. `expose off` closes it again.
- **A local AI server on Windows.** When `.env` points a local AI server (Ollama, or Voicebox for voice) at `host.docker.internal`, ErezAgent forwards it from the distribution to that program on Windows by itself, and the program may keep listening on `127.0.0.1` only. Nothing else on your network can reach it through this forwarding.
- **Day-to-day commands.** In PowerShell as administrator, with the account that installed ErezAgent:

  ```powershell
  $erezagent = "$env:ProgramData\ErezAgent\bin\erezagent-host.ps1"
  & $erezagent status      # the distribution, Docker, the services, start with Windows and the ports
  & $erezagent restart     # also: start, stop
  & $erezagent expose on   # or: expose off
  ```

  To work with the services as on Linux, open the distribution: `wsl -d ErezAgent`, then `cd /opt/erezagent` and use `docker compose ps`, `docker compose logs api --tail=50` and the other commands of this guide.
- **Memory.** On a computer with 8 GB, Windows keeps part of the memory for itself and ErezAgent's Linux environment gets the rest (about 6 GB); the installer accepts that and shows a warning, because 16 GB gives the services more room. To give WSL more memory, raise `memory=` under `[wsl2]` in `.wslconfig` in your profile folder, then run `wsl --shutdown` in PowerShell (it stops every WSL distribution, Docker Desktop's included) or restart Windows.
- **Disk space.** ErezAgent's data, images and logs are kept in one virtual disk file (`ext4.vhdx`) in the data folder. That file grows as data is added and does not shrink by itself when data inside it is deleted; the space freed inside stays available to ErezAgent. The installer checks free space on the Windows drive that holds the data folder; keep that drive with room to spare, because the virtual disk can only grow as far as the drive allows.
- **A database in a container attached by hand.** If you attached a database container of your own to the data gateway's network (see "Data gateway for business databases"), attach it again after a reinstall.

#### An installation that already runs on Docker Desktop

An ErezAgent installation made earlier on Docker Desktop keeps working as it is. Upgrade it in place as before, from its install folder: `.\installer\upgrade.ps1 <version>`. Running `install.ps1` in its folder reviews its settings as before. The installer does not create a second installation next to it.

To move to the WSL installation instead, start from its `.env`:

1. Take a recovery point (Backup Center, Recovery) if you may want the data back, and keep a copy of its `.env` in a safe place.
2. In its install folder run `docker compose down`. This removes the containers and keeps the data volumes, so you can go back by running `docker compose up -d` there.
3. Run the new installer with the copy of `.env` (see "Starting from an existing `.env`"). The new installation starts with empty data unless you restore the recovery point.
4. When the new installation is accepted, remove the old data volumes. Whether to keep Docker Desktop is your choice.

#### Removing ErezAgent from a Windows computer

This deletes ErezAgent and all of its data on this computer. Take a recovery point first and keep its `.env` and your recovery key if you may want the data back. In PowerShell as administrator, with the account that installed ErezAgent:

```powershell
& "$env:ProgramData\ErezAgent\bin\erezagent-host.ps1" unregister   # start with Windows, port forwarding and firewall rules
wsl --unregister ErezAgent                                             # the distribution and its virtual disk (all data)
Remove-Item -Recurse -Force "$env:ProgramData\ErezAgent"               # the record of the installation and its tools
```

If you chose another data folder, delete it too once it is empty. WSL itself stays turned on, and other WSL distributions and Docker Desktop are not touched.

### 4. Configure SSL with Caddy (cloud deployments with a domain)

Make sure your domain already points to the server (Step 4 above). Then add to `.env`:

```env
DOMAIN=yourdomain.com
ACME_EMAIL=you@yourdomain.com
```

Start Caddy:
```bash
docker compose up -d caddy
```

Caddy requests a Let's Encrypt certificate automatically. Your app is available at `https://yourdomain.com` within seconds. See "Production Setup with SSL" below for the full Caddy configuration, including self-service venture custom domains.

### 5. Verify the deployment

```bash
# All containers healthy?
docker compose ps

# API responding?
curl http://localhost:8000/api/health
```

On a cold start the `api` container can take about two minutes to report healthy while it prepares the database
(its health-check grace period is 180 seconds), and the web wizard, `setup.py` and the rollback script wait for it. Run
`docker compose ps` again before assuming something is wrong.

Open `http://localhost:3000` (local) or `https://yourdomain.com` (cloud) and log in with `admin` / your `ADMIN_PASSWORD`.

### 6. Run first-time setup in the UI

1. Log in -> go to **Platform -> Connectors**.
2. Connect Telegram (for reminders, approvals and talking to your assistant): with `TELEGRAM_BOT_TOKEN` set, open **Settings**, **Assistant**, choose **Connect Telegram** and follow the steps (send `/link` and the code to your bot, then type the six-digit number it answers with).
3. Set up your **Company Foundation** -- see the dedicated section below. Every AI Executive Board deliberation reads it first.
4. Optionally import existing Markdown notes (for example a zipped Obsidian vault) on the Memory page: **Document Ingestion -> Notes folder (.zip)**.
5. Go to **Executive Office -> Command Center** and type your first goal.

---

## Production Setup with SSL

### Option A: Caddy (Automatic Let's Encrypt -- Recommended)

ErezAgent includes a Caddy reverse proxy service that handles TLS automatically.

**1. Set env vars in `.env`:**
```env
DOMAIN=your-domain.com
ACME_EMAIL=you@example.com
```

**2. Start Caddy:**
```bash
docker compose up -d caddy
```

Caddy requests a Let's Encrypt certificate automatically (HTTP-01 on port 80 or TLS-ALPN-01 on port 443, so keep both open). Your app is available at `https://your-domain.com` within seconds.

> **Phone app:** people install the Android app from Settings, **Mobile App** (see "The phone app on every installation" below) and enter `https://your-domain.com` as the server address on its sign-in screen.

#### The phone app on every installation (v4.114.0 and later)

Each installation offers the Android phone app of its own version at `https://<your address>/app/erezagent.apk`, with a small description at `/app/erezagent.json` (version, file size, SHA-256). Both are part of the frontend image, so an upgrade brings the matching app with it and nothing is downloaded from anywhere else. People open **Settings, Mobile App** in the web app: step 1 is a code to scan with the phone's camera to download the app; step 2 (since 5.3.0) is a code and a connect link that open the installed app with this server's address, which the person confirms before signing in. The link carries only the server address; the address can also be typed on the app's sign-in screen.

- **Nothing to configure.** The shipped Caddy file and the Helm chart already send `/app/` to the frontend. If you run your own reverse proxy or ingress, pass `/app/erezagent.apk` and `/app/erezagent.json` to the frontend unchanged, without a size limit on the response (the file is tens of megabytes).
- **The download is public on purpose**: a phone fetches it before anyone has signed in. It is the same app for every installation and holds none of your data, settings or keys. Only those two files exist under `/app/`; any other address there answers 404.
- **Checking the file.** The card shows the SHA-256 of the file. On a computer, `sha256sum erezagent.apk` (Linux), `shasum -a 256 erezagent.apk` (macOS) or `Get-FileHash -Algorithm SHA256 .\erezagent.apk` (Windows) must print the same value.
- **Updates.** Every version of the app is signed with the same key, so Android installs a new version over the previous one and the app keeps its data. After an upgrade, people download the app again from the card and install it.
- **When the card says the app is not included yet**, that version of ErezAgent shipped without it; a later update brings it. There is nothing to set on your side.
- **iPhone** is not available yet. The app connects over HTTPS only.
- The frontend image is larger by the size of the app (the card shows it). Since v4.118.0 it also carries the four getting-started videos (about 70 MB), which the web app plays from the installation itself. Since 5.3.0 the phone app plays the same files from `/videos/` on the installation it is signed in to instead of carrying its own copy, so the app file is about 70 MB smaller; a reverse proxy or ingress of your own passes `/videos/` to the frontend like the rest of the web app.

#### Self-service venture custom domains

The `Caddyfile` also configures Caddy's built-in **on-demand TLS** for any Host other than your own `DOMAIN` above: a global `on_demand_tls { ask http://api:8000/api/domains/tls-ask }` block plus one catch-all `:443 { tls { on_demand } }` site block. This is what makes per-venture self-service custom domains work (Ventures screen -> a venture's **Customer pages** panel -> "Your own web address" -- see `ADMIN_GUIDE.md`): the first real request for a venture's claimed hostname makes Caddy call the `tls-ask` endpoint, which only approves a certificate request when that hostname (a) has a real claim in the `venture_domains` table, (b) points to this installation -- since v4.121.0 this is recorded by the owner's Verify now and the worker's check, from the addresses the installation's own name (`DOMAIN`) resolves to, and the `tls-ask` endpoint itself makes no DNS lookup -- and (c) since v4.91.0 has a proven owner: the claim's DNS TXT record `_erezagent-challenge.<hostname>` = `erezagent-verify=<token>` was seen (the venture's Self-Service Domains card shows the exact record). The `tls-ask` endpoint decides from stored state only -- it never looks up DNS records, so an unproven claim is refused at once and Caddy never waits on DNS; the record is checked by the owner's Verify now and by the worker's check about every 30 minutes, after which the first visit to the domain gets its certificate. Several organizations can hold an unproven claim on the same name; the first to prove it owns it. A claim that was already active before v4.91.0 is accepted without the record and can be proven from the same card. An unclaimed, non-resolving or unproven hostname is always refused -- this endpoint is the real security boundary between an anonymous Host header and a real Let's Encrypt request, so if you ever re-point `on_demand_tls`'s `ask` URL (e.g. a non-default internal network layout), make sure it still reaches the real `api` container and nothing else. Your own single `DOMAIN` site block is matched first, exactly as before this feature existed.

Since v4.121.0 a venture's own name needs only a CNAME to the installation's public name (`DOMAIN`, or the host of `FRONTEND_URL` where `DOMAIN` is not a real name) and the TXT record; the installation finds its own address from that name. `PUBLIC_SERVER_IP` in `.env` is optional: set it only when your own name is behind the Cloudflare proxy, and the venture's page then shows an A record to that address. Without a public name and without `PUBLIC_SERVER_IP`, a domain claim is refused up front rather than accepted with nothing to verify against.

### Option B: Nginx Reverse Proxy

```bash
sudo apt install nginx certbot python3-certbot-nginx -y
```

Create `/etc/nginx/sites-available/erezagent`:

```nginx
server {
    listen 80;
    server_name your-domain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com;

    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;

    # Frontend (React)
    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # API
    location /api/ {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # SSE (real-time events) -- long-lived connections
    location /api/stream {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_http_version 1.1;
        proxy_set_header Connection '';
        proxy_buffering off;
        proxy_cache off;
        proxy_read_timeout 86400;
    }

    # Live voice conversation (WebSocket)
    location = /api/v1/voice/stream {
        proxy_pass http://localhost:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_buffering off;
        proxy_read_timeout 960s;
        proxy_send_timeout 960s;
    }
}
```

**Live voice conversation (v4.115.0).** Live voice conversation uses a WebSocket at `/api/v1/voice/stream`. A reverse proxy, load balancer or Kubernetes ingress of your own must pass the `Upgrade` and `Connection` headers for that address and allow a connection to stay open for at least 16 minutes (a conversation lasts up to 15 minutes). The shipped frontend configuration, the shipped Caddy file and the Helm chart with ingress-nginx already do this; another ingress controller needs its WebSocket setting for this path. Without it, nothing breaks: the app says live voice conversation is not available and uses recorded voice messages.

Enable and get a certificate:
```bash
sudo ln -s /etc/nginx/sites-available/erezagent /etc/nginx/sites-enabled/
sudo nginx -t
sudo certbot --nginx -d your-domain.com
sudo systemctl reload nginx
```

---

## Cloud VM Deployment

### AWS EC2

**Instance type:** `t3.xlarge` (4 vCPU, 16 GB RAM) for the Minimum tier; `m5.2xlarge` (8 vCPU, 32 GB
RAM) for Recommended. See the server-spec table above for what each tier is actually sized for.

**Security Groups:**
- Inbound 22 (SSH) from your IP only
- Inbound 80 (HTTP) from anywhere
- Inbound 443 (HTTPS) from anywhere
- All outbound allowed

```bash
ssh -i your-key.pem ubuntu@YOUR_EC2_IP

# Install Docker: get the installer (Step 2 above), then let it install Docker Engine
# from Docker's official package repository after it shows the plan and asks
bash install.sh --install-docker
sudo usermod -aG docker ubuntu

# A swap file is still good practice as a safety margin against a burst
# above the sized-for tier, even though it's no longer load-bearing at
# these instance sizes.
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# Then follow "Deployment -- Step by Step" above
```

### Azure VM

**Size:** `Standard_D4s_v5` (4 vCPU, 16 GB RAM) for the Minimum tier; `Standard_D8s_v5` (8 vCPU,
32 GB RAM) for Recommended.

**Network Security Group rules:** allow 22 (SSH), 80 (HTTP), 443 (HTTPS) inbound.

Steps are identical to EC2 -- Docker install, then the standard deployment steps above.

### DigitalOcean / Hetzner

An 8 GB Droplet or Hetzner CX32 covers the Minimum tier; a 16 GB Droplet or Hetzner CCX33 covers
Recommended. Install Docker, then follow "Deployment -- Step by Step" above.

---

## Post-Deploy Setup

Once ErezAgent is running and healthy, complete these two setup tasks before putting it in front of real use.

### Company Foundation Setup

Company Foundation is the identity and direction layer of ErezAgent. It consists of two records that every AI Executive Board deliberation reads **before** reasoning:

- **Company Constitution** -- your company's invariant identity: who you are, what you stand for, what the board must never violate.
- **Active Mission** -- your highest-priority goal right now, with a measurable target, deadline, and key results.

These records are **per-tenant** (per installation). They ship empty. You set them up after deployment.

#### Why this matters

Every time you run a Goal Command or the CEO convenes the board, the system prepends the full Company Foundation block to the deliberation prompt. The board sees your company's identity statement first, then the constitution, then the mission -- before any analysis begins. Every recommendation is grounded in your company's stated values, non-negotiables, and current strategic direction. Without a constitution, the board operates on generic principles. Without an active mission, it cannot calibrate recommendations toward your current goal.

#### Option A: Set during the Web Installer Wizard (Step 8)

The installer wizard includes a dedicated **Company Foundation** step (Step 8) after health check.

1. Complete Steps 1-7 (Docker, License, AI & Owner, Secrets, .env, Launch, Health).
2. The wizard opens the Company Foundation step.
3. Fill in two tabs:

**Constitution tab** -- required fields: Company Name; Company Identity (one sentence -- e.g. "ErezAgent is an AI Company Operating System that enables organizations to think, decide, execute, learn, and grow through coordinated artificial intelligence."); Tagline; Long-Term Vision; Value Proposition; Target Market; Business Model; Competitive Moat; Core Values (3-7); Non-Negotiables (5-10 ethical boundaries the board must never violate); Additional Context (optional raw text that appears verbatim in every deliberation).

**Mission tab** -- required fields: Mission Headline (e.g. "Reach $60k ARR by end of Q3 2026"); Context; Primary Metric; Target Value; Deadline; Key Results (3-5); Constraints (e.g. "Solo founder -- no hiring before $30k ARR").

4. Click **Seed Foundation**. The wizard `POST`s to `/api/company-foundation/seed` using your API key. This is idempotent -- running it again on an already-seeded system is a no-op.
5. To skip setup during install, click **Skip** -- you can set up Company Foundation from the app at any time.

#### Option B: Set from the ErezAgent UI (after install)

Navigate to **Company Foundation** in the left sidebar (under Strategy & Governance). Three tabs:

- **Constitution tab** -- click **Add Constitution** if none exists. To update an existing one, click **Amend Constitution**, which creates a new version and supersedes the old one (preserving history). Only one constitution can be `active` at a time per tenant; use the **History** button to view previous versions.
- **Active Mission tab** -- click **Set Mission** if none is active. Click **Achieved** to archive a completed mission and open a new one. Click **Pivot** to record the reason, archive the current mission, and start a new one immediately.
- **Board Preview tab** -- shows exactly what the Executive Board reads at the start of every deliberation; use it to verify formatting before running Goal Commands.

If no active constitution exists, amber warning banners appear throughout the Company Foundation page.

#### Option C: Set via API (programmatic / CI deployment)

```bash
curl -X POST https://your-domain.com/api/company-foundation/seed \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: your-erezagent-api-key" \
  -d '{
    "constitution": {
      "company_name": "Acme Corp",
      "company_identity": "Acme Corp is a platform for...",
      "tagline": "Build faster with AI",
      "long_term_vision": "...",
      "core_values": ["Quality", "Customer First"],
      "non_negotiables": ["Never deceive customers"],
      "raw_text": "Decision Principles:\n1. Evidence over opinion..."
    },
    "mission": {
      "headline": "Reach $100k ARR by Q4 2026",
      "primary_metric": "ARR",
      "target_value": "$100,000",
      "deadline": "2026-12-31",
      "key_results": ["20 paying customers", "NPS >= 40"]
    }
  }'
```

Response if seeded: `{"seeded": true}`. Response if already seeded: `{"seeded": false, "reason": "already_seeded"}`.

#### Multi-business / multi-tenant deployments

ErezAgent supports multiple tenants on a single installation (for MSP and enterprise use cases). Each tenant has its **own** completely independent Company Constitution and Active Mission -- RLS enforces isolation at the database level, so one tenant never sees another's foundation data. Each tenant sets up their own constitution and mission via the UI or API; the Executive Board always reads only the active records for the current tenant's session. The installer seed endpoint is intended for the primary (first) tenant -- additional tenants configure their foundation from the ErezAgent UI after their accounts are created.

#### Mission lifecycle

| Status | Meaning |
|---|---|
| `draft` | Created but not yet active |
| `active` | Current highest-priority goal; injected into every board deliberation |
| `achieved` | Mission was accomplished; recorded as a win |
| `pivoted` | Strategy changed; reason recorded; new mission created |
| `abandoned` | Discontinued without completion |

When you mark a mission **Achieved**, the board stops receiving it in deliberations. Create a new mission immediately to keep the board directionally grounded.

### Department / Cost Center Setup

Departments let you group agents under a real cost center with its own monthly budget, alert threshold, and chargeback reporting. This is optional -- skip it if you don't need per-department budget attribution.

```bash
# Create a department (use your Bearer token from /api/auth/login)
curl -X POST https://your-domain/api/departments \
  -H "Authorization: Bearer YOUR_JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "AI Engineering",
    "cost_center_code": "ENG-AI",
    "budget_monthly_usd": 500,
    "alert_threshold_pct": 80
  }'

# Assign an agent to the department
curl -X POST https://your-domain/api/departments/{DEPT_ID}/assign-agent \
  -H "Authorization: Bearer YOUR_JWT" \
  -d '{"agent_id": "AGENT_UUID"}'
```

**Viewing budget utilization:**
```bash
GET https://your-domain/api/departments/budget-status
# Returns: all departments with spend_usd, budget_monthly_usd, budget_utilization_pct, budget_status
```

**Generating chargeback reports:**
```bash
GET https://your-domain/api/value-intelligence/chargeback?period=30d
# Returns: per-department gross_cost_usd, total_savings_usd, net_cost_usd, cache_hit_rate_pct
# Plus summary: total_gross_cost_usd, total_savings_usd, total_net_cost_usd, department_count
```

The chargeback endpoint is also visible in the **Value Intelligence** page (scroll to the Chargeback section at the bottom).

---

## Multi-Tenant (Row-Level Security)

Multi-tenant isolation is real, automatic, and requires no license tier or configuration flag -- a default tenant is seeded from the first owner user on migration, and PostgreSQL Row-Level Security enforces isolation at the database row level from that point on. There is no `MULTI_TENANT_MODE` env var and no per-tenant schema prefix -- isolation is row-level, not schema-level.

### How it works

`TenantContextMiddleware` extracts `tenant_id` from the JWT on every request and sets `app.current_tenant_id` as a session-scoped PostgreSQL config value (`deps.py::get_tenant_session`). RLS policies now cover 300+ tables across the schema (this section originally listed a fixed 12-table set from the platform's early build -- long since superseded release over release as new features shipped, each with its own tenant-scoped tables and RLS policy from creation) -- every one filters queries against that value automatically, so a request for one tenant's data structurally cannot see another's. Workers and migrations run with a null setting and get full access via each policy's null-context clause. A schema-wide invariant test (`test_rls_schema_invariant.py`) enforces that every table with a `tenant_id` column has RLS forced, not just enabled, so this can't silently regress table-by-table.

### Verify RLS is active

```bash
curl -H "Authorization: Bearer $JWT" https://your-domain/api/tenants/rls-status
```

Platform-owner-only diagnostic: lists every table with its `rowsecurity` status from `pg_tables`, plus any table that has a `tenant_id` column but no RLS policy. Tenant metadata itself is managed via `GET`/`PATCH /api/tenants/current` (name, settings) -- see `ADMIN_GUIDE.md`'s "Tenants & Multi-Tenancy RLS" section for the full endpoint reference.

---

## License Installation

A license reaches an installation in one of two ways. Neither needs a restart.

**Online (recommended, since v4.120.0).** Buy or renew in the customer portal at `https://license.erezagent.com`; you
receive a one-time activation code. Give it to the installer (`bash install.sh --activation-code <code>`,
`.\install.ps1 -ActivationCode <code>`, or the web installer's "Activation code" field), or after installation open
**Settings > License and installation**, choose **Connect with a code** and enter it. The installation then checks its
license about once a day and receives a renewed or changed license by itself. It needs outbound HTTPS to
`license.erezagent.com` (see "Outbound addresses").

- **Offline for a while.** An online license keeps working for 30 days after the last successful check. Then the owner
  sees notices for 30 more days. After that the installation runs in limited mode: reading, exports, backups and
  recovery keep working, while new work (AI work, sends, automations, schedules and connectors) waits. Inbound webhooks
  and customer pages are still recorded. The next successful check ends limited mode at once.
- **Moving a license.** To move a license to another computer, choose **Deactivate this installation** on the old one
  (you type the last 8 characters of the installation id), then connect the new one with a new code from the portal.
  After a recovery to a new machine the same license keeps working; do not deactivate the old copy then, switch it off.

**With a license file** (a site without internet, or a license file you already have). Set `LICENSE_SYNC=off` for a
site that must never contact the license server. A license file loaded before v4.120.0 keeps working. To get a file for
an installation, open **Settings > License and installation > Request a license file**, send the request to your vendor
and install the file you receive:

1. Log in and go to **Settings -> Platform License**.
2. Click **Enter License Key**, then paste the signed license JSON you received. Only an owner can do this.
3. Click **Activate**. This calls `POST /api/trial/upgrade`: the signature is checked first, and a forged, edited, unsigned or expired file is refused with a message and nothing is saved. A valid license takes effect immediately, without a restart, and is recorded in the audit log. After that the trial screen no longer appears, and every feature area and the limits in the license apply.
4. Verify:
   ```bash
   curl http://localhost:8000/api/system/license
   ```

This same flow also clears an expired-trial lockout (`HTTP 423`) -- the same "paste your license JSON" screen appears automatically when a trial expires. When an installed license itself ends, the installation runs in limited mode and the screen says why (ended, revoked, suspended, moved, deactivated or damaged); a renewed license -- online or a new file -- ends it. A trial that has ended keeps the full lock until a license is installed.

### Advanced: file-based licensing (`LICENSE_MODE=local`)

For deployments that should never run through the trial gate at all (for example, a pre-licensed customer rollout), set:

```env
LICENSE_MODE=local
LICENSE_FILE_PATH=/app/license/local.json
LICENSE_PUBLIC_KEY=<optional: the Ed25519 public key PEM of a different issuer>
```

The default install does not bind-mount a host directory to `/app/license` inside the `api` container, so you must add one yourself -- create a `docker-compose.override.yml` alongside your `docker-compose.yml`:

```yaml
services:
  api:
    volumes:
      - ./licenses:/app/license:ro
```

`LICENSE_PUBLIC_KEY` already holds the vendor public key (the same key is built into the images), and a blank value behaves the same, so leave it alone unless you trust a different issuer; the install and upgrade scripts fill a blank value and never overwrite one you set. Place your signed `.license.json` file at `./licenses/local.json` on the host, then:

```bash
docker compose up -d api
curl http://localhost:8000/api/system/license
```

With this read-only mount the license comes only from the file, so set `LICENSE_SYNC=off` as well.

`LICENSE_MODE=evaluation` is the built-in default. `LICENSE_MODE=dev` skips license/trial enforcement entirely -- intended for a development machine only, and never written by an installer or an upgrade.

### Plan & Billing (self-service)

**Settings -> Plan & Billing** shows your usage against your limits and the source of your entitlement (license, subscription, trial, or the platform-owner instance). On a subscription install it also lets you upgrade or downgrade, switch between monthly/annual/lifetime billing, add add-ons (pending until payment is recorded) and redeem promo codes; on a licensed install, capacity and add-ons come from your license and are changed by your vendor through an updated license. How you bill your own customers (metering or a payment gateway, usage statements and invoice drafts) is covered in the Admin Guide, section 11. The installer's "Initial Plan" prompt only sets a starting preference -- it never limits your trial and can be changed at any time from this screen.

Since v4.107.0 each plan also sets the assistant's limits: routines switched on at the same time (Starter 5, Builder 20, Agency 75, Business 200, Business Plus unlimited), browser tasks a month (5 / 60 / 200 / 600 / unlimited) and MCP servers (3 / 10 / 30 / unlimited / unlimited; the built-in browser server is not counted). The Canva connector is included from Builder up. The personal assistant, phone app, Telegram and voice are in every plan. Add-ons: +10 routines and +50 browser tasks a month. A trial includes everything at Business Plus level. Nothing changes for a subscription bought before this version.

Since v4.107.1 the checkout asks for the buyer's country when you buy a plan, move to a larger plan or buy an add-on. Plan prices stay listed in US dollars. For Israel the price is shown and charged in shekels (the dollar price at the exchange rate the installation refreshes every day, rounded to a whole shekel) with Israeli VAT as its own line, and you see the total, the rate and its date before paying; any other country pays in US dollars without Israeli VAT. A subscription keeps the currency of its first payment, and a subscription from before this version stays in dollars. The VAT rate is 18% until the platform owner changes it under Licensing > Plans. Stripe, PayPal and Rapyd take shekel payments for plans. Billing documents remain usage statements and invoice drafts, not tax invoices.

---

## Recovery and disaster recovery (v4.106.0)

Backups used to stop at a folder on the same machine. From v4.106.0 an installation can be rebuilt on a new machine from an encrypted **recovery point** kept somewhere else. Owner-facing steps: `docs/RECOVERY_GUIDE.md`.

- **Destination.** Add an S3-compatible bucket (Amazon S3, **Cloudflare R2** by account ID and jurisdiction, or any other service by custom endpoint; HTTPS only) or an external folder in **Backup Center, Recovery**. Cloudflare R2 steps (bucket, `Object Read & Write` token limited to the bucket, optional bucket lock rule on `erezagent/`) are in `docs/RECOVERY_GUIDE.md` section 3.1. A recovery on a new machine (`install.sh --recover`, `install.ps1 -Recover`, the web installer) offers Cloudflare R2 as its own choice. For a folder, set `RECOVERY_EXTERNAL_PATH` in `.env` to the host path of a second disk, a USB drive or a mounted network share (default `./backups-external`); it is mounted into the api and worker at `/backups-external`. NFS is mounted on the host, never by the application. The installer asks for the external folder (`install.sh`, `install.ps1`) and the web installer's backup step points to the Recovery tab.
- **Recovery key.** The owner creates it in the same tab; it is shown once with a Recovery Sheet and never stored. Without it the points cannot be read.
- **What a point holds.** Database, vault, repos, generated assets, licenses, install state (`VERSION`, `docker-compose.override.yml`, edited `infrastructure/` files, the image digests) and a secrets bundle, each encrypted on the machine. The host `./install-state` folder is refreshed by the install and upgrade scripts and mounted read-only at `/install-state`.
- **Upgrade and rollback.** `upgrade.sh` / `upgrade.ps1` and `rollback.sh` / `rollback.ps1` take a safety recovery point first and stop if it cannot be taken (`--skip-recovery-point` / `-SkipRecoveryPoint` to decline; the rollback still writes its own `pg_dump`).
- **Recover on a new machine.** `bash install.sh --recover`, `.\install.ps1 -Recover`, or **Recover an existing environment** in the web installer (`/api/wizard/recover/*`). On Windows, `install.ps1 -Recover` and the web installer first prepare the computer as for a new installation (WSL 2 and ErezAgent's distribution with Docker Engine) and then run the recovery inside the distribution; the unattended `EREZAGENT_RECOVER_*` values below are passed in, and a folder given as a Windows path is used through WSL. Needs Docker answering, free disk for the downloaded point, the destination and the recovery key; it installs the release the point was made on, restores the database before the application starts and leaves the installation on **hold** until the owner has reviewed what may already have happened. For an unattended run (for example the recovery drill) set `EREZAGENT_RECOVER_MODE`, `EREZAGENT_RECOVER_DEST_KIND` (`s3` or `folder`), the `EREZAGENT_RECOVER_S3_*` or `EREZAGENT_RECOVER_FOLDER` values, `EREZAGENT_RECOVER_KEY`, `EREZAGENT_RECOVER_POINT` and this machine's `EREZAGENT_RECOVER_DOMAIN`, `_API_PORT`, `_FRONTEND_PORT` and `_BACKUP_PATH`; `EREZAGENT_RECOVER_ALLOW_INSECURE_S3=1` allows plain HTTP to a local test endpoint only. A recovery key or bucket secret typed on screen is held in memory, passed to the one-shot container through its environment and never written to disk.
- **Settings.** `RECOVERY_DEFAULT_INTERVAL_HOURS`, `RECOVERY_MIN_INTERVAL_HOURS`, `RECOVERY_RESTORE_TEST_INTERVAL_DAYS`, `RECOVERY_REQUIRE_OFFDEVICE`, `RECOVERY_PRE_CHANGE_KEEP_DAYS`, `RECOVERY_QUIESCE_TIMEOUT_SECONDS`, `RECOVERY_EXTERNAL_PATH`. On Kubernetes they are Helm `configMap` values; the recover installers target Docker Compose installations, and a Kubernetes recovery is not covered by this release.
- **Images and signatures.** `installer/images-manifest.json` carries the image digests and the alembic head once the release job has run `tools/fill_image_digests.py`. The release job's `sign-images` step signs every pushed image by digest with the `COSIGN_PRIVATE_KEY` secret, only when that secret exists; `installer/cosign.pub` is published only when the images were signed in the same run and `cosign verify --key` has just succeeded against every pushed image. From v4.120.0 every release also publishes a signed build list (`build.json` in the release folder): each image with its digest and each Setup program with its SHA-256, signed by the build server with a key whose public half is part of the signed installer files. After the download, the install, upgrade and recover scripts and the web installer compare every image on the computer with that list and stop, before anything starts, when the list cannot be read or checked or when an image differs. For a release older than 4.120.0 there is no list and the installers print a loud warning that the images were not verified. The recovery tool image is verified (signature when a key is published, digest from the manifest when one is recorded) before any container receives the recovery key or the bucket secret.
- **Rollback below the recovery release.** `rollback.sh` / `rollback.ps1` refuse to go below the recovery release (v4.106.0) while a recovery hold or fence, a recovery key record, a recovery point or a stored copy exists, and print exactly what would be lost; `--force-discard-recovery-state` (`-ForceDiscardRecoveryState`) accepts the loss. When the api is not running no recovery point can be taken first: the script says so and asks for a second confirmation, and an unattended run (`--yes`) also needs `--skip-recovery-point`.
- **Unattended recovery variables.** `EREZAGENT_RECOVER_CA_BUNDLE` is a PEM file for an HTTPS store with a private certificate authority. `SENDGRID_API_URL` is an application setting that only the recovery drill changes.
- **Releasing without the drill.** The release build retries a failed recovery drill once and then does not promote; the manual workflow `publish-release-override.yml` is the only other way and needs the box ticked and a written reason of at least 20 characters, which goes into the private release notes.
- **Not covered.** Redis contents, Caddy certificates (re-issued), observability data, host-side Ollama models, the Docker volumes of projects of other workspaces, a database container with no volume and unnamed volumes. The named Docker volumes of the home workspace's deployed projects are copied (the sandbox executor must be running and its helper image present); `install.sh --recover` / `install.ps1 -Recover` put the data back after the stack is up and never start a project.

## Backup Strategy

The archive backups of Backup Center (below) keep working and stay restorable. Backups are managed by ErezAgent itself, not an external cron job -- open **Backup Center** in the sidebar for full management:

- **Overview** -- last backup status, total jobs, storage used, failed count.
- **Jobs tab** -- every backup job with status; a completed/verified job shows a **RESTORE** button with a dry-run option (validates the archive without writing data).
- **Repositories tab** -- add backup repositories: a local path or an S3-compatible bucket.
- **Schedule tab** -- create backup schedules with preset cron expressions (daily / 6h / weekly / monthly) or a custom cron, backed by the real `backup_policies` table. A background job checks every 5 minutes for policies that are due and runs them -- no host-level `crontab` entry is needed.

**Settings -> Backup & Restore** gives quick access to the 10 most recent jobs, an inline **Restore** button, and a **Backup Now** button for an immediate full backup.

A full backup archive bundles your database, document vault, config, project repos, issued customer-license records (platform-owner installations) and every generated-asset directory (creative assets, generated documents, persona avatars) into one artifact -- there is nothing to configure separately to cover those. A license pasted in Settings -> Platform License is stored in its own volume (`licensedata`); the full backup archives it too and a restore puts it back, but keep the license file you received as well. Backup archives are not encrypted by the application (`BACKUP_ENCRYPTION_PASSPHRASE` is reserved and nothing reads it), so protect the backup location.

### Data retention

A daily maintenance job (04:00 UTC) removes aged operational data in batches: events after 90 days (`EVENT_RETENTION_DAYS`), audit logs after 730 days (`AUDIT_LOG_RETENTION_DAYS`), dismissed or rejected attention signals after 30 days, and email events after 1 year; contact emails on closed deals are anonymized after 6 months (closed lost) or 1 year (closed won). Rows are deleted in batches of `RETENTION_DELETE_BATCH_SIZE` (default 5000), and **only after a backup completed within the last `RETENTION_REQUIRE_BACKUP_WITHIN_HOURS` (default 48)**. If there is no recent backup, the run is skipped and an attention signal asks you to run one. If you take backups outside ErezAgent, mark backups as managed externally in Backup Center so the job is not skipped. The same job also removes log tables after their own windows: model calls, token usage and skill invocations after 400 days, workflow runs, agent task runs and agent conversation messages after 365 days, and execution runs, orchestration runs and security and auth logs under the audit window; resolved decision records, reviews and outcomes are removed after three years, sign-in attempts for unknown users and provider-report snapshots after 90 days, and stored files of outside work that nothing refers to once they are over a day old; for the first 7 days after the job first reaches the log-table step, and again for the decision data and outside-work files, it only reports what it would delete. Tasks, approvals and financial records (usage ledger, statements, invoices, payments, revenue events) are not purged by this job. A separate daily job (03:40 UTC) deletes uploaded Business Twin source files and their extracted text `TWIN_SOURCE_RETENTION_DAYS` days (default 90; `0` keeps them) after a bundle finishes; the evidence quotes kept with the model are not removed.

### Manual backup commands

```bash
# Trigger a backup via API
curl -X POST http://localhost:8000/api/backups/trigger \
  -H "Authorization: Bearer $EREZAGENT_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"backup_type": "full"}'

# Restore from a specific job (dry-run first). A restore needs a signed-in owner
# account (a login token from /api/auth/login); the static API key is refused.
curl -X POST http://localhost:8000/api/backups/<job_id>/restore \
  -H "Authorization: Bearer $JWT" \
  -H "Content-Type: application/json" \
  -d '{"dry_run": true}'

# Then without dry_run to actually restore
curl -X POST http://localhost:8000/api/backups/<job_id>/restore \
  -H "Authorization: Bearer $JWT" \
  -H "Content-Type: application/json" \
  -d '{"dry_run": false}'
```

If the restore would overwrite data created since the backup, the response has `needs_confirmation: true` with the differences; repeat the call with `"force": true` once you have reviewed them. A backup with no stored checksum is restored only with `"allow_unverified": true`.

### S3 backup repository (archives, legacy)

Prefer the S3-compatible destination of the Recovery tab (custom endpoint, credentials stored encrypted in the database, per-copy verification). The environment settings below remain an installer fallback for archive backups:
```env
BACKUP_S3_BUCKET=my-erezagent-backups
BACKUP_S3_REGION=us-east-1
BACKUP_S3_ACCESS_KEY=...
BACKUP_S3_SECRET_KEY=...
```

### NFS backup repository (removed)

The application cannot mount a share (the container has no `mount` and no `nfs-common`). Mount the share on the host and point `RECOVERY_EXTERNAL_PATH` at it. A legacy NFS repository is shown as deprecated and an `nfs://` archive as unreachable. The `BACKUP_NFS_*` settings no longer exist; an old `.env` that still carries them loads, and they have no effect.

### Recovery key, signing and the installers (v4.106.0)

Every recovery point is signed with the installation's own Ed25519 key, and a recovery on a new machine accepts a point only if the signer's MAC verifies under the recovery key you type; a point that is unsigned or signed by someone else stops the recovery with "This recovery point was not written by your installation" (`recover` exit code 13), and the installer never falls back to an older point by itself. The `.env` the recovery writes quotes values so that docker compose and the application read the same value (a bare value, single quotes for `$`, ` #`, edge spaces; double quotes with `$$` for a value holding a single quote). The shell installer passes the API key to `curl` on standard input, not on the command line. The database component is replayed only after a statement allow-list check (`recovery_dump_validator.py`); a statement outside the list stops the recovery before anything is replayed. If the key was replaced after the point you recovered, the installer output and the Recovery Report say so. `urllib3` is pinned beside `boto3` in the api and worker images.

---

## Updating ErezAgent

**The upgrade scripts keep themselves current (v4.94.3 and later).** `upgrade.sh` and `upgrade.ps1` compare their own version with the version you ask for. When they are older, they download the installer archive of that release, refresh the `installer/` and `lib/` folders, `docker-compose.yml`, `install.sh` and `install.ps1`, and continue with the new script. What they replace is kept in `installer.backup-<UTC time>/`. `.env`, `docker-compose.override.yml`, backups, licenses and data are never touched, so put your own compose settings in `docker-compose.override.yml`. If the release cannot be fetched, the script stops before changing anything and says what to do. `--skip-self-update` / `-SkipSelfUpdate` continues with the folder as it is.

**Where the archive comes from (v4.120.0 and later).** The scripts read `manifest.json` in the release folder `https://downloads.erezagent.com/releases/<version>/` first. It is the release information signed by the vendor, and the scripts use it only when its signature checks out against the release keys they carry; it names the archive `erezagent-deploy-<version>.zip` and its SHA-256, and a download with any other content is refused. Checking the signature needs OpenSSL 3 (on Linux `openssl version` shows it; on Rocky Linux, AlmaLinux and RHEL 8, which keep OpenSSL 1.1.1, `sudo dnf install epel-release openssl3` adds it beside the system's copy and the scripts use `openssl3` by themselves; on Windows the copy that comes with Git for Windows is found by itself) and, on Linux and macOS, `python3`. Without internet access, or without OpenSSL 3, download `erezagent-deploy-<version>.zip` yourself from that folder and set `EREZAGENT_DEPLOY_ARCHIVE` to its path before running the script. `EREZAGENT_DEPLOY_ARCHIVE_URL` points the download at an address you host (an internal mirror); the signed manifest is not read then.

**Two checks before and after the download (v4.120.0 and later).**

- *Withdrawn versions.* Before an installation or an upgrade changes anything, the scripts and the web installer read the vendor's signed list of withdrawn versions from `https://downloads.erezagent.com/releases/withdrawn.json`. A version on it is not installed: the script says "Version <version> was withdrawn and is no longer installed. Choose a later version." and changes nothing. When the list cannot be read, the script stops as well and says so; check that the computer can reach `downloads.erezagent.com` and run the same command again. With `EREZAGENT_DEPLOY_ARCHIVE` or `EREZAGENT_DEPLOY_ARCHIVE_URL` set (a machine without access), an unreachable list is a warning and the run continues. A rollback and a recovery never wait for this list.
- *The images.* After the images are downloaded, each one is compared with the signed build list of the release (`build.json` in the release folder). When the list cannot be read or one image differs, the script stops before any service is started and names the image; nothing running was changed. On a machine that cannot reach `downloads.erezagent.com`, download `build.json` from the release folder on a computer that can, copy it over and set `EREZAGENT_DEPLOY_BUILD_LIST` to its path; its signature is checked the same way. Do not work around a mismatch: download again, and if it stays, ask your provider.

**Upgrading to version 5.3.0.** Version 5.3.0 installs over v4.119.0 or newer. Three database updates run by themselves and add no business rows; System Health then shows migration head 737. There is no new setting and nothing to edit. After the upgrade, people download the phone app again from **Settings > Mobile App** and install it over the current one; it keeps its data. A partner phone app must be built again with 5.3.0 and uploaded: a partner app built for an earlier version is not accepted, and the app uploaded before stays offered until the new build is uploaded. The first Android build of a mobile project after the upgrade may prepare the updated build environment once, so it can take longer.

**Upgrading to version 5.2.0.** Version 5.2.0 installs over v4.119.0 or newer. Two database updates run by themselves; System Health then shows migration head 734. Nothing needs to be edited. `EREZAGENT_INSTALL_DATE` is no longer used; it can stay in `.env` and is ignored. An installation whose free trial already ended before the upgrade opens in limited mode: its data stays readable and exportable, and full use returns when a license is entered. The first project task after the upgrade prepares the updated build environment once.

**Upgrading to version 5.1.0.** Version 5.1.0 installs over v4.119.0 or newer. Six database updates run by themselves; System Health then shows migration head 732. The upgrade scripts and the web installer add one optional setting, `COMPANY_MARKET`, empty; on Kubernetes it is the optional value `configMap.COMPANY_MARKET`. The installation fetches the signed reference figures from `downloads.erezagent.com` once a day, the address it already uses to check for updates.

**Upgrading to version 5.0.4.** Version 5.0.4 installs over v4.119.0 or newer. It adds two database updates (System Health shows migration head 726) and the setting `EREZAGENT_EULA_ACCEPTED_SHA256`, which the upgrade scripts and the web installer add on their own. If the License Agreement has not been accepted for the installation yet, the instance administrator accepts it once after the upgrade; until then their changes are paused and everyone else keeps working. Upgrading from 5.0.3 is recommended.

**Upgrading to version 5.0.3.** Version 5.0.3 installs over v4.119.0 or newer, like 5.0.2, with no database update and no new setting; System Health keeps showing migration head 724. Nothing changes in how the product works, so upgrading from 5.0.2 is optional.

**Upgrading to version 5.0.2.** Version 5.0.2 installs over v4.119.0 or newer, like 5.0.0. Two database updates run by themselves; they add no business rows and a rollback undoes them, and System Health then shows migration head 724. No setting needs to change: the upgrade adds the four `.env` keys of the License Agreement acceptance empty, and only a new installation or a recovery fills them in. After the upgrade the system administrator of the installation is asked once, in the web app or the phone app, to accept the License Agreement; everyone else sees a short notice and keeps working.

**Upgrading to version 5.0.1.** Version 5.0.1 installs over v4.119.0 or newer, like 5.0.0, with no database update and no new setting. On Windows, a computer with 8 GB of memory that stopped at the memory check installs with the 5.0.1 package; if it stopped before, download the new package and run `install.ps1` again (with `-EnvFile` when you start from a saved `.env`).

**Upgrading to version 5.0.0.** Version 5.0.0 installs over v4.119.0 or newer. An installation on an older version is refused before anything changes, with the message "v5.0.0 can be installed over v4.119.0 or newer": upgrade it to the latest 4.121 release first (the steps below), then to 5.0.0.

**Upgrading from v4.119.x or earlier.** The scripts of those versions look for the release in a place that customers cannot reach, and **Settings > System Updates** of those versions does not announce v4.120.0. Upgrade with one command that tells the older script where the release is. The script downloads the release, keeps the installer files it replaces in a folder named `installer.backup-<time>`, and continues with the upgrade script of v4.120.0, which takes the recovery point and upgrades as usual. A trial keeps its remaining days, and a license you have keeps working.

On Linux and macOS, in the install folder (the one that holds `.env` and `docker-compose.yml`, by default `/opt/erezagent`):

```bash
cd /opt/erezagent
sudo EREZAGENT_DEPLOY_ARCHIVE_URL=https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip bash installer/upgrade.sh 4.120.0
```

(Leave out `sudo` when you normally run the upgrade without it.)

On Windows, in PowerShell as administrator, in the folder you installed from (the one that holds `installer\upgrade.ps1`):

```powershell
$env:EREZAGENT_DEPLOY_ARCHIVE_URL = "https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip"
.\installer\upgrade.ps1 4.120.0
```

On a computer that cannot reach `downloads.erezagent.com`, download `erezagent-deploy-4.120.0.zip` on another computer, copy it over and name the file instead of the address: `sudo EREZAGENT_DEPLOY_ARCHIVE=/path/to/erezagent-deploy-4.120.0.zip bash installer/upgrade.sh 4.120.0`, or on Windows `$env:EREZAGENT_DEPLOY_ARCHIVE = "C:\path\to\erezagent-deploy-4.120.0.zip"` before the same `upgrade.ps1` command.

When the upgrade stops before it changed anything, it puts the earlier installer files back and says why; correct that and run the same command again. From v4.120.0 on nothing needs to be set: the scripts read the signed release information from `downloads.erezagent.com` by themselves.

**The update check in the application.** Settings > System Updates learns about new versions from the release information the vendor signs. It asks the vendor's license server first (`https://license.erezagent.com`) and, when that gives no answer, reads the same signed information from the download site (`https://downloads.erezagent.com`). It uses the information only when its signature checks out; there is nothing to set up and no token is needed. A version the vendor withdrew is never offered. When the card says that the release list could not be read, ErezAgent keeps working normally and upgrading works as before. The check follows the standard `HTTPS_PROXY` and `NO_PROXY` settings of the API and worker containers; allow `license.erezagent.com` and `downloads.erezagent.com` through your firewall for these containers (the upgrade scripts also download from `downloads.erezagent.com`). Leave the `EREZAGENT_DEPLOY_TOKEN=` line of `.env` empty. On an installation with several workspaces only the installation's administrator can start a check by hand (at most six times an hour); the automatic check every 6 hours is unchanged.

**The running version is read from the running installation.** The `VERSION` file only records what the last upgrade wrote, so the scripts ask the running API which version is installed and check, after the services are healthy, that the API and every core service run the version that was downloaded. An upgrade that did not start the new version is rolled back instead of reported as successful, and an installation whose `VERSION` file is ahead of what runs is completed instead of answering "already running".

**An installer folder older than v4.94.3 cannot refresh itself.** Refresh it once by hand, from the install folder (the one that holds `.env` and `docker-compose.yml`), then run the upgrade. First download `erezagent-deploy-<version>.zip` of the version you are installing from `https://downloads.erezagent.com/releases/<version>/` and copy it to the server. Windows, for an installation on Docker Desktop (PowerShell):

```powershell
$v = "<version to install>"
$zip = "C:\path\to\erezagent-deploy-$v.zip"
Expand-Archive $zip "$env:TEMP\erezagent-$v" -Force
$src = (Get-ChildItem "$env:TEMP\erezagent-$v" -Directory | Select-Object -First 1).FullName
Copy-Item docker-compose.yml "docker-compose.yml.before-$v" -Force
Copy-Item "$src\installer" . -Recurse -Force
Copy-Item "$src\lib" . -Recurse -Force
Copy-Item "$src\docker-compose.yml" . -Force
.\installer\upgrade.ps1 $v
```

Linux and macOS:

```bash
v="<version to install>"
unzip -q "/path/to/erezagent-deploy-${v}.zip" -d /tmp
src="/tmp/erezagent-deploy-${v}"
cp docker-compose.yml "docker-compose.yml.before-${v}"
cp -R "${src}/installer" "${src}/lib" .
cp "${src}/docker-compose.yml" .
bash installer/upgrade.sh "$v"
```

(Keep your `.env` and `docker-compose.override.yml`.)

**Installed with the Web Installer?** Start the Web Installer again. On Windows, its first screen says which version is installed in WSL; select **Open the installer**, and the installer inside ErezAgent's distribution continues as described here. When the install folder (default `~/erezagent` on Linux and macOS, `/opt/erezagent` inside the distribution on Windows, or the one you type) holds an installation, its first screen shows the version that really runs there next to the version the installer carries and offers **Upgrade** (or **Repair and upgrade** when the settings and the running version disagree). It fetches the release's upgrade script when the folder has none (a web-installed folder holds `.env`, `docker-compose.yml` and `infrastructure/`, but no `installer/` folder), runs it and shows its output: the same backup, migrations, rollback and version check as the scripts. Options: continue without the pre-upgrade backup, or although the free-disk check fails. A folder with no installation goes straight to the normal steps. Without internet access, set `EREZAGENT_DEPLOY_ARCHIVE` to a downloaded release archive before starting the installer. Do not use the installation steps over a working installation to upgrade it: they keep your `.env` and `docker-compose.yml` as they are and so start the version already installed.

**Recommended: use the upgrade script** -- it validates the upgrade path, takes a safety copy first (a recovery point when a recovery key is set up in Backup Center > Recovery, otherwise the local pre-upgrade backup through the Backup Center, with a note; on an installation with more than one workspace, where the Backup Center accepts backups only from a signed-in owner, a copy of the database written into the backup folder as `pre-upgrade-v<from>-to-v<to>-<date and time>.dump`, with the file name and the exact restore steps printed) and stops if no safety copy can be made, saying what to do (for example free space in the backup folder) (`--skip-backup` / `-SkipBackup` continues without one; a fresh install with no running API continues with a note), checks that Docker has enough free disk space, downloads the new service images (and the Android build image only when you use Android builds), verifies each pulled image's cosign signature when the release channel publishes its signing key (since v4.49.0 -- a verification failure then blocks the upgrade outright, before anything is restarted; until the key is published the script prints an informational line that signature verification is not enabled for this release and continues), hardens `.env` permissions, health-checks the result, and automatically rolls back if anything fails:

```bash
# Linux / macOS -- run from the ErezAgent install root
bash installer/upgrade.sh <version>
```

```powershell
# Windows (PowerShell as administrator) -- run from the folder of the new release
.\installer\upgrade.ps1 <version>
```

**On Windows** ErezAgent's files are inside its distribution, so you run the upgrade from the release you downloaded: extract the new release to a folder on a drive of the computer, open PowerShell as administrator with the account that installed ErezAgent, go to that folder and run `.\installer\upgrade.ps1 <version>`. The script recognizes the WSL installation and runs the Linux upgrade inside the distribution, in the same window, with the same safety copy, checks and automatic rollback as on Linux; the files you extracted are the files installed. Afterwards it brings the Windows tools up to date and checks that ErezAgent still starts with Windows and keeps your choice about access from other devices. The options are the same as below (`-Force`, `-NoPrune`, `-WithAndroid`, `-SkipBackup`, `-SkipSelfUpdate`, `-SkipCompatibilityCheck`, `-ContinueUpgrade`, `-RollbackUpgrade`, `-NonInteractive`). An installation on Docker Desktop is upgraded from its own install folder, as before.

**If an upgrade is interrupted** (the window is closed, the computer restarts, Ctrl-C), run the same upgrade or install script again. It explains where the upgrade stopped and offers three choices: continue the same upgrade, go back to the safety copy taken before it, or stop and change nothing. A run with nobody at the keyboard does not choose for you; add `--continue-upgrade` or `--rollback-upgrade` (Windows: `-ContinueUpgrade` or `-RollbackUpgrade`) and it exits with code 3 until you do. Keep the computer on and the window open while an upgrade runs (usually 5 to 15 minutes).

If ErezAgent is not answering but the installation holds data, the upgrade stops with a message instead of continuing, because the safety copy can only be taken while the application runs. Start ErezAgent (`docker compose up -d`), wait until it answers and run the upgrade again, or add `--skip-backup` (`-SkipBackup`) to continue without the safety copy. An upgrade also stops when its compatibility check gets no readable answer (`--skip-compat-check` / `-SkipCompatibilityCheck` continues without it). The ids of the safety copy are kept for a later rollback.

The upgrade script also appends any settings introduced since your last release to `.env` with safe defaults (it never changes a value you already set; the list covers every optional setting, including the data-retention keys), backfills any internal token that was left blank, corrects the values the API refuses to start with (`LICENSE_MODE=dev`, `DISABLE_AUTH=true`, weak signing secrets), and repairs the ownership of the application data volumes (`/vault`, `/repos`, `/creative-assets`, `/generated-documents`, `/persona-assets`, `/app/license`) so the non-root `api`/`worker` containers can write uploaded documents and vault notes. The repair only touches a volume that still has files owned by another user, never blocks the upgrade, and is also run by `rollback.sh` and the Web Installer Wizard. A `.env` that does not end with a newline is handled correctly.

**Infrastructure files.** `docker-compose.yml` mounts configuration files from `infrastructure/` (Caddy, Prometheus, Loki, Promtail, Tempo, Grafana provisioning, the docker-socket-proxy template). The install and upgrade scripts compare them with the copy the release carries in `installer/web_installer/bundled/infrastructure/` and bring them in step: a missing file is created; a file that is a copy an earlier release shipped (recognized by its sha256 in `installer/lib/infrastructure-known-hashes.txt`) is replaced after its previous copy is kept under `infrastructure.backup-<UTC timestamp>/` (same relative path); a file with any other content is yours, so it is kept as it is, the release's copy is written next to it as `<file>.new`, one warning lists such files and its service is not restarted (merge what you need, then run `docker compose restart <service>`); and files that are not part of the release (your own dashboards) are left alone. On an upgrade this happens right before the services start, and the services that read a replaced file are restarted unless they were started after the files were written. Nothing is replaced when the upgrade stops before changing anything, and a rollback keeps `docker-compose.yml` in place, so it keeps the matching files as well; copy a change back from the backup folder if you need it. The Web Installer Wizard refreshes the files, by the same rule, only when it writes a new `docker-compose.yml`; with an existing one it keeps both.

**Provider Fleet (platform-owner installation only).** The Fleet ingress answers at `/api/provider-control/v1/` on the installation's public https address (the same domain as the app); no extra port, proxy rule or environment variable is needed. On any other installation those routes answer 404.

**Upgrading to v4.121.0 (WhatsApp for the owner, avatar videos, installation settings in the app):** let the upgrade take its recovery point, then run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.121.0` on Linux and macOS, `.\installer\upgrade.ps1 4.121.0` on Windows (PowerShell as administrator), or **Settings > System Updates**. Thirteen database updates run by themselves on start and add no business rows. **Migration 719 is one-way:** the Stripe and PayPal webhook values saved with a workspace's or a venture's payment connection are from then on kept encrypted only, and a rollback does not put them back in readable form, so the way back to v4.120.1 is the recovery point taken before the upgrade; keep it until you are satisfied with the new version. The document renderer image is about 577 MB larger (it now carries ffmpeg, which adds the AI-generated label to avatar videos), so the first pull takes longer and needs that much more disk space. No new service and no new inbound port; WhatsApp needs the installation to be reachable over HTTPS from the internet, and avatar videos need outbound HTTPS to HeyGen (`api.heygen.com`). New installations no longer receive settings nothing reads and fine-tuning values customers never needed to change; an existing `.env` that still holds them starts and works as before. Everyday settings and the installation's keys for other services can now be changed in the app (**Settings > Installation**), and the installers have a review mode for the values that stay in `.env`: `bash installer/install.sh --reconfigure`, `.\installer\install.ps1 -Reconfigure`, `python installer/setup.py --reconfigure`, or **Review settings and restart** in the web installer. `PUBLIC_SERVER_IP` is now optional (see "Self-service venture custom domains"). Grafana alerts now go to the application, which sends them to the owner's linked Telegram chat through the Telegram connection saved in the app; the upgrade adds the shared secret Grafana uses (`GRAFANA_ALERT_WEBHOOK_SECRET`) to `.env` and refreshes the Grafana alerting files by the usual rule for infrastructure files. The alert that the application itself is down still goes straight to Telegram while `TELEGRAM_BOT_TOKEN` and `TELEGRAM_OWNER_CHAT_ID` are in `.env`. Caddy answers "Not found" for `/api/internal/` addresses; if you use your own reverse proxy, do not pass `/api/internal/` to the API. After the upgrade System Health shows 4.121.0 and migration head 720.

**Upgrading to v4.120.1 (your own connections for every account; Outlook, OneDrive and IMAP):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.120.1` on Linux and macOS, `.\installer\upgrade.ps1 4.120.1` on Windows (PowerShell as administrator), or **Settings > System Updates**. One database update runs by itself on start; it can be rolled back and adds no business rows, and there is nothing to do by hand. No new setting in `.env`, no new service and no new inbound port. After the upgrade System Health shows 4.120.1 and migration head 707. Every owner, operator and observer account can now connect its own mailbox, calendar and files under **Connectors > Only me**. If you use Microsoft, add the delegated Microsoft Graph permissions `Calendars.Read`, `Contacts.Read` and `Files.Read` to your app registration and, to let people connect personal Outlook.com accounts, allow personal Microsoft accounts in it (Admin Guide, "A person's own mailbox, calendar and files"). On a network that restricts outbound traffic, a mailbox connected by IMAP needs the api and worker containers to reach the mail servers people name on ports 993, 465 and 587; Outlook and OneDrive use `login.microsoftonline.com` and `graph.microsoft.com` on port 443, as the Outlook connector does. A rollback to v4.120.0 removes the connections made with Outlook, OneDrive or IMAP since the upgrade; Google connections are kept.

**Upgrading to v4.120.0 (online licenses, white label, signed release information):** let the upgrade take its recovery point. From v4.119.x or earlier give the older script the archive address once (see "Upgrading from v4.119.x or earlier" above): `EREZAGENT_DEPLOY_ARCHIVE_URL=https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip bash installer/upgrade.sh 4.120.0` on Linux and macOS, `$env:EREZAGENT_DEPLOY_ARCHIVE_URL = "https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip"; .\installer\upgrade.ps1 4.120.0` on Windows (PowerShell as administrator), or use the web installer of v4.120.0. The signature check needs OpenSSL 3. Ten database steps run on start; all can be rolled back and none adds business rows. The upgrade adds `LICENSE_SYNC=on`, an empty `LICENSE_ACTIVATION_CODE` and an empty `LICENSE_TEST_NOW` to `.env`, and replaces an earlier default vendor contact with `billing@erezagent.com` and `https://license.erezagent.com` (a value you set yourself is kept). Allow the addresses in "Outbound addresses"; for a site with no internet set `LICENSE_SYNC=off` and restart the api and the worker. A license file you already have keeps working; to receive the license online from now on, enter an activation code from the customer portal under **Settings > License and installation**. A `brand.env` you put in the release folder is used by the installers (see "Installers under a partner's name"). Open Board reviews that nobody decided and whose cause is gone, or that are older than 14 days, are closed by the system and listed on Executive Governance. Download the phone app again from **Settings, Mobile App** and install it over the current one. No new service and no new port. After the upgrade System Health shows 4.120.0 and migration head 706. The Claude models in use do not change at the upgrade; the installation's administrator approves the move to Claude Sonnet 5.6 and Claude Opus 5.6 in Self-Improvement (Admin Guide, "Current Claude models (v4.120.0)").

**Upgrading to v4.119.1 (progress bars, every plan option, Windows reinstall fixes):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.119.1` on Linux and macOS, `.\installer\upgrade.ps1 4.119.1` on Windows (PowerShell as administrator, from the folder of the release you downloaded). There is no database change (System Health still shows migration head 695), no new setting in `.env`, no new service and no new Helm value.

**Upgrading to v4.119.0 (the Windows installer on WSL 2):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.119.0` on Linux and macOS, `.\installer\upgrade.ps1 4.119.0` on Windows. There is no database change (System Health still shows migration head 695), no new setting in `.env` and no new Helm value. The compose file gives the `api` and `worker` services the name `host.docker.internal` for the computer they run on, so a local AI server on that computer is reached at its default address on every installation; the upgrade brings in the new file. On Linux, a local AI server must also listen on an address the containers reach (see "Local AI server on the same Linux computer"); the upgrade says so when it finds one that listens only on `127.0.0.1`. An installation on Docker Desktop on Windows is upgraded in place from its install folder and keeps running on Docker Desktop; new Windows installations run in WSL 2 (see "Windows" under the installation steps), and you can move an existing one there from its `.env` (see "An installation that already runs on Docker Desktop"). The `api`, `worker` and `frontend` images change.

**Upgrading to v4.118.0 (getting-started videos, new e-mails from chat, clearer business figures):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.118.0` on Linux and macOS, `.\installer\upgrade.ps1 4.118.0` on Windows. Let it take its recovery point and keep it: one database change is one-way (it clears the Getting Started "first action" milestone where it was recorded from the Readiness Check's own test run, so the step waits for a real action), so the way back to v4.117.1 is that recovery point, not a schema rollback. The other database changes can be rolled back and insert no sample, customer or business rows: they switch on the six built-in agents that chat and voice requests are routed to (unless a workspace's owner switched one off), make every built-in agent's daily token budget that still has its original default four times as large (a budget an owner set is kept), and add the skill that writes a new e-mail from the owner's words, which always waits for approval. After the upgrade System Health shows migration head 695. There are no new settings in `.env`, no new Helm values, no new ports or services and no change to the compose file or the Caddyfile. The `api`, `worker`, `frontend` and `data-gateway` images change; the frontend image is about 140 MB larger because it carries the four getting-started videos (about 70 MB, served from the application's own address, so the content security policy needs no change) and the phone app it offers has its own copy of them. Ask people to update the phone app.

**Upgrading to v4.117.0 (business data and dashboards):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.117.0` on Linux and macOS, `.\installer\upgrade.ps1 4.117.0` on Windows. Let it take its recovery point and keep it; every database change of this release can be rolled back. They add the tables for data sources, metrics, dashboards, schedules and monitors, the plan limits for them (a new plan version, with two add-ons) and a few fields on existing tables, and insert no sample, customer or business rows; after the upgrade System Health shows migration head 691. A new container, `data-gateway`, is pulled and started: it is the only part of ErezAgent that connects to a customer database, and it is set up by the scripts (they add `DATA_GATEWAY_URL` and a generated `DATA_GATEWAY_INTERNAL_TOKEN` to `.env`; nothing for you to enter). If you replace `docker-compose.yml` by hand, take the new file, which also adds the two networks `data_gateway_internal` and `data_gateway_egress`. Nothing connects to any database until an owner adds a data source and approves it (see the Admin Guide, section 29). Subscriptions bought earlier keep their plan version, which has no limit on data sources or scheduled reports. On Kubernetes the gateway is off until you set `dataGateway.enabled` (see `KUBERNETES.md`).

**Upgrading to v4.116.1 (the working day end to end):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.116.1` on Linux and macOS, `.\installer\upgrade.ps1 4.116.1` on Windows. Let it take its recovery point and keep it; both database changes of this release can be rolled back. They change no table and insert no sample, customer or business rows: the assistant gains the step that prepares an e-mail to a deal's customer, and a new installation runs planning and the Board on the premium model. After the upgrade System Health shows migration head 680. There are no new settings in `.env` and no new Helm values. On an installation in use no model changes by itself: the installation's administrator finds one proposal in **Self-Improvement**, **Run planning and the Board on the premium model**, approves it or rejects it, and can undo it with **Propose a rollback**. Board reviews, plan generation and goal breakdown now run in the worker after the request has answered, so keep the worker service running. When outgoing e-mail is set up, make sure `DOMAIN` (or `API_BASE_URL`) is the address people reach the installation at, not `localhost`; the Readiness Check now points this out.

**Upgrading to v4.116.0 (Arabic, current OpenAI models):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.116.0` on Linux and macOS, `.\installer\upgrade.ps1 4.116.0` on Windows. Let it take its recovery point and keep it; every database change of this release can be rolled back. Three database updates run when the API starts and insert no sample, customer or business rows: the language settings accept Arabic, the installation keeps the OpenAI models it uses today, and website leads record their language; after the upgrade System Health shows migration head 678. There are no new settings in `.env` and no new Helm values. Nobody's language changes by itself: each person chooses Arabic in Settings on the web and on the phone. The installation's administrator finds one proposal in **Self-Improvement**, **Use the current models of each tier** (GPT-6 Luna, GPT-6.1 Terra and GPT-6.2 Sol for OpenAI); approving it tries each new model once on the installation's own OpenAI account before using it, and it can be undone with **Propose a rollback**. Until then nothing that answers changes. The document renderer image now carries the Arabic font, so documents in Arabic need no extra step.

**Upgrading to v4.115.1 (live voice, connecting apps, approved e-mails and cloud operations):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.115.1` on Linux and macOS, `.\installer\upgrade.ps1 4.115.1` on Windows. Let it take its recovery point and keep it; the one database change of this release can be rolled back. It changes only the CEO agent's starting daily budget (200,000 tokens) on an installation that has no workspace yet and inserts no rows; after the upgrade System Health shows migration head 675. There are no new settings in `.env` and no new Helm values. An existing installation keeps its CEO agent budget; an owner raises it under **Agents** > the CEO agent > **Edit settings** if a goal stops at the budget. Without an e-mail provider, e-mails are no longer shown as sent and the owner sees **E-mail is not set up**; set `EMAIL_PROVIDER` as described in the Admin Guide or connect an e-mail account under Connectors. Live voice conversation still needs a reverse proxy or ingress of your own to pass WebSocket upgrades for `/api/v1/voice/stream` (see above).

**Upgrading to v4.114.0 (the new phone app, two-step sign-in with backup codes):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.114.0` on Linux and macOS, `.\installer\upgrade.ps1 4.114.0` on Windows. Let it take its recovery point and keep that point: one database change is one-way (it clears the stored details of earlier memory searches and of notes saved to a Personal folder from the shared skill run history), so the way back to v4.113.1 is that recovery point, not a schema rollback. Five database updates run when the API starts and insert no sample, customer or business rows; after the upgrade System Health shows migration head 665. Two settings are added to `.env` with your values kept: `MOBILE_SESSION_MAX_DAYS=90` and `VOICE_DAILY_CHARS_PER_USER=0`; on Kubernetes they are the Helm values `configMap.MOBILE_SESSION_MAX_DAYS` and `configMap.VOICE_DAILY_CHARS_PER_USER` with the same defaults. There is no new required setting and no change to the compose file. The `api`, `worker` and `frontend` images change; the frontend image is larger because it carries the phone app (see "The phone app on every installation"), and a reverse proxy or ingress of your own must pass `/app/erezagent.apk` and `/app/erezagent.json` to the frontend; the shipped Caddy file and Helm chart already do. Sessions opened before the upgrade keep working until they end; the previous phone app keeps working until its next sign-in and then needs the new app to approve or reject.

**Upgrading to v4.113.0 (installers, upgrades and recovery):** run the upgrade script or the web installer as usual: `bash installer/upgrade.sh 4.113.0` on Linux and macOS, `.\installer\upgrade.ps1 4.113.0` on Windows. There is nothing to configure: no database change, no new `.env` setting and no change to the compose file. An upgrade that was interrupted under 4.112.x can still be continued or rolled back. The macOS web installer is now one file for each processor (`-macos-apple-silicon` and `-macos-intel`); the earlier `-macos` file is no longer published. **Settings > System Updates** now reads the public ErezAgent-Deploy releases, keeps the last good result when a check fails, shows why a check could not complete, and advises the upgrade script. The update status API returns `update_commands` as `upgrade_linux_macos` and `upgrade_windows`; a script of your own that read the earlier four keys (`backup_first`, `pull_images`, `restart`, `verify`) should read these two.

**Upgrading to v4.112.0 (installers and upgrades):** run the upgrade script or the web installer as usual. There is nothing to configure: no database change (the migration head stays 660), no new Helm value, and no change to the Caddyfile or the compose file. The one new `.env` setting is the optional `COMPOSE_PROJECT_NAME`, which new installations write for you and the install and upgrade scripts add to an existing `.env` when it is missing, with the name your installation already uses. The upgrade scripts refresh themselves as usual. See "If an upgrade is interrupted" above and "Checks before anything starts" under the installer steps.

**Upgrading to v4.111.0 (the right model for each stage of the work):** run the upgrade script or the web installer as usual. Four database steps (657 to 660) run when the API starts. They add two tables (a record of each model choice, and the verified results by kind of work, model and business), a few extra fields on call records, finished-work results, proposals, project blueprints, record types, creative assets and growth experiments, nine routing settings for kinds of work that had none, and the read-only skill Explain model choice. They insert no sample, customer or business rows, a new installation still starts empty, and all four are reversible. New indexes on the call log are built without blocking it, so the first start on a large installation can take a little longer; let it finish before you judge the rollout. There is no new environment variable, no new Helm value, and no change to the Caddyfile, the compose file or the installers. The `api`, `worker` and `frontend` images change.

- **Backups and recovery points.** The new tables live in the database, so your normal backups and recovery points already cover them; there is no new volume or folder. Records of model choices are kept for 400 days, like the call log, and verified results are not purged. Nothing is replayed after a restore: the daily search for new models and the comparison job are held while an installation is held after a recovery. A comparison the owner approved that had not finished when the recovery point was taken appears in the Recovery tab as a review item with the amount already spent and the spending cap that is left; nothing runs it until the owner decides to let it continue within what is left of its cap or to close it without spending (the hold cannot be released while that decision is open).
- **The worker.** One new job runs every 30 minutes (at :10 and :40, 194 jobs in all): it runs a comparison of a new model that the owner approved with a typed spending cap, and does nothing otherwise. Two existing daily jobs now do more: the verified-results calculation (02:36 UTC) works per business, kind of work and model, and the search for new models (03:18 UTC) records a new chat model, runs one small test call and holds it until the owner activates it. Both reach the AI providers you already use (outbound HTTPS only, no new destination). A comparison spends only what the owner typed as its cap.
- **What does not change on the day.** The model that answers does not change when you upgrade: the standard models stay in use until enough verified results build up, and a model an owner chose stays as set. Savings figures can be lower than before because reuse of an earlier result is no longer counted as money saved.
- **E-mail notices.** The morning message, approval alerts and notices reach e-mail only with a real provider. `EMAIL_PROVIDER=mock` keeps notices in the application and on Telegram. For `gmail`, connect Google on the Connectors page and set `EMAIL_FROM_ADDRESS` to your own address; for `sendgrid`, set `SENDGRID_API_KEY` and a verified `EMAIL_FROM_ADDRESS`. Restart the `api` and `worker` services after a change.
- **Scheduled messages.** Each person's morning message, evening close and weekly review reach the channels they enabled (Telegram, e-mail, phone) with every setting of What may interrupt you, including the default Urgent only; Off, a channel switched off and quiet hours still apply.
- **The Security page.** The nightly scan of ErezAgent's own code (03:00 UTC) lists medium and high findings only; open items of the lower kind are closed by the next nightly scan. A project you build is still scanned at every severity.
- **After the upgrade,** System Health shows version 4.111.0 and migration head 660. Rolling back to v4.110.0 removes what these steps added (the model-choice records, the verified results, the saved engine choices and the new proposal fields); take a recovery point first if you want to keep them.

**Upgrading to v4.110.0 (financial administration, personal savings and accountant readiness):** run the upgrade script or the web installer as usual. The upgrade adds database steps that create the tables for financial documents, recurring expenses, findings, supplier requests, accounting periods and packages, a retention setting (7 years) and five assistant skills; they insert no rows and are reversible. There is no new environment variable, no new Helm value, and no change to the Caddyfile, the compose file or the installers. Financial originals are stored in the vault volume (a folder called `financial-documents`), so your normal backup and recovery points cover them. Nothing is read from a mailbox until an owner allows it; reading uses the Google connection and the AI analysis consent that are already part of the installation. After the upgrade, Executive Office shows a **Personal Finances** tab and the Finance Department shows **Cost review** and **Accounting & CPA Readiness**.

**Upgrading to v4.109.0 (Hebrew and right-to-left on every page):** run the upgrade script or the web installer as usual. The upgrade adds two small database steps that insert no rows (each person's interface language, and the message keys that let the updates raised for your attention appear in Hebrew) and one data-only step that rewrites the descriptions of a few built-in skills and agents that still have their shipped text. There is no new environment variable, no new Helm value, and no change to the Caddyfile, the compose file or the installers. Hebrew letters use the Heebo font, which is part of the frontend image and is served from the application's own address, so the content security policy needs no change. After the upgrade, Settings > Appearance lists **Interface language**; nobody is switched until they choose.

**Upgrading to v4.108.0 (light appearance, bundled fonts):** run the upgrade script as usual. The web application now carries its own fonts (Inter and JetBrains Mono), so no page asks Google for a font any more, and the fonts also load on an installation without internet access. The upgrade updates `infrastructure/caddy/Caddyfile` for you when you have not changed it. If you maintain your own Caddyfile (the upgrade keeps it and writes this release's copy next to it as `Caddyfile.new`), or you edited the frontend's nginx headers, make this change by hand and reload Caddy (`docker compose restart caddy`):

- in every `Content-Security-Policy` line, change `style-src 'self' 'unsafe-inline' https://fonts.googleapis.com;` to `style-src 'self' 'unsafe-inline';`
- and change `font-src 'self' https://fonts.gstatic.com;` to `font-src 'self';`

The Caddyfile has three such lines (the application and two on the custom-domain block); the frontend's two nginx header files are part of the frontend image, so they need no action. Leaving the two Google hosts in your policy does no harm; they are simply no longer used. On Kubernetes nothing needs to change: the frontend image sends the new policy itself and the chart's ingress adds no content security policy. The upgrade also adds two database steps (644 and 645; the Security page's finding kinds and each person's appearance choice) that insert no rows, and no new environment variable. The monitoring files `infrastructure/grafana/provisioning/alerting/rules.yml` and the grafana service in `docker-compose.yml` change so that a short pause in Grafana's own database no longer sends a burst of alerts; an edited copy is kept, and the two settings to copy by hand (`execErrState: OK` in the rules, `GF_DATABASE_WAL: "true"` on the grafana service) are listed in the Administrator Guide.

**Upgrading to v4.107.1 (shekel prices and Israeli VAT at checkout):** run the upgrade script as usual. The upgrade adds one database step (640) by itself: the currency fields and the VAT setting. Every existing subscription is marked as a dollar subscription, nothing else is inserted, and existing subscriptions, prices and invoices do not change. There is no new environment variable, no new Helm value and nothing to configure; the installer's plan list stays in US dollars and now says that customers in Israel see the price in shekels with VAT at checkout. Shekel prices use the exchange rate the installation already refreshes every day; if no current rate is available, a buyer in Israel is asked to try again shortly. Before the first shekel sale, check with your payment provider that your account can accept shekels, and make one small test purchase. Rolling back to v4.107.0 removes the new fields and the VAT setting; do this only before a shekel purchase was made, because the shekel amounts of purchases are kept in those fields (their dollar equivalents stay on the invoices).

**Upgrading to v4.107.0 (the personal assistant release):** run the upgrade script as usual. Notes for the administrator:

- **Take the recovery point seriously.** The script takes a safety recovery point first and stops if it cannot. This upgrade changes stored data in a way an older version cannot read back, so the way back is to restore that recovery point, not to start older images on the upgraded database.
- **The API and worker are stopped while the database is updated.** New indexes are built without blocking the tables; on an installation with a long chat history allow a few minutes.
- **New settings, all with safe defaults** (appended to `.env` by the script; your values are not changed): `BROWSER_ACTION_ENABLED=false`, `BROWSER_ACTION_MAX_STEPS=20`, `PLAYWRIGHT_MCP_TOKEN` (generated when blank), `PROMETHEUS_URL=http://prometheus:9090`, and the optional `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` (leave blank unless you run one shared Canva integration for every venture).
- **Compose changes.** The API and the worker join a second, internal network for the optional built-in browser, so both are recreated once. The built-in browser is now two containers (see "Browser tasks and the built-in browser" below) and no longer publishes port 3101 on the host; remove any firewall rule or monitor that pointed at it.
- **Telegram registers itself.** Remove any manual `setWebhook` step from your runbooks (see "Telegram behind a reverse proxy" below). Each owner links their own chat in Settings, Assistant.
- **Local models only.** If the workspace's AI-analysis mode is Local models only, register a local model (Ollama) under AI Resources before upgrading: every AI feature now follows that mode and does not fall back to a cloud model.
- **Things to tell the owner** (they are also in the release notes): AI support replies of a venture that used only the customer portal now wait for approval until the owner turns automatic replies on; bookings and moves now make Google e-mail the attendees (per meeting type: **Send no e-mails**); schedules saved earlier stay off until an owner switches them on; each owner reviews older shared memories under Memory & Vault, Privacy review; one morning message per person replaces the two automatic ones; outside MCP clients receive "pending approval" for tools that change something.
- **Your own Google OAuth client.** To let people connect their own mailbox, calendar and Drive (owners in v4.107.0; every owner, operator and observer account since v4.120.1), the consent screen of the Google client you already configured needs the read-only mail, send mail, read-only calendar and read-only Drive permissions. The redirect address is unchanged.
- **Plans.** Each plan now also sets routines switched on, browser tasks a month and MCP servers, and whether Canva is included (see Plan & Billing above). A subscription or license from before this version keeps its terms; a later plan change adopts the new plan's limits.

**Upgrading to v4.105.0:** the database is updated when the API starts; the update adds the measurement and hypothesis records, the opportunity and process link on tasks, new evidence kinds and three practice skills, and inserts no business rows. There is no installer change, no new environment variable and no new setting: the installer wizard still has eight steps and `upgrade.sh` and `upgrade.ps1` need no extra option. The worker has one new job (a daily Operations practice job at 03:53 UTC, 176 jobs in all), and the API, worker and frontend images change. After the upgrade the first daily run can raise Operations tasks for situations that already exist (an action that failed repeatedly with the same error, a missed department-protocol target, a measured constraint), and the Operational Dashboard card "Bottleneck Groups" is called "Open Record Groups".

**Upgrading to v4.104.0:** the database is updated when the API starts and no business rows are inserted. Where several live product signals came from one source, the oldest keeps its status and the others are dismissed (none is deleted); duplicate workspace layouts keep the newest; duplicate versions of one policy scope are renumbered after the highest existing version; the two seeded workflow success rates (0.99 and 0.92) of workflows that never ran are cleared; and an execution run's idempotency key becomes unique per workspace. A product opportunity keeps its stage, and one already marked validated has to pass the evidence check before it can go to the Board. There is no installer change, no new environment variable and no new setting; the worker has two new jobs (a product lifecycle reconcile every 30 minutes and a re-check of unfinished pricing and SLA verifications every 10 minutes), and the API, worker and frontend images change.

**Upgrading to v4.103.0:** the database is updated when the API starts and no business rows are inserted. Deals, leads, customers and deal stage history that have no workspace are given the workspace of their business (or the only workspace); deals stored as stage `prospect` become `prospecting`; a lead promotes into at most one deal; customers gain an active or churned status and the four account-practice thresholds start empty. After the upgrade the next customer evaluation (every 30 minutes) raises one task per open situation of each active customer (an open finding, or an onboarding that stalled past the days you set), so the first hour can bring Customer Success tasks for situations that already exist. There is no installer change, no new environment variable and no new setting; the worker has one new job (a daily lapsed-contract record), and the API, worker and frontend images change.

**Upgrading to v4.102.0:** the database is updated when the API starts and no business rows are inserted. Duplicate budgets from earlier versions are merged (the newest is kept), the stored budget actual is dropped (it is computed from the ledger), payment reversals are no longer counted as spend, and existing contract obligations are labeled AI analysis. `contracts.tenant_id` becomes required; on an installation with several workspaces a contract that cannot be attributed to one is flagged and the rule applies to new and changed rows. There is no installer change, no new environment variable and no new setting; the worker has two new jobs (a contract sensor and a daily contract expiry), and the API, worker and frontend images change.

**Upgrading to v4.101.0:** the database is updated when the API starts. The changes add tables and columns, insert no business rows, and give assurance rows that were written without a workspace the workspace of a single-workspace installation (on an installation with several workspaces such rows are left as they are). From this release a business that is deleted takes its practice selections, steps and results with it. There is no installer change, no new environment variable and no new setting: the installer wizard still has eight steps and `upgrade.sh` and `upgrade.ps1` need no extra option; the API, worker and frontend images change. Project certifications and test runs recorded before the upgrade carry no content fingerprint, so each project is certified again and its tests run again once before its next publish or acceptance. The quality assessment reads every file of a project folder in the API container (up to 50,000 files; dependency, build and report folders are skipped; a file above 5 MiB is identified by size and modification time): the `repos` folder must stay mounted into the `api` service, as the shipped `docker-compose.yml` does, and the files must be readable by the API container's user. A project whose folder cannot be read cannot be ready and its open checks cannot be waived. The first assessment of a large project takes longer than later ones, which reuse the hashes of files that did not change. A Run Tests run that did not start a known test runner no longer counts as test evidence. Publishing and accepting a project now wait for the assessment; the owner passes an open check by waiving it in the web app (the mobile app cannot). Rolling back to v4.100.1 (or any earlier release) reverts the schema and removes what this release added, that is the assessments, change-sets, browser-scan records, waivers, approved extra checks and defect classifications recorded since; the rollback script lists the removal first. The morning briefing (06:00 UTC) is tried up to two more times, 20 minutes apart, when the AI providers cannot be reached; the "could not be written" message is sent after the last try only.

**Upgrading to v4.100.1:** the database is updated when the API starts: the update adds a nullable `venture_id` to `contracts` (existing contracts stay unassigned until linked to a business) and updates the description and output contract of the Analyze Budget Variance skill. No installer change and no new environment variable. FinOps budget alerts, the waste report, the savings scan and the cost forecast read the recorded cost records, so they show figures only for providers whose costs are recorded, and a resource is listed as waste only when its latest cost record carries an `idle_days` tag.

**Upgrading to v4.100.0:** the database is updated when the API starts; the changes are additive, insert no business rows and clear protocol targets, a growth budget and health number and demo trigger counts that were seeded and never edited (that step cannot be reversed). There is no installer change and no new environment variable: the installer wizard still has eight steps, and `upgrade.sh` and `upgrade.ps1` need no extra option; an `.env` kept from an older install needs nothing new. The worker gains six scheduled jobs (170 in all). After the upgrade an agent with no saved policy holds skills rated high or critical for approval until a policy is saved, Department Evolution shows "Target: not set" until the owner sets targets, and expert review does nothing until the owner registers an expert and approves a review policy. An outside expert's reviewer login is reached on the installation's own address (`/expert-reviewer`), so a reverse proxy needs no extra rule; the invitation e-mail uses the e-mail delivery you already configured, and without one the owner hands over the one-time link personally. Local-only AI-analysis mode now also covers reasoning and needs a local text model (Ollama) for Business Twin analysis, Decision Lab proposals and governance reviews; without one those say that nothing was sent.

**Upgrading to v4.99.0:** the database is updated when the API starts; the changes are additive and insert no business rows. There is no installer change and no new environment variable: the installer wizard still has eight steps, and `upgrade.sh` and `upgrade.ps1` need no extra option. The worker gains three scheduled jobs (164 in all). Outside sourcing (Capability Engine > External work) is off until an owner enables it in Settings > External sourcing. A delivery uploaded there may be up to 100 MB, so a reverse proxy you run in front of the API must allow request bodies of that size (the bundled web servers set no limit). Voice in `local_only` AI-analysis mode needs a Voicebox service inside your own network (`VOICEBOX_API_URL`); otherwise voice answers that a local provider is required. After the upgrade the first hourly run closes review runs earlier releases left open, a connector write left executing is shown as an unknown outcome, and the new retention rules only report for their first 7 days.

**Upgrading to v4.98.0:** the database is updated on start. The installer wizard has eight steps (the Obsidian step is gone) and `install.ps1`, `install.sh` and `setup.py` no longer ask about it. `upgrade.sh` and `upgrade.ps1` keep `docker-compose.yml` pointing the vault volume at `/vault` (and `rollback.*` points it back for an older release), warn about an override file or `.env` path that still names the old mount, and leave your data untouched. Old `OBSIDIAN_*` lines in `.env` are ignored.

**Upgrading to v4.97.1:** no migration and no installer change. The API and worker images are rebuilt with updated tracing libraries (OpenTelemetry 1.45.1).

**Upgrading to v4.97.0:** the database is updated when the API starts. The update moves the rows of `scenario_assumptions` into `decision_assumptions` (same ids), drops that table, adds the Decision Lab tables and adds two skills. The worker gains one scheduled job. No installer, Caddyfile or `.env` change.

**Upgrading to v4.96.0:** the database is updated when the API starts, with one new column on `model_calls`. `DAILY_AI_BUDGET_USD` and `MONTHLY_AI_BUDGET_USD` are no longer written to `.env`; budgets are set in Settings -> Budget. No installer or Caddyfile change.

**Upgrading to v4.95.4:** the database is updated when the API starts (the update turns the Investment Manager Agent on for workspaces created from then on, and gives records that had lost their workspace back to it on an installation with exactly one workspace and changes nothing otherwise). No installer, Caddyfile or `.env` change.

**Upgrading to v4.95.3:** the database is updated when the API starts. The Caddyfile gained `/api/public/venture-ref/*` in the `@portal_api` list of the custom-domain block (readable customer-page links on a venture's own domain); the upgrade scripts refresh the file, and a Caddyfile you maintain yourself needs that path added and Caddy reloaded.

**Upgrading to v4.95.2:** no migration and no installer change.

**Upgrading to v4.95.1:** no migration and no installer change.

**Upgrading to v4.95.0:** no migration and no installer change. Website-lead alerts use the existing `TELEGRAM_BOT_TOKEN`, `TELEGRAM_OWNER_CHAT_ID`, `OWNER_EMAIL` and `EMAIL_PROVIDER` settings.

**Upgrading to v4.94.5:** the database is updated when the API starts. Run the upgrade scripts from the install folder (the one that holds `.env`, `docker-compose.yml` and `installer/`); a mirror address in `EREZAGENT_DEPLOY_ARCHIVE_URL` must be `https://`. The web installer's upgrade continues when its page is closed, and reopening the screen shows the run in progress.

**Upgrading to v4.94.4:** no migration. The upgrade scripts and the web installer fetch the release with `EREZAGENT_DEPLOY_TOKEN` when the Deploy repository is private for you.

**Upgrading to v4.94.3:** no migration. The upgrade scripts refresh the installer folder from the release they install, read the running version from the API and check that every core service runs it; an installer folder older than v4.94.3 needs the one-time refresh under "Updating ErezAgent".

**Upgrading to v4.94.2:** the database is updated when the API starts. No installer change.

**Upgrading to v4.94.1:** no migration and no installer change.

**Upgrading to v4.94.0:** the database is updated when the API starts. The compose files add health checks, memory limits and image digests for the monitoring services, a logging `tag` option on every service (all containers are recreated once), and an allowlist template for the `docker-socket-proxy` (mounted from `infrastructure/docker-socket-proxy/`; promtail now reads container log files). The installer compose file requires `EREZAGENT_VERSION`. An optional provider connection needs outbound HTTPS from the API and worker to the provider's address; the pinned client ignores proxy environment variables. On an installation with several workspaces, only the home workspace (or a single workspace) keeps using the provider accounts set in `.env`; the other workspaces connect their own HubSpot, Stripe, Rapyd, Pelecard, PayPal, Pipedrive, Salesforce, Hetzner, Vercel, Cloudflare, PostHog and LEON accounts.

**Upgrading to v4.93.0:** the database is updated when the API starts. The compose file adds a `docker-socket-proxy` service (the only service besides the sandbox executor that mounts the Docker socket) and promtail's configuration points at it. `docker compose pull` and `docker compose up -d` (and the upgrade scripts) fetch and start the proxy, and the install and upgrade scripts bring the `infrastructure/` files in step with the release (see Infrastructure files). If you replace `docker-compose.yml` by hand, replace the `infrastructure/` folder with it. Docker Compose 2.17 or newer is required.

**Upgrading to v4.92.3:** no migration and no installer change.

**Upgrading to v4.92.2:** no migration and no installer change.

**Upgrading to v4.92.1:** three migrations (agent policies per workspace; Gemini 4 Argon in the built-in catalog; strict workspace isolation for the Chief of Staff tables and a protected audit log) run automatically.

**Upgrading to v4.92.0:** no migration. The upgrade scripts take the pre-upgrade backup through the Backup Center and stop if it cannot be created (`--skip-backup` / `-SkipBackup` continues without one) and accept only a plain `MAJOR.MINOR.PATCH` version. The installers keep a timestamped copy of an existing `.env` before replacing it. **Open** on an objective opens its page, approvals show who asked and why, and agent tasks run their safe steps for real: a step that sends or changes something becomes an approval (when a connector is authorized for it) or is shown as blocked with the reason.

**Upgrading to v4.91.6:** no migration and no installer change. Executive Office chat and agent replies stay reliable in long conversations that use tools, and answers an agent saves to memory are saved under the right workspace.

**Upgrading to v4.91.5:** no migration. Re-download the installer folder first. The upgrade and rollback scripts now add a missing `EREZAGENT_VERSION` line to `.env` and, before stopping anything, check that Docker Compose will start the new version; if a shell variable or a tag written into `docker-compose.yml` or an override file would still start another version, they stop and say so.

**Upgrading to v4.91.4:** the database is updated automatically, which removes the example business records early releases created (deals, a capital plan, a revenue goal, assets, contracts, competitor items, predictions, calibration scores); a row you edited or linked to your own data is kept, and nothing is removed from an installation that already deleted them. No installer change; re-download the installer folder only to keep the scripts current.

**Upgrading to v4.91.3:** no migration, the application is unchanged. Re-download the installer folder first. The install and upgrade scripts and the web installer now correct an `.env` the API refuses to start with (`LICENSE_MODE=dev`, `DISABLE_AUTH=true`, signing secrets under 32 characters or placeholders; a replaced `JWT_SECRET_KEY` signs everyone out) and print the API's reason when it still cannot start.

**Upgrading to v4.91.2:** no migration. Re-download the installer folder first (`lib/` has new files). See "Disk usage" below for the disk check and the cleanup of older images; completed manual backups beyond the newest 10 that are older than 30 days are deleted by the daily backup job (`BACKUP_MANUAL_KEEP_MIN`, `BACKUP_MANUAL_KEEP_DAYS`).

**Upgrading to v4.91.1:** no migration. The upgrade script adds the two optional vendor settings (blank, so the built-in defaults apply). To have trial and license reminders emailed, set a real `EMAIL_PROVIDER` (see ADMIN_GUIDE section 15); the installers now offer SendGrid during setup.

**Upgrading to v4.91.0:** the database is updated automatically (existing custom domains keep working). Re-download the installer folder (`lib/compose-health.sh` and `lib/compose-health.ps1` are new) before running the upgrade script. The script now waits for every core service to be healthy, reads the API port from `API_PORT`, works when `.env` lists the API key twice and on macOS, and rolls back to the previous version if a core service, the API, the diagnostics check or an image-signature check fails (monitoring containers are reported but never trigger a rollback). In production the API and worker refuse to start with `JWT_SECRET_KEY` or `EREZAGENT_API_KEY` shorter than 32 characters, a placeholder, or `LICENSE_MODE=dev`; check `.env` first. Installs with more than one workspace: move Twilio, Meta Lead Ads and LinkedIn lead webhooks to `/api/webhooks/<provider>/<tenant-id>`. Kubernetes: see KUBERNETES.md for the changed chart defaults. The browser must be current for the web interface (Chrome and Edge 111+, Safari 16.4+, Firefox 128+).

**Upgrading to v4.90.0:** nothing manual. The database is updated automatically, which moves the fast tier to Claude Haiku 5.5 (rows you changed are left as they are). The OpenAI voice option uses `gpt-transcribe` and `gpt-realtime-2.1-mini` with a one-time fallback to `whisper-1` / `tts-1`; the upgrade script adds four optional `OPENAI_*_MODEL` settings to `.env`.

**Upgrading to v4.89.3:** nothing manual. The database is updated automatically. Kubernetes installs set `appDatabase.host` (or keep `APP_DATABASE_URL` in their own Secret) before `helm upgrade`; see KUBERNETES.md.

**Upgrading to v4.89.1 / v4.89.2:** the installers generate the credential encryption key in the required format and the upgrade scripts repair a malformed key in `.env` (a malformed key cannot have encrypted anything). The API shows a fix hint if the key is not valid; set a valid key (the Fernet key command is in the CHANGELOG) and run `docker compose up -d --force-recreate api worker`.

**Upgrading to v4.89.0 (usage and billing foundation):** nothing manual. A license pasted into the UI of v4.88 or earlier is copied to the new license volume by the upgrade script; if the license screen shows expired after upgrading, paste your license again. The upgrade updates the database and fills a blank `LICENSE_PUBLIC_KEY` with the vendor key (a value you set is kept). Expect these behavior changes: billing changes are owner only (operators read, observers have no billing access), marking an invoice paid needs an amount, a reference and a date, a receiver built for the earlier billing webhook push must be updated (new payload and signature), and the `api` container may need up to two minutes to become healthy after the upgrade.

**Upgrading to v4.88.0 (Business Twin Builder):** nothing manual. The upgrade updates the database, appends four new optional keys to `.env` with their defaults (`TWIN_MAX_FILES_PER_BUNDLE=25`, `TWIN_MAX_BUNDLE_MB=200`, `TWIN_ANALYSIS_COST_CONFIRM_USD=5.00`, `TWIN_SOURCE_RETENTION_DAYS=90`) and pulls images that already include the new document readers (`pypdfium2` and the Office/PDF libraries in the `worker`). Uploaded Build My Business files are stored under `twin-sources/` in the existing vault volume, so they are covered by your normal backups. Two behaviors to expect: AI analysis of documents is off until the owner grants consent in Settings > Data & Privacy, and the default mode masks identifiers before text is sent to an AI provider. For fully local analysis, run an Ollama server (`OLLAMA_BASE_URL`) and, for scanned pages and images, `ollama pull qwen2.5vl` on that host.

**Rolling back:** the upgrade script rolls back automatically if a step, the API health wait, the check that every core service is running and healthy, or the final diagnostics fail (a license problem is reported as a warning and does not trigger a rollback; monitoring containers are reported but not required). It reaches the API on the `API_PORT` set in `.env` (default 8000). It reverts the database schema only to the revision recorded just before migrations ran, and only when migrations were actually applied. To roll back by hand, run `bash installer/rollback.sh <version> [backup_job_id]` on Linux/macOS or `.\installer\rollback.ps1 <version> [backup_job_id]` on Windows (PowerShell as administrator; for the WSL installation from a release folder, which runs the Linux rollback inside the distribution, for an installation on Docker Desktop from its install root); both accept only a plain `MAJOR.MINOR.PATCH` version. A rollback to an older version also reverts the database schema to that version's migration head, which removes the tables and columns that newer migrations added and the data in them (leaving v4.89.0 removes the usage ledger, statements, invoices, payments and rendered billing documents). The script lists what will be removed, asks you to type `confirm` (`--yes` / `-Yes` skips the prompt; `--dry-run` / `-DryRun` only prints the plan), and pulls and verifies the target images while the running version keeps serving, then stops the application services, writes a database dump into your backups folder and reverts the schema. If the schema revert fails, the script stops before any image or version is changed, starts the current version again and prints how to restore the dump. With a backup job ID they also restore the database and vault from that checkpoint (the upgrade script keeps the pre-upgrade checkpoint's ID in `.upgrade_backup_id`, and in `.last_upgrade_backup_id` after a successful upgrade); without one the data is left as the schema revert leaves it.

**The way back when the previous version cannot start.** An upgrade that fails after the point of no return rolls back by itself, and `rollback.sh` / `rollback.ps1` do the same by hand. If the previous version cannot start either, the way back is the recovery point taken before the upgrade:

1. Make sure the recovery point is stored outside the installation (on another disk or in your bucket); the upgrade's last message names its id.
2. Stop and remove the installation: in its folder run `docker compose down -v` (Windows: remove ErezAgent from the computer as described in "Removing ErezAgent from a Windows computer").
3. Unpack the release into a new, empty folder with no `.env`.
4. In that folder run `bash install.sh --recover` (Windows: `.\install.ps1 -Recover` in PowerShell as administrator; it recovers into ErezAgent's distribution).

It needs only the location of the recovery point and your recovery key, and it refuses to run while the old installation and its data still exist. The steps are in the Recovery Guide.

**What the upgrade and rollback keep and check (v4.113.0).** The Linux and macOS rollback reverts the database schema while `.env` still names the new version, as the Windows script already did, and says plainly when the schema could not be verified or reverted; it never ends with "Rollback complete" then. Before the point of no return the upgrade keeps `docker-compose.yml` and the `infrastructure` folder in `install-state/pre-upgrade-files/`, and an automatic rollback and `rollback.sh` / `rollback.ps1` put them back. The compatibility check also reads the minimum upgrade version from the new release itself and says when it could not check. When the new release contains a database change that cannot be reversed, the upgrade says so before the point of no return and names the safety copy as the way back; a rollback across such a change names it and says it stays. Only one upgrade or rollback runs at a time (`install-state/upgrade.lock`; the lock of a program that is no longer running is recognized and replaced). Closing the PowerShell window, signing out or shutting down during an upgrade is recorded, so the next run offers to continue or roll back; a window ended from Task Manager or a power cut leaves the same record. Replacing the installer scripts is all or nothing: every file is copied beside its target first, then renamed, and a failure restores everything from `installer.backup-<UTC time>/`. Default database, Redis and Grafana passwords are changed after the services stop.

**Offline machines and proxies.** What is available today: the upgrade script and the web installer can use a release archive you downloaded yourself (set `EREZAGENT_DEPLOY_ARCHIVE` to its path, see above), and the update check in Settings follows the standard `HTTPS_PROXY` and `NO_PROXY` settings of the API container (it asks `license.erezagent.com`, then `downloads.erezagent.com`; the upgrade scripts download from `downloads.erezagent.com`). A fully offline installation, with images loaded from a file, and proxy settings in the installers themselves are not supported yet.

**Manual alternative** (use it only when the upgrade script cannot be used; no compatibility check, no backup checkpoint, no auto-rollback):

```bash
cd /path/to/erezagent

# Pull latest images
docker compose pull

# Restart with new images
docker compose up -d

# Run any new migrations
docker compose exec api alembic upgrade head
```

---

## Auto-start on Reboot (systemd)

On Windows the installer already sets ErezAgent to start with Windows (see "Windows: how ErezAgent runs"); this section is for Linux. Create `/etc/systemd/system/erezagent.service`:

```ini
[Unit]
Description=ErezAgent AI Company OS
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/erezagent
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
```

Enable:
```bash
sudo systemctl daemon-reload
sudo systemctl enable erezagent
sudo systemctl start erezagent
```

---

## Security Hardening

### Firewall (ufw)

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 'Nginx Full'   # or: sudo ufw allow 80 && sudo ufw allow 443
sudo ufw enable
```

### Fail2Ban

```bash
sudo apt install fail2ban -y
sudo systemctl enable fail2ban
```

### Docker daemon hardening

Add to `/etc/docker/daemon.json`:

```json
{
  "no-new-privileges": true,
  "live-restore": true,
  "userland-proxy": false,
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
```

Restart Docker after editing: `sudo systemctl restart docker`.

### Port binding (since v4.49.0)

`api` (`8000`) and `frontend` (`3000`) now bind to `127.0.0.1` on the host, the same convention
already used for the observability stack (Prometheus, Grafana, cAdvisor, node_exporter, Loki,
Tempo). Caddy remains the sole public ingress for every service -- local access via
`http://127.0.0.1:8000` / `http://127.0.0.1:3000` on the server itself is unaffected; nothing
changes for a deployment already reaching the app exclusively through Caddy/your domain.

### Docker socket access (since v4.93.0)

cAdvisor reads container information through a filtered socket proxy (`docker-socket-proxy`) on
an internal Docker network that only it shares; the proxy publishes no port. It answers four read
requests (a container's details, the daemon's information and version, and the ping) and refuses
every other request, including container logs, file archives, exports, process lists, exec and
every write. A client of the proxy can still read each container's configuration, including its
environment, so nothing else is on that network. Besides the proxy, only the sandbox executor
mounts the Docker socket. Promtail does not use the Docker API: it reads the log files Docker
writes under `/var/lib/docker/containers` (the Docker data root must be that folder), and every
service's `tag` log option gives each line its container name. A container started before that
option existed appears in Loki once it is recreated. cAdvisor starts after the proxy without
waiting for it to be healthy, so an install or upgrade completes even where the proxy cannot use
the socket (strict SELinux, rootless Docker, a non-standard socket path); `docker compose ps` then
shows the proxy as unhealthy and cAdvisor reports containers by ID (`docker compose logs
docker-socket-proxy`, then `docker compose restart docker-socket-proxy`). Container names in
cAdvisor need the classic `overlay2` storage driver; on Docker 29 and Docker Desktop with the
containerd image store they may be missing, and the Container Crash Loop alert then counts restarts
by container ID.
`docker compose pull` and `docker compose up -d` (and the upgrade scripts) fetch and start the
proxy together with the rest of the stack. The `infrastructure/` folder must be the one of the same
release as `docker-compose.yml` (the proxy mounts `infrastructure/docker-socket-proxy/haproxy.cfg.template`
and promtail's configuration reads the tagged log files); the install and upgrade scripts make sure
of it, see "Infrastructure files" under Updating ErezAgent.

### Grafana access behind a domain

Once `DOMAIN` is set (Step 4 above) and Caddy is fronting the stack, `/grafana/*` requires your
existing ErezAgent login -- Caddy checks your session against
`GET /api/auth/verify-session` via `forward_auth` before ever proxying to Grafana, and Grafana's
own anonymous-access setting (`GF_AUTH_ANONYMOUS_ENABLED`) is off by default now too. Log into
ErezAgent normally first, then open `https://yourdomain.com/grafana/`. Without `DOMAIN` set (a
local-only deployment reaching Grafana directly at `http://localhost:3001`), this proxy layer
doesn't apply.

### Sandbox network mode

`SANDBOX_NETWORK_MODE` (set in `.env`) controls network access for agent/skill-triggered shell,
git, and build commands inside the isolated sandbox container:
- `scoped` (the default for new installs) -- outbound access is allowed only to a fixed allowlist of git hosts
  (GitHub, GitLab, Bitbucket) and package registries (PyPI, npm), everything else blocked at the
  kernel level (iptables, real DROP, not just DNS filtering). Covers the common case -- `git
  clone`/`git push` to a real host and `pip`/`npm install` all keep working -- while closing off
  arbitrary outbound network access from generated/agent-run code.
- `default` -- unrestricted egress.
- `isolated` -- no network access at all -- `git clone`/`git push` and any package install
  genuinely stop working in that mode. Only set this for a deployment whose sandboxed workloads
  are pure local build/test with no real network need.

Switching to `scoped` or `isolated` after an existing `default` deployment requires a fresh build
of the sandbox-executor utility image (`docker compose build sandbox-executor` or equivalent for
your deployment) before restarting -- an old cached image built under `default` mode won't have
the tooling the new modes need.

### Default credentials are refused outside development

Outside `APP_ENV=development`, the API now refuses to start if `POSTGRES_PASSWORD`,
`REDIS_PASSWORD`, `GRAFANA_ADMIN_PASSWORD`, `DATABASE_URL`, or `REDIS_URL` still resolve to the
placeholder values `env.example` ships with. If a deployment fails to start after an upgrade with
a message about default credentials, it means `.env` was never fully edited during initial setup
-- set real values for each of those before starting outside development mode.

---


### Telegram behind a reverse proxy (v4.107.0)

ErezAgent reads its Telegram bot in one of two ways and chooses by itself:

| Mode | When | What you need |
|---|---|---|
| **Webhook** | `TELEGRAM_BOT_TOKEN` and `TELEGRAM_WEBHOOK_SECRET` are set, and the installation has a public `https` address on a real host name (from `DOMAIN` / `FRONTEND_URL`), on port 443 or 8443 | Your reverse proxy must pass `/api/connectors/telegram/callback` to the API (the Caddy and Nginx examples in this guide already pass `/api/*`). Telegram's servers must be able to reach that address. |
| **Polling** | A token is set but there is no public https address or no secret (a laptop, a home network, an internal-only server) | Outbound access to `api.telegram.org` only. Nothing needs to be opened inbound. Messages are picked up within a few seconds. |

- **Nothing to register by hand.** The worker registers the webhook with Telegram, registers it again after you change the secret, and removes it when the installation switches to polling. Remove any manual `setWebhook` call from your scripts.
- **The secret** may contain only letters, digits, `_` and `-` (1 to 256 characters). `openssl rand -hex 32` produces a valid one. With another character the installation polls instead and the Readiness Check explains why.
- **Check it.** The Customer Readiness Check shows the Telegram item as verified when Telegram reports this installation's address with no recent delivery problem (webhook), or when the worker reached Telegram in the last few minutes (polling).
- **Outbound proxy.** In both modes the API and worker call `api.telegram.org` over HTTPS; allow it on a restricted network.
- **Kubernetes.** The worker decides the mode from its own settings: give the worker the same https `FRONTEND_URL` as the API to get the webhook; otherwise it polls.
- **Who the bot serves.** Each owner links a private chat in Settings, Assistant. `TELEGRAM_OWNER_CHAT_ID` is no longer required; when set, it serves only the single owner of a single-workspace installation, until an owner links a chat or stops it.

### Browser tasks and the built-in browser (v4.107.0)

Both are optional and off after an install or upgrade.

**Browser tasks** (an owner asks ErezAgent to carry out approved steps on a website):

1. Set `BROWSER_ACTION_ENABLED=true` in `.env` and restart the API and worker (`docker compose up -d api worker`). This is one of the switches that stay in `.env`; it is not on the Installation settings page.
2. An owner who administers the installation opens Settings, Browser tasks and turns them on.
3. `BROWSER_ACTION_MAX_STEPS` (default 20, at most 50) limits the steps of one task.

Each task runs in its own short-lived, locked-down browser containers started by the sandbox executor, on a network of its own that reaches only the sites the owner allowed. The browser image is built on first use, which takes a few minutes once. At most two browser tasks run at a time on an installation, and one per workspace. Browser tasks need the Docker-based sandbox executor and are not available on Kubernetes.

**The built-in browser for reading pages** is not part of an installation made with the installers (Linux, macOS, Windows or the web installer) nor of the Kubernetes chart, so there is nothing to start for it; leave `PLAYWRIGHT_MCP_ENABLED=false`. Browser tasks above, and MCP servers you run yourself and register under AI Resources, work without it. It is available only when ErezAgent is run from its source code, as two containers: a small front that checks a shared token, allows read tools only and lets the browser reach only the sites listed in its **Tool policy**, and the browser itself on an internal network with no route to the API, the worker, the database or your local network. One browser is shared, so it serves an installation that hosts a single workspace.

**Canva** needs nothing on the server: each venture's owner pastes their own Canva integration on the Connectors page. `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` are only for running one shared integration for every venture.

**Slack, Outlook and Zoom** (v4.107.2) each sign in through an app you register once at the provider. The settings are optional and blank by default: `SLACK_CLIENT_ID` / `SLACK_CLIENT_SECRET`, `MICROSOFT_CLIENT_ID` / `MICROSOFT_CLIENT_SECRET` / `MICROSOFT_TENANT` (`common` unless you limit who may sign in) and `ZOOM_CLIENT_ID` / `ZOOM_CLIENT_SECRET`. Since v4.121.0 the instance administrator saves the client ID and secret of each connector under **Settings > Installation > Connection keys**, where they are used at once (`MICROSOFT_TENANT` stays in `.env`); values kept in `.env` keep working and need a restart of the API and the worker. The redirect address to enter at each provider is your public address followed by `/api/connectors/oauth/callback`, so the installation must be reachable by your browser at that address (the providers call nothing on your server). The server needs outbound HTTPS to `slack.com`, `login.microsoftonline.com`, `graph.microsoft.com`, `zoom.us` and `api.zoom.us`. The Admin Guide lists the steps and the permissions for each app. Since v4.120.1 the Microsoft app also serves the Outlook mail, Outlook calendar and OneDrive connections people make for themselves; it then needs three more delegated permissions (`Calendars.Read`, `Contacts.Read`, `Files.Read`) and, for personal Outlook.com accounts, the account type that includes personal Microsoft accounts. A file a person asks the assistant to read from OneDrive is downloaded from the address Microsoft gives for it, over HTTPS.

### Data gateway for business databases (v4.117.0)

The data gateway is a small container, `data-gateway`, that connects to the databases an owner adds as data sources (PostgreSQL, Microsoft SQL Server, MySQL, MariaDB) and reads them with a login that can only read. It runs next to the other services and needs no setting from you:

- **Networks.** It is on two networks of its own, `data_gateway_internal` (shared only with `api` and `worker`, which call it with a shared token) and `data_gateway_egress` (its only way out). It is not on the default network, so it cannot reach this installation's own database or Redis. It runs with a read-only file system, no added privileges, all Linux capabilities dropped, 512 MB of memory and no stored data, and holds no encryption key and no AI key.
- **Settings in `.env`.** `DATA_GATEWAY_URL` (`http://data-gateway:8080`) and `DATA_GATEWAY_INTERNAL_TOKEN` are written by the install and upgrade scripts and by the web installer; keep the token as it is. While the token is empty the container starts and refuses every call, and the **Data sources** tab says the service is not set up. `DATA_GATEWAY_CUSTOMER_NETWORKS` is optional (below).
- **What it may reach.** Only the address the owner approves for each source. It never connects to this machine's own addresses, to other services of ErezAgent, to cloud metadata addresses, or to ports below 1024 and the ports of other services. A database on a private address works after the owner approves the addresses shown on the approval card. Open the database port to the machine that runs ErezAgent in the database server's firewall (5432 PostgreSQL, 1433 SQL Server, 3306 MySQL and MariaDB).
- **A database in a container on the same machine.** Attach that container to the gateway's outside network, `docker network connect <project>_data_gateway_egress <container>`, set `DATA_GATEWAY_CUSTOMER_NETWORKS` in `.env` to that network's address range (the range is at most /16), and run `docker compose up -d data-gateway`. The owner still approves the source's address.
- **Check it.** `docker compose ps data-gateway` shows it healthy; **Connector Center > Data sources > Test connection** on a source proves the whole path.
- **Backups and recovery.** Nothing of the gateway is stored. After a restore, every data source asks to be checked again before anything connects (Recovery Guide).

### Outbound addresses (since v4.120.0)

ErezAgent needs only outbound HTTPS (port 443) to work; it opens no inbound connection to the vendor. On a network that
restricts egress, allow these addresses:

| Address | Who connects | What for |
|---|---|---|
| `license.erezagent.com` | the **api** and **worker** containers | the daily license check, connecting with an activation code, and the update check in Settings > System Updates (signed release information) |
| `downloads.erezagent.com` | the computer that runs the installer or the upgrade script, and the **api** and **worker** containers | the release files: installers, `erezagent-deploy-<version>.zip` and its signed `manifest.json`; for the containers, the update check when the license server gives no answer (the signed information about the newest release and the signed list of withdrawn versions) |
| `ghcr.io` and Docker Hub (`registry-1.docker.io`) | Docker on the server | the ErezAgent images and the database, cache and monitoring images |
| the AI providers you set up (for example `api.anthropic.com`, `api.openai.com`) | the **api** and **worker** containers | AI work, with your own keys |

The update check asks `license.erezagent.com` first and `downloads.erezagent.com` second; it contacts no other
address. Other optional outbound calls (connectors, the daily
exchange rate, the morning briefing's public lookups, Telegram, provider reporting) are described with their features.

One optional feature uses other ports than 443: a mailbox that a person connects by IMAP (since v4.120.1). The **api**
and **worker** containers then connect to the mail servers that person entered, on port 993 (IMAP) and on port 465 or
587 (SMTP, only when sending was set up). Only public addresses are accepted, always with TLS and a verified
certificate. These connections do not use `HTTPS_PROXY`. If you do not allow these ports, people can still connect
Gmail and Outlook, which use port 443.

**Proxies.** The api and worker containers follow the standard `HTTPS_PROXY` and `NO_PROXY` settings in `.env`; put
the internal addresses of your own services (the database, Redis, a local AI server) in `NO_PROXY`. The installer and
the upgrade scripts download through the proxy settings of the shell they run in (`HTTPS_PROXY` on Linux and macOS).
Docker pulls images through the proxy set for the Docker engine itself. Requests to the license server never follow a
redirect. One exception: provider reporting does not use a proxy (see "Outbound access for provider reporting" below). Without any internet access, download the release folder on another computer, set `EREZAGENT_DEPLOY_ARCHIVE`
(see "Updating ErezAgent"), set `LICENSE_SYNC=off` and install a license file.

#### The license check

An installation that was connected to the license server with a code from the customer portal checks its license once
a day and receives a renewed license by itself. The **api** container (when the owner connects or chooses to check)
and the **worker** container (the daily check) make outbound HTTPS requests to `license.erezagent.com`, port 443. If
your firewall restricts egress, allow those two containers to reach that address. The requests follow the standard
`HTTPS_PROXY` and `NO_PROXY` settings, and never follow a redirect.

Each request carries the installation's id, the id of its license, the ErezAgent version, the time and a counter.
Nothing about your business, your people or your usage is sent.

- **A site with no internet.** Set `LICENSE_SYNC=off` in `.env` and restart the api and the worker. No request is made,
  and the installation runs on the license file you install by hand.
- **When the server cannot be reached.** Nothing changes at first: the installation keeps working on the license it
  holds and tries again within the hour. After 30 days without contact the owner sees notices for 30 more days, and
  after that the installation runs in a limited mode in which data can still be read, exported and backed up, until
  the next successful check (see "License Installation").
- **`LICENSE_ACTIVATION_CODE`** is optional: a one-time code placed in `.env` is used once, within a few minutes of the next start of the
  worker. Once it was used, the installer removes it from `.env` by itself (usually within 20 minutes of the installation; otherwise the
  next upgrade does). You can also enter the code on the license screen. The installers write it for you: `bash install.sh --activation-code <code>`,
  `.\install.ps1 -ActivationCode <code>`, or the "Activation code" field on the plan step of the web installer. The code is not shown in
  the installer's output. On Windows, a code given before a restart that turning on WSL needs is not kept: enter it on the license
  screen after the installation.
- **`LICENSE_TEST_NOW`** must stay blank. The api and the worker do not start when it has a value on a production
  installation; the install and upgrade scripts clear it.

### Outbound access for provider reporting (optional, since v4.94.0)

An owner can connect the installation to a managed-service provider (Settings > Provider / Managed Service). Nothing is
sent until they do. When connected, the **api** container (enrollment, owner actions) and the **worker** container (the
report, about every 15 minutes) make outbound HTTPS requests to the single address in the enrollment string, port 443 by
default. If your firewall restricts egress, allow those two containers to reach that address; nothing else is needed.
The request uses the system CA store, does not follow redirects and **ignores the `HTTP_PROXY` / `HTTPS_PROXY`
environment variables**, so an installation that can only reach the internet through a corporate proxy cannot use this
feature. The address must be a public https address; localhost, private networks, cloud metadata addresses and this
stack's own service names are refused. Keep the server clock accurate (NTP): a request whose timestamp is more than 5
minutes off is rejected by the provider.

## Monitoring

### Container health

```bash
docker compose ps
docker compose logs api --tail=50 -f
```

### Resource usage

```bash
docker stats
```

### Disk usage

Images take about 20 GB with the previous version kept for rollback (about 11 GB more with Android builds). Upgrades
check free space on Docker's disk before downloading and stop with nothing changed when it is not enough (`--force` /
`-Force` continues anyway). Only what must be downloaded is counted: an image that is unchanged from the one already on
the server is not (this needs the registry to answer; when it does not, the full size is assumed). After a successful
upgrade the images of older ErezAgent versions are removed, keeping the current and the previous version and the
version the installation was running before the upgrade; `--no-prune` / `-NoPrune` keeps them. Rollback to the previous version works without
internet access while its images are still on the server. On Windows (ErezAgent's WSL distribution) and on a Mac (Docker
Desktop) freed space is available to Docker again, but the virtual disk file on your computer does not shrink by itself;
on Windows keep room on the drive that holds the data folder.

```bash
df -h
du -sh /path/to/erezagent/data/
```

Grafana (`http://localhost:3001`, `admin` / `GRAFANA_ADMIN_PASSWORD` from `.env`) ships with 6 dashboards covering 35+ Prometheus metrics; Loki collects logs from every service. Its alerts go to the application over the internal network with the shared secret `GRAFANA_ALERT_WEBHOOK_SECRET` (written by the installers), and the application tells the owner in the app and on the Telegram chat linked in Settings. With `TELEGRAM_BOT_TOKEN` and `TELEGRAM_OWNER_CHAT_ID` in `.env` as well, the alert that the application is down goes straight to Telegram.

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| API won't start | Missing or invalid required `.env` variable | `docker compose logs api` -- look for `ValidationError` |
| Frontend shows a blank page | API unreachable from the browser | Verify `docker compose ps` shows `api` healthy (leave `VITE_API_BASE_URL` empty in Docker; nginx proxies the API), then `curl http://localhost:8000/api/health` |
| Caddy can't get an SSL certificate | Domain not pointing at this server yet | Check DNS propagation: `dig yourdomain.com`; confirm ports 80/443 are open |
| `docker compose exec api alembic upgrade head` fails | Migration state conflict | `docker compose exec api alembic current` to check the current revision, then compare against `EXPECTED_MIGRATION_HEAD` on the System Health page |
| `column ... does not exist` / `relation ... does not exist` in worker/connector/security logs right after a fresh install or upgrade | `worker`, `connector_service`, and `security_service` started before `api` finished migrations | `docker compose pull && docker compose up -d` -- the current compose file makes those three services wait on `api: condition: service_healthy` before starting |
| Locked out (forgot password or lost authenticator) | -- | Use **Forgot password?** on the login page, or `docker compose exec api python -m scripts.reset_credentials <username>` -- see "Account Recovery" in `ADMIN_GUIDE.md` |
| API or worker refuses to start with a message about a secret or `LICENSE_MODE` | In production the secrets must be at least 32 characters and not placeholders, and `LICENSE_MODE=dev` is not allowed | The install and upgrade scripts correct these values in `.env` and print the API's reason when it still cannot start. To fix it by hand: set long random values for `JWT_SECRET_KEY` and `EREZAGENT_API_KEY` (`openssl rand -hex 32`) and a real `LICENSE_MODE`, then `docker compose up -d --force-recreate api worker` |
| A `docker compose` command stops with "EREZAGENT_VERSION is not set" | `.env` has no `EREZAGENT_VERSION` line; the compose file has no default version and refuses to start unpinned images | Add `EREZAGENT_VERSION=<version>` to `.env` (the install and upgrade scripts write it), then run the command again |
| An upgrade said it succeeded, but the app (and the guides) still show the old version | An installer folder older than v4.91.5 wrote the new version into the `VERSION` file while `.env` had no `EREZAGENT_VERSION` line, so Docker kept starting the old images (tagged `latest`) | Refresh the installer folder once (see "Updating ErezAgent"), then run the upgrade again: it reads the version from the running API, finds that the services are behind, and completes the upgrade. By hand: add `EREZAGENT_VERSION=<version>` to `.env`, then `docker compose pull` and `docker compose up -d --force-recreate` |
| The app still shows the old version after an upgrade | A shell variable or an override file pins another tag for the `erezagent-` images | Check `docker compose config` lists the version you downloaded for the `erezagent-` images, remove the variable or override, then `docker compose up -d --force-recreate`. The upgrade script stops with a message if something else decides the tag |
| API stops at the database-migration step on a new install | `CREDENTIAL_ENCRYPTION_KEY` is not a valid Fernet key | Generate one with the Fernet key command shown in the CHANGELOG, set it in `.env`, then `docker compose up -d --force-recreate api worker` |
| Upgrade fails with `Invalid version format: Not a valid semver string: 'unknown'` | No `VERSION` file exists yet in the install directory, so the upgrade script can't determine what's currently installed | Run `docker compose pull && docker compose up -d && docker compose exec api alembic upgrade head` once manually -- this also writes the `VERSION` file -- then use the upgrade script normally for future upgrades |
| Backup Center > Recovery says the application is not allowed to write to its backup folder; no recovery point is taken (Linux) | The folder behind `BACKUP_HOST_PATH` (`./backups`) belongs to the person who ran the installer, and the application runs as another user | Run `installer/upgrade.sh` again (since v4.106.1 it hands the folder the installer made, never its contents, to the application), or `sudo chown 100:101 <folder>`; for a folder you chose that holds your own files, or a share that maps root away, the script changes nothing and prints this command (or `sudo setfacl -m u:100:rwx <folder>`). Take a recovery point again afterwards |
| Uploaded documents or vault notes fail to save with a permission error after an upgrade | A data volume created by an older release is owned by another user | Run the next upgrade with `installer/upgrade.sh`, which repairs ownership, or `chown -R appuser:appgroup <dir>` from a one-off root container of the `api` image |
| Data retention seems paused (attention signal "Data retention paused: no recent backup") | No backup completed within `RETENTION_REQUIRE_BACKUP_WITHIN_HOURS` | Run a backup from Backup Center, or mark backups as managed externally |
| Database connection error | `POSTGRES_PASSWORD` in `.env` doesn't match what the `postgres_data` volume was initialized with | `docker compose logs postgres`; note that editing `POSTGRES_PASSWORD` after first install has no effect on an existing data volume -- see the password-rotation guidance in `ADMIN_GUIDE.md` |
| System Health shows a migration-head mismatch (`Current: N, Expected: M`) | Database migrations and the version you're running are out of step | `docker compose exec api alembic upgrade head`, then `docker compose pull && docker compose up -d` to make sure you're on matching images |
| Windows: the `docker compose` commands of this guide are not found | On Windows ErezAgent runs inside its WSL distribution | Open it with `wsl -d ErezAgent`, then `cd /opt/erezagent` and run the command there |
| Windows: ErezAgent cannot be reached from another device | Access from other devices is off, or the network is set to Public on a computer that is not a server | Run `& "$env:ProgramData\ErezAgent\bin\erezagent-host.ps1" status` as administrator; `expose on` turns access on, and setting the network to Private in Windows Settings opens it on that network |
| Windows: the installer stops because a port is in use | Another program (IIS, Docker Desktop's containers) holds 80, 443 or another port ErezAgent publishes | Stop that program or free the port, then run the installer again; nothing was changed |
| Windows: the web installer says some of its setup scripts, or its temporary files, were removed | Security software or a cleanup program removed files from the folder the installer unpacks itself into (under `%TEMP%`), or Windows removed that folder when a remote session signed out | Open **Windows Security > Virus & threat protection > Protection history** (or your security program's log), allow the ErezAgent installer, and start it again. Or install without it: unpack the release zip, open Windows PowerShell as administrator in that folder and run `.\install.ps1`. The installer log (`%LOCALAPPDATA%\ErezAgent\installer-logs`) has the details for support |
| The web installer's upgrade cannot download the release | The computer cannot reach `downloads.erezagent.com` | On a computer that can, download `erezagent-deploy-<version>.zip` from `https://downloads.erezagent.com/releases/<version>/`, copy it to this computer and set `EREZAGENT_DEPLOY_ARCHIVE` to its path before starting the installer |
| "Version ... was withdrawn and is no longer installed" | The vendor withdrew that version | Install or upgrade to a later version; nothing was changed |
| "The list of withdrawn versions could not be checked" | The computer cannot reach `downloads.erezagent.com` | Restore the connection and run the same command again; nothing was changed |
| "The signed build list ... could not be used" or an image "DOES NOT match the build list" | The build list could not be downloaded, or a downloaded image is not the one that was built for the release | Check the connection to `downloads.erezagent.com` and run the same command again (it downloads the images again). Without access, copy `build.json` from the release folder and set `EREZAGENT_DEPLOY_BUILD_LIST` to its path. If an image still differs, do not start it and ask your provider |
| Windows: the installer asks to update WSL while other programs run in WSL | Updating WSL briefly stops everything that runs in WSL | Agree when a short stop suits you, or run `wsl --update --web-download` as Administrator at a convenient time and then run the installer again |
| Linux: a local AI server (Ollama) on the same computer is not reached | It listens only on `127.0.0.1` | Let it listen on all addresses (see "Local AI server on the same Linux computer") and keep its port closed to other computers |

---

## Support

| Plan | Support channel |
|---|---|
| Starter, Builder, Agency, Business, Business Plus | Email support |
| Enterprise and Provider (custom-priced) | SLA-backed support |

Response times and SLA terms are not defined by the product; see your plan agreement.