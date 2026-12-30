# ErezAgent Helm Chart

Kubernetes deployment for ErezAgent. See `values.yaml` for the full set of
overridable settings; this file covers the operational requirements that
aren't obvious from `values.yaml` alone.

## Required before `helm install`

- **`helm repo add bitnami https://charts.bitnami.com/bitnami` then `helm dependency build ./helm`** -- run them once (and again after pulling a new chart
  version). `Chart.yaml` declares the optional Bitnami `postgresql`/`redis` sub-charts;
  `Chart.lock` pins them. Both are disabled by default, but Helm still refuses to lint,
  template or install a chart whose declared dependencies are missing from `helm/charts/`
  (git-ignored). CI runs the same step before `helm lint` and `helm template`.
- **A PostgreSQL 16 with pgvector, and a Redis 7**, reachable from the cluster, with their
  URLs in `erezagent-secrets` (`DATABASE_URL`, `REDIS_URL`). See
  `KUBERNETES.md` "Step 3b" for the exact requirements and why the bundled Bitnami
  sub-charts are off by default. The database needs `max_locks_per_transaction` of at least 256
  (the bundled sub-chart sets it through `postgresql.primary.extendedConfiguration`).

- **`appDatabase.host`** -- the PostgreSQL host the pods use to reach the database, so the chart can provision the
  non-superuser `erezagent_app` role the application must connect as (Row-Level Security does not apply to the
  privileged `DATABASE_URL` role). The chart creates the Secret `<release>-app-db` (`POSTGRES_APP_USER`,
  `POSTGRES_APP_PASSWORD`, `APP_DATABASE_URL`); the password is generated once and kept across upgrades. With
  `APP_ENV=production` the `api` and `worker` refuse to start without `APP_DATABASE_URL`, and `helm install` /
  `helm upgrade` stops early when `erezagent-secrets` exists without it and `appDatabase.host` is empty. To manage the
  three keys yourself, put them in `erezagent-secrets`, or in a separate Secret named by `appDatabase.existingSecret`.
  See `KUBERNETES.md`, "Row-level security".
- **`erezagent-secrets`** -- a Secret you create yourself (not managed by
  this chart) with every credential from `env.example` (`ANTHROPIC_API_KEY`,
  `CREDENTIAL_ENCRYPTION_KEY`, `EREZAGENT_API_KEY`, `SANDBOX_EXECUTOR_INTERNAL_TOKEN`,
  `DOC_RENDERER_INTERNAL_TOKEN`,
  `CLOUDFLARE_TUNNEL_TOKEN` if using automated publish, etc). Every pod
  pulls the whole thing via `envFrom.secretRef` -- add a key here, no chart
  change needed to use it. **Exception:** `sandbox-executor` and
  `doc-renderer` do not receive this Secret. Each gets a Secret of its own,
  `<release>-sandbox-executor-token` and `<release>-doc-renderer-token`,
  which the chart creates and which holds only that service's internal token
  (the service reads it as `INTERNAL_TOKEN`). The chart copies the value from
  the `SANDBOX_EXECUTOR_INTERNAL_TOKEN` / `DOC_RENDERER_INTERNAL_TOKEN` key
  of this Secret (the same values `api` and `worker` use), so adding those
  keys here is still all a customer does; a changed token is picked up at the
  next `helm upgrade`. The database URL, the encryption key and the provider
  keys never reach those two pods.
  Where the chart cannot read this Secret (`helm template`, `--dry-run=client`,
  Argo CD) it stops rendering instead of creating an empty token (which would make
  every api and worker call to those pods fail with 401 while the pods look
  healthy): pass the same values with `--set sandboxExecutor.internalToken=...`
  and `--set docRenderer.internalToken=...` (or a values file kept out of git),
  or create the Secret first. An explicit value always wins; on an upgrade
  without either, the value copied earlier is kept.
