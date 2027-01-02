# Solution Guides -- ErezAgent for Specific Industries

**Version: v5.3.0**

For a full history of what's shipped and when, see the release notes (CHANGELOG.md) that come with every release.

---

## Before You Start Any Industry Setup -- Set Your Company Foundation

Before configuring any industry-specific modules, navigate to **Company Foundation** in the sidebar (under Strategy & Governance) and complete two things:

1. **Company Constitution**: Your company identity (one sentence), values, non-negotiables, vision, and any additional context (decision principles, board mandate, risk tolerance). This is injected at the top of every Executive Board deliberation.
2. **Active Mission**: Your highest-priority goal right now -- headline, metric, target value, deadline, key results, and constraints.

Without Company Foundation, the AI Board reasons generically. With it, every recommendation is grounded in who your company is and what it is trying to achieve.

> **Quick setup**: In the installer wizard, Step 8 prompts you to fill this in. If you skipped it, go to Company Foundation now -- it takes about 5 minutes and immediately improves board deliberation quality.

---

## ErezAgent for SaaS Founders

**Core value**: Revenue intelligence, customer health scoring, and churn prevention running automatically while you build.

### Setup for SaaS
0. Complete **Company Foundation** (sidebar > Strategy & Governance > Company Foundation) -- set constitution + mission before anything else
1. Connect **Stripe** -> `Platform -> Connectors -> Stripe`
2. Connect **GitHub** -> for engineering velocity metrics
3. Create a revenue goal in **Outcome Engine** with your MRR target
4. Enable **Customer Success** department -- set churn risk thresholds

### What runs automatically
- **Hourly**: a revenue-drop trigger (week-over-week, with a threshold you set in Executive Governance) can convene the Executive Board
- **Weekly (Monday)**: Customer health scores recomputed from each customer's open support incidents
- **Every 30 minutes**: Attention Feed surfaces customers with a critical health score or a high churn risk
- **Daily (08:00 UTC)**: Renewal outreach is drafted for customers whose contract end is approaching, for your approval
- **Monthly (1st)**: Finance reconciliation report for the previous month in Finance Dept

### Key agents for SaaS
| Agent | Role |
|---|---|
| Revenue Intelligence Agent | Pipeline analysis, deal scoring |
| Customer Success Agent | Health scoring, renewal flagging |
| Growth Agent | Conversion funnel analysis, SEO monitoring |
| Finance Agent | Revenue and invoice tracking |
| Engineering Agent | Build and sprint work, incident detection |

### ROI example
SaaS founder with 200 customers: ErezAgent flags the accounts whose health score has fallen or whose churn risk has risen, and drafts renewal outreach for customers approaching contract end. You review and approve; nothing is sent without your approval.

### Give your support Persona a real name
Your public Support and Booking Portals can show a configured representative's name and avatar
instead of the generic "Support" label -- ask in chat ("create a support representative for
[venture]") or configure it directly in **Persona Management**. Customers get a consistent,
named point of contact; nothing about what the AI is allowed to do changes.

### Sell your own subscriptions -- Venture Commerce
If your venture is itself a subscription product, you can now define its products and prices and
sell real recurring subscriptions to your own customers, using your venture's own connected
Stripe or PayPal account -- entirely separate from your ErezAgent platform subscription. Real
cancellation, refunds through a governed approval, tax by your customer's country, and automatic
dispute tracking, the same real machinery your platform runs on. Manage it from
**Venture Commerce** (Revenue & CRM group), with Products, Subscriptions, Refunds, Usage and Billing tabs for the
selected venture (also available over `/api/venture-commerce/...`). Cancelling or refunding stays
under your control; refunds go through an approval. If you'd rather
not process payments through ErezAgent, choose **Metering** as the venture's billing method (or set a
product to metering only): subscriptions are created without a checkout, ErezAgent closes each billing
period and drafts the usage statement and invoice draft (never finalized automatically), and you record
the payment when it arrives. Statements and invoice drafts are not tax invoices, so keep issuing your legal
invoices from your own accounting system; signed webhooks and exports (Revenue Center -> Billing ->
Integrations) can feed it. Rapyd and Pelecard are not available for venture subscriptions.

