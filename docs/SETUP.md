# ErezAgent -- Setup Checklist

A checklist for setting up an installation by hand with Docker Compose: the settings file, starting the services
and checking that everything runs. Most installations use the guided installer instead, which does these steps
for you (see `docs/DEPLOYMENT_GUIDE.md`).

---

## Prerequisites

| Requirement | Version | Check |
|---|---|---|
| Docker Engine | >= 24 | `docker --version` |
| Docker Compose | >= 2.17 | `docker compose version` |

Follow this checklist on Linux or macOS. On Windows the installers turn on WSL 2 and run ErezAgent in a Linux distribution of its own named ErezAgent with Docker Engine inside it, so Docker Desktop is not needed; use `install.ps1` or the web installer there (see `docs/DEPLOYMENT_GUIDE.md`). The installers check the Docker engine itself (Engine 24 or newer, Compose 2.17 or newer). On Linux, `bash install.sh --install-docker` (from the installer folder) installs Docker Engine from Docker's official package repository after asking, and `bash install.sh --check` reports whether the machine is ready.

The installation needs outbound HTTPS (port 443) to `license.erezagent.com` (the daily license check and the update check) and to `downloads.erezagent.com` (releases and their signed lists). On a network with a proxy, set `HTTPS_PROXY` and `NO_PROXY` in `.env`. A site without internet sets `LICENSE_SYNC=off` and uses a license file (see "License verification key" below).

---

## Step 1 -- Download the Installer Folder

The release folder `https://downloads.erezagent.com/releases/<version>/` holds the installer archive of each
release (`<version>` is the release you install, for example `4.120.0`).

```bash
curl -fLO https://downloads.erezagent.com/releases/<version>/erezagent-deploy-<version>.zip
unzip erezagent-deploy-<version>.zip
cd erezagent-deploy-<version>
```

The folder holds `docker-compose.yml`, `env.example`, the install, upgrade and rollback scripts, the Helm chart and,
under `docs/`, this checklist with the product overview, the Kubernetes guide, the release notes and the trademark
notice.

---

## Step 2 -- Environment Variables

```bash
cp env.example .env
```

Open `.env` and fill in the values below (`env.example` documents every other setting; the rest have working defaults):

### Required for the system to start

| Variable | Where to get it |
|---|---|
| `EREZAGENT_VERSION` | The release you install: the content of the `VERSION` file in the installer folder |
| `EREZAGENT_API_KEY` | Generate: `openssl rand -hex 32` |
| `CREDENTIAL_ENCRYPTION_KEY` | Generate: `openssl rand -base64 32 | tr '+/' '-_'` |
| `JWT_SECRET_KEY` | Generate independently of the API key: `openssl rand -hex 32` |
| `ADMIN_PASSWORD` | A strong password for the first admin account (`ADMIN_USERNAME`, default `admin`) |
| `POSTGRES_PASSWORD` | Any secure password; use the same password inside `DATABASE_URL` (and `APP_DATABASE_URL`, with `POSTGRES_APP_PASSWORD`) |
| `POSTGRES_APP_PASSWORD` | Any secure password: the password of the role the application connects as (`POSTGRES_APP_USER`, default `erezagent_app`) |
| `REDIS_PASSWORD` | Any secure password; use the same password inside `REDIS_URL` |
| `GRAFANA_ADMIN_PASSWORD` | Any secure password (the Grafana admin login) |
| `DOC_RENDERER_INTERNAL_TOKEN` | Generate: `openssl rand -hex 32` (shared secret between the API and the document renderer) |
| `SANDBOX_EXECUTOR_INTERNAL_TOKEN` | Generate: `openssl rand -hex 32` (shared secret between the API and the sandbox executor) |

