# MSP Guide -- Running ErezAgent for Multiple Clients

**Version: v5.3.0**

This guide is for Managed Service Providers running ErezAgent for multiple clients, or as a
white-label service desk. It's organized by topic, not by release -- every capability is described
as it works today, with a small `(since vX.Y.Z)` tag where the version matters. For installation
and upgrade mechanics, see `docs/DEPLOYMENT_GUIDE.md`; for day-to-day configuration and governance
that applies to any deployment (single-tenant or multi-client), see `ADMIN_GUIDE.md` -- this
guide focuses specifically on what changes when you're running one or more client businesses
instead of your own.

---

## 1. Why ErezAgent for MSPs

ErezAgent is an AI Company Operating System, not a chatbot -- it runs missions, agents, and
governed actions against a real business's data, with every high-risk action gated behind your
approval. For an MSP, that makes it a genuine multi-client operating layer rather than a per-seat
tool:

- **AI service desk** -- automated Tier 1/2 ticket routing, response drafting, and escalation, per
  client.
- **Client health monitoring** -- a cross-client portfolio view: health scores, SLA compliance (as entered),
  open/critical tickets, ARR, and renewal risk, all in one place.
- **Proactive intelligence** -- anomaly detection, capacity warnings, and CVE alerts surfaced to
  the right team, scoped to the right client.
- **Automation with a human in the loop** -- agents handle repetitive work (provisioning checks,
  backup verification, monthly reporting) but nothing destructive or client-facing executes without
  your approval.
- **One governance model across every client** -- the same approval engine, risk tiers, and audit
  trail apply whether you're running one business or twenty.

Everything in this guide assumes you've already read `ADMIN_GUIDE.md` for the mechanics of
roles, connectors, backups, and security policy -- those apply identically per tenant; this guide
covers what's specifically different about running several of them.

---

## 2. Deployment Models for MSPs

Two deployment models both give you real, database-enforced client isolation -- pick based on
your compliance posture and operational preference.

### Option A -- One instance per client (recommended for strict compliance)

```
client-a.yourcompany.com -> ErezAgent stack A (own DB, own Redis, own API keys, own containers)
client-b.yourcompany.com -> ErezAgent stack B
```

Each client gets a fully separate deployment: no shared database, no shared Redis, no shared
process. This is the right choice when a client's contract or regulatory environment requires
physically separate infrastructure, not just logical separation. Follow `docs/DEPLOYMENT_GUIDE.md`
for each client's install; there's no special "MSP" install flag to set -- it's the same Web
Installer Wizard or shell installer you'd use for a single-tenant deployment, run once per client.
With the client's consent, each installation can report its status to your platform-owner
instance automatically; see "Provider Fleet page" in section 10.

### Option B -- Shared instance, multiple tenants

```
shared.yourcompany.com -> one ErezAgent deployment, N client tenants, each with its own
                            database rows -- never its own database
```

A single deployment serves every client as a separate tenant. Each tenant's data is isolated at
the PostgreSQL row level -- see section 3 for exactly how that guarantee works. Owner/operator/
observer roles are built-in RBAC per user; a client's own admin user only ever sees their own
tenant's data, board, and dashboards. This model is operationally lighter (one set of containers to
patch, monitor, and back up) and is what most MSPs running more than a handful of clients choose.

A permanent automated check fails the build if any tenant-scoped table is added without row-level
security, so isolation does not need to be re-verified per release. (The live
`GET /api/tenants/rls-status` diagnostic is owner-only and is available on the platform owner's own
instance only; other installs return 403 for it.)

---

## 3. Tenant Isolation -- The Real Guarantee

This is the mechanism every other section of this guide relies on. Read it once here; nothing else
in this guide re-explains it.

Every tenant-scoped table is protected by PostgreSQL Row-Level Security, enforced through a
dedicated, non-superuser database role (`erezagent_app`) rather than the database's bootstrap
superuser account -- this matters because PostgreSQL row-level security policies do not apply to a
superuser connection by design, so ErezAgent's application traffic deliberately never connects as
one. `TenantContextMiddleware` extracts the caller's tenant from their JWT on every request and
sets it as a session-scoped Postgres setting that is reset when the connection returns to the pool; every RLS policy checks that setting before
allowing a row to be read or written. A permanent, automated CI check fails the build if a new
table is ever added without tenant scoping, so this guarantee holds as the platform grows -- it is
not something you need to re-verify release over release.

Background workers and migrations run with no tenant setting, which is the deliberate, audited
convention this system uses for "operate across all tenants" (running a scheduled job for every
client, applying a schema migration) -- the per-request boundary itself always stays in force.

**What this means in practice for your client fleet:**

- One client's users, missions, agents, connectors, contracts, revenue data, support cases, and
  every other tenant-scoped record are database-enforced invisible to another client's session --
  not merely filtered at the application layer, where one missed `WHERE` clause would be enough to show a row.
- A client's own admin (operator or owner role on their own tenant) only ever sees their own
  tenant's records -- the database itself refuses any other row.
- This is the same guarantee whether you run Option A (one stack per client) or Option B (shared
  instance, many tenants) -- Option A adds physical separation on top of it; it doesn't provide
  isolation that Option B lacks.
- This automatically covers newer per-client data too, with no MSP-specific configuration --
  for example, each client's GTM motions, segments, offers, and commercial-intelligence view
  (`since v4.75.0`) are as database-enforced isolated as their revenue, support, and product data.
- **A second, narrower isolation boundary sits inside each client's tenant (since v4.84.0):** a
  client's own venture staff -- employees they invite scoped to one venture only, not a full
  admin account -- authenticate through a distinct JWT scope that's structurally rejected by
  every route except the small set explicitly built for it, and every read/write is checked
  against the caller's live venture membership on top of the tenant-level RLS boundary above.
  You don't configure or manage this -- it's a within-tenant guarantee your client's own owner
  controls from their venture's Staff panel, invisible to you unless they ask for help.
- **A third, narrower surface for a client's own end customers (since v4.85.0):** if a client
  turns on a Business Record type's Customer Portal, their customer reaches only their own
  record, at a link scoped to that one venture and that one record -- re-verified on every
  request, never trusted from the link itself. Same as the staff boundary above, this is
  configured entirely by your client's own owner from their record type's builder; nothing for
  you to set up, and no change to the tenant-level isolation guarantee it sits inside.
- **Each client has its own AI workforce settings (since v4.88.0):** the core agents (CEO, CFO and the rest) are shared
  templates, but every tenant keeps its own enabled flag, status, daily token budget, default model, prompt override and
  department for them. A client's owner changes only their own tenant's values (owner-only); another client, and the
  template itself, are never affected, and the tenant isolation above applies to these settings like any other
  tenant-scoped record.
- **Business models are per tenant and per venture (since v4.88.0):** what a client uploads to Build My Business
  (documents, extracted text, the proposed model, change history, record migrations) is stored under that client's tenant and
  venture and is invisible to every other client. Uploaded files are deleted automatically after the client's retention
  period (`TWIN_SOURCE_RETENTION_DAYS`, 90 days by default). AI reading of a client's documents is off until that client's
  owner grants consent in Settings > Data & Privacy, and the consent is per tenant, so granting it for one client never
  applies to another.

**Shared/Option B installs (since v4.76.0):** the owner-only unhandled-API-error log
(`/api/admin/api-errors...`) is now scoped per tenant: a client's owner sees only their own
tenant's errors, plus errors with no tenant context yet. No action is needed on your end; it
applies automatically on upgrade.

