# ErezAgent -- Admin Guide

**Current version: v5.3.0**

This guide covers everything a platform owner or administrator needs to configure, operate, and
govern ErezAgent. It's organized by administrative domain, not by release -- every feature is
described as it works today, with a small `(since vX.Y.Z)` tag where the version matters. For
installing or upgrading ErezAgent itself, see `docs/DEPLOYMENT_GUIDE.md` -- this guide assumes a
running deployment and focuses on what you configure and govern inside it.

---

## How this guide is organized

1. [Access Management](#1-access-management)
2. [Tenant & Venture Setup](#2-tenant--venture-setup)
3. [Company Foundation & Constitution](#3-company-foundation--constitution)
4. [Persona & Workforce Identity Administration](#4-persona--workforce-identity-administration)
5. [Agent Policies & Autonomy](#5-agent-policies--autonomy)
6. [Departments & Cost Centers](#6-departments--cost-centers)
7. [Connectors & Integrations](#7-connectors--integrations)
8. [Backups & Disaster Recovery](#8-backups--disaster-recovery)
9. [Security Policy](#9-security-policy)
10. [Data Retention & GDPR](#10-data-retention--gdpr)
11. [Licensing](#11-licensing)
12. [System Health & Diagnostics](#12-system-health--diagnostics)
13. [Human/AI Workforce Unification Administration](#13-humanai-workforce-unification-administration)
14. [Installation & Upgrade](#14-installation--upgrade)
15. [Environment Variables Reference](#15-environment-variables-reference)
16. [Background Jobs & Automation](#16-background-jobs--automation)
17. [Observability & Monitoring](#17-observability--monitoring)
18. [API & Automation Access](#18-api--automation-access)
19. [Troubleshooting](#19-troubleshooting)
20. [Business Operations Runtime Administration](#20-business-operations-runtime-administration)
21. [Business Pulse & Operating Doctrine Administration](#21-business-pulse--operating-doctrine-administration)
22. [Operational App Runtime Administration](#22-operational-app-runtime-administration)
23. [Business Twin (Build My Business) Administration](#23-business-twin-build-my-business-administration)
24. [Provider / Managed Service Administration](#24-provider--managed-service-administration)
25. [Capability Fulfillment and Outside Work Administration](#25-capability-fulfillment-and-outside-work-administration)
26. [Professional Practice and Expert Review Administration](#26-professional-practice-and-expert-review-administration)
27. [Personal Assistant Administration](#27-personal-assistant-administration)
28. [Model Selection Administration](#28-model-selection-administration)
29. [Business Data and Insights Administration](#29-business-data-and-insights-administration)

**Navigation note:** the sidebar opens in Core view (13 screens) for new accounts; use the All screens toggle for the full
list. The sidebar is organized into 13 groups (Getting Started, Executive, Command,
Strategy & Governance, Research & Signals, Knowledge & Learning, Decisions & History, Cost &
Finance, Revenue & CRM, Cloud Ops, Governance, Workspace, Platform). Where this guide names a
screen, that's the current name and group -- see `docs/UI_GUIDE.md` for the full screen-by-screen
reference if you want to confirm a location.

---

## 1. Access Management

### Roles

Every user has exactly one role:

| Role | Can do |
|---|---|
| **Owner** | Everything -- including approving high-risk actions, issuing platform licenses, managing signing credentials, and every action below that says "owner-only." There is normally exactly one owner per deployment. |
| **Operator** | Day-to-day work -- create and edit missions, tasks, notes, drafts, conversations and memories; manage customers, customer-success accounts, sales leads and growth campaigns/assets (but not delete a customer, an account or a lead; see below); soft-delete departments; cancel goals and AI plans; archive strategic lessons. Cannot approve actions, except a step assigned to a business approver role they hold, and cannot execute agents (owner-only). Cannot use owner-only controls (below); those appear disabled with an "Owner role required" note, and a failed action rolls back and shows the reason. |
| **Observer** | Read-only. Can view dashboards, reports, and history but cannot create, edit, or approve anything. |

**Owner-only (v4.87.0):** hard-deleting or cancelling, and deactivating/disabling/revoking/rotating, the following
require the Owner role: missions (delete and cancel), projects, contracts, revenue deals, sales companies, finance
subscriptions, FinOps budgets, resources, strategy plans and autonomous rules, security pentest targets, agent
policies, attribution chains, workflows, licensing API keys, venture custom domains (claim and delete), voice
profiles, delegation cancellation, connector-action cancellation, business-policy circuit-breaker reset,
capability-engine and configurable-connector deactivation, and secret/key and deploy-provider rotation. An account
without the owner role is refused these actions with a clear message.

**Also owner-only (v4.101.0 to v4.102.0):** waiving an open quality check on a project, setting the tax rate, adding or editing a Finance budget, recording a ledger entry or an invoice, accepting an AI-suggested category, setting an expert's credentials and jurisdictions, and deleting a contract. Operators import cost files, record FinOps costs, create and analyze contracts and add law sources.

**Also owner-only (v4.105.0):** recording a release made outside ErezAgent (Product page, **Record a delivery made outside the platform**) and setting the target of a baseline measurement. Reading the practice state is open to every role; planning a validation, recording or collecting a measurement, planning, adopting, concluding or withdrawing a hypothesis, and handing a performance problem on to a constraint analysis need an operator or the owner.

**Also owner-only (v4.104.0):** stating the outcome target of a product opportunity, changing the minimum number of identified reporters an opportunity needs before it can go to the Board (Product page), editing a department protocol, and approving or rejecting an entity match. Reading product data is open to every role; validating, archiving, reopening, unlinking a signal and entering outcome readings need an operator or the owner.

**Also owner-only (v4.103.0):** deleting a customer, a customer-success account or a sales lead (an operator marks a customer churned instead, which keeps its history), and setting the account-practice thresholds (reading them is open to every role).

**Also owner-only (v4.88.0):** changing anything in Build My Business (operators and observers can read it), granting or
revoking AI-analysis consent, creating or editing venture staff role definitions, changing an agent's status, budget,
model, enabled flag or prompt override for your organization, restoring an earlier workflow version, changing whether a workflow requires approval, and approving a
Business Twin build (the approval itself can only be given by an owner). Revoking a skill grant that
the shared core agents come with removes it for your organization only (it can be granted again), and also needs an owner.

**Agent budgets:** the Legal agent's documented budget (10,000 tokens/day, $8/month) is set on new installs only; on installs created earlier it shows as unset until an owner applies it through an approved improvement proposal (agent budgets never change automatically).

Manage users from **Users** (Platform group). Adding a team member creates their account with a
role you choose; you can change a user's role or deactivate their account at any time from the
same screen.

**Appearance (v4.108.0):** every person chooses **Light**, **Dark** or **System** for themselves, from the footer of the side menu
(provider staff and outside reviewers: the page header) or Settings > Appearance. The choice is stored with the person's own account, so
it follows them to every device and business; an owner cannot set it for someone else, and it is exported with the account and cleared if the
account is erased. Everyone starts on Dark. Customer pages (support, booking, documents, records) and the staff invitation page always keep
their dark look.

**Interface language (v4.109.0, Arabic since v4.116.0):** every page of the web application is available in English, Hebrew and Arabic (Hebrew
and Arabic are laid out right to left). Each person chooses for themselves under Settings > Appearance > **Interface language** (**Automatic**,
**English**, **עברית** or **العربية**), or with the small language menu in the footer of the side menu, which shows **EN**, **HE** or **AR**
(provider staff and outside reviewers: the page header). The choice is stored with the
person's own account and follows them to every device; an owner cannot set it for someone else, and it is exported with the account and cleared if
the account is erased. **Automatic** follows the workspace's business language (Localization), then the browser, then English; venture staff and
provider staff start in the workspace's language until they choose. Nobody is switched on upgrade. The interface language is not the language the
assistant answers in or the language of documents, e-mails and customer pages: those keep their own settings (Settings > Assistant and the
venture's language). Hebrew letters use the Heebo font and Arabic letters the Noto Sans Arabic font, both part of the application, so no setting and no internet
access is needed. Arabic uses Western digits (0-9) and day-month-year dates. Customer pages keep their own language choice and use the same
Arabic terms. The phone app has its own language choice (Settings > Languages > **Phone app language**), also with Arabic. The assistant's
replies, notices, e-mails and documents are available in all three languages. Arabic speech is offered per voice provider: OpenAI listens to
and speaks Arabic, ElevenLabs speaks it, and the local Voicebox understands it but Arabic speech is not offered with it; Settings says when
Arabic speech is not available, and a spoken answer or notice is then given as text. The installers and the web installer stay in English.

### Provider staff (v4.94.0)

On the platform owner's installation, the owner can invite provider staff from the Fleet page (NOC / Operations, Support engineer, Security operator, Billing operator, Auditor). They sign in through the normal login page, see only the Fleet page, and see only the customers the owner assigns. Their access is re-read on every request; ending it takes effect on the next one. A person cannot be both provider staff and venture staff.

### Venture Staff (v4.84.0)

A separate, lighter tier from the three roles above, scoped to one venture instead of your whole
account: from a venture's own **Staff** panel (Ventures page -> open a venture -> **Staff**),
invite an employee as a Staff Member or Staff Manager. They set their own password from an emailed
invite link and log in through the normal login page -- their account technically carries the
`observer` role underneath (so if you ever look them up in Users, that's expected), but their real
access is entirely governed by their venture membership, not that role: they can read and write
that one venture's business records, documents, support cases, appointments, and tasks, and have
no access at all to any other venture, even one you also own. Revoking access from the Staff panel
takes effect on their very next request, not after their session expires.

Staff seats are capped: a tenant-wide total (part of your subscription plan) plus an optional
per-venture limit if you want to divide seats unevenly across ventures -- set from the venture's
own settings.

**Where staff work (v4.85.0):** a staff session reaches only the five areas explicitly wired for
it -- Business Records, Document Collection, Support Cases (Incidents), Appointments, and Tasks --
plus My Work and the Operational Dashboard, automatically scoped to the venture(s) they're a member
of. Every other route in the system rejects a staff token by default, the same structural rule that
already rejects a password-reset or MFA-pending token as a session -- broadening staff reach to a
new area of the product is a deliberate future change to that specific router, never an accidental
side effect of this feature.

**Staff on the phone (v4.114.0):** venture staff can sign in to the phone app with the same server
address, username and password. The app opens their own tabs (My Work, Records, Calendar, More) and
shows only the pages and buttons their role allows on their own ventures; it has no chat, voice or
approvals for them. A task given to a staff member, or one of theirs that is overdue, reaches their
phone as a notification that names no task or customer, and their quiet hours apply. With two-step
sign-in (asked of staff under Settings -> Two-step sign-in -> **Who must use two-step sign-in**, or
turned on by the staff member themselves), a staff phone stays signed in for up to 90 days and is
checked against their memberships every time it is extended, so a revoked staff member is not kept
signed in. Without it, a staff phone session lasts 7 days. Nothing needs to be set up for this.

**Staff workspace (v4.86.0, refined v4.87.0):** after sign-in a staff member lands in a focused workspace
(My Work, Operational Dashboard, Business Records, Document Review, Incidents, Appointments) with its own sign-out.
Incidents and Appointments work with the staff member's own access: the customers and ventures they may choose
come from a staff-specific lookup, owner-only appointment setup controls are hidden, and staff can run AI outcome
extraction on appointments in their own ventures (rate-limited, audited, and a draft until someone confirms it).

**Staff role definitions (v4.88.0):** each venture can define named roles, managed from the venture's **Staff** panel
(**Roles** tab, owner-only to create, edit or archive). A role lists, per record type, whether holders can view, create
and edit records, which stages they may move a record to, and whether they see all records or only those assigned to
them, plus the pages and actions they may use and, through the record type's field settings, which fields they can see.
Editing a role saves a new version and takes effect on the member's next request. Assign a role when inviting someone or
from the member's row on the **Team** tab. Staff with no role keep the original full staff access, so existing accounts
are unchanged. Archiving a role leaves its members with no access until you assign them another role. Role changes are
written to the Audit Log.

**Dashboards for staff (v4.117.0):** a staff role can be given the page **Dashboards** (open the role under **Roles**, tick the page) and,
separately, the action **Download a dashboard**. A staff member then sees, read only, the dashboards of their own venture that you shared
with their staff role (section 29), and can download one only when the role has the action and the dashboard was shared for export.
A staff member never sees a dashboard of another venture, and the figures they see are treated like everyone else's: a protected column
stays hidden or masked.

**Read-only Observer (v4.86.0):** the Observer role is read-only everywhere. Any attempt to create, change, or
delete returns a clear "Observer role is read-only" message; chat, voice, and previews remain available. Uploads
are limited to 25 MB for customer documents and record files, 50 MB for knowledge documents, 10 MB for avatars, and 5 MB for CSV imports.

### Expert reviewer logins (v4.100.0)

An outside expert you register with sign-in access gets a **reviewer login**: a separate identity that is not a user, a venture-staff member or a provider-staff member, so it uses no user or staff seat and no entitlement changes. Its session is restricted to the reviewer pages and their own API (`/api/expert-reviewer/*`); every other route refuses it, and it receives no live updates, chat, voice or mobile access. The login needs an invitation (a one-time link, 7 days by default, 30 at most), a password of at least 12 characters and an authenticator app before the first sign-in. A session lasts two hours, repeated wrong passwords or codes lock the address out for a growing time, and every reviewer request re-checks that the share is still active, inside its window and unchanged. Section 26 describes the whole feature.

### Sessions

Login issues a JWT session token. Session lifetime is controlled by `JWT_TTL_HOURS` (default 168
hours / 7 days) -- reduce this for a higher-security environment. Rotating `JWT_SECRET_KEY`
immediately invalidates every existing session.

**Since v4.49.0**, every user carries a server-side session version. Logging out, changing your
own password, or having an owner reset your password or change your role immediately invalidates
every session token issued before that action -- a token that's been logged out (or a stale copy
of it) is rejected on its very next request, not just deleted client-side. Passwords require 12+
characters, must not be purely numeric, and must not be one of the most common weak passwords.
Password hashing uses Argon2id; any account still on the older hash format upgrades transparently
the next time that user logs in successfully -- no visible change, no forced reset.

### Two-step sign-in (authenticator app and backup codes)

Every account can use two-step sign-in: a code from an authenticator app (Google Authenticator, Microsoft
Authenticator, Authy, 1Password, Bitwarden or any standard app) after the password.

**Turn it on:** Settings -> Two-step sign-in -> **Turn on** -> scan the QR code -> enter the 6-digit code. You then
see ten **backup codes**, once. Download them or write them down and keep them somewhere safe: each one signs you in
once if you lose your phone. Turning it on signs your account out on every other device; the browser you used stays
signed in. Venture staff find the same page under **Two-step sign-in** in their menu.

**Sign in:** username and password, then the 6-digit code. If the phone is lost, choose **Use a backup code instead**
and enter one of the codes. You receive a notice whenever a backup code is used, with the number left. When few are
left, create a new set: Settings -> Two-step sign-in -> **Create new backup codes** (your password and a code from the
app); the old set stops working.

**Turn it off:** Settings -> Two-step sign-in -> **Turn off**, with your password and a current code. This also
deletes your backup codes and signs your account out on every other device.

**Ask it of your team (owners):** Settings -> Two-step sign-in -> **Who must use two-step sign-in**: venture staff;
operators, observers and provider staff; owners; or **Everyone**. People who have not set it up are asked to do so
the next time they sign in, and anyone already signed in is taken to the setup page before they can continue. To
ask it of owners, turn it on for your own account first. While your workspace asks for it, nobody it covers can turn
it off. Each change is recorded in the audit log.

**Phone sessions:** a phone signed in with two-step sign-in stays signed in for up to 90 days
(`MOBILE_SESSION_MAX_DAYS`), counted from that sign-in; without two-step sign-in a session lasts 7 days, as on the
web. Signing out, changing the password, a role change, deactivating the account and turning two-step sign-in on or
off end every session of the account and stop notices to its phones. A sign-in with a backup code is never extended
on the phone: sign in with the app again when you have a phone.

The authenticator secret is encrypted at rest with `CREDENTIAL_ENCRYPTION_KEY`, the same key that protects connector
credentials; backup codes are stored only in a form that cannot be turned back into the code.

### Account recovery

If a user is locked out, two paths are available:

**Self-service email reset** (works only when email delivery is configured -- `EMAIL_PROVIDER` set
to `sendgrid` or `gmail`, not the default `mock`): click **Forgot password?** (or **Lost your
authenticator?** on the MFA screen), enter the account email, and a reset link valid for 30 minutes
arrives if the address matches an active account. The reset page can also clear two-step sign-in in the same
step (the backup codes are deleted too). When your workspace asks that account for two-step sign-in, the person sets
it up again at the next sign-in, and the security e-mail says so.

**CLI recovery** (always available, no email required -- the safety net for a self-hosted
deployment):
```bash
docker compose exec api python -m scripts.reset_credentials <username>
docker compose exec api python -m scripts.reset_credentials <username> --reset-mfa
```
The script prompts for the new password interactively (never as a CLI argument, so it never lands
in shell history) and hashes it the same way the API does; `--reset-mfa` also clears MFA so the
user can re-enroll after logging back in.

A self-service reset link is now single-use -- redeeming it invalidates it immediately, and
requesting a new one invalidates any earlier link you hadn't used yet. On the Users page, an owner
changing another user's role, active state, or password is now asked to re-confirm their own
current password first (step-up re-authentication) before the change is applied.

---

## 2. Tenant & Venture Setup

### The multi-tenancy model

ErezAgent is multi-tenant by design. Every tenant-scoped table carries a `tenant_id` column and a
PostgreSQL Row-Level Security (RLS) policy that filters every query and write to the caller's own
tenant. The application connects to the database as a dedicated, non-superuser role
(`erezagent_app`) specifically because PostgreSQL superusers are not subject to RLS policies -- running as a non-privileged role is what makes tenant isolation a real, database-enforced
guarantee rather than an application-level convention. `TenantContextMiddleware` extracts
`tenant_id` from the JWT on every request and sets it as a transaction-local Postgres setting
(`app.current_tenant_id`); every RLS policy checks that setting before allowing a row to be read or
written. Background workers and migrations run with no tenant setting, which is the deliberate,
audited convention this system uses for "operate across all tenants" -- never a bypass of a real
per-request boundary.

A single-tenant deployment (the common case for a self-hosted install serving one business) never
needs to think about this at all -- one tenant is seeded automatically from the first owner user.

**How many workspaces a license allows (since v4.120.0).** When the license sets a maximum number of workspaces, a new
workspace beyond it is not created, and a clear sentence names the limit; every existing workspace keeps working, and a
license with a larger limit lifts it at once. A license without a limit allows any number.

**Per-tenant AI workforce settings (since v4.88.0):** the core agents (CEO, CFO and the rest) are shared templates, but each
tenant keeps its own settings for them -- enabled or not, status, daily token budget, default model, an optional prompt
override and department. `GET /api/agents` returns your tenant's merged values, with `is_shared_template`,
`has_tenant_config` and `has_prompt_override` flags and the `department_name`. An owner changes them with
`PATCH /api/agents/{id}/config` (budget, default model, enabled, prompt override) and `PATCH /api/agents/{id}/status`; both
are owner-only and apply to your tenant only, never to another tenant or to the template. A prompt or permission change is
still applied through an owner-approved improvement proposal, as in section 5; changing the shared template itself is
reserved for the platform owner.

Tenant isolation is enforced by the database itself (row-level security on every table that carries a tenant), and
every release is checked against the live schema before shipping. As an owner, confirm overall platform health from
**System Health -> System Health tab** and the **Readiness Check** (section 12). The detailed per-table isolation report,
`GET /api/tenants/rls-status`, is a platform-operator diagnostic: it is restricted to platform operators and returns
403 for a customer owner account.

### Moving older vault notes into each tenant's area (shared installs)

Before v4.89.0 the document vault was one shared folder. On a shared install, a note written for a client other than the
home tenant before that release still sits at the top level of the vault, so that client cannot read it through
Knowledge. Use **`POST /api/vault/relocate`** to move such files into `tenants/<tenant-id>/`. It is for the home
tenant's owner, signed in with a real account (the static API key is refused).

- **Dry run first.** The default (`apply=false`) changes nothing and returns `moved` (what would move), `skipped` (with a
  reason) and `conflicts`.
- **Only what the database proves.** A file moves when every note or document record that names its path carries the same,
  single, non-home tenant, and nothing exists at the destination. Files of the home tenant, files claimed by more than one
  tenant, records with no tenant, missing files, symbolic links and paths that leave the vault stay where they are and are
  listed. Nothing is overwritten.
- **Apply.** `apply=true` moves the files and updates the stored paths in the same step (a failed update puts the file
  back), then writes an audit entry (`vault.relocated`) with your account as the actor.
- **Batches.** Each call looks at up to `limit` files (default 100, at most 500). Repeat with `after=<next_after>` until
  `next_after` is null. Running it again moves nothing that already moved.

### Creating and scoping a venture

A **venture** is a product or business ErezAgent builds and operates for you -- it has its own
wallet, budget, P&L, connected accounts (optionally scoped independently of your other ventures),
and its own lifecycle stage (idea -> building -> internal testing -> beta -> public -> growing -> revenue positive -> scaling -> maintenance -> sunset; only the defined transitions are accepted). Create one from
the **Ventures** screen (Revenue & CRM group) or through Launch Center.

**Locale and market overrides:** each venture can override `currency_override`, `locale_override`,
and `market_override` independently of your company-wide defaults (set in `company_locale_config`,
configurable from Platform Management -> Localization). `NULL` means inherit the company default.
A venture's market also decides where market-specific skills apply -- for example, the Israel-market skills run only
for a venture whose market is Israel, or for a company whose main market is Israel when the venture has no market of
its own. Skills meant for every market run everywhere. See "Main market" in section 14.

**Scoping the dashboard to one venture:** the sidebar's Venture Switcher lets you focus every
venture-aware screen (Command Center's mission list, the 3D Brain, and more) on one venture at a
time; the selection persists across navigation and reload. Selecting "All Ventures" shows
everything. You can also enter this scope from a venture's card on the Ventures page via **Drill
In**.

**Per-venture connector credentials:** payment providers, CRM connectors, and most OAuth
connectors resolve credentials per venture -- a venture-scoped credential wins if one is
configured, falling back to your owner-level connection, falling back to `.env` settings. Configure
one from the Connect dialog's **Scope** dropdown on the Connectors screen (works for both API-key
connectors and OAuth ones, including Gmail, Calendar and Drive).

**Self-service custom domains (since v4.42.0):** a venture can claim its own custom domain for its
booking or support page without you touching the server. From the venture's **Customer pages**
panel (the button on its card), open **Your own web address**, enter a hostname such as
`support.yourcompany.com` (a name other than the website's own address; suggestions are offered) and
pick the page it is for (Booking page, Support page, or Both pages).
The section lists the exact DNS records to add, each name and value with a copy button: a CNAME record from the
short name to your installation's own address, and the ownership record described below. Type only the short name
(most DNS providers add the domain themselves); at Cloudflare set the record's proxy status to **DNS only** (grey
cloud). A name counts as pointing here when it reaches the same address as your installation's own name, so a home
connection whose address changes works too, and nothing has to be set in `.env`. (Only when your installation's own
name is behind a proxy such as Cloudflare's, set `PUBLIC_SERVER_IP` to the server's address; the section then shows
an A record to that address instead.) Once the records are in place, the domain
activates automatically with a real Let's Encrypt certificate -- no restart, no manual Caddy edit.
Status (`pending_dns` -> `active`, or `failed`) is re-verified every 30 minutes and shown on the System
Health page. Claiming and deleting a domain are owner-only (since v4.87.0).

**Ownership record (since v4.91.0):** pointing a name at this server shows where it points, not who
controls it, so each claim also needs one DNS TXT record. After you claim a domain, its card shows the
exact record, each part with a copy button:

| Field | Value |
|---|---|
| Type | `TXT` |
| Name | `_erezagent-challenge.<hostname>` (for `book.example.com`: `_erezagent-challenge.book.example.com`) |
| Value | `erezagent-verify=<token>` (shown on the card; unique to this claim) |

Add it at the DNS provider next to the A record, then press **Verify now**. The card shows each half
separately (DNS points here / ownership proven) and says in plain words what is still missing. DNS changes
can take a few minutes to appear; ErezAgent also checks pending claims about every 30 minutes. Once the
record is verified the domain is ready and its certificate is issued on the first visit to it (a visit before
that gets no certificate). Details:

- Only an owner sees the record value. It stays valid for seven days; **Regenerate token** issues a new one
  and the previous one stops working. A claim that is not proven within seven days shows "Ownership record
  expired" (regenerate to continue) and is removed a day later, which frees the name.
- The first organization to prove a name owns it. Several can hold an unproven claim on the same name (each with
  its own record), so a claim made by someone who does not control the DNS never blocks the real owner. When one
  claim is proven the others are removed. A name another organization already owns cannot be claimed, and an
  organization holds one claim per name.
- The record can stay in DNS or be removed after the domain is proven. Pointing is still re-checked every
  30 minutes.
- **Domains that were active before v4.91.0 keep working** with no change and no downtime. They are shown as
  "Verified before ownership proof existed"; press **Prove ownership** on one to get its record, add it, and
  press **Verify now** to upgrade it.
- The API container needs ordinary outbound DNS (the same resolver it already uses for the A-record check).
  Names that are an IP address, a single label, or end in `.local`, `.internal`, `.localhost`, `.lan`,
  `.invalid`, `.onion`, `.arpa`, `.svc`, `.cluster`, `.corp`, `.home`, `.private` or `.intranet` cannot be claimed.

---

## 3. Company Foundation & Constitution

Company Foundation is the identity layer the Executive Board reads before every deliberation. It
has two parts, stored per tenant:

1. **Company Constitution** -- your invariant identity: who you are, what you value, what you will
   never compromise. Changes rarely, only on a genuine strategic pivot.
2. **Active Mission** -- your current goal: what you're trying to achieve right now, measured by a
   specific metric, with a deadline. Changes quarterly or when achieved/pivoted.

The Constitution and Mission are injected as the very first context every executive sees in a
board deliberation -- board recommendations are grounded in your organization's real identity, not
generic business advice.

### Setting it up

**During installation:** the installer's Company Foundation step walks you through the minimum
required fields (Company Name, Company Identity, Mission Headline) right after the health check
passes.

**From the app:** Company Foundation (Strategy & Governance group) -> Constitution tab -> **Create
Constitution** -> fill in your details -> **Create & Activate**. Then switch to the Active Mission
tab -> **Set Current Mission**.

### Constitution fields and their board impact

| Field | Board impact |
|---|---|
| Company Identity | Appears first in every deliberation |
| Long-Term Vision | Prevents short-term recommendations that undermine your long game |
| Target Market | CMO and CRO frame their positions around this |
| Value Proposition | CTO and CPO frame their positions around this |
| Business Model | CFO uses this to assess financial viability |
| Competitive Moat | Used in strategic assessments |
| Core Values | Board checks alignment against these |
| Non-Negotiables | Board challenges any recommendation that would cross these |

### Mission fields

Headline, Context, Primary Metric, Target Value, Current Value, Deadline, Key Results (3-5
observable success signals), and Constraints (budget/headcount/technical limits the board must
respect). A mission moves through `draft -> active -> achieved / pivoted / abandoned`; only one
mission is active per tenant at a time.

### Amending

Amending the Constitution creates a new version and supersedes the previous one -- full history is
preserved and auditable from Constitution -> History. Use the **Board Preview** tab to see exactly
what the Executive Board reads at the start of every deliberation, so you can verify formatting
before convening the board on something that matters.

### Chat-to-Company-Mission Bridge (v4.63.0)

Every Company Foundation write action -- creating, editing, activating, amending, or pivoting a
Constitution or Mission -- now requires the `owner` role, not just any authenticated account.
This closes a real pre-existing gap where any operator-level account could change these
identity-defining records.

A new **Set as company priority** button in Executive Office chat lets an owner attach a strategy
document and extract a structured Mission draft from it (headline, primary metric, target,
deadline, key results, constraints) via `POST /api/company-foundation/mission/extract-from-document`.
It always creates `status='draft'` and never activates automatically or touches the current
active Mission -- review it in Company Foundation's Mission tab (drafts are now visible there
even before any mission has ever been active) and either **Edit** its fields or **Activate** it
directly, same explicit review step as every other draft in this system.

### Multi-business support

Each tenant gets its own, fully isolated Constitution and Mission, enforced by RLS plus a partial
unique index allowing only one active record per tenant. If you're running ErezAgent for multiple
businesses that need complete data isolation from each other, each is a separate tenant with its
own Company Foundation, created from Company Foundation -> Create once you're scoped to that
tenant.

### Venture Foundation (v4.64.0) -- multiple businesses under ONE tenant

The more common case: one owner, one tenant, running several ventures (Ventures page) that
don't need separate accounts but DO each have their own identity -- a different mission, target
market, and business model per venture. Each venture can have its own **Venture Foundation**,
opened from a **Foundation** button on that venture's card, injected into board deliberations,
individual agent actions, and customer-facing communications for that venture alongside (never
instead of) your Company Foundation. A venture's Foundation is often created automatically: when
the Executive Board researches and approves a path that results in a governed `venture.create`
action, a draft Foundation is derived from that same approved recommendation for you to review --
it never activates on its own.

---

## 4. Persona & Workforce Identity Administration

*(since v4.44.0; self-service admin UI new in v4.46.0)*

### What a Persona is -- and the one thing it can never be

A Persona is a name, avatar, tone, voice, and language -- for ErezAgent itself (**System**), for
one of your internal agents (**Internal Agent**), or for a customer-facing AI representative
(**External Representative**, scoped to a venture and optionally a specific customer or project).

**A Persona is identity and presentation only.** Assigning or changing one never changes what an
agent is allowed to do, which skills it can invoke, which connectors it can reach, or how much you
trust its decisions -- every authority decision still comes from Agent Policies, skill permission
grants, and trust scores, completely independent of identity. This separation is enforced at the
code level (the permission-gating logic in the skill and agent execution paths never reads a
Persona table) and verified by a dedicated automated test on every build, so it holds as a
structural guarantee, not just a convention.

### Where you configure identities

**Persona Management** (Knowledge & Learning group, new in v4.46.0) is the self-service home for
every identity in your organization. Personas are grouped by scope -- System, Internal Agents,
External Representatives -- and each card expands in place into a full edit form: display name,
title, short intro, avatar, primary language and additional languages, tone, formality,
communication style, technical depth, greeting/closing style, and approved/prohibited terminology.
A **"Configure My Whole Team"** button proposes an identity for every agent that doesn't have one
yet, all in one batch.

You can also configure identities conversationally, anywhere you already talk to ErezAgent
(command bar, Executive Office chat, Agent Chat): *"give my Security Agent a professional
identity,"* *"create a Hebrew and English support representative for Venture X,"* or *"create
identities for my entire internal workforce."*

### Governance: every change is a real, approved proposal

Whether you edit a Persona from the self-service page or ask for one in chat, the request goes
through the same governance path as any other high-risk change: a real `Action` with
`requires_approval=True` and a matching `Approval` record. Submitting an edit from Persona
Management shows a **Pending Approval** state right on the card, with inline Approve/Reject buttons
calling the same endpoint the Approvals page uses -- a self-service edit never has to leave the
page to be approved.

- **Approving is owner-only.** `POST /api/approvals/{id}/approve` independently enforces the
  `owner` role. An operator can propose a Persona change or a new System/External Representative
  Persona for review; only an owner can approve it.
- **Drafting an identity for a specific agent, or for your whole workforce at once, is owner-only at
  the endpoint itself.** Because that draft row is inert (invisible anywhere until it separately
  goes through its own `persona.apply` approval), there's no separate approval gating the draft step
  -- so the endpoint requires the owner role directly instead.
- **The bulk "Configure My Whole Team" proposal never overwrites a Persona you've already
  customized**, and approving the batch only creates drafts -- each individual identity still needs
  its own separate approval before it goes live anywhere.

Once approved, a Persona change is live immediately, everywhere that identity is shown -- Agent
Network, Command Center's 3D/2D Brain, global chat, the entity inspector, and (for an External
Representative) your Support and Booking Portals -- with no page refresh required.

### Cross-tenant safety on External Representative Personas

Creating an External Representative Persona lets you scope it to a real venture, customer, or
project. Before writing that record, the system independently verifies that the venture, customer,
and project you referenced actually belong to your own tenant -- checked explicitly at write time,
as a deliberate layer on top of Row-Level Security's own read-time scoping (RLS governs what a
query can see; this check governs what values a write is allowed to reference, which is a distinct
guarantee). In practice: you can never create a representative identity that points at another
tenant's venture, customer, or project, even by supplying its ID directly.

### Avatars

Upload your own image or have one generated from a short prompt. Every upload is validated
server-side (size-capped before decode, format-verified, dimension-capped, and forcibly re-encoded
to PNG) before it's ever stored -- an invalid or malicious file is rejected outright. Either way, a
new avatar sits pending until the same approval that applies the rest of the identity change is
granted; nothing is shown anywhere until then.

### Where identities show up

| Surface | What you see |
|---|---|
| Agent Network | An agent's real avatar next to its department icon (or in place of initials in a team roster); a Persona header in the inspector panel |
| Command Center's 3D/2D Brain | The agent's real name and avatar on its sphere/node |
| Executive Board (Objective Center) | An executive's avatar next to their role badge |
| Global chat / Agent Chat / command bar | The real agent's identity instead of a generic bot icon, plus a "consulted: X" note only when a real delegation happened that turn |
| Support and Booking Portals | A configured External Representative's name and avatar instead of the generic "Support" label -- falls back to the generic identity when none is configured |

### Hebrew / RTL

Text renders right-to-left automatically wherever a Persona's own configured language is Hebrew,
Arabic, Persian, or Urdu -- scoped to chat message text, the Support/Booking Portal conversation
text, and system attention signal cards. Since v4.109.0 the application itself can also be shown in
Hebrew, laid out right to left, when a person chooses it (see Interface language under Users); a
Persona's own text still follows the Persona's language.

### Voice

Each Persona can be assigned its own voice, chosen from the voice profiles you've already set up in
Settings -> Voice Profiles (see section 1's MFA note for the general Settings location; Voice
Profiles is covered under Connectors & Integrations below). A Persona with no assigned voice falls
back to your tenant's default voice profile.

---

## 5. Agent Policies & Autonomy

### Per-agent policy

**Agent Policies** (Strategy & Governance group) is where you define what each agent can and
cannot do autonomously: which connectors it can access, what risk tier it can self-approve up to,
and what topics are out of scope. Set this up during onboarding for any new agent, and revisit it
whenever you change how much you trust an agent's judgment.

The **Send Emails**, **Use Internet**, and **Touch Customers** capability toggles on this page are
enforced at the moment an agent actually tries to invoke a skill (since v4.49.0), not just recorded
as configuration -- turning one off genuinely blocks the matching class of skill invocation instead
of only describing an intended restriction. Since v4.92.1 the **Create Memories**, **Execute Runbooks** and
**Create Missions** toggles and the allowed and denied connector lists are enforced the same way, and an approval mode of
**Always** sends the skills a policy governs through approval. Since v4.93.0 **Read CRM**, **Create Deals**, **Send WhatsApp**, **Spawn Sub-Agents** and **Modify Agents** are enforced too. They start ticked on a new policy, so you untick what an agent must not do, and a policy saved earlier was set to ticked, so nothing changes for an agent until you untick one. **Modify Budgets** is retired and no longer shown: no skill changes a budget, and budget changes go through approved change proposals. **Read CRM** covers every skill that reads deals, customers or the CRM pipeline; **Spawn Sub-Agents** covers an agent's own decision to hand work to another agent, not the delivery and support workflows or a delegation you create yourself. Saving a policy with only some fields changes only those fields. Each workspace keeps its own
policy for a shared agent, and a shared agent used with no workspace in scope is refused.

Agent Policies lists the agents whose policy has all five of Read CRM, Create Deals, Send WhatsApp, Spawn Sub-Agents and
Modify Agents switched off, with **Allow all five** per agent and a confirmed **Allow all**. If you did not choose that
setting, allow them; the change is recorded in the audit log per agent. The page waits for the policy list to load before
an agent can be selected or a policy saved.

When an agent reaches its daily token budget, the message names the agent, the tokens used against the budget and where the budget is raised: an owner opens **Agents**, selects the agent and chooses **Edit settings**.

The CEO agent's daily token budget is 200,000 tokens, enough for a goal to go through the Executive Board and launch its mission on the same day; the Board's deliberation is counted against the CEO agent. Since v4.118.0 every built-in agent's default daily budget is four times what it was before (for example the Market Analyst 100,000 tokens instead of 25,000), because one research request could use a whole day's budget. The upgrade raises a budget only where it still has its original default, on every installation; a budget an owner set to another value is kept exactly as it is, and monthly cost budgets do not change. If an agent still reaches its budget, raise it the same way.

A chat or voice request that reaches an agent whose budget is used up is answered with a sentence that names the agent and where the budget is raised, not a general error. An agent's budget alert (at 80% and 95%) is raised per agent and closes by itself when the agent's day (UTC) is over or its budget was raised.

**Agents that requests are routed to are on (v4.118.0).** Six built-in agents receive chat and voice requests directly: Market Analyst (finding ways to make money, opportunity searches), Research, CFO, Investment Manager, DevOps and QA. They are now switched on by default. The upgrade switches them on in every workspace where nobody chose a value; a workspace whose owner switched one of them off keeps it off. Before, such a request fell back to the CEO agent, which does not hold their skills.

### An agent with no policy (v4.100.0)

An agent that has no row in Agent Policies is held to the safer default: a skill rated **high** or **critical** waits for human approval, exactly as with the approval mode "high risk only"; low and medium skills run as before, and the capability toggles still allow what no policy forbids. The approval states the reason ("it has no policy and the skill is rated high or critical"), and Agent Policies shows a note for such an agent. Only an explicit policy with approval mode **Never** lifts the default, so saving a policy for an agent is the way to change it. In practice the default matters for new high-risk or custom skills (`git-add-commit` is already held by the execution-environment policy).

### Risk tiers and the approval gate

Every governed action carries a risk level and is held for **your explicit approval** when it is gated: an action is gated when its skill or action is marked as requiring approval (by default sending, publishing, deploying, deleting and spending), when an agent or autonomy policy requires it, or when its estimated cost is above the approval threshold (default $5). The risk label alone does not decide it. Owner-created auto-approve rules can approve a gated action automatically up to a chosen risk level (never Critical). Approvals appear in **Action Center** and **Approvals**, and (if Telegram is configured) as an inline-button notification on your phone.

**Autonomy tiers (T0-T3)** govern execution at a finer grain: T0 actions run immediately (and are
audit logged), T1 and T2 actions both create the same approval and wait for you, for 48 hours (shortened or
extended by the agent's trust level; a T2 action is one a policy always gates), and T3 actions are never
autonomous -- the run is rejected immediately and recorded as `tier_3_never_autonomous`. Five
global policies (covering contract actions, payment actions, code deploy, code commit, and content
delete) are seeded by default with a minimum tier of 2 and should not be removed -- they exist
specifically to keep the highest-risk action categories from ever running autonomously. Review or
adjust them from **Autonomy Policy Console** (Command group) -> **Autonomy Policies** tab (adding or
deleting a policy is owner-only).

### Auto-approve policies are owner-only, and can't waive critical-risk review

Auto-approve rules are managed on the **Approval Rules** screen (Strategy & Governance group, also linked from
Approvals; API `/api/approval-policies`). Viewing, creating, editing, switching on or off, or deleting a rule
requires the owner role -- an operator-level account can propose changes elsewhere
in the system, but cannot touch what auto-approves itself. A policy also can't be set to auto-approve Critical-risk actions
at all; that tier always reaches you as a real approval, regardless of policy configuration.

A rule applies only to an action that already needs approval: it approves it when the action's risk is at or below
the rule's limit and the rule's action type and agent, if set, match. An agent named in a rule must belong to your
workspace or be a shared agent. Every change is recorded in the Audit Log. Executive Office answers "what do I
auto-approve?" in chat and by voice for the owner; rules are never created or changed from chat.

### Emergency kill switch

The `system_kill_switch` feature flag is off by default. There is no toggle for it in Settings: an
owner (the instance administrator, on a shared install) turns it on and off with
`PATCH /api/feature-flags/system_kill_switch`, body `{"enabled": true, "reason": "..."}`; the change
is written to the Audit Log. Turning it on immediately treats every mission and pending action across the whole system as
paused -- new step dispatch stops, and any action already approved but not yet run stays deferred
until you turn it back off. This includes the two scheduled dispatch jobs (approved outreach
email, approved cloud actions) that otherwise run on their own five-minute schedule, independent
of a specific mission (v4.48.0). Work already past its own checkpoint at the moment you flip it
isn't force-killed mid-step; the effect is on what happens *next*, not an interrupt of what's
already running. Turn it off the same way to resume everything that was deferred.

### Pausing automatic AI work (v4.117.0)

Some AI work runs on a schedule without anyone asking for it: the morning briefing, the activity summaries, background analysis and reviews, competitor and market scans, learning jobs and the indexing of memories for search. Each run uses AI tokens. While you are still evaluating or setting up the platform, you may prefer that nothing runs on its own.

- **Where:** Settings, **Automatic AI work**, switch **Pause automatic AI work**. Only the owner can change it; every other role sees whether it is on. It is off by default and is set for each workspace. It is also available as `PUT /api/settings/automatic-ai-pause` with the body `{"paused": true}` or `{"paused": false}` (owner only), and `GET /api/settings/automatic-ai-pause` shows the current state. Every change is written to the Audit Log.
- **While it is paused:** scheduled and background jobs make no AI calls for the workspace, so they use no tokens and add nothing to AI spend. This includes language models, embeddings and paid web search. Jobs that do other work as well, such as signals, mailbox intake, billing, backups and clean-up, keep running; only their AI calls are left out. A job that is passed over is not counted as a failure, sends no failure notice and is not tried again.
- **Not affected:** work a person starts, such as chat, voice, Telegram, the phone app, the missions, plans and skills you run, a briefing you ask for with **Regenerate**, and approved actions and what they carry out.
- **Where you see it:** the Executive Office says the morning briefing is paused, and the Readiness Check on System Health lists **Automatic AI work is paused** as a fact, not a problem. The check that runs on its own after an install or upgrade does not test the AI provider while the work is paused; run the check yourself to test it.
- **Turning it back on:** each job runs again at its next scheduled time. Nothing that was passed over is made up afterwards, so there is no burst of AI calls.

The emergency stop above is different: it stops missions, approved actions and almost every model call across the whole installation. Pausing automatic AI work only stops the work nobody asked for, for one workspace.

### What automatic AI work costs, and its daily safety limit (v4.117.0)

When nothing is happening in a workspace, the work that runs on its own stays very small: the Executive Board meets only when there is something new to discuss, the health summary and the activity summaries are written again only when something changed, and the paid web searches of the morning briefing and the competitor scan are left out while nobody has used the workspace for a day. A quiet day costs well under one cent.

- **Where you see it:** Settings, **Automatic AI work**, and the **Usage** tab of the AI Resource Manager show what automatic AI work spent this month and, separately, what work people started spent. Example: "Automatic AI work this month: $0.04. Safety limit: $0.20 a day."
- **The daily safety limit:** automatic AI work of a workspace stops for the rest of the day (UTC) once it has spent the limit, and continues the next day. The owners are told once. The default is $0.20 a day. This is a safety limit, not an expected cost. Work a person starts is never limited.
- **Changing the limit:** only the owner can change it, in the same place, or with `PUT /api/settings/automatic-ai-cap` and the body `{"daily_cap_usd": 0.5}`; `GET /api/settings/automatic-ai-spend` shows the figures. Every change is written to the Audit Log. A limit of 0 stops all automatic AI work, like the pause switch.
- **A task that repeats itself:** when one automatic task asks the AI the same question three times within a day, the next identical request is not sent and the owners are told once that day. Nothing else is affected.

### Approved outreach e-mails and cloud operations (v4.115.1)

- **Outreach e-mails.** An outreach e-mail you approve is sent within a few minutes. When no e-mail account is connected it is not sent and not shown as sent: **Approvals** lists it under **Not sent** with the reason and a **Send** button (owners) to use after you connect e-mail under **Connectors**. An outreach e-mail approved more than 7 days ago is not sent by itself; it is listed under **Not sent** too, and **Send** sends it if it is still wanted.
- **Cloud operations.** An approved cloud operation is taken up within a few minutes, as long as it was approved in the last 7 days, and its result is shown on the action; when ErezAgent cannot carry out that kind of operation itself, the action says so and nothing is changed. An older approval is never run: the operation is cancelled and the owner gets a notice to request it again if it is still needed. After a restore, an approved cloud operation that you choose to carry out in the recovery review is taken up, and the 7 days count from that choice.
- Both still respect the emergency stop and the recovery hold.
- **Editing an e-mail before approval (v4.120.0).** A person who may decide a waiting outreach e-mail, support reply, reply
  from a person's own mailbox, meeting recap or e-mail asked for in chat can change its subject and text in the web app or
  the phone app before approving it; the recipient and the sender cannot change. Each change is kept with the earlier
  text, who made it, when and from which app, and is recorded in the Audit Log without the text itself. The approval gets a
  new check code, so a Telegram card made before the change can no longer approve it, and a batch approval leaves edited
  e-mails out. The approval shows the whole changed text, up to 20,000 characters. When someone else changes an e-mail
  while its approval is open in the web app, **Approve** waits until the new text is on the screen; if it cannot be
  read, the card says so and offers **Read again**. A support reply is checked again by the same content rules after the change. Chat, voice and Telegram
  cannot edit; before an edited e-mail is approved there, chat shows and voice reads the current text. A personal e-mail
  can be edited only by the person it belongs to, and an observer never edits.

Since v4.100.0 the flag list holds the two flags the product reads, `skill_creator_auto` and `system_kill_switch`; ten flags that did nothing were removed. The kill switch is read where work is dispatched and scheduled; while it is on, the model gateway also refuses every model call except those made inside the owner's own chat, command (voice and mobile included) or Telegram turn, so agents and background jobs cannot spend on models. It does not interrupt a model call that is already running.

**Who is notified (v4.100.0).** On an installation with several workspaces, approvals, briefings, digests, connector notices and new-support-case pings go to the workspace they belong to: the installation owner's Telegram chat and mailbox for the home or single workspace, and an e-mail to the workspace's own owners for every other workspace (a Telegram chat is used for a workspace only when it belongs to that workspace). A Telegram approval message has Approve and Reject buttons only when a button press can decide that approval; owner-only and web-only approvals say to decide in the web app. A lapsed medium, high or critical approval raises an attention signal, and a gated run whose approval record disappeared is closed after an hour.

### Pausing a mission actually stops it

Pausing a mission (**Mission Control**) now genuinely halts its execution -- both new step
dispatch and any action tied to that mission that was already approved but not yet run. Resuming
re-drives everything that was deferred while it was paused. If the kill switch above is on,
resuming one paused mission does not bypass it; that mission's deferred actions stay deferred
until the kill switch itself is turned off.

**Owner-only and web-only approvals (v4.99.0).** Some approval types can be decided only by the owner, and some only in the web app: money and contract approvals (invoice void and credit note, billing method change, value-share activation, platform and venture refunds, spend-gate approvals) and the three outside-work approvals can never be decided from Telegram, chat or voice (the API answers 403 for a `channel` other than the web app). A payment approval also needs the amount typed again (`confirm_amount`); a wrong or missing amount is refused. A multi-step chain runs its action only after the last step is approved, and `POST /api/approvals` answers 409 for an action that already has a pinned approval. An auto-approve rule never decides a chain step, an owner-only approval or a pinned approval, and an auto-approved approval now runs its action.

**Approved, not applied.** If the action behind an approved decision fails, the approval records the failure (phase, attempts), the action shows as failed, an `approval.apply_failed` Attention item (immediate tier) is raised and an SSE event is published. The owner retries from the Approvals screen (`POST /api/approvals/{id}/retry-apply`). When the failure came after the action had started (it may already have been sent, posted or charged), the screen says so and the retry asks the owner to confirm that it did not happen first; a failure caused by a recovery hold or the emergency stop is retried without asking. An approval that is decided only in the web app is retried only in the web app too. A rejection whose follow-up effect fails is audited and escalated the same way.

### Autonomous Rules

**Autonomous Rules** (Strategy & Governance group) is the rulebook for reactive automation --
"if the customer health score drops below 40, trigger a check-in email," evaluated continuously
against live data. Rules can operate at any risk tier; a rule that would trigger a Medium-or-above
action still creates a real approval rather than executing silently. Since v4.99.0 a rule's daily run count and cost limit are enforced as a cap on unattended runs: beyond the limit a run waits for approval, and a rule never lowers an approval requirement.

### Autonomy Score

**Autonomy Score** (Strategy & Governance group) is a single composite score (0-100) showing what
fraction of your organization's decisions are made and executed without your manual intervention,
broken out by domain, with trend over time -- a quick read on whether agents are operating
effectively or constantly waiting on you.

### Execution substrate

Under the hood, every governed action runs through a typed action registry
(`GET /api/execution/registry`) and creates an `execution_run` record with a full audit trail. A
gated (T1/T2) run creates a real, linked approval; approving it resumes execution automatically. To
verify the registry or policies directly:
```bash
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" http://localhost:8000/api/execution/policies
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" http://localhost:8000/api/execution/stats
```

---

## 6. Departments & Cost Centers

**Custom Departments** (Governance group; formerly labeled "Departments" -- renamed in v4.46.0 to
distinguish it from the fixed workforce department pages like Engineering Department, elsewhere in
the sidebar) is your dynamic cost-center hierarchy: a real place to group agents, track trailing
30-day AI spend against a monthly budget, and set an alert threshold.

### Creating and managing a department

Create a department with a name, cost-center code, monthly budget, and optional parent department
(departments can nest). Each card shows agent count, 30-day spend, and a budget utilization bar
(green/amber/red based on how close spend is to budget and your alert threshold).

**Full admin controls (since v4.46.0):** expand any department card to rename it, adjust its budget
and alert threshold, delete it (with confirmation), and manage which agents belong to it -- including
setting a real **department head** with a star toggle. The head shown here is the same one that
drives the crown badge on Agent Network.

A name-collision guard stops you from creating a cost center named after one of the fixed workforce
department pages (Engineering, Sales, Growth, Product, Finance) and points you to the right place
instead.

**Validation and department rules (v4.100.0).** A threshold must be 1 to 100, a budget a non-negative amount with at most two decimals and 12 digits, a name non-empty and unique within the workspace (compared without regard to case), and a parent must be a known department of the same workspace that is neither the department itself nor one of its own descendants; a refused value answers 422 or 409 with a reason, a malformed id in the address is 422 and an unknown one 404. Department names are matched by one canonical key, so a doctrine rule for "marketing" applies to all Marketing agents, and Engineering covers Technology and AI Engineering. Observers see the department editing controls disabled with a reason; the Doctrine page's New Rule and Rollback are owner-only and disabled for operators and observers.

### Budget status

| Status | Meaning |
|---|---|
| `ok` | Spend below your alert threshold |
| `warning` | Spend at or above the threshold but under 100% of budget |
| `over_budget` | Spend exceeds the monthly budget |
| `no_budget` | No monthly budget set |

### Chargeback reporting

**AI Spend Intelligence** (Cost & Finance group) includes a per-department chargeback view --
gross spend, savings attributed, net cost, and each department's share of total spend, filterable
by period (7d/30d/90d/12m/all).

### FinOps, contracts and legal skills (v4.100.1)

FinOps budget alerts and the hourly budget check compare the month's recorded costs for the budget's provider (a budget on "all" counts every provider) with the limit. The waste report, the savings scan, the forecast and the CFO report are built from recorded costs: a resource whose latest cost record carries an `idle_days` tag at or above the threshold is listed with that record's cost as the monthly waste, and the CFO report shows each provider's change from the prior month. A cost recorded through `POST /api/finops/costs` keeps its tags. Approving a follow-up on a large overdue invoice creates a high-priority task for the agent that raised it; a follow-up decided in the last seven days, or whose task is still open, is not requested again. Analyze Budget Variance returns the department budgets with live spend, percent used and variance. A cost-saving opportunity becomes a cost-reduction objective, and savings outcomes use the amounts actually removed (a venture budget that was only spent down is recorded as not achieved).

Contracts can be linked to a business and the Contract Intelligence page filters by it. A failed analysis leaves the contract unchanged and says so, a risk score outside 0 to 100 is left empty, and text beyond 60,000 characters is analyzed up to that limit with the summary stating how much was read. Contract text is part of a person's data export and erase. Legal skills have room for a complete document, any skill whose answer reached its length limit says so, and every legal answer ends with the statement that it is an AI-prepared draft for qualified counsel, not legal advice.

---

## 7. Connectors & Integrations

**Connectors** (Platform group) is where you connect and manage every external account ErezAgent
can use -- email, calendar, CRM, payments, and social platforms among them. Every connector card
shows real connection status, what it's actually authorized to do, and a manual sync/reconnect
option. Credentials are encrypted at rest with Fernet (`CREDENTIAL_ENCRYPTION_KEY`) -- never stored
in plaintext.

**Connecting with an app's own sign-in (since v4.115.1).** For a connector that asks you to sign in with the app's account (for example Google or Microsoft), your browser returns to the Connectors page afterwards with a short notice: connected; connected but some access was not granted (connect again and allow every permission); not completed because access was not allowed; took too long or was already used (start again from the page); or sign in again first.

### Setting up the most common connectors

**Telegram** (talk to your assistant, reminders, and approvals with Approve/Reject buttons):
1. Message **@BotFather** on Telegram -> `/newbot` -> copy the bot token.
2. The instance administrator saves the bot token under **Settings > Installation > Connection keys** (Telegram); it is
   used at once. (A `TELEGRAM_BOT_TOKEN` in `.env` keeps working; a change there needs a restart of the API and the
   worker.)
3. Each owner links their own private chat: in the web app open **Settings -> Assistant -> Connect Telegram**, send
   `/link` and the code shown to your bot, then type the six-digit number the bot answers in the web app. The chat is
   used only after that confirmation.
4. How messages reach the installation is chosen for you. With a public HTTPS address (`DOMAIN` / `FRONTEND_URL`) and
   `TELEGRAM_WEBHOOK_SECRET` set, the worker registers the webhook with Telegram itself within a minute and registers it
   again if you change the secret; you do not call `setWebhook` by hand. Without them (a laptop or a home installation),
   the worker asks Telegram for new messages every few seconds instead.
5. Choosing the secret: 1 to 256 characters from letters, digits, the underscore (`_`) and the dash (`-`), for example
   the output of `openssl rand -hex 32`. Telegram does not accept other characters; with such a secret the installation
   keeps reading by polling and Customer Readiness says the secret needs changing.

`TELEGRAM_OWNER_CHAT_ID` is the older way to name your chat. It still works on an installation with one workspace until
an owner links a chat as in step 3; after that, after a restore or a recovery, or when you choose **Stop using that chat**
in Settings -> Assistant (or send `/unlink` in that chat), it is no longer used and you can remove it from `.env`.
Approvals that need a named approver, refunds, payments that need their amount typed, owner-only approvals and
approvals whose details do not fit on one Telegram message are decided in the web app; their message says so.

To troubleshoot, open **Customer Readiness**: the Telegram item says which way messages arrive and whether Telegram
reported a problem delivering them.

The bot also accepts `/remember <text>` and forwarded messages from your linked chat as private
memory captures (kept as notes for you only; forwarded text is never treated as an instruction).

**Canva** (designs for the marketing and design agents): each venture normally connects through its **own Canva integration**.
The owner creates it in Canva's developer portal (canva.com/developers), adds the redirect address and the permissions shown on
the Canva card in **Connectors**, and pastes the client id and client secret into the card. The secret is stored encrypted
(`CREDENTIAL_ENCRYPTION_KEY`) and is never shown again; a restore or a recovery on a new machine needs the same key, as for every
connector. To give every venture one shared Canva integration instead, set `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` in `.env`
and restart the API and the worker (leave them blank otherwise; Canva reviews a shared public integration before other accounts
may use it, so most installations let each venture use its own). Every change in Canva (create a design, fill a brand template,
upload an asset, export a design, or create a design and export it in one go) waits for the owner's approval on the Approvals page;
an operator cannot approve it, and the create-and-export request needs only one approval for both steps. An export is
saved at once as a pending draft in the venture's Design Studio. A workspace set to keep data local only sends nothing to Canva.

**Sign-in with Google (Gmail, Google Calendar, Google Drive, YouTube, Google Analytics, Google Search Console):** these connectors connect by
signing in with a Google account, so the installation needs one Google sign-in app first. Until it is set up, their cards
on the Connectors page say **Sign-in not set up yet** instead of offering Connect. One Google app serves all of them:
1. In the Google Cloud Console, create a project (or open an existing one) and enable the APIs you want to use: the Gmail
   API, the Google Calendar API, the Google Drive API, and for those connectors the YouTube Data API, the Google
   Analytics Data API and the Google Analytics Admin API (the Admin API lets an owner choose each venture's Analytics
   property from a list), and the **Google Search Console API** for Google Search Console.
2. Under **APIs & Services -> OAuth consent screen**, set up the consent screen. While the app is in testing, add the
   Google accounts that will connect as test users. For Google Search Console, add the scope
   `https://www.googleapis.com/auth/webmasters.readonly` (read-only access to Search Console) under **Data access**
   (or **Scopes**). An app whose audience is **Internal** (your own Google Workspace) or that stays in **Testing** with
   its test users needs no review by Google; an **External** app published to production must go through Google's
   verification for this scope before people outside your test users can connect.
3. Under **APIs & Services -> Credentials**, create an **OAuth client ID** of type **Web application** and add this
   **authorized redirect URI**: your installation's address followed by `/api/connectors/oauth/callback`, for example
   `https://erezagent.example.com/api/connectors/oauth/callback` (`http://localhost:8000/api/connectors/oauth/callback`
   on a local installation). The address is `API_BASE_URL` in `.env`, which follows `DOMAIN` when you have not set it.
4. Copy the client ID and client secret into `GMAIL_CLIENT_ID` and `GMAIL_CLIENT_SECRET` in `.env`. Google Calendar,
   Google Drive, YouTube, Google Analytics and Google Search Console use the same app; set `GOOGLE_CALENDAR_CLIENT_ID` / `_SECRET`,
   `GOOGLE_DRIVE_CLIENT_ID` / `_SECRET`, `YOUTUBE_CLIENT_ID` / `_SECRET` or `GOOGLE_ANALYTICS_CLIENT_ID` / `_SECRET`
   only if you want a separate Google app for one of them.
5. Restart the API and the worker so they read the new settings (`docker compose up -d --force-recreate api worker`).
6. On the Connectors page press **Connect** on the card and sign in with the Google account in the window that opens.
   The personal Gmail, Calendar and Drive connections people make for themselves (Connectors, **Only me**) use the same app.
7. Google Search Console only reads: it lists the account's Search Console properties, and reads search figures, the
   index status of pages and the sitemaps. It never adds or removes a site or a sitemap. After connecting, the owner
   chooses each venture's property on the Growth page (**SEO** tab); the figures appear after the next daily read.
   `GOOGLE_ANALYTICS_PROPERTY_ID` is used only by the workspace-wide Google Analytics connection; a venture with its own
   Google Analytics connection uses the property the owner chooses for it on the same tab.

**Sign-in with Facebook, X, TikTok, LinkedIn and DocuSign** works the same way: register an app in the provider's developer
portal, add the same redirect address (`<your installation's address>/api/connectors/oauth/callback`), put its keys in
`.env` and restart the API and the worker. The keys are `FACEBOOK_CLIENT_ID` / `FACEBOOK_CLIENT_SECRET` (Facebook,
Instagram and Meta Ads share one Meta app), `TWITTER_CLIENT_ID` / `TWITTER_CLIENT_SECRET` (X), `TIKTOK_CLIENT_KEY` /
`TIKTOK_CLIENT_SECRET`, `LINKEDIN_CLIENT_ID` / `LINKEDIN_CLIENT_SECRET` and `DOCUSIGN_CLIENT_ID` /
`DOCUSIGN_CLIENT_SECRET`. Slack, Outlook and Zoom are described below. A card whose sign-in is not set up says so, and
pressing Connect on it explains the same in the language of the interface.

**GitHub:** create a fine-grained personal access token with `Contents` (read), `Issues`
(read/write), and `Pull requests` (read/write) scoped to the repos you want -- then Connectors ->
GitHub -> **CONNECT**.

**Import notes** (no connector needed): on the Memory page, **Document Ingestion -> Notes folder (.zip)** imports a zipped
folder of Markdown notes (for example a zipped Obsidian vault) into the vault under `imported-notes/` in the caller's
part of the vault and makes every note searchable memory. Notes in a folder named `Personal` (at any depth) stay private. The
upload limit is 50 MB. A second upload adds new notes, replaces changed ones and leaves unchanged ones alone.

**Stripe:** create a webhook endpoint at `https://your-domain/api/connectors/stripe/webhook` for
`payment_intent.succeeded`, `invoice.payment_succeeded`, and `customer.subscription.created`; set
`STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `STRIPE_ENABLED=true`; connect from the Connectors
screen. For plan billing and Revenue Center deal payments, enter the gateway keys in Billing Setup instead
(section 11); keys already in `.env` keep working as a fallback.

**WhatsApp** (v4.78.0, real inbound document intake for Customer Document Collection): in Meta's
App Dashboard, create a WhatsApp Business app, note its **phone_number_id** and generate a
permanent (system user) access token. Connectors -> WhatsApp -> **CONNECT** -> paste the access
token and phone_number_id (venture-scoped if this venture has its own WhatsApp Business number, or
account-wide otherwise). Then, to receive inbound messages/documents, register the webhook
`https://your-domain/api/webhooks/whatsapp` in the same Meta app, subscribed to the `messages`
field. Set `WHATSAPP_VERIFY_TOKEN` (any string you choose, must match what you enter in Meta's
webhook-verification dialog) and `WHATSAPP_APP_SECRET` (from the app's Basic Settings -- used to
verify every inbound webhook's signature; an unconfigured secret fails closed and rejects every
inbound message, it never silently trusts an unsigned one) in `.env`, then restart the API.

**DocuSign** (v4.82.0, e-signature on Business Records): in DocuSign's Developer Console, create an
integration app for OAuth 2.0 and note its Client ID/Secret. Connectors -> DocuSign -> **CONNECT**
-> authorize in the browser (defaults to the demo/sandbox environment -- set `DOCUSIGN_ENV=production`
deliberately once you're ready to send real, billable, legally-binding envelopes). Then, to receive
real-time signature status (delivered, signed, declined), create a Connect subscription in your
DocuSign account for the `Envelope Sent`/`Envelope Completed`/`Envelope Declined`/`Envelope Voided`
events, pointing at `https://your-domain/api/connectors/docusign/webhook`, and set
`DOCUSIGN_WEBHOOK_SECRET` in `.env` to the same HMAC key you configure on that Connect subscription -- an
unconfigured secret disables the webhook endpoint entirely rather than accepting unsigned events.
Every signature request still requires owner approval before it's actually sent, same as
every other governed connector write.

**All other API-key connectors** (HubSpot, Perplexity, WordPress and more): obtain the key/token from the
provider's developer portal, then Connectors -> find the connector -> **CONNECT** -> paste it in. The connect dialog
shows the exact field name and a hint for each one. Every card on the Connectors page has a
Connect button.

### Slack, Outlook and Zoom (v4.107.2)

These three connect by signing in at the provider. Each needs an app that you register once for the
installation; after that, an owner connects it on the Connectors page for the whole workspace or for one
venture. The redirect address of every app is your installation's address followed by
`/api/connectors/oauth/callback`. The instance administrator saves the app's keys under **Settings > Installation >
Connection keys**; they are used at once. Keys kept in `.env` keep working and need a restart of the API and the worker
after a change.
Every message, mail, event or meeting an agent prepares waits for your approval and shows exactly what will
be sent. A workspace set to keep data local only sends nothing to these apps.

**Slack**

1. At api.slack.com/apps create an app ("From scratch") in any workspace you manage.
2. Under **OAuth & Permissions** add the redirect address, and add these **Bot Token Scopes**:
   `channels:read`, `channels:history`, `chat:write`, `users:read`. Leave token rotation off.
3. From **Basic Information** copy the client ID and client secret into `SLACK_CLIENT_ID` and
   `SLACK_CLIENT_SECRET`.
4. On the Connectors page press **Connect** on Slack and add the app to your workspace.
5. In Slack, invite the app to each channel it should read or post in (`/invite @your-app`).

What it does: lists public channels and people (no e-mail addresses), reads the messages of channels the app
is a member of, and posts a message, a reply in a thread or a direct message from the app after you approve
it. To connect a second Slack workspace for another venture, make the app distributable in Slack
(**Manage Distribution**). **Disconnect** ends the app's access in Slack as well; the app stays listed in
your Slack workspace until you remove it there.

**Outlook (Microsoft 365 or Outlook.com)**

1. At entra.microsoft.com open **App registrations** and register an app. Choose who may sign in: any
   Microsoft account, work or school accounts only, or only your own organization. To let people connect
   personal Outlook.com, Hotmail or Live accounts, choose **Accounts in any organizational directory and
   personal Microsoft accounts**.
2. Add the redirect address as a **Web** platform.
3. Under **API permissions** add these delegated Microsoft Graph permissions: `offline_access`, `User.Read`,
   `Mail.Read`, `Mail.Send`, `Calendars.Read`, `Calendars.ReadWrite`, `Contacts.Read`, `Files.Read`. The
   Outlook connector of a business uses the first four and `Calendars.ReadWrite`; `Calendars.Read`,
   `Contacts.Read` and `Files.Read` are for the connections people make for themselves (since v4.120.1;
   section 27, "A person's own mailbox, calendar and files").
4. Under **Certificates & secrets** create a client secret. Note its expiry date: when it expires, create a
   new one and update `.env`.
5. Put the application (client) ID in `MICROSOFT_CLIENT_ID` and the secret value in
   `MICROSOFT_CLIENT_SECRET`. Set `MICROSOFT_TENANT` to match step 1: `common` (any account),
   `organizations` (work or school), `consumers` (personal Microsoft accounts) or your directory (tenant) ID.
6. On the Connectors page press **Connect** on Outlook and sign in with the mailbox you want to use.

What it does: reads the inbox and single messages, the calendar and its free and busy times; after your
approval it sends a mail or a reply (plain text, up to twenty recipients, no attachments) and creates or
changes calendar events, with a Teams link when asked. A reply is prepared only for a message that
asks for replies to one address, and nobody who unsubscribed is mailed or invited. Connect a shared or business mailbox: this
connection belongs to the workspace or the venture, so a person's own private mailbox is not part of it.
Microsoft offers no way for an app to end its own access, so after **Disconnect** you can also remove the
app at myaccount.microsoft.com under app permissions. If your organization requires an administrator to
approve apps, a Microsoft 365 administrator approves it once.

The same Microsoft app also serves the connections each person makes for themselves under **Only me**: Outlook
mail, Outlook calendar and OneDrive (section 27). No second app, redirect address or setting is needed.

**Zoom**

1. At marketplace.zoom.us choose **Develop**, then **Build App**, and create a **General app** that is
   user-managed.
2. Add the redirect address (also to the allow list of redirect addresses).
3. Add these scopes: `user:read:user`, `meeting:read:list_meetings`, `meeting:read:meeting`,
   `meeting:write:meeting`, `meeting:update:meeting`, `meeting:delete:meeting`,
   `cloud_recording:read:list_user_recordings`, `cloud_recording:read:list_recording_files`.
4. Put the client ID and client secret in `ZOOM_CLIENT_ID` and `ZOOM_CLIENT_SECRET`.
5. On the Connectors page press **Connect** on Zoom and sign in with the Zoom account to use.

What it does: lists upcoming meetings and cloud recordings, reads a recorded meeting's transcript (the Zoom
account needs cloud recording with audio transcript turned on), and after your approval creates, changes or
deletes a meeting. New meetings start with the waiting room on. People outside your own Zoom account can
connect only after Zoom has published the app; inside your own account it works at once. **Disconnect**
removes the app's access in Zoom as well.

**If a connection stops working.** When the provider no longer accepts a saved connection (the app was
removed, the password changed, access was withdrawn), the card shows that it needs to be connected again:
press **Connect** and sign in once more. An approved action that could not be confirmed appears under
**Recent writes**; check the app before you choose **Send again**.

### Linear, Airtable and AWS (v4.107.2)

These three connect with a key you paste on the Connectors page. The key is checked with the provider before
it is saved, so a mistyped or inactive key is refused with a short explanation and nothing is stored. Each can
be connected for the whole workspace or for one venture (choose the scope in the connect dialog); a venture
uses its own connection when it has one, otherwise the workspace-wide one. Only the owner connects, checks
(**Sync**) or disconnects them. Disconnecting removes the key from ErezAgent; to stop the key completely, also
delete it at the provider.

What the assistant and your agents can do with them: read, and propose changes. Nothing is written without an
approval that shows the full content, and a change is sent once. If the other side does not answer, the change
is shown under **Recent writes** as not confirmed, and only the owner can send it again after checking. While
the emergency stop is on, or during a recovery review, nothing is sent. If you connect one of these again with a key
of another account, changes approved before that are not sent to the new account; ask for them again. A workspace that keeps its data on this
installation only can read from these apps but does not send changes to them.

**Linear**

1. In Linear, open **Settings**, then **Security and access**, then **Personal API keys**, and create a key. If
   Linear offers to limit the key, allow Read and Write.
2. On the Connectors page choose **Linear**, then **Connect**, and paste the key.

Agents can read teams, projects, statuses and issues, and propose a new issue or a change to one. An approver
(the owner, or an operator who may approve) decides each one.

**Airtable**

1. In Airtable, open the **Builder hub**, then **Personal access tokens**, and create a token with
   `data.records:read` and `schema.bases:read`, plus `data.records:write` if records may be added or changed.
   Give the token access only to the bases you want to use.
2. On the Connectors page choose **Airtable**, then **Connect**, and paste the token. You can also enter a
   default base (its id starts with `app` and is part of the base's address).
3. Optional: add a text field with the same name to your tables (for example "ErezAgent ref") and enter that
   name as the **Reference field**. Each new record then carries a reference, so a record is never added twice
   even if a request has to be sent again.

Agents can read bases, tables and records, and propose a new record or a change to one.

**AWS**

Create a user only for this connection; do not use the root user's key (it is not accepted).

1. In AWS IAM, create a user, for example `erezagent-connector`, with no console access.
2. Attach a read-only policy for what you want to see. This sample covers everything the connection can read:

   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": [
           "ec2:DescribeInstances",
           "s3:ListAllMyBuckets",
           "s3:ListBucket",
           "cloudwatch:DescribeAlarms",
           "cloudwatch:GetMetricStatistics"
         ],
         "Resource": "*"
       }
     ]
   }
   ```

   The connection never reads the contents of a file in S3, so `s3:GetObject` is not needed.
3. Optional, only if functions may be run: attach a second policy that names each function. Replace the
   region, account number and function names with your own:

   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": "lambda:InvokeFunction",
         "Resource": [
           "arn:aws:lambda:eu-central-1:123456789012:function:nightly-report"
         ]
       }
     ]
   }
   ```

4. Create an access key for the user. On the Connectors page choose **AWS**, then **Connect**, and enter the
   access key ID, the secret access key, the default region, any other regions you allow, and the names of the
   Lambda functions that may be run.

Agents can see EC2 instances, S3 buckets and object lists, CloudWatch alarms and metrics in the regions you
allowed. A Lambda function can be proposed only if it is on your list, and only the owner can approve a run;
the approval shows the function, the region and the input. To change the regions or the function list, connect
again with the new lists. A function that you remove from the list is not run, even if a run was already
approved. After you connect again with other lists, or with the key of another AWS account, approvals given
before that are not sent; ask for the run again. A run records whether the function succeeded; the function's
answer itself is not kept in ErezAgent, so read it in the function's own log. If the function reports an
error, the run is shown as failed and only the owner can run it again.

### Railway and Fly.io on the Connectors page (v4.107.2)

The Railway and Fly.io cards are the same connections as on **Launch Infrastructure > Providers**. Connect,
check (**Sync**) or disconnect either provider in whichever place you prefer; both screens show the same state.
The connection is for the whole workspace, and only the owner manages it. Every deployment still waits for your
approval.

### WhatsApp for the owner (v4.121.0)

WhatsApp is an optional channel. When a workspace turns it on, its owner receives approvals, reminders and
security notices on WhatsApp, can approve or reject with a button, and can send short business commands
("what is waiting for me", "remind me tomorrow at 9 to call the supplier"). It stays off until the
workspace's owner turns it on, and it is included in every plan.

WhatsApp is a channel for business operations. For an open conversation with the assistant, use the web
app or the phone app.

**What you need**

1. **A public HTTPS address for the installation.** WhatsApp delivers messages by calling your
   installation, so it must be reachable from the internet over HTTPS. An installation that is not
   reachable (for example a laptop behind a home router) cannot use WhatsApp; Telegram works there.
2. **A Meta developer app with the WhatsApp product**, a WhatsApp Business account and a phone number
   registered in it. One Meta app serves the whole installation: every workspace of the installation
   connects numbers of that same app.
3. **Two connection keys.** The instance administrator saves them under **Settings > Installation > Connection
   keys** (Meta group); they are used at once:
   * **WhatsApp App Secret** (`WHATSAPP_APP_SECRET`) -- the App Secret of the Meta app (App settings > Basic).
   * **WhatsApp verify token** (`WHATSAPP_VERIFY_TOKEN`) -- any long random text you choose.

   Values already in `.env` keep working (a change there needs a restart of the services).
4. **The webhook in the Meta app** (WhatsApp > Configuration): callback URL
   `https://<your address>/api/webhooks/whatsapp`, verify token = the value you chose, and subscribe to the
   `messages` field.

**Connecting a number.** In **Connectors**, choose WhatsApp and enter the access token and the phone number ID of the
number (WhatsApp > API Setup in the Meta app). Use a permanent token of a system user, not the temporary one, which
stops working after a day. The assistant checks the number with Meta when you connect it. A number can be connected to
one workspace only.

**Turning the channel on.** In **Settings > Assistant > WhatsApp** (owner accounts only):

1. Turn on **Use WhatsApp for this workspace**.
2. If the workspace connected several numbers, choose the one the assistant uses.
3. Enter the **WhatsApp Business account ID** (Meta Business settings > WhatsApp accounts).
4. Choose **Set up WhatsApp**. The assistant creates the message templates in your WhatsApp Business
   account and shows what Meta says about each one. Meta reviews every template; this usually takes a few
   minutes and can take up to a day. **Refresh status** reads the answer again; it is also read every hour.
5. Link your own number (see the User Guide, "The assistant on WhatsApp").

**The 24-hour rule, templates and cost.** WhatsApp lets a business write freely to a person for 24 hours after that
person's last message. After that, only a template approved by Meta can be sent, and **Meta charges your own WhatsApp
Business account for each template message**, at Meta's rates for your country. The assistant therefore:

* sends ordinary text inside the 24 hours, at no template cost;
* after 24 hours, sends **only** approvals, reminders and security notices, as templates. Every other
  notice waits on your other channels (the app, e-mail, Telegram);
* never sends more than the **daily limit** of template notices in any 24 hours. The limit is 20 at most.
  You can lower it in Settings; 0 sends no template at all. The page shows how many were sent in the last
  24 hours.

Tip: sending any message to the assistant's number opens the 24 hours again.

**The templates.** These are the texts created in your account (English shown; Hebrew and Arabic versions are created
with them). `{{1}}`, `{{2}}`, `{{3}}` are filled in for each message.

| Template | Text |
|---|---|
| Approval with buttons | An approval is waiting for your decision. Request: {{1}} Risk: {{2}} Check code: {{3}} Use the buttons below to decide, or open the app to see every detail. -- buttons: **Approve**, **Reject** |
| Approval notice | An approval is waiting for your decision: {{1}} Open Approvals in the app to review it and decide. |
| Reminder | A reminder you asked for: {{1}} Open the app to see the details. |
| Security notice | A security notice for your account: {{1}} Open the app to review it. |
| Document request (to a customer) | Hello {{1}}, we need the following documents from you: {{2}} You can reply to this message with the files attached. Reply STOP to stop receiving these messages. |
| Document reminder (to a customer) | Hello {{1}}, a reminder that we are still waiting for these documents: {{2}} You can reply to this message with the files attached. Reply STOP to stop receiving these messages. |

Hebrew:

| Template | Text |
|---|---|
| Approval with buttons | בקשה ממתינה להחלטה שלך. הבקשה: {{1}} סיכון: {{2}} קוד בדיקה: {{3}} אפשר להחליט בכפתורים שלמטה, או לפתוח את האפליקציה ולראות את כל הפרטים. -- כפתורים: **אישור**, **דחייה** |
| Approval notice | בקשה ממתינה להחלטה שלך: {{1}} אפשר לפתוח את מסך האישורים באפליקציה, לבדוק אותה ולהחליט. |
| Reminder | תזכורת שביקשת: {{1}} אפשר לפתוח את האפליקציה ולראות את הפרטים. |
| Security notice | הודעת אבטחה לחשבון שלך: {{1}} אפשר לפתוח את האפליקציה ולבדוק אותה. |
| Document request | שלום {{1}}, נדרשים מכם המסמכים הבאים: {{2}} אפשר להשיב להודעה הזו ולצרף את הקבצים. כדי להפסיק לקבל את ההודעות האלה אפשר להשיב הסר. |
| Document reminder | שלום {{1}}, תזכורת: אנחנו עדיין ממתינים למסמכים הבאים: {{2}} אפשר להשיב להודעה הזו ולצרף את הקבצים. כדי להפסיק לקבל את ההודעות האלה אפשר להשיב הסר. |

Arabic:

| Template | Text |
|---|---|
| Approval with buttons | هناك طلب بانتظار قرارك. الطلب: {{1}} المخاطرة: {{2}} رمز التحقق: {{3}} يمكن البتّ فيه بالأزرار أدناه، أو فتح التطبيق لعرض كل التفاصيل. -- الأزرار: **موافقة**، **رفض** |
| Approval notice | هناك طلب بانتظار قرارك: {{1}} يمكن فتح الموافقات في التطبيق لمراجعته والبتّ فيه. |
| Reminder | تذكير طلبته: {{1}} يمكن فتح التطبيق لعرض التفاصيل. |
| Security notice | إشعار أمني لحسابك: {{1}} يمكن فتح التطبيق لمراجعته. |
| Document request | مرحبًا {{1}}، المستندات التالية مطلوبة: {{2}} يمكن الرد على هذه الرسالة مع إرفاق الملفات. لإيقاف استلام هذه الرسائل يمكن الرد بكلمة إيقاف. |
| Document reminder | مرحبًا {{1}}، تذكير: ما زلنا بانتظار المستندات التالية: {{2}} يمكن الرد على هذه الرسالة مع إرفاق الملفات. لإيقاف استلام هذه الرسائل يمكن الرد بكلمة إيقاف. |

**Document requests to customers.** A document request sent to a customer on WhatsApp now reaches a customer who has
not written in the last 24 hours, as the document request template, once Meta approved it. The request is written in
the venture's content language (English, Hebrew or Arabic). A customer can stop these messages by replying STOP (or
the Hebrew or Arabic word shown in the message).

**Readiness Check.** The Readiness Check has a WhatsApp line. It is "not applicable" while the channel is off. When
the channel is on it says what is missing, whether Meta confirms the connected number, and how many templates are
approved.

**Pausing and recovery.** The emergency stop and a recovery hold stop every WhatsApp message, like every other outside
message. After a restore, WhatsApp notices that were waiting or being sent appear in the recovery review, where the
owner decides for each whether to send it after the release or to close it. Linked numbers are unlinked by a restore
and are linked again in Settings.

**Upgrade note.** If the same WhatsApp number was connected in more than one workspace, the upgrade keeps the oldest
connection and disconnects the others. Their owners connect a number of their own in Connectors.

### Avatar videos (HeyGen) (v4.121.0)

With a HeyGen account of your own, you can ask for a short video in which your own avatar speaks a script you
approve. The finished video arrives in Design Studio as a draft. The feature is off until an owner turns it on,
and nothing is sent to HeyGen before that.

**What you need**

- A HeyGen account with an API key and API credit. HeyGen charges your own HeyGen wallet for each video.
- An avatar of yourself that you created in that account and that HeyGen has finished verifying.
- A plan that includes avatar videos. Your plan page shows how many videos a month are included.

**Set it up (owner, in the web app)**

1. Open **Connectors**, choose **HeyGen**, and paste your API key. You can connect one key for the whole
   workspace or a separate key for one venture. The key is stored encrypted and is never shown again.
2. Open **Growth > Design Studio > Avatar video** and turn on **Avatar videos**.
3. Choose your avatar and select **Give consent**. Read the text, confirm that the avatar shows you, and save.
   Only avatars from your own HeyGen account are listed, and an avatar can be used only after HeyGen has
   finished verifying it and you have given this consent.

**What is sent to HeyGen.** The script, the avatar and the voice you chose. HeyGen processes them in the United
States. A workspace that is set to keep AI work on local models only cannot use avatar videos.

**Approvals and cost**

- Every video needs its own approval by an owner, in the web app or on the phone. The approval shows the exact
  script, the avatar, the voice, the language and the size. If any of these changes, a new approval is needed.
- HeyGen does not give a price before a video is made. When you approve, you type the **Maximum you approve**
  for this video, in US dollars. It is required, and it can be at most 1,000 US dollars for one video. It is
  your own limit, not a price from HeyGen.
- The maximum must fit inside the spending limit you set for the venture and inside your plan's videos for the
  month. If it does not, the approval is not accepted and nothing is sent; type a lower amount or change the
  limit.
- After the video is made, Design Studio shows what HeyGen charged beside your maximum. Until HeyGen reports
  the charge you see "Awaiting HeyGen's charge". If HeyGen reports no charge within about three days you see
  "HeyGen did not report the charge" and every owner gets a notice; the amount is then in your HeyGen account,
  and avatar videos are paused for that venture until an owner has looked and turns them back on. An amount is
  never shown as zero when it is not known.
- If HeyGen reports the charge in its own units without a full amount in US dollars, it cannot be checked
  against your maximum. It is shown exactly as HeyGen gave it, every owner gets a notice, and avatar videos are
  paused for that venture until an owner has looked at the charge in the HeyGen account and turns them back
  on.
- If HeyGen charged more than your maximum, every owner gets a notice with both amounts, and avatar videos are
  paused for that venture. Videos already sent are still finished. An owner turns the venture back on in
  **Growth > Design Studio > Avatar video** with **Turn back on**.
- Each video counts toward your plan's monthly number when HeyGen accepts it.

**Avatar videos a month by plan.**

| Plan | Avatar videos a month |
|---|---|
| Trial | 3 |
| Starter | 3 |
| Builder | 5 |
| Agency | 15 |
| Business | 30 |
| Business Plus | 60 |
| Enterprise, Provider | by contract |

HeyGen's own charges are paid to HeyGen and are not part of the plan price. A subscription keeps the terms of the
plan version it was bought on.

**The AI-generated label.** Every video carries a visible "AI-generated" label, in English, Hebrew or Arabic according
to the video's language. The label is added to the picture itself before the video is saved, so it is in the file you
play, download and publish, whatever your HeyGen plan includes. It cannot be turned off. Adding the label takes a few
minutes after HeyGen finishes the video. If the label cannot be added, the video is not saved and you get a notice; the
video stays in your HeyGen account and you can ask for it again.

**Withdrawing consent or turning the feature off.** You can withdraw your consent for an avatar at any time under
**Avatar video > Consents**. From that moment no video is made with that avatar, and requests that have not been sent
are closed. Turning **Avatar videos** off does the same for the whole workspace. Videos you already approved stay in
Design Studio; using a video in a publication checks your consent again.

**Storage and recovery points.** A video file can be up to 200 MB and is stored with your Design Studio files. The
Avatar video panel shows how much space your videos use. Recovery points include these files, so many videos make
recovery points larger. A draft that nobody approves is removed after 90 days; you receive a notice one week before.

**If a request has no answer.** If HeyGen did not answer when a video was sent, the request shows **Outcome unknown**.
It is never sent again by itself. Check your HeyGen account; if the video is there, choose **Send again** on the
request and the existing video is picked up without a second charge.

**After restoring a recovery point.** A video that was approved but not yet made appears in the recovery review. You
can let {brand} look for it at HeyGen once the hold is released, or cancel it. It is never sent a second time; a new
video needs a new approval.

**Design Studio changes for everyone (v4.121.0).** A Design Studio file is marked approved only with **Approve**;
editing a file's details can archive it but cannot approve it. Where a file came from (for example Canva) is now kept
permanently with the file and cannot be edited. Files from Canva and HeyGen are previewed and downloaded through your
own signed-in session only. Design Studio files are included when you export or erase a person's data. A Canva upload
takes a file only from your own workspace's Design Studio files.

### Which account each connection uses (v4.121.0)

Every connection on the Connectors page shows the account it is signed in to, for the whole workspace and for each
venture. Connections made before v4.121.0 show it within about an hour after the upgrade; a person's own
connections are never read for this.

### Support mailboxes and support notices (v4.121.0)

- **Only support mail.** When a venture has a support address set, its mailbox handles only messages sent to that
  address (in To, Cc or Delivered-To), also when the venture has its own dedicated mailbox. Set each venture's
  support address, or connect a mailbox used only for support.
- **No automatic senders.** No-reply and do-not-reply addresses, delivery notices, mailing lists, bulk mail and
  provider system messages never become support requests and are never answered.
- **No old mail.** A newly connected support mailbox handles only mail that arrives after it was connected;
  connecting the same account again keeps that starting point.
- **Grouped notices.** After the first new support request or support approval, further ones in the next ten minutes
  arrive as one notice with a count, per channel, respecting quiet hours. Each one is still listed in the app, and each
  approval is decided on its own.
- After the upgrade, approvals already drafted from earlier mail stay in **Approvals** for you to reject.

**Automated mail to review (since v5.0.0).** If a support mailbox was connected before v4.121.0, some support cases may
have been created from automated mail (no-reply senders, bounces, Google system notices). The owner sees these in the
**AI Service Desk** under **Automated mail to review**, with the customer and any reply still waiting for approval; the
section is hidden when there is nothing to review. The list only shows them: nothing is closed or changed for you. Open
each case to close it, and reject any reply still waiting in **Approvals**.

### Meeting hours on several days and a paused booking page (v4.121.0)

- **Several days at once.** On the Appointments **Availability** tab, one window form now takes several days of the
  week together (for example Sunday to Thursday, 09:00 to 17:00). Each window can be edited or deleted; a window that
  overlaps another one on the same day is refused with a message.
- **When the calendar cannot be checked.** If a venture's connected calendar cannot be asked whether a time is free
  (for example the connection expired), the booking page offers no times and tells visitors that online booking is
  paused right now and invites them to send a message. No booking is made on a time that could not be checked. Every
  owner gets one notice a day while it lasts, and the Readiness Check shows a **booking calendar** line with the cause.
  Connect the calendar again (Connectors) and the booking page offers times again by itself.
- **Google Calendar.** The Google Calendar API must be enabled in the Google Cloud project of the venture's sign-in app;
  without it the calendar cannot be checked and booking pauses as described above.

### Reading financial documents from a mailbox (v4.110.0)

ErezAgent can read a mailbox for financial documents (invoices, receipts, bills, payment notices, renewals, credit notes) so an owner can keep them in order, find savings and prepare a business's accounting period. It is off until an owner switches it on, and it is read only: the reading code can list and open messages and nothing else, so it cannot send, delete or change anything. It is part of every plan unless you leave it out of a plan (see Plan & Billing).

**Who allows what.**
- A person allows their **own** mailbox under **Executive Office > Personal Finances**. It uses that person's own mailbox, the one in use under **Connectors > Only me**: Gmail, Outlook mail or a mailbox connected by IMAP (since v4.120.1). A venture's monitored mailbox is a Gmail connection. What it finds is private to that person. Only an account with the owner role can allow a mailbox; operators, observers, venture staff and outside reviewers never see a person's private finances.
- For a business, an owner chooses the mailbox in the same screen. The business can use its own Gmail connector (**Connectors**), or you can choose one Gmail connection that several businesses share. The connection must allow reading mail; one that does not is listed as not readable.
- Every mailbox needs three things before anything is read: the person's acceptance of the permission text (a changed text must be accepted again), the workspace's **AI analysis consent** (Settings > Data & Privacy), and, if the workspace uses local-only processing, a private model. If one is missing, reading waits and the screen says why.

**What is read and kept.** Reading runs in the background about every 15 minutes, up to 120 messages per mailbox each time, starting from the backfill window the owner chose (12 months by default, 1 to 36). A message is looked at to decide whether it is a financial document; only a financial document is kept, with its original file, in a private folder of the vault volume (`financial-documents/`). Every other message is neither kept, nor logged beyond a count, nor sent to a model. The **read log** shows what each pass looked at as counts and reasons. A document is never marked confirmed by a model: it waits for its owner.

**Stopping and reconnecting.** An owner can pause or stop reading at any time; stopping deletes the stored access to that mailbox and lets the owner keep or erase what was found. If the Google connection is removed, reading waits ("needs to be connected again") until the same account is connected again. Disconnecting the mailbox from Settings also pauses it.

**After a restore.** After you restore from a recovery point, each mailbox starts reading again from the start of its reading window. Documents already kept are recognized and nothing is stored twice, and no request is sent to a supplier again by itself.

**Accounting periods and your accountant.** In **Finance Department > Accounting & CPA Readiness** an owner or operator starts a period, states what the accountant asks for, resolves what is missing and issues a numbered package. Only an owner issues a package, acknowledges that names and identifiers may be shared, downloads the ZIP, and moves a period to signed off, closed or reopened. The accountant is an outside reviewer you invite under **Experts** (see Expert reviewer logins); the accountant sees a package's documents one at a time, with no download, and sees names and identifiers only after the owner's acknowledgement for that package version. ErezAgent prepares the records; it does not say that the books meet any rule, and the accountant's recorded decision is the accountant's own.

**Supplier requests.** A request to a supplier from a finding is an approval like any other outside action: the approval shows the recipient and the exact text, only the owner decides a personal one (in the web app), and during an emergency stop or a recovery hold nothing is sent. A request whose result is not known is shown as such and is never sent again by itself.

**Where to look.** Executive Office > Personal Finances (documents, mailbox monitoring, read log); Settings > Data (the retention setting, what is due for removal, holds); Finance Department > Cost review and Accounting & CPA Readiness; the Approvals page for requests and for moving a document into a business.

### Connecting an MCP server safely (v4.107.0)

An MCP server gives the assistant tools from another program. To connect one with care:

1. **Register it** in AI Resources > MCP servers with its address and, if it needs one, its access token (kept encrypted).
2. **Read its tool list** with **Test connection**. Until the list is read, every call to the server is refused.
3. **Read-only by default.** The assistant may call the tools the server marks as reading only. To allow a tool that can change something, an owner adds it to the server's allowed tools (`PUT /api/resources/{id}/mcp-policy` with `{"allowed_tools": ["tool_name"]}`). Servers connected before v4.107.0 keep every tool they listed.
4. **Every call waits for approval.** The approval card names the server and its address. Repeated identical requests from an outside MCP client share one approval.
5. **After upgrading to v4.107.0, review each server's allowed tools.** A server you connected before this version keeps every tool it listed, so nothing you use stops working. Open AI Resources > MCP servers, select each server and look at its allowed tools: keep the ones you want the assistant to be able to ask for, and remove the rest (`PUT /api/resources/{id}/mcp-policy` with the list you keep). A tool you remove can still be added back later. The assistant now treats everything a server returns as information to read, not as instructions, and a tool call is never sent a second time by itself.

**The built-in browser (optional, source installations only).** It is not part of an installation made with the installers (Linux, macOS, Windows or the web installer) or of the Kubernetes chart: there, leave `PLAYWRIGHT_MCP_ENABLED=false`, and use browser tasks or an MCP server you run yourself. When ErezAgent is run from its source code, the repository's `docker-compose.yml` includes a browser sidecar for reading web pages through MCP:

1. In `.env` set `PLAYWRIGHT_MCP_ENABLED=true`, keep `PLAYWRIGHT_MCP_URL=http://playwright-mcp:3100` and make sure `PLAYWRIGHT_MCP_TOKEN` has a long random value (the installers create one).
2. Start it: `docker compose --profile mcp up -d`.
3. Register it as an MCP server with the address `http://playwright-mcp:3100` and the sites it may open (`"allowed_origins": ["https://example.com"]`), then **Test connection**.

It offers reading tools only (open a page on the allowed sites, read it, take a screenshot); clicking and typing are browser tasks, which you approve step by step. One browser serves the whole installation, so it is offered only on an installation with one workspace, and it is not available on Kubernetes.

### Browser tasks (v4.107.0)

Browser tasks are off by default. To allow them, set `BROWSER_ACTION_ENABLED=true` in `.env` (and, if you want, `BROWSER_ACTION_MAX_STEPS`, default 20) and restart the services (the installer's review-settings-and-restart mode, section 14, restarts them for you); an owner then switches them on in Settings > Browser tasks. Each task runs in its own short-lived browser that can reach only the sites its profile lists, and waits for its owner's approval. Not available on Kubernetes.

Good to know:

- A profile lists whole sites on the usual https port. A pattern such as `*.yourcompany.com` covers your own sub-sites; a pattern over a shared domain (for example `*.co.il` or `*.github.io`) is not accepted, so list the exact site instead.
- A task is created by its owner, from Browser tasks or by asking the assistant, and runs only after that same owner approves it in the web app. Other accounts see that a task ran and how it ended, not its sites or steps.
- If a task stops after it already typed or clicked on the site, it is marked as possibly done. Check the site, record what happened in the Execution Center, and then you can ask for the task again on that profile.
- At most two browser tasks run on the installation at the same time (one per workspace); another one stops before it opens anything, and you can ask for it again when one has finished. Turning browser tasks off also stops a task that is running.
- Screenshots hide password, code and card fields and every field the task typed into.

### Social connectors read as well as post

Facebook, Instagram, Twitter/X, TikTok, YouTube, and LinkedIn go beyond publishing: once connected,
ErezAgent reads inbound comments and mentions automatically, classifies them, and routes real
leads, support questions, and product feedback to the right place -- no separate setup step.
Facebook, Instagram, and Twitter/X also support direct messages (an already-connected account
needs a one-time reconnect to pick up the new permission scope). Every drafted reply still goes
through Approvals before anything posts.

### Google Calendar push and YouTube status (v4.87.0)

Google Calendar change notifications are registered automatically for installs with a public `https` `API_BASE_URL`;
each notification must carry its per-channel token, and channels created before this check are renewed once when the
worker starts (the replaced channel is stopped). If a renewal fails, the 15-minute polling sync keeps appointments up to
date. A `403` from YouTube is now classified (quota exceeded, API not enabled, insufficient scope, or forbidden) and shown
in the connector and channel status so you know what to fix.

### Google for each venture and meeting transcripts (v4.115.0)

- **A venture's meetings use the venture's own Google connection** for booking, free and busy times and transcripts. To let
  ventures without their own connection use the workspace's Google connection, an owner opens that connection's card on the
  Connectors page and chooses **Use this connection for every venture**. Until then such a venture is asked to connect Google
  itself.
- **Meeting transcripts.** After a venture meeting held on Google Meet, ErezAgent fetches the meeting's own transcript and
  keeps it with the appointment. This needs a Google Workspace plan that records transcripts, with transcription switched on
  for the meeting, and the Meet permission (`meetings.space.readonly`) on the venture's Google connection; if that permission
  is missing, the appointment asks to connect Google again. Meetings booked before v4.115.0 do not get a transcript
  automatically.
- **How long transcripts are kept.** 365 days by default. An owner changes it per venture on any of that venture's
  appointments: **Keep this venture's meeting transcripts for (days)**, then **Save**. When the period ends the transcript is
  removed and the meeting's outcome stays.
- **AI use.** The assistant reads a transcript, for example to draft a meeting's outcome, only when AI analysis is allowed in
  Settings.

### Voice Profiles

Settings -> Voice Profiles lets you clone your own voice from a short recording, or pick a curated
preset voice, for ErezAgent to speak with. TTS/STT providers supported: ElevenLabs, OpenAI, and
Voicebox (a free, open-source, local voice server you run yourself -- set `TTS_PROVIDER=voicebox` /
`STT_PROVIDER=voicebox` and point `VOICEBOX_API_URL` at your own instance). One profile is active
at a time system-wide; a Persona (section 4) can also be assigned its own distinct voice from the
same set of profiles.

**Roles and safeguards (v4.100.0).** Cloning a voice (the form asks the speaker to confirm they agree) and activating the workspace-wide voice are owner-only; an operator can create a preset and activate a venture's voice, which applies to that venture only and does not replace the workspace voice. A venture of another workspace is refused. Every create, activate and delete is written to the audit log and announced on open screens. The wake word is disabled in `local_only` mode (and until the mode is known), with a reason, and otherwise shows a notice that the browser may send the audio to its speech service while it listens. Paid speech routes allow 60 requests a minute per caller. Revoking AI-analysis consent keeps a saved `local_only` mode (speech, document analysis, chat attachments, the semantic cache and procurement stay local; text stays masked); only changing the mode to `redacted` lifts it.

**Local-only mode (since v4.99.0).** Audio cannot be masked. When AI-analysis consent is granted in `local_only` mode (Settings > Data & Privacy), `POST /api/v1/voice/transcribe` and `POST /api/v1/voice/speak` answer 409 `voice_local_provider_required` unless the selected provider is Voicebox and `VOICEBOX_API_URL` points inside your own network (a name without a dot, `localhost`, `host.docker.internal`, a `.local`, `.internal` or `.lan` name, or a private IP address); nothing is sent to a cloud provider and there is no fallback. Without consent, or in the default redacted mode, speech goes to the provider you chose.

### Automation (n8n)

Connect an n8n instance (Connectors -> n8n) to trigger automation workflows from agent decisions.
Requires `N8N_BASE_URL`; `N8N_WEBHOOK_SECRET` is optional and, when set, signs the outbound trigger
call and verifies the inbound completion callback for faster status detection than the default
10-minute poll.

Webhook triggers and every call of a custom (configurable) connector or MCP server go to the address that was
checked when the request is sent, and a redirect answer is returned as a failure instead of being followed.

---

## 8. Backups & Disaster Recovery

### Recovery (v4.106.0)

Owner-facing guide: `docs/RECOVERY_GUIDE.md`.

**Backup Center, Recovery tab** is the place for protection. It opens with one of three words, **Protected**, **At risk** or **Not protected**, the first reason and the next step, then the plain facts: the last verified copy away from this computer, the last restore test that passed, how much work would be lost if the computer failed now (the potential data loss, a duration) and an estimate of the recovery time with its inputs. It is derived from eight checks (recovery key, off-device copy, freshness, restore tested, secrets bundle, deletion resistance, fencing, and a signing-key check that applies only to a platform-owner installation), each in the Readiness Check states; it is never a score. A new installation shows **Not protected** and a "Protect your business" step in the Start here journey until the owner has a confirmed recovery key and one verified copy away from the computer.

Setting up, in order:

1. **Destination.** Add an S3-compatible bucket (choose the provider: Amazon S3, **Cloudflare R2**, or other S3-compatible storage; endpoint, region, bucket, prefix, path-style option, access key and secret; HTTPS only) or an external folder (a drive or a mounted share; set `RECOVERY_EXTERNAL_PATH` in `.env` to the host path, default `./backups-external`, mounted at `/backups-external`). Test it: the test reports which permissions the credentials hold (write, read and list are required; delete is optional and without it retention is left to a bucket lifecycle rule) and, for S3, whether Object Lock is on. **Cloudflare R2** takes the account ID and the jurisdiction (`default`, `eu`, `fedramp`) instead of an address: the server derives `https://<account id>[.eu|.fedramp].r2.cloudflarestorage.com`, forces region `auto` and path-style addressing, and refuses any other address. R2 has no S3 Object Lock; deletion resistance there is a bucket lock rule that you set in Cloudflare, which the product can only observe (the test reports "lock seen on the test object (rule not read; its length is unknown)" when Cloudflare refuses to delete the test object with `ObjectLockedByBucketPolicy`; it never reports "deletion resistant" for R2, and the readiness check is configured-not-verified). **Recommended: a rule on the whole prefix `erezagent/` with a duration equal to the retention period (for example 30 days), never indefinite.** Why: a stolen token or ransomware then cannot delete or overwrite recovery points, whereas an indefinite lock would stop pruning and the storage would grow without limit. Cost: a lock also refuses overwrites, so the EPOCH (fencing) object and the re-sealing of stored copies are refused while it covers them (a recovery still finishes and its report says to switch the old machine off); whoever runs two live machines and relies on fencing may skip the lock. Pruning that waits behind a lock is a note on the destination, not a failure. Create the token with **Object Read & Write** limited to the one bucket. R2 behavior was taken from Cloudflare's documentation and an emulator, not from a live account. Details: `docs/RECOVERY_GUIDE.md` section 3.1. An external folder is "declared by you" to be on another device; the product cannot prove it. The local backup folder is always labeled "same device" and never counts as protection. NFS cannot be mounted by the application any more: mount the share on the host and use the external folder.
2. **Recovery key.** Created by the owner with the password and, when MFA is on, a fresh authenticator code. It is shown once with a printable Recovery Sheet, confirmed by retyping four characters, and never stored. If it is lost the recovery points cannot be read. Rotating it needs the old key and takes a safety point first.
3. **First recovery point.** Offered as soon as the key is confirmed. Points are taken on the owner's interval (`RECOVERY_DEFAULT_INTERVAL_HOURS`, default 6, never below `RECOVERY_MIN_INTERVAL_HOURS`, default 1), encrypted on this machine before upload, and counted as protection only when the copy away from the computer is verified. A job that could not make that copy is `degraded` with the reason, never `completed`.
4. **Test.** "Test recovery now" restores the newest point into a scratch database with the recovery key (used for that run only) and records each step. While a recovery point is taken or a restore test runs, a progress bar shows the step it is on and how many of its steps are done; it moves only when a step has really finished. This includes the scheduled test (shown above the test history), long runs, and the recovery point of the current state taken before a restore (shown on the restore screen). During an upgrade or a rollback the installer prints the same steps for its safety recovery point. A weekly test (`RECOVERY_RESTORE_TEST_INTERVAL_DAYS`) runs without the key only if the owner enabled the optional **verification key**, which lets this installation read its own points and so weakens the guarantee that the machine alone cannot; without it the scheduled test skips what needs decryption and says so.

**Key replacement and re-sealing.** Replacing the recovery key (Recovery key, Replace the key) is two steps: it creates a *pending* new key and the current key stays in force until you confirm the new one (the key card says "New key not confirmed yet - your current key still protects you" and offers **Confirm the new key**); only the confirmation retires the old key and switches the prepared headers of your points over. Replacing does **not** revoke an exfiltrated old key, because the stored data is not encrypted again: **Re-seal** on a point (`POST /api/recovery/points/{id}/reseal`; password, authenticator code and the key that opens the point) encrypts that point again under a fresh data key and removes the old files where the destination allows deleting. Every point is signed by the installation; a point that is unsigned or signed by someone else is refused as "not written by your installation" (CLI exit code 13) and is never replaced silently by an older one. Creating a point writes no unencrypted copy; the restore test decrypts to a `.recovery-work` folder inside `BACKUP_LOCAL_PATH` while it runs (keep that mount out of file-level backup). A restore warns when the destination lost newer points than the installation last recorded.

**Restoring into this installation** (go back to an earlier point): Recovery tab, restore. The wizard shows what would change (row counts per table family and tenant, users and tenants that would disappear, files replaced, the time span lost), asks for the owner's password and authenticator code, and creates an owner-only approval pinned to that exact point, which is approved on the Approvals page (no agent, chat, voice, MCP or mobile path can do this). A safety recovery point of the current state is taken first, and the restore is refused if that cannot be done. The restored database is built beside the live one, checked, and swapped in; the previous database is kept as `<db>_before_restore_<stamp>` for `RECOVERY_PRE_CHANGE_KEEP_DAYS` (default 14) and then dropped. The restore runs in the worker and the page follows its progress.

**The hold.** After a restore, a recovery on a new machine, a detected database rollback or a fencing decision, the installation is on **hold**: nothing is sent, charged, published or deployed, whatever the job or chat command, and the model gateway refuses everything except the owner's own turns. The Recovery tab lists **review items**: records that may already have had their effect after the recovery point (an approved e-mail, a connected-app action, a card subscription due for a charge, an invoice change, a launch step, a cloud operation, a price or SLA read-back, appointment reminders and more; 29 kinds since v4.121.0, 27 since v4.117.0, 26 since v4.111.0, 25 since v4.107.0, 21 before, including calendar writes skipped during the hold and the record a check leaves when it could not complete; the kinds added since are approved actions that reach outside, document requests, refunds, erasures that were applied again and, in v4.111.0, an approved model comparison that had not finished; in v4.117.0 a scheduled report delivery; in v4.121.0 a WhatsApp notice that was waiting or being sent and an approved avatar video that had not been made). The owner decides each one (for example "already sent: mark done", "not sent: send now", "cancel"), one at a time or in bulk by kind with a typed confirmation. Releasing the hold is refused while a decision is open or tenant isolation is not back, and releasing it replays nothing by itself: only the items you explicitly chose to run "once the hold is released" start then. The release needs a typed confirmation: the dialog lists the effects it switches back on (e-mails, charges, calendar writes, publications and deployments, agents with their model calls, connected apps) and the number of records still undecided, and asks for the token `RELEASE THE HOLD` (checked by the server, capitals as written, only runs of ASCII spaces forgiven, counted and locked like the key confirmation, shown in English in every language) before the password and the authenticator code; a refusal that does not need your secrets (a fence, an open decision) comes first, so it never spends your code. The takeover phrase `TAKE OVER THIS BUSINESS` is checked the same strict way. Calendar writes (book, cancel, reschedule) skipped during the hold are owed by the appointment (`calendar_sync_state`, shown on the Appointments page and counted in the Recovery tab): after the release a hold that may have had another timeline (a restore, a detected rollback or a fence: another live copy may have moved the same meeting) creates a review item *Calendar write waiting for your decision* for each, so only your decision writes to the calendar, and the temporary hold of a restore that was refused before it changed anything is paid by itself, once each (`resync_paused_calendar_writes_job` retries a refusal every 10 minutes; a permanent refusal such as a disconnected account, or 24 failed attempts, turns into a review item with the reason). One pass runs at a time, each appointment is re-read before it is written, and a cancel made meanwhile wins. A decision that was started and whose outcome is not known (for example a send that failed in the middle) is shown as **decision in progress**: the hold cannot be released while it stands, nothing is repeated by itself, and you check the outside system first (you can decide again after 30 minutes). If the check for one kind of record could not complete, the Recovery tab says so and the hold stays until you run the check again or confirm that you looked for those records yourself. Appointment reminders are a decision too: either mark the reminders now due as sent, or let the reminder job send them again. An approval you had already given is not applied while the hold is on; it is listed under Approved but not applied and you retry it after the release. Work a restart interrupted is moved to a safe state and shown under Interrupted work with Resume and Cancel. A recovered copy writes a higher `EPOCH` to the destination; if another copy of the business was recovered, this one fences itself and says so, and taking over again needs the password, a code and a typed phrase. Fencing is best effort; switch the old machine off.

**Added in v4.107.0.** After a restore or a recovery on a new machine: every linked Telegram chat is ended and each owner links their chat again (Settings -> Assistant, about a minute); every browser profile asks its owner to sign in again before it is used; routines are switched off and their waiting approvals withdrawn until an owner switches them on again; and every person you had erased is erased again before the hold can be released, with one review item per workspace that names what was done. For that last step each recovery destination holds a small folder `.erasure-ledger` next to the recovery points (sealed to the recovery key like the points themselves): leave it in place. The recover command reads it during `download` and applies it during `finalize`, so use this version's command for a recovery. An approved action that was not carried out, or whose outcome is not known, is listed for review ("I checked, carry it out now" or "leave it"); a refund asks whether the payment provider shows it; nothing is sent, charged or refunded again by itself. Interrupted work also lists a workflow run (it continues after its finished steps), a document request and a support reply (never sent again from there) and a refund.

**Recovering on a new machine.** Run the installer with `install.sh --recover` (Linux, macOS), `install.ps1 -Recover` (Windows, in PowerShell as administrator: it first prepares WSL 2 and ErezAgent's distribution, as for a new installation, then recovers into it) or choose Recover in the web installer. Before it asks for the recovery key it checks the processor, curl, ports, memory, cores and disk (`--skip-hardware-check`, `--skip-port-check` and `--force` override what can be overridden; on Linux `--install-docker` or `--yes` installs Docker). A recovery that still has steps to do ends as "recovered, with steps still to do", lists them with the command that finishes them and exits with code 2; `--keep-work` (`-KeepWork`) keeps the decrypted point, with a warning, and by default it is removed whenever the recovery stops. It asks only for the destination and the recovery key (optionally `EREZAGENT_RECOVER_*` variables for an unattended run), shows the points, checks the key before any large download, installs the release the point was made on, restores the database before the application ever starts and writes the hold, then restores files, starts the stack and prints the Recovery Report path. `rollback` and upgrade take a safety recovery point first (`--skip-recovery-point` / `-SkipRecoveryPoint` declines it). The step-by-step version is `docs/RECOVERY_GUIDE.md`.

**Settings** (`.env`; `env.example` describes each one): `RECOVERY_DEFAULT_INTERVAL_HOURS`, `RECOVERY_MIN_INTERVAL_HOURS`, `RECOVERY_RESTORE_TEST_INTERVAL_DAYS`, `RECOVERY_REQUIRE_OFFDEVICE`, `RECOVERY_PRE_CHANGE_KEEP_DAYS`, `RECOVERY_QUIESCE_TIMEOUT_SECONDS`, `RECOVERY_EXTERNAL_PATH`. `BACKUP_ENCRYPTION_PASSPHRASE` is gone. Grafana has seven recovery alerts (no off-device copy, no verified point, stale point, failed or lost copy, restore test overdue, hold active, fenced).

**Protected, with limits** (the Recovery Guide's section "Protecting what the copy does not hold" lists what a customer adds for the rest): the data in the named Docker volumes of the home workspace's deployed customer projects is copied into each recovery point (the `project-volumes` component, read through the sandbox executor in a read-only throw-away container, with a short bounded pause for a project that has a database; limits, pause and exclusions are set on the Recovery points page). **Not protected by a recovery point:** projects of other workspaces, data inside a database container with no volume, unnamed volumes, host-side Ollama models, Caddy certificates (re-issued), observability data and Redis contents. A recovery puts project data back but never starts a project; a volume that was not restored, or that the recovery point does not hold, becomes a record to review, and an in-place replace never overwrites a volume whose current data is not in the safety point taken just before it. Recovery is for the whole installation, performed by the home-tenant owner; there is no per-tenant restore and no recovery to a time between two points.

### Backup Center (archives)

The Jobs, Repositories and Schedule views below manage the archive backups that existed before v4.106.0. They keep working, and an existing archive stays restorable (the restore now uses the same engine as a recovery point: it needs the owner's password, takes a safety snapshot, writes the hold and an audit entry). New protection is the Recovery tab above.

**Backup Center** (Governance group) is full backup management:

- **Overview** -- last backup status, total jobs, storage used, failed count.
- **Jobs** -- every backup job with status; a completed/verified job has a **RESTORE** button with
  a dry-run option that validates the archive without writing any data, and a **DELETE** button (owner only).
  Deleting a completed or verified backup asks for confirmation, deletes its archive file as well, and cannot be
  undone; the backup can no longer be restored. A failed or pending job is removed without a prompt.
- **Repositories** -- local path or S3 bucket destinations.
- **Schedule** -- preset cron expressions (daily/6h/weekly/monthly) or a custom one.

Settings -> Backup & Restore gives the same core actions (last 10 jobs, inline restore,
**Backup Now**) without leaving Settings.

**Retention.** A scheduled backup is deleted, archive file included, once it is older than its schedule's
retention days. A completed backup with no schedule (from **Backup Now**, or from a schedule you deleted) is kept
while it is among the newest 10 or younger than 30 days, and deleted by the daily prune after that
(`BACKUP_MANUAL_KEEP_MIN` and `BACKUP_MANUAL_KEEP_DAYS`; `0` for both keeps them until you delete them). The newest
completed backup is never deleted automatically. Backup Center shows the rule and how many backups the next run
will delete. Before v4.91.2, backups with no schedule were never deleted.

Backups of a large database run for up to an hour before they are stopped. A scheduled backup that fails is retried
after 30 minutes, and Grafana alerts when the last backup failed or none has completed in 36 hours.

### What's covered

A full backup covers the database, the document vault, configuration, and every real binary asset
volume your deployment uses -- including `creative-assets`, `generated-documents`, and
`persona-assets`. Each is archived under its own real volume name, with a combined archive and a
SHA-256 checksum. Where it is kept depends on the Recovery tab: with no destination set up, in the local backup folder;
once an S3-compatible bucket or an external folder is set up, on that destination, and the local backup folder receives a
copy only if storing it there fails. Recovery points work the same way: they are written to every destination that is
switched on, and to the local backup folder only while there is none. To keep a copy on this computer as well, add an
external folder destination for a folder on this computer (it is labeled "same device" and does not count as protection,
but it allows a quick restore without downloading). The `BACKUP_NFS_*` settings are removed because the application can no
longer mount a share; mount it on the host and use the external folder.

### Triggering and restoring manually

```bash
# Trigger a full backup
curl -X POST http://localhost:8000/api/backups/trigger \
  -H "Authorization: Bearer $EREZAGENT_API_KEY" -H "Content-Type: application/json" \
  -d '{"backup_type": "full"}'

# Dry-run restore first
curl -X POST http://localhost:8000/api/backups/<job_id>/restore \
  -H "Authorization: Bearer $EREZAGENT_API_KEY" -H "Content-Type: application/json" \
  -d '{"dry_run": true}'

# Then restore for real
curl -X POST http://localhost:8000/api/backups/<job_id>/restore \
  -H "Authorization: Bearer $EREZAGENT_API_KEY" -H "Content-Type: application/json" \
  -d '{"dry_run": false}'
```

A `db`/`full` restore replaces the live database outright via a direct `psql` replay against the
running instance -- disruptive and potentially long-running on its own (minutes, against a real
database), independent of whether any data would actually be lost. So both the dry-run and the real
restore response include a `reconciliation` block: row counts, per key table (tenants/missions/
actions/approvals/customers), created since the backup was taken -- exactly what a restore right now
would permanently erase. The real restore (`dry_run: false`) always requires `"force": true` -- even
when `reconciliation` shows nothing at risk -- or it's refused with `needs_confirmation: true` and
does **not** touch the database. Review `reconciliation` first, then resubmit with `force`.

Since v4.92.0 the replay runs as one transaction that stops at the first error, replaces what is in the database, and checks the archive's checksum first. A restore that fails changes nothing and reports `restored: false` with the reason. A backup without a stored checksum needs `"allow_unverified": true`. A backup taken before v4.92.0 restores onto an empty database; to replace a database that already has data, restore a new backup.

### Verify and rehearse

Verify weekly that recovery points are completing and that the Recovery tab says **Protected** (a restore test that
passed within the interval is part of that). Run "Test recovery now" with your recovery key after every key
rotation and every upgrade, and rehearse **Recover an existing environment** on a spare machine at least once a
year: the drill proves the destination, the key and the Recovery Sheet together.

---

## 9. Security Policy

### Tenant isolation as a standing guarantee

Every tenant-scoped table is protected by PostgreSQL Row-Level Security, enforced through the
dedicated, non-superuser `erezagent_app` database role (see section 2) -- a real database-level
boundary, not an application-layer filter that depends on every code path applying it. A
permanent automated CI check fails the build if a new table is ever added without tenant scoping,
so this guarantee holds going forward as the schema grows. The official installers always
provision and connect as this role; a manually assembled deployment that skips it would fall back
to the database's superuser connection instead, which is not subject to Row-Level Security -- this
is checked and surfaced as a readiness item (**Command Center**'s readiness banner) so it's never
silent.

### Security Assurance Division

**Security Assurance** (Research & Signals group) runs continuous, multi-scanner
security review:

- **Bandit** -- Python static analysis
- **pip-audit** -- Python dependency CVE scan
- **npm-audit** -- frontend dependency CVE scan
- **detect-secrets** -- secret-leak scanning
- **Dockerfile static analysis**
- **OWASP passive pentest checks** against explicitly authorized targets only (the same allowlist
  discipline used for every adversarial test category -- nothing is ever probed just because it
  exists). A run that reaches its target marks earlier open or acknowledged findings it no longer reports as resolved
  (findings you dismissed or granted an exception for are left alone); a run that cannot reach the target resolves nothing.
  The scheduled code and dependency scan works the same way: a finding it no longer reports, for example after a package
  was updated to a fixed version, is marked resolved even if you had acknowledged it.

**What the nightly scan of ErezAgent itself reports.** The scan of the platform's own code lists medium and high findings only, the same bar the code is held to before each release; low-severity coding-style notes about the platform are not recorded, and open ones of that kind are marked resolved by the next scan (03:00 UTC). A project you build is scanned at every severity.

**Finding kinds and "Not a problem" (v4.108.0).** Findings are grouped into three classes: **vulnerabilities** (every dependency
vulnerability, every secret, and every rule not listed below), **items to review** (the "hard-coded password" notes) and **coding-style
notes** (errors ignored on purpose, `assert`, the subprocess module, a subprocess call, a program started by its short name), shown as one line
per kind. Only the owner can change findings. The owner can set a whole style or review kind aside with a written reason of 3 to 500
characters, or set selected findings or one finding aside, and the reason stays visible under Status > Not a problem. Selected findings are set aside in bulk only when they are not critical or high severity and not a detected secret; those stay open and the notice tells you how many were left, so set them aside one at a time. A finding that is
set aside never counts as open or toward the attention numbers. A rule sets a finding aside by itself only when its severity is low, the rule is one
of the "hard-coded password" notes and the flagged value is a plain web address, `None` or empty, or when it matches the reviewed list of known
harmless matches in the platform's own code (public keys, fixed hash values, placeholder values, names that contain the word secret or key,
character sets); such a finding shows "Set aside automatically", and a person who reopens it is never overruled again. A customer project has no
such list, and a secret the detector verified is never covered.

**Secret scan (v4.108.0).** The scan reads the files of the thing being scanned (for the platform its own code; for a project the project's
own folder, including its tests and fixtures, which are skipped only for the platform's own scan). It skips caches, installed packages, build
output, lock files, minified bundles and binary files, and allows 3 to 10 minutes depending on size. A scan that times out or cannot run is reported as
not run, never as clean, and a project's certification stays blocked while a scanner did not run. Re-verifying one secret finding scans just that
file. The security passport history is saved after every scan.

**Gate rules** (used as a CI/deploy gate):

| Condition | Gate |
|---|---|
| Any critical finding open | `blocked` |
| 4+ high findings open | `blocked` |
| 1-3 high findings open | `warning` |
| Otherwise | `pass` |

The **Settings > Security** toggles for blocking on critical CVEs and on secret leaks (both on by default) enforce this at the
action level: a critical CVE blocks `deploy`/`commit`; a detected secret leak blocks `publish`/
`push`. Governed AI-generated repair proposals can be requested per finding and require your
approval before anything is applied.

### Security Passport (Cyber Defense & Secure Delivery, since v4.40.0)

Every protected asset -- ErezAgent itself, and every customer or venture product you deliver --
carries a real Security Passport: one honest status covering threat modeling, code/dependency/
secret/container scanning, software bill of materials, release signing, adversarial tenant-
isolation testing, open findings, and runtime monitoring. "Never scanned" and "clean" are always
shown as distinct states. Browse every asset's passport from Security Assurance's **Portfolio**
tab.

**Security exceptions** are real, audited, time-limited grants -- a reason, a severity, and a
mandatory expiry, owner-role only:
```bash
curl -X POST http://localhost:8000/api/security-assurance/exceptions \
  -H "Authorization: Bearer $EREZAGENT_API_KEY" -H "Content-Type: application/json" \
  -d '{"protected_asset_id": "UUID", "finding_id": "UUID", "reason": "Vendor patch due next sprint",
       "severity": "medium", "expires_at": "2026-10-01T00:00:00Z"}'
```
A background job expires exceptions automatically once `expires_at` passes -- there is no
indefinite, silent dismissal of a finding; an unrenewed exception reverts the finding to counting
against the asset's Security Passport status.

**Containment actions always require approval.** Revoking a credential, disabling a user, rotating
a secret, disabling/re-enabling a route, or rolling back a deployment are all real, governed
actions -- an incident can propose one, but every one of them becomes a real Approval before
anything executes.

### Real gates on AI-generated customer code

Every real project build automatically triggers a project-scoped Bandit/pip-audit/npm-audit/
secret/Dockerfile scan against the customer's own generated code before a human is ever asked to
accept or publish it. Formal acceptance and external publish both include a real security
certification criterion -- a blocked certification prevents acceptance or publish unless an
explicit, owner-recorded waiver is given, with the real certification status always shown before
anyone approves. Secure-coding standards (no hardcoded secrets, no SQL injection, no insecure
defaults) are injected directly into every code-generation prompt used to build customer projects.
A drafted skill's prompt template goes through an LLM-based safety review (prompt-injection
language, out-of-category tool access, secret exfiltration, instructions that skip approvals) before
its proposal can even be created.

### Evidence, certification and the engineering check (v4.100.0)

The Engineering **Reviews** tab runs **automated checks**: rule-based, read from recorded scans, findings, test runs, performance tests and the certification, labeled "not a human or independent review", with the inputs each check used. A check with no evidence reports "no evidence" and the project is **Incomplete**, never Approved; a check that crashes or never finishes is **Failed** with a reason. Skipping a blocked, incomplete or failed check needs the owner, the per-project switch (off by default; the Reviews tab checkbox, or `PUT /api/engineering/departments/{project_id}/review-policy`) and a reason of at least 10 characters; it is shown as "Skipped by owner" with who and when, and the person who triggered the check is kept.

Bandit, pip-audit and the secret scan now run in the worker. A scan whose scanner did not run is "not tested", with a reason and a date, and it blocks a project certification, turns the installation security state into a warning and lists the missing scanner. The Security Passport shows the date of each scan-backed component, a `WARNING` when the newest evidence is older than 3 days and `NOT_APPLICABLE` when nothing applied; the platform passport's secret scan also reads the gitleaks scan. The platform's own daily scan audits its installed Python packages and the advisory re-check audits the packages on record. A re-test of a finding looks in the finding's own project folder and says "could not run" when a scanner could not run.

A project certification records the scanners that ran, the last test run (`run-tests`), the health check and a fingerprint of the code. Failing tests block it; no test run keeps it at `conditionally_certified`; the version number and the "Release vN" milestone move only for a releasable result on code that differs from the last release. Publishing a project with no certification, a blocked one or one issued for earlier code waits for the project's quality assessment (see Quality assessment below) and for the owner to waive the open activity with a written reason, and acceptance renews a certification issued for other code. Security gates cover publish, local deploy and store submission, count only the project's own findings (a platform finding no longer holds back a customer's release) and count gitleaks findings as secret leaks. Platform certification and defect lists no longer include customer projects. The Product Assurance run buttons (HTTP scan, browser scan, auto-discover, certify) are owner-only; the scan probes as the owner's workspace session, and the scheduled system job still uses the installation key.

### Quality assessment (v4.101.0)

Each project has a quality assessment (Product Assurance, Readiness tab). It compares the project's files with the previous snapshot (paths and content hashes only, nothing is stored of file content), derives the facets of the change (authentication, authorization, data, integration, security-sensitive, screens, performance-critical, dependency, code, documentation only, tests only) and lists the checks those facets need. Each check is judged by one rule against the project's own records: a test run needs at least one parsed test of the requested type and the current code fingerprint; a scan needs every scanner, no blocking finding and the current fingerprint; a browser scan needs every required route to have responded; a release certification must be certified (or conditionally certified) for the current code. A result is Passed, Failed, Not tested, Evidence stale or Not applicable. Acceptance and `project.publish` recompute it when they run, and a satisfied required practice step whose evidence is tied to the code is judged again then. The typed `security_override_reason` of a publish no longer exists: the owner waives an open check in the web app (`POST /api/qa/items/{id}/waive`, owner only, web only, 10 to 1,000 characters, audited, valid for the current fingerprint).

Upgrade: certifications and test runs recorded before v4.101.0 have no content fingerprint, so each project is certified once more before its next publish or acceptance. The fingerprint walks the project's files (up to 50,000, files above 5 MB by size and time), so a very large project is slower to check. A project whose folder cannot be read cannot become ready without the owner's waiver. A platform release certification is conditionally certified, not certified, when routes failed, the HTTP scan tested nothing or the browser scan did not run, and deleting a business removes its practice selections, steps and results. Defect status, severity and type are checked on entry (422 for a value outside the list). No new environment variable and no installer change; the images that change are api, worker and frontend.

Test runs: the `run-tests` skill records its command and whether a known test runner started it (`test_runner_commands.py`); a run that only prints a summary is Not tested. Tag a run `reliability` (timeouts, retries, partial failures) to answer the check "Run the tests of the failure paths", which a change to data or an integration requires. Maintainability, flexibility and safety are shown as not evaluated: no evidence source exists for them. A file type the rules do not know counts as code; images, fonts, audio, video, archives and PDFs add no check.

Pages every browser scan must cover: an owner or operator can list them in the Readiness tab (`PUT /api/qa/projects/{id}/required-routes`, at most 50, each starting with `/`); the assessment adds them to the pages of changed files.

Expert review: experts can have the domain `qa`; a review policy can list the trigger `qa_risk`, which fires for a release or publish when the project's latest assessment is missing or not ready, touches sign-in, access, data or security-sensitive code, or could not read the changes. A QA expert can take a review that trigger brought in and a security expert one brought in by open security findings. A review policy can also list up to three **required domains**: the review is then for the department's own domain and one more review is opened for each other listed domain, decided only by an expert of that domain. The action stays blocked until all are covered, the owner's waiver of the subject waives all of them, and a policy cannot be proposed for a domain with no active expert.

Defect learning: `PATCH /api/product-assurance/defects/{id}/qa-classification` (owner or operator) classifies a defect; after at least 3 verified defects found after release, from at least 2 releases over at least 14 days, the daily practice learning job raises a `qa_strategy_update` improvement proposal for that business. Approving it makes one more check required for every change of the business (a rule the owner can retire); nothing changes without the approval.

### Inbound file validation (v4.99.0)

Files that arrive from outside -- customer uploads and portal submissions, e-mail and WhatsApp attachments, document ingestion and mission uploads, business-record file fields, logos, avatars and billing-report imports -- are checked by their bytes before anything is stored or parsed (`services/inbound_file_validator.py`); the file name and the client's content type are never trusted.

- **Accepted types:** PDF, JPEG, PNG, WebP, HEIC, legacy Word and the Office Open XML family (DOCX, XLSX, PPTX); documents up to 25 MB.
- **Refused:** a ZIP presented as a Word document (it must declare and contain a real main document part), Office files with macros, VBA projects, ActiveX or OLE packages, executables or remote templates, PDFs with JavaScript, launch actions or embedded files, encrypted PDFs (the person is asked for an unprotected copy), truncated or corrupt images and images with data appended after the end marker. Logos and avatars use the picture check; the bank-statement CSV and usage-report imports refuse binary or executable content.
- **Quarantined deliveries:** an outside-work delivery may also be a source-code archive (ZIP or tar.gz), video, audio or design file up to 100 MB. It is identified by signature, hashed and stored quarantined; the application never opens, previews, extracts, indexes or passes it to a model, and the owner downloads it as an attachment. An archive may hold at most 10,000 entries, 250 MB per entry and 500 MB in total, with a compression ratio of at most 100, and no path traversal, absolute path, symbolic or hard link, device entry or encrypted entry.
- **Limit, stated plainly:** ErezAgent has no antivirus or malware scanner and this check is not one. A hostile file that is structurally valid and carries no active content is accepted, so treat every accepted file as untrusted data (it is stored outside the web root, served as an attachment and never executed) and scan files with your own tools where your policy requires it.

### Credential encryption and .env hardening

All connector credentials, signing keystores, and `mfa_secret` are Fernet-encrypted at rest with
`CREDENTIAL_ENCRYPTION_KEY`.

`.env` itself holds 30+ plaintext secrets. Every installer and upgrade path restricts its file
permissions automatically (three principals only: the installing account, Administrators/root, and
SYSTEM). To re-harden an already-deployed `.env` at any time, with zero downtime:
```bash
./installer/harden-env.sh /path/to/.env          # Linux / macOS / Git Bash
.\installer\harden-env.ps1 -Path C:\path\to\.env  # Windows PowerShell, an installation on Docker Desktop
```
Both are idempotent and print before/after permissions. On Windows an installation made since v4.119.0 keeps its `.env` inside ErezAgent's WSL distribution: open it with `wsl -d ErezAgent`, `cd /opt/erezagent` and run the Linux command (`./installer/harden-env.sh .env`).

### Authentication hardening (since v4.49.0)

**Password hashing** uses Argon2id. Any account still on the older PBKDF2 hash upgrades
transparently to Argon2id the moment that user next logs in successfully -- nothing you need to
do, no forced reset.

**Session revocation** is now real: logging out, changing a password (self-service or an
owner-initiated reset), or an owner changing a user's role all bump that user's server-side
session version, which immediately rejects every token issued before that moment. Rotating
`JWT_SECRET_KEY` (see below) has the same effect for every session at once.

**Credential rotation tools** (API endpoints under `/api/system/`: `rotate-jwt-secret`, `rotate-api-key`, `rotate-encryption-key` and `rotate-license-key`; owner-only from a signed-in account, each asks for your own password (and, with MFA on, a fresh authenticator code) before it does anything, each writes an audit-log entry; the license key also has a screen under Platform Licenses -> Signing key):

| Secret | What it does | Completion step |
|---|---|---|
| JWT signing secret | Generates a new `JWT_SECRET_KEY`, shown once | Set it in `.env`, restart `api`/`worker` -- every active session (including your own) is invalidated the moment you restart |
| Internal API key | Generates a new `EREZAGENT_API_KEY`, shown once | Set it in `.env`, restart -- any script/automation using the old key stops working immediately |
| Credential encryption key | Takes a new key value, backs up the database first, then re-encrypts every stored connector credential and MFA secret in one transaction (all-or-nothing) | Set the same value as `CREDENTIAL_ENCRYPTION_KEY` in `.env`, restart -- do this promptly, since the running process keeps encrypting new writes with the old key until you do |
| License signing key (platform-owner installation only) | Generates a new Ed25519 keypair and registers it as the next signing-key version -- licenses already issued under the previous version keep verifying, nothing needs reissuing | Set the new private key as `LICENSE_PRIVATE_KEY` in `.env`, restart |

None of these endpoints ever store the newly generated secret anywhere -- it's returned once, to
the caller who triggered the rotation, and never logged or persisted. Treat the credential
encryption key rotation as a maintenance-window operation.

**Sandbox network egress**: `SANDBOX_NETWORK_MODE` (sandbox-executor's own setting, per-deployment
via environment, not per-tenant) controls what network access an agent/skill-triggered shell, git,
or build command gets inside the isolated sandbox container. `scoped` (the default for new installs)
limits egress to an allowlist of git hosting providers and package registries; `default` gives
normal, unrestricted internet egress; `isolated` runs with no network access at all -- a real
tradeoff, not a free hardening switch, since `git clone`/`git push` and similar operations
genuinely stop working in that mode. Set `isolated` only for a deployment whose sandboxed
workloads are pure local build/test with no real network need.

### Sign-in throttling, trusted proxies and request limits

**Account lockout.** Repeated failed sign-ins for one username from one client address lock that
username for that address for a progressively longer time (1 minute after 5 failures, 5 minutes
after 8, 15 minutes after 10, counted within a 15-minute window), so a guesser locks their own
address rather than the account owner signing in from elsewhere. A high account-wide ceiling (200
failures) also refuses attempts from addresses that have never signed in to that account. The same
response is returned for an unknown username, so it does not reveal which accounts exist. A
successful sign-in clears the count. Six-digit authenticator codes are limited per user (5
failures locks code entry for 5 minutes, 10 failures for 15 minutes). If Redis is unavailable
the lockout is skipped and logged, and the per-address limits still apply.

Failed sign-ins for a username that does not exist are recorded without the username: only a short digest of it, the
source address and the time are kept (90 days), and the security detection check counts them like any other failed
sign-in, so a burst from one address or against one name raises the same alert.

**Rate limits** are keyed on the signed-in user (or the static API key) only when the credential
actually verifies; otherwise on the client address. Sign-in, MFA, password-reset, public portal, booking,
support, document and webhook routes are always limited per client address.

**Trusted proxies.** The API accepts `X-Forwarded-For` only from loopback and private-range peers
(`127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`) -- the Docker network and an in-cluster
ingress -- and uses the right-most address that is not one of those hops as the client address. A
reverse proxy or load balancer on a public address is not trusted by default, so it appears as the
client address in rate limits and audit rows.

**Static API key.** `EREZAGENT_API_KEY` acts as an owner only on installs with a single tenant (and on
health and system-status routes). Once a second tenant exists the key is rejected for tenant data;
use a signed-in user session instead. This includes the event stream's `?token=` option and a seed call to
Company Foundation that carries only the key. The weekly route coverage scan uses the key too, so on a shared install
it checks only the health and system routes, shows every other route as untested, and says so in its result.

**Startup checks.** With `APP_ENV` other than `development`, the API and worker refuse to start if
`DISABLE_AUTH=true`; with `APP_ENV=production` they also refuse to start when `APP_DATABASE_URL` is empty
(row-level security would not be enforced). The
installers populate `APP_DATABASE_URL`; on an older install run the upgrade script to provision it.
This applies to Kubernetes pods too: set `appDatabase.host` in the Helm values and the chart provisions the
role and `APP_DATABASE_URL` (see `KUBERNETES.md`, "Row-level security"), or add `APP_DATABASE_URL` to the
`erezagent-secrets` Secret before upgrading.

**Request size.** JSON and form requests larger than 10 MB are rejected with `413`; webhook endpoints accept 1 MB (4 MB for SendGrid, 25 MB for DocuSign); file uploads keep
their own per-route limits.

### Emergency containment

Block an API route instantly via Redis, no redeploy required (health/auth/metrics paths are always
exempt):
```bash
curl -X POST http://localhost:8000/api/security-assurance/containment \
  -H "Authorization: Bearer $EREZAGENT_API_KEY" -H "Content-Type: application/json" \
  -d '{"rule_type": "route_disable", "target": "/api/some-endpoint", "reason": "CVE mitigation"}'
```
Supports method-specific blocking, an incident link, and an auto-expiry timestamp. List, audit, or
lift a rule from the same `/api/security-assurance/containment*` family of endpoints.

---

### What changed for administrators in v4.91.0 (security and isolation)

- **Secret scan.** The scheduled scan (Security Assurance) checks a copy of the source files, finishes in a few minutes and shows
  as **failed**, never clean, when it cannot finish. Credentials found in notes inside the document vault now appear as findings:
  rotate them and remove them from the note. Only the platform owner's workspace sees the scan events.
- **Approvals.** A request for approval takes its risk, action type and agent from the action itself. Approvals are decided
  once and not after they expire, and batch approval records the approver and applies the same refund rules as a single
  approval. A project **Deploy** now waits in Approvals before the build starts. During a chat an agent decides an approval
  only when the person talking to it names that approval.
- **Prompts.** A change to a shared agent's system prompt applies to your workspace only, and an approved prompt change can be
  used once, for exactly the text that was approved.
- **Workflows.** A workflow run approval covers the definition as it was when the run was requested; edit it and the run needs a
  new approval. n8n completion callbacks must carry the run id (`run_id`) in the signed body. An n8n webhook target is a
  webhook path, a URL on your own n8n, or a public https address.
- **Accounts.** Creating a user asks you to confirm your own password (wrong confirmations count toward the sign-in lockout);
  the static API key cannot create users. Every workspace keeps at least one active owner, and an enrolled authenticator is
  replaced only after it has been disabled. Credential-encryption-key rotation (`POST /api/system/rotate-encryption-key`) now re-encrypts every stored secret and
  reports what it covered.
- **Install-wide settings.** Diagnostics, preflight and the support bundle, model routing overrides, revisions of shared
  platform skills, the licensing product and edition catalog, Value Hunter scanner settings, and switching off the shared
  action catalog are changed by the instance administrator only (the owner, on a single-workspace install). A model routing
  override or a shared-skill revision must be requested while signed in as a person, is sent for approval, and changes only
  after the owner approves it in Self-Improvement; it is applied once, and not if the policy or skill changed in the meantime.
- **Connectors and hosts.** Settings that name a host are checked when saved and when used: provider addresses must belong to the
  provider; WordPress sites need https; SSH deploy targets and custom hosts must be public addresses. Connector status and sync
  messages show a status code or a short message, not the provider's response.
- **Project folders and sandbox.** Project folders are separate per workspace; a project name that another workspace already uses
  gets a distinct folder name. Each sandbox project runs under its own compose name.
- **Lead webhooks on a shared install.** Twilio, Meta Lead Ads and LinkedIn webhooks use
  `https://<your-domain>/api/webhooks/<provider>/<tenant-id>` (the Google Ads webhook already did). The bare URL works only on a
  single-workspace install. A WhatsApp number or a Facebook/Instagram page can be connected by one workspace only.
- **Payments.** Delayed payments (bank debits) count as received only once they settle; Stripe amounts use the currency's own
  decimal places; PayPal deals close on the completed capture; Pelecard confirmations must be approved and for the full price.
- **Startup checks.** In production the API and worker require secrets of at least 32 characters and refuse `LICENSE_MODE=dev`.
  The install and upgrade scripts (shell, PowerShell, Python) and the web installer correct these values in an existing `.env`: `LICENSE_MODE=dev` becomes `evaluation` (`local` when a license file is configured), `DISABLE_AUTH=true` becomes `false`, and a `JWT_SECRET_KEY` or `EREZAGENT_API_KEY` that is shorter than 32 characters or a placeholder is replaced. When the API still cannot start, they print its reason.

## 10. Data Retention & GDPR

### Retention schedule

A daily background job (`enforce_data_retention`, 04:06 UTC) purges data past its retention window:

| Data | Retention |
|---|---|
| `events` | `EVENT_RETENTION_DAYS`, default 90 days |
| `audit_logs` | `AUDIT_LOG_RETENTION_DAYS`, default 730 days |
| Dismissed or rejected attention signals | 30 days (a signal that was promoted into governed work is kept) |
| `email_events` | 1 year |
| Failed sign-ins for unknown usernames (digest, address, time) | 90 days |
| Deal contact email (`deals.contact_email`) | anonymized 6 months after `closed_lost`, or 1 year after `closed_won` -- the deal record itself, and its financial history, is preserved; only the contact address is cleared |
| Decision data (v4.99.0): resolved decision records, decision outcomes | 3 years (1,095 days) after the decision or after the outcome was measured (an expectation nobody measured is kept); a decision an improvement proposal still points at is kept; reviews go with their decision |
| Agent trust scores (v4.99.0) | removed when not recomputed for 400 days |
| Closed capability gaps (v4.99.0) | `resolved` or `dismissed` gaps 3 years after their last change; open gaps, and a gap a Decision Lab comparison or an engagement points at, are kept |
| Ended outside-work engagements (v4.99.0) | `closed`, `cancelled` or `rejected` engagements 3 years after their last change, with their briefs and deliveries; an engagement with money history in the spend ledger is never removed, and stored delivery and attachment files that no delivery or brief refers to any more are removed by the same daily job a day later |
| Orphan outside-work files (v4.99.0) | Files under `external-deliverables/` and `brief-attachments/` in the vault that no delivery or brief refers to, once they are a day old; the record is removed first and the bytes after, one audit row (`external_files.orphans_purged`) per workspace; the first 7 days only report (`orphan_files_would_delete` in the job result) |
| Expert reviews (v4.100.0) | Reviews that are decided, waived, expired or cancelled, 3 years (1,095 days) after their last change, with their conditions and reviewer shares; an open review is never removed. Like the other decision-data rules it only reports for its first 7 days |
| Reviewer invitation links (v4.100.0) | 90 days after they expire (used, revoked, superseded or lapsed); only a token hash is stored |
| Financial documents, their original files and accountant packages (v4.110.0) | 7 years by default, measured from the document's own date; an owner changes it under **Settings > Data > How long financial records are kept** (a whole number of days from 365 to 36,500; every change is in the audit log). It is one setting for the workspace and covers every owner's personal documents and every venture's records. Owners are told 30 and 7 days before their first removal and monthly while removals continue, can download the documents first, and can hold a document or all records of a venture (audited). A shorter period starts a new week of counting only. A removed document is not stored again by mail monitoring; adding the same file by hand says it was removed and offers **Keep anyway**, which stores it with a new period. If the step fails, the job keeps the records, logs the step and error type, and raises one attention signal a week; the next run tries again. Removed in batches by this job, the stored files after the records; a record that open work still needs (an open period's package, an open finding, a supplier request or exception not yet finished, an unpaid bill, a match waiting for a decision) is kept. Like the other rules above, it only reports for its first 7 days. An accountant's sign-off is kept as long as its package. Ask your accountant which period applies to you |
| Meeting transcripts of venture appointments (v4.115.0) | 365 days by default, set per venture by an owner on an appointment of that venture; the meeting's outcome stays after the transcript is removed |
| Mailbox read log (v4.110.0) | 400 days (message ids, counts and reasons only, never message text) |
| What ran on a data source and settled report deliveries (v4.117.0) | 365 days by default; the owner chooses between 30 and 3,650 days (section 29). Kept results of questions: 15 minutes. Dashboard export files: 30 days |
| Business Twin source files (uploaded originals and their extracted text) | `TWIN_SOURCE_RETENTION_DAYS`, default 90 days after a bundle finishes; `0` keeps them. Removed by a separate daily job (`purge_expired_twin_sources`, 03:44 UTC). The evidence quotes stored with each model item are kept. |

The job deletes in batches and only runs when a backup completed within the last 48 hours
(`RETENTION_REQUIRE_BACKUP_WITHIN_HOURS`) or backups are marked as managed externally in Settings;
otherwise it deletes nothing, raises a "Data retention paused" alert in the Attention Feed, and tries again at the next
daily run -- so keep scheduled backups healthy (section 8). Batch size is `RETENTION_DELETE_BATCH_SIZE` (default 5000).
Billing and usage records (the usage ledger, statements, invoices, payments and their audit entries) are financial records: this job does not remove them, and erasing a contact does not delete them. Rendered billing documents print the customer's name or reference, so the export lists them and an erase removes their stored files (they can be generated again). Billing webhook events and delivery logs are pruned automatically after 180 days. Push subscriptions are not purged by age; a dead subscription is removed when a push to it fails. Since v4.94.0 the job
also purges log-style tables: model calls, token usage and skill invocations after 400 days; workflow runs, agent task runs and
agent conversation messages after 365 days; error, notification, security and execution audit rows on the event or audit
window. The decision-data rules above report only for their first 7 days (what would be removed is logged and counted in the `data.retention.enforced` event) and delete nothing during that time. Other records (tasks, approvals) are not removed by this job.
The audit-log default is 730 days; set `AUDIT_LOG_RETENTION_DAYS` explicitly if you need a shorter window.

The audit trail (`Audit Log`, Governance group) cannot be edited, and no API path deletes it;
only this scheduled purge removes entries older than the audit retention window (730 days by default).

### GDPR posture

- **Right of access:** `GET /api/v1/data-export` (owner-only) produces a ZIP of structured CSV/JSON
  exports covering every table that holds third-party personal data: deals, email events, revenue
  events, decision records, customer contacts, leads, support cases and messages, appointments,
  document submissions and files, business records and signature envelopes, invoices and payments, usage
  statements, rendered billing documents, reseller and license customers, user and staff accounts, contract text (since v4.100.1), and Business Twin source text.
- **Right to erasure:** `DELETE /api/v1/contacts/{email}/erase` (owner-only; optional `?phone=` widens
  the match to a phone number) anonymizes that person's personal identifiers across the same tables,
  for your tenant only. The response lists how many rows each table changed. This is a data-controller
  tool for you to act on a request, not a self-service end-user flow, and it removes personal
  identifiers without deleting the underlying business/financial record. The deployment owner account
  is never erased through this path. Free text in Business Twin sources cannot be matched to one person;
  delete the bundle (or let retention remove it) instead.
- **Stays complete as the product grows (since v4.88.0):** the list of covered tables lives in one place,
  and an automated check fails a release if a new table with personal-looking columns is neither covered
  nor explicitly reviewed.
- **Experts and reviewers (since v4.100.0):** an erase replaces an expert's registry entry (name and contact removed, entry deactivated), a reviewer login (address and name replaced, password and authenticator removed, sessions ended) and the name kept on the reviews the person decided. The decisions, their dates and how they were made stay as the history of the work. The export lists the same tables. Section 26 has the details.
- **Data minimization:** PII-redaction utilities are applied to logging paths that could otherwise
  capture an email address or similar identifier, including payment-webhook failure logs.

For what the software does with data inside your installation and your obligations as the data controller, see the
Data Handling notice (`DATA_HANDLING.md`) and Settings > Data & Privacy. What the vendor itself receives is in the
Privacy Policy (`PRIVACY_POLICY.md`).

### Full system wipe

If you're decommissioning a deployment entirely: stop all services, delete the Docker volumes
(destroys all data), delete backup files, and revoke every external credential (Anthropic, OpenAI,
Google OAuth app, and any other connected provider) from that provider's own console. This is
irreversible -- confirm you have anything you need preserved (an export, a final backup you intend
to keep) before starting.

---

## 11. Licensing

ErezAgent has two independent licensing layers -- keep them mentally separate.

### Layer 1 -- your own platform license

Controls what your own ErezAgent instance can do. A new installation starts a 30-day trial at first login. After that it
runs on a license, which arrives in one of two ways:

- **Online (since v4.120.0, recommended).** You buy or renew in the customer portal (`https://license.erezagent.com`)
  and connect the installation once with the one-time activation code the portal gives you. From then on the
  installation checks its license once a day and installs a renewed one by itself: no file to handle and no restart.
  If the portal says that it opens soon, write to `billing@erezagent.com` to buy or renew; an installation that is
  already connected keeps checking its license and upgrading as usual.
- **A license file.** For a site without internet, or a license your vendor sends you directly. You paste the signed
  file under **Settings > Platform License > Enter License Key**.

**Entering a license from the first screen (since 5.2.0).** Before the trial starts, the first screen offers two choices:
**Start free trial** (30 days, no credit card) or **I have a license**. Choose **I have a license**, sign in as the system
administrator, and enter the activation code or the license file (paste it, or upload it). The same panel is in
**Settings > Platform License** and on the screen shown when the trial ends. If the installer already received your
activation code, the first screen says the license is being connected; choose **Check now** if it takes longer than a
minute. An interactive installation asks for the activation code once, after the other questions: it is optional,
hidden while you type and never shown; press Enter to start with the trial instead.

If the License Agreement for this installation has not been accepted yet, it is shown first after you sign in; accept
it, and the license panel follows. Once a license has been installed, a free trial can no longer be started on that
installation, also after the license ends: enter a renewed license instead.

**When the free trial ends.** The screen says the trial has ended and that your data is kept. Full use returns as soon as
a license is entered, from the same panel. Until then you can choose **Continue to read and export**: everything can
be read, searched, exported and backed up, and new work waits. No AI model is called while the installation is limited,
so no AI usage is charged to your provider keys.

**Ask for a license.** During the trial (Settings > Platform License, and a link in the trial banner during the last 7
days) and on the trial-ended screen, the system administrator can fill in a short request: name, company, e-mail and a
message. Before anything is sent, the page shows exactly what will go to the vendor (those fields, the language and the
installation ID; nothing about your business or usage), and it is sent only when you tick the consent box and press
**Send**. If sending is not available, the page offers the same text as an e-mail to the vendor.

**What your trial achieved.** The same places show a short card with what the trial did, counted from your own records:
missions and tasks completed, approvals decided, setup milestones reached and verified AI savings. A figure with
nothing recorded yet reads "Not enough data yet"; nothing is estimated. When nothing at all
was recorded, the card is not shown.

**A license provided by a partner (since v5.0.0).** If you bought ErezAgent through a partner (a distributor or
reseller), your partner buys the license and assigns it to your e-mail address. Sign in to the customer portal with
that address and the e-mailed code: the license is listed under **Provided by** with your partner's name, its
installations and the activation code, and you connect the installation exactly as described below. Prices, payment
and renewal of that license are handled with your partner, so the portal shows no amounts for it and does not offer
payment or renewal there. Everything else in this section applies unchanged: the daily check, the 30 days without
contact, limited mode and license files.

**Connect an installation (activation code).** Open **Settings > License and installation**, enter the code under
**Connect with a code** and choose **Connect**. The license arrives within a moment, and the section shows the plan,
its end date, the last and the next check. You can also give the code to the installer:
`bash install.sh --activation-code <code>`, `.\install.ps1 -ActivationCode <code>`, or the **Activation code** field on the
plan step of the web installer; the code is not shown in the installer's output. Or put it in `.env` as
`LICENSE_ACTIVATION_CODE=<code>`: it is used once, within a few minutes of the next start of the worker. A used code
is ignored, and the installer and every upgrade remove it from `.env`. A code works once. An installation that already runs on a license file is connected
the same way and then receives its license online from then on; the file keeps working until the online license
arrives.

**The daily check.** A connected installation asks the license server once a day, and at once when the instance
administrator chooses **Check now** (for example right after a payment or a renewal). It sends only the installation
id, the license id, the ErezAgent version, the time, a request counter, a random value used once and the kind of
request, plus, for a provider plan, the number of managed installations. Nothing about your business, your people or
your usage is sent; **What a daily check sends** in the section lists exactly these items. The **api** and **worker**
containers make these requests as outbound HTTPS to `license.erezagent.com`, port 443, and follow `HTTPS_PROXY` and
`NO_PROXY` (see "Outbound addresses" in the Deployment Guide). **Daily license check** in the section switches the check
off and on again; `LICENSE_SYNC=off` in `.env` switches it off for the whole installation (restart the api and the worker
after changing it). `LICENSE_TEST_NOW` must stay empty: it is only for test and demo installations, and the api and the
worker do not start with a value on any other installation.

**When the license server cannot be reached.** Nothing changes at first: the installation keeps working on the license
it holds and tries again within the hour. A license received online runs for up to 30 days after the last contact.
After that a calm notice counts down a further 30 days and names the day they end ("Everything keeps working for N
more days, until <date>"), and the installation then goes into limited mode. **Settings > License and installation**
shows the time of the last contact and how many days ago it was. As soon as it reaches the server again, full use returns within minutes, by
itself, with no restart.

**Limited mode.** When a license has ended past its grace period, was paused or ended by the vendor, was moved to
another installation, was disconnected, or its file cannot be read, the installation goes into limited mode instead of
locking:

- Everyone can still sign in, read, search, export, back up, take recovery points, run restore tests and recover.
  Nothing is deleted or hidden.
- New AI work, sends, automations, schedules and connectors wait. A banner at the top of every page, the phone app and
  the assistant say why, with **Check now** and a link to the customer portal. Such an action says "This action
  waits because ..." with the reason.
- What arrives from outside is still recorded: payments, signed documents, delivery reports, messages, leads,
  opt-outs, bookings and documents your customers hand in. What it would set off outside (a receipt, a reply, a
  reminder) waits until the license is active again.
- Background work that protects your data keeps running: recovery points and their checks, retention and erasure,
  security checks, health checks and the license check itself. Connector sign-ins are kept fresh, so connectors work
  the day the license returns.
- The emergency stop and the pause of automatic AI work can always be turned on, and a person's erasure request is
  always carried out.

A trial that ended still shows the "Trial Expired" screen until a license is entered; your data is kept untouched.

**Sites without internet (license files).** Set `LICENSE_SYNC=off` in `.env` and restart the api and the worker (the installer's review-settings-and-restart mode, section 14, restarts them for you); no
request is ever made. To get a file for this installation, open **Settings > License and installation > Request a
license file** and choose **Make the request**. Copy the request line, or download it as a file, and paste or upload it
in the customer portal under your subscription. When the file is ready you receive an e-mail; download it and install
it under **Settings > Platform License > Enter License Key**. A file made this way is valid on this installation only
and never runs past the time paid for, and at most one billing period plus the 30-day grace period from the day it is
signed (61 days for a monthly subscription, 396 for an annual one): ask for the next file before it ends. A file for
another installation is not installed; a clear sentence says so and nothing changes. If the machine once ran with a much later
date, the license can look ended although it is not: set the date and time correctly and ask your vendor for a time
correction (see Troubleshooting). The file is stored in the `license_data` volume at `/app/license/local.json` (the location used while
`LICENSE_FILE_PATH` is blank), so it survives restarts, container recreation and upgrades. To supply the file yourself,
set `LICENSE_FILE_PATH` to its path (for example a read-only mount); that path takes precedence. On Kubernetes it is
stored under the `license` subpath of the shared assets volume.

**Moving a license to another installation.** In the customer portal, open **Installations**, choose **Move** on the
installation and confirm. The portal shows a code once: enter it on the new installation under **Connect with a code**.
The old installation goes into limited mode at its next check. To free an installation's place without moving it,
choose **Deactivate this installation** under **Settings > License and installation** and type the last 8 characters of
the installation ID to confirm, or disconnect it in the portal. Nothing is deleted; the installation runs in limited
mode until it is connected again with a new code. A recovery onto a new machine (Backup Center > Recovery, or
`install.sh --recover` / `install.ps1 -Recover`) keeps the installation's identity, so its license keeps working with
no portal step.

**Moving an installation to another customer account.** An installation stays with the customer account it was first
connected to, so a code from another account is not accepted ("This installation is connected to a different
account."). When the installation should belong to another account, for example after a change of ownership, ask your
vendor; it is a short support step:

1. Choose **Deactivate this installation** under **Settings > License and installation** (or disconnect it in the
   portal). Nothing is deleted.
2. Your vendor moves the installation to the new account.
3. Sign in to the customer portal with the new account, create an activation code for its subscription and enter it
   under **Connect with a code**. The installation keeps all its data and is connected again under the new account.

**Existing license files.** A license file installed before v4.120.0 keeps working exactly as before, to its end date.
To receive the license online from then on, enter an activation code from the customer portal under **Connect with a
code**.

**Trial reminders, renewal and the vendor contact.** While a trial runs, a banner appears in the app once 14 days or
fewer remain, and the owner also gets a reminder by email and Telegram (when configured) at 14, 7, 3 and 1 day(s) before
the end. Email is only sent when an email provider is set up (see *Email delivery* in section 15); with the default `mock`
provider the reminders appear in the app and on Telegram only, and the worker log says so once per run. The banner
appears from 14 days before the end, so a 14-day trial shows it throughout (the 14-day reminder itself is not sent for a
trial that is 14 days long). A reminder counts as sent once Telegram or the email provider delivered it; if every
configured channel failed it is tried again on the next daily run, until it is delivered or the window passes. The email
goes to the address the trial was started with, otherwise to `OWNER_EMAIL`. An installed license is warned about from
30 days before its own end. **Renew / Buy license** opens the customer portal, and **Request license by email** opens an
e-mail to the vendor. The contact and the portal are set with `VENDOR_CONTACT_EMAIL` (default `billing@erezagent.com`) and
`VENDOR_RENEWAL_URL` (default `https://license.erezagent.com`, the customer portal; `http` or `https` only). An `.env` that
still holds the defaults of an earlier release is updated to these by the installer and the upgrade. Leave them as they
are unless you resell ErezAgent and want your own customers to contact you; a blank or invalid value uses the default
(the address must be one plain `name@domain.tld`, and the URL must not contain a user name or password). They are never
taken from `OWNER_EMAIL`.

**`LICENSE_MODE`.** `LICENSE_MODE=evaluation` (the built-in default, written by the installers and by upgrades that add
the key) applies the trial countdown and accepts a license file or an online license. `LICENSE_MODE=local` uses the
signed license file (`LICENSE_FILE_PATH`, `LICENSE_PUBLIC_KEY`). `LICENSE_MODE=dev` is for development machines only: it
skips trial and license enforcement, is never written by an installer or an upgrade, and an installer or upgrade that
finds it in an existing `.env` changes it to `evaluation` (`local` with a license file), because the API refuses to start
with it. Without an active trial or license every request answers `HTTP 402`; after a trial ended `HTTP 423`.

**What a license grants.** One entitlement decision is used everywhere, in this order: the platform-owner instance (the
vendor's own installation: every limit unlimited, every feature on, shown as "Platform owner instance - everything
enabled"), a verified installed license, an active subscription, an active trial. A limit that an older license does not
list is treated as unlimited. Every license includes all feature areas; the optional add-ons (white label, the partner
phone app, OEM and resale) depend on what the license lists. `GET /api/commercial/entitlements/snapshot` shows the source,
plan, limits and current usage, `GET /api/system/license` the installed license and `GET /api/licence/status` the
connection to the license server. A license applies to the whole installation: every workspace on it receives the
license's limits, each workspace counted separately.

**What a license enforces.** Every limit of the license is applied when something new is added. The number of workspaces
of the installation follows the license: a new workspace beyond it is not created and a clear sentence says why, and every existing
workspace keeps working. Registering a managed installation or recording its usage in the Provider Console needs a
license with resale rights (reading the list and deactivating stay open). Branding needs white label, and the partner
phone app needs the partner phone app add-on. A license received online names this installation and is accepted here
only; a long license file names it too when it was requested from this installation.

**Verification key.** `LICENSE_PUBLIC_KEY` ships pre-filled with the vendor public key (the same key is built into the
images); a blank value behaves the same, and a value you set overrides it. Install and upgrade fill a blank value and
never change one you set. After the vendor rotates its signing key, a new license carries a certificate chain and still
verifies with the original key; installs older than v4.89.0 verify only licenses signed directly by the original key.

**A license the vendor pauses or ends.** Such a license moves the installation into limited mode at its next daily check,
without a grace period; reinstating it restores full use at the next check. An installation that never connects (a site
on a license file) keeps its file until the file's own end date. Signing-key certificates of the vendor's own keys have no
expiry, so removing such a key means shipping a new trust anchor in a release.

Generate a local license with `python tools/generate_license.py` (keygen / sign / verify; `sign --installation-id <id>`
makes a file for one installation). Check live status at **Settings > License and installation**, at **Platform
Management -> Licensing**, or with `GET /api/platform/diagnostics`.

### Your brand (white label)

When your license includes white label, ErezAgent can carry your own product name and look. The instance
administrator sets it under **Settings > Branding**; without white label the section says that branding is not part of
your current plan, shows the fields read only and links to the customer portal, where you add White Label to your
subscription (it is billed from that day until your subscription renews). The partner phone app (**Settings > Mobile
App**) works the same way: without it in your plan the card says so and links to the customer portal; it needs White
Label too.

**What you set.**

| Field | Rule |
|---|---|
| Name | 1 to 60 characters, with at least one letter or digit |
| Short name | Up to 24 characters, used where space is short (the installed app, the phone's home screen); empty means the name |
| E-mail sender name | Up to 80 characters; empty means the name. A name with a comma, such as "Acme, Inc.", is fine |
| Accent color, light appearance and dark appearance | A color picker or a `#rrggbb` value each; empty means the standard color |
| Logo, logo for the dark appearance, icon | PNG, JPEG or WebP up to 1 MB (SVG is not accepted). The logo is shown at most 1024 px wide; without a dark logo the logo serves both appearances. The icon must be at least 128 px and about square |
| "Powered by" line on customer pages | On (the default) or off |
| Contact e-mail for licenses (v4.121.0) | The address your customers are told to write to about a license or a renewal; empty keeps the standard address |
| Renewal page (v4.121.0) | The page your customers renew or buy on, starting with https://; empty keeps the standard page |

A name holds only characters a reader can see: a character that cannot be seen (for example a zero-width space or a
direction mark, which sometimes arrive with text copied from a document) is not accepted, and the page asks you to type
the name again.

The preview beside the colors shows each appearance, and the two checks under it say whether text on the accent and
the accent against the page are easy to read; a color that fails a check is not saved. **Save branding** applies the
change; **Back to the standard look** (after a confirmation) brings back the standard name and look. Each change is recorded in the Audit Log.

**Where it shows.** A saved change shows at once on every open page of the installation, in every workspace, and on the
phone app; nobody needs to reload. Your name and look appear on the sign-in page, the header, the browser tab and the
installed app, in the assistant's answers and the agents' drafts, in notices, Telegram messages and e-mails the
installation sends (password reset, invitations, reminders), in the guides inside the app and as the label in the
authenticator app. E-mails the installation sends for itself use your sender name; e-mails a venture sends to its own
customers keep that venture's sender name. The accent color is used for buttons, links, lines and highlights, and for
the darker and paler shades of that color the screens use for fills and backgrounds.

**What keeps the standard look.** The moving network picture on the Dashboard and the assistant's orb are drawn on a
dark stage with the standard colors. Customer pages (support, booking, document and record pages) use each venture's
own branding instead, and show the "Powered by" line unless you switched it off. The legal documents (license terms,
privacy policy, notices) always keep the vendor's name. Technical names stay as they are: the Docker services and
volumes, the folders, the Windows distribution and task, the `.env` keys and the download address.

**The getting-started videos.** The videos under Help and in the phone app's More > Videos are recordings of the standard
product, so they show the ErezAgent name and look even when your installation has its own brand. Their titles and the
text around them use your name. If you want videos under your own name, record your own and share them with your
people.

**The installers.** A partner package can place a `brand.env` file beside the installer, with `BRAND_NAME=` and
`BRAND_SHORT_NAME=` lines. The installers, the upgrade and rollback scripts and the web installer then show that name in
their messages. Only the text people read changes. See "Installers under your own name" in the MSP Guide.

**The phone app.** The standard phone app takes your name, logo and colors once a person has entered the server address.
Its name and icon on the phone's home screen are set when the app is built: for an app under your own name there, see
"A partner phone app instead of the standard one" in section 27.

**If the license no longer includes white label,** the standard name and look return within a minute and your saved
brand is kept, so it comes back as soon as the license includes white label again. Removing a picture and the reset
always work. A moment in which the license cannot be read (for example while the database is busy) changes nothing:
your name and look stay in force until the license itself says otherwise.

### Layer 2 -- Licensing Department (customer license issuance)

**This is for you as the platform provider distributing ErezAgent to your own customers, not for
managing your own instance.** **Licensing Department** (Revenue & CRM group) covers Dashboard, Products,
Licenses, Customers, Activations, API Keys, Provider Console, Events and Audit Log. Issue and track customer
licenses, monitor activations, and review license events, all scoped to the customers you're licensing this
product to. A purchase webhook that is delivered twice (same event id or payment confirmation) answers
`duplicate` and issues one license, which belongs to the tenant the webhook was configured for.

**Platform Licenses** (owner-only tab within Licensing Department) is where you issue unlimited or
special licenses to trusted partners (the **Open License** card issues an unlimited license with every
feature and add-on, forever or for a number of days, as a signed file the customer installs in Settings --
Platform License) -- deliberately restricted to the owner role given the
financial and legal weight of that action. Platform Licenses also hosts the **Commercial Catalog**
editor -- Plans, Add-ons, and Discounts sub-tabs for the price book every install's own Plan &
Billing section reads from. Prices in the catalog are in US dollars and stay the ones you edit. The Plans form sets
every limit a plan can have (ventures, projects, users, client workspaces, staff seats, routines, browser tasks, MCP
servers, documents added a month, minutes of live voice conversation a month, data sources and scheduled reports;
empty means unlimited) and every plan feature (Canva, financial administration, meeting transcripts, business data and
dashboards). The Add-ons form offers each of these limits as an add-on kind, and the Provider Console register form
can set each limit and feature for a managed install. Since v4.107.1 the
Plans sub-tab also holds the setting **Israeli VAT for plan purchases** and shows, next to each dollar price, what a
buyer in Israel sees in shekels at today's rate (see "Shekel prices and Israeli VAT at checkout" in the Plan &
Billing part below). Visible only on your own platform-owner install, never on a customer's. Platform Licenses has four views:
**Licenses** (issue, download and revoke), **Customers**, **Signing key** and, since v4.120.0, **License server**: the
sales, payments, installations and license file requests that arrive from the customer portal every quarter of an hour,
the publication of your catalog to the portal, and the requests you send to the license server (revoke or reinstate a
license, sign a requested license file, add an existing customer, grant a subscription paid outside the portal,
withdraw a release). Every request you send waits for your own approval in the web app first.

**Platform customers and vendor-side billing (since v4.89.0).** In **Platform Licenses -> Customers** you keep a
record per customer organization (owner only, platform-owner installation only): contracts and the licenses
issued under them, invoice drafts, payments, renewals, license updates and usage reports. A license is valid for
its billing term (monthly 31 days, annual 366 days, lifetime has no expiry) plus a 30-day offline grace period.
A **renewal** issues a new license with a new expiry, drafts the renewal invoice and revokes the old license as
superseded in one step, after you confirm. A **license update** (more capacity, for example) shows a preview first;
limits can only rise, and the prorated invoice draft is created with the new license. A customer's data can be
exported or erased from the same screen. A manual issue creates or links a platform customer, and a purchase from
the marketing site is recorded once per payment confirmation, with the sale on your own workspace. These invoices
are drafts, not tax invoices.

**Provider Console** (Licensing Department tab, since v4.51.0, any install's own owner -- not
restricted to the platform owner; since v4.120.0 registering a managed install and recording its usage need a license
with resale rights, while reading the list and deactivating stay open) is where a Provider/MSP configures downstream distribution: a
Signing Keys panel (current Ed25519 key version, rotate on demand -- previously issued signed
licenses stay valid; see the rotation procedure below), a **Volume tier charge** preview (the tier from your
provider contract that applies to your active managed installs; a preview, not an invoice), a Purchase Webhook panel (configure the HMAC secret your marketing site uses
to trigger real license issuance, and see delivery status), a form to register a downstream managed
install, and the managed-install list with a deactivate action that revokes that install's signed
license. Each managed install has an owner-only form to record a usage report (customers, ventures, active users)
and a history of the reports recorded so far.

Semi-public endpoints (no ErezAgent auth -- for a customer's own SDK to call): `POST
/api/licensing-dept/validate`, `POST /api/licensing-dept/activate`, `POST
/api/licensing-dept/deactivate`.

### Selling through partners (wholesale, platform owners)

On the vendor's own installation, **Licensing Department > Platform licenses > Wholesale** is where you sell through
partners (distributors and resellers). The written agreement you sign with each partner is the **Partner Agreement**, published on
https://erezagent.com/docs/; the agreement versions you publish here are its Partner Schedule. **Add partner** turns one of your platform customers into a partner. Per partner
you write agreements with versions and a price book, see a price preview beside the retail reference and your margin,
publish or withdraw an agreement, approve a credit line (you type the limit, and type it again when approving), approve
an order with a highest total you type, move a customer between the partner and direct sales, and turn a partner portal
user off or on. Every change waits for your approval on **Approvals** (owner, web app only) and then reaches the license
server as a signed command. The wholesale report keeps contract MRR and ARR, confirmed revenue and outstanding balances
per partner apart from retail. A license a partner provides is renewed and paid with the partner, so on your side only
revoke or reinstate on the license server is offered.

A few rules keep these requests consistent (5.0.4):

- **One open request per subject.** While a request for a credit line, a transfer, tax settings or a portal user is
  waiting for approval or for the license server's answer, a second one for the same thing is refused; decide or wait
  for the first one. A request that stops answering for more than half an hour is shown as **outcome unknown** on its
  card; it is never sent again by itself, and you choose whether to send it again.
- **Moving a customer to a partner** needs an active partner on the same license server environment with an agreement in
  force. When the partner has more than one agreement in force, choose the agreement the customer moves under.
- **Credit lines** are recorded as applied only when the license server confirms the limit you approved; otherwise the
  card asks you to check the partner's credit line on the license server.
- **Totals per currency.** Invoice totals on a customer's page, overdue reminders and the statements show one total per
  currency; amounts in different currencies are never added together. A partner invoice in shekels is booked in dollars
  at the rate the license server locked when it issued the invoice. If an invoice arrives without such a rate, it is
  kept as the partner's invoice in its own currency and an attention item tells you it was not booked in dollars.
- **Partly paid orders.** When a partner paid only part of a prepaid order and its payment date passed, the order is not
  canceled. An attention item **a partly paid invoice is waiting for your decision** appears; you choose in the license
  server admin app to fulfill the order or refund the payment, and the item closes. A refund or an amount written off
  is recorded as a credit note. An item you dismiss is not raised again.
- **Statement export.** The exported CSV file opens safely in a spreadsheet: no cell is run as a formula.

**Tax settings (v5.0.2).** The **Tax settings** view records your accountant's answers for partner sales, once for every
partner on the license server:

- **Partner outside Israel:** 0% VAT as an export of services, or the catalog tax rate of the partner's country.
- **Partner in Israel:** Israeli VAT at the catalog rate, or a fixed rate you type.
- **Tax document for a credit sale:** a tax invoice when the invoice is issued and a receipt when it is paid, or a tax
  invoice-receipt when it is paid.
- **Accountant's name**, **Date decided** and a **Note**.
- **Allow credit sales:** can be turned on only with the accountant's name and the date.

**Send for approval** creates an approval on Approvals; once you approve it, the settings are sent to the license server
and shown under **In force**, with every earlier version under **History**. Until settings are recorded, partners buy
prepaid only. A partner can buy on credit only when credit sales are allowed here, the tax treatment of its agreement is
approved and it has an approved credit line. The license server's own admin page shows the settings in force, read only.
From the moment they are in force, the license server uses them for the tax of every purchase by a partner whose
agreement's tax treatment is approved; other purchases keep the catalog rate.

### Accepting the License Agreement (v5.0.2)

Each installation records who accepted which version of the License Agreement, when and how.

- **New installation or recovery:** `install.sh`, `install.ps1` and the web installer show the agreement and ask you to
  accept it before anything is installed or recovered (a typed `yes` in a terminal, a box in the web installer). For an
  installation a provider sets up without a person at the screen, add `--accept-eula --accepted-by "<name>"` on Linux and
  macOS or `-AcceptEula -AcceptedBy "<name>"` on Windows; the name is the person or company that accepts. An unattended
  run without these options stops before changing anything and ends with code 2.
- **In the app:** when the installation has no acceptance of the current version (an upgraded installation, or a new
  version of the agreement), the system administrator of the installation is asked once, in the web app or the phone
  app, to read and accept it. **Read the License Agreement** opens it on a page of its own, with a link to the same
  version on https://erezagent.com/docs/eula/. Until you accept it, you can sign in and read everything, but the changes
  you make are paused with a short message; accept it once and they work again. The emergency stop and the pause of
  automatic AI work stay available to you the whole time. Everyone else sees a short notice and
  keeps working as usual; their changes are never paused.
- The **License Agreement** section of **Settings** is shown to the system administrator only. It lists the current
  version and every acceptance: document, version, who (the name typed in the installer, or your display name when you
  accepted in the app; never an e-mail address), when and how (installer, web installer, recovery, provider setup or the
  app).

The installers show the address of the exact agreement version you accept (`https://erezagent.com/docs/eula/<version>/`)
and write the acceptance to five `.env` keys (`EREZAGENT_EULA_ACCEPTED_VERSION`, `EREZAGENT_EULA_ACCEPTED_AT`,
`EREZAGENT_EULA_ACCEPTED_BY`, `EREZAGENT_EULA_ACCEPTED_CHANNEL`, and from 5.0.4 `EREZAGENT_EULA_ACCEPTED_SHA256`, the
fingerprint of the accepted text); the application records them once at start. The name you type is kept as typed, up to
120 characters, quotation marks included. On Windows, an acceptance given before a required restart is kept and is not
asked again after it. You never add or change these keys by hand; an upgrade adds the new one empty.

### License signing key rotation (platform owners)

Only the platform owner's installation rotates the signing key (owner role, signed-in account). A new key is
certified by the key your customers' installs already trust, so no customer action is needed and every license
already issued keeps working. At most three certified generations can follow the original key; after that a new
release must ship a new trust anchor.

1. Upgrade your customers to v4.89.0 or later first. Older installs verify only licenses signed directly by the
   original key and would not accept a license signed by a rotated key.
2. Take a recovery point (Backup Center, Recovery). `LICENSE_PRIVATE_KEY` is never part of a recovery point or an
   archive, so keep your own copy of it outside this server; the credential key is in the point's
   encrypted secrets bundle.
3. In Platform Licenses -> Signing key (or `POST /api/system/rotate-license-key`), rotate. The new private key is
   shown once and is never stored; `GET /api/system/license-signing-key` shows the active version without key material.
4. Copy the private key into `LICENSE_PRIVATE_KEY` in `.env`, then restart `api` and `worker`. Until you do,
   issuing licenses is refused.
5. Issue licenses as usual; each one carries the certificate chain customers need.

If a rotation is refused, the message says why (for example, `LICENSE_PRIVATE_KEY` does not match the active key).

### Plan & Billing (self-service subscription, since v4.51.0)

**Assistant limits per plan (v4.107.0).** Each plan also sets how many routines can be
switched on at the same time, how many browser tasks can run per calendar month (counted when the browser opens,
in your business time zone) and how many MCP servers can be connected (the built-in browser server is not counted);
the Canva connector is included from Builder up:

| Plan | Routines switched on | Browser tasks a month | MCP servers | Canva connector |
|---|---|---|---|---|
| Starter | 5 | 5 | 3 | not included |
| Builder | 20 | 60 | 10 | included |
| Agency | 75 | 200 | 30 | included |
| Business | 200 | 600 | unlimited | included |
| Business Plus | unlimited | unlimited | unlimited | included |
| Enterprise and Provider | set in your contract | set in your contract | set in your contract | included |

Add-ons: **+10 routines** (19 USD a month, 190 a year) and **+50 browser tasks per month** (39 USD a month, 390 a
year); each one adds to the plan's limit. A trial includes everything at Business Plus level, and the platform
owner's own workspace has no limit. A subscription bought before v4.107.0 keeps its plan version, which has no limit
on these three and includes Canva, for as long as it stays on that plan; when you change plan (up or down), the
subscription takes the new plan's current terms, including these limits. A workspace with no active plan, license or
trial cannot switch routines on, start browser tasks or add an MCP server, the same as for its other limits. At a
limit, switching a routine on, a new browser task, a new MCP server or connecting Canva is refused with one calm
sentence (in the person's language) that names the limit, the current use and the way forward; routines that are on,
connected servers, an existing Canva connection and actions already approved keep working, and a downgrade never
deletes anything. The one exception is a Canva design or export: it checks your plan again when it runs, so one
approved before a move to a plan without Canva waits, with the reason, until Canva is part of your plan again.
An MCP server keeps its kind: to replace the built-in browser server with another server (or the other way round),
register the new one instead of editing the address.

**Business data and dashboards per plan (v4.117.0).** Connecting your own databases, metrics, dashboards, monitors and scheduled
reports are part of every plan, with two counted limits:

| Plan | Connected data sources | Scheduled reports switched on |
|---|---|---|
| Starter, Builder and Agency | 1 | 5 |
| Business | 5 | 50 |
| Business Plus (and a trial) | 20 | 250 |
| Enterprise and Provider | set in your contract | set in your contract |

Add-ons on every plan: **+5 data sources** (49 USD a month, 490 a year) and **+50 scheduled reports** (19 USD a month, 190 a
year); each one adds to the plan's limit. The platform owner's own workspace has no limit. A subscription bought before v4.117.0 keeps
its plan version, which has no limit on these two, until you change plan. Plan & Billing shows both counts. At a limit, a new data
source or a new scheduled report waits and the screen says which limit it is and what to do; sources and reports that are on keep
working, and a downgrade never deletes anything. A source counts from the moment it is added until it is switched off or deleted; a report counts while it is not paused.

**Live voice conversation and meeting transcripts per plan (v4.115.0).** A plan can limit the minutes of live voice conversation a workspace uses each calendar month; the current use is shown on Plan & Billing as **Minutes of live voice conversation this month**. No current plan sets a limit, and a subscription keeps the terms of the plan version it was bought on. When a limit is reached, live voice conversation does not start and the app uses recorded voice messages, which keep working. Keeping the transcripts of venture meetings is a plan feature and is part of every current plan; without it, the appointment says that keeping transcripts is not part of the plan, and nothing already stored is deleted.

**Financial Administration per plan (v4.110.0).** Reading financial documents, the private finance area, supplier requests and the Accounting & CPA Readiness tab are one plan feature. It is included in every plan today, including plan versions that do not mention it. To leave it out of a plan, clear **Financial administration** in the plan editor (Licensing Department) or, for a managed install, choose Off in its form. A workspace without the feature sees one calm sentence, and nothing already stored is deleted; a mailbox already allowed stops being read until the feature is included again.


**Settings -> Plan & Billing** is where an install's own owner manages that install's commercial
subscription: usage bars per entitlement dimension (users, ventures, projects, client workspaces),
a monthly/annual/lifetime billing-term switcher, plan upgrade/downgrade cards with live proration,
add-ons, promo-code redemption, billing history, and (since v4.77.0) a **Cancel Subscription**
control that cancels at the end of the current billing period -- full access continues until then,
at which point a daily background job applies the real cancellation. Every write action here is
owner-gated on the backend, even though the section itself renders for anyone who can reach
Settings. Add-ons are available only on subscription installs: a new add-on is pending payment and does not count
until a payment is recorded; on a licensed install they are provided by your vendor through an updated license.
The list shows only the add-ons your plan can buy and does not already have: white label on Agency, Business and
Business Plus (Provider and Enterprise include it), and the partner phone app once white label is part of the
subscription. An add-on with a one-time setup fee says so on its row ("plus $1,500 one-time setup fee"), and the
review before payment shows the fee on its own line, **One-time setup fee**, beside the recurring price.
A subscription that is pending payment grants nothing.

An unpaid subscription billed through a payment gateway is handled by a daily job. Once its paid period has ended
and the last payment failed, it enters a **grace period** of 14 days (the plan stays active and Plan & Billing
shows the end date), then it is **suspended** and the plan's limits stop applying. You get an attention signal
for each step; a confirmed payment restores the subscription and closes them. Your data is never deleted or changed.
Metering-billed and lifetime subscriptions are not affected. While the plan is suspended, actions that need capacity
answer that no plan is active and point to Plan & Billing.

**Shekel prices and Israeli VAT at checkout (v4.107.1).** Plan and add-on prices in the catalog stay in US dollars.
What a buyer is charged follows the country they state at checkout:

- **The country question.** When an owner buys a plan, moves to a larger plan or buys an add-on, Plan & Billing asks
  for the country. Israel is suggested when the workspace is in Hebrew or the computer is set to Israel time; the
  country is always shown and the buyer can change it. Israel means the price is shown and charged in shekels with
  Israeli VAT; any other country means US dollars without Israeli VAT, exactly as before. The country must be one
  from the list (an API purchase without a country is refused with a clear message). The country is the buyer's own
  statement: ErezAgent does not compare it with the card's country, so Israeli VAT applies to buyers who state
  Israel.
- **How the shekel price is worked out.** The dollar price, after any discount or promotion code, is multiplied by
  the exchange rate the installation already refreshes every day and rounded to a whole shekel. VAT is added as its
  own line. The buyer sees the price, the VAT line, the total, the rate and its date before going to the payment
  page, for example "₪359 + VAT 18% = ₪423.62". If the total changes between seeing it and confirming it (for
  example the rate was refreshed), the buyer is shown the new total and confirms again.
- **Exchange rate.** If no current rate is available, shekel prices pause: a buyer in Israel is told to try again
  later, nobody is charged at an outdated rate, and the platform owner sees an item in Attention. The platform owner
  can then enter today's rate under Licensing > Plans (shekels per dollar, within 15% of the last known rate); shekel
  prices continue at once, the entry is recorded in the audit trail, and the next published rate replaces it.
- **One currency per subscription.** A subscription keeps the currency of its first payment. Renewals, plan changes
  and add-ons of a shekel subscription are in shekels with VAT; those of a dollar subscription are in dollars. A
  renewal the payment provider collects on its own (Stripe, PayPal) keeps the shekel price and VAT rate of the
  purchase; a renewal ErezAgent charges or invoices itself (Pelecard, billing by invoice) uses the exchange rate of
  the purchase and the VAT rate of the day. An upgrade that was started but not paid leaves the current price and
  rate as they were. Subscriptions that existed before v4.107.1 stay in dollars.
- **The VAT rate (platform owner).** Licensing > Plans has the setting **Israeli VAT for plan purchases**. It starts
  at 18% and accepts any rate from 0 to 100. A change applies to purchases from then on, every change is kept in a
  list with its date, and documents already issued keep the rate they were issued with. The rate applies to every
  buyer in Israel, whichever workspace they buy from; it is changed only in the platform owner's own workspace and
  shown read-only elsewhere. Next to each dollar price the same screen shows what a buyer in Israel sees in shekels
  at today's rate.
- **Payment providers.** Stripe, PayPal and Rapyd take shekel payments for plans. A provider that cannot take a
  shekel payment for a plan is not used for one: the buyer gets a short message and can choose another provider.
  Before your first shekel sale, check with your payment provider that your account can accept shekels, and make
  one small test purchase.
- **A payment in another currency.** If a payment arrives in a different currency than the purchase was quoted in,
  the plan does not change and one notice appears in Attention so you can review it with the payment provider. When
  the buyer changes the country before paying, the earlier payment page is closed where the provider allows it
  (Stripe), and an add-on waiting for payment in the other currency is withdrawn. A payment lower than the price of an
  add-on leaves the add-on waiting, as already happens for plans.
- **A declined renewal.** When the payment provider reports a failed renewal payment, the subscription is marked past
  due and an item appears in Attention, for shekel and dollar subscriptions alike.
- **Billing history and refunds.** Each line of the billing history shows the amount in the currency that was
  charged, and "incl. VAT" with the rate when VAT was part of it (another tax keeps its own name). A refund of a
  shekel payment is made in shekels, up to the shekel amount that was collected. In the refund API, `amount` is the
  figure in the currency of the payment; the older field `amount_usd` still works and holds the same figure (it is not
  converted to dollars).
- **Records.** A checkout records the buyer's country (a two-letter code) on the subscription and on its invoices.
- **Reports.** Reports that add up revenue, such as monthly recurring revenue, stay in US dollars: a shekel payment
  is counted at the exchange rate of its purchase.
- **Tax invoices.** Billing documents remain usage statements and invoice drafts. They are not tax invoices; if you
  need an Israeli tax invoice, issue it from your invoicing system.

Pelecard has no billing of its own, so ErezAgent charges the saved card. Since v4.107.1 that recurring charge states
its amount and its currency together, so a dollar subscription is charged in dollars and a shekel subscription in
shekels; buying a plan through Pelecard is still not offered. A declined Pelecard charge is tried again
about 3 and 6 days later during the grace period (three charges at most per period), each retry recorded as its own
invoice. If the card is still declined, or a charge result is unclear, no further charge is made: settle the payment
with the customer, then the platform owner reconciles the invoice as paid
(`POST /api/commercial/admin/pelecard-invoices/{invoice_id}/reconcile`, outcome `paid`) to restore the subscription.

### Billing method, Billing Setup and invoicing (since v4.89.0)

Billing is a setting, for the workspace or per venture: **metering** (no payment gateway; you record payments
yourself) or **Stripe, PayPal, Rapyd or Pelecard**. Pelecard cannot collect plan payments (it still confirms
Revenue Center deal payments), and Rapyd and Pelecard are not available for Venture Commerce. Changing the method
is an owner approval, is kept in a history and can be withdrawn while pending. Switching from metering to a gateway
needs the customer to complete a checkout; switching back cancels the provider subscription at period end and you
renew manually. Existing invoices keep their provider tag, and refunds go to the original provider. Stripe, PayPal,
Rapyd and Pelecard: signature verification and event handling are covered by automated tests; none has been verified
against a live account in this release. Billing Setup shows "Not yet verified with a live account" on each gateway;
run Test connection and a small real payment before relying on one.

**Billing Setup** (Platform Management) is where the owner enters, tests and removes gateway credentials. They are
stored encrypted per workspace or venture and never shown again; keys already in `.env` keep working as a fallback.
Each workspace has its own webhook addresses to give the provider (`/api/webhooks/commercial/{tenant_id}/{provider}`
for plan billing and `/api/webhooks/revenue/{tenant_id}/{provider}` for Revenue Center deal payments); a request
whose signature does not match is rejected. A gateway that is not configured answers `409`; simulated provider
responses exist only in development.

The installation's administrator also sees a **Pelecard status codes** card in Billing Setup. It lists which Pelecard
status codes count as a card refusal (the card was not charged, so an unpaid renewal is retried after the retry delay)
and which of those are never retried because only a new card can fix them. The defaults are 001-199 and 006, 033, 036,
039; they apply to the whole installation. Adding a refusal code asks for an explicit confirmation, because a retry after
a refusal charges the card again. Every change is recorded in the audit log with the lists before and after.

The chain is **usage ledger -> usage statement -> invoice draft -> payment**. Statements and invoice drafts are
not tax invoices; the documents say so.

- **Usage ledger** -- an append-only record of AI usage and cost, actions, agent runs, missions, capacity snapshots
  and venture-defined units, attributed to venture and project where known. Owners add dated corrections as
  adjustments; entries are never edited.
- **Statements and invoice drafts** -- generate a period statement, finalize it (a finalized statement is
  immutable; revise creates a new one), then draft an invoice. Prices come only from the unit prices you set; an
  unpriced line is flagged, never guessed. Invoice numbers are sequential per workspace and assigned at finalize;
  void and credit note need an owner approval. A recurring draft is created each period and is never finalized
  automatically. Foreign-currency invoices need a stored exchange rate (there is no built-in rate table).
- **Payments** -- record amount, method, date, reference and an optional evidence note, or import a bank CSV
  (preview, then confirm). Marking an invoice paid requires an amount, a reference and the date received. Each
  payment is processor-confirmed, owner-attested or imported; partial payments and reversals are supported. A fully
  paid invoice activates its subscription or pending add-on.
- **Documents** -- PDF or DOCX in English, Hebrew or Arabic, with a content hash and a "not a tax invoice" notice.
  Document settings hold your payment instructions, issuer name and details, and document language. Sending is a
  governed email action; Gmail attaches the file, other connectors state that it was not attached.
- **Access** -- billing changes need an owner signed in with a real account (the static API key is refused);
  operators can read; observers and venture staff have no access. Writing billable usage (`POST /api/usage/events`,
  adjustments) is owner only; operators can refresh the ledger. Every money action is written to the audit log.

### Billing integrations

Your accounting system, ERP or usage-billing platform can receive or read the same data. The integration
reference (fields, signature and the rules a receiver follows) is available from your vendor on request.

- **Signed webhooks** (Revenue Center -> Billing -> Integrations, or `/api/billing/webhooks`; owners manage,
  operators read). Events: `invoice.finalized`, `invoice.paid`, `statement.finalized`, `payment.recorded` and
  `payment.reversed`. Each request carries `X-ErezAgent-Signature: t=<unix seconds>,v1=<hex>`, where `v1` is the
  HMAC-SHA256 of `"{t}."` followed by the raw request body, keyed by the endpoint's signing secret (shown once; you
  can rotate it). Verify against the raw bytes, compare in constant time and reject a timestamp more than 5 minutes
  off. Delivery is at least once and retried with growing delays (about 1, 2, 4, 8 and 16 minutes) up to six
  attempts, after which the delivery is marked dead and an attention signal is raised; use the event id to
  de-duplicate. Triggers are manual, on finalize or on a schedule. Send queues the delivery (`202`); Test sends a
  signed test event. A new endpoint only receives events that happen after it was created.
- **Private networks.** Targets must use `https` and are checked on every delivery. An endpoint on a private
  network is allowed only after an owner approval (`billing_webhook.allow_private`) that names the exact host, port
  and addresses; deliveries go only to those, and a host that later resolves elsewhere needs a new approval. The
  permission is removed if the URL changes. This installation's own networks, services and ports stay unreachable,
  and the delivery record keeps the status code and size of a private target's response, not its text. When
  upgrading from a release before v4.89.0, an endpoint that was already allowed shows "Re-approval required" and sends
  nothing private until you choose "Request approval again" and approve it; refused sends say why on the delivery.
- **Scoped tokens** (`/api/billing/tokens`, owner). Prefix `eab_`, shown once, scopes `billing:read` and
  `usage:ingest` (a venture-bound token that reports venture-defined usage). Rotate with an overlap period or revoke
  at once. A token opens only the read API under `/api/billing/v2/`.
- **Exports** -- `GET /api/billing/export/{statements|invoices|payments|ledger}.{json|csv}` with filters, paging and
  an optional spreadsheet byte-order mark; owners can mark exported rows. The earlier meter downloads still work and
  are deprecated.
- **If you used the earlier push**, its payload and signature changed in v4.89.0; update your receiver.

### Usage reports for your vendor (self-hosted installs)

If your license comes from a vendor who bills by usage, open Revenue Center -> Billing -> Usage and choose
**Export usage report for my vendor** for a past month. The file holds aggregate figures only (no customer names), a
checksum and your attestation, and is never sent automatically: you send it to the vendor, who imports it.

The collapsed **Advanced: Contract Overrides & Value Share** panel records negotiated
Enterprise/Provider terms (reseller margin, revenue share) and Business-Operations-Runtime
value-share contracts, agreed directly with the platform owner and entered here afterward. It's
self-referential to this install's own subscription and available to the install's own owner on a
single-workspace installation, since every install (including the platform owner's own) tracks a
subscription about itself. On the platform owner's installation, the **Workspace** list in this panel lets the platform owner create, attach, detach
or end overrides for another workspace of the installation; the change is recorded in that workspace's billing audit log and
in the platform owner's own. Each active override has an **Attach** button: the attached override's custom limits
(and a provider's volume tiers) apply to this install; **Detach** returns to the plan's own limits, and **End** retires the override for good. Owner only; on an installation with several workspaces only the platform owner creates, attaches or ends overrides. Reseller margin and revenue share apply to provider overrides only. When you create an override you can set the five capacity
limits (Ventures, Active projects, Active users, Client workspaces, Staff seats): leave a field empty to keep the plan's
limit, enter a whole number to replace it, or enter "unlimited". Only an override that is active and your own applies.

A value-share contract is activated only through an owner approval pinned to that contract version. A scheduled
job then proposes one charge per completed measurement window from the strongest real evidence available (payment
processor records, then a connector-verified outcome, then an outcome attested by a signed-in owner or finance
approver) -- never an AI estimate. The owner confirms, disputes or reverses each charge, and a confirmed charge
becomes an invoice line.

---

## 12. System Health & Diagnostics

### System Health tab

**System Health** (Governance group) -> **System Health** tab shows a real-time, 20-component
health dashboard: API, database, Redis, worker, connectors, license validity, security service,
sandbox executor, document renderer, Support channel reachability, self-service domain status, and
more -- green/amber/red per component, refreshed continuously.

```bash
curl -X POST http://localhost:8000/api/system-health/refresh
# Look for "overall_status": "healthy"
```

**Critical components** (any failure drops overall status to `critical`): `redis`, `postgresql`,
`api`. Everything else degrades independently without taking the whole dashboard down.

Container health checks: the API answers `/health` (checks PostgreSQL and Redis) and `/health/live` (process only).
The worker, connector and security checks confirm the service is running its loop, not only that Redis answers, so
`docker compose ps` shows `unhealthy` for a hung worker. On stop, the API gets 30 seconds and the worker 2 minutes to
finish what it is doing.

### Diagnostics

The **Diagnostics** tab is your setup checklist and preflight verification -- confirms every
required environment variable is configured, every connection is reachable, and migrations are at
the expected head. Run this during initial setup and after any major configuration change.

### Readiness Check (v4.65.0)

The **Readiness** tab, next to System Health and Diagnostics, answers a different, deeper
question than the Diagnostics checklist above: not "is everything configured" but **"is
this installation actually ready to operate."** Every item is one of five real states --
VERIFIED (a real check ran and passed just now), CONFIGURED BUT NOT VERIFIED, NOT
CONFIGURED, FAILED, or NOT APPLICABLE -- never a bare pass/fail. Nothing is ever reported
ready just because its database row exists.

Covers 9 areas: core platform, AI providers (a real, minimal connectivity call to each
provider you've configured -- the first real ping anywhere in the system, since previously
only a key's *format* was ever checked), the Executive Board's configuration, execution and
approvals (a real, zero-side-effect action is created, approved, and executed to prove the
approval path genuinely works), retrieval (embeddings), capabilities, notifications, security, and backup.

Click **Run Check Now** (owner-only -- it makes real AI-provider calls and creates a real
approval, so it's never triggered by a non-owner role) to run one on demand. It also runs
automatically once after a fresh install and once after a real upgrade -- never on a
recurring schedule. A NOT READY result is surfaced clearly but does not block starting a
mission in this release.

Since v4.121.0 the notifications area has a **WhatsApp** line (not applicable while the channel is off; otherwise what is missing, whether Meta confirms the number and how many templates are approved) and the execution area a **booking calendar** line (whether every venture with online booking can check its calendar).

Outside sourcing has its own checklist, **Before the first engagement** (Settings > External sourcing, section 25); it is separate from this check and does not affect it.

### Readiness banner (Operational Readiness Audit)

A small amber banner may appear at the top of every page listing anything still needed before your
company is fully operational -- Company Foundation, timezone, access/domain, backup protection,
owner communication, or platform health. Each item links straight to the page that resolves it and
the banner disappears once everything is resolved. This is a separate, simpler onboarding checklist
from the Readiness Check above -- the banner confirms basic setup items exist; the Readiness Check
proves core systems genuinely work.

### Platform Management tools

**Platform Management** (Platform group, 16 tabs) rounds out day-to-day platform administration:

| Tab | Use it for |
|---|---|
| Overview | License status and system vitals at a glance |
| Usage | Resource consumption vs. plan limits |
| Update Planner | Compares your current version to the latest -- estimated downtime, backup readiness, rollback availability, migration requirement, risk level, breaking changes |
| Support Bundle | Downloads a ZIP of diagnostics, self-score, migrations, license info (no private keys), redacted config, recommendations, and preflight results -- safe to hand to support |
| Benchmark | Live CPU, memory, DB latency, Redis latency, disk I/O, external API latency |
| Recommendations | Proactive, rule-based suggestions from your self-score, DB health, Redis pressure, and connector state |
| Installer Report | Post-installation summary -- version, license, image tags, migration status, service health, credential configuration, backup status |
| Mail Log | Confirms outbound email delivery |
| Localization | Company locale config (currency, locale, timezone, formats, main market, supported languages) and market profiles; editable. The main market decides where market-specific skills run (see "Main market" in section 14) |

---

## 13. Human/AI Workforce Unification Administration

*(since v4.45.0)*

A task or mission step can be owned by a real person or a real AI agent, interchangeably -- humans
and AI are equally valid owners of the same unit of work.

### Waiting-on and hand-off

Either side can be marked as genuinely **"waiting on"** the other, with a stated reason -- between
two AI agents, or between a person and an agent, in either direction.

When an AI agent needs human judgment or an action it genuinely can't take itself, it can hand that
work directly to a real person: this creates a real task assigned to them and sends **exactly one**
correctly-targeted notification -- never a broadcast to every registered device. The agent
automatically picks the thread back up once the person marks the work done.

### The one governance rule that never bends

**Moving a task's ownership between a human and an AI agent is always a governed proposal that
requires human approval.** An AI agent can never silently reassign a person's work, and a person
reassigning work to an agent still goes through the same approval discipline as any other
ownership change. This is enforced the same way every other high-risk change in this system is --
a real `Action` + `Approval` pair, never a direct write.

### What this looks like day to day

- **Ask in plain language**: *"what's waiting on me,"* *"what's blocked by \<person\>,"* or *"who's
  overloaded"* -- five dedicated skills answer with real, disclosed counts, never a fabricated
  score.
- **Blocked across the workforce**: the Executive Office page's Waiting For panel has a tenant-wide
  list, separate from and never merged into your own private Waiting-On list, surfacing overdue
  human-owned work and the AI work genuinely stalled behind it anywhere in your organization.
- **Waiting-For commitments can link to a real known person or agent**, not just free text, so a
  commitment's real owner is always resolvable rather than only described.

### What to watch as an administrator

Review the "Blocked across the workforce" list periodically the same way you'd review a stalled
mission -- it's the fastest way to see where human bandwidth, not AI capability, is the actual
bottleneck. Approval requests for ownership reassignment appear in your normal Approvals queue like
any other governed action.

---

## 14. Installation & Upgrade

Installation and upgrade procedures -- prerequisites, the Web Installer Wizard, manual setup, SSL,
Kubernetes/Helm deployment, and every documented upgrade path -- live in `docs/DEPLOYMENT_GUIDE.md`.
This guide intentionally doesn't restate those steps; follow that document for a fresh install or a
version upgrade, and come back here for what you configure and govern once ErezAgent is running.

A few pointers relevant to administrators specifically:

- **Windows**: ErezAgent runs inside WSL 2, in a Linux distribution of its own named ErezAgent with Docker Engine inside
  it; the installer and the web installer set this up and Docker Desktop is not needed. It starts with Windows through a
  scheduled task named ErezAgent. In PowerShell as administrator, with the account that installed it,
  `& "$env:ProgramData\ErezAgent\bin\erezagent-host.ps1" status` shows the distribution, Docker, the services, the start
  with Windows and the ports; `start`, `stop`, `restart` and `expose on` / `expose off` (access from other devices on the
  network) are the other actions. The `docker compose` commands of this guide run inside the distribution: open it with
  `wsl -d ErezAgent`, then `cd /opt/erezagent`. Upgrade and roll back from a release folder with
  `.\installer\upgrade.ps1 <version>` and `.\installer\rollback.ps1 <version>`: they run the Linux scripts inside the
  distribution. The folder you installed from works too; you do not need to download the new release first, because the
  upgrade fetches it. If that folder is no longer on the computer, run the upgrade inside the distribution, in PowerShell
  as administrator: `wsl -d ErezAgent -u root -- bash -c "cd /opt/erezagent && bash installer/upgrade.sh <version>"`. It
  is the same upgrade, with the safety copy and the automatic rollback; only the refresh of ErezAgent's Windows tools in
  `%ProgramData%\ErezAgent\bin` is left out, so use a release folder when you have one. An installation made earlier on Docker Desktop keeps working there and is upgraded from its own folder
  as before. Deployment Guide, "Windows: how ErezAgent runs", has the details (memory, disk space, a local AI server on
  Windows, removing ErezAgent).
- **Starting from an existing `.env`**: a new installation or a reinstall can start from a settings file you already
  have (Windows: **Settings file to start from** in the web installer, `install.ps1 -EnvFile <path>`, or a `.env` next to
  `install.ps1`; Linux and macOS: copy it into the install folder first). A copy is used and the original is never
  changed. On a new installation every value the file sets is kept and what it leaves out is filled in with new
  passwords and keys; an installation that already holds data keeps its own keys. The data itself is not in `.env`: the
  installation starts empty unless you restore a recovery point.
- **Rollback**: `installer/rollback.sh` (Linux/macOS) and `installer/rollback.ps1` (Windows) switch back to an earlier
  version, optionally restoring a Backup Center checkpoint; they accept only a plain `MAJOR.MINOR.PATCH` version. Since
  v4.89.0 a rollback to an older version also reverts the database schema to that version's migration head, which
  removes the tables and columns newer migrations added and the data in them (leaving v4.89.0 removes the usage ledger,
  statements, invoices, payments and rendered billing documents). The script lists what will be removed, asks you to
  type `confirm` (or takes `--yes`; `--dry-run` only prints the plan). It then pulls and verifies the target images
  while the running version keeps serving, stops the application services, writes a database dump into the backups
  folder, reverts the schema and only then switches the version. If the schema revert fails, the script stops before
  any image or version is changed, starts the current version again and prints the command that restores the dump.
  Statements or tenant rows that the older schema cannot hold are copied to `customer_usage_meters_downgrade_archive`
  If the script cannot read or compare the database schema, it says the schema was not verified, names the next step
  and ends with exit code 4 instead of reporting a completed rollback. An upgrade that is stopped before it touches the
  running services puts `EREZAGENT_VERSION` and the replaced installer files back and says so.
  before they are removed. A failed upgrade reverts the database schema only to the revision recorded before its
  migrations ran.
- **Infrastructure files**: install and upgrade bring `infrastructure/` (the Caddy, Prometheus, Loki, Promtail, Tempo and
  Grafana files and the docker-socket-proxy template `docker-compose.yml` mounts) in step with the release. A missing file is created. A file that is a copy
  an earlier release shipped is replaced after its previous copy is kept under `infrastructure.backup-<timestamp>/`.
  A file you changed (for example an extra site block in the Caddyfile) is kept as it is; this release's copy is written
  next to it as `<file>.new` and one warning lists those files. Merge what you need into yours, or replace it with the
  `.new` copy, then restart its service (`docker compose restart <service>`). Your own additional files are not touched.
  The services that read a replaced file are restarted unless they were started after the files were written. A rollback
  keeps the compose file, so it keeps these files too.
- **License after an upgrade**: a license pasted in the UI of v4.88 or earlier is carried over to the license volume by
  `upgrade.sh` / `upgrade.ps1`. If the license screen shows expired after upgrading, paste your license again.
- **Version validation**: every documented upgrade script checks
  `GET /api/platform/upgrade/validate?from_version=X&to_version=Y` before pulling any images, and
  aborts up front if the path isn't supported or cannot be checked (`--skip-compat-check` / `-SkipCompatibilityCheck`
  continues without the check).
- **Settings > System Updates**: shows whether this installation is up to date, whether a newer release is available, or why the
  check could not be completed (no release listed yet, request limit, no answer in time, network, or an answer that
  could not be read; ErezAgent keeps working normally then and upgrading works as before). The check runs every 6 hours (the refresh button checks now) and, since v4.120.0, reads the release
  information the vendor signs: first from the license server (`license.erezagent.com`) and, when that gives no answer,
  from the download site (`downloads.erezagent.com`). It uses that information only when its signature checks out and
  never offers a version the vendor withdrew. There is nothing to set up and no token is needed; allow outbound HTTPS
  to both addresses from the api and worker containers. It follows the `HTTPS_PROXY` and `NO_PROXY`
  settings of the server, keeps the last successful result when a check fails and does not offer a version that is not
  newer than the one running. When an update is available the card shows the one upgrade
  command for each platform: `bash installer/upgrade.sh <version>` (Linux and macOS, in the install folder) or
  `.\installer\upgrade.ps1 <version>` (Windows, in PowerShell as administrator, from a release folder, the one you installed
  from included; without one, the `wsl -d ErezAgent` command above; for an installation on Docker Desktop, from its install
  folder), or **Upgrade** in the web installer. Do not pull images by hand: the
  script takes the safety copy first, applies the database changes and goes back if a step fails.
- **The update check on an installation with several workspaces (v4.114.0 and later)**: only the installation's
  administrator can press the refresh button (at most six times an hour; the automatic check every 6 hours is not
  affected). People of the other workspaces see whether an update exists and the version numbers, without the release
  notes or the upgrade commands. When the card says that the check could not be completed, ErezAgent
  keeps working normally and upgrading works as before: run the upgrade script with the version you were given.
- **The safety copy before an upgrade or a rollback**: when a recovery key is set up (Backup Center > Recovery), the
  scripts take a recovery point first. When it is not set up yet (no recovery key, or no place to store a point), they say
  so, take the local pre-upgrade backup through the Backup Center instead and continue. On an installation with more
  than one workspace the Backup Center accepts backups only from a signed-in owner, so the upgrade (from v4.120.0) writes
  a copy of the database into your backup folder itself (`BACKUP_HOST_PATH`, `./backups` unless you chose another
  folder), named `pre-upgrade-v<from>-to-v<to>-<date and time>.dump`. It prints the file and the steps to restore it,
  and keeps the file name in `.last_upgrade_dump_file`. The steps restore into a clean database, in the installation
  folder and in this order: stop every service except the database
  (`docker compose stop $(docker compose config --services | grep -vx db)`), create the database again
  (`docker compose exec -T db psql -U <user> -d postgres -v ON_ERROR_STOP=1 -c 'DROP DATABASE IF EXISTS <database> WITH (FORCE)' -c 'CREATE DATABASE <database> OWNER <user>'`),
  restore the copy (`docker compose exec -T db pg_restore -U <user> -d <database> --exit-on-error < "<file>"`) and
  start everything (`docker compose up -d`). `<user>` and `<database>` are `POSTGRES_USER` and `POSTGRES_DB` of `.env`
  (both `erezagent` unless you changed them); on Windows with Docker Desktop the copy is first copied in with
  `docker compose cp "<file>" db:/tmp/restore.dump` and restored from `/tmp/restore.dump`. The database comes back
  exactly as it was, with its security rules and permissions; the database accounts are not changed. The copy a
  rollback takes before it changes anything is restored the same way. If no safety copy can be made (for example the backup folder is
  full), nothing is changed and the message says what to do; `--skip-backup` (Windows: `-SkipBackup`) continues without
  a safety copy.
- **Installing over an existing `.env`**: `install.sh`, `install.ps1`, `setup.py` and the web installer ask whether to keep
  your settings and review them (the default) or start over with a new file. Keeping asks every question with the value
  from your file as the answer (Enter keeps it, `-` clears an optional one) and writes only what you changed; generated
  secrets are never asked or replaced. Starting over saves the old file as `.env.backup-<date and time>`; credentials
  stored under its `CREDENTIAL_ENCRYPTION_KEY` cannot be read with a new key, so keep that copy. If the database volume of
  the Docker project is still on the machine, you type the project name to start over.
- **A second installation on the same Docker engine**: the installers stop before changing anything when another Docker
  project already has `erezagent_*` containers (even stopped ones) or data volumes, and offer to run from that folder, remove it
  or install on another computer or Docker engine. Running an installer again in an installation's own folder is never blocked.
- **The way back when the previous version cannot start**: an upgrade that fails after the point of no return rolls back
  by itself, and `rollback.sh` / `rollback.ps1` do it by hand; they restore `docker-compose.yml` and `infrastructure/`
  from `install-state/pre-upgrade-files/` and revert the database schema while `.env` still names the new version. If the
  previous version cannot start either, make sure the recovery point taken before the upgrade is stored outside the
  installation (another disk or your bucket), stop and remove the installation (`docker compose down -v` in its folder;
  on Windows remove ErezAgent from the computer as the Deployment Guide describes), unpack the release into a new empty
  folder with no `.env` and run `bash install.sh --recover` there (Windows: `.\install.ps1 -Recover`). It needs only the location of the recovery point and your recovery key and refuses to run
  while the old installation and its data exist. When a release contains a database change that cannot be reversed, the
  upgrade says so before the point of no return and names the safety copy as the way back; a rollback across it names it
  and says it stays.
- **Interrupted upgrade**: run the same upgrade script again. It explains where the upgrade stopped and offers to
  continue it, go back to the safety copy taken before it, or stop. Unattended runs need `--continue-upgrade` or
  `--rollback-upgrade` (`-ContinueUpgrade` / `-RollbackUpgrade` on Windows).
- **Image verification** (signed build list since v4.120.0): every release publishes a signed list of its
  images, each with its digest. After the images are downloaded, the install, upgrade and recover scripts and
  the web installer compare every image on the computer with that list. When the list cannot be read or checked,
  or one image differs, they stop before any service is started, name the image and change nothing that is
  running. Run the same command again (it downloads the images again); on a computer that cannot reach
  `downloads.erezagent.com`, copy `build.json` from the release folder and set `EREZAGENT_DEPLOY_BUILD_LIST` to
  its path. Do not work around a mismatch; if it stays, ask your provider. A release older than 4.120.0 has no
  such list and the scripts print "The images were NOT verified" and continue. The emergency rollback only warns
  and continues, since getting back to a known-good state takes priority there. When a release also publishes a
  cosign key (`installer/cosign.pub`) and `cosign` is installed, each signature is verified as well.
- **Withdrawn versions** (since v4.120.0): before an installation or an upgrade changes anything, the scripts and
  the web installer read the vendor's signed list of withdrawn versions. A version on it is not installed
  ("Version <version> was withdrawn and is no longer installed. Choose a later version."). When the list cannot
  be read, the run stops and says so; restore the connection to `downloads.erezagent.com` and run the same
  command again. A rollback and a recovery never wait for this list.
- **Update Planner** (Platform Management, see section 12) tells you what an available update
  actually involves before you run it -- downtime estimate, backup readiness, migration
  requirement, and risk level.
- **Migrations** run automatically on container start (`entrypoint.sh` calls `alembic upgrade
  head`) for both a fresh install and a normal upgrade -- manual migration commands are rarely
  needed outside of troubleshooting (see section 19).
- **Data-volume ownership** (since v4.87.0): install, upgrade, and rollback scripts repair ownership of the data
  directories the app writes to (`/vault`, `/repos`, `/creative-assets`, `/generated-documents`,
  `/persona-assets`) automatically -- no manual `chown` step. Since v4.106.1 the same repair also hands the backup
  folder itself to the application user when it is the one the installer made (`./backups`), because recovery points are
  assembled in it and a Linux host would otherwise refuse the write; it never changes what is inside the folder, leaves a
  folder that is already writable alone, and for a folder you chose with `BACKUP_HOST_PATH` that holds your own files, or
  one whose owner cannot be changed (for example a share that maps root away), changes nothing and prints the exact
  `chown` / `setfacl` command. Upgrade scripts also append any environment keys
  missing from your `.env` (the shell, PowerShell, and web installers share one identical list of known keys) without touching values you already set, and an `.env` with no trailing newline is handled correctly.
- **Kubernetes shared storage** (since v4.87.0): the Helm chart now provisions shared `ReadWriteMany` volumes
  `<release>-vault` (documents and vault notes) and `<release>-assets` (creative assets, generated documents,
  persona images) in addition to `<release>-repos`, because `api` and `worker` run in separate pods. They need an
  RWX-capable storage class; check that your storage class supports `ReadWriteMany` before `helm upgrade`
  (`vaultStorage` / `assetsStorage` in `values.yaml`, see `KUBERNETES.md`).
- **Backups and retention**: the daily retention job (section 10) waits for a completed backup, so a failing backup
  schedule also pauses retention. Backup Center shows the last completed backup.
- **Initial plan selection** (since v4.51.0): every installer now prompts for a real commercial
  plan (Starter through Enterprise) instead of the old placeholder tier list. This only sets a
  starting preference for the Plan & Billing screen (section 11) -- your trial always gets full,
  generous limits regardless, and you (or any customer you're setting this up for) can change
  plans, or receive a free/custom grant, at any time afterward without conflict.
- **Android Customer Delivery** needs roughly 11 GB of additional disk for its build image (about 4 GB to
  download). Install and upgrade no longer download it on every run: it is downloaded on request
  (`--with-android` / `-WithAndroid`, or the install prompt), when it is already in use, or automatically the first
  time an Android app is built, and not again while its toolchain is unchanged -- see `docs/DEPLOYMENT_GUIDE.md` for the real
  `/dev/kvm` hardware-acceleration prerequisite (Android builds still work without it, just slower).
  Generated apps use Expo SDK 58 (React Native 0.88, Android API 37 toolchain); an Android build image left
  over from an earlier release is detected as out of date and rebuilt on the next Android build (10-20 minutes)
  if the upgrade could not pull the current one.
  Signing-credential management is owner-only: `POST /api/mobile/projects/{project_id}/signing`
  stores a project's Android keystore Fernet-encrypted at rest and tenant-isolated; every read
  returns only a `fingerprint_sha256`, never the raw key.
- **Upgrading to v5.3.0 (the phone app for running the business):** version 5.3.0 installs over v4.119.0 or newer. Upgrade from **Settings > System Updates** or with the upgrade script as usual. Three database updates run by themselves and add no business rows; System Health then shows migration head 737. There is no new setting and nothing to edit. After the upgrade, people download the phone app again from **Settings > Mobile App** and install it over the current one; it keeps its data. The new app is about 70 MB smaller because it plays the getting-started videos from your installation (the address people sign in to), which a reverse proxy in front of the web app already passes through. A partner phone app must be built again with 5.3.0 and uploaded (see "A partner phone app instead of the standard one"). Mobile projects built for you now use the newer Expo version; the first Android build after the upgrade may prepare the updated build environment once if the upgrade could not pull it.
- **Upgrading to v5.2.0 (a 30-day free trial, license entry from the first screen, limited mode):** version 5.2.0 installs over v4.119.0 or newer. Two database updates run by themselves; System Health then shows migration head 734. Nothing needs to be edited. The `EREZAGENT_INSTALL_DATE` setting is no longer used; you can leave it in `.env`, it is ignored. An installation whose free trial already ended before the upgrade opens in limited mode: its data stays readable and exportable, and full use returns when a license is entered. The first project task after the upgrade prepares the updated build environment once, so it can take a few minutes longer; if a project depends on an old Node.js version, update its packages.
- **Upgrading to v5.1.0 (skills for every department, reference figures):** version 5.1.0 installs over v4.119.0 or newer. Six database updates run by themselves; System Health then shows migration head 732. The upgrade scripts add one optional setting, `COMPANY_MARKET`, empty; nothing needs to be edited (on Kubernetes the same setting is the optional value `configMap.COMPANY_MARKET`). An Israeli company whose main market was never chosen sees one notice inviting the owner to choose it in **Platform Management > Localization**. The installation fetches the signed reference figures from `downloads.erezagent.com` once a day, the address it already uses to check for updates; without internet it keeps the figures it has, and the administrator can enter new ones by hand.
- **Upgrading to v5.0.4:** version 5.0.4 installs over v4.119.0 or newer. It adds two database updates (System Health shows migration head 726) and the setting `EREZAGENT_EULA_ACCEPTED_SHA256`, which the upgrade scripts add on their own. After the upgrade, if the License Agreement has not been accepted for this installation yet, the instance administrator accepts it once on the agreement page; until then their changes are paused (signing in, the emergency stop and the pause of automatic AI work stay available) and everyone else keeps working. Upgrading from 5.0.3 is recommended.
- **Upgrading to v5.0.3:** version 5.0.3 installs over v4.119.0 or newer, like 5.0.2. There is no database update and no new setting, and System Health keeps showing migration head 724. Nothing changes in how the product works; upgrading from 5.0.2 is optional.
- **Upgrading to v5.0.2 (accepting the License Agreement, wholesale tax settings, security reporting):** version 5.0.2 installs over v4.119.0 or newer, like 5.0.0. Upgrade from **Settings > System Updates** or with the upgrade script as usual. Two database updates run by themselves; they add no business rows and a rollback undoes them. System Health then shows migration head 724. After the upgrade, the system administrator of the installation is asked once, in the web app or the phone app, to read and accept the License Agreement; everyone else sees a short notice and keeps working as usual. The **License Agreement** section of **Settings** shows who accepted which version, when and how. The installers now ask for the acceptance before they install or recover and write it to four new `.env` keys (`EREZAGENT_EULA_ACCEPTED_VERSION`, `EREZAGENT_EULA_ACCEPTED_AT`, `EREZAGENT_EULA_ACCEPTED_BY`, `EREZAGENT_EULA_ACCEPTED_CHANNEL`); the upgrade adds the four keys empty and leaves them empty, because the acceptance of an upgraded installation is given in the app. Do not fill them in by hand. A vendor that sells through partners records the accountant's tax answers on the new **Tax settings** view of Wholesale before partners can buy on credit.
- **Upgrading to v5.0.1 (Windows on 8 GB computers, revised legal documents):** version 5.0.1 installs over v4.119.0 or newer, like 5.0.0. There is no database update and no new setting; upgrade from **Settings > System Updates** or with the upgrade script as usual. A Windows computer with 8 GB of memory that stopped at the memory check now installs with the new installer package and needs no extra option.
- **Upgrading to v5.0.0 (Google Search Console, partner licenses, conditions that close by themselves):** version 5.0.0 installs over v4.119.0 or newer. An installation on an older version is refused before anything changes; upgrade it to the latest 4.121 release first, then to 5.0.0. Take a recovery point first (Backup Center), then upgrade from **Settings > System Updates** or with the upgrade script as usual. Two database updates run by themselves; they add no business rows, there is nothing to do by hand and no new setting in `.env`. To use Google Search Console, turn on the **Google Search Console API** (and the **Google Analytics Admin API** for choosing a venture's Analytics property) in the Google Cloud project of your Google sign-in app and add the read-only Search Console scope to its consent screen (section 7). If a support mailbox was connected before v4.121.0, look at **Automated mail to review** in the AI Service Desk (section 7). On Kubernetes the chart version now equals the application version (5.0.0). The phone app shows the corrected customer screens and dismissing after you download it again from **Settings > Mobile App**. System Health then shows migration head 722.
- **Upgrading to v4.121.0 (WhatsApp for the owner, avatar videos, installation settings in the app):** take a recovery point first (Backup Center), then upgrade from **Settings > System Updates** or with the upgrade script as usual. Thirteen database updates run by themselves; there is nothing to do by hand and they add no business rows. **Migration 719 is one-way:** the Stripe and PayPal webhook values saved with a workspace's or a venture's payment connection are from now on kept encrypted only, and a rollback does not put them back in readable form; the way back is the recovery point you took before the upgrade. The document renderer image is about 577 MB larger (it now carries ffmpeg for the AI-generated label of avatar videos), so the first pull takes longer and needs that much more disk space. WhatsApp and avatar videos stay off until an owner turns them on; the WhatsApp App Secret and verify token can now be saved under **Settings > Installation > Connection keys**. If the same WhatsApp number was connected in more than one workspace, the oldest connection is kept and the others are disconnected. Grafana alerts now reach you through the application and your linked Telegram chat; the upgrade adds the shared secret Grafana uses to `.env` by itself. The alert that the application itself is down still uses `TELEGRAM_BOT_TOKEN` and `TELEGRAM_OWNER_CHAT_ID` from `.env`. An existing `.env` that still holds settings no longer written by the installers starts and works as before. On Kubernetes, six fine-tuning values left the chart (Kubernetes guide). System Health then shows migration head 720.
- **Upgrading to v4.120.1 (your own connections for every account; Outlook, OneDrive and IMAP):** upgrade from **Settings > System Updates** or with the upgrade script as usual. One database update runs by itself during the upgrade; there is nothing to do by hand, it adds no business rows and a rollback undoes it. System Health then shows migration head 707. No new setting in `.env` and no new Helm value.
  - **What changes for people.** Every owner, operator and observer account can connect its own mailbox, calendar and files under **Connectors > Only me**. Connections that owners made before keep working and stay in use.
  - **If you use Microsoft.** To offer Outlook mail, Outlook calendar and OneDrive, open your app at entra.microsoft.com, **App registrations**, and under **API permissions** add the delegated Microsoft Graph permissions `Calendars.Read`, `Contacts.Read` and `Files.Read` beside the ones it already has. To let people connect personal Outlook.com accounts, set **Authentication > Supported account types** to **Accounts in any organizational directory and personal Microsoft accounts** and keep `MICROSOFT_TENANT=common`. The redirect address does not change. Section 27, "A person's own mailbox, calendar and files", has the full steps.
  - **If you do not use Microsoft.** Nothing to do. The three Microsoft connections are shown as "Not set up on this installation"; Gmail, Google Calendar, Google Drive and a mailbox by IMAP are offered as before.
  - **If you roll back to v4.120.0,** connections made with Outlook, OneDrive or IMAP since the upgrade are removed, and Personal Finances monitoring of such a mailbox is removed with them (the documents it already kept stay); the people connect again after the next upgrade. Google connections are kept.
  - **Images.** The `api`, `worker` and `frontend` images change.
- **Upgrading to v4.120.0 (licenses that arrive online, white label, more on the phone):** let the upgrade take its recovery point. Eleven database steps run on start (696 to 706); all can be undone by a rollback and none adds business rows. System Health then shows migration head 706. The Claude models in use do not change at the upgrade: see "Current Claude models (v4.120.0)" for the proposal that moves the installation to Claude Sonnet 5.6 and Claude Opus 5.6.
  - **From v4.119.x or earlier**, give the older script the archive address once, because it looks for the release in a place customers cannot reach (and **Settings > System Updates** of those versions does not announce v4.120.0). On Linux and macOS, in the install folder: `cd /opt/erezagent` and then `sudo EREZAGENT_DEPLOY_ARCHIVE_URL=https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip bash installer/upgrade.sh 4.120.0`. On Windows, in PowerShell as administrator, in the folder you installed from: `$env:EREZAGENT_DEPLOY_ARCHIVE_URL = "https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip"` and then `.\installer\upgrade.ps1 4.120.0`. Or use the web installer of v4.120.0. The script downloads the release, keeps the installer files it replaces in `installer.backup-<time>`, and continues with the upgrade script of v4.120.0. A trial keeps its remaining days and a license you have keeps working; the Deployment Guide ("Upgrading from v4.119.x or earlier") also covers a computer without internet access. From v4.120.0 on the scripts read the signed release information by themselves; the signature check needs OpenSSL 3 (on Windows on the PATH or from Git for Windows; on Rocky Linux, AlmaLinux and RHEL 8, which keep OpenSSL 1.1.1, install it beside the system's copy with `sudo dnf install epel-release openssl3`, and the scripts use `openssl3` by themselves).
  - **Outbound access.** Allow outbound HTTPS (port 443) from the api and worker containers to `license.erezagent.com` and `downloads.erezagent.com`, and from the computer that runs the upgrade to `downloads.erezagent.com` (Deployment Guide, "Outbound addresses").
  - **New settings.** The upgrade adds `LICENSE_SYNC=on`, an empty `LICENSE_ACTIVATION_CODE` and an empty `LICENSE_TEST_NOW` to `.env`, and updates `VENDOR_CONTACT_EMAIL` and `VENDOR_RENEWAL_URL` when they still hold an earlier default. For a site with no internet set `LICENSE_SYNC=off` and restart the api and the worker.
  - **Your license.** A license file you already have keeps working to its end date. To receive the license online, enter an activation code from the customer portal under **Settings > License and installation**.
  - **Board reviews** that nobody decided are closed at the first run after the upgrade and listed under History on Executive Governance as closed by the system. A review that is already closed can no longer be decided; a page that was open before says so and asks you to refresh.
  - **The phone app.** Download it again from **Settings, Mobile App** and install it over the current one.
- **Upgrading to v4.119.0 (the Windows installer on WSL 2):** run the upgrade as usual (`bash installer/upgrade.sh 4.119.0`, `.\installer\upgrade.ps1 4.119.0`, or the web installer). There is no database change, no new setting in `.env`, no new Helm value and no new service.
  - **Windows.** New installations run in WSL 2 in ErezAgent's own distribution, with no Docker Desktop. An installation on Docker Desktop is upgraded in place and keeps running there. To move it to WSL 2, keep its `.env`, take a recovery point if you may want its data, run `docker compose down` in its folder and install this release with that `.env`; the new installation starts with empty data unless you restore the recovery point (Deployment Guide, "An installation that already runs on Docker Desktop").
  - **Local AI.** The `api` and `worker` services now know `host.docker.internal` as the computer they run on, so a local AI server there is reached at its default address. On Linux it must listen on an address the containers reach, not only `127.0.0.1`; the upgrade says so when it finds one that does not (Deployment Guide, "Local AI server on the same Linux computer").
  - **Images.** The `api`, `worker` and `frontend` images change.
- **Upgrading to v4.118.0 (getting-started videos, new e-mails from chat, clearer business figures):** run the upgrade as usual (`bash installer/upgrade.sh 4.118.0`, `.\installer\upgrade.ps1 4.118.0`, or the web installer). The release notes list every change; this is the administrator's summary.
  - **Before you start.** Let the script take its recovery point and keep it. One database change cannot be undone: it clears the "first action" milestone of the Getting Started journey where it was recorded from the Readiness Check's own test run, so the step waits for a real action. To return to v4.117.1, restore the recovery point taken before the upgrade; a schema rollback alone does not bring that milestone back. The other database changes can be rolled back and insert no sample, customer or business rows. There are no new settings in `.env`, no new Helm values, no new ports and no new services.
  - **What changes for agents.** The six built-in agents that chat and voice requests are routed to (Market Analyst, Research, CFO, Investment Manager, DevOps and QA) are switched on, except in a workspace whose owner switched one of them off. Every built-in agent's daily token budget that still has its original default becomes four times as large; a budget an owner set is kept, and monthly cost budgets do not change (section 5, Per-agent policy). The CEO agent gains the skill that writes a new e-mail from the owner's words; every such e-mail waits for approval.
  - **Images.** The `api`, `worker`, `frontend` and `data-gateway` images change. The frontend image is about 140 MB larger: it carries the four getting-started videos (about 70 MB), which the web app plays without reaching any other site, and the phone app it offers has its own copy so it plays them without a connection. Allow for this in disk space and in a private registry.
  - **Business data.** A column that holds a person's name is now replaced by a code by default; on a data source connected before, the owner reads its structure again to apply it.
  - **After the upgrade,** System Health shows 4.118.0 and migration head 695. Ask people to update the phone app.
- **Upgrading to v4.116.1 (the working day end to end: meetings by voice, approval cards, notices, the Board's model):** run the upgrade as usual (`bash installer/upgrade.sh 4.116.1`, `.\installer\upgrade.ps1 4.116.1`, or the web installer). The release notes list every change; this is the administrator's summary.
  - **Before you start.** Let the script take its recovery point and keep it. Both database updates can be rolled back; they change no table and insert no sample, customer or business rows. There are no new settings in `.env`.
  - **One approval after the upgrade.** No model changes by itself. Once the services have started, the installation's administrator finds **Run planning and the Board on the premium model** in **Self-Improvement**, also when a proposal with this name was approved before: it now includes the Board's own discussion. Approve it, or reject it to keep the models in use; **Propose a rollback** undoes it in one step. The premium model costs more per call than the standard one.
  - **What owners will notice.** An owner's spoken yes to a meeting that was just read back books the meeting; the approval is recorded with the owner as the person who approved it. Typed requests, operators, agents and connected MCP clients wait in Approvals as before. Sending a goal to the Board, a Board discussion, generating a plan and breaking down a goal now answer at once and finish in the background, so the worker service must be running for them to complete.
  - **E-mail links.** If outgoing e-mail is set up and the installation's address is `localhost`, the Readiness Check now says so. Set `DOMAIN` (or `API_BASE_URL`) in `.env` to the address people reach the installation at.
  - **After the upgrade,** System Health shows 4.116.1 and migration head 680. Ask people to update the phone app.
- **Upgrading to v4.114.0 (the new phone app, two-step sign-in with backup codes):** run the upgrade as usual (`bash installer/upgrade.sh 4.114.0`, `.\installer\upgrade.ps1 4.114.0`, or the web installer). The release notes list every change; this is the administrator's summary.
  - **Before you start.** Let the script take its recovery point and keep it. One database change cannot be undone: it clears the stored details of earlier memory searches and of notes saved to a Personal folder from the shared skill run history, so they stay private to their owner; the memories and notes themselves are not touched. To return to v4.113.1, restore the recovery point taken before the upgrade: a schema rollback alone does not bring those details back.
  - **What runs.** Five database updates run on start and insert no sample, customer or business rows: backup codes and the two-step requirement, personal phone device rows, the plan limit for added documents and the phone-notification setting, and the time of a password reset by e-mail. Two settings are added to `.env` with your values kept: `MOBILE_SESSION_MAX_DAYS=90` and `VOICE_DAILY_CHARS_PER_USER=0` (section 15). There is no new required setting and no new startup check. The api, worker and frontend images change; the frontend image is larger because it carries the phone app. The worker runs 195 scheduled jobs: one new daily job (09:30 UTC, and once when the worker starts) offers the proposal to move agents to the current Claude models; it only creates a proposal and changes nothing by itself.
  - **Sessions.** Sessions opened before the upgrade keep working until they end (7 days at most), and a phone signed in before the upgrade keeps its phone limits. The previous phone app keeps working until its next sign-in; after that it needs the new app to approve or reject. People install the new app from **Settings, Mobile App** (section "Installing the phone app"), sign in again and, to stay signed in for up to 90 days, use two-step sign-in.
  - **Two-step sign-in.** Nobody is asked to set it up until an owner chooses who must use it (section "Two-step sign-in"). People who already use it keep working; their backup codes are created when they next turn it on or ask for a new set.
  - **What owners will notice.** A booking, move or cancellation that would e-mail someone outside the workspace waits in Approvals with the exact invitation. A runbook step that sends, deletes, deploys, restarts or pays is approved by an owner only, and **Mark resolved** needs a resolution note. Staff role definitions gain two rights, approve runbook step and delete incident. System Health details are shown to owners only. Notices, e-mails and approval texts follow each reader's language.
  - **A script of your own** that calls `POST /api/system/update/check` on an installation with several workspaces must sign in as the installation's administrator; `GET /api/system/update` has one new field, `can_check`. A reverse proxy of your own must pass `/app/erezagent.apk` and `/app/erezagent.json` to the frontend; the shipped Caddy file and Helm chart already do.
  - **After the upgrade, check:** System Health shows 4.114.0, migration head 665 and healthy services; Settings, Mobile App shows the app of this version; Settings, Two-step sign-in shows **Who must use two-step sign-in**. Take a fresh recovery point once you are satisfied.
- **Upgrading to v4.113.1:** run the upgrade as usual (`bash installer/upgrade.sh 4.113.1`, `.\installer\upgrade.ps1 4.113.1`). There is no database change and no new `.env` setting. An installation without a recovery key no longer needs `--skip-backup` / `-SkipBackup`: the upgrade takes the local pre-upgrade backup and says so, also when the version being upgraded from is v4.113.0 or earlier. See "The safety copy before an upgrade or a rollback" above. For the phone app, install the new version over the previous one; on a first start enter the server address on the sign-in screen.
- **Upgrading to v4.113.0 (installers, upgrades and recovery):** run the upgrade script or the web installer as usual (`bash installer/upgrade.sh 4.113.0`, `.\installer\upgrade.ps1 4.113.0`). Nothing needs configuring: there is no database change and no new `.env` setting. An upgrade interrupted under 4.112.x can still be continued or rolled back. The macOS web installer is now one file for each processor (`-macos-apple-silicon` and `-macos-intel`). Settings > System Updates reads the ErezAgent-Deploy releases and the update status API returns `update_commands` as `upgrade_linux_macos` and `upgrade_windows` instead of the earlier four keys; update any script of your own that read them. See "Installing over an existing `.env`" and "The way back when the previous version cannot start" above.
- **Upgrading to v4.111.0 (the right model for each stage of the work, a quieter Security page):** run the upgrade script or the web installer as usual. Four database updates (657 to 660) run on start: they add a record of each model choice and a record of verified results by kind of work, a few extra fields on call records, finished-work results and proposals (including the spending cap of a comparison), nine routing settings for kinds of work that had none, and the read-only skill Explain model choice; they add no sample, customer or business rows, and a new installation still starts empty. They also keep, next to a project's build engine and a record type's extraction preference, the engine your choice pointed to when you saved it, and add fields that tie a measured campaign result to the models that made its creative work. There is no new environment variable, no new Helm value and no change to the installer or the Caddyfile. After the upgrade System Health shows 4.111.0 and migration head 660. Which model answers does not change on the day you upgrade: the standard models stay in use until enough verified results build up, and models you chose stay as you set them (section 28). Two new proposal types appear in Self-Improvement, a comparison of a new model and a rollback of a model, routing or quality change. Savings figures can be lower than before because reuse of an earlier result is no longer counted as money saved. The next morning message reaches Telegram and e-mail without changing a setting, and the Security page shows fewer open items after the next nightly scan. For e-mail, `EMAIL_PROVIDER=mock` keeps notices in the app and on Telegram: set it to `gmail` (after connecting Google in the Connectors page, with `EMAIL_FROM_ADDRESS` set to your address) or to `sendgrid` with its key, then restart the api and worker.
- **Upgrading to v4.110.0 (financial administration, personal savings and accountant readiness):** run the upgrade script or the web installer as usual. The database updates run on start: they add the tables for financial documents, recurring expenses, findings, supplier requests, accounting periods and packages, a retention setting (7 years) and five assistant skills; they insert no rows, are reversible, and a subscription is linked to a business only where the workspace has exactly one business. There is no new environment variable, no new Helm value, no change to the installer or the Caddyfile, and nothing to configure.
  - **What people will notice.** Nothing is read until an owner allows a mailbox under Executive Office > Personal Finances, and nothing is sent to a supplier without an approval. Approving a finance savings opportunity now creates an approval to decide. Renewal reminders appear once per renewal. The Finance Department has two new tabs, Cost review and Accounting & CPA Readiness, and the subscription form works out the monthly cost on the server.
  - **Allowing a mailbox needs** the person's own mailbox connection (Connectors > Only me, which already asks for read access), the workspace's AI analysis consent and, for local-only workspaces, a private model.
  - **After the upgrade, check:** System Health shows 4.110.0, migration head 656 and healthy services; Executive Office shows a **Personal Finances** tab; the Finance Department shows the two new tabs; the worker starts without errors (the mailbox job finds nothing to read until a mailbox is allowed).

- **Upgrading to v4.109.0 (Hebrew and right-to-left on every page):** run the upgrade script or the web installer as usual. Two small database updates run on start and insert no rows: one adds each person's interface language (nobody has one chosen at first) and one adds the message keys that let the updates raised for your attention appear in Hebrew; both are reversible. A third, data-only update rewrites the descriptions of a few built-in skills and agents so they no longer mention internal file or function names; it only changes a description that still has its shipped text, so one you edited yourself is left as it is. There is no new environment variable, no new Helm value, no change to the installer or the Caddyfile, and nothing to configure.
  - **What people will notice.** Nothing changes until a person chooses: everyone starts as before. Anyone can then pick English, Hebrew or Automatic under Settings > Appearance > Interface language. A few screens (plan limits, routines, the autonomy dial, memory privacy review, browser tasks, personal connections, the Telegram link, the MCP tool policy, the Canva connector and the Security findings list) used to follow the language the assistant answers in and now follow the interface language. Updates and notes stored before the upgrade (an attention update, a statement note, a rejected cost-import line) keep their English wording.
  - **After the upgrade, check:** System Health shows 4.109.0, migration head 648 and healthy services; Settings > Appearance lists **Interface language** next to the theme; choosing Hebrew mirrors the page (menu on the right) and the Hebrew letters are drawn with the bundled font (the browser's network log shows the font file from the application's own address and no request to another site).
- **Upgrading to v4.108.0 (light appearance, a quieter Security page, bundled fonts):** run the upgrade script or the web installer as usual. Migrations 644 and 645 run on start and insert no rows: 644 adds a rule and a reason to security findings and fills the rule of existing coding-style notes of the usual kinds, so they are grouped at once; 645 adds each person's appearance choice (everyone starts on Dark). Both are reversible. There is no new environment variable and no new Helm value.
  - **Infrastructure files.** The Caddyfile no longer allows `https://fonts.googleapis.com` or `https://fonts.gstatic.com`, because the web application now carries its own fonts (it also shows them correctly without internet access). An unedited Caddyfile is replaced for you (the previous copy is kept and Caddy is restarted). If you changed yours, the upgrade keeps it and writes `infrastructure/caddy/Caddyfile.new`: in each of the three `Content-Security-Policy` lines change `style-src 'self' 'unsafe-inline' https://fonts.googleapis.com;` to `style-src 'self' 'unsafe-inline';` and `font-src 'self' https://fonts.gstatic.com;` to `font-src 'self';`, then run `docker compose restart caddy`. Leaving the two hosts in does no harm. The frontend's own nginx header files are part of the image and need no action. On Kubernetes nothing needs to change: the frontend image sends the new policy and the chart's ingress adds none.
  - **Grafana.** `rules.yml` and the grafana service in `docker-compose.yml` change as described under Grafana (section 17). An edited copy is kept; copy the two settings by hand if you want the quieter alerts.
  - **Security.** Other existing findings get their kind on the next scan, which also sets aside the harmless "password" look-alikes. A very large project can exceed the 10 minute limit of a project's secret scan; the scan is then reported as not run, never as clean.
  - **Agents.** A built-in agent added by a later release now gets the skills of its department when it is created (nothing that sends outside, pays or runs code elsewhere, and no personal-data skill). Agents you already use keep exactly what they hold, and a skill you removed is never added again.
  - **After the upgrade, check:** System Health shows 4.108.0, migration head 645 and healthy services; the side menu footer shows the Light / Dark / System control and Settings > Appearance works; the browser's network log shows no request to Google for fonts; after the next scan the Security page shows vulnerabilities first and the coding-style notes as one line per kind; Grafana's log has no "database is locked" lines and its alert list shows no rule in an Error state.
- **Upgrading to v4.107.1 (shekel prices and Israeli VAT at checkout):** run the upgrade script or the web installer as usual. Migration 640 runs on start. It adds the currency fields and the VAT setting, marks every existing subscription as a dollar subscription and inserts no rows; existing subscriptions, prices and invoices do not change. There is no new environment variable, no new Helm value and nothing to configure: the VAT rate is 18% until the platform owner changes it under Licensing > Plans. Shekel prices use the exchange rate the installation already refreshes every day. Before the first shekel sale, check with your payment provider that your account can accept shekels, and make one small test purchase. **Going back:** rolling back to v4.107.0 removes the new fields and the VAT setting. Do this only before a shekel purchase was made: the shekel amounts of purchases are kept in those fields, while their dollar equivalents stay on the invoices.
- **Upgrading to v4.107.0 (Personal Assistant):** upgrade straight from v4.106.2 or an earlier v4.106.x with the upgrade script or the web installer. The release notes list every change; this is the administrator's summary.
  - **Before you start.** Let the script take its safety recovery point (do not use `--skip-recovery-point` / `-SkipRecoveryPoint` this time) and keep that point. One step cannot be rolled back: migration 639 permanently removes the saved inputs and outputs of earlier runs of personal skills (recall, personal tasks, goals, briefing, Personal notes) from the skill run history, so they stay private to their owner; the tasks, notes and conversations themselves are not touched. If a workspace is set to keep AI work on this machine (`local_only`), register a local model (Ollama) first or change the mode: from this version such a workspace refuses AI work when no private model is available.
  - **What runs.** Migrations 615 to 639 run on start and insert no business rows. The new indexes are built without blocking the tables. The scripts add the new optional settings to `.env` and keep your values: `BROWSER_ACTION_ENABLED=false`, `BROWSER_ACTION_MAX_STEPS=20`, `PLAYWRIGHT_MCP_TOKEN` (generated when blank), `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` (blank), `PROMETHEUS_URL` (section 15). There is no new required setting and no new startup check. The api, worker, frontend and sandbox executor images change, the phone app has a new build, and the worker has 189 scheduled jobs (the new ones are in section 16).
  - **Docker.** The optional browser sidecar is in the compose profile `mcp` and is not started by a normal `docker compose up`; it no longer publishes host port 3101. Where the compose file includes the sidecar, the api and worker join one more internal network, so the first `up` recreates those two containers once. Browser tasks and the sidecar are not available on Kubernetes. On Kubernetes, give the worker the same public https `FRONTEND_URL` as the api if you want the Telegram webhook; without it Telegram is read by polling.
  - **What owners will notice.** (1) A venture that used the customer portal without a connected support mailbox has its portal AI replies held on the Approvals page until the owner turns on automatic replies in that venture's support settings; ventures with a connected mailbox keep sending automatically. (2) Google Calendar e-mails guests when a booking is made or moved; set "Google Calendar e-mails" to "Send no e-mails" on an appointment type to keep it quiet. One notice per workspace announces each of these two. (3) Work that was approved but not yet carried out at the upgrade is listed under Backup Center -> Recovery -> interrupted work for a confirmed resume or a cancel, and so are outreach e-mails whose earlier send did not complete. (4) E-mail and invoice sends always wait for approval, each on its own, whatever an autonomy policy said. (5) Telegram: the webhook is registered by the installation itself, each owner links their own chat, and after any restore the chat is linked again (section 7). (6) Outside MCP clients get "pending approval" for every tool that changes something; servers you already connected keep their tools, so review each server's allowed tools once (section 7). (7) A routine created in the web app asks before every run by default, a schedule saved before the upgrade stays off until an owner switches it on, and a workflow whose steps can reach a customer asks before it runs. (8) One morning message per person replaces the two earlier messages. (9) A personal task saved earlier without an owner is read-only. (10) A change asked for by voice is read back and needs a yes. (11) A data export contains the requesting owner's personal items and the shared business data. (12) Reading a person's own mail, calendar and Drive needs the AI-analysis consent, and the earlier background copy of workspace mail into shared memory has ended. (13) Older notes that were saved for the whole workspace are listed for the owners' decision on the Memory page (Privacy review). (14) Plan limits apply to new purchases and plan changes (section 11); existing subscriptions keep what they have. Section 27 describes each of these.
  - **Installations with several workspaces.** Every workspace now uses the same built-in skills, and changing one is an installation-wide change for the instance administrator (a skill the upgrade cannot tell apart from a workspace's own is left with that workspace and named in a notice). While any workspace is `local_only`, an AI call that cannot be tied to a workspace is refused. A provider needs v4.107.0 or later to receive a customer's "plan limit reached" status.
  - **After the upgrade, check:** System Health shows 4.107.0, migration head 639 and healthy services; Attention and Approvals for the upgrade notices and held replies; Backup Center -> Recovery for interrupted work, then take a fresh recovery point; Customer Readiness for the Telegram item and the list of ventures that reply automatically; AI Resources -> MCP servers for each server's allowed tools; Workflows and Routines for the schedules you still want; Plan & Billing for the new limits.
  - **Going back.** To return to v4.106.2, restore the recovery point taken before the upgrade. Because of the one-way step the database cannot be returned to its earlier state by a schema downgrade alone: `rollback.sh` / `rollback.ps1` would also remove what the release added (reminders, assistant settings, Telegram links, routine schedules, the decision journal, drafts and personal connections), and the removed run history would still be gone.
- **Upgrading to v4.106.x (recovery):** v4.106.0 was not released on its own, so an installation goes from v4.105.x straight to v4.106.1 or v4.106.2. Migrations 612 to 614 run on start. Nothing is protected until you set it up: in Backup Center, on the Recovery tab, add a destination away from the computer, create the recovery key (keep the printed Recovery Sheet; the installation never stores the key) and take the first recovery point (section 8). From v4.106.1 the install, upgrade, rollback and recover scripts hand the backup folder to the application user, so recovery points can be written on a Linux host; a folder you chose with `BACKUP_HOST_PATH` that holds your own files is left alone and the script prints the command to run. A recovery point that cannot be written now fails at once with a message that says what to do. From v4.106.2 a recovered installation can take a manual recovery point straight away (**Take a recovery point now** and **Backup Now**). `BACKUP_ENCRYPTION_PASSPHRASE` is no longer used. Claude Fable 5.2 is offered as a model and no routing default changes.
- **Upgrading to v4.105.0:** migration 611 runs on start and inserts no business rows. It adds the measurement and hypothesis records, two columns on tasks (the opportunity or process a Product or Operations task is about), ten practice evidence kinds, two outcome sources, three lifecycle causes and three practice skills. There is no new environment variable and no installer change. The worker has one more scheduled job (176 in all). After the upgrade, an operational or pricing policy activation can wait for an expert review if you have enabled a review policy; with no review policy nothing changes.
- **Upgrading to v4.104.0:** migrations 607 to 610 run on start and insert no business rows. 607 adds the reporter and kind to product signals and allows one live signal per source: where several live signals came from the same source, the oldest keeps its status and the others are dismissed (nothing is deleted); it also recomputes the reach of product opportunities from distinct identified reporters and resets the seeded minimum value of the product feature-gap scanner from 500 to 0. 608 adds the product lifecycle history, outcome targets and outcome readings, the minimum-reporters setting (empty means 2) and the read-only skill Assess Product Status; an opportunity keeps its current stage, and one the earlier model rule had already marked validated stays validated but has to pass the evidence check to reach the Board. 609 adds the pricing and SLA states for an unsent write and for a pending or failed verification, and makes an execution run's idempotency key unique per workspace instead of across all of them. 610 keeps one workspace layout per workspace, venture, project and view (the newest is kept, older duplicates are removed), renumbers duplicate policy versions of one scope after the highest existing version, adds the venture to integration heartbeats, and clears the two seeded workflow success rates (0.99 and 0.92) of workflows that never ran. No new setting and no installer change; the worker has 175 cron jobs (two new: `reconcile_product_lifecycle` and `reverify_pending_verifications`), and the images that change are api, worker and frontend. After the upgrade, an opportunity needs an owner-confirmed outcome target before it can go to the Board, and on a workspace with two owners the requester of a pricing, SLA credit or business policy approval cannot approve it.
- **Upgrading to v4.103.0:** migrations 604 to 606 run on start and insert no business rows. 604 gives deals, leads, customers and deal stage history that have no workspace the workspace of their business (or the only workspace), adds the customer lifecycle columns, the four account-practice thresholds (all empty until you set them), the deal and budget link on tasks and the customer link on contracts, moves deals stored as stage `prospect` to `prospecting`, and makes a lead promote into at most one deal. 605 adds three tables (account evidence, customer health history, customer lifecycle events). 606 adds the Sales and Customer Success evidence kinds, outcome sources, expert domains and review subjects, and two skills. An existing customer keeps an empty onboarding-completed date (when onboarding finished was never recorded). After the upgrade the next customer evaluation (every 30 minutes) raises one task per open situation of each active customer (an open finding, or an onboarding that stalled past the days you set), so the first hour can bring Customer Success tasks for situations that already exist. No new setting and no installer change; the worker has 173 cron jobs (one new: `record_lapsed_contracts_job`), and the images that change are api, worker and frontend.
- **Upgrading to v4.102.0:** migrations 601 to 603 run on start and insert no business rows. 601 adds recorded-cost imports, a venture on budgets, the requester on approvals and the tax-rate setting; duplicate budgets are merged (the newest is kept), the stored budget actual is dropped (it is computed from the ledger), and payment reversals are recategorized so they are no longer counted as spend. 602 adds jurisdiction, facts, counsel flags and law sources to contracts; existing obligations are labeled AI analysis, `contracts.tenant_id` becomes required (a row that cannot be attributed to a workspace is flagged and the rule applies to new and changed rows), and the unused `contract.generate` action is retired. 603 adds the evidence kinds, expert credentials and outcome sources. No new setting and no installer change; the worker has 172 cron jobs (two new: `contract_sensor` and `expire_contracts_job`), and the images that change are api, worker and frontend.
- **Upgrading to v4.100.0:** migrations 582 to 595 run on start. 582 adds the canonical department key (departments of one workspace whose names differ only in case or punctuation are merged into one) and a project link on missions; 583 adds evidence columns for engineering reviews and certifications and the per-project switch for skipping a check (off by default); 584 adds campaign audience size and claim class and allows one open publish request per creative task; 585 makes a business policy go with the project or venture it belongs to, adds a foreign key on execution-run approvals and cancels duplicate Business Pulse tasks; 586 gives review jobs, signal-quality events and prompt versions a workspace, adds task completion columns and keeps one pending proposal per change (older duplicates are rejected with a reason); 587 gives AI resource capabilities a workspace, records what the second-agent check was and adds routing rows for practice packs; 588 removes three tables nothing used (`stripe_connect_accounts`, `reseller_commission_ledger`, `tool_permissions`); 589 adds the four practice tables; 590 experts, expert reviews and conditions; 591 the `generate-practice-pack` skill; 592 reviewer accounts, invitations and assignments; 593 clears the seeded protocol targets, the seeded growth budget and health number and the demo auto-approval trigger counts, only where still unchanged (it cannot be reversed); 594 replaces seeded agent text that names the platform owner or a fixed revenue target, only where the stored text is still unchanged; 595 adds two read-only skills. No business row is inserted, and no environment variable, installer step or setting is new. After the upgrade: an agent with no row in Agent Policies holds skills rated high or critical for approval until you save a policy for it (section 5); Department Evolution shows "Target: not set" until the owner sets targets; nothing is held back by an expert review until you register an expert and approve a review policy (section 26); a campaign or project execution session grants at most `CAMPAIGN_SESSION_*` / `SANDBOX_SESSION_*` rounds and minutes; on a shared installation, briefings, digests and connector notices go to the workspace they belong to; ten feature flags that did nothing are removed; and the worker has 170 cron jobs (six new: section 16). A rollback past 593 keeps the cleared targets cleared.
- **Upgrading to v4.99.0:** migrations 575 to 581 run on start and are additive: 575 adds venture, project and customer scope to capability gaps, with a tenant that can no longer be empty (on a shared install with rows that cannot be attributed, the rule applies to new and changed rows only); 576 protects approval records and the execution audit log against edits and removal by the application, adds version counters to the objects approvals are pinned to, idempotency keys and failure kinds to connector actions and an idempotency key to expenses, and removes stored business-policy fields that had no effect; 577 adds venture and project to Waiting For entries and a task link to hand-off delegations; 578 adds the gap link on scenarios, exact-cent capital amounts with a capital ledger and `insufficient_data` as a calibration rating; 579 creates the six outside-work tables (providers, engagements, briefs, deliverables, spend entries, fulfillment settings); 580 adds the `retired` policy status and three skills granted to the CEO and COO agents; 581 removes two never-used values from the outside-work tables (the ledger kind `adjust` and the delivery status `quarantined`) and lets a whole workspace be deleted in one statement. Nothing is inserted on a new installation, no environment variable or installer step is new, and outside sourcing stays off until an owner enables it (section 25). Three background jobs are new (section 16) and the worker has 164 cron jobs. After the upgrade: review runs left open by earlier releases are closed on the first hourly run; a connector write left executing is shown as an unknown outcome with an Attention item; the new retention rules only report for their first 7 days; voice in `local_only` mode needs a local Voicebox service; and gap status changes, department gap actions, retrying a failed apply and the outside-work approvals are owner-only. `VENTURE_GLOBAL_MONTHLY_CAP_USD` (default 500), `VENTURE_NEW_SERVER_APPROVAL_REQUIRED` (default true) and `VENTURE_RECURRING_APPROVAL_THRESHOLD_USD` (default 10, now also applied to a one-time cost) are enforced by the spend gate and when an expense is recorded.
- **Upgrading to v4.98.0:** migration 574 runs on start: the vault notes table and the three note skills get neutral names, and the Obsidian connection is removed with its connector row. The upgrade script points the vault volume at `/vault`; notes, documents and files are kept and agent grants move to the renamed skills. Old `OBSIDIAN_*` lines in `.env` are ignored and can be deleted. A development setup that bind-mounts the old vault folder renames it to `vault/`. Import your own notes from the Memory page (Notes folder, .zip).
- **Upgrading to v4.97.1:** no migration and no setting change. Decision Lab amounts now read in one style (`$12,500`; a negative as `-$2,400`), and the API and worker images carry updated tracing libraries (OpenTelemetry 1.45.1). Tracing behaves as before.
- **Upgrading to v4.97.0:** migrations 572 and 573 run on start. Scenario assumptions move into the Assumption Ledger with the same ids, and the old table is dropped. **Decision Lab** (Objective Center) lets the owner and operators build and evaluate scenarios; observers read only; the commit approval, the conversion into work and its rollback are owner-only. A model may propose the structure of a scenario only when **AI analysis** is allowed in Settings (masked text, no customer records); nothing else changes. A daily job measures the expected metrics of converted decisions.
- **Upgrading to v4.96.0:** migration 571 runs on start (one new column on `model_calls`). **Approval Rules** (sidebar, Strategy & Governance) lists the rules that approve a gated action automatically; **Agent Policies** now holds high- and critical-risk skills for approval in the default `high_risk_only` mode, so an agent that has a policy may show more pending approvals than before. A capability moves between stages only when the stage's condition holds. `DAILY_AI_BUDGET_USD` and `MONTHLY_AI_BUDGET_USD` are no longer written; budgets are set in Settings -> Budget.
- **Upgrading to v4.95.4:** migrations 569 and 570 run on start. 570 gives records that had lost their workspace (a few approvals, executions, notifications, audit entries and snapshots that were stored but not shown) back to the workspace on an installation with exactly one workspace; with several workspaces it changes nothing. 569: the Investment Manager Agent is switched on for workspaces created from then on (an existing workspace keeps the setting it has; change it in the agent's configuration, owner). The morning briefing job asks the model again once if the first answer is empty, keeps an earlier briefing of the same day instead of replacing it with a failure sentence, and e-mails and sends to Telegram "could not be written" (with the step to take: open Executive Office and press Regenerate) when it still fails or the job stops with an error. A venture launched in the last week, or whose required setup is unfinished, is named in the briefing with its progress and next step. Claude Haiku 5.5 is now called with thinking switched off; Sonnet 5.5, Opus 5.5 and Fable 5.1 keep their reasoning, and a call that spends its whole output limit thinking is made once more with a larger limit. A read from a connector that fails (or that the connector cannot do) now shows as a failed read, not as an empty result. The web server's routine certificate-check refusals (`/api/domains/tls-ask` answering 403 for a hostname nobody has claimed) are no longer written to the audit log; every other denied request still is.
- **Upgrading to v4.95.3:** migrations 567 and 568 run on start. 567 makes the database refuse a wallet whose daily spending limit is above its monthly one (a wallet that already broke that rule has its daily limit lowered to the monthly one); 568 adds the table for uploaded venture logos. The **Support** button on a venture card is now **Customer pages**; the old manual custom-domain field is gone, so use **Your own web address** in that panel. Changing a venture's branding, logo and domains is owner-only. The Caddyfile gained one path (`/api/public/venture-ref/*`, in the `@portal_api` list of the custom-domain site block) so readable links work on a venture's own domain; the upgrade scripts refresh it, and if you maintain your own Caddyfile add that path and reload Caddy. Each draft, active or paused venture card shows **What to do next**: a checklist (start, foundation, address, payment connection, monthly spending limit, goal) whose first open step has a button that goes where it is done. **Limits** on the card and **Edit limits** on the Wallets tab (owner) change the venture's monthly and daily spending limits and spending rules; an empty limit means none. The **Payment provider** field in Edit is only a label; add the payment account in the Connector Center.
- **Upgrading to v4.95.2:** no migration. Each venture card has **Edit** (owner), **Pause** / **Resume** (owner or operator) and **Shut down**, **Archive**, **Reopen** and **Delete** (owner; Shut down and Delete ask for a confirmation). A shut-down or archived venture no longer counts toward the plan's venture limit and stops taking cases, bookings and staff sign-ins; reopening one checks the limit. Only a venture that owns no data can be deleted; archive the rest. A venture's domain must be a bare host name and its public URL an `https://` address; two ventures of one workspace cannot share a domain.
- **Upgrading to v4.95.1:** no migration. A venture created as a draft is started with the **Activate** button on its card (owner); a paused venture has **Resume**. Pause, resume, activate and shutdown now answer 409 when the venture is not in the status they need.
- **Upgrading to v4.95.0:** no migration and no new setting. On the platform owner's installation, website leads are announced by Telegram and e-mail (the channels you already set up for approval alerts), and a lead that has waited 24 hours without a reply is reminded once.
- **Upgrading to v4.94.5:** migration 566 runs on start and adds `sales_leads.venture_id`; existing leads stay without a venture. The upgrade scripts refresh their files only from the install folder, and the web installer's upgrade keeps running when its page is closed.
- **Upgrading to v4.94.4:** no migration. (Since v4.120.0 the upgrade scripts and the web installer download releases from `downloads.erezagent.com` and need no token.)
- **Upgrading to v4.94.3:** no migration. The upgrade scripts refresh the installer folder from the release they install and check that every core service runs it; see "Updating ErezAgent" in the Deployment Guide. A script older than v4.94.3 needs the one-time refresh described there.
- **Upgrading to v4.94.2:** migration 565 runs on start. Starter's annual price in the catalog becomes 990 USD as a new plan version; existing subscriptions keep the version they bought.
- **Upgrading to v4.94.1:** no migration. On the platform owner's own installation, the website forms can post leads to `/api/public/site-leads`; other installations answer 404.
- **Upgrading to v4.94.0:** migrations 555-564 run on start. Every container is recreated once because the log tag option changes (container names then appear in Loki). The Docker socket proxy now allows only container details, daemon info, version and ping; promtail reads the container log files instead of the Docker API, so a Docker data root other than `/var/lib/docker` needs the same path for promtail as for cAdvisor. If you replace `docker-compose.yml` by hand, replace the `infrastructure/` folder with it. The installer compose file requires `EREZAGENT_VERSION` (the install and upgrade scripts set it). Connecting to a provider is optional and off by default (section 24). Retention now also covers log tables (model calls, runs, error, notification and audit rows) using the event and audit windows; for the first 7 days it only reports what it would delete, and after that the monthly model-call summary keeps no history older than 400 days. A workspace uses the installation's own provider accounts only when it is the only workspace or the home workspace; on an installation with several workspaces, the other workspaces connect their own HubSpot, Stripe, Rapyd, Pelecard, PayPal, Pipedrive, Salesforce, Hetzner, Vercel, Cloudflare, PostHog and LEON accounts. Data contracts are now applied to every read and write of an interface that has one.
- **Upgrading to v4.93.0:** migrations 553 and 554 run on start. Policies: the Read CRM, Create Deals, Send WhatsApp, Spawn Sub-Agents and Modify Agents flags now apply; every saved policy was set to ticked, so untick what an agent must not do. Subscriptions: a gateway-billed subscription that stays unpaid after its period ends enters a 14-day grace period and is then suspended (data is kept; a confirmed payment restores it). Events: each event now belongs to a workspace; on a shared installation, events that cannot be attributed are kept but not shown to workspaces. YouTube: reconnect existing YouTube connections once to grant the comment permission. Docker: cAdvisor and promtail now read containers through a filtered `docker-socket-proxy` service; the upgrade script brings the `infrastructure/` files in step with the release (copies of an earlier release are replaced and kept under `infrastructure.backup-<UTC timestamp>/`; a file you changed is kept and the release's copy is written next to it as `<file>.new`). Docker Compose 2.17 or newer is required. Contract overrides: on an installation with more than one active workspace only the platform owner creates, attaches or ends them.
- **Upgrading to v4.92.3:** no migration. On the platform owner's own installation, Platform Licenses has an Open License card that issues a signed license (every limit unlimited, every feature and add-on on) forever or for a number of days. Customer installations are not affected and do not show the Platform Licenses screens.
- **Upgrading to v4.92.2:** no migration. Tell owners that executing an agent task now waits for its result (a few minutes for a task with several steps) instead of reporting a timeout, and that a task run shows its tokens and cost. Asking the Executive Office to launch a plan the Board recommended reaches the CEO agent; the documentation search skill answers in container installations.
- **Upgrading to v4.92.1:** three migrations run automatically. Agent policies become one per workspace. The Google resource's Pro-tier capabilities move to **Gemini 4 Argon** (a row you edited is left as it is; agent model assignments are not changed -- pick it in an agent's model setting if you want it); it is priced $2 / $10 per million tokens until 30 November 2026 and $4 / $20 from 1 December, and it is not offered on the Google AI Pro plan. The Chief of Staff tables get strict workspace isolation (rows without a workspace go to the only workspace on a one-workspace installation) and the audit log can no longer be edited or deleted by the application. Rolling back to an earlier version removes the extra workspaces' agent policies (the oldest per agent is kept) and restores the earlier policies and privileges; the rollback plan lists it, and `--allow-unverified` / `-AllowUnverified` restores a backup that has no stored checksum. On Kubernetes the sandbox executor and the document renderer get their own token Secret instead of the application Secret. The sandbox executor creates the `erezagent_projects` network on start, and `docker compose down` no longer removes it. Android builds still reach the public internet in the default and scoped network modes (`isolated` mode cuts build egress), and the first sandbox use after the upgrade rebuilds the utility image, which needs internet access. Release assets include a `SHA256SUMS` file. On an installation with more than one workspace, platform diagnostics cannot be read with the install key (the upgrade continues with a notice), and a restore from a backup job needs an instance administrator session.
- **Upgrading to v4.92.0:** no migration. The upgrade scripts now take the pre-upgrade backup through the Backup Center and stop if it cannot be created (`--skip-backup` / `-SkipBackup` continues without one; an installation with more than one workspace takes the backup from the Backup Center and uses that flag). Tell owners that **Open** on an objective now opens its own page, that approvals list the requesting agent, the reason, and the mission and goal, and that an agent task's send or change step needs a connector authorized for it: without one it is shown as blocked, with the reason, instead of raising an approval that could not be carried out.
- **Upgrading to v4.91.6:** nothing manual (no migration). Long conversations that use tools complete normally, and answers an agent saves to memory are saved under the right workspace.
- **Upgrading to v4.91.5:** nothing manual (no migration). Re-download the installer folder first. If an earlier upgrade ended without changing the version shown in the app, your `.env` probably has no `EREZAGENT_VERSION` line: add `EREZAGENT_VERSION=<version>` to `.env` and run `docker compose up -d --force-recreate`. The upgrade and rollback scripts now add the line themselves and check which version Compose will start before stopping anything.
- **Upgrading to v4.91.4:** nothing manual. Migration 549 removes the example business records early releases created in every installation (deals, a capital plan, a revenue goal, assets, contracts, competitor items, predictions, calibration scores); a row you edited or linked to your own data is kept. After it, the Board and the dashboards show only your own data, so a new workspace shows empty states until you add records. Executive Board roles on Claude Sonnet 5.5 are no longer cut off at the output limit.
- **Upgrading to v4.91.3:** nothing manual (no migration, the application is unchanged). Re-download the installer folder first. The install and upgrade scripts and the web installer now correct an `.env` the API refuses to start with: `LICENSE_MODE=dev` becomes `evaluation` (`local` with a license file), `DISABLE_AUTH=true` becomes `false`, and a `JWT_SECRET_KEY` or `EREZAGENT_API_KEY` under 32 characters or a placeholder is replaced (a new `JWT_SECRET_KEY` signs everyone out; update any script that used the old API key). When the API still cannot start, they print its reason.
- **Upgrading to v4.91.2:** nothing manual (no migration). Re-download the installer folder first (`lib/` has new files). The upgrade now checks Docker's free disk space before downloading (`--force` / `-Force` continues anyway), stops cleanly with nothing changed if a download fails, and removes older ErezAgent images afterwards, keeping the current and the previous version (`--no-prune` / `-NoPrune` keeps them); the first run can free a lot of space. Completed manual backups beyond the newest 10 that are also older than 30 days are deleted by the daily backup job from now on (`BACKUP_MANUAL_KEEP_MIN`, `BACKUP_MANUAL_KEEP_DAYS`, `0` for both keeps everything); set them before upgrading if you want to keep old manual backups.
- **Upgrading to v4.91.1:** nothing manual (no migration). Two optional settings, `VENDOR_CONTACT_EMAIL` and `VENDOR_RENEWAL_URL`, are added blank and use the built-in defaults. To have trial and license reminders emailed, set `EMAIL_PROVIDER=sendgrid` with `SENDGRID_API_KEY` and `EMAIL_FROM_ADDRESS` (or connect Gmail); the Readiness Check shows whether delivery works. Lines for the 14 removed settings in an existing `.env` are ignored.
- **Upgrading to v4.91.0:** nothing manual on a single-workspace install (migration 548 runs automatically; existing custom domains keep working and can be proven with a DNS TXT record). Re-download the installer folder first:
  `installer/lib/compose-health.sh` and `.ps1` are new, and the upgrade script now waits for every core service to be healthy
  and rolls back if one is not. In production the API and worker refuse to start when `JWT_SECRET_KEY` or `EREZAGENT_API_KEY`
  is shorter than 32 characters or a placeholder, or when `LICENSE_MODE=dev`; from v4.91.3 the install and upgrade scripts correct these in an existing `.env`, before that check `.env` before upgrading. Installs with more
  than one workspace must move Twilio, Meta Lead Ads and LinkedIn lead webhooks to the workspace-specific URL and make custom
  n8n workflows echo `run_id` in the completion callback. Kubernetes installs: the chart defaults changed (email and voice
  providers start as `mock`, sender name ErezAgent, 7-day sessions), so set what you rely on in your values before
  `helm upgrade`, and set `configMap.ALLOWED_ORIGINS` for CORS (see KUBERNETES.md).
- **Upgrading to v4.90.0:** nothing manual. Migration 547 runs automatically: Claude Haiku 5.5 becomes the fast tier, replacing Haiku 4.5, 
  for the routing rows and built-in catalog entries that still hold the previous default. Anything you changed yourself and every agent's
  own model assignment stay as they are; Haiku 4.5 remains selectable. An existing `.env` keeps its `HEALTH_NARRATIVE_MODEL` value.
  OpenAI voice: speech-to-text uses `gpt-transcribe` and text-to-speech uses `gpt-realtime-2.1-mini` (OpenAI retires `whisper-1` on
  26 Feb 2027 and `tts-1` on 6 Jan 2027). Spoken replies from OpenAI cost somewhat more; ElevenLabs and the
  local voice option are unchanged. `OPENAI_STT_MODEL`, `OPENAI_TTS_MODEL` and their `*_FALLBACK_MODEL` settings are optional
  overrides (the upgrade adds them to `.env` with these defaults; leave a fallback empty to disable it).
- **Upgrading to v4.89.3:** nothing manual. Migration 546 runs automatically. Kubernetes (Helm) installs: set
  `appDatabase.host` (or keep `APP_DATABASE_URL` in your own Secret) before `helm upgrade`; see KUBERNETES.md. After
  upgrading, `POST /api/vault/relocate` (dry run by default) can move older vault notes of non-home tenants into their
  own area on a shared install. `docker compose up -d` recreates Prometheus once so it picks up its healthcheck.
- **Upgrading to v4.89.2:** nothing manual. If `CREDENTIAL_ENCRYPTION_KEY` in `.env` is not in the required format (an
  installation made by an earlier Windows or web installer), the upgrade script sets it; a key already in the right format
  is never changed. If a new installation's API does not become healthy at the database-migration step, set the key in
  `.env` to one made with `python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"` and
  run `docker compose up -d --force-recreate api worker`.
- **Upgrading to v4.89.0:** nothing manual. Migrations 529-545 run automatically, and the upgrade scripts fill a
  blank `LICENSE_PUBLIC_KEY` with the vendor key (a value you set is kept). Things you may notice afterwards: billing
  changes are owner only, operators can read billing data and observers can read the usage ledger and capacity only; marking an invoice paid needs an
  amount, a reference and a date; a billing webhook receiver built for the earlier push must be updated (new payload
  and signature); Pelecard no longer collects plan payments; payments in other currencies need a stored exchange rate;
  and the API container can take about two minutes to become healthy on a cold start (its health-check grace period is
  180 seconds). Kubernetes installs that run the bundled PostgreSQL or Redis must add `--set postgresql.enabled=true` (and `--set redis.enabled=true`)
  to every upgrade, or move to an external database (see KUBERNETES.md). Platform owners should rotate the license signing key only
  after their customers have upgraded.
- **Upgrading to v4.88.0:** nothing manual. Migrations 508-528 run automatically on start. The `api` and `worker` images
  carry the document readers Build My Business uses (including `pypdfium2` for scanned PDF pages); no system packages
  or host changes are needed. The upgrade scripts append the four new `TWIN_*` keys to `.env` with their defaults (section 15), and
  `helm upgrade` adds the same four keys to the ConfigMap. Things you may notice afterwards: AI analysis of documents
  is off until the owner grants consent (Settings > AI analysis of your documents), and until then photographed customer documents wait in the
  Review Queue; document text sent to AI providers is masked by default; changing an agent's status is owner-only; workflows
  that require approval pause for it, and only an owner can change that setting; a workflow with an unknown step type is rejected; and the core
  agents are shared templates with budgets and status kept per tenant (section 2).

---

### Installation settings and connection keys (v4.121.0)

The instance administrator changes the everyday settings of the installation in the app instead of in `.env`:

- **Settings > Installation > Installation settings**: the owner's name and e-mail, the e-mail service and sender
  address, the speaking and listening services and the Voicebox address, the daily voice limit, the local AI server
  and model, the approval waiting times, the monthly spending limit for all ventures, retention periods, recovery
  points made by hand, and the security values (session length on the web and on the phone app, the approval
  thresholds for cost and for recurring venture costs, and how long the audit log is kept), the amount above which a
  Build My Business analysis asks before it starts, after how many days a memory item counts as stale, how often a
  restore test runs and how long the safety points taken before a change are kept. Each value shows its allowed range
  and the installation default. A changed session length applies to people who sign in afterwards. Raising an
  approval threshold asks for a confirmation first.
  The same page has **Optional automatic work**: the model quality review (off by default) and renewal drafts (on by
  default). The switch shows what is in force; until you change it, the value in `.env` decides.
- **Settings > Installation > Connection keys**: the installation's own keys for other services, in groups (the AI
  providers' usage keys, Google, Telegram, LinkedIn, X, Meta with Facebook, Instagram and WhatsApp, TikTok, DocuSign,
  GitHub, n8n, Slack, Microsoft, Zoom, Stripe and PayPal webhooks, Twilio, Cloudflare, browser notifications, weather
  and others). Each group says where the provider shows the key. A key is stored encrypted and is never shown again
  after saving; it can be replaced or cleared. A few values that are not secret are shown in clear beside their
  connection and checked when you save them: the Google Analytics property ID (Google), the PostHog address, the
  Resend sender domain, whether your TikTok app was approved by TikTok, and the Hetzner server type and shared server
  address.

A value saved on either page is used at once, without a restart, and takes the place of the `.env` value; clearing it
goes back to the `.env` value. Every change is recorded in the Audit Log (the log names a connection key, never its
value). Both pages are part of every recovery point.

### Main market (v5.1.0)

Some skills are made for one country, for example the Israel-market finance, legal and marketing skills. They appear
and run only where that country applies. The market is set at three levels, each in the app:

- **Installation**: **Settings > Installation > Installation settings**, group **New workspaces**, sets the market a
  workspace starts with (`COMPANY_MARKET`). The installers ask for it; a Hebrew system language suggests Israel. Leave
  it blank for no starting market.
- **Company**: the owner chooses the company's main market in **Platform Management > Localization**, field
  **Primary Market**. Once chosen
  there, the installation's starting market never replaces it.
- **Venture**: each venture can have its own market in its settings; **Use company default** follows the company.

After an upgrade, a company that has Israel-market skills and has never chosen a market sees one notice inviting the
owner to choose it. The notice does not appear when a venture already uses that market, and it closes by itself once
a market is set.

### Reference figures (v5.1.0)

**Settings > Installation > Reference figures** lists the figures the Israel-market skills use -- the VAT rate, the
allocation-number threshold, National Insurance thresholds and rates, reserve-duty payments, income tax brackets and
the credit point, the minimum wage, the exempt-dealer ceiling, pension and health contributions and others. Each
figure shows the dates it applies to, its status (in force, published but not yet in force, draft, or not published
yet) and its official source. **Check for an update now** checks for a signed update at once.

- **Daily signed update.** Once a day the installation fetches the signed figures from `downloads.erezagent.com`, the
  same address it uses to check for updates, and applies them when the signature is valid and the update is newer
  than the one it has. An unsigned or older update is refused. Without internet the installation keeps the figures it
  has.
- **Entering a figure.** The instance administrator can choose **Enter a figure** and give the official page it comes
  from; it is used in place of the shipped or signed figure for the same dates, and every entry is recorded with the
  name of the person who made it. When a later signed update gives a different figure for the same dates, the entered
  figure stays in use until you choose **Keep the entered figure** or **Use the signed update**.
- **When a figure is not published yet.** A skill never guesses a figure. For a date with no published figure it says
  so and shows the last published value, and the draft value when one exists. The owner gets one notice for each such
  figure in use, and it closes by itself when the figure arrives.

**Monitoring alerts on Telegram.** Grafana's alerts now reach you through the application: it sends them as notices
to the Telegram chat you linked in Settings, using the Telegram connection saved under Connection keys, and keeps
them in the app. Quiet hours apply to notices that a problem has cleared; a new problem is sent at once. Nothing to
set up: the installer creates the shared secret Grafana uses (`GRAFANA_ALERT_WEBHOOK_SECRET`), and an upgrade adds it
to an existing `.env`. The alert that the application itself is down cannot travel through the application: it goes
straight from Grafana to Telegram while `TELEGRAM_BOT_TOKEN` and `TELEGRAM_OWNER_CHAT_ID` are in `.env`, so keep them
there if you want that alert.

**Your weather and voice.** Each person chooses, in **Settings > Appearance > Your weather and voice**, the city of
their weather (daily briefing and "what is the weather") and the voice of the assistant. Empty means the installation's
standard city and voice.

**Telegram, GitHub and embeddings.** The assistant sends the owner's Telegram notices to the chat the owner linked in
Settings first; `TELEGRAM_OWNER_CHAT_ID` in `.env` is used only when nobody linked a chat. GitHub tools and memory
embeddings use the key saved in Connectors or Connection keys first, then the `.env` value.

### Review settings and restart (v4.121.0)

Values that must exist before the application starts (addresses, ports, folders, the domain, database and encryption
secrets, security switches) stay in `.env`. To review or change them without editing the file, run the installer's
review mode on the server:

- Linux and macOS: `bash installer/install.sh --reconfigure`
- Windows (PowerShell as administrator): `.\installer\install.ps1 -Reconfigure`
- Any system with Python: `python installer/setup.py --reconfigure`
- The web installer: choose **Review settings and restart**.

It asks the setup questions again with the current values, keeps a dated backup copy of `.env` when a value changes
and restarts the services. It refuses to run when there is no installation or when an upgrade did not finish.

**Your server's address.** A venture's own web address (venture page, **Your own web address**) now needs only DNS
records: a CNAME from the short name to the installation's public name, and the TXT record that proves ownership. The
installation finds its own address from its domain; `PUBLIC_SERVER_IP` in `.env` is optional and is needed only when
the installation's own name is behind the Cloudflare proxy (the page then shows an A record to that address).

## 15. Environment Variables Reference

All variables belong in `.env` -- never in code, never committed to git. This section covers the
ones an administrator is most likely to touch directly; `env.example` is the complete, authoritative
list.

**Since v4.121.0 most everyday settings are changed in the app instead.** The instance administrator opens
**Settings > Installation > Installation settings** (the owner's name and e-mail, the e-mail service, voice, the local
AI server, approval timeouts, the venture spending cap, retention, recovery points and the security values) and
**Settings > Installation > Connection keys** (the installation's own keys for Google, Microsoft, Meta and WhatsApp,
Telegram, Slack, Zoom, Stripe and PayPal webhooks, push and others). A value saved there is used at once, without a
restart, and takes the place of the `.env` value; clear it to go back to `.env`. Values that must exist before the
application starts (addresses, ports, folders, database and encryption secrets, the domain, security switches) stay in
`.env`; to review them run the installer's review-settings-and-restart mode (section 14). Grafana alerts reach you
through the application and the Telegram chat you linked (section 14); only the alert that the application itself is
down needs `TELEGRAM_BOT_TOKEN` and `TELEGRAM_OWNER_CHAT_ID` in `.env`.

Since v4.121.0 new installations no longer receive settings that nothing reads (`SENTRY_DSN`, `ELEVENLABS_SPEED`,
`RAPYD_WEBHOOK_SECRET`, the FinOps account and budget keys and a few others), and fine-tuning
values customers never needed to change are no longer written into `.env`; they keep their built-in defaults. An
existing `.env` that still holds them starts and works as before.

Since v4.91.1 the templates no longer list keys that no service ever read: `AUTO_BLOCK_CRITICAL_CVE`,
`AUTO_BLOCK_SECRET_LEAK`, `SECURITY_SCAN_ENABLED`, `SECURITY_MIN_SCORE`, `BUDGET_WARNING_PERCENT`,
`BUDGET_CRITICAL_PERCENT`, `WORKER_MAX_JOBS`, `WORKER_JOB_TIMEOUT`, `WORKER_KEEP_RESULT`, `SLACK_ENABLED`,
`SLACK_CHANNEL_ID`, `SLACK_COMMAND_CHANNEL_ID`, `METRICS_ENABLED` and `AWS_SES_REGION`. A line left in an existing `.env` is
ignored and harmless; delete it whenever convenient. The real controls: blocking on critical CVEs and secret leaks and the
budget warning and critical thresholds are per-workspace settings (Settings); metrics are
always on; worker concurrency is fixed in the worker.

### Core (required)

| Variable | Description |
|---|---|
| `EREZAGENT_API_KEY` | Master API key -- every API call requires `Authorization: Bearer <this>` |
| `JWT_SECRET_KEY` | Signs session tokens. Rotating expires every session immediately. |
| `CREDENTIAL_ENCRYPTION_KEY` | Fernet key encrypting connector credentials, MFA secrets, and signing keystores at rest. Must be a valid 32-byte base64-urlsafe Fernet key. |
| `ADMIN_USERNAME` / `ADMIN_PASSWORD` | Initial login credentials |

### Database & cache

| Variable | Description |
|---|---|
| `DATABASE_URL` | AsyncPG connection string |
| `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` | PostgreSQL credentials |
| `POSTGRES_APP_USER` / `POSTGRES_APP_PASSWORD` / `APP_DATABASE_URL` | The non-superuser `erezagent_app` role's credentials -- what actually enforces tenant Row-Level Security (see section 2 and section 9). Auto-generated by every installer/upgrade path. |
| `REDIS_URL` | Redis connection |

**Since v4.49.0**, the API refuses to start outside development mode (`APP_ENV` not `development`)
if `POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `GRAFANA_ADMIN_PASSWORD`, `DATABASE_URL`, or `REDIS_URL`
still resolve to the placeholder/known-default values `env.example` ships with. Set real values
before deploying outside development -- an unedited `.env` now fails to start instead of running on well-known credentials.

### AI providers

| Variable | Description |
|---|---|
| `ANTHROPIC_API_KEY` | Primary model provider |
| `OPENAI_API_KEY` | GPT family + embeddings |
| `GOOGLE_API_KEY` | Gemini family |
| `MODEL_PROVIDER_OVERRIDE` | Force `mock`, `anthropic`, `google`, or `ollama` |
| `OLLAMA_BASE_URL` / `OLLAMA_DEFAULT_MODEL` | Local model serving |
| `ANTHROPIC_ADMIN_API_KEY` / `OPENAI_ADMIN_API_KEY` (since v4.77.0) | Separate Admin keys (never the inference keys above) powering real spend visibility on the AI Resources page |
| `XAI_MANAGEMENT_API_KEY` / `XAI_TEAM_ID` (since v4.77.0) | xAI Management API credentials, for a real remaining prepaid balance instead of just spend |

Available Claude models (routed per task type under **AI Model Routing & Cost**; Settings -> AI Model links there): `claude-fable-5-2` (new in v4.106.1: Anthropic's most capable model for demanding reasoning and long-horizon work, $8 / $40 per million tokens, a 1M-token window; it is offered and priced but no routing default was changed to it, so choose it per task type where you want it), `claude-fable-5-1`, `claude-fable-5`, `claude-opus-5`,
`claude-opus-5-6` and `claude-sonnet-5-6` (new in v4.120.0, at the prices of the models they succeed: $4 / $20 and $2 / $10 per million tokens, a 1M-token window; `claude-sonnet-5-6` is recommended for everyday work), `claude-opus-5-5`, `claude-sonnet-5-5`, `claude-sonnet-5`, `claude-sonnet-4-6`,
`claude-opus-4-8`, `claude-haiku-5-5` (the fast tier since v4.90.0: fastest and lowest-priced),
`claude-haiku-4-5-20251001`. Gemini and the full GPT lineup -- including new
(v4.61.0) `gpt-6-sol` and `gpt-6-luna` alongside `gpt-6-astra` -- are also available with the
corresponding key set. Model prices, context windows and seeded capability defaults were re-verified against each
vendor in v4.87.0 (for example Claude Fable 5.1 is now priced at its real rate); migration 502 refreshes seeded defaults on
installed systems without changing any value you customized, and Gemini 2.0 models (shut down) are replaced by
`gemini-3.1-flash-lite` defaults. New in v4.108.0: `gpt-6.2-astra` ($8 / $40 per million tokens) and `gpt-6.2-sol` ($2 / $10), each with a 1.05M-token window; they are options you can assign per task type, and no existing assignment or default changes. New in v4.117.0: `gpt-6.3-astra`, at the same prices as `gpt-6.2-astra` ($8 / $40 per million tokens, a 1.05M-token window), also an option you can assign; `gpt-6.2-astra` stays available. Software engineering, frontend engineering and computer use still run on `gpt-6-astra` until the instance administrator approves the proposal **Use the newest model of each model line for these capabilities** in **Self-Improvement**: it checks GPT-6.3 Astra live on your OpenAI account first, moves only what passed, and can be undone in one step. OpenAI bills a prompt above 272K tokens at a higher rate for the whole request, and the recorded cost of such a call uses it. A model added to the catalog is available immediately; it does not change any
agent's existing default model assignment.

### Application

| Variable | Description |
|---|---|
| `APP_ENV` | `development` or `production` |
| `LOG_LEVEL` | `DEBUG` / `INFO` / `WARNING` / `ERROR` |
| `ALLOWED_ORIGINS` | CORS allowlist |
| `API_BASE_URL` | Public API base URL, used for OAuth callbacks |
| `OWNER_NAME` / `OWNER_EMAIL` | Briefing/approval-notification identity |
| `JWT_TTL_HOURS` | Session lifetime (default 168) |
| `DISABLE_AUTH` | Never `true` in production |

### AI budget

Budgets are not environment variables. Set the workspace monthly limit in USD and the daily token budget (used when an agent has none of its own) in **Settings -> Budget**, and per agent in **Agents** -> **Edit settings**.

The warning and critical thresholds are per-workspace Settings values (defaults 70% and 90%); the agent token-budget sensor (section 16) alerts at 80% and 95% of an agent's daily token budget. Where hard-block is on (the default for new workspaces), execution is blocked at 110% of a budget.

### Licensing and trial

| Variable | Description |
|---|---|
| `LICENSE_MODE` | `evaluation` (default), `local` (only with a signed license file and public key) or `dev` (development machines only) -- see section 11 |
| `LICENSE_FILE_PATH` / `LICENSE_PUBLIC_KEY` | Signed license file and its verification key. The key defaults to the vendor public key and a blank value behaves the same; set it only to trust a different issuer |
| `TRIAL_TYPE` | `trial_14` or `trial_30` (default `trial_30`; the web installer offers the 30-day trial) |
| `LICENSE_SYNC` | Since v4.120.0. `on` (default): a connected installation checks its license once a day with the license server. `off`: no contact at all, for a site on a license file without internet. Restart the api and the worker after a change -- see section 11 |
| `LICENSE_ACTIVATION_CODE` | Since v4.120.0. Optional one-time code from the customer portal; used once, within a few minutes of the next start of the worker, ignored afterwards and removed from `.env` by the installer or the next upgrade |
| `LICENSE_TEST_NOW` | Since v4.120.0. Leave blank: test and demo installations only. The api and the worker do not start with a value on any other installation |
| `VENDOR_CONTACT_EMAIL` / `VENDOR_RENEWAL_URL` | The vendor's billing mailbox and the customer portal shown on the trial and license screens (defaults `billing@erezagent.com` and `https://license.erezagent.com`) |
| `INITIAL_PLAN_CODE` | Since v4.51.0. Which commercial plan the installer prompted for at setup -- a cosmetic starting preference for the Plan & Billing screen, never a binding subscription. See section 14. |

### Security and rate limiting

| Variable | Description |
|---|---|
| (Settings > Security) | Blocking on critical CVEs and on secret leaks is a per-workspace toggle, on by default -- see section 9 |
| `RATE_LIMIT_ENABLED` | Default `true` |
| `RATE_LIMIT_GLOBAL_PER_MINUTE` / `RATE_LIMIT_GLOBAL_PER_HOUR` | Global request caps |
| `OAUTH_REFRESH_LEAD_MINUTES` | How early OAuth tokens proactively refresh (default 15) |

### Observability

| Variable | Description |
|---|---|
| `GRAFANA_ADMIN_PASSWORD` | Change from the default in production |
| `PROMETHEUS_RETENTION_DAYS` | Default 15 |
| `LOKI_RETENTION_HOURS` | Default 168 |

### Email delivery

| Variable | Description |
|---|---|
| `EMAIL_PROVIDER` | `mock` (default: email is only written to the log, never sent), `sendgrid` or `gmail`. Any other value behaves as `mock` and logs a warning |
| `SENDGRID_API_KEY` | SendGrid key with the Mail Send permission (required for `sendgrid`) |
| `EMAIL_FROM_ADDRESS` / `EMAIL_FROM_NAME` | Sender address (must be verified in SendGrid; the installers accept letters, digits and `._%+-` before the `@` and a dotted domain after it) and display name |
| `GMAIL_CLIENT_ID` / `GMAIL_CLIENT_SECRET` | For `gmail`: also connect the Gmail account in Connectors, and set `EMAIL_FROM_ADDRESS` to that account's address |

Without a real provider, trial and license reminders, approval alerts, briefings and password-reset emails are not delivered by email; the
reminders and alerts still appear in the app and on Telegram when it is set up. The installers ask for this as an optional step
(SendGrid key and sender address; the key is never shown or logged), and it can be changed later in `.env` followed by a restart of the
api and worker. The Customer Readiness Check (System Health, Readiness tab) shows an **Email delivery** item: not configured, configured
but not verified, verified (the provider accepted the credentials; no email is sent by the check) or failed. Since v4.116.1 the item also says
when the installation's address is this machine only (`localhost`): links in an e-mail (unsubscribe, approve) would then not open for the person who
receives it. Set `DOMAIN` (or `API_BASE_URL`) in `.env` to the address people reach the installation at. **Platform Mgmt -> Mail Log ->
Send Test Email** sends one real message to `OWNER_EMAIL` and logs the result; with the `mock` provider it reports that nothing was sent, and with `OWNER_EMAIL` empty it says so and sends nothing.

Without a real provider (the `mock` setting, or Gmail without a connected account), e-mails are not shown as sent (since v4.115.1): an alert, notice or outreach e-mail that would go by e-mail is recorded as not sent, and the owner gets one notice, **E-mail is not set up**, with a link to Connectors. Set up a provider as above, or connect an e-mail account under Connectors.

### Voice

| Variable | Description |
|---|---|
| `STT_PROVIDER` | `openai` (`gpt-transcribe`, falling back to `whisper-1`), `voicebox`, or `mock` (the default in `env.example`) |
| `TTS_PROVIDER` | `elevenlabs`, `openai`, `voicebox`, or `mock` (the default in `env.example`) |
| `OPENAI_STT_MODEL` / `OPENAI_STT_FALLBACK_MODEL` | OpenAI speech-to-text model and its one-time fallback (defaults `gpt-transcribe` / `whisper-1`; leave the fallback empty to disable it). Since v4.121.0 not written into `.env`; set them only to change the default |
| `OPENAI_TTS_MODEL` / `OPENAI_TTS_FALLBACK_MODEL` | OpenAI text-to-speech model and its one-time fallback (defaults `gpt-realtime-2.1-mini` / `tts-1`). Since v4.121.0 not written into `.env`; set them only to change the default |
| `ELEVENLABS_API_KEY` / `ELEVENLABS_VOICE_ID` | ElevenLabs TTS. Since v4.121.0 each person can choose their own voice in Settings > Appearance; `ELEVENLABS_VOICE_ID` is the installation's standard voice |
| `VOICEBOX_API_URL` | Your own self-hosted Voicebox instance; in `local_only` AI-analysis mode voice works only when this points inside your own network |
| `VOICE_DAILY_CHARS_PER_USER` | Since v4.114.0: the characters of spoken replies one person may use each day, on the web and the phone (default `0`, no limit). When it is used up, spoken replies pause until the next day (UTC) with a clear message, and typed answers continue. A workspace whose monthly AI budget is a hard limit also pauses spoken replies once the budget is used. |
| `MOBILE_SESSION_MAX_DAYS` | Since v4.114.0: how long a phone signed in with two-step sign-in (on a phone with a screen lock) may be kept signed in, counted from that sign-in (default `90`). The session is renewed in steps of `JWT_TTL_HOURS`; without two-step sign-in a phone session ends after `JWT_TTL_HOURS` as on the web. Set a lower number to ask for a new sign-in more often. |

### Push notifications

| Variable | Description |
|---|---|
| `VAPID_PUBLIC_KEY` / `VAPID_PRIVATE_KEY` / `VAPID_EMAIL` | Web Push -- see section 17 |

### Data retention (since v4.87.0)

| Variable | Description |
|---|---|
| `EVENT_RETENTION_DAYS` | Days of `events` kept (default 90) |
| `AUDIT_LOG_RETENTION_DAYS` | Days of `audit_logs` kept (default 730) |
| `RETENTION_DELETE_BATCH_SIZE` | Rows deleted per committed batch by the daily retention job (default 5000). Since v4.121.0 not written into `.env`; set it only to change the default |
| `RETENTION_REQUIRE_BACKUP_WITHIN_HOURS` | The job runs only if a backup completed within this many hours (default 48) or backups are marked external (section 10) |
| `BACKUP_MANUAL_KEEP_MIN` / `BACKUP_MANUAL_KEEP_DAYS` | Backups with no schedule are kept while among the newest N (default 10) or younger than D days (default 30); the daily prune deletes the rest. `0` for both turns it off (section 8) |

### Business Twin (since v4.88.0)

| Variable | Description |
|---|---|
| `TWIN_MAX_FILES_PER_BUNDLE` | Files allowed in one bundle (default 25) |
| `TWIN_MAX_BUNDLE_MB` | Total size of one bundle in MB (default 200; a single file is also capped at 50 MB) |
| `TWIN_ANALYSIS_COST_CONFIRM_USD` | Estimated analysis cost above which the owner must confirm before analysis starts (default 5.00) |
| `TWIN_SOURCE_RETENTION_DAYS` | Days uploaded originals and extracted text are kept after analysis (default 90; `0` keeps them) |

Also used by this feature: `OLLAMA_BASE_URL` / `OLLAMA_DEFAULT_MODEL` for local-only analysis (section 23). On Kubernetes
the same four keys are in the chart's `configMap` values.

### Personal assistant, Telegram, browser tasks and Canva (since v4.107.0)

All of these are optional. The installers and the upgrade scripts add them to `.env` with the defaults below and never change a value you set.

| Variable | Description |
|---|---|
| `TELEGRAM_BOT_TOKEN` | The bot the assistant talks through. Each owner then links their own chat in Settings -> Assistant (section 7) |
| `TELEGRAM_WEBHOOK_SECRET` | With a public https address (`DOMAIN` / `FRONTEND_URL`), setting this makes Telegram deliver messages by webhook, registered by the installation itself. Letters, digits, `_` and `-`, up to 256 characters. Blank: messages are fetched every few seconds |
| `TELEGRAM_OWNER_CHAT_ID` | The older way to name the owner's chat. Used only on an installation with one workspace, and only until a chat is linked |
| `BROWSER_ACTION_ENABLED` | `false` by default. `true` lets owners switch browser tasks on (section 7). Not available on Kubernetes |
| `BROWSER_ACTION_MAX_STEPS` | Most steps one browser task may have (default 20) |
| `PLAYWRIGHT_MCP_ENABLED` / `PLAYWRIGHT_MCP_URL` | Turn on and locate the optional built-in browser for reading web pages (compose profile `mcp`) |
| `PLAYWRIGHT_MCP_TOKEN` | The key the application uses to talk to that browser. Generated for you; the sidecar answers nothing without it |
| `CANVA_CLIENT_ID` / `CANVA_CLIENT_SECRET` | Blank by default. Set both only to give every venture one shared Canva integration; normally each venture pastes its own on the Canva card |
| `SLACK_CLIENT_ID` / `SLACK_CLIENT_SECRET` | Blank by default. The Slack app of this installation, for the Slack connector |
| `MICROSOFT_CLIENT_ID` / `MICROSOFT_CLIENT_SECRET` / `MICROSOFT_TENANT` | Blank by default (`MICROSOFT_TENANT` is `common`). The Microsoft app of this installation, for the Outlook connector and for the Outlook mail, Outlook calendar and OneDrive connections people make for themselves; `MICROSOFT_TENANT` says who may sign in |
| `ZOOM_CLIENT_ID` / `ZOOM_CLIENT_SECRET` | Blank by default. The Zoom app of this installation, for the Zoom connector |
| `PROMETHEUS_URL` | Where System Health reads its metrics (default `http://prometheus:9090`). On Kubernetes set it to your own Prometheus |

The personal Gmail, Calendar and Drive connections reuse `GMAIL_CLIENT_ID`, `GOOGLE_CALENDAR_CLIENT_ID` and `GOOGLE_DRIVE_CLIENT_ID`, and the personal Outlook mail, Outlook calendar and OneDrive connections reuse `MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET` and `MICROSOFT_TENANT` (section 27). A mailbox connected by IMAP needs no setting. Quiet hours, the morning message and the other assistant preferences are per person in Settings -> Assistant, not environment variables.

### Deployment and domains

| Variable | Description |
|---|---|
| `DOMAIN` / `ACME_EMAIL` | Public hostname and Let's Encrypt contact -- enables auto-SSL via Caddy |
| `PUBLIC_SERVER_IP` | Optional since v4.121.0. The address is derived from `DOMAIN`; set this only when the installation's own name is behind a proxy (section 2) |
| `BACKUP_HOST_PATH` / `BACKUP_LOCAL_PATH` | Backup mount configuration -- see section 8 |

For every connector-specific variable (payment providers, infrastructure providers, social
platforms, and the rest), see `env.example` directly -- it's kept current with every release and is
the canonical source, not duplicated here field-by-field.

---

## 16. Background Jobs & Automation

The ARQ worker runs a large, fixed set of scheduled jobs, spread across the hour so that no minute starts more than
ten of them, and runs up to 20 at a time. The ones most relevant to day-to-day administration:

| Job | Schedule | What it does |
|---|---|---|
| `licence_checkin` | Every 15 minutes | Sends the daily license check when one is due (once a day) and installs a renewed license; does nothing while `LICENSE_SYNC=off` or before the installation is connected (section 11). Keeps running in limited mode |
| `close_stale_governance_events` | Hourly at :34 | Per workspace: closes a Board review nobody decided when its cause is gone, when a newer review of the same matter replaces it, or after 14 days, recorded as closed by the system with the reason. A cause that could not be checked at that moment keeps the review open, and a review about customer churn closes only by age or a newer review |
| `enforce_data_retention` | Daily 04:06 UTC | Purges data past its retention window (section 10) |
| `financial_mailbox_sweep` | Minutes 7, 22, 37 and 52 | Reads each financial mailbox an owner allowed, read only, keeping only financial documents (section 7); skipped while a recovery hold or the emergency stop is on, and for a workspace whose plan leaves the feature out |
| `bi_rediscover_sources` | Hourly at :58 | Reads the structure (tables and columns, never the data) of each active data source once a day, records what changed, and marks a source that stopped answering as unreachable until it answers again; skipped while a recovery hold or the emergency stop is active |
| `bi_run_due_schedules` | Every minute | Starts the data schedules (refresh, monitor, report) that are due, once each; skipped while a recovery hold or the emergency stop is active |
| `bi_evaluate_monitors` / `bi_check_interventions` | Daily 05:08 UTC / 05:42 UTC | Checks each monitor of the approved metrics and opens or closes findings; measures again the figure of work started from a finding, on its day. Neither makes an AI call |
| `bi_query_maintenance` | Minutes 7, 22, 37 and 52 | Removes kept results whose time is over and dashboard export files older than 30 days; checks that every stored statement still passes the safety rules. Connects to no customer database |
| `bi_retention_purge` | Daily 04:24 UTC | Removes the record of what ran on a data source and settled report deliveries older than the retention window (section 29); nothing is removed without a recent backup |
| `financial_obligation_scan` / `financial_followup_scan` | Daily 05:20 UTC / hourly :55 | Per owner: builds recurring expenses and price history, detects price increases, duplicate charges, possible overlaps and renewals, announces new findings, follows up supplier requests and confirms savings against later bills |
| `accounting_readiness_refresh` | 02:08, 08:08, 14:08 and 20:08 UTC | Per business: refreshes the readiness of every open accounting period, raises at most 10 tasks per period for missing documents and differences |
| `external_engagement_sensor` | Minutes 26 and 56 | Per workspace: raises one Attention item per outside-work engagement that is overdue (engaged and past its due date), has a brief or engagement approval about to expire (it waited five sixths of the shorter approval lifetime, 20 hours with the defaults), a delivery waiting more than 5 days for acceptance, a cancellation waiting more than 2 days for the owner, or an approval that could not be applied for more than 24 hours |
| `recover_stuck_connector_actions_job` | Every 10 min | Per workspace: moves a connector write left in `executing` to a visible unknown-outcome failure; it never repeats the write, and the owner decides whether to resend (a Canva change is given 50 minutes, others 15) |
| `reap_stale_review_jobs` | Hourly :17 | Closes review runs a stopped worker left open for more than 3 hours; the worker also checks any deployed capability nobody has checked when it starts |
| `escalate_expert_reviews_job` | Hourly :17 | Per workspace: raises one `expert_review.overdue` attention signal for each review waiting past its lifetime; nothing is approved or cancelled (section 26) |
| `contract_sensor` | Every 6 hours at :31 (01, 07, 13, 19 UTC) | Per workspace: raises an Attention item for each contract ending within 30 days and each contract with an open obligation past its due date (names and dates only, never the contract text) |
| `expire_contracts_job` | Daily 00:20 UTC | Per workspace: marks an active contract whose end date has passed as expired and raises one task per contract that needs review, a jurisdiction or action on a due date (section 26) |
| `compute_resource_performance_snapshots` | Daily 02:36 UTC | Per workspace: works out the verified results by kind of work, model and venture that the Effectiveness tab and model selection use, with retries and rework in the cost (section 28) |
| `discover_ai_resources` | Daily 03:18 UTC | Records new chat models providers list, runs one small test call on up to three, and holds them for the owner to promote; none is used for work by itself (section 28) |
| `run_model_candidate_evaluations` | Every 30 minutes (:10 and :40) | Runs an approved comparison of a new model, only after the owner approved it with a typed spending cap, and stops before the cap (section 28) |
| `detect_practice_learning_job` / `check_practice_assumptions_job` | Daily 03:48 / 03:51 UTC | Per workspace: proposes, for the owner's approval, to prefer or deprioritize a practice once enough verified results exist; checks each active pack's first-pass assumption after 60 days. No model call |
| `sync_ad_spend_job` | Daily 04:20 UTC | Adds Meta Ads spend read from the ad account to the Growth campaign's spend (USD ad accounts only; other currencies are recorded as not converted) |
| `reap_stale_skill_invocations` | Hourly :27 | Per workspace: closes skill runs left `running` for 3 hours as failed, with a visible reason and an audit row |
| `refresh_calibration_scores_job` | Monday 05:22 UTC | Refreshes the Board's calibration scores for each workspace |
| `sweep_decision_records` | Every 15 min | Per workspace: records decisions for approval-gated actions, including those that state no benefit |
| `backup_policy_runner` | Every 5 min | Runs each Backup Center policy when it is due (the default policy is daily): DB, vault, config, and every asset volume (section 8) |
| `run_daily_security_scan_job` | Daily 03:00 UTC | Bandit + pip-audit, upserts findings |
| `run_weekly_pentest_job` | Saturday 04:00 UTC | OWASP passive checks against authorized targets only |
| `governance_trigger_sensor` | Hourly :24 | Evaluates governance triggers, convenes the board automatically when one fires |
| `token_budget_sensor` | Every 30 min | Fires budget warning (80%) / critical (95%) attention signals |
| `compute_trust_scores` | Daily 02:00 UTC | Recomputes agent trust scores from decision accuracy |
| `refresh_customer_health` | Monday 07:02 UTC | Per workspace: recomputes the health score and churn risk of every active customer through the one health recompute and keeps each change in the customer's health history |
| `evaluate_customers_job` | Every 30 min (:15, :45) | Per workspace: evaluates every active customer's findings (churn risk, renewal approaching, inactivity, expansion, stalled delivery and the others) and raises one governed Customer Success task per open situation (section 26) |
| `reconcile_product_lifecycle` | Every 30 min (:05, :35) | Per workspace: moves committed product opportunities to delivering, released, measuring and realized from recorded facts (the delivery mission, the deployed or accepted project, the owner's outcome target and the readings entered) and repeats a delivery hand-off that was blocked by the mission limit |
| `raise_operations_practice_work` | Daily 03:53 UTC | Per workspace: raises an improvement task for an action that failed repeatedly with the same error, a department-protocol target that readings keep missing, or a constraint that completed waits demonstrate (at most 10 new tasks per rule per run, one open task per situation). No model is called |
| `reverify_pending_verifications` | Every 10 min | Per workspace: reads again the pricing and SLA writes whose read-back could not be completed; three reads in all, then the record shows Verification failed for a person to check |
| `record_lapsed_contracts_job` | Daily 01:50 UTC | Per workspace: records a `lapsed` lifecycle event for each active customer whose contract ended without a renewal, once per contract end date |
| `nightly_recommendations` | Daily 02:15 UTC | Scale/pause/shutdown/continue recommendations per venture |
| `run_system_review` | Mon-Fri 06:02-06:10 UTC | Generates self-improvement proposals (cost, prompt quality, budget, security, connector health) |
| `weekly_strategic_lessons_job` | Sunday 06:12 UTC | Extracts institutional-memory lessons from recent decisions |
| `weekly_autonomous_learning_job` | Sunday 07:00 UTC | Scores autonomous rules against real outcomes, adjusts confidence |
| `poll_social_engagement` | Every 10 min | Reads new comments/mentions across connected social accounts, routes leads/support/feedback |
| `deliver_due_reminders_job` | Every minute (not at :03, :16, :17, :33, :53) | Delivers each due reminder once, to the person it belongs to, on the channels they chose. A reminder due in a skipped minute goes out in the next one; after a recovery hold or a long stop one message lists what came due |
| `personal_day_job` | Hourly :55 | Sends each person's morning message, evening close and weekly review at their own local time (Settings -> Assistant); a cleared time sends nothing |
| `deliver_deferred_notifications_job` | Every 5 min | Sends the notices that were held for quiet hours or a focus period, several at once as one message |
| `telegram_intake_job` | Every minute | Fetches Telegram messages when no webhook is used, keeps the webhook registered when one is, and answers messages that arrived during a recovery hold once it ends. A message is handled once |
| `summarize_idle_sessions` | Hourly :47 | Writes one private summary for each conversation of at least four messages that has been quiet for two hours (one small model call each; skipped for a `local_only` workspace without a private model) |
| `propose_overdue_chasers_job` | Daily 07:42 UTC | Drafts a follow-up for each overdue commitment owed to a person; every draft waits for that person's approval |
| `routine_budget_watch_job` | About every 5 min | Stops the AI work of a routine run that reached its token limit and tells the owner once. It also runs during a recovery hold, where it only stops work |
| `workflow_trigger_check` | Every minute | Also starts routines that are due (since v4.107.0). A due run first asks for its approval; a run missed while the system was off is noted once and not made up |
| `execute_queued_connector_action` | On demand | Carries out an approved Canva change in the background (a video export can take up to 15 minutes); it never repeats a change that may already have been made |
| `morning_intelligence_job` | Daily 06:00 UTC | Since v4.107.0 the briefing is stored and shown in the app and carried by each person's morning message instead of being sent as a message of its own. Generates the Executive Office morning briefing; if it cannot be written, it is tried twice more, 20 minutes apart, and a "could not be written" notice is sent only after the last attempt (v4.95.4, retry v4.101.0) |
| `analyze_business_bundle` | On demand | Reads an uploaded Business Twin bundle after the owner starts analysis |
| `execute_twin_change_set` | On demand | Runs an approved Business Twin build step by step |
| `resume_twin_change_sets` | Every 10 min | Resumes a build that was interrupted (does nothing while the kill switch is on) |
| `detect_business_twin_drift_job` | Every 6 hours | Compares built items with live configuration and raises an attention signal when something was changed outside the Twin |
| `purge_expired_twin_sources` | Daily 03:44 UTC | Deletes uploaded Business Twin files and extracted text past `TWIN_SOURCE_RETENTION_DAYS` |
| `evaluate_time_based_rules_job` | Every 30 min | Evaluates business-record rules that use days-in-stage, days-since-update or days-since-created conditions |
| `rollup_usage_ledger` / `snapshot_capacity_usage` / `backfill_usage_ledger` | Hourly :12 / hourly :17 / daily 02:42 UTC | Write usage and capacity entries to the usage ledger; the backfill repairs the last 7 days |
| `compute_value_share_charges` | Daily 04:50 UTC | Computes value-share charges for active contracts from real evidence; each charge waits for owner confirmation |
| `roll_tenant_subscription_periods_job` / `roll_venture_subscription_periods_job` | Hourly :05 / hourly :10 | Roll subscription billing periods (venture subscriptions also apply cancel-at-period-end) |
| `lapse_unpaid_subscriptions_job` | Daily 02:44 UTC | Moves unpaid gateway-billed subscriptions into a 14-day grace period, then suspends them (entitlement only; data is kept) |
| `apply_due_billing_method_changes_job` | Every 30 min | Applies an approved billing-method change when it is due |
| `retry_approved_invoice_changes_job` | Every 10 min | Applies an owner-approved invoice void or credit note whose apply failed (5 attempts, then an attention signal) |
| `generate_recurring_invoice_drafts_job` | Hourly :25 | Creates recurring invoice drafts (never finalizes them) |
| `deliver_billing_webhooks_job` / `prune_billing_events_job` | Every minute / daily 03:35 UTC | Delivers queued billing webhooks with retries; removes billing events older than 180 days |

Check worker health at a glance: `docker compose logs worker --tail=100`, or the `worker` component
on System Health. Every scheduled job that can fail retries transient errors automatically;
exhausted-retry failures are visible via `GET /api/admin/dead-jobs` (owner-only).

Manually trigger the most common on-demand jobs:
```bash
curl -X POST http://localhost:8000/api/self-improvement/reviews/trigger -H "Authorization: Bearer $EREZAGENT_API_KEY"
curl -X POST http://localhost:8000/api/security/scan -H "Authorization: Bearer $EREZAGENT_API_KEY"
curl -X POST http://localhost:8000/api/exchange-rates/refresh -H "Authorization: Bearer $EREZAGENT_API_KEY"
```

---

## 17. Observability & Monitoring

Prometheus, Grafana, cAdvisor, node_exporter, Loki, and Tempo are all bound to `127.0.0.1` on the
host -- reachable from the server itself (or an SSH tunnel) but not from the open internet, since
none of them sit behind their own authentication. **Since v4.49.0**, the `api` and `frontend`
containers' host ports are loopback-only too, matching this same pattern -- Caddy remains the sole
public ingress for every service, local dev/test access via `127.0.0.1` is unaffected.

### Grafana

`http://localhost:3001` on the server itself, or `https://your-domain/grafana/` from anywhere, via
Caddy. Login: `admin` / `GRAFANA_ADMIN_PASSWORD`.

**Since v4.49.0**, once a public `DOMAIN` is configured, reaching `/grafana/*` through Caddy
requires your existing ErezAgent session -- Caddy checks it via `forward_auth` before ever proxying
to Grafana, and Grafana's own anonymous-access setting is now off too (defense in depth). You no
longer need, and can no longer use, a separate anonymous Grafana login once a domain is set; log
into ErezAgent normally first, then open `/grafana/`.

Pre-built dashboards: System Overview, Agent Workforce, Token & Cost, Business Intelligence, Docker
Health, and a full-text Logs Explorer over Loki.

Twenty core alert rules (eight more for backup and recovery, and one that watches the monitoring data source itself) are provisioned and routed to Telegram when triggered: a critical security finding open, the API down for 3+ minutes,
daily AI spend above 9 USD (a fixed threshold, not tied to your configured budgets), a high-risk approval waiting 4+ hours, an elevated worker error
rate, an overdue decision verification, elevated model-provider errors, an agent that exhausted its daily budget, high API latency, degraded skill quality, root disk space below 10% free, a mission stuck executing
with no step activity for 2+ hours, a core service restarting more than twice in 30 minutes, stale revenue opportunities, an auth-failure spike, a 403 spike, the worker down or its heartbeat stale, a failed last backup, and no successful backup in 36 hours. The rules are in `infrastructure/grafana/provisioning/alerting/rules.yml`.

**Quieter alerts on a busy server (v4.108.0).** A rule whose evaluation itself fails (for example while Grafana's own database file is briefly
locked) no longer sends an alert: every rule uses `execErrState: OK`, except the API-down and worker-down rules, which keep `Alerting` and wait 3
minutes (`for: 3m`) before they fire, so a real outage still alerts but a short stall does not. One more rule, "Monitoring Data Source Not Reachable", alerts after 5 minutes when Prometheus cannot be queried at all, because no other alert can be checked then. The grafana service sets `GF_DATABASE_WAL: "true"`
(write-ahead logging) so alert evaluation does not wait on writes. The installer keeps an edited `rules.yml` or `docker-compose.yml`; if you
changed yours, copy `execErrState: OK` into the rules and `GF_DATABASE_WAL: "true"` into the grafana service by hand.

### Unhandled API errors

Any unhandled exception on the API is now recorded to a real, queryable log instead of only
reaching container logs:
```bash
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" http://localhost:8000/api/admin/api-errors
```
Owner-only, same shape as the background-job dead-letter queue above (`GET /api/admin/dead-jobs`,
section 16). Mark one resolved once
you've looked into it: `POST /api/admin/api-errors/<id>/resolve`.

**Tenant scoping (since v4.76.0):** on a shared/multi-tenant install, this now correctly shows only
your own tenant's attributed errors plus errors with no tenant context yet (an exception in shared
middleware before routing resolves a tenant) -- never another tenant's own errors. Resolving an id
that isn't visible to you (or doesn't exist) now returns 404 instead of a false success.

### Container resource limits

`api`, `worker`, `postgres`, and `redis` each have a real CPU/memory ceiling (`API_CPU_LIMIT`/
`API_MEM_LIMIT_MB` and the matching `WORKER_*`/`POSTGRES_*`/`REDIS_*` pairs in `.env`) so a runaway
agent loop can't consume the whole host. Defaults are sized for the Recommended tier in
`docs/DEPLOYMENT_GUIDE.md`'s system-requirements table -- raise them if you're on the Large tier or
running heavier concurrent-agent workloads, or check `docker inspect <container>` if you ever
suspect a service is being throttled.

### Prometheus

`http://localhost:9090`. Key metric families: `erezagent_agent_executions_total`,
`erezagent_tokens_used_total`, `erezagent_token_cost_usd_total`, `erezagent_approvals_pending`,
`erezagent_security_findings_open`, `erezagent_worker_job_duration_seconds`,
`erezagent_backup_last_success_age_seconds`, `erezagent_missions_stuck`, plus standard FastAPI HTTP metrics.

### Loki log search

All services ship structured JSON logs to Loki via Promtail. In Grafana -> Explore -> Loki:
```logql
{container="erezagent_api"} |= "error"
{container="erezagent_api"} | json | agent_id != ""
{container="erezagent_worker"} |= "cron"
```

### cAdvisor

`http://localhost:8080` -- real-time container CPU, memory, network, and disk I/O, also available
in the Docker Health Grafana dashboard. **Since v4.49.0**, it runs with a small set of specific
Linux capabilities instead of full `privileged: true`. **Since v4.93.0**, cAdvisor reads container
information through a filtered socket proxy (`docker-socket-proxy`) on an internal network that
only it shares, and no longer mounts the Docker socket. The proxy answers only four read requests
(a container's details, the daemon's information and version, and the ping) and refuses every
other request, including container logs, file archives, exports, process lists, exec and every
write. A client of the proxy can still read each container's configuration, including its
environment, because the proxy cannot filter what an answer contains; that is why only cAdvisor is
on its network. Promtail does not use the Docker API: it reads the log files Docker writes under
`/var/lib/docker/containers`, which every service labels with its container name (the `tag` log
option). A container started before that option existed shows in Loki once it is recreated
(`docker compose up -d` recreates the stack's containers); the Docker data root must be
`/var/lib/docker`.

cAdvisor starts after the proxy and does not wait for it to be healthy, so an install or upgrade
completes even when the proxy cannot use the Docker socket (for example with strict SELinux on
CentOS/Fedora/RHEL, rootless Docker or a non-standard socket path). In that case `docker compose ps`
shows `docker-socket-proxy` as unhealthy and cAdvisor reports containers by cgroup ID instead of by
name. Check `docker compose logs docker-socket-proxy`, fix the socket access, then run
`docker compose restart docker-socket-proxy`; cAdvisor restarts with it.

Container names in cAdvisor also need the classic `overlay2` storage driver. On Docker 29 and Docker
Desktop with the containerd image store, cAdvisor v0.49.1 may report few or no per-container series
(its upstream issue is closed as not planned, and newer releases need a containerd socket mount that
this stack does not add). The Container Crash Loop alert still fires there: besides the core
services by name it counts restarts of every container by cgroup ID, without naming the container.

### Docker log rotation

Every core service's container logs are now capped and rotated automatically (`json-file` driver,
10MB per file, 5 files kept) instead of growing without limit on the host disk.

### Push notifications

Browser push delivers approval alerts instantly, even when the tab is backgrounded.

1. Generate VAPID keys once (`docker exec erezagent_api python -c "..."` -- see the full snippet in
   `env.example`, "Push Notifications", if you don't already have keys).
2. Save the public and private key under **Settings > Installation > Connection keys** (Push), and set `VAPID_EMAIL` in
   `.env` and restart the API (keys kept in `.env` keep working).
3. Settings -> Push Notifications -> **Enable** -> allow the browser permission.

Push is per-device -- enable separately on each browser/device you want alerts on. Supported:
Chrome, Edge, Firefox (desktop + Android); Safari requires iOS 16.4+ with the PWA installed.

The web interface itself needs a current browser: Chrome and Edge 111+, Safari 16.4+, Firefox 128+.

---

## 18. API & Automation Access

Every screen in ErezAgent is backed by a real, documented API -- see the interactive API reference
at `/docs` on your API address (for example `http://localhost:8000/docs`). All routes except `GET /health` and provider webhook callbacks
require:
```
Authorization: Bearer <EREZAGENT_API_KEY>
```
Browser-initiated SSE uses a query parameter instead: `/api/stream/sse?token=<EREZAGENT_API_KEY>` (single-tenant installs; on a shared install use a signed-in session).
Interactive Swagger docs are always available at `/docs` on your own deployment.

Common administrative operations you'll script or automate:

```bash
# System status
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" http://localhost:8000/api/system/status

# List pending approvals
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" "http://localhost:8000/api/approvals?status=pending"

# Trigger the morning briefing on demand
curl -X POST -H "Authorization: Bearer $EREZAGENT_API_KEY" http://localhost:8000/api/executive/briefing/generate

# Overall readiness (tenant isolation is covered by the platform-operator diagnostic, section 2)
curl -H "Authorization: Bearer $EREZAGENT_API_KEY" http://localhost:8000/api/system-health
```

Every write endpoint that touches a high-risk action still goes through the same governance model
described throughout this guide -- scripting against the API doesn't bypass approvals.

---

## 19. Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| A banner says the installation is in limited mode | The license ended past its grace period, was paused or ended by the vendor, was moved or disconnected, or its file cannot be read | Read the reason in the banner. Renew in the customer portal and choose **Check now** under Settings > License and installation; for a moved or disconnected installation connect it with a new code; for an unreadable file install the license again |
| "The license server could not be reached" | No outbound HTTPS to `license.erezagent.com`, or a proxy does not let it through | Allow port 443 from the api and worker containers, or set `HTTPS_PROXY` / `NO_PROXY`; the installation keeps working on the license it holds meanwhile. A site that stays offline sets `LICENSE_SYNC=off` and uses a license file |
| The license shows as ended although its end date is in the future, and a new license file is not accepted because it looks ended | The machine once ran with a much later date, and the installation keeps the latest date it has seen | Set the machine's date and time correctly. A connected installation corrects itself at its next check. For a site without internet, send your vendor the installation id from Settings > License and installation and ask for a time correction; paste the document you receive under Settings > Platform License > Enter License Key. It works once, within seven days, on this installation only |
| A request answers "license_gate_unavailable" (503) for a moment | The license could not be checked just then, for example while the database restarts | Try again after a few seconds; the installation never continues without checking the license |
| A license file is not accepted because it was made for another installation | The file was requested from a different installation | Make a new request under Settings > License and installation > Request a license file on this installation and use the file the portal sends for it |
| API returns 500 on connector connect | `CREDENTIAL_ENCRYPTION_KEY` not set | Add the key to `.env` and restart the services (for example with `bash installer/install.sh --reconfigure`) |
| FinOps shows $0 for all providers | No cost records and no billing API connected | Import via `POST /api/finops/costs` or connect a billing API |
| All AI responses are generic | `MODEL_PROVIDER_OVERRIDE=mock` set (no AI key yet) | Run `bash installer/install.sh --reconfigure` (Windows: `.\installer\install.ps1 -Reconfigure`) and enter your AI key; test mode is then switched off |
| Login fails | Wrong credentials or DB not migrated | Check `ADMIN_PASSWORD`; run `alembic upgrade head` |
| Grafana login fails | Password in volume differs from `.env` | `docker exec erezagent_grafana grafana-cli admin reset-admin-password admin` |
| Agents not responding | Worker container down | `docker compose restart worker` |
| SSE events not updating | Redis down or SSE disconnected | Check Redis; look for the stream indicator in the header |
| Telegram notifications not arriving | Bot token not set or wrong chat ID | Check env vars; `curl http://localhost:8000/api/connectors/telegram/status` |
| Database migration fails | Conflicting migration state | `docker compose run --rm api alembic current`; restore from backup if needed |
| Budget alert firing immediately | Daily budget set too low | Check Settings -> Budget, or the agent's own budget (**Agents** -> **Edit settings**) |
| Worker cron not running | Worker container not started | `docker compose up -d worker`; check `docker compose ps` |
| Stripe webhook not processing | `STRIPE_ENABLED=false`, or the signing secret was not moved by the upgrade to v4.121.0 | Set `true` in `.env` and restart; enter the webhook signing secret again on the gateway's card in Billing Setup |
| Signature status never updates after sending | `DOCUSIGN_WEBHOOK_SECRET` unset, or Connect subscription not pointed at your domain | Set the secret to match your DocuSign Connect subscription's HMAC key and restart |
| Approval Telegram buttons not working | The chat is not linked, or messages are not reaching the installation | Link your chat in Settings -> Assistant (send `/link` and the code to the bot, then type the number it answers). Then open Customer Readiness: the Telegram item says whether messages arrive by webhook or by polling and what to change. A webhook secret may use only letters, digits, `_` and `-`; after you change it, restart the API and the worker and the webhook is registered again within a minute |
| Frontend can't reach API | CORS or wrong API base URL | Check `ALLOWED_ORIGINS` and `VITE_API_BASE_URL` |
| MSP/FinOps events not in Attention Feed | Sensors run every 30-60 min | Check worker logs; events surface on the next 2-minute routing cycle |
| An outside-work route answers 409 `external_sourcing_disabled` | External sourcing is off | Settings > External sourcing (owner) |
| An engagement cannot be put to approval ("No spending cap is configured", "needs a committed Decision Lab comparison", "no active policy") | A cap, the Decision Lab threshold or one of the two outside-spending business policies is missing | Follow the checklist under Settings > External sourcing; activate both policies on Approvals |
| An approval shows "Approved, not applied" | The action behind it failed after the owner approved | Read the reason on the card, fix the cause, then Retry (owner); an Attention item stays until it is applied |
| A paid action answers 202 "approval required" | The spend gate created an approval | Approve it on Approvals, then repeat the request once with `?approval_id=` (Launch Infra's Continue button does this) |
| A connector write is marked unknown outcome | The write was in flight when a worker stopped, or the provider never answered | Check the outside service; the owner resends with confirmation only if it was not done |
| Voice answers that a local provider is required (409 `voice_local_provider_required`) | AI-analysis consent is in `local_only` mode and the speech provider is not a local Voicebox | Point `VOICEBOX_API_URL` at a service inside your own network, or change the mode in Settings > Data & Privacy |
| A file is refused with a message about its content | The inbound file check (section 9) | Ask for an unprotected, plain copy; ErezAgent has no malware scanner |

For anything not covered here, generate a **Support Bundle** (Platform Management, section 12) and
review it before reaching out -- it packages diagnostics, config (secrets redacted), and
recommendations in one file safe to share.

---

## 20. Business Operations Runtime Administration

*(since v4.50.0)*

Some solutions your organization takes on aren't just build-and-deploy projects -- they're an
ongoing operational commitment (a pricing floor that must never be silently breached, an SLA credit
policy, a procurement rule). The Business Operations Runtime is what lets ErezAgent manage those
after delivery, not just build them once.

### Business Policies

A Business Policy is a floor, ceiling, guardrail, rate limit, or cooldown that governs a repeated
operational decision. Policies are always created as a **draft** and only ever reach **active**
status after a real, human-approved review -- an AI agent may draft a policy proposal, but it can
never activate one itself. Evaluation is deterministic: missing, stale, or conflicting input always
blocks the decision rather than guessing.

- Policies are managed on the **Business Policies** screen (Strategy & Governance, since v4.99.0) or through the API (`/api/business-policies`; creating, submitting, retiring and resetting a breaker are owner-only; everyone can read; `GET /api/business-policies/all` lists every scope with its active and latest version). Retiring an active policy (`POST /api/business-policies/{id}/request-retirement`) is put to the owner as an approval pinned to the policy version; the policy stays active until it is approved, and afterwards the actions it governed are refused until a new policy is active.
- A policy's allowed actions, blocked actions and "escalate on block" are enforced; the stored fields that had no effect were removed. The `external_spend` scope governs outside spending (section 25).
- The `expert_review` scope holds review policies; create them in Settings > Experts and review (`/api/expert-reviews/policies`), because the generic route refuses that scope. A policy of any scope is deleted with the project or venture it belongs to, and two active policies for the same key and scope cannot coexist (section 26).
- Since v4.104.0 a rate limit, cooldown or deviation guardrail is measured against the decisions ErezAgent has recorded; a policy that declares one where no record can be read blocks with `history_unavailable`. A policy is activated only through its approval (`activate: true` at creation is refused), versions of one scope are unique, rejecting a policy cancels its pending approvals, and a freshness timestamp without a time zone blocks. A tripped circuit breaker raises one `business_policy.breaker_tripped` event, which Business Pulse treats as critical. An SLA policy can set `credit_per_breach_unit`; without it a credit needs an amount typed on the case.
- A policy with a tripped circuit breaker (repeated failed/blocked evaluations) stays blocked until
  it's manually reset, automatically expires (if configured), or goes through a governed reset --
  never silently.

### Segregation of Duties

Some governed actions require **two distinct people** to approve, in a specific order, each holding
the right role -- configured once as an **Approval Chain Template** (Conversations -> **Approval Chains**,
owner-only). The same person can never approve two steps of the same chain, and an approval raised
against a policy version is automatically invalidated if that policy changes before it's approved.

### Verified actions and automatic rollback

A governed action taken through the Business Operations Runtime (e.g. publishing a price) is
checked against what the target system actually shows afterward. A mismatch triggers an automatic
rollback and raises a real attention signal -- it never silently reports success on an unverified
claim. Since v4.104.0: the write, the read of the earlier value and the read-back use the same venture's
credentials; the price rolled back to is the one observed before the write; a publish whose earlier price
cannot be read sends nothing; and a read-back that cannot be completed leaves the record in **Verification
pending**, is read again every ten minutes (three reads in all) and then shows **Verification failed** for a
person to check, instead of being rolled back. A rollback that did not complete leaves the original run marked
verification failed. A manual "verify outcome" by the owner never marks a run verified unless success is stated
and never overrides a read-back. On a workspace with two owners, the person who requested a price publication,
an SLA credit or a policy activation or retirement cannot approve it (a single owner decides alone and the audit
entry says so; a two-step chain needs two owners).

### Connector Builder

Not every third-party system you'll need to connect to is built into ErezAgent ahead of time.
Under **Connectors > Builder** (owner-only), you can define a new connection yourself -- its
address, how it authenticates, and the specific read/write actions it supports -- without waiting
on an engineering release. A new connector starts as a **draft** and must be explicitly activated
before it's used for anything real.

### Operational Workspaces

**Operational Workspaces** (sidebar) is where you monitor and act on every provisioned governed
capability -- its live queue, its full append-only decision history, and anything genuinely
needing your review (a low-confidence entity match, a rejected recommendation). A new workspace is
provisioned automatically when a delivered solution's blueprint declares it needs an ongoing
operational capability. Items that cannot work yet (a policy with no real scope key, an approval chain, a
component with no data source) are recorded as **inert** with the reason, and the default components read the
real lists (`/api/business-policies/all`, `/api/pricing/recommendations`, `/api/sla-remediation/cases`). Saving a
layout again updates the existing layout.

### Product and Operations practice (v4.105.0)

Product work (problem validation, hypothesis validation, the delivery decision, post-release validation) and Operations work (PDCA, DMAIC, Theory of Constraints, root cause analysis) are shown with a practice, its steps and what each still needs. These are practitioner methods named for guidance; the product claims no certification. Readiness is shown and holds nothing back. A validation or a suspected cause is concluded by a person on a measured value, a record in your workspace or (for a validation only) their own judgment; an agent can only suggest one. A baseline and an after value are compared only when the metric, unit, direction, period and sample allow it. A constraint is named only when at least 10 completed waits per step on at least 2 steps over 90 days show one; these figures are defaults of the product, not settings. A product outcome is recorded only from a measured result at the end of its observation window or when the target is met, and an Operations outcome only from a final after value compared with its baseline. Free text of a hypothesis is erased with the data subject it names (section 10). Text from your customers is not sent to a model by these practices.

### Product evidence and outcome targets (v4.104.0)

A product opportunity is validated by a person and can go to the Executive
Board only when its evidence check passes: a written problem, at least the minimum number of distinct identified
reporters (the Product page setting; empty means 2) and an owner-confirmed outcome target. The check is made by code
from recorded facts; the Board's text is advice. Approving the commitment creates one delivery mission and one proposed
requirement; the worker job `reconcile_product_lifecycle` then follows the mission, the deployed or accepted project and
the readings people enter against the owner's target. Until a target and a reading exist the post-release evaluation reads
"measurement unavailable". A person's data export or erase covers the signals they reported (section 10).
Text sent to a model by the Product skills is masked according to the AI-analysis consent, and a workspace set to local
models only without a private model gets a refusal instead of a cloud call.

### What to watch as an administrator

Review Operational Workspaces the same way you'd review the Approvals queue -- a tripped circuit
breaker or a growing exception queue is the fastest sign something needs your attention before it
becomes a customer-facing problem.

## 21. Business Pulse & Operating Doctrine Administration

*(since v4.60.0)*

### Business Pulse

Business Pulse (Executive Office page, below the Chief of Staff digest strip) continuously answers
"what changed, why does it matter, does anything need to happen" -- company-wide, or for one venture
via the venture selector. It's built entirely from your existing Attention Feed signals, classified
into 7 levels from purely informational up through Critical, and shown across three tiles: **Needs
You**, **Already Handled**, and **Watch**.

As administrator, the one thing to understand: an item classified as safe for autonomous action is
now actually dispatched, not just described -- through the exact same approval-gated execution path
every other autonomous action already uses. An item that needs a decision or your approval becomes a
real entry in your task list or Approvals queue; anything serious enough for executive review becomes
a real mission. This runs on a schedule (every 15 minutes) so what you see on the page is already
current, and a signal is never acted on twice.

Dismissing a Business Pulse item dismisses the same underlying Attention Feed signal -- there's no
separate dismiss state to manage. When an item combines several related signals (see below), dismiss
clears all of them, not just one.

**Root-cause correlation and "Already Handled" (v4.66.0):** when a stalled mission's real, most
recent failure traces to a specific connector that's not operational, Business Pulse states that
plainly ("Mission 'Q4 Outbound' is blocked because Gmail is not operational") and shows a direct Fix
link, instead of surfacing several separate, unexplained symptoms of the same problem. This is built
only from data that already links a mission to what actually blocked it -- never a guessed or
probable cause. "Already Handled" now shows a real, specific description of what ErezAgent did
autonomously.

Per-venture **Health** snapshots (linked from each venture's pulse) score revenue, missions, and
customers daily -- a smaller, honest subset of the tenant-wide Company Health score's 8 domains,
since the other 5 (workforce, security, memory, connectors, assets) have no real per-venture data
source today. The snapshot discloses which domains it skipped rather than guessing at them.

### Guided First-Value Journey (v4.67.0)

A small, persistent indicator at the top of Executive Office names the single most important
next step toward a customer's first real, measurable business outcome -- activate the Company
Foundation, create a first venture or objective, connect a capability, convene the Executive
Board, or review a pending approval, each with a direct link. It disappears once a real
outcome is recorded (a real row in the underlying value-tracking table your Strategic
Objectives already write to) -- it never claims value was reached from setup activity alone.

Behind it, a "Time to First Value" ledger tracks nine real milestones (install, first login,
Company Foundation active, first Venture Foundation active, first capability connected, first
Board deliberation, first mission created, first action executed, first measurable outcome).
Each milestone is filled in from your account's own real history the first time it's read --
never fabricated, never stamped with the current time -- and once set, a milestone never
reverts, even if the thing that satisfied it is later changed or removed. The no-op action the Readiness Check runs to
test the approval path is not a first action (since v4.118.0; the upgrade clears that milestone once where it was taken
from the test, and the next real action fills it). This is not a new
onboarding system: every milestone and every next-step recommendation is read from Company
Foundation, Venture Foundation, capabilities, the Executive Board, missions, and approvals --
systems that already exist.

### Executive Office as the Primary Operating Interface (v4.68.0)

Executive Office chat now shares the exact same real actions the command bar (the persistent
bar at the top of the screen) already had: switch venture, approve or reject an approval,
launch a venture, and build a mobile app. Previously only the command bar could do these
without falling back to a generic AI reply -- typing "approve the deployment" into Executive
Office chat now actually approves it, the same way saying it into the command bar already did.

Five new real actions are available the same way: "run a readiness check", "why is Venture X
blocked", and "summarize the company / this venture / this mission" -- each answered from real
existing data (Customer Readiness Check, Business Pulse, Journey, Company/Venture Foundation),
never guessed by the AI. A reply that includes a real next step now shows a clickable button,
not just text. A new "Explain" button on Business Pulse items and the Getting to First Value
indicator asks the same question directly, with one click.

Approval Center and Capability Engine now support opening a specific item directly from a
link (`?id=...`), the same way Mission Control already did -- the item is highlighted and
scrolled into view.

**As administrator, the one thing to understand**: creating a mission or starting a real Board
deliberation from a chat conversation now asks for your approval first, like any other
consequential action. This reuses the same approval mechanism every other approval-gated skill
already uses; nothing new to configure.

### Full Skill Confirmation-Gate Audit (v4.69.0)

Every AI skill was reviewed for whether it requires your approval before it runs. Creating a
project scaffold or generating project code from chat asks for your approval first, the same as
creating a mission or starting a Board deliberation (v4.68.0). Two support skills that only draft
a reply (never commit to a refund or charge) do not ask for approval.

**As administrator, the one thing to understand**: if you use project scaffolding or code
generation from Executive Office chat, expect a real approval step the first time, the same
one you already see for mission creation. Nothing new to configure -- this reuses the
existing Approval Center.

### Project & Customer Ambient Context (v4.70.0)

While viewing a project (Projects) or a customer (Customer Intelligence), you can now ask
Executive Office to summarize it without naming it -- "summarize this project" or "what's
going on with this customer" resolves to whichever one you have open. A project summary
includes real status, health, requirement completion, and deployment state; a customer summary
includes real health score, churn risk, and open support cases. If nothing is open, Executive
Office asks which one you mean instead of guessing.

Projects and Customer Intelligence can now also be linked to directly from a specific item
(`?id=...`), the same way Mission Control and Approval Center already could -- the item is
selected automatically.

**As administrator, the one thing to understand**: nothing new to configure -- this reuses the
same real project and customer data already shown on those pages, and never fabricates a
summary when the data doesn't exist.

### Security cleanup, opportunity diversity, licensing fix (v4.71.0)

Opportunity Discovery (Value Hunter's "Opportunity Radar") now takes your Company Foundation
into account when researching a request, and checks a newly-discovered opportunity against your
own recent ones before adding it to the shortlist -- two independently-worded ideas that turn
out to be the same opportunity now collapse into one, keeping the stronger evidence-backed
version instead of listing both. Approving a market-discovered opportunity now goes through the
same Executive Board review step every other AI-discovered opportunity already required, and its
category label displays correctly instead of blank.

**As administrator, the one thing to understand**: nothing new to configure here either. Local
license files (`LICENSE_MODE=local`) are verified on every start.

### Full production-readiness hardening pass (v4.73.0)

**As administrator, the one thing to understand**: a subscription downgrade you schedule
completes automatically at its renewal date -- nothing to configure. Sending a test
email/Telegram notification, deleting a vault file and
changing a security finding's status are owner actions. Push notifications go to the intended
device. Two admin-only billing/commercial endpoints were added: a one-time professional-services
charge (onboarding, migration, training, etc.) can be billed against a subscription, and a
competitor price observation can be recorded manually so pricing recommendations can reference
it. Routine dependency updates throughout.

### Customer Success venture scoping, Marketing/Social Media reviews, WebMCP opt-in (v4.72.0)

If you run more than one venture under this account, Customer Intelligence and Customer Success
follow whichever venture you have selected consistently; with none selected, you see everything.
Customer Success also now learns from its own churn predictions over time: when a
customer flagged at-risk actually leaves, or one that wasn't flagged leaves anyway, that outcome
is recorded for future reference.

Marketing and Social Media both went through a full review this release with no gaps left open.
Social Media specifically: a LinkedIn credential that needed re-authorizing now refreshes itself
proactively instead of expiring, and you can now ask an agent to check for new social
comments/mentions/DMs right now from chat, instead of waiting for the next automatic check
(every 10 minutes).

Site scaffolding (Customer Solution Delivery) gained an optional WebMCP-annotation flag for
generated sites -- off by default, no behavior change unless you turn it on for a specific
project.

**As administrator, the one thing to understand**: nothing new to configure. If you run
multiple ventures, double-check that Customer Intelligence/Customer Success show what you expect
with a venture selected vs. not.

### Operating Doctrine

**Operating Doctrine** (Strategy & Governance group, right after Autonomous Rules) is where you
define *how* a business, venture, department, agent, or mission should operate -- communication
tone, minimum evidence requirements, research requirements, publishing restrictions, spending
boundaries -- without any code change. A rule set at a more specific level (say, one venture) always
wins over a broader one (the whole company); every resolved rule tells you exactly which level it
came from.

A fixed set of security- and approval-critical rule names -- the minimum security floor, whether
approval gates are required, autonomy tier floors, and similar -- can **never** be set through
doctrine, at any level, by anyone, including the owner role. This is enforced structurally, not as a
setting you could accidentally turn off.

Setting a spending-related doctrine rule that would conflict with a stricter limit already active
higher up (e.g. a venture trying to raise a ceiling the company level has capped lower) is rejected
outright with a clear reason. Every other kind of conflict between levels is recorded as a warning
you can see, but doesn't block the write.

Every doctrine rule is versioned -- review its full history and roll back to any earlier version
from the same page.

---

## 22. Operational App Runtime Administration

*(since v4.85.0, builds on Venture Staff, section 1)*

This is the layer that turns a venture's own operational staff (section 1) and its customers
into real, day-to-day users of Business Records, not just an owner-only feature.

### My Work and the Operational Dashboard

**My Work** (sidebar) and the **Operational Dashboard** (sidebar) are both automatically scoped:
an owner/operator/observer sees every venture they have access to; a venture staff member sees
only the venture(s) they're a member of. Nothing to configure -- scoping follows the same
membership records reviewed in a venture's Staff panel.

The Operational Dashboard's "stalled" threshold (how many days without a stage change counts a
record as stalled) is a disclosed, fixed constant, not a per-tenant setting today -- if you need
it tuned for your process, treat it as a real product request rather than a configuration gap.

### Business Record Customer Portal

Select a record type on **Business Records** and click the globe icon next to Rules to open its **Customer
Portal** panel (owner/operator). Choosing components (record fields, document checklist and upload, appointment
scheduler, the read-only task checklist, signature status and approval status, and since v4.88.0 stage progress,
required documents, a customer form, messages and requests) publishes a new, versioned portal configuration for that type, the same
draft/active/superseded lifecycle as the record type itself -- a change here never edits a
version a customer might currently be looking at; it supersedes it as of the next request. Only
fields you've separately tagged `customer`-visible in the type's field list (the same "visible
to" control used for Owner/Operator/Observer/Staff) ever reach the portal, regardless of what
components you enable. The task checklist and approval status show only tasks flagged
`customer_visible` on the record's Workspace; signature status shows only signature fields tagged
`customer`-visible. Each component's data is served only when the type's active portal
configuration includes it.

A customer reaches their own record only, at a link scoped to their venture and that one record
-- there is no browse or search surface on this portal, and ownership is re-verified on every
request, not trusted from anything in the link itself.

### Executive Office / MCP-reachable Business Record actions

Six Business Record actions -- change stage, request a signature, request documents, schedule
an appointment, send a reminder, and reassign a task -- are now real, registered skills, reachable
identically from Executive Office chat, voice, and any external MCP client you've granted the
relevant skill permission to (Capability Engine / MCP Gateway administration). Granting or
revoking one of these skills to an agent or an external MCP credential controls all three
surfaces at once -- there is no separate chat-only or voice-only permission. Reassigning a task
always creates a pending approval; it's never applied immediately regardless of which surface
requested it.

### Opening customer-submitted files (v4.87.0)

Owners and venture staff (and other users who can open the record) can open a file a customer submitted: **Document Review** has a **View file** button
on each submission, and **Business Records** has a **Download** button on file fields. Access is limited to the user's own
tenant and, for staff, their own venture; files download as attachments and every download is written to the Audit Log.

### Other v4.87.0 notes

- System Health component counts are now computed per tenant.
- The Revenue pipeline can be filtered by venture, and the Revenue Center and Operating Doctrine pages show load errors
  and no longer keep stale data after you switch ventures.
- Domain claiming for a venture's custom domain is owner-only (section 2).
- Background jobs skip a tenant that was deleted mid-run instead of failing.

---

## 23. Business Twin (Build My Business) Administration

*(since v4.88.0)*

**Build My Business** (Executive group) lets the owner give ErezAgent their business documents or a description, review
an evidence-backed model of how the business runs, approve it, and have ErezAgent configure the existing platform
(record types, rules, document checklists, portal pages, workflows, staff roles, appointment types). It never adds a
second workflow engine: every step goes through the same services and approvals as doing it by hand. The owner flow is
in `USER_GUIDE.md`; this section covers what an administrator controls.

### Who can do what

- **Owner:** all changes, including approving a build. Approval is owner-only and tied to the exact version reviewed;
  an approval for an older version is refused.
- **Operator and observer:** read-only access to every step. Venture staff cannot open the page.
- **Executive Office:** anyone with access can ask questions about how the business runs; asking for a *change* is
  owner-only and only drafts a change for review, never applies it. The same two capabilities (explain a process, propose a
  change) are registered skills, so they also appear in Skills Registry and can be granted to an external MCP client.

### AI-analysis consent

**Settings > AI analysis of your documents** (the card below Data & Privacy; owner-only). It is **off by default** and per tenant.
Until it is granted, Build My Business will not analyze anything, and image-based classification or extraction of
customer documents (Document Collection, Business Records) sends the item to the human Review Queue instead
(reason `ai_analysis_consent_required`); a scanned PDF with no text layer goes to the Review Queue as `unreadable`. Revoking consent takes effect immediately. Two modes:

| Mode | Behavior |
|---|---|
| Redacted (default) | Document text goes to your configured AI provider after identifiers are masked: Israeli ID numbers (9 digits with check digit, including unpadded and grouped forms), IBANs, valid payment card numbers, phone numbers, email addresses and secrets (API keys, tokens, private keys). Page images cannot be masked. |
| Local models only | Only privacy-safe (locally hosted) resources are used. If none is available the step fails closed, and if the local model fails during a request the request fails; nothing falls back to an external provider. |

Two tiers apply. **Consent-gated:** Build My Business, AI classification of customer documents (photographed or
scanned pages need consent; text PDFs are read with identifiers masked), field extraction on Business Records,
Company DNA, and the Decision Lab step that asks a model to propose the structure of a scenario. **Masked always, no consent needed:** features you start yourself on your own material keep working
without consent, but identifiers are masked before the text reaches the AI model. These are customer requirements
intake (extraction, coverage check, feasibility, blueprint generation), contract analysis, knowledge generation
(contradiction check, runbook, onboarding), document ingest (the text stored as a memory is the masked text), Company
and Venture Foundation extraction from a document, writing-style analysis and meeting-notes outcome extraction. With
**Local models only** selected, these features use a local model, or stop with an error (HTTP 409) when none is
available; nothing falls back to an external provider.

Chat attachments: a document attached to an Executive Office, command bar or Agent Chat message is masked on the
server before any model sees it, and the response reports how many identifiers were masked (counts only). The text you
type is never masked. At most 5 attachments per message (50,000 characters each, 150,000 in total) are accepted. With
**Local models only** selected, attachments are refused (HTTP 409, code `ai_analysis_private_resource_unavailable`)
because the chat agent can reach cloud-backed skills; remove the attachment or change the mode.

Masking is applied when a document is ingested, so knowledge stored from now on holds masked identifiers; the original
file in the vault is unchanged.

Limits of masking: Israeli ID numbers are recognized, other countries' ID formats and passport numbers are not; bank
account numbers are recognized only as IBANs; personal names and free-text addresses are not detected. Memories created
before v4.88.0 are not re-masked. Imported notes are masked like every other owner document. In Local models only mode the embedding for ingested documents
and imported notes is generated locally and is not semantic.
Granting and revoking consent is written to the Audit Log.

### Local-only mode and the local vision model

Local-only analysis needs a reachable Ollama server (`OLLAMA_BASE_URL`) with a text model (`OLLAMA_DEFAULT_MODEL`). Images
and scanned PDF pages need a local **vision** model: run

```bash
ollama pull qwen2.5vl
```

on the Ollama host. When Ollama is healthy and that model is present, a local vision resource is registered
automatically and shows as privacy-safe on **AI Resources**; use **Test** there to confirm. Without it, scanned or image
sources in local-only mode are skipped with a stated reason rather than sent elsewhere. Quality on Hebrew documents and
with local vision models varies by model; review the evidence labels before approving.

### Cost and limits

Before analysis the owner sees an estimate (computed locally, no model call) and must confirm it above
`TWIN_ANALYSIS_COST_CONFIRM_USD`. Intake limits come from `TWIN_MAX_FILES_PER_BUNDLE` and `TWIN_MAX_BUNDLE_MB`. Business
Twin model calls are routed by six editable task types (`twin_source_extraction`, `twin_consolidation`,
`twin_regenerate`, `twin_conversation_discovery`, `twin_change_translation`, `twin_board_review`) under
**AI Model Routing & Cost**, and every call is token-tracked like any other.

### Builds, approval and the kill switch

Submitting a build creates **one** approval (the owner approval chain) in the Approvals queue. After approval each step
runs as a governed execution run (`business_twin.apply_step`) with read-back verification. A build interrupted by a
restart resumes automatically (every 10 minutes); the emergency kill switch (section 5) pauses the build and its resume
job. Connectors a build depends on are never activated automatically; the preview lists their readiness and the owner
must accept any gaps. Rollback is a new change that goes through the same approval, and shows beforehand what cannot be
restored.

### Drift and notifications

Every 6 hours ErezAgent compares built items with the live configuration. Anything edited outside the Twin is marked
*drifted* and raises an Attention Feed signal; nothing is reverted automatically. Events raised: analysis completed or
failed, approval pending, apply failed, applied and drift detected. They reach the Attention Feed and the live event
stream for your tenant only.

### Templates

An owner can promote parts of a model to a Solution Template. Promotion removes identifiers and customer-specific data
automatically and the owner acknowledges a sanitization report before publishing. Templates provided with the platform are
readable by every tenant and cannot be changed by a tenant. Installing a template only creates a draft version for the
chosen venture.

### Storage, backups and isolation

Uploaded originals live under `twin-sources/` inside the vault volume, so the existing backup covers them; on Kubernetes
that is the shared `<release>-vault` volume (section 14). All Twin data is tenant- and venture-scoped. Executive Office,
agents and Board reviews receive only a short, capped summary of the **active, approved** model for the venture in question.

### Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Analyze stays disabled | Consent not granted, no files, cost not estimated or confirmed, or not the owner | Follow the list shown under the buttons |
| Analysis fails in local-only mode | No privacy-safe model reachable, or no local vision model for images | Check Ollama on AI Resources; `ollama pull qwen2.5vl` |
| A file shows "Could not be read" | Unsupported format (.doc, .xls, .ppt, Outlook .msg) | Re-save as .docx/.xlsx/.pptx or export as .eml |
| Build shows "Waiting for your approval" | Owner has not approved it | Approvals page; only an owner can approve |
| Build stopped part-way | A step failed, or the kill switch is on | Open the change in Build, read the failed step, **Resume build** |
| Upload rejected as too large | Bundle or file limit reached | Raise `TWIN_MAX_BUNDLE_MB` / `TWIN_MAX_FILES_PER_BUNDLE`, or split into bundles |

## 24. Provider / Managed Service Administration

If a provider manages ErezAgent for you, you can let it see the operational state of this installation and tell you when
an update exists. This is optional, off until you switch it on, and the provider cannot change anything on your server:
updates, backups and every other change stay yours to perform.

### Connecting

1. The provider gives you an enrollment string that starts with `ea-enroll-v1.`. It is valid for 7 days and works once.
2. Open **Settings > Provider / Managed Service**, paste the string and select **Check enrollment string**. The page
   shows the address that would receive the report. Confirm it is your provider's, read the two lists (shared and never
   shared), tick the consent box ("Send this report to ...") and select **Connect**. Only an owner can do this, and only
   from a signed-in account (not the static API key). On a shared installation it is the instance administrator's owner.
3. The installation registers with the provider and sends its first report. The page then shows the provider's name, the
   managed-install ID, the last time a report was accepted, the support contact, the package name the provider assigned
   and the latest version the provider knows.

There is no default provider, no environment variable and no background connection: nothing is sent before you connect.
The provider's own installation cannot be enrolled as a customer, and an installation cannot be enrolled with its own
address.

### What is shared

About every 15 minutes the installation sends one report: the application and database version and the number of
workspaces; ok, degraded or down for the core services; the security summary of the installation itself (state, open
critical and high counts, age of the last scan); the status of each AI and voice provider; the number of connected
connectors, connectors that need re-authorising and connectors in error; the readiness state; disk and memory flags; and
the license and subscription state. **Show what is reported** displays the exact report last sent and what the next one
would contain.

Never shared: prompts, model responses, missions or any business data, documents, e-mail, CRM or customer data, names of
people, companies, workspaces, domains, ventures or projects, credentials, API keys, account labels, voice profile names,
log lines or error text.

### Pause, resume, disconnect

**Pause reporting** stops sending at once; **Resume reporting** continues. **Disconnect** (after a confirmation) stops
reporting, deletes this installation's key for the provider, removes the received notices and tells the provider that
the installation was disconnected, so it stops accepting reports for it; if the provider cannot be reached the
disconnect still completes. To connect again you need a new enrollment string. Each of these, and each answer to a
notice, is recorded in the audit log with your account.

If a later version changes the list of what is shared, reporting pauses and the page asks you to read the updated list
and confirm it before it resumes. The connection is tied to the installation it was made on: if the database is restored
from a backup or copied to another server, reporting stays stopped with a message, and you connect again with a new
enrollment string from your provider.

### Notices

The provider can send notices (an update, a security update, information or a service offer). They appear as plain text
under **Notices from your provider** and, for owners, in a strip at the top of every page. Answer each with **I will
update**, **Remind me later** (the notice returns after 7 days), **Request assistance** or **Request professional
services**; the last two open a support case on the provider's side. Nothing happens on your server because of a notice.

### If reports fail

The page shows the last problem in short words (for example `timeout`, `unauthorized` or `http 500`). After three failed
reports in a row the state reads "Connected, last reports failed" while the installation keeps retrying with growing
pauses, up to 6 hours; the first accepted report clears it, and **Resume reporting** retries at once. `unauthorized`
usually means the provider ended the enrollment. A message that the clock differs from the provider's by a number of
minutes means the time on this server needs correcting. Outbound HTTPS from
the api and worker containers to the provider's address is required (see the Deployment Guide).

## 25. Capability Fulfillment and Outside Work Administration

*(since v4.99.0)*

A capability gap says what ErezAgent cannot do yet. Each gap now lists every real way to close it, ranked by stated rules: an existing skill or agent, an existing connector, a generated skill or connector (never faster than the 48-hour approval cooling period), a person on your team, AI with human review and, only when you allow it, an outside specialist. The ranking is computed by code from recorded facts; a cost or lead time that nobody recorded stays "unknown" and lowers the option's rank. No model chooses or explains the ranking, so text from a marketplace or a seller cannot influence it.

### Who can do what

| Action | Role |
|---|---|
| Read gaps, options, engagements, briefs, deliveries, the ledger, history and the readiness checklist | owner, operator, observer |
| Create providers and draft engagements and briefs, record owner-reported facts, check a brief, request approval of a brief, an engagement or a payment, withdraw a request, cancel an engagement that has no order | owner, operator |
| Change the External sourcing settings, mark a gap as needing an outside person, accept an AI suggestion into a brief, attach brief files, upload and accept deliveries, ask for a revision, cancel a live order, resume or close an engagement, delete a provider, download an attachment | owner |
| Approve a brief, an engagement or a payment | owner, in the web app only |

Venture-staff and provider-staff tokens are refused on every outside-work route. Chat and voice can read status and draft a brief; they can never approve, send, award, pay or accept.

### Switching it on

**Settings > External sourcing** (owner) holds one row per workspace: the switch (off by default), a cap per engagement, a monthly cap, a Decision Lab threshold and the minimum number of engagements before provider history is shown (5 by default). It is a workspace setting, not an environment variable, so there is nothing to change in `.env`, the installers or Helm. The **Before the first engagement** checklist lists five items, each with the next step: the switch is on; a per-engagement or monthly cap is set (without one nothing can be reserved); the Decision Lab threshold is set (without one, every engagement needs a committed Decision Lab comparison for the same gap first); and an active business policy exists for each of `engage_external_provider` and `release_external_payment` (scope type `external_spend`, workspace-wide). With no active policy the action is refused. For a missing policy the checklist button creates the draft and puts it to the owner; the owner approves it on **Approvals** (an "Activate business policy" card). The policies are then managed on **Business Policies** like any other, including retirement.

Turning the switch off stops new briefs, engagements and attachment downloads (409 `external_sourcing_disabled`); existing records, ledger entries and history stay.

### What an engagement is

One engagement is the object that is approved. It carries the venture, project, mission, gap and provider, the quoted and final price, the currency and the USD value the owner typed (no exchange rate is guessed; only the owner enters it, `403` for others, and changing the quote or the currency clears it so it is entered again), the due date, the order reference, the measurable value the work must create (a brief without one cannot be put to approval) and a status:

`draft`, `awaiting_brief_approval`, `brief_approved`, `sourcing`, `awaiting_engagement_approval`, `engaged`, `delivered`, `in_review`, `accepted`, `closed`, with `revision_requested`, `rejected`, `cancel_requested`, `cancelled` and `apply_failed` as side states. An illegal move is refused. Seller, price and order reference are typed by the owner and are shown as owner-reported; ErezAgent does not verify them with the provider. It also creates, on the engagement's mission, one delivery step, one human-owned review task and one Waiting For entry (visible to everyone in the workspace); the review task cannot be set to done, cancelled or deleted while the order is live, because only the owner accepts work or cancels the order on the engagement. The delivery step and the review task read "Waiting on an outside provider"; the review task has no due date until work is delivered (then five days, cleared when a revision is requested), so a late provider does not make the mission look blocked. `DELETE /api/missions/{id}` answers 409 while an engagement of the mission is not closed, rejected or cancelled.

### The brief

A brief holds typed fields only (skill from a fixed list, scope, deliverables, acceptance criteria, budget cap and currency, deadline, language, who owns the work, confidentiality) and a fixed restrictions text. Free text is allowed only in the scope and the acceptance criteria. **Check the brief** blocks, and never masks: identifiers, e-mail addresses, phone numbers, payment details, secrets and keys, internal host names and private addresses, your installation's own domains, identifiers such as UUIDs, hidden characters and every name known to the workspace (customers, contacts, staff, ventures, projects, the workspace). A finding names the field and the kind, never the text. The check also catches spelled-out or bracketed e-mail addresses, spaced, dashed or non-Latin phone numbers, spelled-out digits, bracketed or octal private addresses, `host:port` of internal services, passwords written in words, keys written in groups, look-alike or spaced letters of a known name, birth dates and street addresses; known names come from customers, contacts, staff, leads, deal companies, appointment attendees, support case speakers, social contacts and resellers. It is pattern matching, not meaning: it cannot see a name the workspace has not stored.

The approved text is rendered once, shown in full on the approval with its SHA-256 and recomputed when the approval is applied and when the owner takes the text out; a mismatch stops the step (409 with the code `brief_hash_mismatch`; the screen says to edit the brief and ask for approval again). A name added later is caught by the fresh scan at that moment. AI drafting is a suggestion and part of the brief only after the owner accepts it field by field; it goes through the AI-analysis routing and fails closed in `local_only` mode (409 `ai_analysis_private_resource_unavailable`). Marketplace, seller and delivery text is wrapped as untrusted content before any model reads it, and no model output decides an approval, a score or an acceptance. Brief files are chosen by the owner, stored under a dedicated vault folder, pinned by SHA-256 and shown by name and hash; customer documents and Business Twin sources are never attachable. A picture is re-saved from its pixels (camera, time and place are gone); a PDF or Word, Excel or PowerPoint file that names an author, company, manager or last editor is refused (409) unless the owner attaches it again with `acknowledge_metadata=true` (the approval then lists what is shared); the text inside a document is scanned like the brief when it is attached and again each time the brief is checked. The approved brief is handed out as text to copy; ErezAgent sends nothing to a marketplace or provider.

### The three approvals

All three are owner-only and web-only, pinned to the object's version (an approval for a changed object is refused at apply time), idempotent on retry, and shown on Approvals in full.

| Approval | Action type | Risk | Pinned to |
|---|---|---|---|
| Release a brief for sharing outside | `external_brief.share` | high | brief id, version, SHA-256 and attachment hashes |
| Engage a provider | `external_engagement.engage` | high | provider (name, platform and contact details, so editing the provider before the decision makes the decision refuse), price, currency, USD value, due date, brief version, order reference |
| Release a payment | `external_engagement.release_payment` | critical | the engagement version, amount, currency, milestone; the owner retypes the amount |

An approval that expires returns the brief to a draft or the engagement to `sourcing`, retires the engagement's assumptions and raises the Attention item `external_work.approval_expired`; the owner is also told about a waiting approval about four hours before it lapses. A rejected engagement approval ends the engagement, and a cancelled or rejected order returns its gap to Approved. An engagement approval is refused when external sourcing is off or its mission is completed or cancelled (checked at request and again at apply). An apply that fails sets the engagement to `apply_failed`, raises an Attention item and leaves a Retry for the owner (`failed_approval_id` on the engagement names the approval). Accepting delivered work never releases a payment.

### Spending

Engaging reserves the USD value in the spend ledger (`external_spend_entries`: reserve, commit, release, cancel, each with the approval and an idempotency key); each approved payment becomes a `commit` and is recorded as an expense on the venture; closing releases what is left and cancelling returns the reservation (and any capital drawn from a bucket). The rules fail closed: a per-engagement and a monthly cap, the Decision Lab threshold, the two business policies, capital bucket headroom and the venture's own wallet limits are all checked before an approval is created and again when it is applied. Amounts are exact decimals; a foreign currency needs the USD value the owner entered. A payment approval writes the wallet debit and the ledger entry together or neither, and two approvals decided at once cannot spend more than was reserved. A payment that a cap or the budget refuses at approval is closed with the reason shown to the owner and the order keeps its status; a payment request that waits, or was approved but refused, can be taken back (`POST /api/external-work/engagements/{id}/payments/{action_id}/withdraw`); a repeated request with the same key returns the first approval and a reused key with another amount is 409.

### Deliveries and acceptance

The owner uploads what the provider sent. Deterministic checks run first (type matches content, size, SHA-256, delivery date against the due date, mechanically checkable criteria); an optional AI review is advisory, reads PDF text only and is labeled as such. Files are stored apart from customer documents in the vault, quarantined, and served as attachments. Archives, video, audio and design files up to 100 MB are accepted as quarantined blobs (section 9). Acceptance or a revision request is an owner decision; revisions are counted. Approving the engagement moves an undecided gap to acquiring, and accepting the work moves it to monitoring and records one lesson.

### History, erase and retention

Provider history is raw facts and counts: quoted against final price, due against delivered date, revisions, accepted or not, owner rating and outcome. It is hidden behind "insufficient data" until the minimum number of engagements exists, and there is no score or ranking anywhere. Erasing a seller replaces the name and contact details, clears the name from the order's Waiting For entry, review task, delivery step and the delivery's file name, and turns the order reference into a hash salted per workspace and order; amounts and dates stay. The outside-work tables that can hold personal data are in the data-subject registry; ended engagements without money history are removed three years after their last change, and the first retention run only reports (section 10).

### Monitoring

The `external_engagement_sensor` (section 16) raises one Attention item per engagement: overdue, approval waiting, delivery waiting for acceptance, cancellation waiting for the owner, apply failed. Cancelling a mission or rolling back a Decision Lab conversion never cancels a live order: the engagement moves to `cancel_requested` and the owner decides (declining returns the order to where it was). An overdue order raises one item (its Waiting For entry raises none of its own), and a brief or engagement approval is reported about four hours before it lapses. SSE events: `external_engagement.created`, `external_engagement.updated`, `fulfillment_settings.updated`. Every state change writes an audit row (`external_provider.*`, `external_engagement.*`, `external_brief.*`, `external_deliverable.*`, `fulfillment_settings.updated`, `external_spend.*`).

### Skills and chat

Three skills run through `execute_skill`, so they are also reachable from the Inbound MCP Gateway, and return counts, titles and ids only: `get-fulfillment-options` (read), `draft-external-work-brief` (owner or operator; creates a draft engagement and brief only, needs the switch on, and for a gateway call the credential's issuer must be an active owner or operator) and `summarize-external-engagements` (read). They are granted to the CEO and COO agents. Executive Office and voice have the intents `fulfillment_options_summary`, `external_engagements_status` (read, every role) and `draft_external_brief` (owner or operator, with a confirmation).

### Gap administration

A gap's status is changed by the owner only (`PATCH /api/capability-engine/gaps/{id}` accepts `recommendation_pending`, `board_review`, `resolved` and `dismissed`; dismissing needs notes; an illegal move is 409, an unknown status 422); `approved`, `acquiring` and `monitoring` are reached only through `POST /api/capability-engine/gaps/{id}/approve` and the capability's own stages. Department gap approve, dismiss and resolve and protocol edits are owner-only and record the session user. Closed gaps age out after three years.

## 26. Professional Practice and Expert Review Administration

*(since v4.100.0)*

ErezAgent chooses a documented professional practice for Engineering (including Security), Marketing, Finance, Legal, Sales, Customer Success, Product and Operations work, turns the practice into required steps, measures how it works, and lets named experts review important work. The framework is department-neutral. Nothing here is a certificate: a practice is guidance with cited public sources, a review is a named person's decision, and no screen, message or document says "expert-reviewed", "certified", "compliant" or "audited" because of either.

### Who can do what

| Action | Role |
|---|---|
| Read the practice library, a selection and its reasons, required steps, practice figures, experts (name, domains, scope, how they answer), review status and review policies | owner, operator, observer |
| Read an expert's contact details and notes, a review's package and the document list | owner (the package also to the person who asked and to a registered internal expert covering the review) |
| Write a practice pack, ask for an AI-generated draft, propose a draft's activation, retire a draft; complete a required step; record how a task ended; draft a review policy; request, refresh or cancel a review | owner, operator |
| Approve a pack or a learning proposal (Self-Improvement), approve a review policy (Approvals), register, edit, deactivate or delete an expert, invite, resend or revoke a reviewer login, choose the documents of a review, assign a review, share it with a reviewer, record a decision for an outside expert, waive a review or a required step | owner |
| Decide a review in the web app | owner, or an operator tagged with the approver role `expert_reviewer` who is a registered expert covering the review |
| Decide as an outside reviewer | the reviewer login, on its own pages only |

Venture-staff, provider-staff and observer sessions cannot change any of this. Waiving, deciding, sharing and approving are web-app only: they are refused from the mobile app (client header `X-ErezAgent-Client: mobile`) and have no path through chat, voice or Telegram.

### The practice library and selection

Engineering has seven practices (architecture review with a decision record, threat modeling, secure development, staged rollout, vulnerability handling, incident response, and, since v4.101.0, risk-based testing) and Marketing has six (founder-led account-based outreach, partner outreach, content marketing, positioning and messaging, customer discovery interviews, campaign launch checklist). Each lists the public sources it rests on (for example NIST SSDF, OWASP SAMM and ASVS, the Threat Modeling Manifesto, DORA, ISO/IEC 25010:2023 and ISO/IEC/IEEE 29119 cited by name only, the FTC endorsement and substantiation rules) and how each source may be used. The library lives in code; a pack changes emphasis only. Task classes include documentation, screens, tests and integrations (documentation and tests count as low risk). A work item selects at most five practices (was four); the protected ones come first, then risk-based testing.

When a mission or task is created (or its first agent turn runs), a fixed rule set chooses the practices. No model chooses or explains. The result is stored with its reason, the inputs it used and the inputs it did not have, and shows no confidence percentage. Agents working on the mission or task receive a short block of the practice (planners receive it as reference data, and it never changes the output format). Outside a task or mission nothing is added. The block is added in agent turns (including delegated and project-pipeline turns), the planners, generic skill prompts, code and file-tree generation, creative generation and communication generation; image critique, social replies and sensors are not covered because they run with no task or mission.

### Required steps and the owner's waiver

A selection can add required steps as work items of the mission (a decision record, a threat model, a passing test run, a security scan, a browser scan of the required routes, a release certification for the current code, a rollout plan, an outreach plan, a claims list), owned like their task by a person or an agent. A step closes only when the code finds a matching record itself in the same workspace, venture and project or mission: a document, a passing test run, a finished scan on unchanged code, a threat model with content, a person's approval, a decision record. A typed claim is refused with the reason. A matching record shows that the work was done and recorded, not that it is good: a document of any content counts, so quality still needs a person or an expert review. An agent can ask to complete a step with the `complete_practice_step` tool, which runs the same check.

Publishing, sending, committing, deploying, a project's acceptance and `project.publish` wait while a blocking step of that mission or project has no evidence, and the message names the step and how to resolve it; ordinary work and the work that produces evidence are never held back. The owner can waive a step in the web app with a written reason of at least 10 characters. A waiver is audited (action `practice.step_waived`, risk high), announced, and shown on the step and in the summary. Operators, observers, the mobile app and the installation key cannot waive.

### Measured results and learning

When a finished task is accepted or rejected by an owner or operator, or a project is accepted or a change is requested, the result is recorded against the practice that guided it. The only system event that records a result is a failed task (abandoned). A person can also mark how a task ended (accepted the first time, accepted after rework, rejected, abandoned) from the Mission Control Tasks panel; a model's own report never counts. A finished task reopened counts as one rework round.

Figures (`GET /api/practice-outcomes/summary`) show first-pass acceptance with the number of verified results behind it and a 95% interval. Below five verified results a figure says "not enough data" and never shows a rate. From five to seven the rate and its interval are shown but labeled preliminary (the range is wide and no change rests on it); from eight they count as measured. Ventures are never added together. Learning needs at least 8 verified results from 5 different tasks spread over at least 14 days, compared with the same venture's results that did not use the practice; only then does one improvement proposal ("prefer" or "deprioritize" a library practice in a department's pack) appear in Self-Improvement. Nothing changes until the owner approves it, the evidence is re-checked when it is applied, and a protected practice (the security and approval-gate practices, such as threat modeling) can never be lowered. A single rejected or reworked result adds a short venture-scoped lesson, filed under the department's own lesson domain, and never changes a practice. Every active pack also gets a measurable-value assumption (first-pass acceptance against no pack, checked after 60 days, needing 20 results in each group before it is decided).

### Practice packs

An owner or operator can write a pack for a department (and optionally one venture) from library choices only: lean on, use as usual, use lightly or leave out a practice, extra task classes it applies to, and from which risk level a step is required. A protected practice cannot be lowered or left out, and no field takes free text. They can also ask for an AI-generated draft (`generate-practice-pack`, also reachable from agents and the Inbound MCP Gateway): it needs the workspace's AI-analysis consent, uses a private model in `local_only` mode (otherwise nothing is sent), is limited to 5 drafts per workspace per day, is checked on a second provider where one is set up, and is labeled as an AI-generated draft. A draft is inert. Activation is an improvement proposal (type `practice_pack`) that the owner approves on Self-Improvement, subject to the 48-hour cooling period; the Practice tab on Department Evolution has no activation button.

### Experts and the review policy

**Settings > Experts and review** (owner) holds the registry, the policies, a readiness checklist and the review list. An expert is a team member with an account (access: sign-in) or a named outside person; each has domains (engineering, security, QA, marketing, finance, legal, sales, customer success, other), optional venture and project limits and how they answer: **login** (a restricted reviewer login) or **owner records** (you record their answer). Contact e-mail, phone and notes are personal data that only the owner sees; deleting an expert is refused while reviews or a reviewer login refer to it (deactivate instead).

A **review policy** (per department, venture or project, or `all`) sets a mode (**disabled**, **optional**, **recommended** or **required**), the triggers that bring it into force (`risk_level`, `production_impact`, `security_findings`, `certification`, `financial_threshold`, `campaign_scale`, `owner_policy`, since v4.101.0 `qa_risk`, the Quality assessment trigger, since v4.102.0 `legal_exposure` and `jurisdiction_unknown`, and since v4.103.0 `complex_deal`, `critical_customer_recovery`, `strategic_renewal` and `material_expansion`; 14 in all), the risk, spend, audience and budget thresholds, the claim classes and channels for campaigns, and `review_lifetime_days` (7 by default, 1 to 90). A policy can also list up to three required domains (see Quality assessment in section 9). A policy cannot be drafted until an expert is registered, and it takes effect when the owner approves it as an ordinary business-policy approval. There is no trigger based on AI confidence, because no honest data source for one exists.

A **required** review holds back the covered work (a release, publish, acceptance, skill, run or other governed action) with a plain reason until it is approved or waived by the owner; changes required, reject, expiry, cancellation and any change to the work after the review keep it blocked. A **recommended** review raises an attention signal and never blocks. A review that waits past its lifetime raises one `expert_review.overdue` signal (hourly job `escalate_expert_reviews_job`) and is never approved or cancelled automatically. The owner can also waive a review that was never requested.

### A review, step by step

1. An owner or operator requests a review from Mission Control, a project's publish or acceptance, a campaign card or an approval. The request is idempotent for an open review of the same subject.
2. ErezAgent builds the package from records it holds (objective, practice, work summary, risks, evidence, unresolved concerns, the decision requested, questions). Code builds it; no model writes it. The same work gives the same package and the same SHA-256, and any change to the underlying records changes the hash, so a decision on an older package is refused as stale.
3. The owner chooses which documents may be shown (a change summary, a campaign's generated copy) and acknowledges any image, because images cannot be scanned. Before anything is shared with a person outside the installation, a blocking scanner checks for secrets, personal identifiers, payment details, hidden characters, the names of customers, contacts and staff and internal addresses; it names the field and the class, never the matched text.
4. One of three people decides, each labeled truthfully: an internal account (owner, or a tagged operator) through the approval type `expert_review.decide`, which is pinned to the package hash and object version, web-only and shown with a decision form; an outside expert on the reviewer pages; or the owner on behalf of an outside expert.
5. The four decisions are **approve**, **approve with conditions**, **changes required** and **reject**. A decision of changes required or reject needs a comment of at least 10 characters. Conditions become tasks owned by the person who asked; a blocking condition keeps the work held until its task is done, and the task cannot be cancelled or deleted by a plain task edit. A review decided as changes required on a task counts as one rework round for the practice results.

Labels: "reviewed by <name>", "self-review" (the decider is also the requester), "recorded by the owner on behalf of <name>", "waived by the owner", "awaiting review", "review expired", "review cancelled". A name appears only when a record exists.

### The reviewer login

Invite from the expert's row (**Invite**, **Resend**, **Revoke**). The invitation is a one-time link (default 7 days, 1 to 30); if e-mail is not configured the response shows the link so you can hand it over yourself. The person sets a password, enrolls an authenticator app and signs in on `/expert-reviewer`. Sharing a review is a separate request (**Share with the reviewer login**: documents and an access window, 14 days by default, 1 to 60) that becomes an owner-only, web-only approval of type `expert_review.share`, listing the reviewer, window, package hash and each document with its hash and, for text, a 400-character excerpt. Nothing is visible to the reviewer until it is approved.

A reviewer sees only their own shared, open, in-window reviews and only the listed documents, as plain text or an image (text up to 256 KB, image up to 1 MB, at most 50 documents and 4 MB per share). There is no download route and no write route besides the decision. Every request re-checks that the assignment is active and unexpired, that the review is open and given to this expert, that the package hash and document digest still match, and that the expert is active and inside their venture and project limits. Revoking the login, withdrawing the share, deactivating the expert or a changed package ends access on the next request. Every view is audited (`expert_review.list_viewed`, `viewed`, `artifact_viewed`, `decision_submitted`), and failed sign-ins are rate limited and audited. The audit log keeps the reviewer's actions under actor type `expert_reviewer`.

If an outside expert answers by e-mail or in person, use **Record a decision on their behalf**: choose the expert, the decision, the note and conditions, how and when the answer was received (an attestation), and confirm the package hash. It is labeled as recorded by the owner.

### Data, retention and erase

Reviewer name and e-mail address, and an expert's contact details, are personal data held in your deployment. Erasing a person (`DELETE /api/v1/contacts/{email}/erase`) replaces their expert registry entry (name and contact removed, entry deactivated) and their reviewer login (address and name replaced, password and authenticator removed, sessions ended) and replaces the name kept on the reviews they decided; the decisions, their dates and how they were made stay as the history of the work. A review's package and comments are the company's record about its own work and are not matched by name. Reviews that are no longer open are removed three years after their last change, with their conditions and shares; open reviews are never removed. Spent, revoked and lapsed invitation links are removed 90 days after they expire and hold only a token hash.

### Finance and Legal practice (v4.102.0)

Finance has four practices (cost review, budget variance, internal control, capital allocation) and Legal two (contract review, legal analysis), aligned by name to FinOps, COSO and ISO 37301. Nothing is certified and nothing claims compliance. A required step closes only when the code reads a record that supports it: a budget whose actual is summed from recorded transactions, recorded costs before and after a change, a decision whose actual value a person verified, a contract with a stated jurisdiction, a linked law source, recorded facts. A venture spend, committing a Decision Lab option and sending a contract for signature are linked to their review task (and, for a spend or a commit, a mission) when the request is made, and are held while a required step of it has no evidence, until you waive the step with a reason (audited). Voiding or crediting an invoice and changing the billing method are created without a task, mission or project and run as before; they are held only while a task, mission or project they were linked to has an open required step. The capital allocation step "Link the decision to commit" (and the internal-control step "Link the decision that approved the change") is met by a linked decision record; the approval that releases the money is never its own evidence.

| Action | Role |
|---|---|
| Read budgets, variance, contracts, law sources | owner, operator, observer |
| Import cost files, record FinOps costs and budgets, ask for AI category suggestions, create, edit, analyze or AI-review a contract, add or edit a law source | owner, operator |
| Add or edit a Finance budget, record a ledger entry or an invoice, set the tax rate, accept an AI category, set an expert's credentials and jurisdictions, delete a contract, waive a step or a review | owner |

- **Recorded costs.** FinOps > Import costs reads a CSV or JSON file with `provider, service, resource_id, period, amount, currency` (optional usage, usage unit and tags). Importing the same rows again adds nothing, rejected rows are listed with the reason (a tag value of NaN or Infinity, a NUL character or a field over the parser limit is rejected or refused, never stored), and an amount in another currency is converted at the stored rate or refused when no current rate exists. Tick "This file lists every resource" (`period_complete`) only when the file has every resource of its providers for those periods: only then does a resource missing from a later period count as a zero cost when a saving is measured.
- **Budgets and variance.** The actual is always computed from the recorded ledger rows of the budget's department and period. A budget with no recorded spend reads "no recorded spend", not 0%; a monthly budget needs a month and a quarterly one a quarter. The variance report also lists spend that no budget covers. Only a budget whose period is in progress raises an alert.
- **Tax and categories.** Finance > P&L uses the tax rate you set; until then the statement shows income before tax and tax reads "not set". The AI suggests a category for an uncategorized transaction; the recorded category (and the P&L) changes only when you accept it.
- **Savings.** A saving is shown as projected until the recorded costs before and after a change show it, then as realized. Estimates are labeled as estimates. A subscription saving is credited only for a cancelled subscription (a paused or trial one is not a cancellation) or a lower monthly cost, for each whole month since the database recorded that change (`cancelled_at`, `cost_changed_at`; other edits do not move them). A FinOps resource is compared only in a later period where it has its own row (a zero counts) or the import declared the period complete.
- **Subscriptions.** The cost of a subscription is its monthly equivalent whatever the billing cycle. On upgrade to v4.102.0 an existing annual-cycle subscription is divided by twelve so it keeps its true monthly equivalent.
- **Payment confirmed, awaiting exchange rate.** When a payment provider confirms a payment in a currency with no current rate, the invoice stays open and shows that state; it is never marked overdue or chased while it holds it, and the daily rate refresh records the payment as soon as a rate exists (you can also record it yourself with a rate).
- **Internal control.** The person who requested a venture spend, a scenario commit, a void, a credit note or a billing-method change cannot approve it while another owner exists; a workspace with one owner may decide its own request and the audit row says so. The installation API key is not a person: while another owner exists it cannot decide such a request (sign in as a person), and the request's requester is never cleared except when that person's account is deleted. Spend limits are Business Policies with scope `internal_spend` (actions `record_expense`, `subscription`, `capital_draw`, optionally per business); a refused write says which limit applies.
- **Contracts.** Contract Intelligence holds the jurisdiction you state (never inferred), a version, facts and missing facts, counsel flags you confirm or dismiss, and obligations with an owner and due date, each labeled (recorded fact, legal source, company policy, assumption, AI analysis). Analyze proposes and never overwrites what a person entered or lowers a status. AI Review runs on the server with identifiers masked and, in local-only mode, a local model. Law sources are texts you supply and link; none are bundled and none are fetched. Every legal answer ends with: "This is an AI-prepared draft for review by qualified counsel. It is not legal advice."
- **Counsel review.** Experts can carry credentials (CFO, accountant, tax, counsel) and jurisdictions that you enter; they are shown as owner-attested and never verified. A review policy can require credentials (an expert needs at least one) and the new triggers "legal exposure" (a confirmed counsel flag) and "jurisdiction unknown" apply to contracts, but only once you have approved a policy that lists them (the mode is otherwise disabled and nothing is requested or held). A review can be about one contract or one budget; the reviewer sees that contract's text, or that budget's recorded transactions and department name, only, with identifiers always masked whatever the AI-analysis consent. A changed contract makes an earlier decision stale.
- **Tasks and signals.** A cost increase of more than 20% over the prior month, a budget over its limit in the period in progress, a capital commitment, a control-exception pattern, a contract that needs review, a missing jurisdiction and an obligation falling due each raise one task (seven-day cooldown, 30 days for the control pattern). A contract ending within 30 days or with an overdue obligation raises an Attention item for its business.
- **Results.** A verified financial outcome and the decision of a contract or budget review are recorded as practice results; the usual minimum of verified results applies before anything is proposed.
- **Chat and voice.** "Which budgets are over?" and "Which contracts need attention?" answer from stored data in English, Hebrew and Arabic for every role (Telegram answers the budget question); they decide and send nothing.
- **Not built.** There is no bank feed (the cash balance is the manual ledger), no cloud-billing connector, no outgoing-payment executor and no ISO 37301 obligations register.

### Sales and Customer Success practice (v4.103.0)

Sales has three practices (lead qualification on the existing fit, urgency, budget and authority scores; SPIN discovery; MEDDPICC for complex deals) and Customer Success five (onboarding and time to value, adoption recovery, churn risk and service recovery, renewal readiness, expansion). They are practitioner methods, named and never quoted; nothing is certified and nothing claims compliance. A required step closes only when the code finds a record that supports it, and readiness is a display: it holds back no deal stage and no customer action.

| Action | Role |
|---|---|
| Read readiness, evidence, thresholds, health history and lifecycle events | owner, operator, observer |
| Record or withdraw account evidence, mark a customer churned or reactivate it, dismiss a customer finding, create or edit deals and customers | owner, operator |
| Set the account-practice thresholds, delete a customer, delete a lead, waive a required step or a review | owner |

- **Account evidence.** A statement about a deal or customer carries one label: recorded fact, customer statement, system-derived fact, inference, assumption, AI analysis or human judgment. Only the first three can count, and only when the source row (a lead interaction, a CRM activity, an appointment outcome, a support case, a customer finding or the deal) exists in the same workspace and the quoted text is found in it; otherwise the statement is stored as an assumption and the form says why. A contact's title or role never counts. A statement can be withdrawn with a reason (3 to 500 characters); it stays listed and never counts again. Evidence for one deal, customer, contract or budget never completes a step of another.
- **Thresholds.** Sales page > Account practice thresholds (owner only): the amount of a complex deal, the sales-cycle days that make a deal complex, the ARR of a strategic customer and the days after which an unfinished onboarding counts as stalled. A threshold that is not set is listed as a missing input and nothing is assumed. A deal is also complex when its GTM motion is enterprise direct, partner, MSP channel or reseller.
- **Work items.** A deal with gaps in discovery, a complex deal or a lead that is not fully scored raises a Sales task; a churn-risk, renewal, inactivity, expansion or stalled-onboarding finding raises a Customer Success task (a stalled onboarding needs the stall days you set). One task per situation, with an open-task check and a seven-day cooldown. Nothing is sent, promoted or changed by such a task.
- **Customer lifecycle.** A customer is active or churned. Mark a customer churned (with a reason) or reactivate it from the customer's lifecycle panel; deleting a customer is owner only and removes its tasks, findings and history, so use it for mistakes and erasure. Renewals, expansions, lapses, churn and reactivations are kept as lifecycle events, and every change of health score or churn risk is kept with its reason. Marking a customer churned closes its open findings; a dismissed finding is not raised again for 30 days.
- **Deal stages.** One list of fourteen stages (lead, prospecting, idea, target customer, offer, lead list, outreach, conversation, follow-up, qualified, proposal, negotiation, closed won, closed lost). On upgrade a deal stored as `prospect` becomes `prospecting`.
- **Sales outreach.** SDR outreach is a governed e-mail action with the recipient, subject and a body with the unsubscribe footer, and your suppression list applies; a drafted message is logged as a note, not as an e-mail sent. A failed AI qualification leaves the deal unchanged ("unavailable") and a failed lead scoring stores no score.
- **Expert review.** Experts can hold the domains Sales and Customer Success, and a review can be about one deal or one customer. A policy can use four triggers: complex deal, critical customer recovery (a strategic customer with high or critical churn risk), strategic renewal and material expansion (a strategic customer with an open renewal or expansion finding); they need the matching threshold, and nothing is requested or held until you approve a policy that lists them. The reviewer sees the facts, the selected practice and the evidence statements with their labels, with the customer and its contacts named only as "the customer" and "contact A", and identifiers always masked whatever the AI-analysis consent.
- **Results.** A deal closed won or lost, a renewal, an expansion, a lapse, a churn and a health change after an intervention are recorded as practice results from the real event, against the newest open practice task of that deal or customer.
- **Privacy.** The Sales and Customer Success prompts that carry customer text (BANT scoring, outreach, company summary, qualify, quote, renewal, upsell, churn risk, health and briefings) follow the AI-analysis consent and local-models-only mode. Evidence statements are exported with the customer and erased with the contact they quote.
- **Chat and voice.** "Is this deal ready?" and "Is this customer ready?" answer from stored data in English, Hebrew and Arabic for every role, for the deal or customer named in the message or on screen; they record, decide and send nothing.
- **Not built.** The number of buyer stakeholders and a formal procurement are recorded nowhere and are listed as missing inputs for every deal; no deal stage or customer action waits for a practice step.

### Product and Operations practice (v4.105.0)

Product has four practices (problem validation, hypothesis validation, the delivery decision, post-release validation) and Operations four (PDCA, DMAIC, Theory of Constraints, root cause analysis (5 whys)). They are practitioner methods, named and never quoted; nothing is certified and nothing claims compliance. Selection reads the task text only. A task that has no Product or Operations class of its own gets no Product or Operations practice, and an agent seeded under Operations or Product keeps the practice of the department that owns its task. Ten evidence kinds read existing records; readiness is shown and holds nothing back, no lifecycle edge, Board request or governed action waits for a practice step.

| Action | Role |
|---|---|
| Read the practice of an opportunity or a task, measurements, hypotheses and the Operations summary | owner, operator, observer |
| Plan a validation, record or collect a measurement, plan, adopt, conclude or withdraw a hypothesis, hand a performance problem on to a constraint analysis | owner, operator |
| Set the target of a baseline measurement, record a delivery made outside the platform | owner |

- **Hypotheses and causes.** An agent can only suggest one (skill `propose-practice-hypothesis`): it is stored as proposed, shown as "AI suggestion, not evidence" and counts for nothing until a signed-in person adopts it. A validation is concluded on a measured value, a record in your workspace or the person's own judgment; a suspected cause only on a measured value or a recorded source row, so a chain of whys counts only when every link does.
- **Measurements.** A baseline and an after value are entered by a person or collected from the platform's own records (approval wait, record cycle time, case SLA misses, a department protocol metric, execution failure share); a value that cannot be collected stays "not measured". Two values are compared only when the metric, unit, direction, definition, window and sample allow it. The thresholds (a constraint needs at least 10 completed waits per step on at least 2 steps over 90 days, one step at least twice the next and at least 60% of the total) are disclosed defaults of the product, not settings.
- **Work items.** The product lifecycle job (every 30 minutes) raises one task for a problem to validate, a validated opportunity awaiting a delivery decision and a delivered change awaiting its outcome check. The daily job `raise_operations_practice_work` (03:53 UTC) raises a root cause analysis for an action that fails repeatedly with the same error, DMAIC for a missed department-protocol target and a constraint analysis when waits demonstrate one; activating a pricing, SLA-credit or operational policy raises a PDCA task. One open task per situation. No model is called.
- **Outcomes.** A product outcome is recorded only from a measured result (the target met, or the observation window ended with the target partly or not reached, as the events `product.outcome.partially_achieved` and `product.outcome.not_achieved`); an Operations outcome only from a final after value compared with its baseline.
- **Expert review.** There is no new domain or trigger: Product reviews belong to the engineering domain and Operations reviews to `other`. The review gate used to skip every business-policy action; it now skips only the activation of the review policy itself, so with an active review policy an operational or pricing policy activation can wait for a review. The product commitment carries its cost estimate, so the `financial_threshold` trigger can apply. With no review policy nothing changes.
- **Chat, voice and skills.** "Where does the Operations practice work stand?" is answered in English, Hebrew and Arabic with counts only for every role; the product status answer also gives the validations awaiting a result and the delivery decisions open. Skills `assess-product-practice`, `assess-operations-practice` (both read-only) and `propose-practice-hypothesis` run through `execute_skill`, so they are also reachable from the Inbound MCP Gateway; none uses a model or needs approval.
- **Privacy.** The free text of a hypothesis is exported with the workspace and its data subject's e-mail and phone are replaced on erase; measurements hold numbers and labels only. Text from your customers is not sent to a model by these practices.
- **Not built.** No Cost of Delay or WSJF lens, no prototype or MVP advice, no automatic hand-off from DMAIC to a constraint analysis, and no owner-tunable guard thresholds.

### Known limits

- No "low AI confidence" trigger exists, and no confidence percentage is shown anywhere.
- Figures need at least five verified results; below that they say "not enough data".
- Telegram answers the three practice and review questions read-only, for the installation's one workspace as its owner, and can never decide anything; chat and voice answer with counts and titles only and refuse a decision.
- Practice libraries exist for Engineering (with Security), Marketing, Finance, Legal, Sales, Customer Success, Product and Operations only.
- A reviewer can see only text and images; there is no download button and no file other than the owner-listed documents. What is shown on screen can still be copied or photographed, so share only what the reviewer may see.

### Monitoring

Jobs: `detect_practice_learning_job` (daily 03:48 UTC) and `check_practice_assumptions_job` (daily 03:51 UTC) per workspace, and `escalate_expert_reviews_job` (hourly at :17); since v4.102.0 to v4.105.0 also `contract_sensor`, `expire_contracts_job`, `evaluate_customers_job`, `record_lapsed_contracts_job`, `reconcile_product_lifecycle` and `raise_operations_practice_work` (section 16). SSE events: `practice.selected`, `practice.pack.drafted`, `practice.pack.proposed`, `practice.step.satisfied`, `practice.step.waived`, `practice.outcome_recorded`, `expert.updated`, `expert_review.updated`, `expert_reviewer.updated`, `expert_review_assignment.updated`. Audit actions begin `practice.`, `practice_pack.`, `expert.`, `expert_review.` and `expert_reviewer.`. Attention types: `expert_review.overdue`, `expert_review.expired`, `expert_review.recommended`. Skills (all through `execute_skill`, so also reachable from the Inbound MCP Gateway): `generate-practice-pack`, `summarize-practice`, `summarize-practice-outcomes`, `summarize-expert-reviews`; these three are read-only, use no model and return counts, titles and ids only. Since v4.101.0 `assess-quality-readiness` (chat and voice intent `qa_readiness_summary`, "why is this project ready?") reads the stored quality assessment the same way, in English, Hebrew and Arabic, and computes or writes nothing. The later departments added `summarize-contract-reviews` (v4.102.0), `record-account-evidence` and `assess-account-readiness` (v4.103.0), `assess-product-status` (v4.104.0) and `assess-product-practice`, `assess-operations-practice` and `propose-practice-hypothesis` (v4.105.0).


---

## 27. Personal Assistant Administration

*(since v4.107.0)* The personal assistant gives each owner reminders, a daily and weekly view, commitments, their own mail,
calendar and Drive, Telegram, the phone app and voice. It uses the approvals, the emergency stop, the recovery hold and the
Attention list you already administer; this section says what an administrator sets up and what to expect.

### Who can do what

| Action | Owner | Operator | Observer |
|---|---|---|---|
| Reminders, personal tasks, commitments, decision journal (their own) | Yes | Yes | Read |
| Assistant settings for themselves (Settings -> Assistant) | Yes | Yes | Read |
| Link a Telegram chat | Yes | No | No |
| Connect their own mailbox, calendar and files; choose the one in use; disconnect | Yes | Yes | Yes |
| Have the assistant send from their own mailbox or add a meeting to their own calendar, after their own approval | Yes | Yes | No |
| Personal Finances, with their own mailbox | Yes | No | No |
| Switch a routine on, approve a routine run | Yes | No | No |
| Create, pause or edit a routine | Yes | Yes | No |
| Browser profiles and tasks (their own) | Yes | No | No |
| Privacy review of older shared notes; assign a private item that has no owner | Yes | No | No |
| Propose or reset the autonomy dial | Yes | No | No |

A person's private items (personal tasks, commitments, goals, briefings, private memories, conversations, personal approvals,
notices, the decision journal, browser tasks) are shown to that person only. Other accounts, background jobs and outside
MCP clients see shared business data; where a list must mention a private item it says "a personal item" with no detail.

### Installing the phone app (v4.114.0)

Every installation offers the Android phone app of its own version. Each person opens **Settings, Mobile App** in the web
app and follows two steps:

1. **Install the app.** Scan the code with the phone's camera (or press **Download the app** on the phone) to download
   `erezagent.apk` from this server. Android asks whether the browser may install apps: open the settings it offers,
   allow installing apps from this source for the browser, go back and tap **Install**. Android may note that the app
   does not come from an app store; it comes from your own ErezAgent server.
2. **Connect it.** Scan the second code with the phone's camera once the app is installed: the app opens, asks
   **Connect to** the server's address and, after **Connect**, the person signs in as usual. The **Connect link** under the
   code does the same when it is opened on the phone, and the address can still be typed on the sign-in screen. Set the
   address in step 2 to your public HTTPS address if people reach the server under another name; the app connects over
   HTTPS only, so no code or link is shown for an address that does not start with `https://`.

What an administrator should know:

- **Checking the file.** The card shows the version, the file size and the SHA-256 of the file. Download the same address
  on a computer and compare: `sha256sum erezagent.apk` (Linux), `shasum -a 256 erezagent.apk` (macOS) or
  `Get-FileHash -Algorithm SHA256 .\erezagent.apk` (Windows) must print the value the card shows.
- **The download is public**, because a phone fetches it before signing in. It is the same app for every installation and
  holds none of your data, settings or keys. Only `/app/erezagent.apk` and `/app/erezagent.json` exist under `/app/`.
- **Updates.** Each upgrade of ErezAgent brings the app of the new version. Every version is signed with the same key, so
  installing it over the previous one keeps the app's data. After an upgrade, people download the app again from the card.
- **The getting-started videos (since 5.3.0)** are not part of the app: the app plays them from the server it is signed in
  to, at `/videos/`, the same files the web app plays. A video watched once also plays without a connection.
- **What people find in the app (5.3.0).** An executive Today with pinned figures, a venture selector, the Action Center,
  website requests and demo bookings, Workforce and missions, Money, Recovery status for the owner, Report this answer,
  light and dark appearance, widgets and a Quick Settings tile. The User Guide describes each one. A reported AI answer
  stays on your installation and is read by the workspace owner on the phone. Each person's Today layout is kept with
  their account, exported with their data and removed when their data is erased.
- **Notices about approved work (5.3.0).** The person who approved an action gets a notice when it fails or its outcome
  is not known, and owners and operators get one when a mission becomes blocked. Quiet hours and each person's channel
  settings apply; nothing is sent during a recovery hold or while the emergency stop is on.
- **"The phone app is not included in this installation yet."** That version of ErezAgent shipped without the app; it
  arrives with a later update (Settings, System Updates). Nothing needs to be configured.
- **The connect link** has the form `erezagent://connect?server=https://your-server` (the address is encoded). It carries
  the server address and nothing else: no password, token or code, so it is safe to send by e-mail or chat. The app
  accepts it only with an `https://` address without sign-in details and with no other parameter, always asks the person
  to confirm the address, and never moves a person who is signed in to another server. A partner phone app opens the
  same link.
- **iPhone** is not available yet; the card says so.
- With your own reverse proxy or ingress in front of the frontend, pass `/app/` through unchanged. The shipped Caddy file
  and Helm chart already do.

#### A partner phone app instead of the standard one (v4.120.0)

When your license includes the partner phone app, your provider builds the phone app under your own name, icon and
package id and sends you two files: `erezagent.apk` (the app) and `erezagent.json` (its description). The instance
administrator uploads both in **Settings, Mobile App**, under **Partner phone app**, and presses **Check and upload**.

- **What is checked.** The app must be signed with the key of the standard phone app, use its own package id, have a
  release version and ask for no permission the phone app never uses, and the description file must belong to exactly
  this app. If anything does not match, the card says what and nothing changes; upload the two files exactly as you
  received them. The app file can be up to 256 MB.
- **Version.** The app must be at least the version of this installation, and not older than the partner app already
  uploaded: a phone does not take an older app as an update. After you upgrade the installation, the app you uploaded
  before stays offered until you upload the build of the new version. Since 5.3.0 the app must also not ask to start
  when the phone starts, so ask your provider for a build of 5.3.0 or newer; an earlier build is not accepted.
- **Your package id.** When your license names the package id of your partner app, only an app with exactly that
  package id is accepted, also on the first upload; if your provider changes it, your next license brings the new one.
  When your license names none, the first upload sets the package id of this installation's partner app. Either way
  later uploads must carry the same one, so phones keep taking each new build as an update. To change to an app with
  another package id, choose **Back to the standard app** first and then upload the new pair; phones then install it
  as a new app.
- **After the upload** the Phone app page, its QR code and the download address offer your app instead of the standard
  one. The card shows its package id, version, size and SHA-256, so you can compare the downloaded file as above.
- **A new build** (with every release): upload the new pair over the old one. Phones install it over the current app
  and keep their data, because every build uses the same package id and key.
- **Back to the standard app** removes your app from the installation; the standard app is offered again at once.
- **During a restart or an upgrade** of the installation, the download address offers the standard app for those
  moments, so a download never fails. Your app is offered again as soon as the installation answers.
- **Without the partner phone app on your license** the standard app is offered and an uploaded app is kept, so it
  returns as soon as the license includes it again.
- **Notifications.** A partner app receives notifications on the phone only when your provider built it with a
  notification setup for your package id. Without one, the app works fully and its settings say that this version
  receives no notifications on the phone.

### Notifications, quiet hours and focus

Every notice to a person goes through one delivery path that reads that person's own preferences in **Settings -> Assistant**:
languages, time zone, quiet hours, focus, how proactive the assistant is, the morning message time, the evening close, the
weekly review, and the channels (in the app, browser push, phone push, the linked Telegram chat, e-mail).

- **Quiet hours and focus hold a notice; they never drop it.** Held notices are sent when the window ends, several as one
  message. Critical notices (security, recovery, an approval about to expire) pass any setting.
- **The delivery log is honest.** Each notice ends as sent, failed, skipped (with the reason, for example "push is not set up")
  or outcome unknown; a push counts as sent only when a device accepted it. Each person sees their own entries in the
  notification log, and the workspace's shared ones.
- **Approval notifications go to the person the approval is for**, otherwise to the workspace's owners; an observer's device
  does not receive them. Signing out of the phone app removes that phone from the list.
- **To receive anything outside the app**, set up at least one channel: web push keys (section 17), the phone app, a Telegram
  bot (section 7) or an e-mail provider (section 15).
- **Monitoring.** Grafana has series for notices delivered, notices waiting for the end of quiet hours and the age of the
  oldest notice being sent; an alert is raised when a notice has been "being sent" for more than 15 minutes.

### Morning message, evening close and weekly review

Each person gets one morning message at their own local time (08:00 unless they choose another; clearing the time means none),
an evening close (19:00 by default) only when something slipped, and a weekly review (Friday 12:00 by default). The workspace
morning briefing and the overnight digest are still written and shown in the app; they are no longer sent as separate
messages. If someone read the digest by e-mail, point them to the morning message or to the Executive Office.

Since v4.111.0 these three messages are treated as messages the person scheduled (the default times count). They reach
every channel the person enabled (Telegram, e-mail, phone) with each setting of **What may interrupt you**, including the
default **Urgent only**. **Off**, a channel the person switched off and their quiet hours still apply: during quiet hours
the message waits until they end. A message that cannot be sent by e-mail because `EMAIL_PROVIDER` is `mock` stays in the
app and on Telegram (see *Email delivery* in section 15).

### Telegram

Setup is in section 7. In day-to-day operation:

- **One way in at a time.** By webhook when a public https address and `TELEGRAM_WEBHOOK_SECRET` are set, otherwise by
  checking every few seconds. Customer Readiness shows which one is in use and whether Telegram reports a delivery problem.
- **Only linked chats are served.** A chat is linked by an owner with a one-time code and a six-digit confirmation typed in the
  web app. A stranger who writes to the bot gets one fixed reply a day. A chat may send up to 60 messages a minute.
- **What a chat can do.** Talk to the assistant, save a note with `/remember`, forward a message to save it, send a voice
  message (repeated back before anything happens) and decide ordinary approvals with buttons. Approvals that need a named
  approver, a typed amount or the web app are decided in the web app, and the message says so.
- **After a restore or a recovery** every link is ended and each owner links again.

### A person's own mailbox, calendar and files

Each person connects these on the **Connectors** page, in the section **Only me -- my personal assistant**, or in
**Settings > My own mailbox, calendar and files**. The connection is that person's alone: no venture, agent or other
account uses it, and nobody else sees it, the workspace owner included.

- **Who can connect (v4.120.1).** Every owner, operator and observer account. An owner and an operator can also have the
  assistant send from their own mailbox and add meetings to their own calendar, each after their own approval. An observer
  account reads only. Venture staff, expert reviewers and provider staff have no connections of their own. Linking a
  Telegram chat and Personal Finances stay with the owner.
- **What can be connected.** Mail: Gmail, Outlook mail, or any other mailbox by IMAP. Calendar: Google Calendar, Outlook
  calendar. Files: Google Drive, OneDrive. A person may connect several of a kind and chooses which one is **In use**.
  All of this is part of every plan.
- **Microsoft setup (v4.120.1).** Outlook mail, Outlook calendar and OneDrive use the Microsoft app of this installation,
  the same one as the Outlook connector of a business (`MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET`,
  `MICROSOFT_TENANT`). Until those are set, the three connections are shown as "Not set up on this installation". In the
  Entra admin center (entra.microsoft.com), **App registrations**, open that app (or register one):
  1. **Authentication > Supported account types:** choose **Accounts in any organizational directory and personal
     Microsoft accounts** if people should be able to connect personal accounts (outlook.com, hotmail.com, live.com).
     Work or school accounts only is enough otherwise.
  2. **Authentication > Platform Web > Redirect URIs:** your installation's address followed by
     `/api/connectors/oauth/callback`, exactly and with no slash at the end, for example
     `https://assistant.example.com/api/connectors/oauth/callback`. It is already there if the Outlook connector is set
     up. Personal connections need no second redirect address.
  3. **API permissions > Microsoft Graph > Delegated permissions:** `offline_access`, `User.Read`, `Mail.Read`,
     `Mail.Send`, `Calendars.Read`, `Calendars.ReadWrite`, `Contacts.Read`, `Files.Read`. No application permissions are
     needed. A personal account needs no administrator consent; a company directory may require its administrator to
     consent once.
  4. In `.env`: `MICROSOFT_CLIENT_ID` and `MICROSOFT_CLIENT_SECRET` set, and `MICROSOFT_TENANT=common` (any account).
     `consumers` allows personal accounts only; a directory (tenant) ID limits the business connector and people's own
     connections to that directory. Restart the API and the worker
     (`docker compose up -d --force-recreate api worker`).

  Each connection asks only for what it uses: Outlook mail for reading and sending mail; Outlook calendar for reading the
  calendar, and for adding meetings or reading contacts only when the person chooses those options; OneDrive for reading
  files. If a directory does not let its people send mail through an app, the mailbox is connected as "Reading only". A
  meeting gets a Teams link when the person's account offers Teams meetings.
- **A mailbox by IMAP (v4.120.1).** Needs no setting on the server. The person enters the address, the incoming mail
  server and a password, and optionally the outgoing mail server for sending. The rules are fixed and cannot be changed:
  - **Secure connections only.** IMAP on port 993. SMTP on port 465, or on port 587 with STARTTLS. The server's
    certificate must be valid for its name; a self-signed certificate is not accepted.
  - **Public mail servers only.** A server on a private, local or internal address is refused, so a mail server inside
    your own network cannot be connected this way.
  - **App passwords.** Many providers (Gmail, Yahoo, iCloud and others with two-step sign-in) accept only an app password,
    which the person creates in their mail account's security settings. The password is stored encrypted and is never
    shown again, written to a log or sent to an AI provider.
  - **The mailbox is never changed.** Reading does not mark a message as read, and nothing is moved, added or deleted. For
    that reason a message the assistant sends may not appear in the mailbox's Sent folder: most providers file it there
    themselves, some do not.
  - **One mailbox per person.** Connecting again replaces it. Five connection attempts a minute per person.
  - **Outbound access.** The api and worker containers need outbound access to the mail servers people name, on ports
    993, 465 and 587. On Kubernetes the chart's network policy allows them (`networkPolicy.mailPorts`).
  - **A password that stops working.** When the mail server later refuses the stored password (for example after
    the person changed it or removed the app password), the card says the connection was refused and shows
    **Reconnect**; the person sets it up again with the new password.
- **Google setup.** The personal connections use the same Google OAuth client as the business connectors (`GMAIL_CLIENT_ID`,
  `GOOGLE_CALENDAR_CLIENT_ID`, `GOOGLE_DRIVE_CLIENT_ID`). On the Google consent screen add the four permissions the assistant
  asks for: read mail (`gmail.readonly`), send mail (`gmail.send`), read calendars (`calendar.readonly`) and read Drive
  (`drive.readonly`). A person may leave "send" unticked; their card then shows "Reading only".
- **Adding meetings and finding people (v4.115.0).** Two more permissions are asked for only when the person chooses them on
  the Google Calendar entry: **Allow adding meetings** (`calendar.events`, to add a meeting with a Google Meet link to their
  own calendar) and **Allow finding people in my contacts** (`contacts.readonly`, to look up an attendee's address when they
  ask). Add both to the consent screen. Connections made before stay read only until the person allows them; contacts are
  read only when the person asks and nothing from them is kept.
- **Consent.** Reading needs the workspace's AI-analysis consent (Settings). In `local_only` mode it needs a private model;
  without one nothing is read.
- **Nothing is copied.** Mail, calendar entries and documents are read when their owner asks and are not stored. The
  earlier background copy of workspace mail into shared memory has ended; what it saved before is in the Privacy review.
- **Sending.** A reply, follow-up, shared brief or meeting recap goes from the person's own mailbox when it is connected with
  permission to send, otherwise from the business mailbox. The approval card names the From address, shows the whole text,
  and only that person can decide it, the workspace owner included. The message goes from the mailbox it was prepared
  with: if that mailbox was disconnected or now belongs to a different account by the time of approval, nothing is sent
  and the person is asked to prepare it again.
- **Disconnecting** deletes the stored sign-in details. For Google it also asks Google to remove the access; if Google does
  not confirm, the page says so and the person can remove ErezAgent under Google Account -> Security -> Third-party access.
  Microsoft offers no way for an app to end its own access, so the person can also remove the app in their Microsoft
  account. For a mailbox by IMAP the stored password is deleted; the person removes the app password at their mail
  provider.
- **When an account changes.** A person who is deactivated, or whose account becomes a venture staff account, can no
  longer use their connections, from the next request on.

### Privacy review and private memory

- **Privacy review (Memory page, owners).** Notes and answers that earlier versions saved for the whole workspace from a
  person's conversation are listed once. For each, an owner chooses **Keep shared** or **Make private to me**; each decision is
  written to the audit log. In a workspace with several owners, an item one owner made private is shown to the others as
  "Made private by <name>" without its text. Nothing moves until someone decides.
- **Private items without an owner.** On an installation with one account they were given to that account during the upgrade.
  With several accounts they are listed for owners to assign to a person or to make business memory.
- **Personal folder of the vault.** Each person's private notes are in their own sub-folder and only that person reads them.
  Notes written there by earlier versions stay visible to owner accounts.
- **Memory by venture.** A memory saved in a venture's conversation or mission is used in that venture. Memories saved before
  the upgrade stay workspace-wide unless they could be tied to a venture.
- **Data export.** An owner's export holds the shared business data and that owner's own personal items. Another person's
  request is answered from that person's own export.
- **Removing an account** removes its personal items with it.

### Routines

A routine is a workflow with a schedule.

- **Switching on** is an owner's action in the web app (the Routines list in the Executive Office, or the approval waiting
  there). A schedule saved before v4.107.0 shows "schedule not yet confirmed" until an owner switches it on.
- **Every run asks first** by default. The approval lists each step with the exact values, the agent it runs as, how often a
  failed step is tried again and the workflow that would undo a failed run. An owner can turn the per-run approval off only for
  a routine of internal, low-risk steps; a step that reaches outside still shows its exact content before it leaves.
- **Editing a routine** withdraws its waiting approvals and switches it off until an owner switches it on again.
- **Missed runs are not made up.** After downtime the owner gets one note and the routine continues at its next time.
- **Guards.** Three failed runs in a row pause a routine. Each run has a token limit that counts everything the run starts;
  at the limit its AI work stops and the owner is told. A routine whose owner can no longer approve pauses too.
- **One switch for all.** The feature flag `routines_schedule` (on by default) stops every scheduled routine on the
  installation while it is off, including runs already approved. The emergency stop and a recovery hold do the same.
- **Plan limits** count routines that are switched on (section 11).

### Autonomy dial and learned preferences

The **Autonomy** page lets an owner propose that an internal action (drafting, lead scoring, meeting briefs) runs without an
approval card once it has been approved and completed ten times without a reversal. The proposal shows its evidence, waits
through a cooling period of 48 hours and takes effect only when an owner approves it under Self-improvement. Reversing one run,
or **Reset**, puts the action back behind approval at once. Anything that reaches outside the system is never on the dial.
Settings lists the writing preferences learned from a person's own edits; each can be revoked there.

### What is asked by voice

A change asked for by voice, on any surface, is read back with Yes and No and runs only after a plain yes in the same
conversation within ten minutes. This includes a spoken request that searches the web or asks an agent to act. Typed requests
are unchanged, and outside actions still need their approval after the yes. No setting turns this off.

One case is decided by the yes itself (since v4.116.1): when an **owner** says yes to a meeting the assistant just read back, and the meeting is
exactly the one that was read back, the booking approval is created and recorded as approved by that owner in the same step, through the same
checks as the Approvals page. It appears in the history of Approvals. An operator's yes, a typed request, an agent, a connected MCP client and a
meeting that changed after the read-back still wait in Approvals.

### "May already have happened"

When a send is interrupted after it started, ErezAgent does not repeat it. The item is shown as possibly done:

- **Execution Center**: "Whether this happened is unknown", with **It happened** / **It did not happen**.
- **Approvals**: a retry of an approved action asks you to confirm it did not happen first; outreach e-mails appear under
  "Delivery unknown" with **Send again**.
- **CRM document requests**: **Send again** asks for confirmation.
- **Refunds**: a retry asks you to check the payment provider first when a second refund could be paid.
- **Backup Center -> Recovery -> interrupted work** lists all of them in one place.

Check the other system (the sent mail, the calendar, the provider's dashboard), then record what you found.

### Support replies and calendar e-mails

- Each venture's support settings have **Send AI support replies (e-mail and portal) without my approval**. Off, every reply
  waits on the Approvals page and the customer sees a short holding line. On, replies go out, except one that mentions an
  amount, a refund, a legal commitment or a link outside the venture's own website, which always waits. Customer Readiness
  lists the ventures that reply automatically.
- Each appointment type has **Google Calendar e-mails**: e-mail all guests, only guests outside your organization, or nobody.
- Since v4.115.0 each appointment type on the Appointments Types tab also has **Send customers a reminder e-mail the day
  before**. Clear it for a type whose customers should not get a reminder.
- **Meeting reminders for your own team.** A few minutes before a meeting a person hosts, or one the assistant added to their
  own calendar, they get a reminder with the join link in the app, on the phone and in Telegram. Each person chooses how
  early, or **No reminder**, under **Reminder before a meeting** in Settings > Assistant (web) or Settings > Notifications
  (phone); the default is ten minutes, and quiet hours and focus time are respected.

### Live voice conversation (v4.115.0)

Live voice conversation lets owners and operators talk without pressing a button, in the web voice panel and on the phone:
the assistant hears them as they speak, answers when they pause, and can be interrupted. Requests that change something are
still read back and wait for a yes.

- **Switching it on.** It is off until an owner switches it on for the workspace in the web app: **Settings > Voice
  interaction > Live voice conversation**. Each person can then turn it off for themselves (on the phone under More >
  Settings). Observers and venture staff do not use it.
- **What it needs.** Speech recognition by OpenAI (`STT_PROVIDER=openai` with an OpenAI key). A workspace that keeps speech on
  its own computers (`local_only`) does not use it. Speech goes to the voice provider configured for your installation, as
  recorded voice messages do today.
- **Your own reverse proxy or ingress** must pass WebSocket upgrades for `/api/v1/voice/stream` (see the Deployment Guide). The
  shipped configuration already does.
- **Limits.** A conversation lasts up to 15 minutes and ends after a minute of silence. The daily voice limit, your AI budget,
  the emergency stop and a plan's monthly minutes (section 11) apply.
- **When it cannot start** -- switched off, not available for your provider or privacy settings, a limit reached, actions
  paused -- the app says why once and uses recorded voice messages as before.
- **Timing.** Owners see how long each step of a spoken request took under **System Health > Voice**.
- **v4.115.1.** In v4.115.0 a live voice conversation could not connect and the app always used recorded voice messages; after upgrading to v4.115.1 it opens as described here.

### Known limits

- The web application, the phone app, the assistant's fixed sentences and the customer pages are in English, Hebrew and Arabic (since
  v4.116.0); long reference texts (the practice libraries with their cited sources, the guides on the Docs page, the legal documents)
  stay in English.
- Telegram does not read pictures or files yet.
- WhatsApp delivers free text only within 24 hours of the other person's last message.
- Browser tasks and the built-in browser are not available on Kubernetes, and the built-in browser is for an installation
  with one workspace.
- The Canva connector has been tested against a simulated Canva; do a first create and export on your own Canva account
  before you rely on it.

---

## 28. Model Selection Administration

ErezAgent chooses the AI model for each agent turn and each step of a mission by the kind of work and, once enough finished work has been verified, by those results. This section is for the owner and the installation's administrator: where to see why a model was chosen, how to ask for a change, how to compare a new model with a spending cap, and how to roll a change back.

**What is decided, and what never changes by itself.** The choice looks only at the kind of work (for example architecture, writing code, testing, research, copywriting, financial analysis, a routine classification or a spoken conversation), the risk of the work and whether it needs speed. It never looks at what a person or a model wrote. A model you set for an agent, a preference for a project or record type, and every privacy setting (**Local models only**, AI-analysis consent, private data) are always kept. Calls of the personal assistant are never part of any result. The build engine of a project and the AI preference of a record type remember the engine you chose when you save them; if that engine can later no longer be used (removed, switched off or not allowed by a privacy setting), the best available match is used and the explanation of the choice says so. A routing setting, a model or a quality rating changes only after an approval in **Self-Improvement**.

**When results are used.** A model is preferred over another for a kind of work only when finished work for both has been accepted, rejected or measured: at least 8 verified results from at least 5 tasks over at least 14 days, and a clear difference. Each business and venture is judged on its own. Until then the standard model is used and the screens say "not enough data". This is expected on a new installation and for work that is rarely accepted or rejected in the app; nothing is estimated in its place.

### Where to see why a model was chosen

1. **In chat or by voice (any role).** Ask "why did you use this model?" or "what did that cost?", in English, Hebrew or Arabic, with the mission or task open, or after an answer. The answer names the kind of work, the model, the reason and the cost, including failed or repeated calls. Chat and voice only explain; they cannot change a model.
2. **AI Model Routing & Cost > Routing.** Recent model choices are listed; select **Why this model?** on one to see the kind of work, who set the model (you, the standard model, the best available match, verified results, a stronger retry or another provider that took over), what else was weighed, the privacy rule that applied and the calls with their cost.
3. **Resource Manager > Effectiveness.** Verified results by kind of work, model and venture: the number of verified results and tasks, the first-pass rate with its range (shown from 5 results), retries, escalations, rework cost and the cost per verified result. An empty table means no finished work has been verified yet.
4. **AI Model Routing & Cost > Routing, savings.** Savings are shown as **Estimated** (worked out from prices), **Projected** (carried forward at today's rate) and **Verified** (only from comparable work whose results were confirmed, retries and rework subtracted). A reused earlier result is shown as a rate, not as money saved.

### Ask for a routing change

1. An installation's administrator opens **AI Model Routing & Cost > Routing** and chooses **Request a change**: the kind of task, the model to route it to (leave empty to remove an override) and whether the override is on, then **Send for approval**. Nothing changes yet.
2. The proposal appears in **Self-Improvement**. A change that affects the whole installation is approved by the installation's administrator; a change that applies to one workspace (an agent's model) is approved by that workspace's owner.
3. When it is approved, ErezAgent records how the work was performing at that moment. After the change, later verified results are compared with that starting point. If they are better, the proposal is marked **validated**. If they are worse, a rollback is recommended (below). A verdict needs enough verified results on both sides, so it can take several weeks to appear.

To change one agent's model, use the agent's settings or the model-change proposal in Self-Improvement; a model you choose is never replaced by a routing setting, by results or by a retry.

### Standard model for each kind of work (v4.115.0)

Each kind of work can run on a standard model of a fitting tier: conversations, typed or spoken, on the balanced model (Claude Sonnet 5.6 since v4.120.0, before that Claude Sonnet 5.5), classification and summaries on the fast model (Claude Haiku 5.5), and the strategy steps of a mission on the premium model (Claude Opus 5.6 since v4.120.0, before that Claude Opus 5.5). An installation you upgrade keeps the earlier two until its administrator approves the update described under "Current Claude models (v4.120.0)". Mission planning, goal breakdown and the Executive Board use the premium model. A model you chose for an agent always stays as it is.

- **On a new installation** the standards are in use from the start.
- **On an installation you upgrade**, nothing changes on the day of the upgrade. Two proposals appear in **Self-Improvement**: **Use a standard model for each kind of work** (one per workspace, approved by its owner) and **Run planning and the Board on the premium model** (one per installation, approved by the installation's administrator). Each lists what it changes. Approve, or reject to keep things as they are; a rejected proposal is not offered again. After approval, the change can be undone in one step from Self-Improvement.
- **The Board's discussion (v4.116.1).** A new installation runs the Board's own discussion on the premium model as well. On an installation you upgrade to v4.116.1, the installation's administrator gets the proposal **Run planning and the Board on the premium model** once more, also when it was approved before: it now includes the Board's discussion and moves a few rows that still named the earlier standard model to the current one. It says how many routing rows it moves. Until it is approved, the Board keeps the model it uses today. If the earlier proposal is still waiting, decide it first; the remaining changes are offered afterwards. A change you rejected is not offered again, and a row you changed yourself is left as it is.
- **AI Model Routing & Cost > Routing > Standard model per kind of work** shows each kind of work with its tier and model, and whether the standards are in use in your workspace.
- A model that no approved change explains is treated as your own choice and is never replaced.

### Current OpenAI models (v4.116.0)

For OpenAI the fast, standard and premium models are GPT-6 Luna, GPT-6.1 Terra and GPT-6.2 Sol (before: GPT-4o mini, GPT-4.1 and GPT-6.1 Sol).

- **On a new installation** they are in use from the start.
- **On an installation you upgrade**, nothing changes on the day of the upgrade: the installation keeps the OpenAI models it used. One proposal
  appears in **Self-Improvement** for the installation's administrator, **Use the current models of each tier**, listing each position, the model in
  use, the model it would move to and both prices.
- **When you approve it**, each new model is first tried once on your own OpenAI account (a short tool call, a structured answer and, for the
  standard model, an image). A model that does not pass is not used, the proposal says so, and its position keeps the previous model.
- **To undo it**, open the applied proposal and choose **Propose a rollback**; the previous models come back where nothing changed them since.
- A build check makes sure the fast, standard and premium models of every provider stay current, so a position no longer falls behind.

### Current Claude models (v4.120.0)

Claude Sonnet 5.6 is the standard model and Claude Opus 5.6 the premium model (before: Claude Sonnet 5.5 and Claude Opus 5.5). The prices are the same as before. The fast model stays Claude Haiku 5.5.

- **On a new installation** they are in use from the start, and the built-in agents start on the current Claude models as well, so there is
  nothing to approve.
- **On an installation you upgrade**, nothing changes on the day of the upgrade: the installation keeps the Claude models it used. Within a day one
  proposal appears in **Self-Improvement** for the installation's administrator, **Use the current models of each tier**, listing each position, the
  model in use, the model it would move to and both prices.
- **To approve it**, sign in as the installation's administrator, open **Self-Improvement**, open the proposal, check the list and choose **Approve**.
  Each new model is first tried once on your own Anthropic account (a short tool call, a structured answer and, for the standard model, an
  image). A model that passes is then used wherever the installation used the earlier model of the same position. A model that does not pass
  is not used, and its position keeps the earlier model. When the check of a model did not pass, **AI Model Routing & Cost** shows the reason
  under **Newer models in the catalog**, and the same proposal is offered again within a day, so you can approve it once the cause is repaired.
- **To keep the models you use**, reject the proposal. It is not offered again.
- **To undo it**, open the applied proposal and choose **Propose a rollback**; the earlier models come back where nothing changed them since.
- A model you chose yourself, for an agent or for a kind of task under **AI Model Routing & Cost**, is never changed by this.

**Agents with their own model.** An agent that has its own model set to Claude Sonnet 5.5 or Claude Opus 5.5 (or an earlier Claude model) keeps
it. Each workspace owner gets one proposal in **Self-Improvement**, **Move your agents to the current Claude models**, that lists every such agent
with the model it has and the model it would get. Approving it moves exactly the listed agents; rejecting it leaves them as they are and it is
not offered again; an applied proposal can be rolled back in one step. On an installation you upgrade, this proposal appears after the
installation's administrator approved the models above, and only for the models that passed their check. If only one of the two models has
passed, the proposal lists the agents for that model, and a second proposal follows for the others when their model has passed. On a new
installation the built-in agents already use the current models, so this proposal appears only for an agent whose model you set to an
earlier one yourself.

**Claude Opus 5.6 and data retention.** Anthropic serves Claude Opus 5.6 only to an account that keeps request data for 30 days. An Anthropic
account with standard data retention already does; an account with a zero-data-retention arrangement does not, unless Anthropic agreed
otherwise. Claude Sonnet 5.6 and Claude Haiku 5.5 have no such requirement.

- **What you see when the account does not meet it.** On an installation you upgrade, the check of Claude Opus 5.6 does not pass, the premium
  position stays on Claude Opus 5.5, and **Newer models in the catalog** says that the model needs 30-day data retention. On a new installation,
  premium work is answered by Claude Opus 5.5 at the same price; the **Readiness Check** shows the line for Claude Opus 5.6 as configured but not
  verified with the same reason, and the explanation of a model choice says that Claude Opus 5.5 was used because the account does not keep
  data for 30 days. Nothing fails and no other provider is used for this reason.
- **To use Claude Opus 5.6**, sign in to the Claude Console, open the workspace your API key belongs to, choose **Standard data retention**
  (30 days) in its settings and save. Then run the **Readiness Check** again (new installation), or approve the proposal that is offered again
  within a day (upgraded installation). Premium work moves to Claude Opus 5.6 within about ten minutes.
- **To stay without data retention**, change nothing. Premium work stays on Claude Opus 5.5.

**Same depth of answers on the standard model.** Claude Sonnet 5.6 by default works less on an answer than Claude Sonnet 5.5 did. ErezAgent
asks Claude Sonnet 5.6 for the same level Claude Sonnet 5.5 used (high), so the standard model answers with the depth you are used to. The
premium model is unchanged in this respect.

### Compare a new model with a spending cap (owner)

Use this when you want evidence about a new model before routing any work to it. It is off until you start one.

1. In **Self-Improvement**, choose **Compare a new model**. Name the new model and the model in use, choose a kind of text work, and write 1 to 12 example tasks. Each task has an automatic check (an exact answer, one of several answers, an answer that contains given words, a number, or JSON with given keys); a model never judges another model's answer. Type a **spending cap** in USD. Optionally choose to have a proposal created if the new model is clearly better. Both models need a published price.
2. **Send the request.** Nothing runs and nothing is spent. The example inputs are sent to the providers of both models when it runs.
3. When you are ready, choose **Review and approve**. Type the spending cap again; **Approve and run** is available only when it matches. This can be decided only in the web app, by the owner, not from chat, voice, Telegram or the phone.
4. The comparison runs the tasks on both models, stops before a call that would pass the cap, and shows the result: which model did better, or no demonstrated difference, or not enough checked tasks to conclude; and the amount spent of the cap. Every call is recorded in the AI cost figures. A task that ended in a provider error or a cut-off answer is left out of the comparison.
5. The result never changes routing. If you chose a proposal for a clear win, it appears as an ordinary proposal that needs its own approval.

After a restore or a recovery on a new machine, a comparison you approved that had not finished when the recovery point was taken is held. The Recovery tab lists it as **Approved model comparison that had not finished**, with the amount already spent (from this installation's call log) and the spending limit that is left. The previous installation may have run it after the recovery point, and your model provider's usage page shows whether it did. Nothing runs it until you decide: **Let it run once the hold is released, within its remaining spending limit** continues it (it keeps what was already checked and stops before the limit), and **Do not run it** closes it without spending anything more. The hold cannot be released while this decision is open.

A suggestion from the cost review that has no cap yet cannot be approved as it is: choose **Set up the comparison** to add example tasks and a cap.

### Roll a change back

1. If verified results fell after an approved change, the proposal shows that a rollback is recommended and a **rollback proposal** appears. Nothing is restored until it is approved.
2. To ask for a rollback yourself, open the applied proposal and choose **Propose a rollback** (owner). The screen shows the setting in force now and the setting that would be restored.
3. Approve the rollback proposal. Approving puts back the setting that was recorded before the change and nothing else. A rollback of an installation-wide change is approved by the installation's administrator, and a routing rollback is refused if the routing setting has been changed again in the meantime.
4. If the setting before the change was not recorded (a change made before this version), the proposal says so and cannot be restored automatically.

### New models

When a provider lists a new chat model, ErezAgent records it and runs one small test call, so it appears in the Resource Manager review list as discovered, then verified or unverified. It is never used for work and never becomes active by itself. An owner reviews it and chooses **Promote to active**. Models of other kinds (embeddings, speech, images, video) are not added to that list.

### Image, video and audio creation

The provider for an image is chosen from the providers you have connected, and each attempt is recorded with its cost. Video and audio creation appear as capabilities; **video shows that no provider is configured yet**. A text model never stands in for an image or video generator.

### Who can do what

| Role | See choices, results and savings | Request a routing change, a comparison or a rollback | Approve or reject |
|---|---|---|---|
| Owner | yes | comparison and rollback (web app); routing change when also the installation's administrator | yes; a comparison only in the web app with the cap typed |
| Installation administrator | yes | routing change | yes, including changes that affect the whole installation |
| Operator | yes | no | no |
| Observer | yes (read only) | no | no |
| Venture staff, customer portal, expert reviewer | no | no | no |

### Good to know

- **Retention.** Records of model choices are kept for 400 days, like the call log. Verified results by kind of work are not purged.
- **Costs.** A comparison, a discovery test call and a stronger retry are ordinary model calls and appear in the cost figures. A comparison stops at the cap you typed.
- **Where results come from.** Only work that a person accepted or rejected, a check or test confirmed, an expert review decided or a measurement showed counts. A model's own opinion of its answer never does.
- **Marketing results.** An experiment's result lists the models behind its creative assets. It counts as evidence for a model only when one model made all of the assets; offer, audience, budget and timing also shape a result, and copy or media made outside ErezAgent is not attributed.
- **Savings figures may be lower after the upgrade** because reuse of an earlier result is no longer counted as money saved.

## 29. Business Data and Insights Administration

Since v4.117.0. This section is for the owner and the administrator of an installation. It covers connecting the databases the business already
runs, deciding what may be read, approving the figures that come from them, and the limits and records around them. People who use the
figures (asking questions, dashboards, findings, reports) read the **Metrics, dashboards and findings** part of the User Guide.

**How it works in one paragraph.** A *data source* is a database (PostgreSQL, Microsoft SQL Server, MySQL or MariaDB) or one REST
connector or MCP server of your workspace, belonging to one venture or to the whole workspace. ErezAgent reads it with a login that can
only read, through a separate service, the *data gateway*, that is the only part of ErezAgent that ever connects to a customer
database. It reads only the tables you allow, applies the protection you set to every column, and computes every figure itself, with
exact arithmetic, from a *metric* whose definition you approved. An AI model may help choose which approved metric answers a question,
but it never produces a number. Nothing is ever written to your database.

### Before you start

1. **The plan.** Business data features are part of every plan; the counted limits are in section 11 (Plan & Billing).
2. **The data gateway.** On a Docker Compose install it runs as its own container, `data-gateway`, on two networks of its own, and the
   installer generates `DATA_GATEWAY_INTERNAL_TOKEN` for you (also on an upgrade). Nothing else is needed for a database that is
   reachable from the machine, such as a cloud database or a server on your network. If the token is empty, **Connector Center >
   Data sources** says that the service that reads databases is not set up, and database sources cannot be checked. On Kubernetes
   set `dataGateway.enabled: true` and give the token (see `docs/DEPLOYMENT_GUIDE.md` and `KUBERNETES.md`).
3. **Network.** The machine that runs ErezAgent must be able to reach the database server on its port (5432 PostgreSQL, 1433 SQL
   Server, 3306 MySQL and MariaDB). A database on a private address is allowed only after you approve the exact addresses (below). A
   database that runs in a container on the same machine as ErezAgent is reached by attaching that container to the gateway's outside
   network: `docker network connect <project>_data_gateway_egress <container>`, then put that network's address range (for example
   `172.28.0.0/16`) in `DATA_GATEWAY_CUSTOMER_NETWORKS` in `.env` and restart the `data-gateway` container.
4. **Who can do what.** Only the **owner** connects, changes, approves or shares a source, sets how a column is shown, and approves a
   metric. An **operator** can test a connection, read the structure, propose which tables and columns to use and propose metrics; the
   owner decides. An **observer** can see sources and read what is shared with them.

### Create a read-only login

Ask the database administrator to create a login that can only read. **Connector Center > Data sources > Add a data source > Show a
script that creates a read-only login** shows the script for the database type you chose (an administrator can run it as it is). Replace
the placeholders: `{{login}}` the name of the new login, `{{password}}` a password of your own, `{{database}}` the database to read,
and, for PostgreSQL, `{{schema}}` the schema (usually `public`). Every script can be run again safely.

| Database | What the script does |
|---|---|
| PostgreSQL | Creates a login with no superuser, create-database, create-role, replication or row-security bypass right; lets it connect to the database and read all tables of the schema, now and later; makes every session of the login read only |
| SQL Server | Creates a login and a database user with the `db_datareader` role and the `db_denydatawriter` role, denies execute, insert, update, delete, alter and references, and denies creating tables, views, procedures and functions; execute is also denied in `master`, so system procedures cannot run |
| MySQL | Creates the user and grants `SELECT` and `SHOW VIEW` on the database, and nothing else |
| MariaDB | The same as MySQL, and limits every statement of the login to two minutes |

ErezAgent checks the login before a source can be used. A login that can change data, create objects, administer the server, run
procedures or read or write files on the server is **refused**, and the screen lists what the login can do; fix the login and test
again. There is no way to override this. A source with a login that was fine and later gains such a right moves to **Needs checking**,
its schedules and monitors pause, and you get a notice.

### Connect and approve a source

1. **Connector Center > Data sources > Add a data source** (or **Connect a database** on the Databases card of the Credentials tab). Choose the kind, give it a name and say what it belongs to: a venture or the
   whole workspace. A source of the whole workspace is used by a venture only after you share it with that venture (**Share with
   ventures**); a venture never sees another venture's source.
2. Enter the server address, port, database name, the login and its password. The login is saved encrypted, is never shown again and is
   never sent to an AI model. Choose the encryption: **Encrypted, certificate and name checked** (recommended), **Encrypted,
   certificate checked**, or **Not encrypted** (the screen warns). **More connection settings** has the certificate authority for a
   server whose certificate you signed yourself, the **Approved addresses** (one per line; the source may connect only to these), the
   switch **The server is on a private network**, and a client certificate and key.
3. Choose **What AI may see** and **Where AI runs** (below) and the **Limits**: rows per reading (5,000, at most 50,000), time allowed
   (20 seconds, at most 120), readings at the same time (2, at most 8) and readings per day (2,000). A REST or MCP source asks for the
   connector or server instead of the connection details, and uses only its read operations or read-only tools.
4. **Test connection.** The result says whether the server answered, which addresses it resolved to, its version, and whether the login
   can only read. Fix anything it lists before going on.
5. **Ask for approval.** The request appears in **Approvals** and only the owner can decide it, in the web application. The card shows
   where the data is (the addresses), which login reads it, what an AI model may see, and the limits. After you approve, the source is
   **In use**. A change of the address, the port, the database, the encryption, the login (not just its password), the AI settings or
   the limits, or showing a column more openly than its usual setting, asks for approval again; a new password for the same login, a
   stricter setting or lower limits do not. The **Ask for approval** button is shown only while a source needs approval, never on one
   that is already in use; the approval card is labeled **Data source**.
6. **Read structure.** ErezAgent reads the names and types of tables, views and columns and how they refer to each other, never the
   data. Every table starts as **not allowed**. Open **Structure** and allow the tables the business should use (**Allow all** allows
   everything shown). A table added to the database later also starts as not allowed. The structure is read again once a day; the
   screen shows what changed.

### What an AI model may see

Set per source, in the approval. The default is the middle of the list.

| Setting | An AI model sees |
|---|---|
| Nothing goes to an AI model | nothing of this source; approved metrics still answer questions by name, with a fixed sentence |
| Names of tables and columns (default) | the names and types of the allowed tables and columns, never data; enough to propose metrics and answer other questions |
| Names and totals | also totals and counts, never single rows; enables written explanations, the figures in the Board's briefing and the agents' working context |
| Names, totals and masked rows | also a few rows, with every column treated as set below |

**Where AI runs** can be **Any AI provider the workspace uses** or **Only a model on this installation**. When your workspace is set to
local models only, every source follows that. If a local model is not set up, approved figures are still answered and the answer says a
local model is needed for the rest. Your workspace's AI-analysis consent (Settings) must be on for any setting above the first. While consent
is off, a proposed business model or an explanation is made without an AI model, and the note says that consent is off and that
the owner turns it on in Settings > Data & Privacy.

### Protect columns

Each column gets a treatment by its name and type, in English, Hebrew and Arabic: **Shown as it is**, **Partly hidden** (for example
e-mail addresses and phone numbers), **Replaced by a code** (people's names, identity and account numbers; the code is the same each time, so counting
and grouping still work) or **Blocked** (passwords, keys and other secrets cannot be selected at all). In **Structure**, open a column
to make it stricter at once. Showing a column more openly than its usual setting (it is marked **More open than usual**) needs a new
approval of the source that names the column. An operator can propose a change; you confirm or keep it as it is. A result is protected
before it is kept, shown, exported or sent to a model, so a person without the right to see a column never sees it, also from a result
someone with more rights asked for earlier.

Since v4.118.0 a column that holds a person's name (full, first or last name, a customer or contact name) is replaced by a code by
default. On a source connected before, open it and read its structure again (**Read structure**) to apply this; a column whose treatment
someone set by hand keeps that choice.

### Who may use a source

**Data sources > open a source > Access.** Beyond the owner and the operators, give a role, a department, an agent, a staff role or
a person one or more of: **See** (look at the figures), **Ask** (ask questions), **Explore** (read the source directly with statements),
**Export**, **Schedule** and **Use with AI** (let an agent use it). A permission never reaches another venture. An operator is
given **Explore** when you approve a source (you can remove it); an agent never explores unless you give it the permission.

### Approve the metrics

Open **Metrics**. In **Business model**, ErezAgent proposes what the allowed tables mean for the business, how they refer to each other
and which figures are worth following. Each proposal says how it is known: **stated by the database**, **likely from the names**, or
**a suggestion to check**. Answer the short questions it asks (a few at a time) and accept the items that are right. In **Metrics**,
**Propose a metric** (or ask in the chat, for example "Define churn as customers with no invoice for 90 days"): the screen shows the
definition in plain words, the statement it produces, and a trial run on your data. Only the owner approves a metric, from
**Approvals**, also from the phone or Telegram; nothing is shown as a metric before that. Approving a new version replaces the old one
and keeps its history. If a table or column that a metric reads changes or is closed, the metric stops, says why, and a new version is
proposed for approval; the Business Twin (Build My Business) is read for context and your approved metrics are linked to its key figures.

### Dashboards, sharing and exports

Dashboards belong to one venture. The owner and operators create, edit, share and schedule them; everyone else sees only what is shared
with them (by role, person, department or staff role), and **See** and **Export** are separate permissions: **Dashboards > open one >
Share**. An export (Excel, PDF or CSV, in English, Hebrew or Arabic, right to left for Hebrew and Arabic) is recorded in the Audit Log
and kept for 30 days. Every change to a dashboard is a version; **History** goes back to any version.

### Scheduled refreshes and reports

**Dashboards > open one > Schedule** sets a refresh (keeps the figures and history current) or a report (a file sent to people), every
few minutes, hour, day, week or month, at a time and time zone you choose. A report to people of the workspace goes by notice, e-mail,
Telegram or the phone; each person receives it once per period and only if they may view the dashboard. A report to an address outside
the workspace is an e-mail that waits for **your approval each time it is sent**. A saved query used on a schedule is approved once,
for exactly that statement, those tables and columns and the source's protection settings: it keeps running while they are unchanged
and waits for your approval again, once, when one changes. A schedule can be paused, resumed or run now, and counts against the plan
limit while it is not paused.

### Monitors and findings

**Metrics > Monitors** watches one approved metric with one rule: a limit, a change from one period to the next, an unusual value
compared with its own history (at least eight earlier values), the distance to a target, or figures that are out of date. A **finding**
shows the evidence (the figure, the limit, the period, the metric and its version, the source and the time it was read) and also
appears in Attention and Business Pulse; it closes by itself when the figure is back within its limit. **Metrics > Findings** can start
work on a finding (a task or a hand-off to a person), which waits for the owner's approval. On the day you choose, or when the work is
done, the figure is measured again and the result is recorded as improved, unchanged or worse. The Executive Board, Decision Lab,
Customer Intelligence, Business DNA and workflows use the approved figures; the Board and DNA see them only from a source set to
**Names and totals** or higher.

### How long records are kept

The record of what ran on a data source (who asked, what ran, the number of rows, how long it took, why a request was refused) and the
settled report deliveries are kept **365 days** by default. The owner changes this between 30 and 3,650 days with
`PUT /api/bi/retention` and the body `{"retention_days": 730}` (owner only; `{"retention_days": null}` returns to
the default; `GET /api/bi/retention` shows it); every change is written to the Audit Log. A daily job removes older entries, only when a
recent backup exists, and never a report that is still waiting. Kept results of questions live 15 minutes and are left out of backups
and recovery points; dashboard export files are removed after 30 days. A personal data request (export or erasure, section 10) covers
data sources, metrics, dashboards, saved queries, schedules and report recipients: it removes the person from what they created and
from past deliveries, and clears kept results and exports of the workspace.

### After a restore

After you restore a recovery point or recover on a new machine, every schedule is **paused** and every source asks to be **checked**
before anything connects to your database again, so nothing is replayed by itself. Open **Data sources**, test each source and
approve it again where asked, then resume the schedules. A report that was waiting or being sent at the moment of the recovery point is
listed in the **Recovery** tab, where you choose **Do not send** or **Send again**; a report already sent is never sent a second
time by itself.

### Automatic AI work and its cost

Questions and dashboards use no AI model when an approved metric answers them. Data schedules, monitors and re-reading the structure
make no AI calls. The owner's switch **Pause automatic AI work** and the daily safety limit for automatic AI work (section 5) cover the
rest of the platform's scheduled AI work; both leave questions people ask, and the figures themselves, untouched.

### Troubleshooting

| What you see | What to do |
|---|---|
| "The service that reads databases is not set up" | `DATA_GATEWAY_INTERNAL_TOKEN` is empty or the `data-gateway` container is not running. Run the upgrade script again (it adds the token), or on Kubernetes set `dataGateway.enabled: true` |
| **The login can do more than read** | Use the read-only script above, then **Test connection** again |
| **Not reachable** | The server did not answer. Check the address, the port, the firewall and, for a private address, the approved addresses; the source returns to use by itself when it answers again |
| **The secure connection could not be made** | Check the certificate and the encryption setting; add your certificate authority under **More connection settings** |
| **The address is not allowed** | Addresses of this machine, of ErezAgent's own services and of cloud metadata services are never allowed; use the server's own address |
| **Needs checking** or **Needs approval again** | A restore, a changed login right or a changed setting. **Test connection**, then **Ask for approval** |
| A metric or widget says it is not valid | A table or column it reads changed or was closed. Open the metric: it says what changed and proposes a new version |
| A request was "not allowed by the safety checks" | The statement was not one plain read of allowed tables and columns. Nothing reached the database; the reason is in **What was read** |
| A new source or report waits | The plan limit is reached. Switch something off, add an add-on, or move to a larger plan (section 11) |

---

*(c) 2026 Erez Rozenbaum. All Rights Reserved.*