With `APP_ENV` other than `development` (the `env.example` default is `production`) the API refuses to start while `POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `GRAFANA_ADMIN_PASSWORD`, `DATABASE_URL` or `REDIS_URL` still hold the placeholders from `env.example`.

### Required for AI functionality

| Variable | Where to get it |
|---|---|
| `ANTHROPIC_API_KEY` | https://console.anthropic.com |
| `OPENAI_API_KEY` | https://platform.openai.com |

To look around without AI keys, set `MODEL_PROVIDER_OVERRIDE=mock`: every screen works and the mock provider returns canned replies at no cost. Other AI providers (Google, Mistral, DeepSeek, xAI, ...) are configured in the same `.env`; see `env.example`.

### Optional for Telegram (the assistant, reminders and approvals)

| Variable | Where to get it |
|---|---|
| `TELEGRAM_BOT_TOKEN` | Create a bot via @BotFather on Telegram |
| `TELEGRAM_WEBHOOK_SECRET` | Optional. Any value of letters, digits, `_` and `-` (for example `openssl rand -hex 32`). With a public https address (`DOMAIN` / `FRONTEND_URL`) it makes Telegram deliver messages by webhook, which the worker registers by itself |

Since v4.107.0 each owner links their own chat in the web app: **Settings > Assistant > Connect Telegram**, send `/link`
and the code to the bot, then type the six-digit number the bot answers. On a laptop or any machine without a public
https address nothing else is needed: the worker fetches new messages every few seconds. `TELEGRAM_OWNER_CHAT_ID` is the
older way to name the chat; it still works on an installation with one workspace until a chat is linked.

### Optional for WhatsApp (the owner's channel and customer document requests)

| Variable | Where to get it |
|---|---|
| `WHATSAPP_APP_SECRET` | The App Secret of your Meta app (App settings > Basic). One Meta app serves the whole installation |
| `WHATSAPP_VERIFY_TOKEN` | Any long random text you choose; enter the same value as the verify token of the webhook in the Meta app |

WhatsApp needs a public https address. Since v4.121.0 both values can also be saved after the start, under
**Settings > Installation > Connection keys**, without editing `.env`; the Admin Guide lists the steps.

### Optional: e-mail notices (the morning message, approvals and alerts)

| Variable | Where to get it |
|---|---|
| `EMAIL_PROVIDER` | `mock` (the default) keeps notices in the app and on Telegram and writes e-mail only to the log. `gmail` sends through the Google connection made on the Connectors page; `sendgrid` sends through SendGrid. |
| `EMAIL_FROM_ADDRESS` | The sender address: your own address for `gmail`, a sender verified in SendGrid for `sendgrid`. |
| `SENDGRID_API_KEY` | Only for `sendgrid`: a key with the Mail Send permission. |

Restart the `api` and `worker` services after a change (`docker compose up -d api worker`). To check it, the Customer
Readiness Check (System Health, Readiness tab) shows an **Email delivery** item, and **Platform Mgmt > Mail Log > Send Test
Email** sends one message to `OWNER_EMAIL`. Each person chooses the channels (in the app, Telegram, e-mail, phone) and the
times of the morning message, the evening close and the weekly review under **Settings > Assistant**; those three messages
reach every channel that is switched on, also with the default **What may interrupt you** setting of **Urgent only**.

### Optional for Slack notifications

| Variable | Where to get it |
|---|---|
| `SLACK_BOT_TOKEN` | Create app at https://api.slack.com/apps -> Bot Token Scopes: `chat:write`, `channels:read` |

### Optional for the Slack, Outlook and Zoom connectors

Leave these blank unless you want to use the connector. Each pair belongs to an app you register once at the
provider; the Admin Guide lists the steps and the permissions for each. The redirect address of every app is
your installation's address followed by `/api/connectors/oauth/callback`.

| Variable | Where to get it |
|---|---|
| `SLACK_CLIENT_ID`, `SLACK_CLIENT_SECRET` | api.slack.com/apps -> your app -> Basic Information |
| `MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET` | entra.microsoft.com -> App registrations -> your app (application ID; a client secret you create) |
| `MICROSOFT_TENANT` | Who may sign in: `common` (default), `organizations`, `consumers` or your directory (tenant) ID. The same app and setting serve the Outlook connector and the Outlook mail, Outlook calendar and OneDrive connections people make for themselves |
| `ZOOM_CLIENT_ID`, `ZOOM_CLIENT_SECRET` | marketplace.zoom.us -> Develop -> your General app -> App credentials |

### Optional for Build My Business

All four have working defaults; set them in `.env` only to change them.

| Variable | Default | Meaning |
|---|---|---|
| `TWIN_MAX_FILES_PER_BUNDLE` | `25` | Files allowed in one upload bundle |
| `TWIN_MAX_BUNDLE_MB` | `200` | Total size of one bundle in MB |
| `TWIN_ANALYSIS_COST_CONFIRM_USD` | `5.00` | Estimated cost above which the owner must confirm before analysis |
| `TWIN_SOURCE_RETENTION_DAYS` | `90` | Days uploaded files are kept after analysis (`0` keeps them) |

AI reading of uploaded documents stays off until the owner turns it on in Settings > Data & Privacy. For fully local analysis, run Ollama, set `OLLAMA_BASE_URL`, and run `ollama pull qwen2.5vl` for scanned pages and images.

### Optional: browser tasks and the built-in browser sidecar

Browser tasks are off by default. To allow them on this installation set `BROWSER_ACTION_ENABLED=true`
(and optionally `BROWSER_ACTION_MAX_STEPS`, default 20), restart the api and worker, then turn them on
in Settings > Browser tasks. The optional built-in browser sidecar (`docker compose --profile mcp up -d`)
also needs `PLAYWRIGHT_MCP_ENABLED=true` and `PLAYWRIGHT_MCP_TOKEN` (the installers generate it; for a
hand-made `.env` use any long random value, for example `openssl rand -hex 32`). Neither is available on Kubernetes.

### Optional: Canva

Leave `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` blank. Each venture connects its own Canva integration on the
Connectors page (the Canva card shows the redirect address and the permissions to turn on in Canva). Set the two keys
only if you want one shared Canva integration for every venture, then restart the api and worker.

### Optional: your own mailbox, calendar and files

Every owner, operator and observer account can connect its own mailbox, calendar and files on the Connectors page,
under **Only me** (since v4.120.1; owners only before). No new variable is needed.

- **Google (Gmail, Google Calendar, Google Drive).** The personal connections reuse the Google OAuth client of the
  business connectors (`GMAIL_CLIENT_ID`, `GOOGLE_CALENDAR_CLIENT_ID`, `GOOGLE_DRIVE_CLIENT_ID`). Add `gmail.readonly`,
  `gmail.send`, `calendar.readonly` and `drive.readonly` to the Google consent screen.
- **Microsoft (Outlook mail, Outlook calendar, OneDrive).** They reuse the Microsoft app of the Outlook connector
  (`MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET`, `MICROSOFT_TENANT`). The app needs the delegated Microsoft Graph
  permissions `offline_access`, `User.Read`, `Mail.Read`, `Mail.Send`, `Calendars.Read`, `Calendars.ReadWrite`,
  `Contacts.Read` and `Files.Read`, and, if people connect personal Outlook.com accounts, the account type "Accounts in
  any organizational directory and personal Microsoft accounts" with `MICROSOFT_TENANT=common`. The redirect address is
  the same as for every connector. The Admin Guide has the steps.
- **Another mailbox (IMAP).** Nothing to set up on the server. The api and worker containers need outbound access to the
  mail servers people name, on ports 993 (IMAP) and 465 or 587 (SMTP).
 The optional reading of a mailbox for financial documents (v4.110.0) uses the same connection and needs no new variable and no extra permission: it uses only the `gmail.readonly` access. An owner allows it under Executive Office > Personal Finances after the workspace's AI analysis consent is on.

### License verification key

`LICENSE_PUBLIC_KEY` ships pre-filled with the vendor public key, and a blank value behaves the same. A signed license file
is verified against it (or through the certificate chain inside the file after a vendor key rotation), so nothing needs to
be set. Change it only to trust a different issuer. Since v4.120.0 a license bought in the customer portal arrives online: connect
the installation once with the activation code in Settings > License and installation (or set `LICENSE_ACTIVATION_CODE` before the
first start; it is used once; an interactive installation also asks for it, and **I have a license** on the first screen takes it too), and it checks its license about once a day while `LICENSE_SYNC=on`. For a site without internet set
`LICENSE_SYNC=off` and paste a signed license file in Settings > Platform License. Either way the license is stored in the
`license_data` volume, so it survives restarts and upgrades; leave `LICENSE_FILE_PATH` blank unless you provide the file yourself.
Leave `LICENSE_TEST_NOW` blank.


---

## Step 3 -- Start Infrastructure

```bash
# Start all services (frontend, API, worker, connector, security, sandbox-executor, doc-renderer,
# PostgreSQL, Redis, Caddy, and the observability stack: Prometheus, Grafana, Loki, Tempo, ...).
# The optional playwright-mcp and cloudflared services start only with their compose profiles.
# The images are public: no login is needed.
docker compose pull
docker compose up -d