**Install-wide administration on shared installs (v4.89.0):** a few surfaces act on the whole install
rather than one client: Backup Center (recovery points, restore, downloads), feature flags and the kill switch, secret rotation, installing the install-wide license,
the background-job dead-letter list, the exchange-rate refresh and
vault relocation. On a shared install these are available only to the owner of
the **home tenant** (the install's first active tenant, which is yours as the operator). A client's
owner is refused on each of them, so a client admin never operates on the whole install. On a
single-tenant install the tenant's owner keeps all of them. The shared document vault is also
separated per client: a client reads only `tenants/<tenant-id>/...` plus its own
`customer-documents/<tenant-id>/` and `twin-sources/<tenant-id>/` folders, while every other
top-level vault file (including everything written before this release) is treated as shared
content belonging to the home tenant.

**Moving a client's older vault notes (since v4.89.3):** notes written for a client before
v4.89.0 sit at the top level of the vault and therefore look like shared content, so the client
cannot read them. As the home tenant's owner (signed in with a real account) call
`POST /api/vault/relocate`. By default it is a dry run that lists what would move. With
`apply=true` it moves a file into `tenants/<tenant-id>/` only when the database shows exactly one
non-home tenant owning it and the destination is free, updates the stored paths in the same step,
and writes an audit entry. Files of the home tenant, files claimed by several clients, records
without a tenant, missing files, symbolic links and anything outside the vault are left in place and
reported. Work is done in batches of up to 500 (`limit`, then `after=<next_after>` until it is
null); running it again is harmless.

**Roles inside each client's tenant (v4.87.0):** a client's users are owner, operator, or
observer. Observers are read-only everywhere. Operators do daily work (tasks, notes, customers,
departments, campaigns, leads) but do not approve actions or execute agents. Owners alone can
hard-delete or cancel higher-impact records (missions, projects, contracts, deals, subscriptions,
budgets, resources, policies, workflows, venture domains, voice profiles) and rotate secrets or
keys; those controls appear disabled with "Owner role required" for everyone else, and a refused
action is rolled back with the reason shown. The User Guide's Roles and Access section lists what each role can do.

**Since v4.49.0**, `GET`/`PATCH /api/tenants/current` and the GDPR erase/export, agent execution,
prompt version, customer record, and backup-file-listing endpoints all resolve strictly to the
calling session's own tenant.

For the full mechanics (the `erezagent_app` role, the session GUC, per-user isolation within a
tenant), see `ADMIN_GUIDE.md` sections 2 and 9.

---

### Webhooks, project folders and install-wide settings on a shared instance (since v4.91.0)

- **Lead webhooks:** on an instance with more than one tenant, Twilio, Meta Lead Ads and LinkedIn webhooks use
  `/api/webhooks/<provider>/<tenant-id>` so each lead lands in the right client. The bare URL is accepted only on a single-tenant
  instance. A WhatsApp number or Facebook/Instagram page can be connected by one tenant only, and events for an id claimed by more
  than one tenant are ignored.
- **Project folders:** each client's project folders are separate; a project name another client already uses gets a distinct folder
  name, and file, shell, sandbox, scan, download and deployment actions refuse another client's folder.
- **Install-wide settings:** diagnostics, model routing overrides, revisions of shared platform skills, the licensing catalog,
  Value Hunter scanner settings and the shared action catalog are changed by the instance administrator only; a client's owner
  cannot change them. Routing overrides and shared-skill revisions are sent for approval and applied after the owner approves
  them in Self-Improvement.
- **Model selection per client (since v4.111.0):** each client's agent turns and mission steps are matched to the kind of work, and a model is
  preferred on verified results only from that client's own finished work (at least 8 verified results from 5 tasks over 14 days, each venture
  on its own); one client's results never influence another's, and a client's personal-assistant calls are never part of them. A model, a
  privacy setting or a preference a client's owner chose is always kept. A client's owner can ask why a model was used in chat or by voice, see
  verified results on the Effectiveness tab, compare a new model with a typed spending cap (web app only) and roll a change back. A change to the
  shared catalog or a routing setting affects every client, so it is approved by you as the instance administrator, with a check against verified
  results after approval and a rollback option.
- **Installation settings and connection keys (since v4.121.0):** the instance administrator changes the installation's everyday
  settings and its own keys for other services under **Settings > Installation** (Installation settings and Connection keys), without
  editing `.env` or restarting; clients' owners cannot open these pages. Values that must exist before the application starts stay in
  `.env` and are reviewed with the installer's review mode (`install.sh --reconfigure`, `install.ps1 -Reconfigure`, or **Review settings
  and restart** in the web installer).
- **WhatsApp for clients' owners (since v4.121.0):** WhatsApp uses one Meta app per installation: the App Secret and the verify token are
  set once under Connection keys, and every workspace of the installation connects numbers that belong to that app. A provider who hosts
  several customers on one installation registers the customers' numbers under the provider's Meta app (Meta's Tech Provider and Embedded
  Signup programs exist for this), or gives each customer an installation of their own. Template messages are charged by Meta to the
  WhatsApp Business account that owns the number. The channel is off in every workspace until its owner turns it on, and the daily limit
  of template notices (20 at most) is set per workspace.
- **Live events and chats:** the live event stream checks the signed-in user when it connects and every five minutes, and chat
  conversations are private to the user who started them.

## 4. Per-Client Branding & White-Labeling

### Platform-level branding

Since v4.120.0 an installation whose license includes **white label** (an add-on of the Agency, Business and
Business Plus plans) carries your brand without changing any file or rebuilding an image:

1. Open **Settings > Branding** as the owner.
2. Enter the product name, a short name and the sender name of outgoing e-mail; choose the accent colors for light and
   dark mode; upload a logo, a logo for dark mode and an icon; and choose whether the "Powered by" line is shown on
   the customer pages. Beside each color the screen shows whether text on it stays easy to read.
3. Choose **Save branding**.

The brand then shows on the sign-in page, the screens, the browser tab, the e-mails and notices the installation
sends, and the customer pages. The legal documents keep the vendor's name. **Back to the standard look** removes
the brand, and an installation whose license no longer includes white label returns to the standard look by itself;
nothing else changes. The full list of fields and where they show is in the Admin Guide ("Your brand (white label)").

**A phone app under your own name.** With the **partner phone app** add-on (it needs white label), you receive an
Android app built under your name and signed with your own certificate. Upload it in **Settings, Mobile App >
Partner phone app** with **Check and upload**; the installation then offers that app to its people. **Back to the
standard app** offers the ErezAgent app again. Build the partner app again with every release and upload it after the
client's upgrade. With 5.3.0 this is required: a partner app built for an earlier version is not accepted by a 5.3.0
installation (the new app no longer asks to start when the phone starts), and the app uploaded before stays offered
until the new build is uploaded.

### Installers under your own name (since v4.120.0)

The command-line installers (`install.sh`, `install.ps1`, the upgrade, rollback and recovery scripts) and the web
installer can show your product name instead of ErezAgent. Put a plain-text file named `brand.env` into the release
folder you hand to your client (beside `install.sh`, `install.ps1` and `docker-compose.yml`), or beside the web
installer program:

```
BRAND_NAME=Acme Operations
BRAND_SHORT_NAME=Acme
```

- `BRAND_NAME` is the name the installer shows; `BRAND_SHORT_NAME` is optional and defaults to the name.
- A name has at most 40 characters: letters A to Z, digits, spaces and `. _ + & -`, starting with a letter or digit.
  A value outside these rules is not used: the installer says so once and keeps its own name.
- Keep the file in the release folder: upgrades leave it in place, and on Windows it is carried into the Linux
  environment and the start-up task, so later messages show the same name.
- Only the text people read changes. Folder names, the Windows distribution and task names, Docker names and the
  settings in `.env` stay as they are, so support steps and commands work the same for every package.

The name inside the application is set separately, in **Settings > Branding**. For the steps on a single computer,
see "Installers under a partner's name" in `docs/DEPLOYMENT_GUIDE.md`.

### Per-client portal branding

Each client (venture) gets its own brandable support and booking surface without touching code --
their own logo, color, and display name, so a client-facing page never looks like it's shared with
another client on the same install. Configure this from that venture's **Customer pages** panel (the button on its
card): a readable address per venture (`/support/<name>`, `/book/<name>`), a name, logo and color, a custom
domain, or an embeddable widget for the client's own site.

**Self-service custom domains (since v4.42.0):** a client's booking page (`/book/<name>`) and
support page can each claim their own domain without any DNS work on your side -- the client adds a CNAME
from the short name to your installation's public name and one TXT record that proves they own the name (the
exact records are shown with copy buttons in the venture's **Your own web address** section, since v4.121.0).
Once the name points to your installation and ownership is proven (Verify now, or the automatic check about
every 30 minutes) the domain goes live and its certificate is issued. The installation finds its own address
from its domain; `PUBLIC_SERVER_IP` is needed only when your installation's own name is behind the Cloudflare
proxy, and the section then shows an A record instead. The first organization to prove a name owns it, so a claim made by someone who does not control the DNS
cannot block your client. This is the way to give a client's pages their own address; there is no manual
Caddy step. (The older manual domain field of the Support screen was removed in v4.95.3.)

### Per-client AI identity (Persona, since v4.44.0; self-service UI since v4.46.0)

Each client's support and booking portal can present a configured **External Representative**
identity instead of a generic "Support" label -- a name, avatar, tone, and language, scoped to that
one venture (and optionally to a specific customer or project within it). Configure identities from
**Persona Management** (Knowledge & Learning group) -- self-service, per client, and cross-tenant
write-safe: the system independently verifies a representative you create actually belongs to your
own tenant's venture/customer/project before it's ever saved, so you can never accidentally create
an identity that points at another client's data even by supplying its ID directly.

A Persona is identity and presentation only -- assigning one to a client-facing agent never changes
what that agent is allowed to do or which connectors it can reach; every authority decision still
comes from Agent Policies and approval gates, completely independent of branding. Like every other
Persona change, going live requires your (owner) approval. See `ADMIN_GUIDE.md` section 4 for
the full mechanics, including Hebrew/RTL rendering for a client whose configured language needs it.