### Generate UI components and research design patterns
Three tools are pre-registered and ready to use from **Command > Capability Engine > Capability
Registry > Catalog** (category Design Intelligence): **21st.dev Magic** generates production-ready React + Tailwind CSS components
from a text description (e.g. "a KPI summary bar with 4 metric tiles, dark background, cyan
accent") -- requires `TWENTY_FIRST_API_KEY` in `.env`. **Exa AI Search** finds design references
and competitive UI examples ranked by meaning, not keywords -- requires `EXA_API_KEY`. **Design
Review** captures a real screenshot and Lighthouse audit of any URL and returns specific UX
feedback -- needs the Playwright sidecar, which is available only when ErezAgent runs from its source code
(`docker compose --profile mcp up -d playwright-mcp`) and not in an installation made with the installers;
no API key required. All three (plus 3 more pre-seeded tools) go through the same governed
8-stage lifecycle every external AI capability uses before it can run live agent tasks
(`discovery -> evaluation -> recommendation -> approval -> acquisition -> validation ->
knowledge_capture -> continuous_review`), so you always know what's active and what it costs.

### Collect onboarding documents from new customers -- CRM Workspace + Document Collection
If onboarding a new customer needs paperwork (a signed order form, compliance/KYC documents),
CRM Workspace gives every customer one unified view (deals, projects, support history, activity),
and Document Collection turns that into a real checklist: create it from a template, request the
missing items by email or WhatsApp, and let the customer reply or upload directly through their
own portal. AI proposes which item a received file satisfies with a visible confidence score --
anything uncertain lands in a review queue rather than being auto-accepted.

### Know which customers need attention today -- Customer Operating Intelligence (v4.79.0)
CRM Workspace's **Needs Attention** section surfaces real findings per customer (churn risk, a
renewal coming up, a stalled deal, an overdue document, an SLA breach) with a confidence label and,
where a direct action exists, a one-click **Execute**. The portfolio-wide **Needs Attention** tab
answers "which of my customers need a look today" across your whole book, filterable by venture and
severity. Ask Executive Office by voice or chat -- "which renewals are coming up," "what does Acme
Corp need from us" -- and get a governed, versioned **AI Brief** for any customer before a call.

---

## ErezAgent for Law Firms and Professional Services

**Core value**: Client matter tracking, deadline management, knowledge retrieval, and document drafting -- all approval-gated before any client interaction.

### Setup for Professional Services
0. Complete **Company Foundation** -- set your firm's constitution (practice areas as non-negotiables, client-first values) and active mission (revenue or headcount goal)
1. Connect **Google Workspace** (Gmail + Drive + Calendar)
2. Import your existing notes into the vault (Memory page > Document Ingestion > **Notes folder (.zip)**) for knowledge management
3. Create client matters as Ventures in the Ventures module
4. Set approval policy: all client-facing actions require manual approval

### What runs automatically
- **Deadline detection**: Mission sensor flags active missions whose due date has passed in the Attention Feed (every 30 minutes)
- **Document intelligence**: Business DNA accumulates patterns from case history
- **Knowledge retrieval**: Executive Chat can search your vault for relevant precedents, notes, and templates

### Security and compliance
- Client data is stored on your own infrastructure. Document text is sent to your configured AI provider only as described in Settings > Data & Privacy (identifiers masked by default, or local models only)
- Audit Log records every action with timestamp, reason, and outcome
- Data retention is configurable (events 90 days and audit logs 730 days by default); the daily
  cleanup only runs after a recent completed backup. See the Privacy Policy and Settings > Data & Privacy
- GDPR-compliant: client data deletion workflows via the policy engine

### Key use cases
- Draft client email -> Agent drafts -> you review -> you approve -> sent
- Research matter history -> Executive Chat: "Show me all notes about the Acme case"
- Overdue alerts -> Attention Feed surfaces a mission whose due date has passed, such as an overdue Acme filing
- Draft or review a contract for a client engagement -> "Legal, draft a mutual NDA" or "Legal,
  review this vendor agreement" -- 7 jurisdiction-general contract skills cover NDAs, SaaS
  agreements/terms, vendor/reseller review, IP-assignment review, trademark clearance, and
  open-source license compliance, on top of the existing Israel-specific pack
- Review an uploaded contract -> Contract Intelligence page -> **AI Review** -> pick the relevant
  review and get the result directly on the page. A contract can be linked to a client's business
  (the page filters by it); a failed analysis leaves the contract unchanged, and every legal
  answer ends with the statement that it is an AI-prepared draft for qualified counsel, not legal
  advice. Each contract also has a jurisdiction the client's owner states, facts, counsel flags
  and owner-supplied law sources; when the owner has approved an expert-review policy that lists the
  triggers, a flagged contract asks for review by a qualified expert before it is sent for signature