# Verify all services are healthy
docker compose ps
```

All services should show status `healthy` or `running`. If postgres shows unhealthy:
```bash
docker compose logs postgres
```

---

## Step 4 -- Database Migrations

The API container runs `alembic upgrade head` automatically on every start (the current head is shown on the System Health page),
so a new installation needs no manual step. To re-run or inspect it:

```bash
docker compose exec api alembic current
docker compose exec api alembic upgrade head
```

Verify:
```bash
docker compose exec postgres psql -U erezagent -d erezagent -c "\dt"
```
You should see a list of several hundred tables.

---

## Step 5 -- Verify Backend API

```bash
curl http://localhost:8000/health
# Expected: {"status": "ok", "version": "<installed version>", ...}  (unauthenticated; also checks PostgreSQL and Redis)
```

On a cold start the API can take about two minutes to answer while it prepares the database; its container
health-check grace period is 180 seconds. Wait for `docker compose ps` to show `api` healthy before concluding
that something is wrong.

---

## Step 6 -- Open the Application

Open http://localhost:3000 and sign in with `ADMIN_USERNAME` / `ADMIN_PASSWORD` from your `.env`. With a public
`DOMAIN` set in `.env`, open `https://<your domain>` instead; Caddy obtains the certificate by itself.

Since v4.121.0 most everyday settings and the installation's keys for other services can be changed later in the app,
under **Settings > Installation**; to review the values that stay in `.env` on an installation made with the installers,
run `bash installer/install.sh --reconfigure` (Windows: `.\installer\install.ps1 -Reconfigure`).