---

## 5. Per-Client Support Operations

**Customer Operations** gives every client their own real, brandable support portal (see section 4
for the branding side) with case data isolated the same way every other tenant-scoped resource is.

- **Separate URL per venture**, with its own case data.
- **Telegram notification on every new case**, so you never miss a new ticket across your book of
  clients.
- **Email routing** supports either a dedicated mailbox per client or one shared mailbox with
  alias-based routing -- useful when you don't want to provision a mailbox per client.
- **Support Analytics** (Governance group, venture-filterable) -- case volume and SLA performance
  across your whole book of clients, or drilled into one.
- **AI-drafted responses and escalation** for Tier 1/2 tickets, tenant-scoped, always through the
  same approval gate as any other agent-drafted client communication.

### Per-Client CRM Workspace & Document Collection (since v4.78.0)
CRM Workspace and Document Collection are venture-scoped like everything else here -- a checklist,
requirement, or uploaded file created for one client venture is never visible from another's, and
the customer portal upload/status view re-verifies ownership on every request rather than trusting
a session token alone (a real adversarial test proves this closed). A WhatsApp connector can be
connected per client venture (its own access token + phone number) or account-wide if you run one
shared number across clients who don't need their own. Useful for client onboarding paperwork
(engagement letters, KYC/compliance documents) without building a separate intake process per
client.

### Document review and venture staff workspace (v4.86.0-v4.87.0)
A client's venture staff sign in to a focused workspace (My Work, Business Records, Document
Review, Incidents, Appointments) limited to their own venture. In Document Review, staff and
owners can open a submitted file with **View file**; the download is limited to the caller's own
tenant and venture and every download is audit-logged. Business Record file fields have a
matching Download button. Each client venture also has a **Venture Commerce** page for its own
products, subscriptions, and refunds toward its own customers, kept separate from your platform
billing.

### Customer Operating Intelligence across your book of business (v4.79.0)
The portfolio-wide **Needs Attention** view (in CRM Workspace) is filterable by venture, so you can
see every client-venture's own open findings (churn risk, renewal approaching, stalled deal,
overdue document, SLA breach) without them ever mixing across clients -- the same explicit
venture/tenant scoping every other cross-client view in this guide already follows. A governed AI
Customer Brief is available per end customer, and Executive Office can answer questions about a
named end customer even when you don't have their workspace open.

### Per-client business data and dashboards (since v4.117.0)

A client's owner can connect the databases the client's business already runs (PostgreSQL, Microsoft SQL Server, MySQL, MariaDB, or a REST or MCP source) and get approved figures, dashboards, monitors and scheduled reports from them, without replacing any system. For you as the provider:

- **Isolation per client.** A data source, its tables, metrics, saved questions, results, dashboards, schedules and exports belong to one client workspace and, inside it, to one venture; the same row-level security and venture scope as every other client data apply, and a client never sees another client's source. On a shared instance each client's owner connects their own sources; on one instance per client, each client install has its own data gateway.
- **Read only, and the client decides.** ErezAgent reads a client's database only with a login that can only read, which the client's database administrator creates with the script on the **Data sources** screen; a login that can write is refused. The client's owner approves each source (the address, the login, what an AI model may see, the limits) in the web app; provider staff and operators cannot connect or approve a source. Nothing in a client's database is ever changed.
- **What reaches an AI model** is set per source by the client's owner. The default is names of tables and columns only, never data, and a source can be limited to a model that runs on the client's own installation, which suits clients with strict data rules.
- **Network.** The data gateway is a separate container that is allowed to reach only the addresses the client's owner approves. For a client database on a private network, open the database port to the machine that runs the client's ErezAgent and have the owner approve the addresses; on Kubernetes list the range in `dataGateway.egress.privateRanges`. See the Deployment Guide and `KUBERNETES.md`.
- **Plan and price.** Starter, Builder and Agency include 1 data source and 5 scheduled reports, Business 5 and 50, Business Plus 20 and 250; Enterprise and Provider limits come from the contract. Two add-ons are on every plan: +5 data sources and +50 scheduled reports.
- **Reports to a client's own customers.** A report to an address outside the client's workspace waits for the client owner's approval each time it is sent.
- **Client staff.** A client's venture staff can be given a read-only **Dashboards** page and the right to download a dashboard, and see only the dashboards the owner shared with their staff role.
- **After a restore.** A restored client installation pauses every schedule and asks for each data source to be checked before it connects again.

---

## 6. Per-Client Appointment & Engagement (since v4.41.0)

Running scheduling for several client ventures instead of one business, every client gets its own
appointment types, availability windows, and bookable resources, but you manage all of it from the
one place you already manage everything else.

A client's own real public booking page (an extension of the support portal you've already set up
for them, not a second thing to configure) takes external meeting requests directly, checks that
client's connected Google Calendar for conflicts, and hands out a real Google Meet link -- no
juggling a separate scheduling tool per client account. Google Meet is the only meeting
provider with an implementation today; Zoom and Microsoft Teams are listed as not configured.

Before a client meeting, an Engagement Brief pulls from that client's own history, so you (or the
teammate covering that account) walk in prepared even if you weren't the one who booked it. After
the meeting, structured outcomes and a drafted follow-up email land on that client's own record and
still go through the same approval you already require before anything is sent.

**Appointment Intelligence (since v4.43.0):** meetings can link to a client's real business context
-- venture, project, customer, lead, or support case -- with ErezAgent proposing the link (never
applying one without your confirmation). Set an objective when a meeting is booked and get an
honest answer afterward on whether it was actually achieved; a report on the Appointments screen
shows which meeting types actually convert to pipeline value, broken down by venture -- useful for
showing a client (or yourself) which engagement types are worth the calendar time.

**Each client's own Google connection (since v4.115.0):** a venture's bookings, free and busy times
and meeting transcripts use that venture's own Google connection. A workspace-wide Google connection
serves a venture only after an owner marks it **Use this connection for every venture** on its
connector card, so one client's calendar is never used for another by accident. After a client's
Google Meet meeting, its transcript is kept with the appointment where the client's Google plan
records transcripts, for 365 days unless the owner sets another period for that venture.

**Plans for managed customers (since v4.115.0):** a plan can now limit the minutes of live voice
conversation a workspace uses each month, and keeping meeting transcripts is a plan feature. Every
current plan includes transcripts and sets no minutes limit. A customer's subscription keeps the
terms of the plan version it was bought on; a limit you add to a new plan version applies only to
subscriptions on that version. When a limit is reached, live voice conversation does not start and
the customer's recorded voice messages keep working. Live voice conversation is off in each
workspace until that workspace's owner switches it on. If you run your own reverse proxy in front
of a managed install, it must pass WebSocket upgrades for `/api/v1/voice/stream` (see the
Deployment Guide).

**Self-service booking domains (since v4.42.0):** a client's booking page gets the same
self-service custom-domain path described in section 4.

---

## 7. Per-Client Security (since v4.40.0)

Managing several client environments means one **Security Passport** per client product (plus your
own platform) -- a single honest PASS / WARNING / FAILED / NOT_TESTED status you can check before a
client conversation instead of digging through raw scan output. It covers threat modeling, code/
dependency/secret/container scanning, software bill of materials, release signing, adversarial
tenant-isolation testing, and open findings. Browse every client asset's passport from **Security
Assurance**'s Portfolio tab.

A real SBOM plus a signed release-provenance record is available per client build, ready to hand a
client's auditor directly.

When an actual incident happens on a client's environment, governed containment actions -- revoke a
credential, disable a user, rotate a secret, disable a route, roll back a deployment -- are
available per-asset, and every one of them still requires your explicit approval before it
executes. No separate incident-response tooling is needed per client.

**Gates on client-delivered code (since v4.20.0):** every project you build for a client gets a
real security scan (Bandit/pip-audit/npm-audit/secret/Dockerfile) automatically at the end of every
build round, tenant-scoped like everything else. Formal acceptance and external publish are both
gated on that scan and, since v4.101.0, on the project's **quality assessment** (Product Assurance >
Readiness tab): from the files that changed, ErezAgent lists the checks the change needs (tests of the
right kind, a browser scan, a security scan, a release certification) and judges each against the
project's own records for the code as it is now -- Passed, Failed, Not tested, Evidence stale or Not
applicable, never a score. An open check passes only when the owner waives it in the web app with a
written reason (10 to 1,000 characters) that is recorded and holds for the current code only; the
typed security override on publish no longer exists. Certifications and test runs recorded before
v4.101.0 carry no code fingerprint, so each client project is certified once more before its next
publish or acceptance. Secure-coding standards are injected directly into the prompts a client's
project is built from.

For the full Security Assurance mechanics (scanners, gate rules, exceptions), see
`ADMIN_GUIDE.md` section 9.

---