- Finance for a client business (v4.102.0) -> Finance and FinOps pages -> import the client's
  cloud and tool costs from a CSV or JSON file (a second import of the same rows adds nothing) ->
  set the monthly or quarterly budgets -> the budget variance report shows budget, recorded actual
  and variance per period and venture. A saving counts as realized only when the recorded costs
  before and after show it, and the profit and loss statement shows a figure as pre-tax until the
  owner sets a tax rate. A spend or a Decision Lab commit waits for its evidence steps or an
  owner waiver, and the person who requested an action cannot approve it when another approver exists
- Sales and customer success for a client business (v4.103.0) -> Sales Department and Customer
  Success pages -> open a deal in **Deal readiness** to see which discovery answers and buying-process
  elements are evidenced and which are missing, and record what the buyer said with its source. A
  statement counts only when its source is found and its label allows it, and a contact's title never
  counts. The owner sets what makes a deal complex or a customer strategic; a value that is not set is
  listed as missing. A customer who left is marked churned, which keeps its renewal, health and
  lifecycle history, instead of being deleted. Readiness is shown for guidance and blocks no stage or action.
- Product opportunities with evidence (v4.104.0) -> Product page -> signals show who reported them, and an
  opportunity's reach is the number of distinct identified reporters -> the owner states the outcome target
  (metric, value, days) and sets the minimum number of reporters -> **Validate** works when a written problem,
  enough reporters and the target are in place; otherwise the page lists what is missing and nothing goes to
  the Board -> **Request Decision** -> approving creates one delivery mission and one proposed requirement ->
  release and outcome follow the recorded facts, and a person enters readings of the target metric. Until a
  reading exists the result is "measurement unavailable".
- Validate before you build (v4.105.0) -> Product page -> open an opportunity -> **Practice readiness** shows the advice (for example more reporters or run a validation) -> **Plan a validation** with the expected result and the smallest test ->
  conclude it on a measured value, a record or your judgment and choose proceed, revise, another experiment, defer or reject -> a change delivered outside ErezAgent is recorded by the owner with its release date so the outcome is measured from then.
- Improve a process with a baseline (v4.105.0) -> Operational Dashboard -> **Operations practice** -> open the task -> **Record a measurement** or **Measure from recorded data** for the baseline -> make the change -> record the after value and mark it final -> the page says
  whether it improved, whether the target was met, or that the two are not comparable and why. A constraint is named only when completed waits show one.
- Pricing and SLA credits for a client (v4.104.0) -> Operational Workspaces -> each price or credit write is
  read back with the client venture's own credentials; a read-back that cannot be completed shows
  **Verification pending**, is retried every ten minutes (three reads), then **Verification failed** for you to
  check. A rate limit or cooldown on the policy is measured against the recorded decisions. An SLA credit
  is the policy's rate per unit of breach times the breach, or an amount you type for the case. With two
  owners, the requester cannot approve their own publication, credit or policy.
- Client intake document collection (v4.78.0) -> create a checklist per client matter (ID, signed
  engagement letter, supporting evidence) -> CRM Workspace -> **Document Collection** -> request by
  email or WhatsApp -> the client replies with the file or uploads it through their own portal ->
  AI proposes which requirement it satisfies -> you review and accept. Every send is approval-gated
  like everything else; a received file never counts as accepted until you say so.
- Get an engagement letter or NDA signed (v4.82.0) -> track the matter as a Business Record with a
  file field for the drafted document and a signature field -> attach the draft, then **Request
  signature** -> approve the request -> the client receives a real DocuSign envelope, and the
  record's status updates automatically as they sign or decline. Ask AI to pull the client's name
  and matter details from a signed-and-returned document into the record's other fields -- you
  review and accept each suggested value, nothing is applied automatically.
- Skip the setup entirely (v4.83.0) -> Business Records -> **Browse templates** -> install
  **Client / Matter Intake** or **Contract Review** -- both pre-built with real fields (client
  name, practice area, conflict check, signature) and a real stage workflow, ready to use
  immediately. Need something these don't cover? **Ask AI to build a type** and describe your own
  process -- it drafts a complete type for you to review and approve before it's created.
