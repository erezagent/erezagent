# ErezAgent -- Kubernetes Deployment Guide

**Helm chart version:** 5.3.0 | **App version:** 5.3.0

---

The Helm chart is the `helm/` folder of the installer archive `erezagent-deploy-<version>.zip`, in the release folder
`https://downloads.erezagent.com/releases/<version>/`. Download and unpack the archive, and run the commands of this
guide from the unpacked folder.

## Prerequisites

| Tool | Minimum version | Install |
|------|----------------|---------|
| kubectl | 1.28+ | https://kubernetes.io/docs/tasks/tools/ |
| Helm | 3.14+ | https://helm.sh/docs/intro/install/ |
| nginx-ingress | any | `helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx` |
| cert-manager | 1.14+ | see Step 2 below |
| A K8s cluster | 1.28+ | GKE / EKS / DigitalOcean / k3s / kind |

---

## Step 1 -- Install nginx-ingress

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --set controller.service.type=LoadBalancer
```

Note the external IP:
```bash
kubectl get svc -n ingress-nginx ingress-nginx-controller
```

Point your domain DNS A record to that IP before proceeding.

---

## Step 2 -- Install cert-manager

```bash
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.14.4/cert-manager.yaml

# Wait until all cert-manager pods are running
kubectl wait --namespace cert-manager \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/instance=cert-manager \
  --timeout=120s
```

---

## Step 3 -- Create the application namespace

```bash
kubectl create namespace erezagent
```

---

## Step 3b -- Provide PostgreSQL and Redis

The chart does **not** install a database or a cache by default (`postgresql.enabled: false`,
`redis.enabled: false`). Point the application at your own, through the `erezagent-secrets` Secret in the next step:

| Service | Requirement |
|---------|-------------|
| PostgreSQL 16 | The `pgvector` extension must be available (the first start runs `CREATE EXTENSION vector`); `pgcrypto` and `pg_trgm` too. The role in `DATABASE_URL` must be able to create those extensions and, for row-level security, to create the `erezagent_app` role (a superuser, or the managed service's admin role such as `rds_superuser`). Set `max_locks_per_transaction` to at least 256 (default 64): a fresh install takes several thousand relation locks during the migration run, and on the default setting it can stop with "out of shared memory". On a managed service set it in the parameter group (a restart is needed). Examples: a managed PostgreSQL 16 with pgvector, or `pgvector/pgvector:pg16` run as your own StatefulSet with `-c max_locks_per_transaction=256`. |
| Redis 7 | Any Redis 7 reachable from the pods. Require a password (`redis://:PASSWORD@host:6379/0`). |

The bundled Bitnami sub-charts are kept only so an existing release that already runs the bundled database keeps it (pinned by
`helm/Chart.lock`): **upgrading such a release without `--set postgresql.enabled=true` removes its PostgreSQL StatefulSet** (the
volume is kept, but the application loses its database until you restore the setting and your image overrides). For new installs,
use an external PostgreSQL 16 with pgvector.

If a NetworkPolicy-enforcing CNI is installed, also set `networkPolicy.enabled=true`: it limits each workload to the
traffic it needs. Its database and Redis egress rules are port-based (5432, 6379), so they work for external datastores.

---

## Step 4 -- Create Kubernetes Secrets

### 4a -- Application secrets (`erezagent-secrets`)

```bash
kubectl create secret generic erezagent-secrets \
  --namespace erezagent \
  --from-literal=EREZAGENT_API_KEY="$(openssl rand -hex 32)" \
  --from-literal=ANTHROPIC_API_KEY="sk-ant-..." \
  --from-literal=CREDENTIAL_ENCRYPTION_KEY="$(openssl rand -base64 32)" \
  --from-literal=DATABASE_URL="postgresql+asyncpg://erezagent:PASSWORD@your-postgres-host:5432/erezagent" \
  --from-literal=REDIS_URL="redis://:REDIS-PASSWORD@your-redis-host:6379/0" \
  --from-literal=JWT_SECRET_KEY="$(openssl rand -base64 32)" \
  --from-literal=ADMIN_USERNAME="admin" \
  --from-literal=ADMIN_PASSWORD="your-strong-password" \
  --from-literal=TELEGRAM_BOT_TOKEN="" \
  --from-literal=TELEGRAM_OWNER_CHAT_ID="" \
  --from-literal=TELEGRAM_WEBHOOK_SECRET="" \
  --from-literal=GMAIL_CLIENT_ID="" \
  --from-literal=GMAIL_CLIENT_SECRET="" \
  --from-literal=GITHUB_TOKEN="" \
  --from-literal=N8N_API_KEY="" \
  --from-literal=N8N_WEBHOOK_SECRET="" \
  --from-literal=STRIPE_SECRET_KEY="" \
  --from-literal=STRIPE_WEBHOOK_SECRET="" \
  --from-literal=SENDGRID_API_KEY="" \
  --from-literal=ELEVENLABS_API_KEY="" \
  --from-literal=OPENAI_API_KEY="" \
  --from-literal=VAPID_PUBLIC_KEY="" \
  --from-literal=VAPID_PRIVATE_KEY="" \
  --from-literal=VAPID_EMAIL="" \
  --from-literal=GRAFANA_ADMIN_PASSWORD="your-grafana-password" \
  --from-literal=SANDBOX_EXECUTOR_INTERNAL_TOKEN="$(openssl rand -base64 32)" \
  --from-literal=DOC_RENDERER_INTERNAL_TOKEN="$(openssl rand -base64 32)" \
  --from-literal=CLOUDFLARE_TUNNEL_TOKEN=""
```

> **Telegram webhook (optional).** `TELEGRAM_WEBHOOK_SECRET` is blank above, which keeps the worker reading Telegram by polling.
> To receive messages by webhook, put a secret of letters, digits, `_` and `-` there (for example the output of
> `python3 -c "import secrets; print(secrets.token_urlsafe(32))"`). The chart supplies the public `FRONTEND_URL` from your
> ingress host (see `configMap.FRONTEND_URL` in Step 5).