## 8. Per-Client Customer Solution Delivery

When a client sends their own requirements document, ErezAgent turns it into a governed
solution-delivery mission scoped to that client's tenant: requirements extraction, feasibility
classification, a technical blueprint with real Executive Board approval, delivery-team assembly,
work-item generation from the approved blueprint, execution, per-requirement test evidence gating
formal acceptance (any open check, including the quality assessment, is owner-waivable with an
audited reason), and deterministic requirement
invalidation on change requests.

Delivery finishes with either a real approval-gated SSH deployment to the client's own server, or
an export bundle (Docker/Kubernetes) plus ongoing maintained-asset tracking (SLA, support
responsibility, operating cost). Every step -- including every deploy -- still needs your explicit
approval; nothing ships to a client's environment automatically. Kubernetes deployment specifically
remains a manual, export-only process, since no Kubernetes API automation exists yet.

**Android Customer Delivery (since v4.39.0):** when a client asks for a native Android app, it goes
through the exact same governed flow (requirements -> blueprint -> Board approval -> build), so it
shows up on that client's own Customer Asset tab and acceptance record like any other deliverable.
Signing credentials are stored per-project and are owner-only to read or manage -- one client's
keystore is never reachable from another's project, even under the same tenant; every read returns
only a fingerprint, never the raw key.

**Design consistency per client (since v4.15.0-v4.16.0):** each client project keeps its own design
language across missions, gets a real accessibility scan, a responsive check across device sizes,
and a visual-regression comparison automatically. Critical design problems block a mission from
being marked accepted until resolved. If a specific client already uses Figma, you can connect that
one client's own token from their project's settings -- per-project, never shared across clients.

**Client contracts (Legal skills, since v4.33.0):** the Contract Intelligence page covers both a
jurisdiction-general pack (mutual NDA, SaaS MSA, SaaS ToS, vendor/reseller agreement review,
contractor IP-assignment review, trademark clearance, open-source license compliance) and an
Israel-specific pack, available on every client venture. An **AI Review** action runs a chosen
review against a client's actual contract text and shows the result on the page. A contract can be
linked to a client's business and the page filters by it. A failed analysis leaves the contract
unchanged, and every legal answer ends with the statement that it is an AI-prepared draft for
qualified counsel, not legal advice. Since v4.102.0 a contract also carries a jurisdiction the
client's owner states (never inferred), facts, counsel flags the owner confirms or dismisses, and
law sources the owner supplies; a contract with a confirmed counsel flag or no stated jurisdiction
can ask for review by a qualified expert before it is sent for signature. Experts carry credentials
and jurisdictions that the owner enters and that are shown as owner-attested.

**Sales and customer success for a client (since v4.103.0):** each client business has its own deals,
customers and thresholds. A deal shows which discovery answers and buying-process elements are
evidenced and which are missing; a statement counts as evidence only when its source record is found
in that client's workspace and the quoted words are in it, and a contact's title never counts. The
owner sets the amount, sales-cycle days and ARR that make a deal complex or a customer strategic, and
a value that is not set is listed as missing. A client customer who left is marked churned (the
renewal, health and lifecycle history stays); deleting a customer or a lead is owner only. Experts can
hold the domains sales and customer success, and a review can be about one deal or one customer, with
the customer and its contacts shown to the reviewer only by role. Readiness blocks no stage or action.

**Product and Operations practice per client (since v4.105.0):** a client's product opportunities and operations improvement tasks show the practice that applies, its steps and what each still needs; nothing is held back because of it. A validation or a suspected cause is concluded by a person on a measurement or a record, and an AI suggestion is never evidence. The owner can record a release made outside ErezAgent so the outcome is measured from that date. An improvement is claimed only against a recorded baseline, and a constraint is named only when completed waits show one.

**Product evidence and operational writes per client (since v4.104.0):** a client's product opportunities reach the Executive Board only with a written problem, the minimum number of distinct identified reporters and an outcome target the owner confirmed, and an outcome is shown as measured only from readings people enter. Pricing and SLA credit writes for a client are read back with that client venture's own credentials; an unfinished read-back is retried every ten minutes (three reads) and then shown as failed for a person to check. With two owners on the workspace, the requester of a price publication, a credit or a policy activation cannot approve it.

**Configuration-first delivery with Build My Business (since v4.88.0):** many client requirements are about how the
business runs (stages, documents to collect, who can see what, portal pages, reminders), not a new application. After
you approve a client's requirements, the mission's **Business Twin** tab sorts each one by what it takes to deliver:
**A** existing capability or configuration, **B** a template covers it, **C** a small extension, **D** new development,
and proposes a model for the client's venture. The client's owner reviews it in Build My Business exactly like a model
built from documents, with an impact analysis, one approval and a rollback. If every approved requirement is A or B, no
standalone application is generated; only the C and D requirements go to the blueprint and build path above. A client who
has no formal requirements document can upload their own paperwork, or describe their business, in the same screen.

**Solution Templates for consultants (since v4.88.0):** once a client's model works, the owner can promote parts of it to
a template. Promotion removes names, contact details, documents, credentials, customers and staff automatically, shows a
report of what remains, and requires the owner to acknowledge it before publishing. Installing a template into a venture
creates a draft that still goes through preview and approval, so nothing reaches a client's customers unreviewed. Templates
belong to the tenant that created them and are never visible to another tenant, so a template you build in one client's
tenant cannot be installed into another client's. If you run many clients as ventures inside one tenant (your own
consultancy tenant), a template can be installed into any of those ventures. Templates provided with the platform are
readable by every tenant and cannot be modified by one.

---

## 9. Fleet Management

### Upgrading multiple client deployments

Installation and upgrade mechanics -- prerequisites, the Web Installer Wizard, manual setup, and
every documented upgrade path -- live in `docs/DEPLOYMENT_GUIDE.md`. This guide doesn't restate
those steps. One discipline specific to running a fleet: **refresh your local installer folder
before upgrading each client**, not just the client's running containers -- the upgrade scripts
themselves change between releases, so an installer folder cached from an earlier client's upgrade
can skip steps added since (for example, the automatic repair of data-volume ownership and the
appending of newly introduced `.env` settings). Download and extract the release folder of the version you are
installing from `https://downloads.erezagent.com/releases/<version>/` before running
`upgrade.sh`/`upgrade.ps1` against the next client on your list. On a Windows client that runs ErezAgent in WSL 2, run
`.\installer\upgrade.ps1 <version>` in PowerShell as administrator from the freshly extracted release folder: the
files you extracted are the ones installed in the client's distribution.

**Installing a client (v4.113.0).** Every installer (`install.sh`, `install.ps1`, `setup.py` and the web installer) now keeps an existing `.env` and asks the questions again with the client's own values as the answers (Enter keeps a value; generated secrets are never asked or replaced), or starts over with a new file and saves the old one as `.env.backup-<date and time>`. A second ErezAgent installation on the same Docker engine is noticed before anything changes, so give each client its own machine or its own Docker project. If an upgrade fails and the previous version cannot start, the way back is the recovery point taken before it: store it outside the installation, run `docker compose down -v` in the client's folder, unpack the release into a new empty folder and run `bash install.sh --recover` (Windows: `.\install.ps1 -Recover`). On a Windows client (Windows 10 22H2, Windows 11, Windows Server 2022 or 2025, x64 with virtualization turned on) the installer sets everything up itself: it turns on WSL 2, creates ErezAgent's own Linux distribution with Docker Engine and sets ErezAgent to start with Windows; Docker Desktop is not needed. The macOS installer is one file for each processor (`-macos-apple-silicon` and `-macos-intel`).