- Bring on a paralegal or associate for one matter's venture only (v4.84.0) -> that venture's own
  **Staff** panel -> invite by email. They log in and work that matter's records, documents, and
  tasks without seeing any other client's venture, and without needing a full firm-wide account.
- Give that paralegal one place to work (v4.85.0) -> **My Work** lists their open tasks and
  approvals across that matter's venture; opening a matter record shows its documents, tasks,
  appointments, and signature status together on one page instead of hunting across pages. Let
  the client themselves check on their own matter -> open that record type's **Customer Portal** panel and
  the client sees and acts on their own record only (upload a document, e-sign, book a call) at
  a link scoped to just that one matter.
- Review what a client uploaded (v4.86.0-v4.87.0) -> **Document Review** -> open the submission and
  click **View file** to read the original; business-record file fields have a **Download** button.
  Access is limited to your own tenant and the matter's venture, and every download is logged.
- Set up the firm from its own paperwork (v4.88.0) -> **Build My Business** -> upload your intake
  forms, engagement letters, fee schedules and process notes (or describe how a matter runs) ->
  review the proposed model, where each piece is marked as verified from your documents, inferred,
  an assumption or missing -> approve it -> ErezAgent configures the matter record type with its
  stages, the document checklist, reminder rules, a client portal page and the paralegal role. You
  see the impact before anything changes and one approval covers the whole build. Afterwards say
  "clients who are self-employed now need two extra documents" in Executive Office and the change
  is prepared for your review. AI reading of documents is off until you grant consent in Settings
  > Data & Privacy; the default mode masks identifiers such as Israeli ID numbers, IBANs and card numbers before
  anything reaches an AI provider, and a local-only mode keeps it on your own models.
- Require a document only when it applies (v4.88.0) -> in a checklist template, tick **Only when a
  condition holds** on the item (for example, a second ID only for a given client type), and the
  checklist updates itself as the matter changes.

---

## ErezAgent for E-commerce Operators

**Core value**: Revenue tracking, growth campaign monitoring, customer health scoring, and marketing attribution.

### Setup for E-commerce
0. Complete **Company Foundation** -- set constitution (brand values, customer promise as non-negotiables) and active mission (GMV or AOV target)
1. Connect **Stripe** for order and revenue data
2. Connect **Slack** for team alerts
3. Set up a Revenue Goal with GMV target
4. Configure Growth Dept with your marketing channels

### What runs automatically
- **Every 15 minutes**: Revenue sensor flags deals about to close or stalled, and a weighted pipeline below its threshold
- **Daily**: Growth intelligence scores each growth department's health and flags campaigns whose budget is spent or whose ROI is negative

### Key agents
| Agent | Role |
|---|---|
| Growth Agent | SEO, campaign performance, conversion |
| Revenue Intelligence Agent | Revenue signals, deal pipeline |
| Customer Success Agent | LTV, return rate, support ticket patterns |
| Marketing Agent | Ad copy, email campaign drafting |
| Design Agent | Product image briefs, brand consistency |

---

## ErezAgent for Independent Consultants and Fractional Executives

**Core value**: Client management, proposal generation, billing tracking, and strategic positioning -- with an AI team you can actually afford.

### Setup for Consultants
0. Complete **Company Foundation** -- your identity as a consultant (specialization, client promise), values (responsiveness, expertise, confidentiality), and active mission (revenue target or clients under management)
1. Configure Executive Office with your location and priorities
2. Create client ventures in the Ventures module
3. Link your Telegram chat (Settings > Assistant) for reminders and approvals
4. Enable the Growth department for pipeline management

### What runs automatically
- **Morning (06:00 UTC)**: Executive briefing with AI and market news plus your missions, revenue and security status; if the AI providers cannot be reached it is tried twice more, 20 minutes apart. Since v4.107.0 the briefing waits for you in the app, and your own morning message with your day arrives at the time you choose in Settings > Assistant (08:00 in your time zone unless you change it)
- **Daily**: Company Health score across all active engagements
- **Daily (06:30 UTC)**: Value Hunter scan surfaces new opportunities for your review
- **Daily (08:15 UTC)**: Invoices past their due date are marked overdue; **monthly** (1st): reconciliation report for the previous month

### Delivering a client solution
When a client sends their requirements, attach the document in Executive Office and choose **Start
Customer Solution**. Approve the requirements you accept, then ErezAgent sorts each one by what it takes
to deliver:

| Class | Meaning | Where it goes |
|---|---|---|
| **A** | Already supported, or a matter of configuration | Build My Business |
| **B** | A template covers it | Build My Business, starting from the template |
| **C** | A small extension of an existing capability | Blueprint and build |
| **D** | New development, an outside integration or a specialist | Blueprint and build (when it needs an outside person, **Source outside help** on the gap starts a brief you approve first; see the User Guide, Capability Engine) |

Open the mission's **Business Twin** tab and choose **Propose a Business Twin**. The proposal is built from
your approved requirements and opens in Build My Business, where it gets the same preview, impact analysis,
single approval and rollback as any other model. If every approved requirement is A or B, the delivery is
configuration only, so no standalone application is generated and the Blueprint tab points you to the Business
Twin instead. If some requirements are C or D, the blueprint covers only those. Unclassified requirements keep
the standard blueprint path.

When a configuration works for one client, promote it to a **Solution Template** (Build My Business >
Templates): names, contacts, documents, credentials, customers and staff are removed automatically and you
acknowledge the result before publishing. Install it into the next client's venture as a draft that still
goes through preview and approval. Templates stay inside your own tenant, so they are reusable across the
ventures you run for clients there.

Before a client project is accepted or published, open its **Product Assurance > Readiness** tab. It lists
the checks the changed files need (tests of the right kind, a browser scan, a security scan, a release
certification) and shows each as Passed, Failed, Not tested, Evidence stale or Not applicable, with no score.
Acceptance and publish wait for open checks; only you can waive one, with a written reason that holds for the
current code only. Evidence is tied to the code, so a change after a certification makes that evidence stale until it is run again.