- **Data sources (optional).** To connect customer databases (PostgreSQL, Microsoft SQL
  Server, MySQL, MariaDB), add `DATA_GATEWAY_INTERNAL_TOKEN` (any long random value) to
  `erezagent-secrets` and set `dataGateway.enabled: true`. The chart then runs the data
  gateway, the only pod that connects to a customer database. Like the two services
  above it does not receive `erezagent-secrets`: the chart copies only that token into
  `<release>-data-gateway-token` (with `helm template` or Argo CD pass
  `--set dataGateway.internalToken=...`). With `networkPolicy.enabled: true` the pod
  accepts calls from `api` and `worker` only and reaches the database ports
  (`dataGateway.egress.ports`, by default 5432, 3306 and 1433) on public addresses. A
  database on a private address is reachable only after you list its range in
  `dataGateway.egress.privateRanges`, for example `["10.20.0.0/16"]`; list the narrowest
  range, and never the cluster's own pod or service range.
- **`erezagent-db-secret`** / **`erezagent-redis-secret`** -- only if you deliberately enable
  the bundled Bitnami sub-charts (`postgresql.enabled` / `redis.enabled`, both `false` by
  default, and neither works without an image override you supply).
- **cert-manager CRDs**, if `certManager.enabled: true`.

## Migrations, image tags and pod hardening

- **Migrations Job** (`migrations-job.yaml`) is a `post-install` and `pre-upgrade` hook. It first runs
  `ensure_app_role.py` (create or re-sync the app role, a no-op without `POSTGRES_APP_PASSWORD`) and then
  `alembic upgrade head`; it reads `<release>-app-db` as an optional Secret, because on the first upgrade to a chart
  version that adds it, the Secret does not exist yet when this pre-upgrade hook runs (the `api` entrypoint reconciles
  the role then). On a
  first install the `api` pods apply the migrations themselves at start (`entrypoint.sh`), so
  they become Ready without the Job; with `--wait` the Job then runs once and confirms the
  schema is at head. On every upgrade it runs first and migrates before the new pods roll out.
  It must not be a `pre-install` hook: that runs before the release's ConfigMap exists, so its
  pod could never start.
- **Image tags** are empty in `values.yaml`, which resolves to the chart's `appVersion`
  (`{{ .Chart.AppVersion }}`); set a component's `image.tag` only to pin or roll back.
- **Security context**: every pod uses the `RuntimeDefault` seccomp profile and drops all
  capabilities. Exceptions: `frontend` (nginx master starts as root to bind :80, so it keeps
  `CHOWN`/`SETGID`/`SETUID`/`NET_BIND_SERVICE` and `runAsNonRoot: false`) and
  `sandbox-executor` (Docker socket authority, seccomp only).
- **NetworkPolicy** (`networkPolicy.enabled`, off by default) is recommended wherever the CNI
  enforces it; it allows the api/worker to reach the sandbox-executor, doc-renderer, connector
  and security pods on their pod ports, and PostgreSQL/Redis on 5432/6379.
- **Ingress** raises ingress-nginx's 1 MB default body limit to 260 MB
  (`nginx.ingress.kubernetes.io/proxy-body-size`) so document uploads, Build My Business
  bundles and the upload of a partner phone app (up to 256 MB) work.

## Sandbox Executor (v4.4.0) -- Docker authority in a K8s cluster

`sandbox-executor` is the only workload in this chart with real Docker
authority, mounting the node's `/var/run/docker.sock` via `hostPath`. This
is a real, deliberate security tradeoff -- equivalent to what the Docker
Compose deployment already does, not a downgrade from it -- but it means
that pod can control every container on whichever node it lands on. Options:

- Accept it (the default) -- fine for a single-tenant, single-operator
  install, same trust model as the Compose deployment.
- Pin it to a dedicated, less-trusted-workload-free node pool via
  `sandboxExecutor.nodeSelector`/`sandboxExecutor.tolerations`.