**Installing a Windows client (v4.119.0).** A new Windows installation runs in WSL 2 (see above); give the installer the client's data folder with `-DataLocation` or the web installer's **Data folder** field when the system drive is small (at least 60 GB free on that drive). To install for a client from settings you prepared, give the installer a `.env` (`install.ps1 -EnvFile <path>`, the web installer's **Settings file to start from**, or on Linux a `.env` copied into the install folder first): every value you set is kept, the rest is filled in with new passwords and keys, and the original file is never changed. A client that already runs ErezAgent on Docker Desktop keeps working there and is upgraded from its own folder as before. To move such a client to WSL 2, take a recovery point if its data may be needed, keep its `.env`, run `docker compose down` in its folder and install this release with that `.env`; the new installation starts with empty data unless you restore the recovery point, the owner account and an installed license are set up again, and a new trial period starts. Until you remove the old data volumes, `docker compose up -d` in the old folder brings the old installation back. Updating WSL briefly stops whatever runs in WSL on that computer, such as the client's Docker Desktop containers: an unattended install refuses to do it and asks you to run `wsl --update --web-download` at a time agreed with the client.

**Upgrading a client to v5.3.0 (the phone app for running the business).** Version 5.3.0 installs over v4.119.0 or newer. Three database updates run by themselves and add no business rows; there is no new setting and nothing to configure. Tell the client's people to download the phone app again from **Settings > Mobile App**: it is about 70 MB smaller, plays the getting-started videos from the client's own installation, and brings an executive Today, the Action Center, website requests and demo bookings, Workforce and missions, Money, Report this answer, light and dark appearance, connection by a scanned code, widgets and a Quick Settings tile. For a client with a partner phone app, build the app with 5.3.0 and upload it after the upgrade. After the upgrade System Health shows 5.3.0 and migration head 737.

**Upgrading a client to v5.2.0 (a 30-day free trial, license entry from the first screen).** Version 5.2.0 installs over v4.119.0 or newer. Two database updates run by themselves; nothing needs to be edited, and `EREZAGENT_INSTALL_DATE` is no longer used (it can stay in `.env`). A client whose free trial already ended before the upgrade opens in limited mode: data stays readable and exportable, and full use returns when a license is entered. After the upgrade System Health shows 5.2.0 and migration head 734.

**Upgrading a client to v5.1.0 (skills for every department, reference figures).** Version 5.1.0 installs over v4.119.0 or newer. Six database updates run by themselves; the upgrade adds one optional setting, `COMPANY_MARKET`, empty. The installation fetches the signed reference figures from `downloads.erezagent.com` once a day. After the upgrade System Health shows 5.1.0 and migration head 732.

**Upgrading a client to v5.0.4.** Version 5.0.4 installs over v4.119.0 or newer. It adds two database updates and one setting that the upgrade scripts add on their own. If the client's License Agreement has not been accepted yet, the client's instance administrator accepts it once after the upgrade; until then their changes are paused. For an unattended upgrade, record the acceptance with the installer options as before. Upgrading from 5.0.3 is recommended.

**Upgrading a client to v5.0.3.** Version 5.0.3 installs over v4.119.0 or newer, with no database update and no new setting. Nothing changes in how the product works, so a client already on 5.0.2 can wait for the next release.

**Upgrading a client to v5.0.2 (accepting the License Agreement).** Version 5.0.2 installs over v4.119.0 or newer. Two database updates run by themselves and a rollback undoes them; no setting needs to change. After the upgrade the client's system administrator is asked once, in the web app or the phone app, to accept the License Agreement. When you install or recover a client without a person at the screen, add `--accept-eula --accepted-by "<client or your company>"` (Linux) or `-AcceptEula -AcceptedBy "<client or your company>"` (Windows): you accept on the client's behalf, as the Provider plan of the commercial terms describes, so agree this with the client first. An unattended run without these options stops before changing anything and ends with code 2. The **License Agreement** section of each client's **Settings** shows who accepted, when and how.

**Upgrading a client to v5.0.1.** Version 5.0.1 installs over v4.119.0 or newer, with no database update and no new setting. A Windows client with 8 GB of memory now installs with a warning instead of stopping at the memory check.

**Upgrading a client to v5.0.0 (Google Search Console, conditions that close by themselves).** Version 5.0.0 installs over v4.119.0 or newer; a client on an older version is refused before anything changes, so upgrade it to the latest 4.121 release first. Two database updates run by themselves, add no business rows and need no new setting. A client that wants Google Search Console turns on the Google Search Console API (and the Google Analytics Admin API) in the Google Cloud project of its Google sign-in app and adds the read-only Search Console scope to the consent screen; with your own shared Google app do this once. If the client's support mailbox was connected before v4.121.0, its owner finds earlier cases from automated mail under **Automated mail to review** in the AI Service Desk. On Kubernetes the chart version now equals the application version. After the upgrade System Health shows 5.0.0 and migration head 722.

**Upgrading a client to v4.120.1 (each person's own connections; Outlook, OneDrive and IMAP).** Upgrade as usual; one database update runs by itself and there is no new setting. Every owner, operator and observer account of the client can then connect its own mailbox, calendar and files under **Connectors > Only me**; these belong to that person alone, and neither the client's owner nor you can see or use them. If the client uses a Microsoft app, add the delegated Microsoft Graph permissions `Calendars.Read`, `Contacts.Read` and `Files.Read` to it and, for personal Outlook.com accounts, allow personal Microsoft accounts; with your own shared app registration do this once for all clients that use it. A client whose network restricts outbound traffic needs ports 993, 465 and 587 open from the api and worker containers only if its people connect a mailbox by IMAP. A mail server on the client's internal network cannot be connected this way. The Admin Guide, "A person's own mailbox, calendar and files", has the steps.

**Upgrading a client to v4.120.0 (online licenses, white label, signed release information).** Let the upgrade take its recovery point for that client. A client on v4.119.x or earlier needs the archive address once, because its scripts download from a place customers cannot reach: `EREZAGENT_DEPLOY_ARCHIVE_URL=https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip bash installer/upgrade.sh 4.120.0`, or on Windows `$env:EREZAGENT_DEPLOY_ARCHIVE_URL = "https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip"; .\installer\upgrade.ps1 4.120.0` (PowerShell as administrator). The signature check needs OpenSSL 3. All ten database steps can be rolled back and add no business rows. The scripts add `LICENSE_SYNC=on`, an empty `LICENSE_ACTIVATION_CODE` and an empty `LICENSE_TEST_NOW` to the client's `.env`. Allow the client's api and worker containers outbound HTTPS to `license.erezagent.com`, and the computer you upgrade from to reach `downloads.erezagent.com` (see "Outbound addresses" in `docs/DEPLOYMENT_GUIDE.md`); a client site with no internet keeps `LICENSE_SYNC=off` and its license file. The client's license file keeps working; to move the client to an online license, give its owner an activation code to enter under **Settings > License and installation**. Keep a client's `brand.env` in its release folder so the installers keep showing your name. After the upgrade System Health shows 4.120.0 and migration head 706. The client keeps the Claude models it uses until its administrator approves the proposal **Use the current models of each tier** in Self-Improvement, which moves it to Claude Sonnet 5.6 and Claude Opus 5.6 after a short check on the client's own Anthropic account.

**Upgrading a client to v4.119.0 (the Windows installer on WSL 2).** Run `upgrade.sh`/`upgrade.ps1` as usual. There is no database change, no new `.env` setting and no new service. The `api` and `worker` services can now reach a local AI server on the client's computer at its default address; on Linux it must listen on an address the containers reach, not only `127.0.0.1`, and the upgrade says so when it does not.

**Upgrading a client to v4.118.0 (getting-started videos, new e-mails from chat, clearer business figures).** Run `upgrade.sh`/`upgrade.ps1` as usual and keep the recovery point for that client: one database change is one-way (it clears the Getting Started "first action" milestone where it came from the Readiness Check's own test run), so the way back to v4.117.1 is that recovery point, not a schema rollback. The other changes can be rolled back and insert no sample or business rows. Nothing needs configuring in `.env`, and there are no new services or ports. Tell the client's owner that the six built-in agents chat and voice requests are routed to are switched on (unless the owner had switched one off), that every built-in agent's daily token budget that still had its default is four times as large (a budget the owner set is kept), and that a column holding a person's name is now replaced by a code by default: on a data source connected before, the owner reads its structure again to apply it. The frontend image is about 140 MB larger because it carries the getting-started videos, in the web app and inside the phone app. After the upgrade System Health shows 4.118.0 and migration head 695.

**Upgrading a client to v4.117.0 (business data and dashboards).** Run `upgrade.sh`/`upgrade.ps1` as usual and keep the recovery point; every database change can be rolled back and inserts no sample or business rows. The scripts start the new `data-gateway` container and add its two settings to the client's `.env` (the token is generated; nothing to enter). A client's existing subscription keeps its plan version, which has no limit on data sources or scheduled reports until the client changes plan. On a Kubernetes client the gateway is off until `dataGateway.enabled` is set. Nobody's data is read until the client's owner adds and approves a source.

**Upgrading a client to v4.116.1 (the working day end to end).** Run `upgrade.sh`/`upgrade.ps1` as usual and keep the recovery point; the two database changes can be rolled back, change no table and insert no rows. Nothing needs configuring in `.env`. Each client installation keeps its models until its instance administrator approves the proposal **Run planning and the Board on the premium model** in Self-Improvement; it is offered once more with this release because it now includes the Board's own discussion, and it can be undone in one step. Tell the client's owners that a spoken yes to a meeting that was just read back now books it (the approval is still recorded), and that Board reviews and plans finish in the background. If a client sends e-mail, check that its address is not `localhost`: the Readiness Check now says so. After the upgrade System Health shows 4.116.1 and migration head 680.

**Upgrading a client to v4.116.0 (Arabic, current OpenAI models).** Run `upgrade.sh`/`upgrade.ps1` as usual and keep the recovery point; the three database changes can be rolled back and insert no rows. Nothing needs configuring in `.env`. A client's people can now choose Arabic for the web app and the phone app in their own Settings; nobody is switched by the upgrade. Each client installation keeps its OpenAI models until its instance administrator approves the proposal **Use the current models of each tier** in Self-Improvement (each new model is tried once on the client's own OpenAI account first, and the change can be undone in one step). After the upgrade System Health shows 4.116.0 and migration head 678.

**Upgrading a client to v4.115.1.** Run `upgrade.sh`/`upgrade.ps1` as usual and keep the recovery point; the one database change can be rolled back and changes only the CEO agent's starting budget on an installation without a workspace. A client's existing CEO agent budget stays as it is; its owner raises it under **Agents** if a goal stops at the budget (200,000 tokens a day is the new starting value). Nothing needs configuring in `.env`. A client without an e-mail provider now sees **E-mail is not set up** instead of e-mails shown as sent: set up its provider or connect an e-mail account. If you run your own reverse proxy in front of a client, it must still pass WebSocket upgrades for `/api/v1/voice/stream` for live voice conversation.

**Upgrading a client to v4.114.0 (the new phone app, two-step sign-in with backup codes).** Let the upgrade take its recovery point for that client and keep it: one database change is one-way (it clears the stored details of earlier memory searches and of Personal notes from the shared skill run history), so the way back to v4.113.1 is that recovery point. The scripts add `MOBILE_SESSION_MAX_DAYS=90` and `VOICE_DAILY_CHARS_PER_USER=0` to the client's `.env` and keep its values; nothing else needs configuring. Every client installation then offers the phone app of its own version under Settings, **Mobile App**; if you run your own reverse proxy in front of a client, pass `/app/erezagent.apk` and `/app/erezagent.json` to the frontend. What to tell the owner: the new phone app installs from that card; two-step sign-in now has backup codes and can be required for staff, operators, owners or everyone (Settings, **Two-step sign-in**), and with it a phone stays signed in for up to 90 days; calendar invitations to outside guests now wait for an approval.

**The update check on a shared instance (v4.114.0).** On an installation that serves several client workspaces (Option B), only the installation's administrator can start an update check by hand in Settings, **System Updates** (at most six times an hour); the automatic check every 6 hours is unchanged. The other workspaces see whether an update exists and the version numbers, without the release notes or the upgrade commands, so the upgrade stays your decision as the operator of the instance. A script of yours that calls `POST /api/system/update/check` must sign in as that administrator; `GET /api/system/update` returns `can_check` to tell a page whether the button is offered.

**Upgrading a client to v4.107.1 (shekel prices and Israeli VAT at checkout).** A small upgrade: the scripts add one database step (640) by themselves, with no new setting in `.env` and nothing to configure. Existing subscriptions, prices and invoices do not change, and every existing subscription stays a dollar subscription. What to tell the owner: plan prices stay listed in US dollars; when they buy a plan, move to a larger plan or buy an add-on, Plan & Billing asks for their country, and a buyer in Israel sees and pays the price in shekels with Israeli VAT as its own line, with the total, the exchange rate and its date shown before paying. On an installation that sells plans, the VAT rate is 18% until its platform owner changes it under Licensing > Plans; before the first shekel sale, check with the payment provider that the account can accept shekels and make one small test purchase. Going back to v4.107.0 removes the new fields and the VAT setting, so do it only before a shekel purchase was made.

**Upgrading a client to v4.107.0 (the personal assistant release).** The upgrade scripts do the work; this is the checklist around them.

*Before*

1. Refresh the installer folder for that client and check Update Planner, as for every upgrade.
2. The upgrade takes a safety recovery point first and stops if it cannot. This upgrade changes stored data in a way that an older version cannot read back, so going back means restoring that recovery point, not installing the older version over it. Confirm the client's recovery point shows as verified.
3. If the client's AI-analysis mode is **Local models only**, make sure a local model is registered under AI Resources first. From this version every AI feature follows that mode, and without a local model the features say a private resource is unavailable instead of using a cloud model.
4. Plan a quiet moment. The API and worker are stopped while the database is updated; on an installation with a long chat history this can take a few minutes.

*What the scripts add*

- New settings are appended to `.env` with safe defaults: `BROWSER_ACTION_ENABLED=false`, `BROWSER_ACTION_MAX_STEPS=20`, `PLAYWRIGHT_MCP_TOKEN` (a random value is generated when blank), `PROMETHEUS_URL`, and the optional `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` (blank is correct). Nothing you set is changed.
- The compose file puts the API and the worker on a second, internal network used only for the optional built-in browser, so both containers are recreated once.

*After, with each client's owner*

1. **Telegram.** Telegram is now linked per owner. Each owner opens Settings, Assistant, **Connect Telegram** and follows the steps. A chat that was set for the installation keeps working only for the single owner of a single-workspace installation, and only until an owner links a chat or stops it. There is nothing to register by hand with Telegram any more (see the Deployment Guide).
2. **Automatic support replies.** Ventures that had a connected support mailbox keep sending AI replies by themselves. A venture that used only the customer portal now holds AI replies for approval until the owner ticks **Send AI support replies (e-mail and portal) without my approval** in Ventures, Customer pages.
3. **Calendar invitations.** Bookings and moves now make Google e-mail the attendees. For a meeting type that should stay quiet, choose **Send no e-mails** on the Appointments Types tab.
4. **Schedules.** Workflow schedules saved before the upgrade show "Schedule not yet confirmed" and do not run until an owner switches them on in Executive Office, Routines. Each run asks for approval by default.
5. **MCP servers.** Ask the owner to open each server's **Tool policy** under AI Resources and confirm which tools that change things stay allowed. Outside clients that call in through the MCP Gateway now receive "pending approval" for any tool that changes something.
6. **Privacy review.** Each owner opens Memory & Vault, **Privacy review**, and chooses for memories saved for the whole workspace by earlier versions: keep shared, or make private.
7. **Morning messages.** The two automatic morning messages are replaced by one morning message per person, at the time they choose in Settings, Assistant. The briefing is still written and shown in the app.
8. **Your own Google sign-in app.** If the client uses its own Google OAuth client, add the read-only mail, send mail, read-only calendar and read-only Drive permissions to its consent screen so people can connect their own mailbox, calendar and Drive (owners in v4.107.0; every owner, operator and observer account since v4.120.1). No new setting is needed; the existing Google client settings are reused.
9. **Phone app.** Clients who use the phone app install the new build to get the Chat tab, voice and sign-in with an authenticator code.

*On a shared instance (Option B)*

- Every workspace sees the built-in skills; a workspace that had edited a skill with a built-in name keeps its copy and is told so.
- The built-in browser server serves one workspace only and is refused on an installation that hosts several. Browser tasks stay per owner and are counted per workspace.
- If any workspace is set to Local models only, AI calls that name no workspace are refused or kept local for the whole installation. Register a local model before upgrading.
- Plan limits apply per workspace. A workspace with no active plan cannot switch on a routine, start a browser task or register an MCP server until its plan is restored.

**Upgrading a client to v4.89.0:** nothing manual. The database is updated on start, and a blank `LICENSE_PUBLIC_KEY` is filled with the vendor key. Tell each client's owner that billing changes are owner only (operators read, observers have no billing access), that a license pasted in Settings -> Platform License takes effect immediately, and that the API may take about two minutes to become healthy after the upgrade. A rollback now also reverts the database schema (after confirmation and a backup), so keep the pre-upgrade checkpoint. If you rotate your license signing key, do it only after every client has upgraded to v4.89.0 or later, because older installs verify only licenses signed directly by the original key.

**Upgrading a client to v4.88.0:** nothing manual. The database is updated on start and four optional `TWIN_*` settings
are appended to the client's `.env` with defaults. After the upgrade, tell each client's owner that AI analysis of documents
is off until they grant consent (features they start themselves on their own documents keep working, with identifiers always masked first), that the core agents now keep per-tenant settings, and that a workflow marked as
requiring approval now waits for that approval (only an owner can change that setting). For a client that must keep all processing on its own hardware, set up
Ollama for them and run `ollama pull qwen2.5vl` for scanned pages and images (see `ADMIN_GUIDE.md` section 23).

Each client's daily data-retention job (04:00 UTC) only deletes aged data after a backup completed
within the last 48 hours (`RETENTION_REQUIRE_BACKUP_WITHIN_HOURS`); if you back clients up outside
ErezAgent, mark backups as managed externally in that client's Backup Center. See
`docs/DEPLOYMENT_GUIDE.md`.

Before running an upgrade against a client, check **Update Planner** (Platform Management) for that
deployment -- it tells you the downtime estimate, backup readiness, migration requirement, and risk
level before you commit to the window.

### AI capability governance per client

New AI tools and integrations (MCP servers, external APIs, CLI utilities) don't appear live in a
client's system on their own -- each one moves through a governed lifecycle (discovery ->
evaluation -> recommendation -> **approval** -> acquisition -> validation -> continuous review)
and only becomes active once you've explicitly approved it. The system can also propose a new
capability on its own when a client's department consistently misses a KPI target, with a 90-day
check afterward on whether the acquisition actually moved the metric. Review and approve from **AI
Resources** (Platform group) on that client's instance.

**Capability gaps and outside help per client (since v4.99.0).** Each client workspace sees its own capability gaps, with the real ways to close each one ranked by rules (an existing skill, agent or connector, a generated one, a person on the team, AI with review, and an outside specialist). Outside sourcing (Capability Engine > External work) is a per-workspace setting that is **off by default** and that only the client's owner can switch on in Settings > External sourcing; caps, the Decision Lab threshold and the two outside-spending business policies are set per workspace, and the spend ledger, briefs, deliveries and provider history never cross workspaces. A brief is checked for names known to that client's workspace, contact details, secrets and internal addresses before the owner can approve it; the owner approves the exact text, the engagement and each payment on the web app only. You contact the seller yourself, and the client (not ErezAgent or you) is responsible for the contract with that provider. Venture-staff and provider-staff sessions cannot reach these routes.

---

## 10. Billing & License Management per Client

ErezAgent has two independent licensing layers -- keep them mentally separate; both are covered in
full in `ADMIN_GUIDE.md` section 11.

- **Your own platform license** governs what your own ErezAgent instance (or each client instance,
  under Option A) can do. Since v4.120.0 a license can arrive online: each installation is connected once with an
  activation code from the customer portal (`https://license.erezagent.com`) and checks its license about once a day,
  so a renewal or a change of plan reaches it by itself. A client site without internet keeps a license file
  (`LICENSE_SYNC=off`). An installation that cannot reach the license server keeps working for 30 days, shows
  notices for 30 more days and then runs in a limited mode in which its data can still be read, exported and backed
  up. White label and the partner phone app are add-ons of the license (section 4).
  Since 5.2.0 a client installation's first screen offers **Start free trial** or **I have a license**: with the
  second, the client's system administrator signs in and enters the activation code or the license file right there.
  An interactive installation also asks for the code (optional, hidden; Enter skips it). When a client's free trial
  ends, its data is kept and can still be read and exported, and full use returns as soon as a license is entered.
- **Licensing Department** (Revenue & CRM group) is the platform-owner tool for distributing
  ErezAgent to your own customers: issue and track customer licenses, monitor activations, and
  review license events. **Platform Licenses** (its owner-only tab) is where you issue unlimited or
  special licenses to trusted partners -- deliberately restricted to the owner role given the
  financial and legal weight of that action.
- **Buying ErezAgent licenses for your clients as a partner (since v5.0.0).** When the vendor approves you as a
  distribution partner, your company gets a **Partner area** in the customer portal: your price list with the list
  price, your price and the indicative margin, buying several licenses at once with the exact total shown before you
  confirm, assigning each license to a client's e-mail address, activation codes, invoices with the bank-transfer
  details, payments, statements and reports. Your administrator invites your own colleagues with one of three roles
  (administrator, purchasing, billing viewer); an organization can send up to 10 team invitations and 50 license
  assignments a day. Assigning a license sends your client an invitation: the client signs in with that address and
  accepts it, and only then is the license linked to their account. Until then you see **invitation pending**, whether or
  not the address already has an account. A prepaid order that has been paid in part cannot be canceled; the vendor
  either fulfills it or refunds the payment. Your client then sees the license under **Provided by** with your company's
  name, its installations and the activation code, never your prices. Renewals of
  those licenses go through you; the client's installation connects and checks its license exactly as any other.
- **Your agreements (since v5.0.2).** The **Partner Agreement**, the standard agreement the vendor signs with you together
  with your Partner Schedule (prices, payment terms, any credit line), and a **Data Processing Agreement** template you can
  adapt and sign with each client whose installation you host and operate, are published on https://erezagent.com/docs/.
  On an installation where you use **Fleet**, its owner also finds the data processing agreement template and this guide
  on the Docs page. The vendor is not
  a party to that agreement and receives no personal data from a client's installation. Have your own counsel review both
  before you sign.

### Provider Console -- managing downstream managed installs (since v4.51.0)

If you're running an Option A fleet (a fully separate self-hosted install per
client -- own DB, own containers, no shared database and no RLS tenant
multiplexing between you and a downstream install, exactly as described in
section 2), **Provider Console** (a tab on the Licensing Department page,
alongside Platform Licenses) gives you one place to register, license, and
meter those downstream installs -- it does not change that deployment model;
it just adds real tracking and licensing on top of it. Since v4.120.0,
registering a managed install or recording its usage needs your own license
to include resale rights; reading the list and deactivating an install stay
open, and nothing you recorded before is removed.