### Build engine, model choice and cost of a delivery (v4.111.0)
The **Build engine** of a project (on the mission's Blueprint tab and when you launch a venture) now remembers the
engine you picked when you save it, so a provider added later never replaces it. A choice saved before v4.111.0 keeps
working as before until you save it again. If the engine can no longer be used (removed, switched off or not
allowed by your privacy setting) the best available match is used and the explanation of the choice says so. For
the other steps of a delivery, ErezAgent picks the model by the kind of work (architecture, code, testing and so
on) and prefers a model on verified results only once enough exist, so a client project starts on the standard
models. Ask "why did you use this model?" with the mission open to see the kind of work, the model, the reason and
what it cost, including retries. The cost screens filter by venture, project and mission, so you can see what a
client delivery cost and, on the Effectiveness tab, the cost per verified result by kind of work; savings appear
as estimated, projected and verified, never as a promise.

### The solo operator advantage
As a solo operator, you have zero overhead for your AI team. Agents run in the background and escalate only what needs you. API cost depends on the models you choose and how much work you give the agents; you can set budgets in Settings.

Check your real costs at any time: **Token & ROI** shows every dollar spent and what mission it served.

---

## ErezAgent for Partners Who Offer It Under Their Own Name

**Core value**: Offer ErezAgent to your own customers under your product name, colors and phone app, with licenses that renew online and a clear picture of every installation you run.

### What you need
- A license that includes **white label** (an add-on on Agency, Business and Business Plus; included in the Provider and Enterprise plans). For your own phone app, the **partner phone app** add-on as well.
- To register and manage your customers' installations from the Provider Console, a license with resale rights (the Provider plan).

### Setup for partners
0. Complete **Company Foundation**: your company's identity and the promise you make to your customers. Sales drafts, lead scoring and business pattern analysis describe your company from it.
1. Open **Settings > Branding** as the instance administrator: set the product name, the short name, the e-mail sender name, the accent colors for the light and the dark appearance, the logos and the icon, and choose whether customer pages show the "Powered by" line. The preview shows both appearances, and the readability checks must pass before the colors are saved.
2. Check the result in English, Hebrew and Arabic, in light and dark: the sign-in page, the header, the browser tab, an assistant answer, a password-reset e-mail and a Telegram notice now carry your name. The legal documents keep the vendor's name.
3. **Your phone app.** Your vendor builds the app under your name, icon and package id and sends you `erezagent.apk` and `erezagent.json`. Upload both under **Settings, Mobile App > Partner phone app** and press **Check and upload**. The Phone app page and its QR code then offer your app. Upload the new pair with every release; phones install it over the current app and keep their data. From 5.3.0 on, an app built for an earlier version is not accepted: ask your vendor for the 5.3.0 build after you upgrade; your current app stays offered until you upload it.
4. **Your installers.** Place a `brand.env` file with your product name beside the installer you hand to customers, so the installer and the upgrade scripts show your name in their messages.

### What runs automatically
- **Daily**: each connected installation checks its license with the license server and installs a renewed license by itself. A customer who renews in the customer portal needs no file and no restart.
- **When a customer is offline**: the installation keeps working for up to 30 days on the license it holds, then a calm notice counts down a further 30 days before limited mode, where reading, exports, backups and recovery keep working.

### Good to know
- If your license no longer includes white label, the standard name and look return and your saved brand is kept, so it comes back when the add-on is active again.
- The getting-started videos show the standard product. Record your own if you want videos under your name.
- A site of a customer without internet runs on a license file: the customer makes a request under **Settings > License and installation > Request a license file** and pastes it in the customer portal.

---

## ErezAgent for Technical Co-founders and CTOs

**Core value**: Engineering velocity measurement, security posture management, technical debt prioritization, and architectural decision support.

### Setup for Engineering Leadership
0. Complete **Company Foundation** -- set your engineering org's identity, values (code quality, security posture, reliability), and active mission (shipping cadence or reliability target)
1. Connect **GitHub** for repository intelligence
2. Configure `bandit` and `pip-audit` in CI (already wired in `.github/workflows/ci.yml`)
3. Open Engineering Dept and Security Assurance
4. Configure approval policies for deployment operations

### What runs automatically
- **Every 6 hours**: Repository intelligence sensor scans the repositories of projects with an active Engineering department and alerts when a health score drops by 10 points or more
- **Every 30 minutes**: Security sensor checks open findings and the security score
- **On sprint completion**: Velocity is computed from the completed story points
- **On a critical CVE finding**: It surfaces in the Attention Feed with its title and CVE id within 30 minutes

### Key agents
| Agent | Role |
|---|---|
| Engineering Agent | Velocity, code quality, architecture review |
| Security Agent | CVE scanning, policy enforcement |
| DevOps Agent | Deployment tracking, infrastructure health |
| Resource Manager | AI capability routing optimization |

### Release readiness (v4.101.0)
**Product Assurance > Readiness** shows, per project, whether the right quality risks were tested for the
files that changed and whether the evidence (test runs, scans, browser scan, certification) is for the code
as it is now. A test run counts only when a known test runner started it and it parsed at least one test of
the requested kind; tag a run `reliability` to answer "Run the tests of the failure paths", which a change to
data or an integration requires. Publishing and accepting a project recompute the assessment, and only the
owner can waive an open check, with a written reason. Existing projects are certified once more before their
next publish or acceptance. Ask "why is this project ready?" in chat for the short answer. A work item can
select up to five practices, and Engineering has seven, including Risk-based testing.

### Architecture decision support
Ask the Executive Chat: "What are the tradeoffs between adding pgvector search vs. a dedicated vector DB for our use case?" -- the agent has context about your current tech stack from Business DNA and can give an informed, system-aware recommendation.

### Govern which AI tools your team can use
Every external tool an agent can call -- an MCP server, a third-party API, a CLI utility -- goes
through a governed 8-stage lifecycle (`discovery -> evaluation -> recommendation -> approval ->
acquisition -> validation -> knowledge_capture -> continuous_review`) before it can handle a live
task. A tool only ever runs live work once it reaches `continuous_review` with `is_active =
true`. Register a new one from **Command > Capability Engine > Add Capability**: name, category,
monthly cost, and the environment variable holding its API key -- the key itself is never stored
in the database, only its variable name. You get a running view of what's active, what's
degraded, and what each tool costs per month for chargeback.

### Let underperforming departments propose their own fixes
Navigate to **Decisions & History > Dept Evolution**. A new workspace starts with nine department
protocols (Marketing, Sales, Development, Security, Finance, Customer Success, Operations, Design,
Product), each with its metrics and no targets until you set them. You record a reading with **Record Metric** on the department's card (readings are entered by people), and after 3 consecutive misses against target, counted on readings at least 24 hours apart (the default; Security
ships with 2, and the number is configurable per department -- lower it for urgent ones, e.g.
Security: 1 miss = gap), a capability gap is created automatically
with tool candidates ranked by how quickly they can be deployed. For Development specifically,
this watches `test_coverage_pct`, `ci_success_rate_pct`, and `mean_time_to_merge_hours`. Review and approve a
gap from the **Active Gaps** tab (approving, dismissing and resolving are owner actions; dismissing asks for a reason), then walk the approved tool through the acquisition lifecycle above. Since v4.99.0 a gap also lists every real way to close it under **Ways to close this gap**, ranked by rules, with the reason for the choice and **Compare in Decision Lab** for a close call.
After 90 days, the **ROI tab** reports whether the metric actually improved (>=20% = the
capability worked; 5-19% = still monitoring; <5% = consider a different tool), and feeds a
lesson summary into the Executive Board's institutional memory.