- Disable it entirely (`sandboxExecutor.enabled: false`) if you don't need
  real project build/run/test/publish -- every other feature in the chart
  keeps working without it.

**Shared `/repos` storage**: `api`, `worker`, and `sandbox-executor` all
read/write the same project source tree concurrently, so `reposStorage`
provisions a **`ReadWriteMany`** PVC. Most default cloud block-storage
classes (EBS `gp3`, GCE PD, Azure Disk) do **not** support RWX -- you need
an RWX-capable class (NFS, EFS, Azure Files, Longhorn, etc.) or you'll get a
pending, unbindable PVC. Set `reposStorage.storageClassName` explicitly if
your cluster's default class isn't RWX-capable.

**Shared vault and generated-file storage**: uploaded documents, email attachments and vault notes
(`/vault`) are written by one pod and read by another (`api` and `worker`), so `vaultStorage`
provisions a **`ReadWriteMany`** PVC mounted in both. Creative assets, generated documents and persona
images (`/creative-assets`, `/generated-documents`, `/persona-assets`) share a second RWX PVC,
`assetsStorage`, mounted with one `subPath` per directory. Both need an RWX-capable storage class, the
same as `/repos`. Set `vaultStorage.storageClassName` / `assetsStorage.storageClassName` if your
cluster's default class isn't RWX-capable. With `enabled: false`, set `existingClaim` to a PVC you
provision yourself; leaving it empty mounts a per-pod `emptyDir` instead (not shared between `api` and
`worker`, and lost on restart -- for evaluation clusters only). Before upgrading an existing release,
check that your storage class supports `ReadWriteMany`: with the default `enabled: true`, `api` and
`worker` wait for the claims to bind.

## Data retention settings

The daily retention job (04:00 UTC) is configured through `configMap`: `EVENT_RETENTION_DAYS` (90),
`AUDIT_LOG_RETENTION_DAYS` (730) and
`RETENTION_REQUIRE_BACKUP_WITHIN_HOURS` (48). The job deletes in batches and skips a run, with an
attention signal, when no backup completed within the required window, unless backups are marked as
managed externally in Backup Center. `EVENT_RETENTION_DAYS` and `AUDIT_LOG_RETENTION_DAYS` must be at
least 1: the chart renders a number as written (a `0` is not replaced), and the job ignores a value below 1,
logs a warning and uses the default (90 / 730) instead of deleting everything.

`configMap` also carries `BACKUP_MANUAL_KEEP_MIN` (10) and `BACKUP_MANUAL_KEEP_DAYS` (30): a completed
backup with no schedule (a manual Back up now, or one whose schedule was deleted) is kept while it is among
the newest `BACKUP_MANUAL_KEEP_MIN` or younger than `BACKUP_MANUAL_KEEP_DAYS` days, and the daily prune job
(in the `worker`) deletes the rest together with its archive file. `0` for both turns that pruning off;
`--set configMap.BACKUP_MANUAL_KEEP_MIN=0 --set configMap.BACKUP_MANUAL_KEEP_DAYS=0` is rendered as written (the
chart applies no fallback to a number, so a `0` is never replaced by the default).
Scheduled backups follow their schedule's own retention. The first daily prune only reports what it would delete;
deletion starts 7 days later (Backup Center shows the date).

`configMap` also carries three `RECOVERY_*` settings of v4.106.0 (`RECOVERY_RESTORE_TEST_INTERVAL_DAYS` 7,
`RECOVERY_REQUIRE_OFFDEVICE` true, `RECOVERY_PRE_CHANGE_KEEP_DAYS` 14). Since chart 0.121.0 the recovery intervals, the
restore wait, the retention batch size and the two sandbox session limits are no longer chart values: they keep their
built-in defaults (6 and 1 hours, 300 seconds, 5000 rows, 10 rounds, 60 minutes). Recovery points are encrypted and kept at an
S3-compatible destination added in Backup Center, Recovery. The external-folder destination (`RECOVERY_EXTERNAL_PATH`) and
the `install.sh --recover` / `install.ps1 -Recover` installers target Docker Compose, not this chart; a Kubernetes recovery
is not covered by v4.106.0 (`docs/100_BUSINESS_CONTINUITY_AND_DISASTER_RECOVERY.md`).
`configMap.SENDGRID_API_URL` (default `https://api.sendgrid.com/v3/mail/send`) is changed only for the recovery drill.