- **Register a downstream install** with its fingerprint, company name, and
  admin email. Registration issues that install a real, Ed25519-signed
  license -- signed with **your own tenant's Layer 2 signing key**
  (`lic_signing_keys`), not the platform owner's Layer 0/1 key. These are
  deliberately separate trust domains: your signature proves "this is a
  legitimate licensee of *my* product," never "this is a legitimate ErezAgent
  install" (that is the platform owner's own Layer 0/1 signature). Generate/rotate your own signing key from the
  Signing Keys panel on the same tab before registering your first install --
  an install registered before a key exists gets an unsigned license.
- **Plan limits in the install's license (v4.107.0).** When you register a downstream install with a plan
  tier from your catalog, its signed license states all of that plan's limits: ventures, users, projects and the
  other plan limits as well as routines switched on, browser tasks a month, MCP servers and whether the Canva
  connector is included. Licenses issued before v4.107.0 had no plan limits; an install registered without a plan
  tier still gets none. You can also type custom values for
  routines, browser tasks and MCP servers, and choose Canva on or off, for that one install; a blank value keeps
  the plan tier's. Licenses you issued before keep unlimited use of these.
- **What the new limits mean for your clients (v4.107.0).** Routines switched on at once, browser tasks a
  month and MCP servers are limits like ventures or users; the Canva connector is a plan feature. At a limit
  nothing that runs is stopped and nothing is deleted: only a new routine, task or server waits, and the
  client's owner is told the limit, the current use and that their provider can issue a license with more. To
  give a client more, register an updated license with custom values (or a larger plan tier) and send it to
  them, the same way you delivered their first license. A license you issued before v4.107.0 keeps working
  unchanged and is unlimited for the new limits, with Canva included. A client that moves to another plan
  takes that plan's limits from then on. A client connected to your Fleet page reports when a workspace is at
  a plan limit (a count only); your own installation must run v4.107.0 or later to accept that report.