---

## ErezAgent for Investment Tracking

**Core value**: Portfolio intelligence, risk assessment via Board Deliberation, KPI snapshot tracking, and CFO-grade analysis.

### Setup for Investment Tracking

1. Go to **Objective Center** (`/objectives`) -> **Create Objective** tab
2. In the **Outcome** step, describe your investment goal: "I want to grow my crypto portfolio from $5,000 to $12,000 in 12 months"
3. Click **Run Board Deliberation** -- the CFO will assess the probability of your target, flag unrealistic expectations, and produce a risk-adjusted analysis. Since v4.116.1 the page answers at once and shows that the Board is working; the result appears by itself, usually within a minute or two, and you can keep working meanwhile
4. Review the **governance_confidence** score -- if it is below 50, the board considers the goal risky without conditions
5. Accept (or adjust your target based on the analysis) and set metrics

### What the board checks for investment objectives

The CFO executive is configured with `cfo_focus: risk_adjusted_return` for investment objectives. Expect:
- Probability of target assessment (e.g. "400% ROI in 60 days has ~8% success probability")
- Position sizing recommendations
- Stop-loss conditions in falsifiable assumptions
- Correlation risk across positions

### Tracking portfolio health

- Record the current portfolio value weekly as a snapshot: `POST /api/objectives/{id}/snapshot` with `{"metrics": {"portfolio_value_usd": 7200}}` (the screen has no snapshot button); the objective's page lists the latest snapshots
- The Metric History tab shows each metric's progress against its target and the executive decision confidence over time
- Run **AI Review** monthly (objective card or the objective's page) for a new executive assessment based on current metrics

### Investment objective KPIs

Pre-populated defaults for `investment` type:
| KPI | Default target | Direction |
|-----|---------------|-----------|
| Portfolio value (USD) | $50,000 | Maximize |
| ROI (%) | 40% | Maximize |
| Active positions | 5 | Reach |

### If you're operating a business, not just tracking a portfolio
Finance and Security department protocols watch metrics such as `cash_runway_months`,
`mrr_usd` and `open_critical_cves`; record readings with **Record Metric**, and a governed capability gap is raised automatically after the
configured number of consecutive misses. Configure thresholds per
department at **Decisions & History > Dept Evolution**.

---

## ErezAgent for Personal Goals

**Core value**: Structured commitment to personal objectives with the same governance quality as business decisions -- falsifiable assumptions, health tracking, board accountability.

### Why run Board Deliberation on personal goals?

The board applies relevant lenses even for personal objectives:
- **CMO** (reframed as habit coach): Is the acquisition / habit formation plan realistic? Do you have a trigger, routine, and reward defined?
- **CFO** (reframed as budget guardian): Are you allocating appropriate time and money? Is the cost defensible?
- **COO**: Do you have operational capacity alongside your other commitments?
- **CTO**: Does this require tools or systems you don't currently have?

### Personal goal objective types

| Goal | Recommended type |
|------|----------------|
| Fitness / weight / running | `personal_goal` |
| Language learning | `personal_goal` |
| Reading list | `personal_goal` |
| Side project / hobby | `personal_goal` or `research` |
| Business skill development | `knowledge_management` |

### Pre-populated KPIs for `personal_goal`

| KPI | Default | Direction |
|-----|---------|-----------|
| Progress (%) | 100% | Reach |
| Milestones hit | 5 | Maximize |
| Streak (days) | 30 | Maximize |

Record your current progress as a snapshot with `POST /api/objectives/{id}/snapshot` (for example `{"metrics": {"progress_pct": 40, "streak_days": 12}}`); the objective's page lists the latest snapshots, and the Metric History tab shows each metric's progress against its target.