---

## Step 7 -- Verify Observability Stack

| Service | URL | Credentials |
|---|---|---|
| Grafana | http://localhost:3001 | admin / the `GRAFANA_ADMIN_PASSWORD` value in your `.env` |
| Prometheus | http://localhost:9090 | none |
| Loki | http://localhost:3100 | none (internal only) |

In Grafana:
1. Go to Dashboards -> Browse
2. You should see 6 pre-provisioned dashboards (System Overview, Agent Workforce, etc.)

---

## Optional -- Connect to a Provider

If a provider or managed-service partner enrolled this installation, the owner can connect it in
**Settings > Provider / Managed Service**: paste the enrollment string, check the provider's address, tick the
consent box and connect. Nothing is sent before that, and it can be paused or disconnected at any time (see
`ADMIN_GUIDE.md`). No `.env` setting is involved. The installer `docker-compose.yml` needs `EREZAGENT_VERSION` in
`.env` (the install and upgrade scripts write it) and Docker Compose 2.17 or newer.

## Common Issues

### Port conflicts

Ports published on the host (all but Caddy are bound to `127.0.0.1`):
- `80` / `443` -- Caddy (the public entry point)
- `3000` -- Frontend
- `8000` -- API
- `3001` -- Grafana
- `9090` -- Prometheus
- `3100` -- Loki
- `3200` / `4318` -- Tempo query / OTLP ingest
- `8080` -- cAdvisor
- `9100` -- node_exporter

PostgreSQL (`5432`), Redis (`6379`), the worker's metrics port and the optional Playwright MCP sidecar (`3100`, started with `--profile mcp`) are container-internal and are not published to the host.

If any port is in use: edit `docker-compose.yml` to remap.

### Permission errors on uploaded files or vault notes

The API and worker run as a non-root user. The installer's `install`, `upgrade` and `rollback` scripts (and the web installer) repair ownership of the data directories (`/vault`, `/repos`, `/creative-assets`, `/generated-documents`, `/persona-assets`, `/app/license`) automatically; with a plain `docker compose up` on an older volume, or your own mounts, make them writable by the app user (`chown -R appuser:appgroup <dir>` from a one-off root container of the api image).

### pgvector extension missing

If you see `could not open extension control file` for pgvector:
```bash
docker compose exec postgres psql -U erezagent -d erezagent -c "CREATE EXTENSION IF NOT EXISTS vector;"
```

### Migrations stop with "out of shared memory"

A fresh install takes several thousand relation locks during the migration run. The bundled PostgreSQL is started with
`max_locks_per_transaction=256`. If you point `DATABASE_URL` at your own PostgreSQL, set `max_locks_per_transaction` to at
least 256 (default 64; needs a restart) before the first start. Each migration commits on its own, so a run that stopped
resumes where it left off.