- **Financial administration (v4.110.0).** Reading financial documents from a mailbox, the private finance area, supplier requests and the Accounting & CPA Readiness tab are one plan feature. It is included in every plan and in every license you issued before, so nothing changes for a client. To leave it out, clear **Financial administration** in the plan editor, or choose Off for one managed install in its form (plan, On or Off; a blank value keeps the plan's). A client without it sees one calm sentence, and nothing already stored is deleted.

- **Record usage reports** (customers, ventures, active users; owner only) and
  **deactivate** a managed install (status flip plus license revocation, audited --
  history is never deleted) from the same tab's install list. Each install shows
  its usage report history and when it last reported. Usage reports are recorded by you or
  imported from a file the customer sends. An installation that has been connected to your
  instance through the Provider Fleet page (below) reports its operational status automatically instead; that
  report carries no usage figures used for billing.
- As of v4.77.0, registering your first downstream install marks **your own**
  subscription (the one billed on your `is_provider_plan=true` plan version)
  `commerce_mode='msp'` for real reporting visibility -- this is a labeling
  change only, never a payout mechanism: a downstream install is a physically
  separate self-hosted deployment with no per-transaction commission
  relationship to compute, so nothing about how it bills you changes.
- **Purchase Webhook panel** -- configure the secret your own marketing site
  uses to trigger real license issuance for your products via
  `POST /api/licensing-dept/purchase-webhook`, HMAC-signed. This is the same
  per-tenant Layer 2 purchase-webhook mechanism of the Licensing Department,
  surfaced here alongside Provider Console since
  most MSPs configuring downstream installs also wire this up at the same
  time.

**Volume-tier billing.** If you've negotiated per-tier pricing for your
downstream fleet, it's stored on your own `commercial_contract_overrides.
volume_tiers` (an Enterprise/Provider negotiated term, not part of the shared
plan catalog -- see `DEVELOPER_GUIDE.md`'s Commercial Licensing & Billing
section for the catalog-vs-contract-override distinction). The Provider Console's
**Volume tier charge** panel shows the tier that applies to your active managed
installs and the resulting amount; it is a preview, not an invoice. The same
figure is available with:

```bash
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" \
  http://localhost:8000/api/licensing-dept/provider/volume-tier-charge
```

### What your customer sees (v4.94.0)

A customer owner connects an enrolled installation in **Settings > Provider / Managed Service**: they paste the
enrollment string you give them, check your address, tick the consent box beside the lists of what is and is not shared,
and connect. They can see the exact last report, pause, resume or disconnect at any time, and answer your notices
(I will update myself, Remind me later, Request assistance, Request Professional Services). If a later release widens the
list of shared items, reporting pauses until they confirm again. Tell customers this before they connect; nothing is sent
before they do.

### Provider Fleet page -- status of the installations you enrolled (since v4.94.0)

On a platform-owner instance, **Fleet** shows the operational state of the installations you enrolled:
version, component health, security summary, AI and voice provider status, readiness, and the license and
subscription state each installation reports. The commercial block beside it comes from your own records
and is labeled as such. Nothing is installed or changed remotely; the customer keeps full control of the
server and performs every update.

- **Enroll an installation.** Create it for a platform customer; Fleet shows a one-time enrollment string
  that expires after 7 days and works once. The customer's owner pastes it in Settings -> Provider /
  Managed Service and ticks the consent box next to the list of what is shared. Nothing is sent before that
  click, and the customer can pause or disconnect at any time.
- **Watch and filter.** Nine filters show what needs attention: offline, unhealthy, update available,
  unsupported version, security attention, AI provider issue, license expiring, subscription attention and
  support required. An installation is offline after three missed reports (at least 30 minutes).
  Since v5.0.0 "unsupported version" counts releases behind across a major version, so a client on the
  latest 4.121 release is one release behind 5.0.0, not unsupported.
- **Notices.** Send a plain-text notice (update, security update, information or service offer) to one or
  many installations. The customer answers with "I will update", "remind me later", "request assistance" or
  "request professional services"; the last two open a support case for you.
- **Packages and cases.** Service packages are labels you create (the page offers the standard four:
  License Only, Standard Support, Managed ErezAgent, Professional Services / Custom). A package never
  grants remote access. Cases use the normal support case tools.
- **Service report.** A report for a period states only stored facts, marked "reported by the
  installation", in English, Hebrew or Arabic. It makes no uptime or service-level claim. Sending it by
  e-mail needs your approval.
- **Open a case, add recipients.** From an installation you can open a case (with a professional
  services flag) and see who it waits on; from a notice you can add more installations to it.

#### Provider staff roles -- who can do what (since v4.94.0)

You can give your team their own sign-in to the Fleet page without giving them your owner account.
Invite each person from **Fleet -> Provider staff**, choose a role and the customers they may see. A
person sees only the customers you assign; with none assigned they see nothing. You can change a role or
the customers at any time, and deactivate a person, which ends their sessions at once.

**Language (v4.109.0, Arabic since v4.116.0).** The Fleet page and the rest of the provider staff area are available in English, Hebrew and Arabic (Hebrew and Arabic are laid out right to left). Each person chooses for themselves with the small language menu in the page header, and the choice is saved with their own account. A staff member who has not chosen starts in the language of your workspace. The language of the notices, packages and reports you send to customers is not changed by it.

| Role | Can see | Can do |
|---|---|---|
| NOC / Operations | the fleet and its report history | send update and information notices |
| Support engineer | the fleet, contacts, cases, reports | open cases, send update and information notices, generate reports |
| Security operator | the fleet and its report history | send security notices |
| Billing operator | the fleet, contacts, commercial records, packages, reports | assign packages, propose a report e-mail (you approve it) |
| Auditor | everything above | nothing; read-only |

Only you can enroll or revoke an installation, edit installation details, manage packages, link an
existing case, send a service offer or manage staff.

### Billing your own customers and clients (since v4.89.0)

- **Billing method per venture.** Each venture (or the whole workspace) bills by **metering**
  (no payment gateway; you record payments yourself) or through a gateway you connect in
  Platform Management -> Billing Setup (Stripe, PayPal or Rapyd for plans; Pelecard only for
  Revenue Center deal payments). Changing the method is an owner approval. In Venture Commerce a
  metering venture creates subscriptions without a checkout, closes each billing period and
  creates the recurring draft; you renew manually. Rapyd and Pelecard are not available there.
- **Plan purchases in shekels (since v4.107.1).** Plan and add-on prices in the catalog stay in
  US dollars. At a plan checkout the buyer states their country: Israel is shown and charged in
  shekels with Israeli VAT as its own line, any other country in US dollars. The country is the
  buyer's own statement (it is not compared with the card), so Israeli VAT applies to buyers who
  state Israel. A subscription keeps the currency of its first payment, billing history shows the
  currency charged, and a refund is made in the currency paid. Stripe, PayPal and Rapyd take
  shekel payments for plans; Pelecard is still not offered for buying plans. If the daily exchange
  rate cannot be refreshed, shekel prices pause and the platform owner sees an item in Attention
  and can enter today's rate under Licensing > Plans. Venture Commerce is unchanged.
- **Usage statements and invoice drafts.** From the usage ledger, generate a period statement
  per client or venture, finalize it, draft the invoice, record the payment (or import a bank
  CSV), and send the PDF or DOCX by governed email. Prices come only from the unit prices you
  set. These are usage statements and invoice drafts, not tax invoices: issue the legally valid
  invoice from your accounting system. Signed webhooks, scoped tokens and exports under Revenue
  Center -> Billing -> Integrations feed that system (`ADMIN_GUIDE.md` section 11).
- **Customer records for downstream licensing.** On your platform-owner installation, Platform
  Licenses -> Customers holds contracts, invoice drafts, payments, renewals and license updates
  for the customers you license directly. Self-hosted installs report usage as a file: the
  customer exports it from Revenue Center -> Billing -> Usage (aggregate figures only, no names,
  attested by the customer, never sent automatically) and you import it. A figure that differs
  from an earlier import for the same month is held for review.
- **Chargeback** below remains the way to attribute AI spend to a client's departments.

### Department / cost-center chargeback

Attribute AI spend to a client's individual departments, and generate chargeback reports for
billing: create a department with a name, cost-center code, and monthly budget from **Custom
Departments** (Governance group), assign agents to it, and pull a chargeback view -- gross spend,
savings attributed, net cost, and each department's share of total spend -- from **AI Spend
Intelligence** (Cost & Finance group), filterable by period. The net-cost figure (gross minus AI
savings) is the billable amount per department for a cost-plus arrangement.

### QBR and renewal reporting

From **MSP Operations** (see section 11), QBR briefings, SLA reports, and renewal outreach are
written by a real AI pass over each client's actual account data, not a fixed template -- including
a **Draft Renewal Outreach** action that produces a ready-to-send message for an at-risk client
renewal.

---

## 11. Monitoring Your Fleet

### MSP Operations dashboard

**MSP Operations** (`/msp`, Cloud Ops group) is your cross-client portfolio view (operators can record client health entries; observers are read-only):

- Client portfolio grid with health score, SLA compliance % (as entered), open/critical ticket counts, ARR, and
  renewal risk per client.
- Active tickets, escalations, and SLAs.
- Agent activity log per client context.
- QBR briefings, SLA reports, and AI-drafted renewal outreach (section 10).

### Support Analytics

**Support Analytics** (Governance group) is venture-filterable case volume and SLA performance --
your whole book of clients, or one client drilled into.

### Cloud costs

**FinOps** (`/finops`, Cost & Finance group) covers cloud spend by client, by service, and by
region, with anomaly detection and budget enforcement gates. Budget alerts, the waste report, the
forecast and the CFO report are built from the recorded costs, and the CFO report shows each
provider's change from the prior month.

**Security Assurance** (Research & Signals group) surfaces CVE feeds, scanner results, and policy
violations per client environment -- see section 7 for the per-client Security Passport.

### Cross-fleet observability

Prometheus (`/metrics`), Grafana dashboards, and structured JSON log shipping work the same way for
a shared multi-client instance as for a single-tenant one -- see `ADMIN_GUIDE.md` section 17
for the metric names, dashboards, and alert rules. Point your existing SIEM or Grafana at the same
endpoints regardless of how many client tenants the instance serves.

### Executive Board per client

Use the **Objective Center** to track strategic objectives per client engagement -- create an
`operational_automation` or `internal_business_tool` objective for the engagement, run a **Board
Deliberation** before committing to a new client initiative, and use the **Board Room** tab's
deliberation history as source material for QBR presentations. Each client's Executive Board reads
only their own tenant's **Company Foundation** (Constitution + Active Mission) -- see
`ADMIN_GUIDE.md` section 3 for how to set this up per client, whether you're filling it in on
their behalf during install (Option A) or they're setting it themselves after logging into their
own tenant (Option B).

---

*(c) 2026 Erez Rozenbaum. All Rights Reserved.*