> **Monitoring alerts (optional).** The chart ships no Grafana. If a monitoring system of your own in the cluster
> (Grafana or Alertmanager) should tell the owner through the app, on the Telegram connection and the chat linked in
> Settings, add `--from-literal=GRAFANA_ALERT_WEBHOOK_SECRET="$(openssl rand -hex 32)"` to the Secret and send its
> webhooks to `http://<release>-api.erezagent.svc:8000/api/internal/monitoring-alerts` with the header
> `Authorization: Bearer <the same value>` (Grafana's webhook contact point: authorization scheme `Bearer`). Without
> the value that address refuses every request, and the ingress never forwards `/api/internal/` from outside. With
> `networkPolicy.enabled`, the api accepts only the ingress controller and the application's own pods; list your
> monitoring pods in `networkPolicy.monitoringIngressFrom` (empty by default), for example:
>
> ```yaml
> networkPolicy:
>   monitoringIngressFrom:
>     - namespaceSelector:
>         matchLabels:
>           kubernetes.io/metadata.name: monitoring
>       podSelector:
>         matchLabels:
>           app.kubernetes.io/name: grafana
> ```

> **Row-level security needs the non-superuser app role.** The application connects as `erezagent_app`, not as the
> privileged role in `DATABASE_URL`. The chart provisions it when you set `appDatabase.host` in Step 5; see
> "Row-level security" below. In production the `api` and `worker` pods do not start without `APP_DATABASE_URL`.

> **Sandbox Executor (v4.4.0)** runs with real Docker authority
> (`/var/run/docker.sock` via `hostPath`) and needs a **`ReadWriteMany`**
> `/repos` PersistentVolumeClaim shared with `api`/`worker` -- most default
> cloud block-storage classes (EBS `gp3`, GCE PD, Azure Disk) do **not**
> support RWX. See `helm/README.md` for the full requirements, including
> the Cloudflare Tunnel connector's (`cloudflared`, v4.5.0, optional)
> node-pinning constraint.

> **Shared storage**: uploaded documents and vault notes (`/vault`) and generated files
> (`/creative-assets`, `/generated-documents`, `/persona-assets`) are written by `api` and read by
> `worker` (and the other way round), so the chart provisions two more **`ReadWriteMany`** PVCs,
> `<release>-vault` and `<release>-assets` (`vaultStorage` / `assetsStorage` in `values.yaml`). They need
> an RWX-capable storage class, like `/repos`; check that your storage class supports `ReadWriteMany`
> before `helm upgrade`. With `enabled: false`, set `existingClaim` to your own PVC, or leave it empty to use
> a per-pod `emptyDir` (not shared between `api` and `worker`; for evaluation clusters only).

### 4b -- Bundled sub-chart secrets (only if you enable them)

Skip this for the default (external datastores). Only an existing release that keeps the bundled Bitnami PostgreSQL
(`postgresql.enabled=true`, with an image you supply) needs `erezagent-db-secret`; the bundled Redis (`redis.enabled=true`,
authentication on by default) needs `erezagent-redis-secret` with a `redis-password` key:

```bash
kubectl create secret generic erezagent-db-secret \
  --namespace erezagent \
  --from-literal=password="your-db-password"

kubectl create secret generic erezagent-redis-secret \
  --namespace erezagent \
  --from-literal=redis-password="your-redis-password"
```

### 4c -- Image pull secret (only for a private registry of your own)

The images are public and need no login. If you copy them into a private registry of your own, create a pull secret for
it:

```bash
kubectl create secret docker-registry ghcr-creds \
  --namespace erezagent \
  --docker-server=registry.example.com \
  --docker-username=your-registry-user \
  --docker-password="your-registry-password"
```

Then uncomment `imagePullSecrets` in `values.yaml` and point the image repositories at your registry.

---

## Step 5 -- Configure values

Edit `helm/values.yaml` (or create a `values-prod.yaml` overlay):

```yaml
configMap:
  ALLOWED_ORIGINS: "https://erezagent.yourdomain.com"
  # FRONTEND_URL: "https://erezagent.yourdomain.com"   # optional: empty derives it from ingress.host
  EMAIL_FROM_ADDRESS: "noreply@yourdomain.com"
  # Email and voice start disabled (mock), as in every other install path. Set a real provider and
  # its secret to turn them on: EMAIL_PROVIDER (sendgrid | gmail), TTS_PROVIDER / STT_PROVIDER
  # (elevenlabs | openai | voicebox). Sessions last 7 days by default (JWT_TTL_HOURS: "168").
  # EMAIL_PROVIDER: "sendgrid"
  # Daily data-retention job (04:00 UTC). Optional; these are the defaults.
  EVENT_RETENTION_DAYS: "90"
  AUDIT_LOG_RETENTION_DAYS: "730"
  RETENTION_REQUIRE_BACKUP_WITHIN_HOURS: "48"
  # Backups with no schedule: kept while among the newest N or younger than D days, then deleted
  # (archive file included) by the daily prune job. "0" for both = never prune them.
  BACKUP_MANUAL_KEEP_MIN: "10"
  BACKUP_MANUAL_KEEP_DAYS: "30"
  # Recovery points (v4.106.0). Optional; these are the defaults.
  RECOVERY_RESTORE_TEST_INTERVAL_DAYS: "7"
  RECOVERY_REQUIRE_OFFDEVICE: "true"
  RECOVERY_PRE_CHANGE_KEEP_DAYS: "14"
  # Build My Business (Business Twin Builder, v4.88.0). Optional; these are the defaults.
  TWIN_MAX_FILES_PER_BUNDLE: "25"
  TWIN_MAX_BUNDLE_MB: "200"
  TWIN_ANALYSIS_COST_CONFIRM_USD: "5.00"
  TWIN_SOURCE_RETENTION_DAYS: "90"   # "0" keeps uploaded files; a daily worker job (03:40 UTC) removes older ones
  # License verification key. The default is the vendor public key (also built into the images), so a
  # signed license file is verified with no setting; override only to trust a different issuer.
  # LICENSE_PUBLIC_KEY: "-----BEGIN PUBLIC KEY-----\\n...\\n-----END PUBLIC KEY-----"
  # Where customers buy or renew a license (the customer portal) and the vendor's billing mailbox, shown in
  # trial reminders and on the license screens. Optional; these are the defaults. The URL must be http or
  # https without an embedded user name or password. The address must be one plain name@domain.tld. A blank
  # or invalid value uses the default.
  VENDOR_CONTACT_EMAIL: "billing@erezagent.com"
  VENDOR_RENEWAL_URL: "https://license.erezagent.com"
  # Online license (v4.120.0). "on" (the default): a connected installation checks its license with the
  # license server once a day (outbound HTTPS to license.erezagent.com; HTTPS_PROXY is honored). "off": no
  # contact, for a site with a license file and no internet. Leave LICENSE_TEST_NOW blank.
  LICENSE_SYNC: "on"
  LICENSE_TEST_NOW: ""

# Row-level security: the database role the application connects as (see "Row-level security").
# Required in production: set the host your pods use to reach PostgreSQL.
appDatabase:
  host: "your-postgres-host"
  # port: 5432
  # name: erezagent
  # user: erezagent_app
  # password: ""            # empty = generated once and kept across upgrades
  # options: "ssl=require"  # optional URL query for a TLS-only server

certManager:
  enabled: true
  email: your@email.com
  staging: false          # true for first deploy to test TLS

ingress:
  host: erezagent.yourdomain.com
```

---

## Step 6 -- Deploy

```bash
# Fetch the chart dependencies (the optional Bitnami postgresql/redis sub-charts, pinned
# by helm/Chart.lock). Required even though both are disabled by default: Helm refuses to
# render a chart whose declared dependencies are missing from helm/charts/.
helm repo add bitnami https://charts.bitnami.com/bitnami
helm dependency build ./helm

# Render and validate templates first
# Rendering without a cluster connection cannot read the application Secret: pass the two
# internal service tokens (any long random values; the install reads the Secret afterwards).
helm template erezagent ./helm \
  -f helm/values.yaml \
  --set sandboxExecutor.internalToken="$(openssl rand -hex 32)" \
  --set docRenderer.internalToken="$(openssl rand -hex 32)" \
  --namespace erezagent | kubectl apply --dry-run=client -f -

# Install
helm upgrade --install erezagent ./helm \
  --namespace erezagent \
  --create-namespace \
  -f helm/values.yaml \
  --wait --timeout 10m
```

> **Data gateway for business databases (optional, off by default).** To let owners connect their PostgreSQL, SQL Server, MySQL or
> MariaDB databases as data sources, add `--from-literal=DATA_GATEWAY_INTERNAL_TOKEN="$(openssl rand -base64 32)"` to the Secret
> command above (or `kubectl patch` the existing Secret), set `dataGateway.enabled: true` in your values file, and, for a database
> on a private address, list its narrowest range in `dataGateway.egress.privateRanges`. With `helm template` or Argo CD, also pass
> `--set dataGateway.internalToken="$(openssl rand -hex 32)"`, as for the two tokens above. See the upgrade note for chart 0.117.0.

How the database schema is created: on a first install the `api` pods apply the migrations themselves when they start
(they become Ready once the database is at head), and the `<release>-migrations-<revision>` Job then runs as a
`post-install` hook to confirm the schema. On every `helm upgrade` the same Job runs as a `pre-upgrade` hook, so the
schema is migrated before the new pods roll out. Create the Secret and the namespace first: with `--wait` the install
only completes once the `api` pods are Ready, which needs a reachable database.

`image.tag` values are empty by default, which means the chart's `appVersion` (the application version the chart was
released with). Set a tag only to pin or roll back one component.