The chart mounts no backup volume: `BACKUP_LOCAL_PATH` (`/backups`) is the pod's own disk, so a local archive is
lost with the pod. On Kubernetes use an S3 or NFS backup repository, or mount one shared ReadWriteMany volume at
`BACKUP_LOCAL_PATH` in both the `api` and `worker` pods. The prune job never deletes an archive file the worker
cannot see; the row is kept and Backup Center says so.

## Build My Business settings (v4.88.0)

`configMap` also carries `TWIN_MAX_FILES_PER_BUNDLE` (25), `TWIN_MAX_BUNDLE_MB` (200),
`TWIN_ANALYSIS_COST_CONFIRM_USD` (5.00) and `TWIN_SOURCE_RETENTION_DAYS` (90; `0` keeps uploaded files).
`api` reads the first three; the `worker` reads the retention value and runs the analysis and
build jobs. Uploaded files are stored under `twin-sources/` on the shared vault volume (`vaultStorage`,
`ReadWriteMany`), which both pods already mount, so no additional volume is required. The `api` and
`worker` images include the document readers, so no extra system packages are needed.

## Vendor contact for licences (v4.91.1)

`configMap.VENDOR_CONTACT_EMAIL` (`billing@erezagent.com`) and `configMap.VENDOR_RENEWAL_URL`
(`https://license.erezagent.com`, the customer portal) are where a customer is told to buy or renew a license.
Since v4.120.0 a value that still holds the default of an earlier release (a personal mailbox or the placeholder
`https://www.erezagent.com`) is read as the current default. They appear in the trial reminders and on the license screens.
Both `api` and `worker` read them; a blank or invalid value (the address must be one plain `name@domain.tld`; the URL must be http or https, without a user name or password) uses the default.

## License verification key

`configMap.LICENSE_PUBLIC_KEY` defaults to the vendor public key (the same key is built into the `api` and
`worker` images, so a blank value behaves the same). A signed license file is verified against it directly,
or through the certificate chain inside the file when the vendor has rotated its signing key. Override it
only to trust a different issuer: a single line with an escaped backslash-n between the PEM lines.

A license pasted in Settings is written to `/app/license/local.json` in the `api` pods, which is the `license`
subpath of the shared assets volume (`assetsStorage`), so it survives restarts and is shared by every replica.

## External Publish (v4.5.0) -- Cloudflare Tunnel in a K8s cluster

`cloudflared` is optional (`cloudflared.enabled: false` by default) and has
a real constraint specific to Kubernetes: a published project's target
address (`http://sandbox-{project_id}-{service}:{port}`) is a **Docker
bridge-network** address on whichever node `sandbox-executor` spawned that
project's container on -- that container is created directly via
`docker.sock`, not as a K8s pod, so it is unreachable through normal
cluster networking or any CNI overlay. To actually reach it, `cloudflared`
runs with `hostNetwork: true` and must be scheduled onto the **same node**
as `sandbox-executor` (set `cloudflared.nodeSelector` to pin both, or rely
on a single-node cluster). If you don't need automated Cloudflare Tunnel
publish, leave it disabled -- the manual/BYO and direct-DNS publish paths
have no such constraint (they only need the project's port published on the
node, same as any other exposed service).

## Not supported on Kubernetes: the Playwright MCP sidecar