### Client IP shows as the proxy address, or the API will not start

The API trusts `X-Forwarded-For` only from loopback and private-range peers (`127.0.0.0/8`, `10.0.0.0/8`,
`172.16.0.0/12`, `192.168.0.0/16`). A reverse proxy on a public address is shown as the client address.
With `APP_ENV` other than `development` the API also refuses to start when `DISABLE_AUTH=true`, and with
`APP_ENV=production` when `APP_DATABASE_URL` is empty; the installers fill `APP_DATABASE_URL` from
`POSTGRES_APP_PASSWORD`. It also refuses to start with `LICENSE_MODE=dev` or a `JWT_SECRET_KEY` / `EREZAGENT_API_KEY`
under 32 characters; the install and upgrade scripts correct these in an existing `.env` and print the API's reason when it
still cannot start (`docker compose logs api` shows the same sentence, "Refusing to start: ...").

### API key not working

Make sure you copied the exact value from `.env` -- no trailing spaces or newlines.
Send it as `Authorization: Bearer <key>` on authenticated routes (`/health` needs no key) (a plain API key is one of three accepted
credentials -- the others are a browser session cookie or a login JWT).

### Alembic `Can't locate revision`

The database points at a migration this image does not contain, usually because the running image is older or newer than the database (`installer/rollback.sh` / `rollback.ps1` revert the schema for you when you roll back to an older version; a manual image downgrade does not). Check with `docker compose exec api alembic current` and `alembic history`, then pull the image/release that matches the database (`docker compose pull && docker compose up -d`) so the missing migration files are present, and run `alembic upgrade head`. Do not `alembic stamp` over a mismatch: it makes the schema and the recorded revision disagree. Stamping is a last resort only; take a database backup first and confirm the schema really matches the target revision.

### After upgrading to v4.107.0 by hand

- The first `docker compose up -d` recreates the `api` and `worker` containers once: they join a new internal network
  used by the optional browser sidecar. The sidecar no longer publishes host port `3101`.
- Add the new optional keys from `env.example` to your `.env` (`BROWSER_ACTION_ENABLED`, `BROWSER_ACTION_MAX_STEPS`,
  `PLAYWRIGHT_MCP_TOKEN`, `CANVA_CLIENT_ID`, `CANVA_CLIENT_SECRET`, `PROMETHEUS_URL`); the install and upgrade scripts do
  this for you.
- The database is updated when the API starts. One step of this update is one-way (it permanently removes the saved
  inputs and outputs of earlier personal skill runs from the run history), so take a recovery point or a database dump
  first if you want to be able to go back to v4.106.2.
- Telegram: link your chat again as described above; the worker registers the webhook itself, so no `setWebhook` call.
- A workspace in `local_only` mode needs a local model (Ollama) for any AI work.

### After upgrading to v4.107.1 by hand

- The database is updated when the API starts. The update adds the currency fields and the Israeli VAT setting for plan purchases,
  marks every existing subscription as a dollar subscription and inserts no rows. It is reversible.
- There is no new key in `env.example` and nothing to add to your `.env`.
- Plan prices stay in US dollars. A plan checkout for a buyer in Israel is shown and charged in shekels with Israeli
  VAT (18% until the platform owner changes it under Licensing > Plans), using the exchange rate the stack already
  refreshes every day; with no current rate stored, a shekel checkout asks the buyer to try again shortly.

### After upgrading to v4.111.0 by hand

- The database is updated when the API starts. The update adds two tables (a record of each model choice and the verified
  results by kind of work), a few fields on existing tables, nine routing settings and the read-only skill Explain model
  choice. It inserts no sample or business rows and is reversible. The first start can take a little longer on a large call log, because
  three new indexes are built without blocking it.
- There is no new key in `env.example` and nothing to add to your `.env`.
- The worker has one new job (every 30 minutes, 194 in all). It runs a comparison of a new model only when the owner
  approved one with a typed spending cap, so it does nothing on a fresh stack.
- The daily search for new models and a comparison of a new model need real provider keys; with
  `MODEL_PROVIDER_OVERRIDE=mock` no provider is called.
- To receive e-mail notices set `EMAIL_PROVIDER` as described under e-mail notices above.

---

## Stopping Everything

```bash
docker compose down          # stops containers, keeps volumes (data preserved)
docker compose down -v       # stops containers AND deletes volumes (fresh start)
```