For staging:
```bash
helm upgrade --install erezagent ./helm \
  --namespace erezagent \
  -f helm/values.yaml \
  -f helm/values-staging.yaml \
  --wait --timeout 10m
```

---

## Step 7 -- Verify

```bash
# All pods running
kubectl get pods -n erezagent

# Check API health
kubectl port-forward -n erezagent svc/erezagent-api 8000:8000
curl http://localhost:8000/health

# Check TLS certificate (may take 1-2 min)
kubectl get certificate -n erezagent

# Ingress
kubectl get ingress -n erezagent
```

---

## Client addresses

The API image trusts `X-Forwarded-For` only from private-range peers (`10.0.0.0/8`, `172.16.0.0/12`,
`192.168.0.0/16`, `127.0.0.0/8`), which covers in-cluster ingress controllers. If your ingress reaches the pod
from a public address, client addresses in rate limits and audit rows will be the ingress address.

## Row-level security

Tenant isolation is enforced by the database, and only for a non-superuser role: row-level security does not apply to
the privileged role in `DATABASE_URL`. The application therefore connects as `erezagent_app` (`APP_DATABASE_URL`), and
`DATABASE_URL` is used only for migrations and for creating or re-syncing that role.

Set `appDatabase.host` (and `port`, `name`, `user`, `options` if they differ from the defaults in `values.yaml`). The
chart then creates the Secret `<release>-app-db` with `POSTGRES_APP_USER`, `POSTGRES_APP_PASSWORD` and
`APP_DATABASE_URL`. The `api`, `worker` and `security` pods read it after `erezagent-secrets`, so it takes precedence
over any same-named key there. The password is generated on the first install and kept on every upgrade; set
`appDatabase.password` to choose your own. The `api` entrypoint (and the migrations Job, before it migrates) creates the
role or re-syncs its password over the privileged connection, so no manual SQL is needed. With `postgresql.enabled=true`
the host defaults to the bundled service.

To manage the credentials yourself, either put `POSTGRES_APP_USER`, `POSTGRES_APP_PASSWORD` and `APP_DATABASE_URL`
(the same password in both) in `erezagent-secrets` and leave `appDatabase.host` empty, or create a separate Secret with
those three keys and name it in `appDatabase.existingSecret`.