The optional Playwright MCP sidecar (`playwright-mcp`, Compose profile `mcp`) exists only in the
repository-root `docker-compose.yml`. This chart deploys no such sidecar, so leave
`PLAYWRIGHT_MCP_ENABLED` unset (false) on a cluster: with it false the outbound-URL guard refuses the
sidecar's address like every other internal service. See docs/21, "Playwright MCP sidecar".
`PLAYWRIGHT_MCP_TOKEN` is not needed on a cluster either.

## Not supported on Kubernetes: browser tasks

Browser tasks start a short-lived browser with its own network, guard and egress proxy through the
sandbox executor's Docker authority (docs/101 section 16). That path is tested on Docker Compose only,
so leave `BROWSER_ACTION_ENABLED` unset (false) on a cluster; with it false no browser task can run,
whatever the owner's switch in the web app says. `BROWSER_ACTION_MAX_STEPS` then has no effect.

The chart also deploys no Prometheus. `PROMETHEUS_URL` (default `http://prometheus:9090`) is not set by
the chart, so the System Health metrics view reports Prometheus as unavailable. To use your cluster's
Prometheus, add `PROMETHEUS_URL` with its address to `templates/configmap.yaml` (the api reads every key
of that ConfigMap), or add the key to the application Secret (`erezagent-secrets`), which needs no template
change.

## Optional settings of v4.107.0 that are not chart values

Chart 0.107.0 adds one value, `configMap.FRONTEND_URL`, and leaves the rest of the templates and values as in 0.106.2.
The settings below are optional and are read from the application Secret (`erezagent-secrets`), which the `api`
and `worker` pods both load:

- **Telegram.** With `TELEGRAM_BOT_TOKEN` alone the worker reads the bot by long poll (the every-minute
  `telegram_intake_job`); it needs only outbound HTTPS, which the chart's NetworkPolicy allows. For the
  webhook, add `TELEGRAM_WEBHOOK_SECRET` (letters, digits, `_` and `-`) to the Secret. The public address comes
  from `configMap.FRONTEND_URL`: left empty, the chart writes `https://<ingress.host>` (`http://` when
  `ingress.tls.enabled` is false) while the ingress is enabled with a host, and both pods receive the same value
  from the ConfigMap. Set it to use another address; it is read after the Secret, so it takes precedence over a
  `FRONTEND_URL` kept in the Secret. With the ingress disabled the chart writes nothing and a `FRONTEND_URL` in the
  Secret still works.
  The worker then registers the webhook itself; the callback is `/api/connectors/telegram/callback`, which
  the default ingress routes to the API. `TELEGRAM_OWNER_CHAT_ID` is no longer the main way to name the
  owner's chat: each owner links a chat in Settings > Assistant, and the configured chat keeps working only
  on an installation with one workspace until a chat is linked.
- **Canva.** `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` are needed only for one integration shared by
  every venture; normally each venture pastes its own on the Connectors page (docs/102).
- **Slack, Outlook, Zoom (v4.107.2).** Each connector signs in through an app you register once:
  `SLACK_CLIENT_ID` / `SLACK_CLIENT_SECRET`, `MICROSOFT_CLIENT_ID` / `MICROSOFT_CLIENT_SECRET` /
  `MICROSOFT_TENANT` (default `common`), `ZOOM_CLIENT_ID` / `ZOOM_CLIENT_SECRET`. All optional; add the
  ones you use to `erezagent-secrets` (the API and the worker both read them).
- **A person's own Outlook mail, Outlook calendar and OneDrive (v4.120.1).** They use the same Microsoft app
  and the same three keys; no new value. The app registration needs these delegated Microsoft Graph
  permissions: `offline_access`, `User.Read`, `Mail.Read`, `Mail.Send`, `Calendars.Read`,
  `Calendars.ReadWrite`, `Contacts.Read`, `Files.Read`, and the account type that includes personal
  Microsoft accounts if people connect personal Outlook.com accounts. The redirect address is unchanged.