With `APP_ENV=production` the `api` and `worker` refuse to start when `APP_DATABASE_URL` is empty, and `helm install` /
`helm upgrade` stops with an explanatory message when `erezagent-secrets` exists without it and `appDatabase.host` is
empty. Pods in `staging` or `development` are not blocked. After a start, check that the `api` log has no
`rls_enforcement_missing` entry. To rotate the password, change `appDatabase.password` (or the Secret you manage), run `helm upgrade`, then
`kubectl rollout restart deployment/<release>-api deployment/<release>-worker deployment/<release>-security`; the `api`
re-syncs the role on start. If you render the chart without a cluster connection (`helm template` piped to `kubectl`, or
a GitOps tool that does not run Helm's lookup), the generated password changes on every render, so set
`appDatabase.password` explicitly in that case.

## Probes and shutdown

- `api`: liveness is `/health/live` (the process answers; it never checks the database, so a database or Redis outage does not
  restart pods); readiness is `/health` (checks the database and Redis, so a pod leaves the Service while one is down).
  On SIGTERM the API drains for up to 25 s (`terminationGracePeriodSeconds: 30`).
- `worker`, `connector` and `security` serve no HTTP. Their probes check a Redis key that a healthy process rewrites every
  ~30 s (`arq:queue:health-check`, `heartbeat:connector_service`, `heartbeat:security_service`), so a hung process is
  restarted. The worker gets `terminationGracePeriodSeconds: 300` so running jobs can finish after SIGTERM.

## Pod hardening

Every workload runs with the runtime-default seccomp profile, `allowPrivilegeEscalation: false` and all Linux
capabilities dropped, except:

- `frontend` runs nginx from `nginx:alpine`, whose master process starts as root to bind port 80. It keeps only
  `CHOWN`, `SETGID`, `SETUID` and `NET_BIND_SERVICE` and sets `runAsNonRoot: false`. Running it unprivileged would need a
  different base image and a non-privileged listen port.
- `sandbox-executor` keeps its default capabilities because it holds the node's Docker socket (see `helm/README.md`). The recovery points' `project-volumes` component reads a deployed project's Docker volumes through that executor, so it works only where the executor reaches a Docker daemon (the node socket) and the project's volumes live on that node. With `sandboxExecutor.enabled: false`, or on a node without the socket, a project that declares named volumes is reported as a failed volume ("the sandbox executor could not be asked"), the recovery point is marked degraded for it, and the Recovery tab says so; nothing is claimed as protected. The executor Deployment needs no new volume mount, capability or Service.

The frontend sends the security headers itself (Content-Security-Policy, X-Frame-Options, X-Content-Type-Options,
Referrer-Policy). Since v4.108.0 the policy allows fonts and styles from the application's own server only, because the fonts are bundled in the image; nothing needs to change in the chart. The API sends the same set for its own responses. HSTS is deliberately left to the ingress, because the pod only speaks plain HTTP (the API adds it only to requests that arrive over https). The ingress allows
request bodies up to 260 MB (`nginx.ingress.kubernetes.io/proxy-body-size`), above the 200 MB Build My Business bundle
limit and the 256 MB limit of a partner phone app upload (white label); if you raise `TWIN_MAX_BUNDLE_MB` above 240, raise the ingress `proxy-body-size` to match. A values file of your own that sets this annotation to less than 260m needs the new value before a partner phone app can be uploaded.

---

## Upgrades

```bash
# After pushing new Docker images to GHCR
helm upgrade erezagent ./helm \
  --namespace erezagent \
  -f helm/values.yaml \
  --set api.image.tag="<version>" \
  --set worker.image.tag="<version>" \
  --set frontend.image.tag="<version>"
```

The migrations Job runs automatically as a pre-upgrade hook. The `--set ...image.tag` lines above are optional: with the
default empty tags each image follows the chart's `appVersion`, so `helm upgrade` with the new chart is enough.

**Upgrading a release that runs the bundled PostgreSQL or Redis** (chart 0.88.0 and earlier): the new defaults are
`postgresql.enabled: false` and `redis.enabled: false`. Either move to an external database (see Step 3b), or keep the
sub-chart for now by adding `--set postgresql.enabled=true --set redis.enabled=true` (and your image overrides) to
every `helm upgrade`. Redis authentication is now on by default (`redis.auth.enabled: true`, secret
`erezagent-redis-secret`); a bundled Redis that ran without a password needs that Secret, and `REDIS_URL` must carry the
password.

**Upgrading to chart 5.3.0 / app 5.3.0:** three database updates, applied by the migration job as usual (migration head 737); they are reversible and insert no business rows. No new chart value and no new environment variable. The phone app now plays the getting-started videos from `/videos/` on the installation, which the chart's ingress already sends to the frontend with the rest of the web app; an ingress of your own must pass `/videos/` to the frontend as well. After the upgrade people download the phone app again from Settings > Mobile App; a partner phone app must be built again with 5.3.0 and uploaded (an earlier build is not accepted). `helm upgrade` as usual, then check System Health for version 5.3.0 and migration head 737.

**Upgrading to chart 5.2.0 / app 5.2.0:** two database updates, applied by the migration job as usual (migration head 734); they insert no business rows. No new chart value. `EREZAGENT_INSTALL_DATE` is no longer read; if you set it in your values it is ignored. An installation whose free trial already ended opens in limited mode after the upgrade until a license is entered. `helm upgrade` as usual, then check System Health for version 5.2.0 and migration head 734.

**Upgrading to chart 5.1.0 / app 5.1.0:** six database updates, applied by the migration job as usual (migration head 732); they are reversible and insert no business rows. One optional value: `configMap.COMPANY_MARKET`, the market a new workspace starts with until its owner chooses one (`il` for Israel; leave it empty for none). It is written to the ConfigMap only when set, and the instance administrator can change it later in Settings > Installation > Installation settings. The worker gains one daily job that fetches the signed reference figures from `downloads.erezagent.com` (outbound HTTPS, which the chart's NetworkPolicy already allows); without internet the installation keeps the figures it has. `helm upgrade` as usual, then check System Health for version 5.1.0 and migration head 732.

**Upgrading to chart 5.0.4 / app 5.0.4:** two database updates, applied by the migration job as usual (migration head 726), and one optional value: `EREZAGENT_EULA_ACCEPTED_SHA256` beside the other acceptance values when you record the acceptance in your values. If the License Agreement has not been accepted for the installation, the instance administrator accepts it once in the app; until then their changes are paused.

**Upgrading to chart 5.0.3 / app 5.0.3:** no database update and no new value; `helm upgrade` as usual. Nothing changes in how the product works.

**Upgrading to chart 5.0.2 / app 5.0.2:** migrations 723 and 724 run with the API on start (and in the migrations Job); they add the record of License Agreement acceptances and the wholesale tax settings of a vendor's installation, insert no business rows, and a rollback undoes them. No new chart value or Secret key is needed. A Helm installation accepts the License Agreement in the app: after the upgrade, or on a new installation, the system administrator is asked once in the web app or the phone app. The optional `EREZAGENT_EULA_ACCEPTED_VERSION`, `EREZAGENT_EULA_ACCEPTED_AT`, `EREZAGENT_EULA_ACCEPTED_BY` and `EREZAGENT_EULA_ACCEPTED_CHANNEL` keys exist for the installers; leave them out of a Helm installation.

**Upgrading to chart 5.0.1 / app 5.0.1:** no database update and no new value; `helm upgrade` as usual. The changes of this release are in the Windows installers and the legal documents.

**Upgrading to chart 5.0.0 / app 5.0.0:** from this release the chart version equals the application version, so the chart moves from 0.121.0 to 5.0.0; `helm upgrade` treats it as an ordinary newer chart. Version 5.0.0 installs over app 4.119.0 or newer; a release on an older app version is upgraded to the latest 4.121 release first. Take a database backup or a recovery point first and keep it. Migrations 721 and 722 run with the API on start (and in the migrations Job); they add the tables for partner agreements on the vendor's own installation and for the read-only Google Search Console connection, and insert no business rows. No new chart value or Secret key is needed: Search Console uses the Google sign-in client the installation already has, and needs outbound HTTPS from the api and worker pods to Google's APIs, which the chart's NetworkPolicy already allows. The worker schedules 212 jobs. After the rollout, check System Health for version 5.0.0 and migration head 722.

**Upgrading to chart 0.121.0 / app 4.121.0:** take a database backup or a recovery point first and keep it. Migrations 708 to 719 run with the API on start (and in the migrations Job); they add the tables for the WhatsApp channel, avatar videos, installation settings and connection keys and a few fields on existing tables, and insert no business rows. **719 is one-way:** the Stripe and PayPal webhook values saved with a workspace's or a venture's payment connection are from then on kept encrypted only, so the way back to 4.120.1 is the backup taken before the upgrade, not a schema downgrade. The chart no longer sets six fine-tuning values (`SANDBOX_SESSION_MAX_ROUNDS`, `SANDBOX_SESSION_TTL_MINUTES`, `RETENTION_DELETE_BATCH_SIZE`, `RECOVERY_DEFAULT_INTERVAL_HOURS`, `RECOVERY_MIN_INTERVAL_HOURS`, `RECOVERY_QUIESCE_TIMEOUT_SECONDS`) nor `SANDBOX_EXECUTION_BACKEND`, which nothing read; they keep their built-in defaults, and a value for them in your values file is ignored. No new chart value or Secret key is needed: the WhatsApp App Secret and verify token, like the other keys of the installation, can be saved in the app under **Settings > Installation > Connection keys** (a value in `erezagent-secrets` keeps working). `PUBLIC_SERVER_IP` is optional: the installation finds its own address from the host of `FRONTEND_URL`. WhatsApp needs the API to be reachable over HTTPS from the internet at `/api/webhooks/whatsapp`, and avatar videos need outbound HTTPS from the api and worker pods to `api.heygen.com`, which the chart's NetworkPolicy allows. The `doc_renderer` image is about 577 MB larger (it now carries ffmpeg, which adds the AI-generated label to avatar videos); allow for the longer first pull and the disk space on the nodes. The worker schedules 212 jobs. The `api`, `worker`, `frontend` and `doc_renderer` images change. After the rollout, check System Health for version 4.121.0 and migration head 719.

**Upgrading to chart 0.120.1 / app 4.120.1:** migration 707 runs with the API on start (and in the migrations Job); it lets every owner, operator and observer account connect its own mailbox, calendar and files, inserts no business rows and can be rolled back (a rollback removes connections made with Outlook, OneDrive or IMAP since the upgrade). There is nothing to change in your values file: one new value, `networkPolicy.mailPorts`, has a working default, and there is no new Secret key or service. The `api`, `worker` and `frontend` images change.

- **Microsoft.** Outlook mail, Outlook calendar and OneDrive use the app whose keys are already in `erezagent-secrets` (`MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET`, `MICROSOFT_TENANT`). In the app registration add the delegated Microsoft Graph permissions `Calendars.Read`, `Contacts.Read` and `Files.Read` beside `offline_access`, `User.Read`, `Mail.Read`, `Mail.Send` and `Calendars.ReadWrite`, and allow personal Microsoft accounts if people connect personal Outlook.com accounts. Without the keys the three connections are shown as not set up.
- **A mailbox by IMAP and `networkPolicy.enabled: true`.** The chart's network policy now also lets the `api` and `worker` pods reach public mail servers on ports 993 (reading) and 465 and 587 (sending), set by the new value `networkPolicy.mailPorts`. Nothing to do unless your own policies restrict outbound traffic further; set `networkPolicy.mailPorts: []` to keep IMAP blocked, and a person who tries to connect such a mailbox is then told that the mail server could not be reached. Gmail, Outlook and OneDrive use port 443 as before.

**Upgrading to chart 0.120.0 / app 4.120.0:** migrations 696 to 706 run with the API on start (and in the migrations Job); they add the tables for the online license, white label and the partner phone app, let Board reviews close by themselves and insert no business rows. All of them can be rolled back. The chart adds two ConfigMap values, `LICENSE_SYNC` (default `on`) and `LICENSE_TEST_NOW` (leave it blank), and sets the vendor contact defaults to `billing@erezagent.com` and `https://license.erezagent.com`; a values file that still holds an earlier default is read as the new one. The default ingress now allows request bodies up to 260 MB (`proxy-body-size: "260m"`, 250m before), so a partner phone app of up to 256 MB can be uploaded; if your own values file sets this annotation, raise it to 260m. To connect the installation to its license at the first start, add the one-time code from the customer portal as `LICENSE_ACTIVATION_CODE` to `erezagent-secrets` (it is used once; a value left in the Secret is ignored), or connect later in Settings > License and installation. The `worker` pod now mounts the license folder of the assets volume (subPath `license`) read-write, because the daily license check runs in the worker and installs the license the server sends. Allow outbound HTTPS from the api and worker pods to `license.erezagent.com` (the license check and the update check) and to `downloads.erezagent.com` (the update check when the license server gives no answer, and the release files); the chart's NetworkPolicy already allows outbound HTTPS. A license file loaded before the upgrade keeps working. Set `LICENSE_SYNC: "off"` only for a site that runs on a license file with no internet. The worker gains the daily license check (four times an hour; it does nothing on a license file) and an hourly job that closes Board reviews whose cause is gone. After the rollout, check System Health for version 4.120.0 and migration head 706. The Claude models in use do not change at the rollout; the installation's administrator approves the move to Claude Sonnet 5.6 and Claude Opus 5.6 in Self-Improvement.

**Upgrading to chart 0.119.0 / app 4.119.0:** no database step, no new chart value and no new environment variable. The release is about the Windows and Linux installers, which a cluster does not use. Two points apply here too: the daily exchange-rate refresh now reaches the rate service at its new address (`api.frankfurter.dev`, outbound HTTPS, which the NetworkPolicy already allows), so shekel plan prices no longer pause; and the built-in reading browser (`PLAYWRIGHT_MCP_ENABLED`) is not part of the chart, so leave that setting off. A local Ollama must still be reachable from the pods at the address in `OLLAMA_BASE_URL`.

**Upgrading to chart 0.118.0 / app 4.118.0:** take a database backup or a recovery point first and keep it. Migrations 692 to 695 run with the API on start (and in the migrations Job) and insert no business rows; 693 is one-way (it removes a Getting Started milestone that the readiness self-test had recorded by mistake), so the way back to 4.117.1 is the backup taken before the upgrade. No chart value or environment variable is added. The `frontend` image is about 140 MB larger because it carries the getting-started videos. Built-in agents that receive work are switched on, and a built-in agent's daily token budget that still has its original value is four times larger. After the rollout, check System Health for version 4.118.0 and migration head 695. 4.117.1 changed only the application images.

**Upgrading to chart 0.117.0 / app 4.117.0:** migrations 681 to 691 run with the API on start (and in the migrations Job); they add the tables for data sources, metrics, dashboards, schedules and monitors, a new plan version with two add-ons and a few fields on existing tables. They insert no business rows and can be rolled back. The data gateway, the only pod that connects to customer databases (PostgreSQL, SQL Server, MySQL, MariaDB), is **off by default**: add `DATA_GATEWAY_INTERNAL_TOKEN` (any long random value) to the application Secret and set `dataGateway.enabled: true`. The chart copies only that token into its own Secret (`<release>-data-gateway-token`), gives the pod no other Secret and no volume, and, with `networkPolicy.enabled: true`, allows calls from `api` and `worker` only and traffic out to DNS and the database ports in `dataGateway.egress.ports` (5432, 3306, 1433) on public addresses. A database on a private address is reachable only when you list its range in `dataGateway.egress.privateRanges`, for example `["10.20.0.0/16"]`; list the narrowest range and never the cluster's own pod or service range. The owner still approves each source's addresses in the app. With the gateway off the product runs as before and **Data sources** says the service is not set up. The worker now runs 204 scheduled jobs; none needs a chart setting. The new image is `erezagent-data-gateway`.

**Upgrading to chart 0.116.1 / app 4.116.1:** migrations 679 and 680 run with the API on start (and in the migrations Job); they add the step that prepares an e-mail to a deal's customer and, on a new installation only, run planning and the Board on the premium model. They change no table, insert no business rows and can be rolled back. No chart value or environment variable is added. On an installation in use the administrator approves the proposal **Run planning and the Board on the premium model** in Self-Improvement before any model changes. Board reviews, plan generation and goal breakdown now run as worker jobs after the request has answered, so the worker Deployment must be running for them to finish.

**Upgrading to chart 0.116.0 / app 4.116.0:** migrations 676 to 678 run with the API on start (and in the migrations Job); they let the language settings accept Arabic, keep the installation's current OpenAI models until its administrator approves the proposal **Use the current models of each tier** in Self-Improvement, and give website leads a language. They insert no business rows and can be rolled back. No chart value or environment variable is added. The `doc_renderer` image now carries the Arabic font.

**Upgrading to chart 0.111.0 / app 4.111.0:** migrations 657 to 660 run with the API on start (and in the migrations Job). They add two tables (a record of each model choice and the verified results by kind of work, model and business), a few fields on existing tables, nine routing settings and the read-only skill Explain model choice; they insert no business rows and are reversible. New indexes on the call log are built without blocking it, so the first start can take a little longer on a large database; let the migrations Job finish before you judge the rollout. There is nothing to change in your values file: no new value and no new environment variable, and the resource requests and limits of the `worker` pod are enough for the new work. The worker pod gains one scheduled job (a comparison of a new model that the owner approved with a spending cap, every 30 minutes at :10 and :40; it does nothing without an approved comparison), so the worker schedules 194 jobs. Two existing daily jobs do more: the verified-results calculation (02:36 UTC) and the search for new models (03:18 UTC); both need only outbound HTTPS to the AI providers the installation already uses, which the chart's NetworkPolicy allows. A new model is only recorded and tested once; it is never used for work until the owner activates it. The new tables are in the database, so a database backup or recovery point covers them; the daily search and the comparison job are held while an installation is held after a recovery, and a comparison the owner approved that had not finished appears in the Recovery tab for the owner to continue within what is left of its spending cap or to close without spending. The `api`, `worker` and `frontend` images change. After the rollout, check System Health for version 4.111.0 and migration head 660. To receive e-mail notices (the morning message, approvals and alerts) set `configMap.EMAIL_PROVIDER` and `configMap.EMAIL_FROM_ADDRESS` in your values file: `mock` (the default) keeps notices in the app and on Telegram, `gmail` needs the Google connection made in the Connectors page (and `GMAIL_CLIENT_ID` / `GMAIL_CLIENT_SECRET` in `erezagent-secrets`) and your own address as the sender, `sendgrid` needs `SENDGRID_API_KEY` in `erezagent-secrets` and a verified sender address; run `helm upgrade` and restart the `api` and `worker` pods after a change. Rolling back to 4.110.0 removes what these steps added.

**Upgrading to chart 0.108.0 to 0.110.0 / app 4.108.0 to 4.110.0:** migrations 641 to 656 run with the API on start (and in the migrations Job) and insert no business rows; no chart value or environment variable was added. The financial originals of 4.110.0 are stored in a `financial-documents` folder of the vault volume claim, so no new claim is needed. The fonts of the web application are part of the `frontend` image and are served from its own address.

**Upgrading to chart 0.107.1 / app 4.107.1:** one database step, migration 640, runs with the API on start (and in the migrations Job). It adds the currency fields and the Israeli VAT setting for plan purchases, marks every existing subscription as a dollar subscription and inserts no rows; existing subscriptions, prices and invoices do not change. There is no new chart value, no new environment variable and nothing to change in your values file. Plan prices stay in US dollars; a buyer in Israel is shown and charged shekels with Israeli VAT at checkout, at 18% until the platform owner changes the rate under Licensing > Plans, using the exchange rate the installation already refreshes every day. Rolling back to 4.107.0 removes the new fields and the VAT setting; do this only before a shekel purchase was made.

**Upgrading to chart 0.107.0 / app 4.107.0:** take a database backup or a recovery point first and keep it. Migrations 615 to 639 run with the API on start (and in the migrations Job) and insert no business rows. One of them, 639, is one-way: it permanently removes the saved inputs and outputs of earlier runs of personal skills from the skill run history (the tasks, notes and conversations themselves are not touched), so the way back to 4.106.x is the backup taken before the upgrade, not a schema downgrade. New indexes on existing tables are built without blocking the tables, which makes the first start after the upgrade take a little longer on a large database; let the migrations Job finish before you judge the rollout.

There is nothing you must change in your values file, and the release adds no required setting. The chart now writes `FRONTEND_URL` into the ConfigMap (see the Telegram item below), so links the application builds point at your ingress host. The other new optional settings are not chart values:

- `BROWSER_ACTION_ENABLED`, `BROWSER_ACTION_MAX_STEPS`, `PLAYWRIGHT_MCP_ENABLED` and `PLAYWRIGHT_MCP_TOKEN` belong to browser tasks and the browser sidecar, which do not run on a cluster (see "Not supported on Kubernetes" below). Leave them unset.
- `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` are optional. Each venture normally connects its own Canva integration on the Connectors page. To give every venture one shared integration, add both keys to `erezagent-secrets`.
- `SLACK_CLIENT_ID` / `SLACK_CLIENT_SECRET`, `MICROSOFT_CLIENT_ID` / `MICROSOFT_CLIENT_SECRET` / `MICROSOFT_TENANT` and `ZOOM_CLIENT_ID` / `ZOOM_CLIENT_SECRET` are optional (v4.107.2). Each pair is the app you register once for the Slack, Outlook or Zoom connector; add the keys of the connectors you use to `erezagent-secrets` and restart the API and the worker. `MICROSOFT_TENANT` is `common` when it is not set. The redirect address of each app is your public address followed by `/api/connectors/oauth/callback`.
- `PROMETHEUS_URL`: the chart deploys no Prometheus. To show your cluster's Prometheus in System Health, add the key to `erezagent-secrets` (or to `templates/configmap.yaml`) with its address.
- Telegram: with no further setting the worker checks Telegram for messages every few seconds, which works and needs only outbound HTTPS. To receive messages by webhook instead, add `TELEGRAM_WEBHOOK_SECRET` (letters, digits, `_` and `-`) to `erezagent-secrets`. The chart sets `FRONTEND_URL` for you: while the ingress is enabled with a host, it is `https://<ingress.host>` (`http://` when `ingress.tls.enabled` is false), and both the `api` and `worker` pods receive the same value from the ConfigMap. To use another address, set `configMap.FRONTEND_URL` in your values file; an address set there is read after the Secret, so it takes precedence over a `FRONTEND_URL` kept in `erezagent-secrets`. The worker then registers the webhook with Telegram itself, and you do not run `setWebhook`. The default ingress already routes the webhook path (`/api/...`) to the API. Each owner links their own chat in Settings > Assistant; `TELEGRAM_OWNER_CHAT_ID` keeps working on an installation with one workspace until a chat is linked.

The worker pod gains seven scheduled jobs and loses two (189 in all): the Telegram intake (every minute), due reminders (every minute), held notices at the end of quiet hours, each person's morning, evening and weekly messages (hourly check), a daily follow-up proposal for overdue commitments (07:40 UTC), an hourly summary of conversations that went quiet, and the routine token-limit watch (about every five minutes). The two-minute Telegram memory poll and the workspace mail sync are removed. The `api`, `worker`, `frontend` and `sandbox-executor` images change; the other images are rebuilt under the new version tag. After the rollout, check System Health for version 4.107.0 and migration head 639, then follow "What to check after upgrading" in the release notes.

**Upgrading to chart 0.106.2 / app 4.106.2:** no migration and no chart change. The `api`, `worker` and `frontend` images change.

**Upgrading to chart 0.106.1 / app 4.106.1** (includes 0.106.0 / 4.106.0, which was not published on its own): migrations 612 to 614 run with the API on start (and in the migrations Job); they add the recovery tables and columns and insert no business rows. The chart adds six ConfigMap values with their defaults, `RECOVERY_DEFAULT_INTERVAL_HOURS`, `RECOVERY_MIN_INTERVAL_HOURS`, `RECOVERY_RESTORE_TEST_INTERVAL_DAYS`, `RECOVERY_REQUIRE_OFFDEVICE`, `RECOVERY_PRE_CHANGE_KEEP_DAYS` and `RECOVERY_QUIESCE_TIMEOUT_SECONDS` (see Step 5), plus `SENDGRID_API_URL`, which you leave as it is; an override in your values file is kept, and there is nothing you must change. Recovery points are taken by the worker and need a destination that the owner adds in Backup Center > Recovery; S3-compatible storage is the destination that fits a cluster, because the external-folder destination is a Docker Compose host path. The recover-on-a-new-machine installers target Docker Compose, not Helm. The worker pod gains seven scheduled jobs (recovery points, copy verification, restore tests, alerts, the second-copy check, the pick-up of interrupted work and a calendar re-sync; 184 in all). The `api`, `worker` and `frontend` images change, and the `api` and `worker` images now include the S3 client.

**Upgrading to chart 0.105.0 / app 4.105.0:** migration 611 runs with the API on start (and in the migrations Job); it adds tables and columns and inserts no business rows. There is nothing to change in your values file: no new value and no new environment variable. The worker pod gains one scheduled job (a daily Operations practice job at 03:53 UTC, 176 jobs in all). The `api`, `worker` and `frontend` images change.

**Upgrading to chart 0.104.0 / app 4.104.0:** migrations 607 to 610 run with the API on start (and in the migrations Job) and insert no business rows. Where several live product signals came from one source, the oldest keeps its status and the others are dismissed (none is deleted); duplicate workspace layouts keep the newest; duplicate versions of one policy scope are renumbered; an execution run's idempotency key becomes unique per workspace. There is nothing to change in your values file. The worker pod gains two scheduled jobs (a product lifecycle reconcile every 30 minutes and a re-check of unfinished pricing and SLA verifications every 10 minutes).

**Upgrading to chart 0.103.0 / app 4.103.0:** migrations 604 to 606 run with the API on start (and in the migrations Job) and insert no business rows; deals, leads, customers and deal stage history that have no workspace are given the workspace of their business (or the only workspace). There is nothing to change in your values file. The worker pod gains one scheduled job (a daily lapsed-contract record).

**Upgrading to chart 0.102.0 / app 4.102.0:** migrations 601 to 603 run with the API on start (and in the migrations Job) and insert no business rows. Duplicate budgets are merged (the newest is kept) and `contracts.tenant_id` becomes required; on an installation with several workspaces a contract that cannot be attributed to one is flagged. There is nothing to change in your values file. The worker pod gains two scheduled jobs (a contract sensor and a daily contract expiry).

**Upgrading to chart 0.101.0 / app 4.101.0:** migrations 597 to 600 run with the API on start (and in the migrations Job) and add tables and columns; nothing is inserted for a business. There is nothing to change in your values file: no new value and no new environment variable. The quality assessment reads the project folders from the `/repos` volume that the `api` pod already mounts (`reposStorage.enabled`, default `true`); with `reposStorage.enabled: false` or files the API user cannot read, a project has no code state, cannot be ready and its open checks cannot be waived. Project certifications and test runs recorded before the upgrade are repeated once. A rollback to an older chart removes what migrations 597 to 600 added. The morning briefing job (06:00 UTC) retries up to two more times, 20 minutes apart.

**Upgrading to chart 0.100.1 / app 4.100.1:** migration 596 runs with the API on start (and in the migrations Job). No chart change.

**Upgrading to chart 0.100.0 / app 4.100.0:** migrations 582 to 595 run with the API on start and are additive (593 clears seeded protocol targets, a growth budget and health number and demo trigger counts that were never edited, and cannot be reversed). There is nothing to change in your values file: no new value and no new environment variable. The worker pod gains six scheduled jobs. A reviewer login is served by the same ingress as the app (`/expert-reviewer`); no extra route is needed. Local-only AI-analysis mode now also covers reasoning and needs a local text model (Ollama) reachable from the cluster.

**Upgrading to chart 0.99.0 / app 4.99.0:** migrations 575 to 581 run with the API on start and are additive. There is nothing to change in your values file: no new value, no new environment variable, and the default ingress already allows the 100 MB deliveries that outside work accepts (`proxy-body-size` 250m). The worker pod gains three scheduled jobs. Voice in `local_only` AI-analysis mode needs `VOICEBOX_API_URL` to point at a Voicebox service inside your cluster or network.

**Upgrading to chart 0.98.0 / app 4.98.0:** migration 574 runs with the API on start (the vault notes table and the note skills get neutral names; nothing is deleted from the vault). The chart mounts the vault volume claim at `/vault` in the api and worker pods; the claim and its name are unchanged. The value `configMap.OBSIDIAN_API_URL` is removed; a leftover key in your values file is ignored. A notes import runs inside one request, so behind an ingress raise the proxy read timeout (for example `nginx.ingress.kubernetes.io/proxy-read-timeout: "3600"`).

**Upgrading to chart 0.97.1 / app 4.97.1:** no migration. The API and worker images carry updated tracing libraries (OpenTelemetry 1.45.1). No chart change.

**Upgrading to chart 0.97.0 / app 4.97.0:** migrations 572 and 573 run with the API on start (and in the migrations Job): 572 moves the rows of `scenario_assumptions` into `decision_assumptions` (same ids), drops that table and adds the Decision Lab tables; 573 adds two skills. The worker gains one scheduled job. No chart change.

**Upgrading to chart 0.96.0 / app 4.96.0:** migration 571 runs with the API on start (and in the migrations Job) and adds one column to `model_calls`. No chart change.

**Upgrading to chart 0.95.4 / app 4.95.4:** migrations 569 and 570 run with the API on start (and in the migrations Job): 569 switches the Investment Manager Agent on for workspaces created from then on (existing workspaces keep their setting); 570 gives records that had lost their workspace back to it on a one-workspace installation and changes nothing when there are several. No chart change.

**Upgrading to chart 0.95.3 / app 4.95.3:** migrations 567 and 568 run with the API on start (and in the migrations Job). No chart change (the Caddyfile path added in this release applies to Compose installs; an ingress that routes a venture's own domain must also forward `/api/public/venture-ref/*` to the API).

**Upgrading to chart 0.95.2 / app 4.95.2:** no chart change and no migration.

**Upgrading to chart 0.95.1 / app 4.95.1:** no chart change and no migration.

**Upgrading to chart 0.95.0 / app 4.95.0:** no chart change and no migration. The worker gains one hourly job (`remind_unanswered_website_leads_job`).

**Upgrading to chart 0.94.5 / app 4.94.5:** migration 566 runs with the API on start (and in the migrations Job). No chart change.

**Upgrading to chart 0.94.4 / app 4.94.4:** no chart change and no migration.

**Upgrading to chart 0.94.3 / app 4.94.3:** no chart change and no migration.

**Upgrading to chart 0.94.2 / app 4.94.2:** migration 565 runs with the API on start (and in the migrations Job). No chart change.

**Upgrading to chart 0.94.1 / app 4.94.1:** no chart change and no migration.

**Upgrading to chart 0.94.0 / app 4.94.0:** migrations 555-564 run with the API on start (and in the migrations Job). The worker gains one cron job (`provider_heartbeat_job`); it sends nothing unless an owner connects the installation to a provider in Settings > Provider / Managed Service, and then needs outbound HTTPS to the provider's address (the chart's NetworkPolicy allows egress on 443 and 80 to public addresses; a provider on another port needs a values override). No new values. The chart has no cAdvisor or Docker socket proxy, so the Compose-only logging and proxy changes do not apply.

**Upgrading to chart 0.93.0 / app 4.93.0:** migrations 553 and 554 run with the API on start (and in the migrations Job): the agent policy flags that are now enforced (Read CRM, Create Deals, Send WhatsApp, Spawn Sub-Agents, Modify Agents) keep their current behavior, and `events` gain a workspace with strict row-level isolation (each existing event is attributed from what it points at; on a shared installation, events nothing can attribute are kept but no longer visible to workspaces, and the migration log reports how many). The chart is otherwise unchanged. The Docker socket proxy added for cAdvisor and promtail applies to the Docker Compose deployment only; the chart has no cAdvisor or promtail.

**Upgrading to chart 0.92.3 / app 4.92.3:** no chart change and no migration.

**Upgrading to chart 0.92.2 / app 4.92.2:** no chart change and no migration.

**Upgrading to chart 0.92.1 / app 4.92.1:** migrations 550, 551 and 552 run with the API on start (and in the migrations Job): agent policies become one per workspace, the built-in Google catalog moves to Gemini 4 Argon, and the Chief of Staff tables get strict workspace isolation. The sandbox executor and the document renderer now read their own token Secret (`<release>-sandbox-executor-token`, `<release>-doc-renderer-token`, copied from the existing Secret on upgrade) instead of the application Secret, and the sandbox executor creates its project network itself.

**Upgrading to chart 0.92.0 / app 4.92.0:** no chart change and no migration.

**Upgrading to chart 0.91.6 / app 4.91.6:** no chart change and no migration.

**Upgrading to chart 0.91.5 / app 4.91.5:** no chart change and no migration.

**Upgrading to chart 0.91.4 / app 4.91.4:** migration 549 runs with the API on start and removes the example business records early releases created; no chart change.

**Upgrading to chart 0.91.3 / app 4.91.3:** no change to the chart's behavior and no migration; the application is the same as 4.91.2.

**Upgrading to chart 0.91.2 / app 4.91.2:** no migration. Version tags are now immutable once published, so `IfNotPresent` is safe; unchanged images keep the same digest across releases. The chart adds `configMap.BACKUP_MANUAL_KEEP_MIN` and `configMap.BACKUP_MANUAL_KEEP_DAYS` (completed manual backups beyond the newest 10 that are older than 30 days are deleted by the daily backup job; `0` for both keeps everything).

**Upgrading to chart 0.91.1 / app 4.91.1:** no migration. The chart adds `configMap.VENDOR_CONTACT_EMAIL` and `configMap.VENDOR_RENEWAL_URL` (blank uses the built-in defaults); set `EMAIL_PROVIDER` and its credentials in your values to have reminders emailed.

**Upgrading to chart 0.91.0 / app 4.91.0:** migration 548 runs in the hook (adds columns and two database functions on `venture_domains`; run it as a role that is not subject to row security, which is the default). The chart defaults now match the other install paths: `EMAIL_PROVIDER`,
`TTS_PROVIDER` and `STT_PROVIDER` start as `mock`, `EMAIL_FROM_NAME` is `ErezAgent` and `JWT_TTL_HOURS` is `168`. If your release relied on
the old defaults (SendGrid, ElevenLabs or OpenAI voice, 24-hour sessions, a custom sender name), set them under `configMap` in your
values file before `helm upgrade`. The chart writes `ALLOWED_ORIGINS` (the name the application reads); a `CORS_ORIGINS` key in an
existing values file is still accepted. In production the pods refuse to start with a `JWT_SECRET_KEY` or `EREZAGENT_API_KEY` in
`erezagent-secrets` that is shorter than 32 characters or a placeholder.

**Upgrading to chart 0.90.0 / app 4.90.0:** migration 547 runs in the hook (it repoints the fast-tier routing defaults and two built-in catalog entries, Haiku and OpenAI speech-to-text, where they still hold the seeded values); no values changes, so `helm upgrade` is all that is needed.

**Upgrading to chart 0.89.3 / app 4.89.3:** migration 546 runs in the hook. Before `helm upgrade`, set `appDatabase.host`
(see "Row-level security" above), or make sure `erezagent-secrets` already contains `APP_DATABASE_URL`; a production upgrade with
neither stops with a message that says so. A changed app-role password needs `kubectl rollout restart` of the `api`, `worker`
and `security` Deployments.

**Upgrading to chart 0.89.0 / app 4.89.0:** nothing manual. Migrations 529-545 run in the hook. The ConfigMap's
`LICENSE_PUBLIC_KEY` defaults to the vendor public key (an override in your values file is kept), and the `api` pod's startup
probe already allows up to five minutes, which covers the cold start of about two minutes. Things you may notice
afterwards: billing changes are owner only (operators read; observers read only the usage ledger and capacity), marking an invoice paid needs an
amount, a reference and a date, a receiver built for the earlier billing webhook push must be updated, and gateway
credentials are entered in Billing Setup (keys already in the Secret keep working as a fallback).

**Upgrading to chart 0.88.0 / app 4.88.0:** nothing manual. The chart adds the four `TWIN_*` keys above to the ConfigMap
with their defaults (an override in your values file is kept), migrations 508-528 run in the hook, and the `api` and `worker`
images already contain the new document readers (no extra system packages). Uploaded Build My Business files are written
under `twin-sources/` in the existing shared vault volume (`<release>-vault`, `ReadWriteMany`), which both `api` and
`worker` mount; no new volume is needed. Nothing needs to be installed in the cluster for the default mode. For fully local
analysis, point `OLLAMA_BASE_URL` (in the `erezagent-secrets` Secret) at an Ollama server reachable from the pods and run
`ollama pull qwen2.5vl` on it for scanned pages and images.

**Upgrading a release that predates the app database role in the chart:** set `appDatabase.host` (see "Row-level
security") before `helm upgrade`, or make sure `erezagent-secrets` already holds `APP_DATABASE_URL`. A production release
with neither is stopped at `helm upgrade` with a message, and its `api` and `worker` pods would refuse to start. If
`erezagent-secrets` already holds your own `POSTGRES_APP_PASSWORD` and `APP_DATABASE_URL`, nothing needs to change. If you
also set `appDatabase.host`, the chart-managed Secret takes precedence and the role's password is re-synced to the
generated one on the next start; set `appDatabase.password` to your existing password to keep it.

**License storage.** A license pasted in Settings is stored under the `license` subpath of the shared assets volume
(`assetsStorage`), mounted at `/app/license` in the `api` pods (read-only in the `worker` pods), so it survives pod restarts and is shared by all
replicas. With `assetsStorage.enabled: false` and no `existingClaim` it sits in a per-pod `emptyDir`. A license pasted
before this chart version was not persisted and has to be pasted once more.

---

## Not supported on Kubernetes

Browser tasks (v4.107.0) run on Docker Compose only, and the optional Playwright MCP browser sidecar only in an
installation run from the source code (it is not part of the installers). Leave
`PLAYWRIGHT_MCP_ENABLED` and `BROWSER_ACTION_ENABLED` unset (false) on a cluster; with them false nothing of either
runs, and `PLAYWRIGHT_MCP_TOKEN` and `BROWSER_ACTION_MAX_STEPS` have no effect. Settings > Browser tasks then says
that an administrator has to turn browser tasks on for the installation; on a cluster, leave them off. See
helm/README.md.

## Scaling

```bash
# Manual scale
kubectl scale deployment erezagent-api -n erezagent --replicas=3

# Enable HPA in values.yaml then upgrade
# api.autoscaling.enabled: true
```

---

## Rollback

```bash
helm history erezagent -n erezagent
helm rollback erezagent <REVISION> -n erezagent
```

`helm rollback` restores the previous manifests and images but does not revert the database schema, and an older image
does not start against a newer schema. To go back to an earlier app version, restore the database from a backup taken
before the upgrade (Backup Center); data written after that backup, including billing records created in 4.89.0 (the
usage ledger, statements, invoices, payments and rendered billing documents), is not in it, so take a database dump
first.

---

## Uninstall

```bash
helm uninstall erezagent -n erezagent
# PVCs are NOT deleted automatically -- delete manually if needed
kubectl delete pvc -n erezagent --all
```