- **A person's own mailbox by IMAP (v4.120.1).** `networkPolicy.mailPorts` (default `[993, 465, 587]`): with
  `networkPolicy.enabled: true` the `api` and `worker` pods may reach public mail servers on these ports
  besides 443 and 80. An empty list blocks IMAP at the network level.
- **Plan limits** (routines, browser tasks, MCP servers, Canva) come from the subscription or the licence,
  not from a chart value.

The worker schedules 204 jobs (189 in v4.107.0, 194 in v4.111.0, 198 since v4.115.0, 204 since v4.117.0); none of the new ones needs a chart setting.

v4.119.0 (the Windows installer on WSL 2) adds no chart value, no environment variable and no database step; the change is in the
Docker Compose installers. The daily exchange-rate refresh now asks the rate service at its new address (`api.frankfurter.dev`)
over the outbound HTTPS the NetworkPolicy already allows. The built-in reading browser (`PLAYWRIGHT_MCP_ENABLED`) is not part of
this chart; leave it off.

v4.118.0 (getting-started videos) adds no chart value and no environment variable. Its four database steps (692 to 695) are
applied by the migrations Job; 693 is one-way, so take a database backup first: the way back to 4.117.1 is that backup.

v4.107.1 (shekel prices with Israeli VAT at plan checkout) adds no chart value and no environment variable. Its one
database step, migration 640, is applied by the migrations Job; the VAT rate is a setting the platform owner edits
in the application under Licensing > Plans.

v4.116.1 (the working day end to end) adds no chart value and no environment variable. Its two database steps (679 and
680) are applied by the migrations Job, can be rolled back, change no table and insert no sample or business rows. On an
installation in use no model changes by itself: the instance administrator approves the proposal **Run planning and the
Board on the premium model** in Self-Improvement. Board reviews, plan generation and goal breakdown now run as worker
jobs after the request has answered, so the worker Deployment must be running for them to finish.

v4.116.0 (Arabic, the current OpenAI tier models) adds no chart value and no environment variable. Its three database
steps (676 to 678) are applied by the migrations Job, can be rolled back and insert no sample or business rows. The
existing installation keeps its OpenAI models until the instance administrator approves the update in Self-Improvement;
the live check of each new model uses the outbound HTTPS to OpenAI that the NetworkPolicy already allows. The
`doc_renderer` image now carries the Arabic font.

v4.111.0 (model selection by the kind of work and by verified results) adds no chart value and no environment variable.
Its four database steps (657 to 660) are applied by the migrations Job and insert no sample or business rows. The worker schedules 194 jobs:
the one new job (every 30 minutes) runs an owner-approved comparison of a new model and does nothing otherwise, and
the `worker` pod's existing resource requests and limits are enough. The daily search for new models and the comparison
job need only the outbound HTTPS to the AI providers that the chart's NetworkPolicy already allows. To receive e-mail
notices set `configMap.EMAIL_PROVIDER` (`mock` keeps notices in the app and on Telegram) and `configMap.EMAIL_FROM_ADDRESS`,
with the provider's key in the Secret.

## Everything else

`api`/`worker`/`frontend`/`connector`/`security` follow the standard
Deployment+Service+NetworkPolicy pattern -- see `values.yaml`'s comments on
each block for resource/probe tuning. Run `helm template . | kubectl apply
--dry-run=client -f -` (or `helm install --dry-run`) before a real install
to review the full rendered manifest set.

## Recovery points and project volumes (docs/100 section 22)

The `project-volumes` component of a recovery point reads the Docker volumes of deployed projects through the
`sandbox-executor` pod (no chart change was needed: the same internal Service and token, the same node Docker socket). It
works only on the node where that pod spawns the project containers. Without the executor (or without the socket) a
project that declares named volumes shows as a failed volume in the point and the point is `degraded`, never silently
complete. A recovery onto a cluster restores project data into the volumes of the node where the executor runs and starts
no project.
