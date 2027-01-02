# ErezAgent -- User Guide

**Version: v5.3.0**

> Your AI Company Operating System. One person. A full AI workforce. A command center that executes for you.

This guide is the how-to-use-the-product companion to `docs/UI_GUIDE.md`. UI_GUIDE.md is the terse, screen-by-screen reference (what each screen is, when to use it); this guide walks through workflows, setup, and how features connect across screens. Both are organized around the same 13 sidebar groups, in the same order, so what you read here matches what you see in the left navigation.

---

## Table of Contents

**Overview**
- [What Is ErezAgent?](#what-is-erezagent)
- [Installing and Logging In](#installing-and-logging-in)
- [Issuing Commands](#issuing-commands)
- [The Approval Flow](#the-approval-flow)
- [Roles and Access](#roles-and-access)
- [Two-step sign-in and backup codes](#two-step-sign-in-and-backup-codes)
- [Language: English, Hebrew and Arabic](#language-english-hebrew-and-arabic-v41160)

**The 13 Groups**
1. [Getting Started](#1-getting-started)
2. [Executive](#2-executive)
3. [Command](#3-command)
4. [Strategy & Governance](#4-strategy--governance)
5. [Research & Signals](#5-research--signals)
6. [Knowledge & Learning](#6-knowledge--learning)
7. [Decisions & History](#7-decisions--history)
8. [Cost & Finance](#8-cost--finance)
9. [Revenue & CRM](#9-revenue--crm)
10. [Cloud Ops](#10-cloud-ops)
11. [Governance](#11-governance)
12. [Workspace](#12-workspace)
13. [Platform](#13-platform)

**Your own day**
- [Your Personal Assistant](#your-personal-assistant-v41070): reminders, My Day, commitments, Telegram, the phone app, voice, routines, your own mailbox and calendar, and your own finances

**Reference**
- [Reviewing for ErezAgent (outside experts)](#reviewing-for-erezagent-outside-experts)
- [Troubleshooting](#troubleshooting)

---

# Overview

## What Is ErezAgent?

ErezAgent is not a chatbot. It is a structured command center where you direct a full team of specialized AI agents -- each with a defined role, a daily budget, a trust score, and a precise set of capabilities. You operate at the CEO level: you issue goals and commands in plain English, the system classifies your intent, routes to the right agent (or chain of agents), executes, and stops before any sensitive real-world action until you explicitly approve it.

What makes this different from a general AI assistant:

- **Every AI action is governed.** Agents cannot exceed their defined permissions (Agent Policies, Group 4).
- **Every decision is traceable.** Each agent carries a measured trust score computed from real outcomes, not its job title (Decision Intelligence, Group 7).
- **Every cost is visible and capped.** Token spend is tracked per call, per agent, per mission (Token & ROI, Group 8).
- **Nothing writes to the world without your approval.** Sending an email, publishing content, deploying code, spending money -- all of it stops for your sign-off first.
- **Every AI identity is real and disclosed.** ErezAgent itself, your internal agents, and any customer-facing AI representative can carry a persistent name, avatar, and voice -- but identity never grants authority (Persona Management, Group 6).

## Installing and Logging In

The fastest path is the **Web Installer Wizard**:

1. Download the installer for your computer from the release folder `https://downloads.erezagent.com/releases/<version>/`: `ErezAgent-Setup-<version>.exe` (Windows), `-macos-apple-silicon` (Mac with an M-series chip), `-macos-intel` (Intel Mac) or `-linux`. The installer is not signed yet, so Windows or macOS may ask you to confirm the first time you open it (Windows: **More info**, then **Run anyway**; Mac: right-click and choose **Open**). If Windows still refuses to run it, install with `install.ps1` instead (see the Deployment Guide).
2. Run it -- a browser opens with a step-by-step setup wizard that handles Docker verification, your identity and optional domain, API key entry, secret generation, and Docker launch.
3. On completion, open the app at the URL the wizard shows you.

**On Windows** (Windows 10 22H2, Windows 11, Windows Server 2022 or Windows Server 2025) you do not install Docker yourself, and Docker Desktop is not needed. The wizard starts with **Prepare this computer**: it checks the computer, shows its plan and asks once for administrator rights, then turns on WSL 2 and sets up ErezAgent in a Linux environment of its own with Docker inside it. If Windows must restart, sign in again with the same account and the preparation continues by itself. ErezAgent then starts with Windows and, unless you choose otherwise, can be opened from your phone and other computers on your network. A computer that already runs ErezAgent on Docker Desktop keeps working as it is.

If the installer finds a settings file (`.env`) from an earlier installation, it asks whether to keep your settings and review them (the default) or start over with a new file; keeping them is the safe choice. A new installation can also start from a `.env` you already have: on Windows choose it in the **Settings file to start from** field; on Linux and macOS copy it into the install folder first. Every value it sets is kept, and anything it leaves out is filled in. Alternatively, use the shell installer or a manual `docker compose up`. To update later, **Settings > System Updates** tells you when a new version is available and which command to run.

**License Agreement (v5.0.2):** the installer asks you to accept the License Agreement before it installs anything. After an upgrade, or when a new version of the agreement comes out, the system administrator of the installation is asked to accept it once in the app; until then that administrator's changes are paused. Everyone else sees a short notice at the top of the page and keeps working as usual.

**First login:** you'll see a screen with two choices: **Start free trial** (30 days, no credit card) or **I have a license**, which asks you to sign in as the system administrator and then takes an activation code or a license file right there. When the trial ends your data is kept, you can continue to read and export, and full use returns as soon as a license is entered. If you bought a license in the customer portal, the installer can take its one-time activation code (the **Activation code** field of the plan step), or an administrator enters it later under **Settings > License and installation**; the license then arrives online and is kept current by itself. A license file is pasted under Settings > Platform License > Enter License Key instead. Either is checked first and takes effect immediately, with no restart, and the trial screen no longer appears afterwards. The trial lasts 30 days, and a reminder appears in the app from 14 days before it ends. It is also emailed when an email provider is set up (the installer asks; see ADMIN_GUIDE.md section 15), and sent on Telegram when that is connected.

**First-time checklist:**

| Step | What to do |
|---|---|
| 1 | Set your `ANTHROPIC_API_KEY` in `.env` |
| 2 | Leave `MODEL_PROVIDER_OVERRIDE` empty (disables mock mode) |
| 3 | Rebuild: `docker compose up --build` |
| 4 | Connect a first provider in Connectors (Group 13) |
| 5 | Open the **Setup Wizard** (Group 1) and work through the checklist |

Without step 1-3, agent responses come from a mock provider (zero cost, generic answers) -- the visible sign is the AI Provider check on **System Health** (and in the Launch Center), which reads "mock mode" until a real key is set.

**Good to know (v4.91.0):** your Executive Office and chat conversations are private to you, spoken replies from OpenAI start playing about a second and a half in, and project deploys wait for approval.

**What you see once logged in:** a left sidebar that opens in **Core** view (thirteen screens: Command Center, Setup Wizard, Videos, Executive Office, Build My Business, Mission Control, Approvals, Ventures, Metrics, Dashboards, Connectors, Docs and Settings) with an **All screens** toggle for the full list of 13 collapsible groups (click a group header to expand or collapse it; the group containing your current page auto-expands; state persists across reloads); a Venture Switcher above the groups that scopes the Command Center and 3D Brain to one venture; a readiness banner that may appear above the content area listing anything still needed before your company is fully operational, with each item linking straight to the page that resolves it; and a persistent command bar for typing goals and commands to the assistant.

## Issuing Commands

You can talk to ErezAgent from several places -- the global command bar, Executive Office chat, the Agent Chat tab (Conversations, Group 12), or voice -- and since v4.35.0 they all run through the same underlying assistant. A conversation you start in one place resumes wherever you pick it back up, and a background task's result lands back in that same conversation once it finishes.

**What happens when you type a command:**

1. **Intent classification** identifies what you're asking.
2. **Agent routing** sends it to the right agent based on intent and role hierarchy -- or straight to a specific executive if you name one ("CFO, what's our cash position").
3. **Budget check** blocks execution if the agent is over its daily token budget.
4. **Memory retrieval** pulls the most relevant prior context via semantic search.
5. **Model call** runs, using tools/skills as needed.
6. **Token tracking and audit logging** happen automatically on every call.
7. **Action creation** -- if the agent proposes a real action, it appears in Action Center.
8. **Approval gate** -- if the action is gated (marked as requiring approval, required by a policy, or above the cost threshold), it waits for your decision.

A command that genuinely contains two separate requests ("post on LinkedIn and also run a security scan") is split and both are handled, up to 3 requests per message. If the system isn't confident what you meant, it asks a clarifying question -- offering its best guess -- rather than silently running with an assumption.

**Finding an opportunity when you don't have an idea yet:** you don't need a business idea to start. Say something like *"find me something that can make $5K/month"* and ErezAgent's market intelligence researches real candidate opportunities using live web/neural search, grades the evidence behind each one, and replies with a short, ranked shortlist -- never more than 3-5 candidates, and never one with no real evidence behind it. Reply "go with #2" to move a specific candidate forward; this always requests a real Executive Board review before anything is committed, and you can ask for a cheap validation experiment before betting real budget on it.

**Commands that will trigger an approval:** anything that would send a message, publish content, commit or deploy code, spend money, delete something, or change system configuration.

## The Approval Flow

**Nothing sensitive executes without your explicit approval.** This is the central governance mechanism in ErezAgent.

| Risk | Examples | Default expiry |
|---|---|---|
| **Low** | Analysis, drafting, research | Auto-approved |
| **Medium** | New content creation, internal record changes | 48 hours |
| **High** | Send messages, publish content, external API calls | 24 hours |
| **Critical** | Financial transactions, deployments, deletions | 12 hours |

Every pending approval (whether shown on Approvals, Action Center, Command Center, or inline in chat) shows a risk badge, the requesting agent, a plain-English summary, time remaining, and an expandable full preview with a rollback plan where one exists. Execution-class approvals (a git push, a docker deploy, a shell command) also show an environment tier, a risk gauge, a real git diff, docker context, relevant open security findings, and a rollback command.

Approve or reject from the Approvals page (Group 3), inline from Action Center, Command Center's Live Operations panel, Agent Chat, or your connected Telegram bot (instant push with inline Approve/Reject buttons). Rejecting asks for a reason -- pick a quick reason or type your own. On approval the action executes and moves to History; on rejection it's cancelled and the requesting agent is notified; on expiry the Approve button disables but you can still reject.

**Multi-step approval chains** (e.g. "CMO reviews, then CEO approves") are genuinely enforced: a later step can't be approved before the one before it, and rejecting one step cancels the rest of the chain. Only the currently-actionable step is shown to you.

Two governance gates sit in front of the approval system itself and block execution outright: an unresolved **critical CVE** blocks commit/deploy actions, and a detected **secret leak** blocks publish/push actions, regardless of who approved what.

A rejected or expired approval stays rejected/expired -- it can't be resurrected and executed through a different path. Batch-approving several actions at once from a dashboard is owner-only.

**What you read before you decide (v4.99.0):** an outbound message, a connector write or a document request is shown in full from the start, with its SHA-256 on its own line, and the sender checks that hash again just before sending. Cards are labeled **OWNER ONLY** or **WEB APP ONLY** where that applies: money and contract approvals (invoice void and credit note, billing method change, value-share activation, refunds, spend approvals) and every outside-work approval can be decided only by the owner in the web app, never from Telegram, chat or voice. A **payment** approval asks you to retype the amount, and Approve stays off until it matches. A multi-step chain runs its action after the last step, and an auto-approve rule never decides a chain step, an owner-only approval or an approval pinned to one object.

**Approved, not applied (v4.99.0):** if an approval was granted but the action could not be applied, the card appears under **Approved, not applied** with the reason, the number of attempts and, for the owner, a **Retry**. An Attention item tells you it is waiting.

**Cards in plain words (v4.116.1):** an approval card names what will happen, for example *Book the meeting "Kitchen quote" with Dana Levi*, and lists the facts you decide on, one per line: the person by name, the time in your own time zone, numbers without a needless ".0". The card reads the same way in English, Hebrew and Arabic on the web, on the phone, in Telegram and in e-mail. When a reply in chat ends at an approval, it carries a button that opens that approval. A step that was approved but could not be carried out is shown as not done, and the conversation where you asked tells you why in plain words.

**Edit an e-mail before you approve it (v4.120.0):** a waiting outreach e-mail, support reply, reply from your own mailbox, meeting recap or e-mail you asked for has **Edit e-mail** on its card in the web app (**Edit** on the phone). Change the subject and the text, press **Save changes**, read the result and then approve. The recipient and the sender are shown but cannot change; an outreach e-mail's unsubscribe line stays under the text as it is. Every change is kept: the card lists the changes with the earlier and the new text, who made each one, when and from which app. A change gives the approval a new check code, so a Telegram card made before it can no longer approve it, and the card always sends the check code of what you saw: if someone else changed the e-mail while you were looking, Approve says the request changed and shows the new text, and a text you were typing is kept so you can compare it and start again from the new draft. A support reply is checked again by the same rules after your change, so a reply that now mentions a refund or an amount waits as a held reply. Chat, voice and Telegram do not edit: before you approve an edited e-mail there, chat shows the current subject and text and voice reads them to you (a very long text is not read aloud: open it in the app), and a batch approval leaves edited e-mails out and says so. An e-mail from your own mailbox can be edited only by you.

**Who sees an approval, and expert reviews (v4.100.0):** operators and observers see an owner-only or web-only approval only when it is addressed to them. Chat, voice and the mobile app name a web-only approval by its short title and point you to the web app; the mobile app shows no details of it and offers no Approve or Reject. A review decision has its own card: it shows the package ErezAgent prepared, the pinned SHA-256 and a form with the four decisions (Approve, Approve with conditions, Changes required, Reject), and the plain Approve and Reject buttons are not offered for it. Sharing a review with an outside reviewer is a separate owner-only approval that lists the reviewer, the access window and every document that will be visible. Both are decided only in the web app, never from chat, voice, Telegram or the mobile app.

**Approval Rules (owner only):** an owner can let routine actions that already need approval go ahead automatically. Open **Approval Rules** (Strategy & Governance, or the link on Approvals), create a rule with a risk limit (Low, Medium or High) and, if you want, an action type and an agent, and switch it on or off at any time. Critical-risk actions always wait for you, and every change is recorded in the Audit Log. Ask Executive Office "what do I auto-approve?" to hear which rules are on.

## Roles and Access

| Role | Can do |
|---|---|
| **owner** | Full access -- every screen, Settings, user management, approve/reject anything |
| **operator** | Create and edit day-to-day work -- tasks, notes, drafts, conversations, customers, sales leads, growth campaigns -- and view all screens. Cannot approve actions (except a step assigned to a business approver role they hold), execute agents, change Settings, manage users, or use the owner-only controls listed below |
| **observer** | Read-only across all screens (enforced everywhere since v4.86.0) -- cannot create, edit, execute agents, or approve actions; chat, voice, and previews still work |

**Owner-only controls (v4.87.0):** deleting or cancelling missions, projects, contracts, revenue deals, sales companies, finance subscriptions, budgets, resources, strategy plans, autonomous rules, workflows, agent policies, pentest targets, and custom domains; revoking license API keys; resetting a business-policy circuit breaker; deactivating or disabling connectors; deleting voice profiles; and rotating keys or secrets. An owner-only control is shown **disabled** to an operator or observer with an "Owner role required" tooltip, and if an action is refused it is rolled back and the screen tells you why. Operators keep the everyday controls, including customers, leads, campaigns, departments (soft delete), and cancelling a goal or AI plan.

**Billing (v4.89.0):** billing changes -- the billing method, gateway credentials, statements, invoices, payments, webhooks and tokens -- need an owner signed in with a real account. Operators can read billing data; observers and venture staff cannot see billing. The static API key cannot make billing changes.

**Also owner-only (v4.88.0):** everything that changes your business model in Build My Business (uploading material, approving or applying a change, rolling back, publishing templates), turning AI analysis of your documents on or off, defining venture staff roles, changing an agent's status, budget, model or enabled setting for your organization, restoring an earlier workflow version, and changing whether a workflow requires approval. Operators and observers can read these screens.

**Also owner-only (v4.99.0):** changing a capability gap's status (resolve, dismiss) and approving a gap, marking a gap as needing an outside person, approving, dismissing or resolving a department gap and editing a department protocol, retrying an approval that could not be applied, seeding the execution registry and verifying an execution outcome, resending a connector write whose outcome is unknown, the External sourcing settings, creating or changing business policies, and everything in the outside-work flow that approves, accepts or closes: attachments, delivery uploads, accepting work, requesting a revision and closing. Operators create drafts, record the facts they know and request approvals.

**Also owner-only (v4.100.0):** registering experts, inviting or revoking a reviewer login, approving a review policy, sharing a review with an outside reviewer, recording a decision on an expert's behalf, waiving a review or a required practice step, cloning a voice and activating the workspace voice, skipping a blocked engineering check, and running the Product Assurance scans. Also owner-only since then: waiving an open quality check on a project (v4.101.0), setting the tax rate, adding or editing a Finance budget and accepting an AI-suggested category (v4.102.0), setting the Sales and Customer Success thresholds and deleting a customer or lead (v4.103.0), stating a product outcome target and the minimum number of reporters (v4.104.0), and setting the target of a baseline measurement or recording a delivery made outside the platform (v4.105.0). Operators can write a practice pack or ask for an AI-generated draft, draft a review policy, and request, refresh or cancel a review; an operator who is also a registered expert can decide the reviews assigned to them in the web app. Observers can read review status and practice figures.

Manage users from **Users** (Group 13, owner role only): add a user with username/email/role/initial password, deactivate without deleting their history, or reset a password. Two-step sign-in is available for every account: Settings > Two-step sign-in > **Turn on**, scan the QR code with an authenticator app and confirm with the 6-digit code. You then see ten backup codes once; keep them safe, each signs you in once if you lose your phone (**Use a backup code instead** on the code screen). Once it is on, signing in needs your password and a live code, and a phone signed in this way stays signed in for up to 90 days. An owner can ask it of venture staff, of operators and observers, of owners or of everyone (Settings > Two-step sign-in > **Who must use two-step sign-in**); people it covers are asked to set it up at their next sign-in.

Passwords need at least 12 characters and can't be purely numeric or one of the most common weak
passwords. As an owner, changing another user's role or resetting their password now asks you to
re-confirm your own current password first. Logging out, or changing a password (yours or another
user's), immediately ends every other session signed in under that account -- not just the one you
acted from. A "Forgot password?" reset link works once; requesting a new one retires any earlier
link you hadn't used yet.

---

## Two-step sign-in and backup codes

Two-step sign-in adds a 6-digit code from an authenticator app (Google Authenticator, Microsoft Authenticator, Authy, 1Password, Bitwarden or any standard app) to your password. It protects your account if your password is ever known to someone else, and it lets the phone app keep you signed in for up to 90 days.

**Set it up in the web app.** Open **Settings, Two-step sign-in** and choose **Turn on**. Scan the QR code with your authenticator app, then enter the 6-digit code it shows and your password. Venture staff find the same page under **Two-step sign-in** in their menu.

**Set it up on the phone.** In the phone app open **Settings, Security** and choose **Set up two-step sign-in**. The phone opens your authenticator app (or shows a key to type into it), you enter the 6-digit code and your password, and the phone stays signed in.

**Your backup codes.** Right after setup you see ten backup codes, once. Download them or write them down and keep them somewhere safe, away from your phone. Each code signs you in once if you lose your phone: on the code screen choose **Use a backup code instead**. You get a notice whenever a backup code is used, with the number left. To make a new set, choose **Create new backup codes** (on the phone: **Make new backup codes**) and confirm with your password and a code from the app; the old set stops working.

**What changes when you turn it on or off.** Turning two-step sign-in on or off signs your account out on every other device; the browser or phone you used stays signed in. To turn it off, choose **Turn off** and confirm with your password and a current code; your backup codes are deleted too.

**When your workspace asks for it.** An owner can ask venture staff, operators and observers, owners or everyone to use two-step sign-in. If it applies to you and you have not set it up, you are asked to set it up the next time you sign in, on the web or on the phone, before you can continue. While your workspace asks for it, you cannot turn it off.

**Lost your phone and your backup codes?** Ask an owner or your administrator: they can help you sign in again and set it up anew.

## Language: English, Hebrew and Arabic (v4.116.0)

Every page of the web application is available in English, Hebrew (since v4.109.0) and Arabic (since v4.116.0). In Hebrew and Arabic the page is laid out right to left.

**Choose your language.** Open **Settings > Appearance**. Under **Interface language** choose **Automatic**, **English**, **עברית** or **العربية**. **Automatic** follows your business language and then your browser. You can also switch without opening Settings, with the small language menu in the footer of the side menu: it shows the current language (**EN**, **HE** or **AR**) and offers all three (provider staff and outside reviewers find it in the page header). The choice is applied at once, saved with your account and follows you to every device you sign in on; nobody else can see or change it. Before you sign in, a page uses the language you last used on this device, then your browser's language.

**What changes.** Menus, buttons, forms, tables, dialogs, notices and the title in the browser tab. In Hebrew and Arabic the whole layout is mirrored: the menu is on the right and the side panel is on the left, arrows, steps and sliding panels point and move the other way, notifications appear at the bottom left, and the arrow keys move along tabs in the direction you read. Dates, numbers and money follow the language too: in Hebrew a date reads 19.11.2026 and a number 1,234.50, with Latin digits; in Arabic a date reads day, month and year (19/11/2026) with the same Western digits 0-9, and counts use the correct Arabic word forms; in English they look as before. The date and time fields you type into are your browser's own and follow your browser's language.

**What stays as it is.**
- Charts, code, identifiers, web addresses and amounts keep their usual left-to-right order inside a Hebrew or Arabic page. What you approve is never translated or reformatted: the text of an approval and its fingerprint appear exactly as the system produced them, in any language.
- Names and descriptions you wrote yourself, and anything you changed, are shown exactly as you typed them. The built-in agents, skills, connectors, add-ons and templates are shown in your language, with product names such as Gmail or Stripe and plan names in Latin letters. Text that an AI model wrote (a briefing, a draft, an assessment) keeps the language it was written in.
- Long reference texts stay in English: the practice libraries with their cited sources, the guides on the Docs page and the legal documents.
- Customer pages (support, booking, documents and records) and the staff invitation page keep their own language choice and look; they use the same Arabic terms as the application.

**On the phone.** The phone app has its own language: open **Settings > Languages > Phone app language** and choose **Same as the phone**, **English**, **עברית** or **العربية**. It does not change the web app. When the screen direction changes, the app restarts once.

**The interface language is separate from the language the assistant answers in.** **Settings > Assistant** keeps **Language the assistant answers in** and **Language you speak**, and each says so. Choosing Hebrew or Arabic for the interface does not change what the assistant answers in or what the microphone listens for, and the same request gives the same result in either language. Documents, e-mails and customer pages follow your business or venture language. The assistant answers in Arabic when you choose it there (or, on automatic, when you write in Arabic), and its notices, reminders, approval cards and e-mails are available in Arabic too.

**Speaking Arabic.** Under **Language you speak** you can choose Arabic where your voice provider supports it: with OpenAI the assistant listens to and speaks Arabic, with ElevenLabs it speaks Arabic, and the local Voicebox understands spoken Arabic but does not speak it. When Arabic speech is not available with your provider, Settings says so, and a spoken answer or notice in Arabic is given as text.

**Mixed languages.** In chat, voice and approvals each message, and each line of a reply, reads in its own direction, so an English name inside a Hebrew or Arabic sentence stays readable. An empty text box takes the direction of the page and switches to the direction of what you type.

**Hebrew in chat and voice.** Write or say your requests in Hebrew as you would in English. The assistant already understood reminders, tasks, routines, today, open loops, decisions, meeting preparation, recall of earlier conversations and the recovery status in Hebrew, and now also recognizes these at once: "לבנות אפליקציית Android עבור הלקוח דנה" (build an app for a customer; say "customer" or "client", לקוח, or write the customer's name in Latin letters), "מה צריך אותי עכשיו" (what needs me now) and "הראה לי את הלקוח אקמה" (show me the customer). Any other request goes to the assistant, which decides what you mean.

# 1. Getting Started

## Setup Wizard (v4.46.0)

**Route:** `/onboarding`

A step-by-step path from a new install to your first measured result, read from your account's real data. It shows the same seven steps as the **Start here** panel on Command Center and Executive Office:

1. **Set up your company foundation** -- your company's identity and current priority.
2. **State your first goal** -- say what you want to achieve; a short interview turns it into a brief (see Goal Brief in Group 2).
3. **Connect a tool** -- link a connector so agents can take real actions.
4. **Ask the Executive Board** -- send your goal for a Board review.
5. **Approve your first action** -- review a pending approval.
6. **Protect your business** -- create a recovery key and keep a verified copy outside this computer.
7. **Record your first measured result** -- a real, measurable outcome.

A **Next** card at the top names the one step that matters now, with a **Go** button. A progress bar counts the finished steps ("n of 7"), and each step has an **Open** (or **Review**, once done) button that jumps to the screen that completes it. A step that one of the videos explains also has a **Watch how** button that opens that video. An **Optional** section links to Persona Management (identity), Agent Network (agents) and Build My Business. The wizard is a **Core** screen in the Getting Started group.

Use it right after your first login, or any time you want a guided path instead of hunting for remaining setup steps individually.

## Videos (v4.118.0)

**Route:** `/videos`

Four short videos that show how to get started: **What ErezAgent is**, **First setup**, **Start your business** and **Chat and voice**. Press play to watch one; nothing is downloaded before you do, and the videos come with the application, so they play without reaching any other site. The videos are in English with English captions in the picture. When the interface is in Hebrew or Arabic, a note under each title says that the video is in English. The **Watch how** buttons in the Setup Wizard open the matching video. You can also say or type "open videos" in the Executive Office. On the phone, the same videos are under **More**, **Videos**; the phone plays them from your own installation.

---

# 2. Executive

The executive group is the high-level view of your AI company -- where you review performance, ask the board for advice, and see the overall state of the organization. Open it from the **Executive** group at the top of the sidebar.

## Executive Office

**Route:** `/executive`

Your daily command post -- start here every morning. Two things live on this page: a **Morning Briefing** generated automatically each day, and a full conversational interface to the board.

### The Morning Briefing

The briefing leads with your organization's real state, not markets and news: missions that have stalled or gone overdue, decisions waiting on your approval, and -- from your second briefing onward -- what changed since the last one. These render as clickable cards, not just narrative sentences; click one to jump straight to the mission or approval.

Above the narrative, a **Chief of Staff digest strip** shows five tiles: **Needs You Now** (your most urgent items, including any board-tracked assumption that's just been disproven), **Prepared For You** (things already finished without being asked), **Handled For You** (overnight activity), **Waiting For** (things you owe someone, or they owe you), and **Watch** (what's trending toward a problem, including assumptions currently being tested). Click any tile to jump to the corresponding Focus Mode, Decision Queue, or Personal Tasks view.

Below the digest: Today at a Glance (key daily metrics), AI Recommendations (top prioritized actions), Overnight Activity, and Intelligence Sources (AI/tech news, crypto movers, GitHub trending, weather, markets) when the relevant API keys are configured. Click **Regenerate** to force a fresh briefing at any time.

**Today, Share a brief and Routines (v4.107.0):** the Morning Briefing tab also carries three panels of your personal assistant. **Today** lists your reminders, tasks and commitments for the day and, apart from them, the business's appointments and customer commitments. **Share a brief** prepares a version of your day or week for someone else, with private items left out, and sends it only after your approval. **Routines** lists the work that runs on a schedule, where an owner switches a routine on, pauses it, runs it now and sees its recent runs. The chapter Your Personal Assistant explains each one.

A venture launched in the last week, or one whose required setup is not finished, is named in the briefing with how far its setup is (for example "2 of 6 required steps done") and the single next step. The same item appears as a "Finish setting up ..." card that opens the Ventures page, and you can ask the Executive Office, by chat or voice, "what is left to set up for my venture?". If the AI providers cannot be reached at 06:00 UTC, the briefing is tried twice more, 20 minutes apart; if it still could not be written you receive a message saying so after the last attempt, and you can open Executive Office and press **Regenerate**.

**When automatic AI work is paused (v4.117.0):** the owner can pause the AI work that runs on a schedule (Settings, **Automatic AI work**). While it is paused, no briefing is written on a schedule, and the Morning Briefing tab says so instead of showing an empty page. Press **Write today's briefing** to have one written now; that is work you start, so it is not paused. Everything else you start yourself, such as chat, voice, Telegram, missions and skills, works as usual.

### Talking to the board

Type a goal or question in the input box to trigger a full board deliberation -- the CEO, CFO, CMO, COO, CTO, and other executives debate the question (see Objective Center, Group 4, for the full deliberation model) and return a structured recommendation. Since v4.44.0, a reply shows the real agent's configured Persona (avatar and name) instead of a generic bot icon, and a small "consulted: X" note whenever a real delegation happened this turn. Text renders right-to-left automatically when the responding Persona's configured language is Hebrew, Arabic, Persian, or Urdu.

When a chat creates a mission, that conversation stays linked to it -- open the mission in Mission Control and click **Continue Conversation** to jump straight back with full history.

**A new conversation and longer answers (v4.118.0):** the page reopens your newest conversation; the **New conversation** button above the chat starts an empty one. Nothing is deleted, and the earlier conversation stays in your history. While an answer takes longer, the chat says "Still working on it. Some answers take a little longer." A reply taller than the conversation area is shown from its first line. When an agent has used its daily token budget, the reply says so in a sentence instead of a general error, and the events in the right panel read as sentences in your language. Asking to plan, draft or compare something ("plan a spring campaign") is answered as a plan and does not turn into a request to launch your goal. When a step needs a business and none is chosen, the answer asks you to choose the business at the top of the page. A dashboard made from the chat appears as a **Dashboard Created** card. Built-in agents and skills are named in your language. An answer a model wrote from what it looked up ends with "written by a model from what it looked up; check the details".

**Asking for a way to make money (v4.118.0):** when you ask ErezAgent to find something that could earn a certain amount ("find me something that can make $5,000 a month"), the answer lists each idea with what its source says, a link to the source, how strong the evidence is ("one source points to this" for a single web page) and whether anyone is shown paying for it. It does not add prices or promises the research did not find, and the amount you named stays your target, not an estimate for each idea. Reply with an idea's number to send it to the Executive Board for review.

**Attaching a document to a message:** an attached document shows under your message as a small chip with its name and size; the conversation keeps only that chip, not the text. Before the AI sees the document, identifiers in it (Israeli ID numbers, IBANs, card numbers, phone numbers, email addresses, secrets) are masked. What you type yourself is never changed. In **Local models only** mode (Settings > Data & Privacy) attachments are refused with a message, because chat can reach cloud-based skills. The same applies in the command bar and Agent Chat.

**Start Customer Solution:** attach a customer's own requirements document (PDF, Word, Excel, PowerPoint, Markdown, or plain text) with the paperclip button, and a **Start Customer Solution** action appears -- this creates a governed solution-delivery mission and extracts structured requirements (see Mission Control, Group 3, for the full requirements-to-blueprint flow).

**Set as Company Mission** (v4.63.0): attach your own strategy document the same way, and a **Set as Company Mission** action appears alongside Start Customer Solution -- this extracts a headline, primary metric, target, deadline, key results, and constraints, and creates a *draft* Company Mission in Company Foundation (Group 4). It never activates automatically -- review and activate it there once you've checked it over, same two-step pattern as everything else in Company Foundation. Owner role only.

**Set as Venture Foundation** (v4.64.0): when a venture is currently in focus (scoped via "Drill In" from its Ventures card), a third action appears next to the two above -- extracts that same kind of structured identity, but scoped to this one venture instead of your general company, creating a *draft* Venture Foundation for it. Review and activate it from that venture's card in Ventures. Owner role only.

**Executive Conversation Mode** gives you a hands-free, continuous back-and-forth: talk, the system transcribes and responds, speaks the reply aloud, and starts listening again automatically. The Neural Core visualization reflects what's actually happening (listening, thinking, delegating, waiting on your approval); if the board needs your approval mid-conversation, the approval card appears right there. Turn on **barge-in** in Settings > Voice Interaction to interrupt the assistant by speaking over it (off by default), and adjust the silence threshold for turn-taking. The original press-and-release mic button still works for single commands: click it to start and click again to send, or hold it and release. While a recording is being turned into text there is a **Cancel** button, and a recording that takes longer than 30 seconds is given up with a message. If voice is not set up, the message says "Voice is not set up yet. Choose a provider under Settings > Voice Interaction."; that section lists which providers this installation can use and has a **Test voice** button. Voice replies never read out ids, hashes or e-mail text, and "what needs my attention today?" always answers from the live counts. Speech-to-text now auto-detects the language you're speaking instead of assuming English. Turn on **Proactive Notifications** in the same Settings section to have an active voice session speak an urgent alert to you unprompted (off by default). If a command results in "here's the relevant page," a voice-originated turn now takes you there automatically -- a typed command still shows a button to click.

**Changes you ask for by voice wait for your "yes".** When you ask for a change by voice (the voice window, the voice button in chat, a Telegram voice or video message, or hold-to-talk in the phone app), the assistant first says what it heard and what it will do, for example: *I heard: "remind me tomorrow at 9 to call Dana". I will set a reminder. Say yes to confirm.* Say yes (or "כן"), or press **Yes**, within ten minutes and it goes ahead; say anything else, or press **No**, and nothing changes. Typed requests, questions and summaries are not slowed down, and anything that reaches other people still waits for your approval afterwards.

**Voice conversation (v4.118.0):** when a reply is not spoken (voice output is off in Settings, or there is nothing to say aloud), the conversation listens again instead of staying on "Processing". A quick "yes" right after a reply is heard. Words you say while the assistant is still turning your last words into text or preparing its answer are not lost silently: it says "I could not hear you while I was preparing the answer. Please say it again.", and such words are never taken as a yes to a question it had not yet asked. A spoken request that opens another page, such as a new dashboard, says its answer before the page changes. A spoken question about your business figures keeps you on the answer in Executive Office, where you see the figures and where they came from. In Voice Mode a message such as a microphone problem is shown under the **LISTENING** label. The command bar shows and stops only a recording it started itself, so it never interrupts a voice conversation.

### Decision Queue and Personal Tasks

The **Decision Queue** tab shows the same real pending approvals as Command Center and the Approvals page, with working Approve/Reject buttons that call the real backend.

The **Personal Tasks** tab is your own persistent to-do list -- separate from agent missions and business actions. Each task has a title, category (personal/business/family/health), priority, optional due date, and notes; all changes persist to the database. A **Waiting For** section tracks commitments you owe or are owed ("I owe Dana the contract by Friday"), and overdue ones surface automatically in your Attention Feed. Since v4.45.0, a second sub-list -- **Blocked across the workforce** -- sits below your own private Waiting For list (never merged into it, since it's tenant-wide rather than personal): it surfaces overdue human-owned work and the AI work genuinely stalled behind it anywhere in your organization. Humans and AI agents can now own the same kind of work item interchangeably, be marked as waiting on each other, and an AI agent that hits a blocker only a person can resolve can hand that work to them directly -- a real task plus one targeted notification, never a broadcast -- and pick it back up automatically once they finish. Reassigning ownership between a human and an AI agent always goes through the same approval flow as any other change; AI never silently reassigns human work. Ask in plain language: "what's waiting on me," "what's blocked by \<person\>," or "who's overloaded."

**Reminders, repeating tasks and the decision journal (v4.107.0):** **Add Task** now has a **Reminder time** and a **Repeat** choice, a task with a reminder has **1h** and **Tomorrow** snooze buttons, a Waiting For row whose other side is a person outside ErezAgent has a **Message** button (a draft that is sent only after you approve it), and a **Decision journal** panel keeps your own decisions, what you expected and what happened. You can also do all of this in words, in English, Hebrew or Arabic: "remind me tomorrow at 9 to call Dana", "Dana owes me the contract by Thursday", "I decided to ... because ...". A personal task that has no owner (from an older version) can be read but not changed. See the chapter Your Personal Assistant.

**Follow-ups and shared briefs from your own mailbox (v4.107.0):** when you have connected your own mailbox with permission to send (Connectors, Only me), a follow-up on a commitment, a shared brief and a meeting recap are sent from it after your approval, and the approval shows the address it goes from and says it is your own mailbox. Without your own mailbox they go from your business mailbox as before, and the approval says so; if your own mailbox needs to be connected again, it says that too. A commitment that came from your own mailbox, calendar or documents is never sent from the business address.

**Waiting For links (v4.99.0):** a commitment can be tied to a venture and a project, and to a team member or an AI agent (anyone who can edit Waiting For picks a team member from the team list, or an agent, or types a name). The entry of an outside order has **Open the engagement**. An overdue entry is raised in the Attention Feed on days 1 to 3 and then weekly, with a higher urgency from day 7.

**Personal Goals** live here too -- your own goals, separate from the business Goal Planner (Group 12): add one, set a category and target date, and track it through active/achieved/paused/abandoned. If you share an account with other users, your Personal Goals, Personal Tasks, and Waiting-For commitments are private to you, enforced by the database.

### Business Pulse (v4.60.0)

Below the Chief of Staff digest strip, **Business Pulse** continuously answers "what changed, why does it matter, does anything need to happen" -- built entirely from your existing Attention Feed signals, not a second monitoring system. Use the venture selector to see the company-wide picture or focus on one venture. Every item is sorted into one of 7 levels, from purely informational up through Critical, and shown across three tiles you can expand: **Needs You** (a decision, an approval, or something serious enough for the board), **Already Handled** (dispatched automatically because it was safe to), and **Watch** (worth knowing, nothing to do yet). An item's own card shows what changed, why it matters, which venture and mission it belongs to, and -- when relevant -- exactly what ErezAgent already did or what it's waiting on you to decide. When the real cause of a stalled mission is known (v4.66.0) -- for example, an email action that failed because a connector is disconnected -- the item states it plainly and shows a **Fix** button that takes you straight there, instead of several separate, unexplained alerts for the same problem. Dismissing an item here dismisses the same underlying Attention Feed signal (and every related signal, if several were combined into one item).

Click a venture's Business Pulse to see its **Health** snapshot -- a daily score across revenue, missions, and customers, refreshed once a day. It's an honest subset of the full Company Health score (Group 2): a handful of domains (workforce, security, memory, connectors, assets) don't yet have real per-venture data to score, and the snapshot says so rather than guessing.

### Start here (v4.67.0, one panel since v4.89.0)

A slim **Start here** panel at the top of Executive Office and Command Center shows the single next
step that matters most on your way to a first real business outcome -- activate your Company
Foundation, state your first goal, connect a capability, send your goal to the Executive Board, or
review a pending approval, each with a button that takes you straight there. It shows your progress
through the same steps as the Setup Wizard. It disappears on its own
once a real, measurable outcome is recorded -- it never claims you've reached value from setup
steps alone. There's nothing to configure or dismiss; it reflects your real account state.
When the Company Foundation is not active yet, the step says what is missing: "Activate your Company Foundation:
create its Constitution" or "...: choose a company priority". Since v4.118.0 the goal step counts as done once a goal has
left the interview, also when the Board's launch was declined, and the **Shape a goal first** link is offered only
before a goal is stated. The Readiness Check's own test run does not count as your first action.

### Talking to Executive Office (v4.68.0)

You can now say things like "run a readiness check", "why is Venture X blocked", or
"summarize this mission" directly in Executive Office chat (or the command bar, or by voice)
and get a real, immediate answer built from your actual data -- not a guess. When the answer
comes with a next step, a clickable button appears with it. "Switch to Venture X", "approve
the deployment", "launch a venture", and "build a mobile app" all work the same way they
already did on the command bar.

While you're viewing a project (Projects) or a customer (Customer Intelligence), "summarize
this project" or "summarize this customer" resolves to whichever one you have open -- no need
to name it. A project summary covers real status, health, requirement completion, and
deployment state; a customer summary covers real health score, churn risk, and open support
cases. If nothing's open, Executive Office asks which one you mean.

**Outside work and gaps (v4.99.0):** ask "what outside work do we have" or "how can we close this gap" and get an answer from your real engagements and gap assessments (counts and titles when spoken); every role can ask. An owner or operator can say "draft a brief for this gap" and, after a confirmation, a draft engagement and brief are created. Nothing can be approved, sent, awarded, paid for or accepted by chat or voice.

**Practice and expert reviews (v4.100.0):** ask "what method are we using for this mission", "how well does our practice work" or "what expert reviews are open" (also in Hebrew and Arabic; every role can ask). The first answer names the chosen practices, how many required steps are done, open and waived, the open step titles, the review mode and the active pack; the second gives first-pass acceptance per department and venture with its sample size, or "not enough data yet (n of 5 verified results)" and never a rate below five; the third counts reviews by status, with up to five titles for an owner or operator (an observer gets the counts only). A spoken answer is at most three sentences and never reads out a review comment, a waiver reason, an expert's name or contact detail. "Approve the review", "reject the review", "share the review" and "waive the step" are refused with a message that reviews are decided and steps waived only in the web app. This holds in chat, by voice and in the mobile app; Telegram answers the same three questions read-only and has no way to decide a review. Ask "why is this project ready?" (v4.101.0, also in Hebrew and Arabic) for the short version of a project's quality assessment: its status, the counts and the titles of the open checks; nothing is computed or changed from chat. Ask "which budgets are over?" or "are we over budget this month?" (v4.102.0, also in Hebrew and Arabic; every role can ask, Telegram answers it too) for the budgets that are over, the spend no budget covers and the number of recorded rows behind each figure, and "which contracts need attention?" for the contracts that end within 30 days, have overdue obligations, have no stated jurisdiction or carry a counsel flag, with the number of counsel reviews waiting. Both answer from stored data with names and counts only, and nothing is changed or sent from chat. Ask "is this deal ready?" or "is the Acme deal ready for discovery?" and "is this customer ready?" or "how ready is Acme?" (v4.103.0, also in Hebrew and Arabic; every role can ask) for what the sales or customer-success practice still lacks for the deal or customer named in your message or open on screen: the practices that apply and, for each element, whether it is evidenced, present but not evidence, or missing. If two names match, or none, it asks which one. A spoken answer is at most three sentences and never reads out what a customer said; nothing is recorded, decided or sent from chat.

**Product status (v4.104.0):** ask "where do the product opportunities stand" (also in Hebrew and Arabic; every role can ask). The answer gives the number of opportunities in each stage, the ones waiting for a Board decision, the ones the evidence check holds back and why, released ones that have no outcome target, and outcomes that cannot be measured yet. It uses titles and counts only, narrows to the venture on screen, and records, decides and sends nothing.

**Operations practice (v4.105.0):** ask "where does the Operations practice work stand" (also in Hebrew and Arabic; every role can ask). The answer gives the number of open improvement tasks by method, how many still have no baseline, how many baselines wait for an after value, how many suspected causes wait for a result, and whether a constraint is demonstrated ("No constraint demonstrated" unless completed waits show one). It uses counts only, narrows to the venture on screen, and records, decides and sends nothing. The product status answer now also gives the validations awaiting a result and the delivery decisions open.

A new **Explain** button on Business Pulse items and the Getting to First Value indicator asks
Executive Office the same question with one click, instead of typing it out.

Creating a mission or starting a Board deliberation from chat now asks for your approval
first, just like any other consequential action -- you'll see it in your Approvals queue
before it actually happens.

**Acting on a Business Record from chat or voice (v4.85.0):** you can now say things like
"move the Acme record to Review", "request a signature on this contract", "request the
missing documents from Acme", "schedule an appointment with Acme next Tuesday", or "send
Acme a reminder" -- each one runs through the exact same governed, approval-gated path as
clicking the equivalent button on the record's own page, whether you say it, type it, or an
external MCP client triggers it. Reassigning a task ("hand this off to Dana") is always
proposed for your approval, never done immediately. Ask "what's on my plate" or "what needs
attention across my ventures" for a spoken summary of My Work or the Operational Dashboard
without leaving the conversation.

### Adding a document and stating a goal (v4.89.0)

Attach a document in Executive Office chat with the paperclip and one **Add document** button appears. ErezAgent reads the document and proposes where it belongs -- a goal to shape, a customer solution, business material for Build My Business, the company priority, the company constitution or the venture foundation -- and you can choose another destination and must confirm before anything is created (company priority and constitution drafts are owner only). The three earlier buttons (Start Customer Solution, Set as Company priority, Set as Venture Foundation) are still available under **Advanced**. Extraction tells you when a long document was cut short.

You can also state a goal in plain words in chat or by voice ("reach 20,000 USD monthly revenue within 6 months"). Executive Office asks up to five short questions, then offers a button that opens the Goal Brief. If it is not sure you meant to start a goal, it asks "Did you mean ...?" first.

When it asks for the timeframe, you can answer with a date in your own words, in English, Hebrew or Arabic (Hebrew since v4.115.1, Arabic since v4.116.0): "March 31, 2027", "31 March 2027", "end of March 2027", "31 במרץ 2027", "סוף מרץ 2027", "بحلول 31 مارس 2027", "نهاية آذار 2027" or 31.3.2027. Arabic month names are read in both the "مارس" and the "آذار" form. A date with a month name needs its year. In Hebrew and Arabic a numeric date is read day first; in English, a date such as 4/5/2027 that could be read two ways is asked again, so write the month as a word instead.

**A goal in one sentence (v4.116.1).** A sentence that already says the number and the period needs no further questions: "Win three new kitchen projects this quarter" is read as a target of 3 projects by the end of the quarter, also when the number is written as a word, in English, Hebrew or Arabic. "This quarter", "next month" and "this year" are understood as deadlines. After the brief is shown, a short answer such as "This quarter" or "By March 31, 2027" updates it. The business selected on the screen stays the goal's business unless you say the whole company or a new venture. The questions and answers of goal shaping are available in Arabic as well.

## Goal Brief (v4.89.0)

**Route:** `/start` (reached from the Start here panel, from Executive Office, or from Add document; it is not a sidebar entry)

A goal brief turns a stated goal into something you can check before anything is created. Open the page to type "What do you want to achieve?" and choose **Shape this goal**, or **Resume** an open brief. A brief has three parts:

1. **Review the brief** -- the goal, the success metric (what is measured, target, unit, direction), the timeframe, the scope (the whole company, a new venture, or an existing venture), constraints and the language (English, Hebrew or Arabic). Fill what is missing or edit anything, then **Save changes**.
2. **Create drafts** -- tick the drafts you want: a Company priority draft (only if you have none; owner only), a new venture (goes through Approvals), a venture foundation draft, and an objective draft. Drafts are never created active.
3. **Ask the Executive Board** -- **Send to Board** is available once the metric, target and timeframe are set; otherwise **Let the Board propose the metric** sends the brief anyway and records the metric as an assumption the Board will challenge. The Board's answer appears in Objective Center. Since v4.116.1 the request answers at once: the page says **The Board is reviewing this brief** and updates by itself, usually within a minute or two, so you can leave it and come back. If the Board could not be reached, the brief is open again with the reason and you can send it once more.

Operators and owners can edit; observers read. **Discard this brief** closes it. Nothing is saved as a company priority, venture or objective until you confirm.

**Since v4.118.0:** a goal to win customers or revenue ("50 paying customers") is set to **increase**, not "reach exactly". A venture you name in the goal is the venture the brief is for, and a goal the Board reviews is linked to the business its brief names. The Board Room in Objective Center lists every goal the Board reviewed, also one that has no objective yet.

## Build My Business (v4.88.0)

**Route:** `/business-twin` (sidebar: Executive > Build My Business)

Show ErezAgent how your business works, and it proposes a model of it, with the evidence behind every part. You review and approve the model, then ErezAgent configures the platform to match: record types, stages, rules, document checklists, customer portal pages, workflows, staff roles and appointment types. Afterwards you change how the business runs by saying so in plain language. Nothing is built, and nothing your customers can see changes, until you approve it.

**Who can do what.** The **owner** does everything on this page: uploads material, grants AI-analysis consent, approves or rejects items, approves builds, rolls changes back, and manages templates. **Operators and observers** can open the page and read every step but cannot change anything (controls show "Owner role required"). Venture staff accounts cannot reach it. Pick a venture in the Venture Switcher first; each venture has its own model.

### The flow

The page walks through six steps; **History** and **Templates** sit beside them.

1. **Sources.** Create a *bundle* (a named set of files) and drop files into it, or use **Or describe your business** and write a few paragraphs instead. Accepted files: PDF, Word (.docx), Excel (.xlsx), PowerPoint (.pptx), CSV, Markdown, text, email (.eml) and images. Scanned PDFs and photos are read as images. Older formats (.doc, .xls, .ppt) and Outlook .msg files are not supported; save them in the newer format or export the message as .eml. A bundle holds up to 25 files and 200 MB by default (50 MB per file); your administrator can change this. Then **Estimate cost**: you see the expected cost before anything is sent to an AI provider, and above a threshold (USD 5.00 by default) you must confirm it. **Analyze** starts the reading; progress shows per file.
2. **Understanding.** What ErezAgent found, in seven areas: Business, Operations, People, Customer experience, AI, Integrations and Management. It also shows questions it could not answer from your material (your answers become assumptions you can review) and a **value hypothesis**: the measurable value this model is meant to create and the assumptions it depends on. If no measurable value is stated, you are told.
3. **Preview.** What your business would look like once built: items per area, each labeled *AI-assisted*, *Rule-based* or *Needs a human decision*; dependency problems that would block a build (for example a workflow whose record type is missing); whether each connected system is really ready; **what it takes to deliver** each requirement (A: ready now, B: configuration or a matching template, C: extension of an existing capability, D: new development, or Blocked when information is missing); **what your staff will see** per role; and **what your customers will see**. Every field a customer can see needs your explicit confirmation.
4. **Decisions.** For each item or whole section: approve, reject, edit, ask a question, or regenerate. **Approve all** skips items with missing information; those need an answer or an edit first. An item that failed validation stays as a gap and cannot be approved.
5. **Build.** **Prepare the build** creates one change for the approved version and works out its impact from your live data: record types, live records per stage, records that would fail new checks, rules, portal pages, workflows, document checklists, role changes, integrations, what customers will see, risks, and whether each step can be undone. If existing records are affected you choose **Apply to new records only**, **Migrate existing records** (done in batches, with a ledger so it can be reversed) or cancel. A change with significant consequences (a role or permission change, customer exposure, signatures, payments or messages, a step that cannot be undone, migrating existing records, or more than 25 changed items) also gets an advisory Executive Board review. **Submit for approval** creates one approval for you in the Approvals queue; only the owner can approve it, and an approval tied to an older version is refused. After approval the build runs step by step, each step verified by reading the result back; if it is interrupted it resumes, and the emergency kill switch stops it. Connected systems are never switched on automatically.
6. **Operate and explain.** Ask about your business and get answers from the approved model and your live configuration, with the evidence shown: overview, how a process works, who handles something, what happens after a stage, why a document is required, which system sends a message, and what is automated. **Ask in Executive Office** sends the question there. **Change how we do this** takes a plain-language change request and prepares it for review in Build.

**History** lists every version and change (who requested it, who approved it, when), the **rollback** option, and **Drift**: if someone changes a built part directly in the system, it is marked as changed outside the Business Twin and you are alerted. Nothing is corrected automatically. A rollback shows exactly what will and will not be restored, and goes through the same approval as a build; record types and workflows are restored as a new version rather than rewriting history.

**Names you recognize (v4.118.0).** Every step shows record types, roles, rules and workflow steps by their titles and fields by their names, never by internal keys: the impact, the migration plan, the change set, what customers will see and the build progress (which step is running and how it ended). The approval card of a build is written in full in your language: the counts, the policy, what customers will see, the roles, the steps that cannot be undone and the items that would be removed, the risks, the connected systems, the goal and the Board's advice. A rollback preview gives its reasons and notes in your language and names each entry. A section that is missing information cannot be regenerated into an empty rule, and the same gap found twice is shown once.

**Templates.** Turn parts of an approved model into a reusable template. Names, contact details, documents, credentials, customers and staff are removed automatically, you review what remains, and you acknowledge it before publishing. Installing a template (yours, or one provided with the platform) creates a draft version for the chosen venture that still goes through Preview and approval. Archiving a template does not affect ventures that already installed it.

### Evidence labels

Every item says how sure ErezAgent is and why:

| Label | Meaning |
|---|---|
| **Verified from source** | The exact wording appears in one of your documents (checked automatically, not by AI). |
| **Inferred** | Reasoned from your material, not stated outright. |
| **Assumption** | A guess for you to confirm. |
| **Missing information** | Nothing in your material covers this yet. |

### AI-analysis consent

Reading your documents with AI is **off until the owner turns it on** in **Settings > Data & Privacy > AI analysis of your documents** (the same card is shown on the Sources step). Two modes: **Redacted (default)** sends document text to your AI provider with identifiers masked first (Israeli ID numbers, IBANs, payment card numbers, phone numbers, email addresses, secrets such as API keys and tokens); **Local models only** uses locally hosted or privacy-safe models and stops instead of falling back to an external provider. Scanned pages and images cannot be masked, so in local-only mode they need a local vision model. The owner can revoke consent at any time. Consent also covers AI reading of customer documents elsewhere: until it is granted, photographed customer documents go to the Review Queue for a person to handle (reason: *AI analysis needs owner consent*), and a scanned PDF with no text layer is listed there as *Unreadable file*. Features you start yourself on your own documents -- customer requirements, contract analysis, knowledge generation, document ingest, company or venture mission extraction, writing style and meeting notes -- do not need consent, and always mask identifiers before the text is sent (in Local models only mode they use a local model or stop with a message). Documents you attach to an Executive Office, command bar or Agent Chat message are masked the same way before the AI sees them; the text you type yourself is never changed, and in Local models only mode attachments are refused with a message. Other countries' ID formats, bank account numbers that are not IBANs, names and free-text addresses are not detected. Uploaded files are kept for a limited time after analysis (90 days by default) and then deleted; the evidence quotes inside the model stay.

### Talking to Executive Office about it

Questions work for everyone with access, and you can ask in English, Hebrew or Arabic; the answer comes in your language:

- "Show me how this business works" / "What is automated?"
- "How does our onboarding process work?" / "Who handles document review?" / "What happens after the review stage?" / "Why does this customer need this document?" / "Which system sends this message?"

Requests to change things are **owner only**, and only ever prepare a change for your review; they never apply it:

- "Self-employed customers now require two additional documents."
- "Managers must approve discounts above 10%."
- "Add a review stage before completion." / "Operations employees should not see financial analysis."
- "Send a WhatsApp reminder after three days of inactivity."
- "Build my business" / "I want to upload my business documents" opens this page.

Answers are short and voice-friendly, with a button that opens the relevant page.

### What gets built, and where to adjust it

The build uses the same screens you already know, so you can review or fine-tune the result there: record types and rules (**Business Records**), document checklists (**Document Collection**), customer portal pages (**Business Records > Customer Portal**), staff roles (**Ventures > Staff > Roles**), workflows (**Workflows**) and appointment types (**Appointments**). Edits you make there directly are flagged as drift in History rather than overwritten.

## Briefing History

**Route:** `/briefings`

An archive of every morning briefing and board deliberation output, searchable by date. Use it to revisit a past recommendation or track how the organization's thinking has evolved.

## Company Health

**Route:** `/company-health`

A real-time KPI dashboard rolled into a single weighted score across 8 domains: Revenue (20%), Operations (15%), AI Workforce (15%), Security (10%), Customers (15%), Knowledge (10%), Integrations (5%), and Assets (10% -- the share of your real projects and ventures that are currently healthy). Use it for a weekly review to spot underperforming departments before a board meeting.

A **Health Metrics** view alongside the domain scores shows how often the board catches its own contradictions, how often past lessons actually get reused in a new decision, and how accurate the board's own predictions have been over time (a calibration trend).

---

# Your Personal Assistant (v4.107.0)

ErezAgent also looks after your own day: reminders, what is due today, what you promised and what you are waiting for, your own mail and calendar, and work that repeats on a schedule. You reach it the same way everywhere: by typing or speaking in Executive Office or the command bar, in a linked Telegram chat, or in the phone app. It answers in the language you write (English, Hebrew or Arabic), and anything that reaches another person still waits for your approval.

Everything in this chapter is yours alone unless it says otherwise. Other accounts in your workspace, including other owners, do not see your reminders, personal tasks, commitments, decision journal, private notes, your own mailbox or your browser profiles.

Where things are:

| I want to... | Go to... |
|---|---|
| See my day | Executive Office, Morning Briefing tab, **Today** card, or ask "what's on my day?" |
| Add a reminder, snooze one, keep my decision journal | Executive Office, **Personal Tasks** tab |
| Choose when and where I am told things | Settings, **Assistant** |
| Link Telegram | Settings, **Assistant**, Telegram |
| Connect my own mailbox, calendar and files (Gmail, Outlook, Google Drive, OneDrive or another mailbox) | **Connectors**, **Only me**, or Settings, **My own mailbox, calendar and files** |
| Keep my invoices, subscriptions and renewals in order | Executive Office, **Personal Finances** tab (see **Your finances**) |
| Switch a routine on, pause it or see its runs | Executive Office, Morning Briefing tab, **Routines** |
| Let internal drafts run without asking | Autonomy Score, **Autonomy for internal work** |
| See what the assistant learned from my edits | Settings, **What the assistant learned from your edits** |
| Decide who sees older memories | Memory & Vault, **Privacy review** tab (owners) |
| Use a website that has no connection | Settings, **Browser tasks** |

## Reminders

**In words.** Type or say it, in English, Hebrew or Arabic:

- "remind me tomorrow at 9 to call Dana" / "תזכיר לי מחר ב-9 להתקשר לדנה"
- "remind me every Sunday at 8 in the morning to send the report" / "תזכיר לי כל יום ראשון ב-8 בבוקר"
- "remind me in 2 hours", "remind me on 20 Nov at 3pm", "remind me every month on the 15th"
- "passport expires on 15 Mar 2027" sets the date and reminds you 30 days before it.

The reply always repeats the exact day and time it understood, for example "Thursday 13 Nov 09:00", so you can see at once if it read you differently. Times are in your own time zone (Settings, Assistant), and a reminder keeps its clock time when the clocks change.

**When the time is not certain, it asks.** If you gave no time of day, an hour that could be morning or evening ("at 6"), a time that has already passed today, or a date that does not exist, nothing is created; the assistant asks and offers a time. Dates are read day first.

**In Personal Tasks.** Open Executive Office, the **Personal Tasks** tab, and choose **Add Task**. Fill **Reminder time** and, if it should come back, **Repeat**: Does not repeat, Every day, Every weekday, Every week (same weekday) or Every month (same day). The task then shows its reminder time in the list.

**Repeating reminders.** When you mark a repeating task done, the next one is created for the next date of its rule at the same clock time. If you finish late, the next one is after today; days that passed are not created again. A repeating reminder continues when you finish it: one you never tick off does not keep piling up.

**Snooze.** On a task with a reminder, **1h** moves it by an hour and **Tomorrow** moves it to tomorrow morning. In chat, "snooze" moves the reminder you were last told about by 30 minutes; "snooze for 2 hours" and "snooze until tomorrow" work too (Hebrew: "תדחה את התזכורת"). The reply shows the new time.

**How a reminder reaches you.** Once, on the channels you chose in Settings, Assistant (the app, browser notifications, the phone app, Telegram, e-mail). During your quiet hours it is held and arrives when they end. If ErezAgent was paused or switched off when reminders were due, you get one message listing them afterwards instead of a burst.

## My Day

**The Today card.** At the top of Executive Office's Morning Briefing tab, **Today** shows your reminders for the day, your tasks and commitments that are due or overdue, and, shown apart, the business's appointments and customer commitments. Since v4.116.1 the business part also lists **Business tasks due or overdue**: the business tasks assigned to you, with overdue ones marked. Your personal tasks stay private to you. The Today text follows the language of your screen. Ask for the same list anywhere: "what's on my day?", "what do I have today?" or "מה יש לי היום". When the day is clear it says "Nothing is scheduled or due today."

**Three messages, each at a time you choose** (Settings, Assistant; each time is in your own time zone, and clearing a time turns that message off):

| Message | Default | What it is |
|---|---|---|
| **Morning message at** | 08:00 | One message with your day, with the opening of the overnight summary. |
| **Evening close at** | 19:00 | Sent only on a day something slipped. For each item you answer done, tomorrow or drop. No message on a clear day. |
| **Weekly review** | Friday 12:00 | Your week (what you finished, what is overdue, open commitments, decisions to look back on), then each venture, Decision Lab results against what was expected, and an estimate of AI cost. When your own calendar is connected it also shows the time you spent in meetings. |

**These three messages are scheduled by you** (the default times count), so they reach Telegram, e-mail and the phone even when **What may interrupt you** is **Urgent only**. They stay inside the app when it is **Off** or when you switched that channel off, and during quiet hours they wait until the quiet hours end.

One morning message replaces the two automatic morning messages earlier versions sent; the full briefing is still written every morning and waits for you on the Morning Briefing tab.

## Commitments and Waiting For

Say what you owe and what you are owed, and it is kept in **Waiting For** on the Personal Tasks tab:

- "Dana owes me the contract by Thursday" / "דנה חייבת לי את החוזה עד יום חמישי"
- "I owe Dana the proposal by Friday"
- "I'm waiting for Dana to send the contract"

If the sentence does not say who (for example "he owes me") or the date cannot be read, the assistant asks. Overdue commitments appear in Today, in the evening close and in your Attention Feed.

**Messaging someone who has no account.** A Waiting For row whose other side is a person outside ErezAgent has a **Message** button. It prepares a short, polite message about that commitment (you can add a line of your own), by e-mail or WhatsApp. Nothing is sent yet: the draft waits on the Approvals page, where you see exactly what will go and to whom, and it is sent once after you approve. WhatsApp delivers such a message only within 24 hours of that person's last message to you; outside that window the send is shown as not delivered. A person who has an account is not messaged this way: the work is handed to them as a task instead.

**Follow-ups proposed for you.** Once a day ErezAgent may propose a follow-up for a commitment owed to you whose date has passed, at most one every three days for the same commitment, and never to an address that asked not to be contacted. Each proposal waits for your approval; reject one and it is not proposed again for that commitment.

**Which mailbox it goes from** is shown on the approval: your own mailbox when it is connected and allowed to send, otherwise the business mailbox. See "Follow-ups and shared briefs from your own mailbox" under Decision Queue and Personal Tasks.

## Decision journal

A private record of your own decisions and how they turned out. Only you see it.

1. Say it with the reason: "I decided to hire Dana because she can start next week" / "החלטתי לעבור לספק החדש כי הוא זול יותר".
2. The assistant asks what you expect and when to check. Answer: "Decision check: I expect onboarding two weeks faster by 1 December" / "בדיקת החלטה: אני מצפה לקליטה מהירה עד 1 בדצמבר".
3. When the check date comes, the decision appears in your weekly review. Record what happened: **As expected**, **Better**, **Worse** or **Unclear**.

You can do the same on the Personal Tasks tab under **Decision journal** (Decision, Reason, What you expect, Check on).

## Sharing a brief

To send someone a version of your day or week:

1. On Executive Office's Morning Briefing tab choose **Share a brief**.
2. Pick which brief: **Today**, **Evening close** or **Weekly review**.
3. Read the preview. It shows exactly what would be sent, and how many private items were left out and how many identifying values were masked.
4. Choose **E-mail** or **WhatsApp**, enter the recipient, add a line of your own if you wish, and choose **Prepare the message for approval**.
5. Approve it on the Approvals page. It is sent once.

**What is always left out:** family, health and personal tasks, private commitments and your decision journal. In what remains, e-mail addresses, phone numbers, card, identity and bank numbers are masked. A brief with nothing about the business in it is not shared.

## Asking in your own words

You do not need a form for everyday requests. Examples, each answered with the customer, meeting and exact time it understood:

- "book a call with Dana tomorrow at 15:00" / "תקבע עם דנה מחר ב-15:00"
- "move my meeting with Dana to Thursday at 15:00" / "תזיז את הפגישה עם דנה ליום חמישי ב-15:00"
- "reply to Dana's email that Sunday works" / "תענה למייל של דנה שאשלח ביום ראשון"
- "add a task: buy milk" / "תוסיף משימה: לקנות חלב"
- "send Dana Levi a follow-up e-mail about her kitchen quote" (v4.116.1): the assistant prepares the e-mail with the details of her open deal and shows you the whole message as one approval. Nothing is sent before you approve it.
- "what needs my attention today?" (v4.116.1): one ranked answer with the approvals waiting for you, your overdue and due tasks, today's meetings and what your business needs. "Just the urgent one" narrows it to the single most urgent item. Since v4.118.0 it also names a goal the Executive Board reviewed that waits for your decision.
- "send an e-mail to dana@example.com saying the samples ship on Tuesday" / "תשלח מייל ל-dana@example.com שהדוגמאות יוצאות ביום שלישי" (v4.118.0): the assistant writes the e-mail from your words and shows it on an approval card: from, to, subject and the whole message. Instead of an address you can name a customer whose address is on record (the customer's primary contact first). It is sent from your own mailbox when it is connected and allowed to send, otherwise from the business e-mail connection, and nothing is sent before you approve it. By voice the request is read back first ("I will prepare a new e-mail to Dana, saying: ...") and waits for your yes; the yes only prepares the e-mail, which then waits for your approval.
- "how is my goal doing?" and "what did the Board recommend?" (v4.118.0): the first says where your goal stands (being shaped, under review by the Executive Board, reviewed and waiting for your decision, or turned into an objective), its target and whether a result is measured yet; the second gives the Board's latest recommendation, its conditions or the facts it asked for, and its summary. Both answer from your records and change nothing.

When something is missing or two things match, the assistant asks instead of guessing. A short follow-up such as "send it to him" refers to the customer or meeting you were just talking about. When it is not sure what you meant it asks "Did you mean ...?" with **Yes** and **No** buttons; a button answers only the question it sits under. Since v4.116.1 a question with a few possible answers (which person, which calendar, which free time, which due date) carries one button per answer. Requests in Hebrew and Arabic are understood in both the masculine and the feminine form ("קבע" / "קבעי"). When the assistant cannot do something, it says why in a sentence, and when the AI provider cannot be reached it says so calmly and you can try again.

- **Results come back to you.** When work you asked for finishes later (a mission, an approved action, a routine run), one line is added to the conversation where you asked, and the bell counts it. If you are no longer in that conversation you get a notice on your chosen channels.
- **Where an answer came from.** An answer taken from your records ends with its source and time, for example "Source: the customer records, as of 10:42".
- **"That's not what I meant".** Under a reply in the chat history, this link marks the turn as misunderstood. It helps the assistant route similar requests better.
- **When it cannot do something yet**, it says so plainly instead of pretending, and the request is noted so the capability can be added.

## Recalling past conversations

Ask "what did Dana say about the lease?" or "מה דנה אמרה על השכירות?" (also "when did I mention the supplier?", "remind me what we discussed about the launch"). The answer quotes short passages from your own conversations, your private notes, the business memory and confirmed meeting outcomes, each with its date and a button that opens the source. When nothing is found it says so ("No source found ... so I won't guess an answer"). Only your own conversations are searched; another person's are never a source.

A conversation that has gone quiet is summarized once into a private memory of yours, so recall works after a long time. Deleting the conversation deletes its summary. Conversations in which the assistant read your mailbox, calendar or Drive are not summarized.

## Private memory and the Privacy review

- **Private to you.** A note you ask the assistant to keep, what you save from Telegram and the assistant's answers to you in your own conversations are saved as **Private to you**. A business decision you record for the company stays business memory.
- **Labels on the Memory page.** Each memory shows **Private to you**, **Whole workspace** or **Venture: X**. A memory tied to a venture is used when you work in that venture.
- **Your Personal vault folder** is yours: each person has their own, and operators and observers do not see it.

**Privacy review (owners).** Before this version, answers from your conversations and notes typed in chat were saved for the whole workspace. Nothing was moved for you. Open **Memory & Vault**, the **Privacy review** tab:

1. Under **Saved for everyone before this update**, choose **Keep shared** or **Make private to me** for each item. Each choice applies to one item and is recorded in the Audit Log.
2. Under **Private, with no owner**, choose an account under **Give to** and press **Assign**, or choose **Make business memory**. Until you decide, only owner accounts see these items.
3. With several owners, an item another owner made private is listed as **Made private by** that person, without its text.

For a workspace that is not set to local-only AI, the search index of these older memories was computed by your embedding provider when they were first saved; making one private changes who can see it from now on.

**Your data export is yours.** The workspace data export (Settings, Data & Privacy) now carries the business data and the personal items of the owner who asks for it. Another person's conversations and private items are exported when that person asks.

## Notifications, quiet hours and focus

Open **Settings**, the **Assistant** section. Every signed-in person sets their own:

| Setting | What it does |
|---|---|
| **Language the assistant answers in** | Automatic answers in the language you write. |
| **Language you speak** | Used for voice input: English, Hebrew or Both. |
| **Time zone** | Quiet hours, reminders and the daily messages follow it. |
| **Quiet hours** | A start and an end. Notices are held, not dropped, and arrive together when quiet hours end ("3 updates while you were away"). Security and recovery alerts still reach you. |
| **What may interrupt you** | **Off** (only security and recovery alerts outside the app), **Urgent only** (approvals, reminders and urgent signals; the default), **Normal** (adds regular updates) or **Everything**. |
| **Focus until** | Holds regular updates until that time. Urgent items still reach you. |
| **Morning message at**, **Evening close at**, **Weekly review** | See My Day. |
| **Channels** | For In the app, Browser notifications, Mobile app, Telegram and E-mail: whether to use it, how urgent a notice must be to use it, and whether the morning message goes there. |

Press **Save**. A notice is sent once per channel; the same notice never arrives twice. The Setup Wizard's Optional section has a **Set up your assistant** item that opens this section.

**E-mail notices.** The E-mail channel works when the administrator has set up an e-mail provider. Until then notices stay in the app and on Telegram. Ask your administrator to choose the e-mail service under Settings > Installation > Installation settings (see the Admin Guide): Google needs the Google connection on the Connectors page and a sender address, SendGrid needs its key.

## The assistant on WhatsApp

When the workspace's owner has turned on WhatsApp (Settings > Assistant > WhatsApp), an owner can link their own number
and work with the assistant there. WhatsApp is for notices, approvals and business commands; for an open conversation
use the web app or the phone app.

**Linking your number (owner accounts)**

1. Open **Settings > Assistant > WhatsApp** and choose **Link my number**. A one-time code appears. It works once and
   expires after 10 minutes.
2. Choose **Open WhatsApp with this message**, or scan the QR code with your phone: WhatsApp opens on the assistant's
   number with the message ready, and you only press send. You can also type it yourself: from your own WhatsApp, send
   `LINK` followed by the code to the assistant's WhatsApp number.
3. The assistant answers with a six-digit number. Type it in Settings and choose **Confirm**. Type it only if the
   answer reached your own WhatsApp; otherwise choose **Not mine, cancel**.

You can do the same in the phone app, under **Settings > WhatsApp > Link my number**: the button opens WhatsApp on the
same phone with the message ready. To unlink, choose **Unlink my number** in Settings, or send `UNLINK` on WhatsApp.

**What you can do there**

* **Receive notices**: approvals, reminders and security notices, and inside 24 hours of your last message also the
  other notices you chose in Settings ("Where each kind of notice reaches you").
* **Approve or reject** with the buttons on an approval. Each approval shows a **check code**; the same code is shown
  for that request in the web app and the phone app, so you can tell the request is the one you see there. If the
  request changed after the message was sent, the buttons no longer decide it and the assistant says so.
* **Send business commands**, in text or as a voice note: what is waiting, your day, reminders, status questions. When
  a voice note asks to change something, the assistant repeats what it heard and waits for your yes.
* For anything else the assistant answers that WhatsApp is for notices, approvals and business commands, and points
  you to the web app or the phone app.

**What is decided only in the web app.** Refunds, payments confirmed by typing the amount, approvals reserved for the
owner in the web app, approvals that need a specific approver or belong to a chain of approvals, and approvals that
are addressed to you personally. For these the WhatsApp message tells you to open the app and carries no buttons.

**Good to know**

* More than 24 hours after your last message, only approvals, reminders and security notices reach you on WhatsApp,
  up to the workspace's daily limit. Send any message to open the 24 hours again.
* Messages in groups, forwarded messages, pictures and files are not acted on.
* On the phone app, Settings shows the WhatsApp state, the switch and the daily limit.

## Telegram

An owner can link one private Telegram chat and then talk to the assistant there.

**Linking, step by step**

1. In the web app open **Settings**, **Assistant**, and under Telegram choose **Connect Telegram**. A code is shown once; it works once and expires after 10 minutes (**New code** makes another).
2. In Telegram open a private chat with your ErezAgent bot and send `/link` followed by the code. Linking does not work from a group.
3. The bot answers that chat with a **six-digit number**.
4. Back in Settings, type that number under **Number from the bot** and choose **Confirm**. Type it only if the bot answered the `/link` you just sent yourself. If no number reached you, choose **Not mine, cancel**.
5. The page shows **Linked**. From now on the chat acts as you.

The number works for 24 hours; after five wrong numbers the attempt ends and you start again with a new code.

**What you can do in the chat**

- Write as you would in the app: reminders, "what's on my day?", questions, requests.
- Send a **voice message**: the bot first answers "I heard: ..." and, for a change, asks you to confirm (see Voice).
- `/remember` followed by text, or a forwarded message, is saved to your private memory.
- An **audio file** (a recording that is not your own voice message) is saved as a private note and never acted on. Pictures and other files are not read yet.
- **Approvals**: an approval message shows what will happen (recipient, subject, text, amount) and a short check code, with **Approve** and **Reject** buttons. If the request changed after the message was sent, the buttons decide nothing and the bot asks you to open Approvals. Some approvals can only be decided in the web app (for example browser tasks, refunds, switching a routine on, anything from your own mailbox, and messages too long to show whole); the message says so.
- Results of work you asked for in the chat come back to the chat.

**Unlinking.** Send `/unlink` in the chat, or choose **Unlink Telegram** in Settings, Assistant.

**Good to know**

- A chat that is not linked is never acted on; it is told once a day how to link.
- If your installation used a single owner chat set by the administrator before this version, the page says so. Linking your chat here, or choosing **Stop using that chat**, retires it for good.
- After a restore or a recovery on a new machine, every link ends on purpose and each owner links again with a new code.

## The phone app

The ErezAgent app for Android puts your day, your approvals, chat and voice on your phone. It works with your own ErezAgent server and shows the same data as the web app.

### Installing the app

1. In the web app, open **Settings, Mobile App**.
2. **Step 1, Install the app:** scan the code with your phone's camera (or press **Download the app** on the phone). The app downloads from your own ErezAgent server, in the version that matches your installation. When Android asks, allow your browser to install apps from this source, go back and tap **Install**. Android may note that the app does not come from an app store; it comes from your own server.
3. **Step 2, Connect it:** once the app is installed, scan the second code with your phone's camera. The app opens and asks **Connect to** followed by your server's address; press **Connect**, then sign in with your username and password as usual. You can also copy the **Connect link** under the code and open it on the phone, or type the server address on the sign-in screen yourself.

The connect link holds only your server's address, never a password or a code, and the app needs no camera permission for it: your phone's own camera reads the code. If you are already signed in, the app stays on your current server and tells you to sign out first if you want to connect to another one.

The card also shows the app's version, its size and its SHA-256, so an administrator can check the file. After ErezAgent is upgraded, download the app again from the same card and install it over the current one: the app keeps its data. If the card says the app is not included in this installation yet, it arrives with a later update of ErezAgent. The iPhone app is not available yet.

### Signing in and the app lock

- Enter your **Server address** (the address you use for ErezAgent in the browser, for example `https://erezagent.your-company.com`), then your username and password. The app connects to `https://` addresses only. If your account uses two-step sign-in, the next screen asks for the 6-digit code from your authenticator app; **Use a backup code instead** lets you sign in with one of your backup codes.
- **With two-step sign-in and a screen lock on the phone**, the app keeps you signed in for up to 90 days and renews the session by itself. It opens with your fingerprint or your phone's screen lock and locks again after five minutes without use. Without two-step sign-in, after a sign-in with a backup code, or on a phone without a screen lock, a session lasts 7 days.
- When your workspace asks for two-step sign-in and you have not set it up, the app sets it up with you right after the password: it opens your authenticator app (or shows the key to type), confirms with one code, and shows your backup codes once.
- **Signing out** (Settings, **Sign Out**) switches this phone's notifications off for you and clears everything the app held. Changing the server address signs you out first. Screenshots are blocked while you are signed in. When you sign out everywhere or change your password in the web app, the phone returns to its sign-in screen.
- **If something does not work.** If a screen cannot be shown, the app says "Something went wrong" and **Restart the app** starts it again. To help an administrator look into a problem, open Settings and press **Send a diagnostic report to my server**: it sends a short list of what the app did in the last minutes (voice states, error types and microphone volume levels as numbers) to your own server, never your words, recordings or personal details. The administrator finds it in the server's log as `mobile_diagnostic_report`.

### The tabs

The app has five tabs: **Today**, **Chat**, **Voice** (the orb in the center), **Approvals** and **More**. **More** also has **Videos**: the four getting-started videos, played from your own server. A video you watched once plays again without a connection; a server that does not have a video says so on its card. While the app is open, approvals and other changes arrive live ("Live" in the header) and a new notice is a quiet line at the top. Without a connection a banner says so and shows what was loaded and when.

**Choose a venture (5.3.0).** When your workspace has ventures, the business screens (Approvals, Missions, Notices, Ventures, Dashboards, Live operations and Customers) have a venture selector at the top. Choose one venture or **All ventures**; the choice applies to every business screen and is kept after the app restarts. If a venture is no longer available, the app shows all ventures again and says so. Your own pages (tasks, reminders, commitments, decisions, goals, routines and your meetings) are never filtered by venture.

**Appearance and text size (5.3.0).** In **Settings > Appearance** choose **Light**, **Dark** or **System** (follows the phone). It is the same choice as in the web app and follows you between devices. Text grows with the phone's font size up to 200%. On a tablet, or a phone held sideways, a list and the item you open are shown side by side. Every screen shows the same calm states while it loads, without a connection, after an error (with **Try again**) and when there is nothing yet.

### Today and quick capture

- **The business first (5.3.0).** Today opens with what needs a decision: approvals waiting, urgent notices and new website requests, each opening its own screen. Then come the cards you pinned (up to 12: health, missions, agents, departments, revenue, pipeline, AI spend, the three savings figures, customers and more), each opening its page. A figure with nothing recorded yet reads "Not available yet" with the reason, never zero. Press **Edit** on the cards to add, move or remove a card and to choose what Today puts first: **Business**, **Balanced** or **My day**. Your layout is saved with your account. **What changed since you last looked** lists up to six changes since you last left Today, each opening its screen. The owner also sees a card with personal money figures, titled as personal.
- **Today** also shows what needs you: since v4.120.0 the same items as the web app's Attention Feed, the urgent ones first, with a colored dot. Tap an item to open its screen (an approval, a security finding, a Board review, a customer); an item settled on the web leaves the phone by itself. Then comes the next meeting or reminder with a countdown, then your day in time order: meetings from your own calendar, the workspace's appointments, your reminders, tasks and commitments, and since v4.116.1 the business tasks assigned to you, with overdue ones marked. Business Pulse and, for owners, the money counts follow. Your calendar is shown when it can be read; without it your day is still complete.
- **Dismissing on Today (v5.0.0).** An alert on Today has a **Dismiss** button, which asks once and removes it from Today and Notices; a notice about an event (a deal won or lost, an e-mail sent, an analysis finished) stays until someone dismisses it, while an item about a condition (overdue, blocked, idle, expiring) leaves by itself once the condition ends, also when it was settled in the web app. An alert that names a customer or a Board review opens that customer or review.
- **Focus** can be turned on from Today: 30 minutes, 1 hour or until tomorrow morning.
- **Quick capture:** press **+** on Today (or a long press on the Voice tab, or the Capture shortcut on the app icon). Type, or hold the microphone and speak, and choose **Reminder**, **Task**, **Commitment**, **Decision** or **Note**. Before you press **Save** you see exactly what will be saved, including how a time such as "tomorrow at 9" was read. A note is private to you.
- **The evening close** shows one card for each thing that slipped: **Done**, **Tomorrow** or **Drop**. Drop asks once; a dropped item cannot be restored.
- **The weekly review** asks "What happened?" for each decision whose check date has come.
- **Under More, My day:** Reminders, Tasks, Meetings, Commitments, Waiting for, Decisions, Goals, Routines, the evening close and the weekly review. Mark an item done, snooze it for 30 minutes or until tomorrow morning, or drop it. Without a connection, **Done** and the 30-minute snooze are kept on the phone and sent when the connection returns.
- **Sending something to another person** (owners and operators), such as a reminder about a commitment or a shared brief, creates a request for your approval. Nothing is sent until you approve it.

### Notifications

A phone notification says only what kind of notice it is, for example "An approval is waiting for you", "A reminder is due" or "Your day is ready", in the language of the phone app. You see the details when you open the app.

- **Buttons on a reminder or commitment:** **Done**, **In 30 minutes** and **Tomorrow morning**. The phone opens ErezAgent, checks that it is you (the app lock), does it and shows one line with the new time. Without a connection it is kept on the phone and sent when the connection is back.
- **Buttons on an approval:** **Review** opens the request. Where the request may be decided on the phone, **Approve** and **Reject** open its confirm sheet. Requests decided only in the web app show only **Review**.
- **The morning message, the evening close and the weekly review** open the matching page.
- **Kinds of notification.** Approvals, Reminders, Your day and Updates are separate kinds in Android's notification settings, named in the phone app's language, so you can silence one without the others. Details are hidden on the lock screen by default.
- **Settings, Notifications:** **What a notification says** (**Only the kind of notice**, or **Also its title**); **Details on the lock screen** (the button opens Android's notification settings for ErezAgent); and **Where to reach me**: the phone app, Telegram and Email, each **Off**, **Urgent only** or **On**, so the same notice does not reach you twice. Approvals that are decided in the web app, and messages of your own, always say only that a notice is waiting.

Quiet hours, focus and **What may interrupt you** (see Notifications, quiet hours and focus) apply to the phone as to every other channel.

### Approvals and the Action Center

**The Action Center (5.3.0).** The **Approvals** tab opens the Action Center, in four groups:

- **Requires immediate attention:** urgent notices, and actions you approved that failed or whose outcome is not known. An action whose outcome is not known is never sent again by itself; open it to see what happened.
- **Waiting for your decision:** requests you can decide, on the phone or in the web app, and new website requests. With a venture chosen, its requests come first and one line shows how many more wait outside it.
- **Prepared for you:** work your agents finished for you, with the agent, the mission and a summary.
- **Waiting for others:** requests addressed to someone else, what others owe you and expert reviews you asked for.

A decided request shows where it stands: Approved, Running, Done, Failed, Outcome unknown, Rejected, Expired or Cancelled. Where a request may be decided on the phone, swipe it to open the decision sheet with its check code; the swipe never decides by itself. A request decided only in the web app says "Decide in the web app". In **Notices**, swipe a notice to dismiss it; **Undo** brings it back for five seconds.

The Action Center shows what waits for you and what was decided recently, with the risk, who asked and when. Open a request to see what will happen. Where a request may be decided on the phone, **Approve** and **Reject** open the confirm sheet, which shows what you are approving; high and critical requests ask for your fingerprint or screen lock first. Each decision is tied to what you saw: if the request changed after you opened it, the phone says "This request changed" and shows it again. Requests about money, contracts, outside sharing, expert reviews, waivers, a model comparison or an accountant package are decided in the web app only, and approvals are never decided without a connection.

**Edit an e-mail before approving it (v4.120.0).** A waiting e-mail (outreach, a support reply, a reply from your own mailbox, a meeting recap or an e-mail you asked for) shows its draft: To, From, the subject and the text. **Edit** opens the subject and the text with a character count; the recipient, the sender and an outreach e-mail's unsubscribe line stay as they are. **Save** keeps your change and gives the request a new check code, so your next Approve is tied to the text you saved. The changes are listed newest first; open one to see the text before and after. Editing needs a connection: without one, Edit and Save are off and the text you typed stays on the screen. See "Edit an e-mail before you approve it" under The Approval Flow.

### Chat, attachments and sharing

- **Chat** speaks as your workspace's persona and shows what each request did: its steps, a mission it opened, an approval it waits for. Such an approval can be decided right in the chat, with the same confirm sheet and checks as the Approvals tab. The conversation keeps up live, and your earlier conversations are listed. A long press on a reply offers **Not what I meant**.
- **Report this answer (5.3.0).** Long-press an AI answer in chat, in the voice transcript or in a conversation with an agent or a mission, or tap the flag under it, and choose **Report this answer**: harmful or offensive, wrong, or other, with an optional note. The report stays on your own installation and the workspace owner sees it; the same answer is reported only once. The owner reads the reports under **Reported answers** in the conversations list of the Chat tab.
- **Hold to talk:** the microphone beside the message box puts your words into the box, so you can check them before you press **Send**.
- **Attach a document:** before anything is uploaded the phone asks where it goes: **Workspace documents** (as on the web), one venture, or **Only me**. Older Office files (.doc, .xls, .ppt) are refused; save them in the newer format first. A picture of a bill or a receipt can go to your own financial documents when your plan includes Financial Administration (owner accounts).
- **Share into ErezAgent** from any Android app: choose ErezAgent in that app's Share menu for a text, a link, a document or a picture. The chat opens with it, and nothing is sent until you press a button. Something shared while you are signed out is not kept.

### Voice

- **The Voice tab:** press **Start** and talk. ErezAgent hears when you pause, answers aloud in your assistant's voice and listens again. Anything that would change something is read back first and waits for your yes: say "yes" or press **Yes** (see Voice: what is read back and how to confirm). **Interrupt** stops the answer at once and **Mute** turns the microphone off. An on-screen conversation ends after two minutes without speech. **Brief me** speaks your day.
- A notice that arrives during a conversation is spoken only while ErezAgent is listening and you are not talking, and never during your quiet hours or a focus period.
- **Live voice conversation:** when an owner has switched it on, the Voice tab hears you as you speak and you can interrupt the answer by talking (see Live voice conversation). To turn it off for yourself, open More > Settings. When it cannot start, the app says why and works as described above.
- **Meetings:** Today and Meetings have **New meeting** for arranging a Google Meet in your own words, and a **Join** button for each Google Meet meeting.
- **Keep the conversation going with the screen off (Android).** A conversation normally ends when you leave the app or the screen turns off. To keep it going, open Settings, **Voice conversation**, and choose **On** for **Keep the conversation going when the screen is off**. A short explanation appears; press **Continue** and allow the microphone and notifications when the phone asks. While a conversation runs with the screen off, a notification "ErezAgent is listening" shows what it is doing (Listening, Thinking, Speaking, On hold) with **Stop** and **Mute**. A phone call puts the conversation on hold and it continues afterwards. It ends when you press **End** or **Stop**, after two minutes without speech, when another app starts playing sound, when your headset is disconnected, when you close the app or sign out, and after the time limit you chose (**No limit** unless you choose 10, 30 or 60 minutes). While the phone is locked, ErezAgent answers what you just asked; other updates are named only by their kind, such as "You have a reminder", unless you chose to show titles. Your voice is turned into text by your ErezAgent server and is not kept on the phone.

### More and Settings

- **More** shows who is signed in and whether focus is on, your own pages under **My day**, and the business pages of your role: **Missions**, **Agents**, **Ventures**, **Dashboards**, **Notices**, **Board reviews**, **Security findings**, **Customers**, **System health** (owner) and **Prepared for you** (owners and operators), then **Videos** and **Settings**. A mission shows its state (since v4.118.0 in words: in progress, waiting, blocked or completed), progress, steps, requirements and the approvals that wait; an agent shows its role, department, model, daily token limit and recent work (both read only). A venture shows its stage, its health reading and what needs you, and a tap opens its Business Pulse. **Notices** lists what needs your attention, the urgent ones first; owners and operators can dismiss an item.
- **Board reviews** (v4.120.0) lists what the Executive Board reviewed and left for a decision: why the Board met, in the language of the phone, and its recommendations with the expected value, the assumption and how it is measured. The owner decides with **Accept**, **Defer** or **Dismiss** after a confirmation; others can read. A review the system closed says why (its reason no longer applies, a newer review replaced it, or 14 days passed without a decision).
- **Security findings** (v4.120.0) lists what the security scans found, open ones first, with where it is, what it is and what to do. To mark a finding resolved, open Security in the web app.
- **Customers** (v4.120.0) has three lists: **Customers** (search by name or domain; a customer shows its contacts, open items, its timeline and a brief you can prepare), **Leads** (when your plan includes the revenue pipeline) and **Cases** (open support cases, which open the incident screen). On a lead, **Reply** drafts an e-mail to the lead and opens its approval; nothing is sent until you approve it, and you can edit the draft first.
- **Website requests and demo bookings (5.3.0).** A new request from your website's forms (a demo, early access, a partnership or a license) sends a notification that names the kind of request, never the visitor, with **Review** and **Reply**. **Customers > Leads > Website requests** lists the requests with a filter by form, each with the visitor's message, the page they came from and its stage: new, replied, meeting booked or closed. On a request, write the reply yourself or ask for a draft, which is written in the visitor's language; edit it, look at the preview and press **Send for approval**. Nothing is sent until the approval is decided. Owners and operators change the status, the notes and the next step; observers read. **Book a meeting** offers the venture's meeting types and free times for the next 14 days and creates the appointment; the invitation e-mail waits for its own approval. A repeat request from the same address within a day stays on the same lead and does not notify again.
- **Workforce and missions (5.3.0).** **Workforce** shows your agents live and by department, and for a stuck item what it waits for (an approval, a failed run, a blocked mission, a person, or that it is overdue). On an agent's page, **Talk** opens a conversation with that agent and **Give work** hands it a task through the same confirmation as chat; owners and operators can also give work to a department, which goes to its lead agent (or you choose one of its agents). The agent's page says why its model was chosen. **Missions** can be filtered by state and searched; a mission opens on **Overview**, **Steps**, **Evidence**, **Costs** (from recorded costs; "No cost recorded yet" before the first) and **Conversation**, where you can add an instruction. The owner can **Pause** an active or blocked mission and **Resume** a paused one after confirming with the phone's screen lock; cancelling, deleting and raising a budget stay in the web app.
- **Money (5.3.0).** Revenue (last 30 days, ARR, open deals, weighted pipeline), AI spend and savings. Estimated, projected and verified savings are three separate figures and are never added together; with a venture chosen, revenue says it is not shown per venture. The owner sees personal finances in a card of their own when the plan includes Financial Administration.
- **Recovery (5.3.0, system administrator of the installation).** Whether the business is protected (Protected, At risk or Not protected), when it was checked, the last off-device copy, the last restore test and the checks. Anyone else is told who manages recovery. Changes are made in the web app.
- **Categories, favorites and search (5.3.0).** More is arranged in **My day**, **Work**, **Business**, **Assurance** and **App**, showing only what your role may open. A long press on a page adds it to your favorites (up to six, shown at the top). **Search** finds pages, missions, agents, ventures, customers, leads and approvals that the phone has already loaded; it keeps nothing after you sign out.
- **Dismissing a customer finding (v5.0.0).** Owners and operators can dismiss an open finding on a customer's page, on the phone as on the web, saying why it needs no action; the same kind of finding is not raised again for that customer for 30 days.
- **Settings, Languages** has three lines: **Phone app language** (Same as the phone, English, עברית or العربية; it does not change the web app), **Language the assistant answers in** and **Language you speak**. Changing one changes only that one. When you switch the phone app to Hebrew or Arabic, the app restarts once (if it cannot, it asks you to close and reopen it) and every screen reads right to left, with dates, times and money written the way of that language.
- **Settings, Security** holds two-step sign-in: set it up, make new backup codes, or turn it off with your password and a code (see Two-step sign-in and backup codes). The phone stays signed in after each change.
- **Settings, Your phones** lists the phones that receive your notifications.
- Some things are shown only in the web app; the phone says "This is shown in the web app."

### Shortcuts, widgets and the Quick Settings tile (Android)

- Press and hold the ErezAgent icon to go straight to **Talk**, **Capture**, **Action Center**, **Search** or your first favorite page. When the app is locked it still asks for your fingerprint or screen lock first.
- Three home-screen widgets: the counts widget (approvals waiting, items due today), **Business glance** (approvals, blocked missions and urgent notices) and **Quick actions** (Talk, Capture, Action Center). Tap a number or a button to open its screen. They show numbers only, never names or titles, follow your appearance and show a dash after you sign out or when the app locks; a figure the server could not give is a dash, never 0.
- Add the **Talk** tile to the phone's Quick Settings to open the Voice tab with one tap; it starts nothing by itself.

### Venture staff on the phone

If you are a staff member of a venture, sign in with the same server address, username and password you use in the browser. The app opens your own tabs:

- **My Work**: the tasks that are yours. Tap a task to open it, then **Mark done** (or **Open again**). A step of a mission opens in the web app.
- **Records**: the records your role can see, by type. Open a record to see its stage and details, move it to another stage, edit the fields your role may edit, attach a file to a file field, add a task to it, and open its document checklists.
- **Calendar**: your coming appointments by day. **Book** adds one; open an appointment to move or cancel it, prepare a meeting brief, or draft the outcome from your notes and confirm it. When a booking, a move or a cancellation would e-mail someone outside your workspace, the app says it is waiting for approval: the invitation goes out once it is approved.
- **More**: **Tasks**, **Documents** (accept or reject what customers sent, with the reason the customer reads), **Incidents** (open one, resolve one with a note, and approve a low-risk runbook step exactly as it is shown, if your role allows it), **Dashboard** and **Settings**.

You see only the pages your role opens on your own ventures; if your role opens none yet, the app says so calmly. The screens refresh when you open them, when you pull down, when a notification arrives and every minute while you look at them. In **Settings** you choose the app's language, whether this phone gets your notifications (a task given to you, a task of yours that is overdue), your quiet hours and how often to be interrupted, and set up two-step sign-in. With two-step sign-in the phone keeps you signed in for up to 90 days; without it, 7 days. There is no chat, voice or approvals for staff on the phone.

**Your weather and voice.** In **Settings**, in the Appearance card (where staff also choose **Light**, **Dark** or **System**), **Your weather and voice** sets the city of your
weather (in your daily briefing and when you ask about the weather without naming a place) and the voice of the
assistant. They belong to you and follow you to every device; empty means the installation's standard city and voice.

## Voice: what is read back and how to confirm

A request that changes something, asked by voice, is read back before it runs. This applies to the voice window, the microphone in chat and in Agent Chat, a Telegram voice or video message, and hold-to-talk on the phone.

1. The assistant says what it heard, what it will do and what it will act on, for example: *I heard: "remind me tomorrow at 9 to call Dana". I will set a reminder. Say yes to confirm.*
2. Say "yes" (or "כן", or "نعم"), or press **Yes**, within ten minutes. A plain yes confirms. "Yes, but make it Friday" does not; say the whole request again.
3. Say anything else, or press **No**, and nothing changes.

Questions and summaries are answered at once. A spoken request that is very long is not shortened: you are asked to say it more briefly or type it. A yes confirms what was heard; it is not an approval, so a message to another person still waits on the Approvals page. One exception since v4.116.1: when you are an owner and say yes to a meeting the assistant just read back, the meeting is booked in the same step (see Arrange a Google Meet in your own words). Spoken notices follow your quiet hours and focus time, wait while you are speaking, and are in Hebrew for a Hebrew speaker and in Arabic for an Arabic speaker where your voice provider speaks Arabic.

**Voice answers start sooner.** On the phone and in the web voice panel the assistant starts speaking at the first sentence of its answer instead of waiting for the whole answer. If you interrupt while it is still thinking, the answer stops. A greeting or a thanks is answered at once.

**A mission you ask for starts at once.** When you ask for a mission by voice or in chat, you get an answer straight away; once the mission is approved it is planned in the background and you get a message when the plan is ready to review. The plan does not run until you approve it.

### Live voice conversation

With live voice conversation you talk without pressing a button: the assistant hears you as you speak, answers as soon as you pause, and you can interrupt it by talking. Changes are still read back and wait for your yes.

- **Who and where.** Owners and operators, in the web voice panel and on the phone. An owner switches it on for the workspace in Settings > **Voice interaction** > **Live voice conversation**. After that, each person can turn it off for themselves on the phone (More > Settings).
- **Start and end.** In the web voice panel choose **Start live voice conversation**; **End live voice conversation** stops it. A conversation lasts up to 15 minutes and ends after a minute of silence.
- **Falls back by itself.** When live voice conversation cannot start (it is switched off, not available for your voice provider or privacy settings, a daily voice limit is reached, or actions are paused) the app says why once and you hold the microphone to talk, as before.
- On a phone or browser without echo cancellation, the microphone pauses while the assistant speaks.
- Your speech goes to the voice provider set up for your installation, as recorded voice messages do.

## Routines

A routine is work that runs on a schedule, for example a weekly report every Monday at 9.

**Create one**

- In words: "create a routine every Monday at 9 to prepare the weekly report" / "צור שגרה כל יום שני ב-9 להכנת הדוח השבועי". If you leave out the time, it asks.
- Or in **Workflows**: create a workflow and set its **Schedule** (Every day, Every weekday, Every week on, Every month on day, or Custom), the **Time** and the **Time zone**. **It would run at** shows the next runs before you save. A routine can run at most every 15 minutes.

**Switch it on.** A new routine is saved switched off. An owner switches it on in the web app: Executive Office, Morning Briefing tab, **Routines**, **Switch on**, or by approving the request that waits on the Approvals page. Schedules saved in earlier versions show **Schedule not yet confirmed** and stay off until an owner switches them on.

**Each run asks.** By default every run waits for your approval ("Each run asks for your approval"). The approval lists every step with its exact values, the agent that does the work, how many retries are allowed and the undo workflow if there is one. A step that sends a message, asks for a signature or acts outside ErezAgent asks again with its exact content when it is reached. An owner can turn off the per-run question only for a routine made of internal steps (creating a task, a hand-off, a wait): clear **Requires owner approval to run** in the workflow's Settings, and the card then says "Internal steps only: runs without asking".

**Day to day**

- **Pause** stops the schedule; **Run now** asks for one run now, with the same approval. In chat: "pause the weekly report routine", "run the weekly report routine now", "show my routines".
- **Recent runs** shows each run (Starting, Running, Waiting for your approval, Finished, Stopped, Did not run, Missed) and the **tokens used**.
- **Missed runs are not made up.** If ErezAgent was off or paused when a run was due, it is recorded once as Missed and you are told; the next run happens at its normal time.
- **Editing switches it off.** Changing a routine's steps, schedule or settings withdraws approvals that were waiting and switches the routine off until an owner switches it on again, so what you approved is always what runs.
- **Results** are added to the conversation where you created the routine, or sent to you as a notice.

**Limits that protect you**

- **Tokens.** Each run, and all the work it starts, may use up to a token limit shown on the card (50,000 unless your administrator set another). Past it the run's work is stopped and you are told once.
- **Paused for a reason.** A routine is paused, with a notice, after three failed runs in a row, when the owner who switched it on no longer has an account, or when its schedule cannot be read. The card shows the reason.
- **Your plan** sets how many routines can be switched on at once (see Plan & Billing in Settings). At the limit, routines that are on keep running; a new one waits until you pause one, add "+10 routines" or move to a larger plan.

## What the assistant learned, and autonomy for internal work

**What the assistant learned from your edits** (Settings). When you keep changing drafts the same way, ErezAgent proposes a writing preference with the evidence ("in 5 of your last 6 edited drafts"). Nothing applies until an owner approves it under Self-Improvement. The card lists each preference as waiting, in use or revoked; **Revoke** puts things back as they were.

**Autonomy for internal work** (Autonomy Score page, owners). Drafts, lead scores and meeting briefs can run without an approval card once they have proved themselves:

1. Each internal action shows **Asks first** or **Runs without asking**, with its evidence (for example "10 of 10 approved runs").
2. When an action has 10 approved, completed runs in the last 90 days and none reversed, choose **Propose**.
3. Approve the proposal under **Self-Improvement** after its cooling period. Only then does the action run without asking.
4. **Ask again** returns one action to asking first; **Reset all** returns them all. Reversing a run of such an action also returns it to asking first at once.

Anything that reaches outside ErezAgent (mail, invitations, invoices, payments, posts, the browser) always asks, whatever the dial says.

## Connect your own mailbox, calendar and files

You can connect your own mailbox, calendar and files so the assistant can help with your mail, your meetings and your documents. These connections are yours alone: they are separate from the connections of the business, and only your own requests use them. No venture, agent or other account uses them, and no other account sees them, the workspace owner included.

**Who can connect (v4.120.1).** Every owner, operator and observer account connects its own. An owner and an operator can also have the assistant send a reply or add a meeting after they approve it. An observer account reads only: the assistant reads with its connections and does not send e-mail or add meetings for it.

**What you can connect**

| Kind | Connections |
|---|---|
| Mail | Gmail, Outlook mail, or any other mailbox that offers IMAP (**Other mailbox (IMAP)**) |
| Calendar | Google Calendar, Outlook calendar |
| Files | Google Drive, OneDrive |

Outlook mail, Outlook calendar and OneDrive work with a Microsoft work or school account and, when your administrator allowed it, with a personal Outlook.com account. An entry that says **Not set up on this installation** needs your administrator to register the provider's application first.

**Connect**

1. Open **Connectors**. The first section of the Credentials tab is **Only me -- my personal assistant**. The same list is in **Settings**, **My own mailbox, calendar and files**.
2. Choose **Connect** next to Gmail, Google Calendar, Google Drive, Outlook mail, Outlook calendar or OneDrive, and approve on the provider's sign-in page. ErezAgent asks only for what that one connection uses: reading your mail and sending the messages you approve; reading your calendar; reading your files. Each entry says what the assistant can read: for mail, your recent messages and which need a reply; for a calendar, your events and free and busy times (it adds meetings only after you choose **Allow adding meetings**, below); for files, the text of one document at a time that you ask about (it cannot create, change or delete files).
3. Reading also needs the consent to AI analysis (Settings, Data & Privacy), which the workspace owner grants. Until then nothing is read. Reading uses the AI providers chosen by your workspace owner.

You can also start from a connector's own card: when you press **Connect** on Gmail, Google Calendar, Google Drive or Outlook, the **Scope** list offers **Only me (my personal assistant)** beside the whole workspace and each venture. For Outlook you choose mail, calendar or both, and the sign-in page opens once for each. For an operator or observer account, **Only me** is the scope that is offered.

**Connect another mailbox (IMAP)**

Use this for a mailbox that is not Gmail or Outlook, or when you prefer to sign in with an app password.

1. Under **Only me**, next to **Other mailbox (IMAP)**, choose **Set up**.
2. Enter your **E-mail address**, the **Password or app password**, and the **Incoming mail server (IMAP)** of your provider; the port is 993. Fill in **User name** only when it is not your e-mail address. Many providers need an app password instead of your normal password: create one in your mail account's security settings and paste it here.
3. To let the assistant send the messages you approve, fill in **Sending (optional)**: the **Outgoing mail server (SMTP)** and its port, 465 or 587. Leave this part empty and the assistant reads only.
4. Choose **Connect mailbox**. ErezAgent signs in to the mail server first and saves the connection only when the sign-in worked. If it did not, the form says why, for example that the server refused the sign-in or that the server address cannot be used.

Good to know about a mailbox connected this way:

- Only secure connections are used, and only the public address of a mail provider is accepted.
- The assistant never changes anything in the mailbox: reading does not mark a message as read, and nothing is moved or deleted.
- A message the assistant sends for you may not appear in your Sent folder. Most providers file it there themselves; some do not.
- You can connect one mailbox this way. Connecting again replaces it. **Change settings** opens the form again.
- It has no calendar and no files; connect those separately.

**Several connections of one kind.** You can connect more than one mailbox, calendar or file store. One of each kind is marked **In use**: that is the one the assistant reads and sends from. The first you connect is in use; choose **Use this one** on another to switch. A reply or a meeting that already waits for your approval still goes from the connection it was prepared with. If that mailbox was disconnected in the meantime, the message is not sent and you are asked to prepare it again.

**What is read, and what is kept.** Mail, events and documents are read live when you ask, shown to you in the conversation and not stored: no message, event or document text is saved or added to memory. Text that arrives from outside is treated as information only; it cannot make the assistant do anything.

**What you can ask**

| Ask | What happens |
|---|---|
| "what needs a reply?" | Your inbox sorted into needs a reply, waiting on someone else, and for information. |
| "when am I free for an hour this week?" | Free slots from all your calendars, inside working hours, in your time zone. |
| "reply to Dana's email that Sunday works" / "תענה למייל של דנה שאשלח ביום ראשון" | A reply is drafted in the same thread. The approval shows the recipient, the whole text and the message you are answering. It is sent from your mailbox once, after you approve. Since v4.118.0 this also works when you ask in the Executive Office chat or by voice. |
| "send an e-mail to dana@example.com saying ..." (v4.118.0) | A new e-mail is written from your words. The approval shows from, to, subject and the whole message. It is sent once, after you approve: from your own mailbox when it may send, otherwise from the business e-mail connection (the card then says "Sent through:" with the connection's name). |
| "prepare me for my meeting with Dana" / "תכין אותי לפגישה עם דנה" | A brief: the meeting, your open commitments with those people and recent mail with them, with what you may want to prepare and decide. Each part is marked verified, inferred or missing. Nothing is stored. |
| "memo for the Dana meeting: ..." | Your notes become a summary, decisions and action items, as proposals. Nothing is saved until you confirm. |
| "send the recap of today's meeting: ..." / "תשלח את הסיכום של הפגישה של היום" | The recap you wrote goes to the people on the calendar invitation, from your mailbox, after you approve. Put the recap text after the colon. |

Before a meeting with other people in the next day, you may get a heads-up offering the brief.

**Arrange a Google Meet in your own words**

Ask in chat, by voice, in Telegram or on the phone (**New meeting** on Today or Meetings): *"schedule a Meet with Dana tomorrow at 10"* / *"תקבע פגישת Meet עם דנה מחר ב-10"*.

1. **Which calendar.** When Dana is a customer of one of your ventures (found in the CRM), the meeting goes in that venture's calendar, so it shows in her history. When the meeting is for you, it goes on your own calendar, the one in use (Google or Outlook). When it is not clear which, the assistant asks you once.
2. **Who.** If you did not say Dana's address, the assistant looks for her among your customers and, once you allow it, in your Google Contacts. When several people match, or nobody does, it asks you. When a name is almost right (since v4.116.0) it asks *"Did you mean Dana Levi?"*, or lists up to three close names, from your customers, the people in your own open commitments and, if you allowed it, your Google Contacts; answer yes, a number, the name or no. Nothing is chosen for you.
3. **Check and approve.** Every question comes first. Then a spoken request is read back once, with the person's name, the calendar, the day and time, the Google Meet link and the address the invitation goes to, and waits for one yes. Since v4.116.1, when an owner says that yes, the meeting is booked at once: the approval is recorded with you as the person who approved it and appears in the history of Approvals, and the reply says "Booked" with the Meet link. In every other case the meeting, its Google Meet link and the invitation are created only after you approve it in Approvals: a typed request, a request by an operator, and a meeting that changed after it was read back.
4. **Details that are understood (v4.116.1).** An hour said in words ("at ten", "ten o'clock", "half past nine", "tomorrow morning at ten"). A first name alone, when it points at one person of the business; when several match you are asked which one, with a button per person, and a topic such as "from the kitchen quote" narrows the choice. A time that is taken, outside opening hours or too soon is said before the read-back, with up to three free times near it to tap. The meeting is titled with the person's name and linked to the customer's open deal when there is exactly one.

To let the assistant do this on your own calendar, open **Connectors**, **Only me** (or Settings, **My own mailbox, calendar and files**), and next to your Google Calendar or Outlook calendar choose:

- **Allow adding meetings** -- the assistant can add meetings you approve to your own calendar. The provider asks you to confirm once. Until you do, your calendar stays read only. Owner and operator accounts.
- **Allow finding people in my contacts** -- the assistant can look up a person's address in the contacts of the same account when you ask for a meeting. It only reads, only when you ask, and keeps nothing. On the phone this is under Meetings.

**The video link (v4.120.1).** A meeting on a Google calendar gets a Google Meet link. A meeting on an Outlook calendar gets a Teams link when your Microsoft account offers Teams meetings; the calendar's entry says whether a meeting the assistant adds gets a video link. When you ask for a link and your calendar cannot add one, the assistant tells you and still proposes the meeting without it.

**Join and reminders.** Today in the web app and on the phone, the Meetings screen and each appointment show a **Join** button for a Google Meet or Microsoft Teams meeting; it opens only real Google Meet and Teams links. A few minutes before each meeting you host, or added to your own calendar with the assistant, you get a reminder with the join link in the app, on your phone and in Telegram. Choose how early, or **No reminder**, under **Reminder before a meeting** in Settings > Assistant on the web or Settings > Notifications on the phone; the default is ten minutes. Quiet hours and focus time are respected.

**What each entry can show**

- **Connected as** your address, and **In use** or **Use this one**.
- **Reading only**: sending was not allowed when you connected, so replies and recaps cannot be sent. Choose **Reconnect** and allow sending. For a mailbox connected by IMAP: sending is not set up; open **Change settings** and add the outgoing mail server.
- **The connection expired or was refused. Reconnect it.**
- **Not set up on this installation**: your administrator has not registered this provider yet.
- For an observer account: a line that says the account reads only.

**Disconnect.** **Disconnect** deletes the stored sign-in details here. What happens at the provider depends on the provider:

- **Google:** ErezAgent also asks Google to remove the access. If Google does not confirm, the message says so; to be sure, remove ErezAgent under Security, Third-party access in your Google account.
- **Microsoft:** the access is removed here. To also remove the permission at Microsoft, open your Microsoft account, then Privacy, then Apps and services, and remove ErezAgent there.
- **Other mailbox (IMAP):** the stored password is deleted. If you created an app password for it, remove it in your mail account's security settings.

When you disconnect the connection that was in use, the one you connected earliest of the same kind takes its place.

Approvals for anything sent from your own mailbox are shown to you alone and can be decided only by you, in the web app. This is so for an operator's own mailbox too: nobody else, the workspace owner included, sees or decides it. Older versions saved the messages of the workspace's mail connection as shared memory; that has stopped, and what was saved is in the Privacy review for you to keep shared or make private.

## Personal skills (v5.1.0)

The assistant has skills that only you can use. They read what you give them in the conversation, store nothing, and
answer only you; nobody else in your workspace can run them or see their answers. Where your company's main market is
Israel, they include:

- **Career**: a CV in Hebrew, Arabic or English, the job market for your field, your LinkedIn profile, interview
  preparation, weighing an offer and negotiating salary, and unemployment benefit. The CV is shown only in the reply to
  you and is never saved to the workspace's documents.
- **Tax and benefits**: a salary tax reclaim check, an individual tax return guide and a National Insurance benefits
  guide, calculated from the dated reference figures and prepared for your accountant's review.
- **Work**: a check of your own employment contract and your rights at work, prepared for your lawyer's review.

Ask in your own words, for example "check my employment contract" or "help me write my CV".

## Your finances: documents, savings and your accountant

ErezAgent can keep your own invoices, receipts, bills and renewals in order, point out what costs more than it should, and help you ask a supplier for a better deal. It is yours alone: other accounts in your workspace, your businesses, the Executive Board and the agents never see it. It works for each business too, in the Finance Department (see the end of this section). It is part of every plan. Texts in English and Hebrew are read.

**Allow a mailbox.** Open **Executive Office**, **Personal Finances**, **Mailbox monitoring** and allow your mailbox. This uses your own mailbox, the one in use under **Connectors, Only me** (Gmail, Outlook mail or a mailbox connected by IMAP; since v4.120.1 the form shows which mailbox will be read), and your consent to AI analysis (Settings, Data & Privacy) must be on. Read the permission text and accept it. Then:

- ErezAgent looks at your mail only to find financial documents (invoices, receipts, bills, payment notices, renewals, credit notes) and keeps only those, with their original files. Every other message is looked at for that purpose alone: nothing of it is kept, logged or sent to a model.
- The permission is read only. ErezAgent cannot send, delete or change anything in your mailbox through it.
- You choose how far back to read; the default is 12 months. **Pause** stops reading until you resume; **Stop reading** ends it, deletes the stored access to the mailbox, and lets you choose whether to keep what was found or erase it. **Show the read log** lists what each pass looked at, as counts and reasons, never message text.
- If your mailbox connection is removed, reading waits and the card says so; connect the same account again to continue.

**Documents to check.** Each document shows what was read, with every field marked **read from the document**, **inferred** or **missing**. A document stays *to check* until you confirm it: open it, correct anything that is wrong, and choose **Confirm**, or **Reject** it. The original file is one click away. The same document arriving twice, by mail or by upload, is kept once. You can also **Upload** a document yourself, and import a bank or card statement (CSV or Excel) into your private ledger.

**Allocation number (v5.1.0).** On an Israeli tax invoice, the allocation number is read from the document with the other fields, and you can enter or correct its nine digits when you confirm the document. For a business, a check lists the invoices it received that need an allocation number and do not have one, with the VAT at stake until the supplier sends a corrected invoice.

**A document that belongs to a business.** If a document found in your own mailbox is really a business expense, choose **Move to a business**, pick the business, and approve. The approval shows exactly what will move; the document then appears in that business's records with its origin noted, and your private copy is marked as moved. ErezAgent may suggest it, and you can create a **sender rule** ("mail from this sender belongs to that business"), but a suggestion or a rule never moves anything by itself.

**What ErezAgent finds.** From your documents and statements ErezAgent builds a list of recurring expenses (subscriptions, bills, renewals, trials) with their price history, and shows findings with the evidence behind each: a price that went up, a possible duplicate charge, services that may overlap (always shown as *possible*, never as unnecessary), a renewal or trial that is coming up, and, only when you or a connector gave a usage figure, a service that is little used. Confirm or dismiss a recurring expense, and add a usage figure if you want an under-use check.

**Money found.** Open a finding to investigate it. You can look at researched alternatives: a price is shown only with its source and the date it was read, and anything unknown says so. Three figures stay apart and are never added together: the saving *expected* from an alternative, the saving *you recorded*, and the saving *confirmed by a later bill*. Only a later bill (or a credit note) counts as saved.

**Ask a supplier.** From a finding, choose a request: a discount, a refund, a cancellation, a downgrade, a change of plan or a price question. ErezAgent shows the recipient (taken from the supplier's own document) and the exact text, and nothing is sent until you approve that request in **Approvals**. Approving a recommendation does not send anything. A request is sent from your own mailbox exactly once; if the result is not known, it says so and is never sent again by itself. ErezAgent keeps a *waiting for* item, follows up if the supplier does not answer, and notices the supplier's reply. If a supplier only accepts a cancellation on its website, you can have ErezAgent prepare the steps for you to review and edit; each submit is its own approval, and browser tasks must be switched on (see **Settings, Browser tasks**).

**My Day, notices and chat.** A short money line (documents to check, open findings, renewals coming up) appears in **My Day** and the weekly review, and new findings are announced once, respecting your quiet hours; a notice never names a supplier or an amount. Ask in your own words: "what is waiting in my finances?", "confirm this invoice", "move this document to Acme" or "ask the supplier for a refund" (in Hebrew too: "מה ממתין בכספים שלי?", "אשר את החשבונית הזו"). A spoken request to a supplier is read back in full and waits for your yes. Approvals of a supplier request or a document move are decided in the web app.

**How long records are kept.** Financial originals and an accountant's sign-off are kept for 7 years unless you change it: **Settings**, **Data**, **How long financial records are kept** (a whole number of days from 365 to 36,500; Personal Finances links there). It is one setting for the whole workspace: it covers the personal documents of every owner and the records of every venture. Records are removed only after that period and never while open work still needs them. Ask your accountant what applies to you.

- **You are told first.** 30 days and 7 days before your first documents are removed, and once a month while removals continue, you get a notice with how many documents are due. Your personal documents are announced only to you; a venture's documents to the workspace owners.
- **Download first.** The same card lists what is due in the next 30 days and has **Download first**, a ZIP of those documents with their original files. Your personal archive holds only your own documents.
- **Keep something longer.** **Keep (hold)** next to a document, or **Hold all records of this venture**, stops their removal until you lift the hold. Every hold is in the audit log.
- **A shorter period starts with a week of counting.** After you shorten the period, nothing is removed for 7 days; the card shows until when.
- **A removed document does not come back by itself.** Mail monitoring skips it. If you add the same file by hand, you are told it was removed under your retention setting, and **Keep anyway** stores it again with a new period.

**For a business: Accounting & CPA Readiness and Cost review.** In **Finance Department**:

1. **Cost review** shows the same findings and savings for a business.
2. **Accounting & CPA Readiness**: start a **period** (a month, quarter, half year, year or your own dates). State what your accountant asks for under **Requirements** (they are shown as your statements, not as the platform's). The period shows a readiness summary that counts what is verified and what is open (never a score), with these lists: **Exceptions** (a payment with no document, a document with no payment, amounts that differ, a possible duplicate, a requirement not met), each of which can raise a task, be resolved, or be accepted or waived with a written reason; **Matches** (ErezAgent proposes which document belongs to which payment, and you confirm or reject; a match never confirms itself); and **Supplier bills**.
3. **Packages.** Issue a numbered package of the period; a newer package replaces the older one and the older one stays on record. **Acknowledge identifiers** for that package to let your accountant see names, tax numbers and the original documents (it applies to that package version only and cannot be taken back). **Download the ZIP** gives a ZIP with the records, a list of every file and a checksum for each; originals are included only after you acknowledged identifiers, and anything left out is listed. **Ask the accountant to review** sends that package version to the accountant you registered. The accountant's decision is recorded as theirs.
4. ErezAgent prepares the records; it does not say that the books meet any rule, it does not issue tax documents and it does not replace your accountant's judgment.

**If you are the accountant:** see **Reviewing for ErezAgent (outside experts)** below: you open the package's documents one at a time, with no download.

## Browser tasks, tool servers and Canva

- **Browser tasks** let ErezAgent work on a website that has no connection, on a browser profile of yours, with your approval for every task. They are off until an owner turns them on. See **Settings**, Browser tasks, for the steps. Ask in words with the word "browser": "use the browser to check my order status" / "השתמש בדפדפן ...". What is never done: payment sites, downloads and uploads, more than one submitting click in a task, and typing a password from anything but a saved secret.
- **MCP tool servers** connect outside tools. See **AI Resources**: a server's reading tools are allowed, a tool that may change something runs only if you ticked it in the server's **Tool policy**, and every call waits for approval.
- **Canva** creates and exports designs in your own Canva account, with one approval. See **Connectors**.

## Plan limits

The assistant, My Day, reminders, commitments, your own mail, calendar and Drive, the phone app, Telegram, voice, the autonomy dial and learned preferences are in every plan. Plans differ in routines switched on, browser tasks a month, MCP servers and whether Canva is included; the table is under Plan & Billing in the Settings section. Reaching a limit never stops what is running and never deletes anything: only something new waits, and the message tells you the limit, what you use now and how to get more.

The line that shows how much of a limit is used (routines, scheduled reports, data sources, MCP servers, browser tasks) is read again each time it is shown and right after you switch something on or off (since v4.118.0).

---

# 3. Command

This is where execution happens: missions are created, agents are dispatched, actions are approved, and runs are monitored.

## Command Center

**Route:** `/`

The live operations dashboard -- your starting point for "what is happening right now." Active missions, pending approvals, recent agent activity, and system alerts all surface here in a real-time feed.

### The 3D Organizational Brain

The centerpiece is a live digital twin of your organization. Each glowing sphere is a real agent, colored by department and clustered in 3D space by department; a sphere pulses faster and larger while its agent has active work. Solid lines are real relationships -- gold for "this agent owns an active mission," magenta for an active agent-to-agent delegation. Hover a sphere for a tooltip (name, role, department, status, trust level); scroll to zoom. Selecting a venture in the Venture Switcher filters the Brain to that venture's activity. An agent with a configured Persona shows its real display name and avatar here instead of the raw agent name -- kept in sync live, so approving a Persona change (Group 6) updates the Brain immediately.

Clicking a sphere opens an inspect panel in place (profile, current mission, a "Continue Conversation" link back to the Executive Office session driving it, recent delegation history) without leaving the page; "View Full Profile" jumps to the full Agent Workspace. A **2D toggle** switches to a classic canvas view with the same click-to-inspect behavior and a department legend.

A **Live Operations** panel (in the right-hand sidebar, shown on every page) shows who's executing right now and the most recent delegations -- both showing configured Persona names when present. The **Pending Approvals** panel has real Approve / Reject / Discuss buttons on each item; Discuss opens a quick chat with your chief of staff about that specific approval without leaving the page.

An **Assets** panel rolls up every project and venture you operate -- Operated, Healthy, Attention, real Cost, and real Value where attributable, next to Active Missions and Ventures.

**CEO view and agent counts (v4.118.0).** The six CEO view cards (revenue, customers, pipeline, security, team and operations), on Command Center and in the CEO Snapshot of the right-hand panel, read in your language, with amounts in your language's money format. A card shows "No data yet", "No payments recorded yet" or "No deals yet" when nothing is recorded, instead of a 0 with a red status, and it shows a change in percent only when there is a real earlier period to compare with. The header's "N ACTIVE / M TOTAL" counts the agents that are switched on, the same as the Agent Network.

## Launch Center

**Route:** `/launch`

The wizard for starting something new: a mission, a strategic initiative, a new venture, or a major project. Three tabs.

### Marketplace tab -- build a project in one click

Pick one of 8 pre-defined business application templates (SaaS CRM, Customer Portal, MSP Helpdesk, AI Agency Site, Course Platform, Newsletter Manager, Marketing Site, Internal Tool) and the Project Builder Agent generates and scaffolds a complete codebase through a 5-step build flow that ends at "Ready for deployment"; a deploy then waits for your approval. The result appears in Projects (Group 12).

### Launch Wizard tab -- 3 steps

**Step 1 -- choose your goal type** from 17 blueprints (SaaS Product, Consulting Business, AI Startup, E-commerce/DTC, Marketplace/Platform, Content Creator, Education Business, Newsletter/Media, Creative Agency, Open Source Project, Web3/Crypto, Game Studio, Research/Think Tank, Investment Office, Cloud Engineering, Personal OS, or Custom). Each provisions a matching set of executive/specialist agents and 3-4 missions.

**Step 2 -- configure**: name your goal, set an optional revenue target, choose a timeline (3/6/12/24 months). A live preview shows exactly what will be created.

**Step 3 -- provision**: an animated log shows each resource being created, followed by your agent grid, mission list, success metrics, and a banner suggesting which connectors to set up next.

After provisioning, your missions appear in Mission Control, your goal in the Outcome Engine, and your agents are ready to receive commands.

### Orchestrator tab -- idea to live product

Turns a single idea into a live, running product through a tracked 9-step sequence: Brand (name, slogan, palette, landing copy, SEO keywords), Scaffold, Deploy (approval-gated -- once approved, the system deploys to your infrastructure and the live URL is stored automatically), DNS (approval-gated domain routing), Payment (approval-gated processor activation), Email, Analytics, Revenue, and Outcome linkage.

Start it from the command bar directly ("launch a SaaS for apartment property management") -- the intent is detected, a venture is created, and the orchestrator starts in one message (the answer lists the steps that run, and its **View Launch Sequence** button opens this tab) -- or from the **Start Launch Sequence** form on this tab, where you also choose a **Build Engine** (Auto, or a specific model for frontend/full-stack work) that stays consistent for that venture's future build/fix work.

**Deployment Provider (v4.58.0):** the launch form also has a real, explicit **Deployment Provider** choice -- Local, Vercel, Railway, Fly.io, or Hetzner (SSH) -- defaulting to Local. Choosing Railway or Fly.io reveals an optional Custom Domain field with a DNS mode of Automated or "I'll configure DNS myself"; in manual mode, you confirm once you've added the DNS records shown to you.

Once running, approve each gate as it reaches Approvals and watch step progress update live. If a step fails partway through, the **Saga Rollback Engine** automatically reverses completed steps in reverse order to clean up orphaned infrastructure (for example, deleting an orphaned server if DNS setup then fails), retrying each step up to 3 times before rolling back. If a rollback step itself fails, the resource is recorded as dangling and an Attention Feed alert lets you resolve it manually.

## Agent Network

**Route:** `/agents`

**Live operations (v5.1.0).** The page opens on **Live operations**, a live view of your company. Your departments sit around the center; select one to see its agents, and select an agent to see the skills it holds, each marked as reading, changing data or acting outside, and whether it works only in one market. Each department and agent shows what it is working on right now: running missions and their steps, open tasks (an agent's or a person's), runs in progress, approvals waiting and work waiting for a person, plus what failed in the last day. An agent with nothing to do shows as idle. Every item opens its own page.

- **Where it is stuck** highlights departments with approvals waiting, overdue tasks, failed runs, blocked missions or a budget overrun.
- **Setup health** lists agents with no skills, skills no agent holds, and skills that do not apply to your market, with a link to set the market.
- **Filters**: choose a venture or a project, or all of them. A venture's work never appears under another venture, and your personal assistant work is not shown. Observers can look but not act.
- The view updates by itself as work moves. On the phone, **More > Agents > Live operations** shows the same as a list, filtered by venture.

**Organization chart.** The second tab (`/agents?view=org`) is a centered department tree of your specialized agent workforce. Executives sit at the top; each department branches below in its own color, with team members rolled into avatar stacks. A gold crown badge marks a department's real, admin-declared head. An agent with a configured Persona shows its real avatar (a corner badge on its department icon, or in place of initials in a team stack) instead of just initials, shown only when one is configured. Since v4.118.0 the counters above the tree include **Disabled** (agents that are switched off), so Total is Idle plus Active plus Disabled, and the inspector's skill list shows "Loading..." until the skills arrive and "The skills could not be loaded right now." if they cannot be read, never "no skills" for an agent that has them. Clicking an agent opens an in-place inspector (Persona header when configured, status, role, trust level, skill count, performance tier, a "Set as Department Head" control) without leaving the page. Search by name/role and filter by department, status, or tier.

**Your own workforce settings (v4.88.0):** the core agents are shared starting points, but each organization has its own settings for them -- enabled or not, status, daily token budget, default model, an optional prompt override and department. Changing them affects only your organization, never another one on the same installation, and is owner-only. In the agent's **Settings** dialog, tick **No limit** to remove the daily token budget, and use the checkbox to remove a custom prompt override and go back to the template instructions (both ask you to confirm). Removing an agent from a department takes effect for your organization only. A prompt or permission change still goes through an approved improvement proposal.

**Agent Workspace** (click "View Full Profile") shows per-agent detail: role, model assignment, daily token budget, trust score, execution history, skill invocations, and prompt-version history with rollback controls.

## Live Task Runs

*(Formerly "Agent Tasks" -- renamed v4.46.0 for clarity.)*

**Route:** `/agent-tasks`

Give an agent a task in plain words and the agent plans it into steps.

- **Safe steps run through the agent**, one after another, and each keeps its real output (for example the drafted email). Later steps are given the results of the earlier ones.
- **A step that sends, publishes or changes something needs your approval**; the plan's own "safe" label does not skip this. When a connector is authorized for it (for example a connected email account), the step becomes an approval. An email shows its recipient, subject and text, and goes to an address you wrote in the task. When no connector is authorized, the step is shown as **Blocked** with the reason, and nothing is asked of you.
- **After you decide**, the run shows the outcome of each approved step: done, failed or rejected.

Executing a task waits for its result, which takes a few minutes when the plan has several steps; the screen waits up to 20 minutes and the run carries on even if you leave the page (open the agent's recent runs to see it). Recent runs of the selected agent are listed beside the form with their status, tokens and estimated cost (the total of the model calls the run made).

## Mission Control

**Route:** `/missions`

The master list of active and completed missions -- a mission is a multi-step objective with assigned agents, a defined goal, a budget, and measurable success criteria.

**Continue Conversation:** every mission card created from an Executive Office chat has a button to reopen that exact conversation with full history.

**Lifecycle controls (v4.46.0):** an active mission's card now has real **Pause** and **Cancel** buttons; a paused mission shows **Resume**. A mission stalled at the planning stage (rare, when the AI's own plan validation fails) shows a **Replan** button to retry. These call the same real backend endpoints Executive Office already used for its own mission actions -- now reachable from Mission Control directly. **Since v4.49.0**, pausing a mission (or the platform-wide emergency kill switch) also holds back its Launch Orchestrator steps (deploy/DNS/payment), its customer-support auto-reply emails, and its appointment reminders -- not just new step dispatch and already-approved actions.

**Owner-only (v4.87.0):** Cancel and delete on a mission are owner-only; operators see them disabled with an "Owner role required" tooltip. Pause and Resume are unchanged.

**Practice, required steps and expert review (v4.100.0):** a mission card shows the professional practice chosen for its work (for example threat modeling for a sign-in change), the number of required steps still open and the state of any expert review; the mobile app also shows "k of n steps done" (waived steps counted apart) and up to two open step titles. **Practice** opens the reasoning: why it was chosen, what the choice rests on (inputs that were observed, assumed or missing, never a score) and each required step. An owner or operator completes a step from the panel by letting ErezAgent look for the record itself (a document, a passing test run, a finished scan on unchanged code, a browser scan of the required routes, a release certification for the current code, a threat model with content, a person's approval or a decision record); a typed claim is refused with the reason. A work item can select up to five practices. Only the owner can waive a step, in the web app, with a written reason of at least 10 characters that stays on the step. While a blocking step has no evidence, publishing, sending, committing, deploying and a project's acceptance wait and the message names the step; ordinary work and the work that produces the evidence are never held back. With no project or mission, a practice stays guidance. The **Expert review** panel shows a review only when a person was asked for one and a record exists, and lets you request one. **Tasks** lists the mission's tasks: the owner can run an open agent task there and read the agent's result and completion time, and the owner or an operator can **Record how it ended** (accepted the first time, accepted after rework, rejected, abandoned), which feeds the practice results; a model's own report never counts. For finance and legal work, a venture spend, committing a Decision Lab option and sending a contract for signature are held while the task they belong to has an open required step; voiding or crediting an invoice and changing the billing method are held only if a task, mission or project was linked to them.

**Status rules (v4.99.0):** a cancelled mission cannot be resumed or advanced, and a completed mission cannot be cancelled, resumed or paused; the screen shows the reason. Cancelling a mission that has a live outside order does not cancel the order: it is kept and an Attention item asks you to decide, and the cancel message says how much was kept open. Every mission card has an **Outside work** button that lists the engagements linked to the mission (title, status and due date only). Blocked missions appear in the morning briefing.

**A mission that writes to a customer, and how a mission ends (v4.116.1):** when a mission's plan includes writing to a customer, the mission prepares the e-mail to the customer of its deal and you see the whole message as one approval; nothing is sent before you approve it, and the mission shows it as sent afterwards. When every step of the plan is done the mission is shown as completed. When a required step still needs its evidence the mission says so and stays below 100%. A mission whose plan failed is shown as blocked until a new plan runs.

**The mission's real stage and the steps the agents ran (v4.118.0):** a mission card shows its stage in words (in progress, waiting, blocked, completed) on the web and on the phone, instead of "N/A". The **Tasks** panel has a **Steps the agents ran** section that lists each step of the mission's latest plan with its status; **Show what this step produced** opens the step's result. A mission whose work ran as plan steps no longer says it has no tasks.

**Pause genuinely stops it:** no new step starts, and any action already approved for that mission but not yet run stays on hold until you hit Resume -- Resume picks everything back up, including whatever was waiting.

**A mission has a real owner from creation.** Every new mission is assigned to a matching executive or specialist agent (a product idea to the CPO, a technical goal to the CTO, and so on, falling back to the CEO for anything ambiguous). That agent posts a kickoff message with concrete first steps into the same conversation, then runs a real plan through planning to execution to completion -- its stage and progress bar advance as steps complete, and anything with real risk stops for your approval exactly as it always does. Agents can hand work to each other for real mid-mission; the receiving agent's work shows up in the same mission.

### From a customer's requirements document to a delivered solution

If a customer sends you a requirements document, attach it in Executive Office chat and choose **Start Customer Solution**. This opens a **Requirements** panel (also reachable from the mission's card) with four tabs:

- **Requirements** -- every extracted requirement, tagged as explicit, inferred, a recommendation, an assumption, an open question, a conflict, or out of scope. Approve, reject, or amend each one; nothing is treated as agreed-upon until you say so. A requirement that touches something security-sensitive (authentication, admin surfaces, credentials, debug endpoints, encryption, PII, payment data) is automatically flagged here so it gets a closer look during review.
- **Coverage & Feasibility** -- gaps, contradictions, duplicates, and the systems involved, with a prioritized list of clarification questions ranked by how much the answer would change the plan. Re-run any time.
- **Blueprint** -- once you've approved at least one requirement, **Generate blueprint** turns your approved requirements and the coverage analysis into a structured technical plan: architecture, security model, deployment plan, test strategy, and open decisions. Submit it for board review, and once approved a real Approval request appears on the Approvals page like any other decision. Approving moves the mission into delivery; rejecting sends it back to draft with the board's concerns attached.
- **Business Twin** -- when what the customer asked for is mostly about how their business runs (stages, documents, roles, portal pages), **Propose a Business Twin** builds a proposed model from your approved requirements, with each requirement sorted by what it takes to deliver: **A** already supported or configurable, **B** covered by a template, **C** an extension of an existing capability, **D** new development. Review it in Build My Business exactly like a model built from documents (same preview, approval and rollback). If every approved requirement is A or B, delivery is configuration only and no standalone application is generated; the Blueprint tab points you to the Twin instead. If some requirements need new development, the blueprint covers only those. Requirements not yet classified are classified when you propose; until every approved requirement is classified, the Blueprint tab works as before.

Once the blueprint is approved, a **Build Engine** selector appears next to Scaffold/retry: leave it on Auto or choose a specific model for frontend/full-stack work -- the same choice persists for future fixes on that project. The delivery team can assemble automatically (a project-scoped specialist agent, or a new connector for a system nothing already talks to) but only ever from capabilities already approved elsewhere in the app; anything genuinely new (like a drafted connector) still needs a person to review and switch on. If the customer already has an approved brand identity, design work uses their real colors and assets automatically.

**Android delivery:** ask directly in chat ("build an Android app for Acme Corp that lets staff photograph receipts"; in Hebrew, for example "לבנות אפליקציית Android עבור הלקוח דנה" -- say "customer" or "client", לקוח, or write the customer's name in Latin letters so the request is recognized at once) and the same requirements-to-blueprint pipeline runs, except the Blueprint step is where the real architecture decision happens -- React Native + Expo is the framework this version builds, and the Blueprint reports honestly when an ask needs something this version can't build yet. Once approved, Scaffold/retry generates a real Expo/React Native project (Expo SDK 58, React Native 0.88, React 19; the app runs on Android 7.0+, and its iOS floor is 16.4 if you build it for iOS yourself), and the Customer Asset tab (Projects, Group 12) gains Android-specific evidence: a real signed build (upload a signing keystore, owner-only), real headless-emulator verification including scriptable interaction flows where a requirement names one, an honest store-readiness checklist, and a governed store-submission handoff (approval creates a real record; actual Play Store submission stays a manual, recorded step).

### After delivery: deploy, accept, maintain

Once a project built for a customer solution is running, its **Customer Asset** tab (Projects, Group 12) covers real deployment (an SSH Deploy Target connector, or a Docker export / Kubernetes manifest to run yourself), a live count of how many approved requirements have real passing test evidence, and **Formal Acceptance** -- a checklist built from what you've already approved plus a real security-certification check and, since v4.101.0, the project's quality assessment (Product Assurance > Readiness); Accept only succeeds if every requirement shows real passing evidence and neither the security check nor the quality assessment has an open check, otherwise it asks for an explicit, recorded owner-only waiver with a written reason. **Since v4.49.0**, a certification with open high-severity findings shows as its own distinct "needs owner review" result -- never silently treated as passing -- so it always requires that explicit waiver rather than an unattended pass. If a scanner itself fails to run, certification is blocked with an honest "scan incomplete" reason instead of reading as a clean result. A change request against this project marks the affected requirement's acceptance evidence stale until it's re-verified, so a change never leaves outdated "passed" evidence looking current.

## Action Center

**Route:** `/actions`

A live feed of high-risk agent actions awaiting your approval before they execute (send an email, publish content, make a financial transaction, deploy code). Each shows its risk level, requesting agent, and exactly what it will do. Check this multiple times a day -- an unapproved queue blocks agents from finishing work. Actions rated Medium risk or above always need your explicit approval; Low-risk actions are approved automatically and logged.

**Real edit persistence (v4.46.0):** the pencil icon on any pending action now saves your edited summary to the server -- an edit sticks across a refresh instead of reverting.

## Autonomy Policy Console

*(Formerly "Execution Hub" -- renamed v4.46.0 to describe what it actually controls: how much autonomy agents have, not a generic run monitor. For an agent's own task runs, see Live Task Runs above.)*

**Route:** `/execution`

The monitoring dashboard for autonomy tiers and execution policy across your workforce.

**When it is not known whether something happened (v4.107.0):** if an outside service gave no clear answer after ErezAgent sent it a request (a network cut at the wrong moment, for example), the run is shown with **Whether this happened is unknown** instead of being tried again. Check the outside system (your mailbox, the payment provider, the calendar), write what you checked, and choose **It happened** or **It did not happen**. Nothing is sent again from that panel, so the same e-mail or charge cannot go out twice. A run that was started again later (after a pause, for example) checks its conditions and safety gates again before it acts.

### Autonomy tiers

Every governed action carries a default autonomy tier, which a policy can override:

| Tier | Behavior | Use when |
|---|---|---|
| **T0** | Executes immediately, no human involved | Low-risk, trusted, reversible |
| **T1** | Needs your approval; 48h window (a trusted agent's window is longer, an unreliable one's shorter); the run waits until you decide | Medium-risk |
| **T2** | Same approval and window as T1; used for actions that must always be gated, and an action rated high or critical risk is never run below it | High-risk |
| **T3** | Never autonomous, always rejected | Critical |

Four tabs: **Live Runs** shows every execution run, most recent first, with gated runs at the top carrying real Approve/Reject buttons; a completed run with a declared rollback action can be rolled back with one click, creating a compensating run of its own. **Action Registry** is a searchable catalog of the built-in action set across categories like email, content, CRM, calendar, sales, legal, finance, research, engineering, outreach, and analytics -- each showing its risk level, default tier, whether a rollback is declared, and estimated cost. **Autonomy Policies** is where you set tier overrides by glob pattern (department-scoped or global) -- a handful of global policies (contract.*, payment.*, code.deploy, code.commit, content.delete) ship by default and set those actions to synchronous approval (T2), and an action rated high or critical risk is never run below T2 whatever a policy says. Only the owner can change or delete a policy. **Analytics** shows total runs, success rate, spend, and a breakdown by status and tier.

Every state transition writes to an immutable execution audit log -- submitted, gated, approved, rejected, started, succeeded, failed, rolled back, cancelled -- with the acting agent or user recorded. It cannot be edited or deleted through any endpoint.

## Capability Engine

**Route:** `/capability-engine`

Three tabs. **Connectors** is the marketplace for external integrations -- search the connector catalog and activate a connector, with Marketplace, Active, Capability Gaps and Registered Actions views. **Capability Registry** governs the AI tools, APIs, and MCP servers your organization owns or is acquiring (Catalog, Find by Need, Readiness and Add Capability views): each moves through an 8-stage lifecycle from discovery to active use, and the Catalog shows its maturity stage, which departments use it, and its performance metrics. Moving a capability to its next stage is an owner action and is checked: a recorded evaluation score of 60 or more to recommend, a recorded recommendation, the owner's approval (the Approve button at the approval stage), a configured integration, a healthy health check and written usage and ROI notes. When a check is not met the screen lists what is missing. Configure records an evaluation and can return a capability to discovery. A weekly review re-runs the health check on deployed capabilities and tells you when one stops responding. The third tab, **External work** (v4.99.0), is described below.

Use Connectors when you want to extend what agents can reach (a web search tool, a GitHub integration, digital signatures, video generation, and dozens more categories). Use the Registry to see what's already available -- and to register a new capability -- before acquiring something new; the board also checks this automatically before generating a capability-gap recommendation, so you're never asked to buy something you already own.

**Readiness (v4.59.0):** a sub-tab under Capability Registry. Type in what you need and get back a real, evidence-based answer -- OPERATIONAL, CONFIGURED but not yet connected, DISABLED, UNAVAILABLE, and a few states in between -- backed by the actual connector, skill, agent, and capability records behind it, never a guess. Enter a mission ID to see that mission's real recorded capability dependencies, with each one's freshness -- if a dependency hasn't been re-verified recently, it's flagged instead of assumed current. Mission planning now uses this same check automatically: a mission step that needs something not actually available is flagged with what's missing before the mission runs, not after.

**Capability Gaps (v4.99.0):** a gap is a need nothing available can serve. Every gap shows one of eight statuses -- Detected, Recommendation pending, Board review, Approved, Acquiring, Monitoring, Resolved, Dismissed -- with its venture and project, and counts as open until it is resolved or dismissed. A recurring need is one gap. The owner resolves, dismisses or approves a gap (dismissing asks for a reason); the screen has no notes field (an operator can add notes through the API), and the buttons are shown disabled with "Owner role required" for everyone else. Activating a connector closes the gaps that were waiting for it.

**Ways to close this gap:** open this list on a gap card to see every real option -- an existing skill or agent, an existing connector, a generated skill or connector (at least 48 hours, because it needs the owner's approval), a person on your team, AI with human review, and, when it is switched on, an outside specialist. Options are ranked by stated rules, never by a model; the chosen one is shown with the reason, a cost or lead time appears only when it was recorded (otherwise "unknown"), and **Assess again** recomputes the list. **Compare in Decision Lab** creates a scenario of the best options (at most four), and **Source outside help** starts an engagement. The owner can **Mark if an outside person is needed** (accountability, certification, independent validation or specialist work), which lets the outside specialist appear in the ranking.

### External work (v4.99.0)

The third tab, **External work**, is for work ErezAgent cannot do itself. It is off until the owner switches **External sourcing** on in Settings, sets a spending cap and a Decision Lab threshold, and approves two business policies (see Settings and Business Policies). Nothing is sent, ordered or paid for automatically, and you contact the seller yourself. A payment request can be taken back while it waits for the owner or after it could not be applied; only the owner types the USD value of a price in another currency (changing the price or currency clears it); and a PDF or Office attachment that names an author, company or manager is attached only after the owner ticks the box that agrees to share it.

1. **Start.** From a gap choose **Source outside help** (or **New engagement**). A draft engagement and a draft brief are created; the mission, venture and project come from the gap.
2. **Write the brief.** The brief has typed fields only: skill, scope, deliverables, acceptance criteria, budget cap and currency, deadline, language, who owns the work and confidentiality. **Check the brief** names each blocked field and kind -- a name known to your workspace, an e-mail address, a phone number, payment details, a secret or an internal address -- and never shows the blocked text. An AI suggestion is marked "AI draft" and is part of the brief only after the owner accepts it field by field. The owner can attach files by name and SHA-256; customer documents and Business Twin sources can never be attached.
3. **Approve the brief.** The Approvals screen shows the exact text and its SHA-256. Approving it does not send anything: **Get the approved text and search guidance** hands you the text to copy, and **I have shared the brief** moves the engagement on. Editing an approved brief makes a new version and sends the engagement back to draft. If the brief changed after it was approved, getting the text (or downloading a file) stops and says "Edit the brief and ask for approval again"; nothing is handed out.
4. **Record the offer.** Record the seller, quote, currency, the USD value you work out, due date, order reference and the measurable value the work should create; each is marked owner-reported. The checklist shows what is missing, then you request approval to engage. Approving reserves the amount against your caps. The approval covers the provider's name, platform and contact details too: if you edit the provider before the owner decides, the decision stops and the order goes back to sourcing.
5. **Receive the work.** The owner uploads each delivery. It is stored apart from customer documents and checked by simple rules (type matches content, size, due date, mechanically checkable criteria); an optional AI review is labeled advisory. A source-code archive, video, audio or design file up to 100 MB is stored quarantined, never opened or read by a model, and downloaded deliberately.
6. **Accept or send back.** Only the owner accepts or requests a revision (a note is required), and failed checks must be acknowledged. Accepting releases no payment.
7. **Pay.** Request a payment (the amount is typed twice, and a foreign currency needs its USD value); the owner approves it on the web app and retypes the amount. The spend ledger shows each entry in its own currency, and each approved payment is recorded as spend against the venture. Repeating a request returns the first one, two payments approved at the same moment cannot spend more than was reserved, and a payment that your budget or a cap refuses is closed with the reason shown to the owner while the order keeps its status (request a new one when ready).
8. **Close.** Close the engagement with an optional rating; a cancelled order returns the unspent reservation. If an approval could not be applied the engagement shows **Approved, not applied** with a Retry for the owner.

**Providers and History:** Providers lists the people and firms you have used (a seller's name and contact details are personal data: erasing a provider replaces them and turns the order reference into a hash, while amounts and dates stay). History shows plain counts per provider -- quoted against final price, due against delivered date, revisions, accepted or not -- and shows "Insufficient data" until the minimum number of engagements (five by default) exists; it never shows a score or a ranking. Overdue deliveries, approvals or deliveries waiting too long, a cancellation waiting for the owner and an approval that could not be applied each raise their own Attention item. Accepting work records one lesson, written when the engagement is closed.

**On the mission:** an order shows on its mission as a delivery step and a review task, both reading "Waiting on an outside provider", and a Waiting For entry. The review task has no due date until work is delivered (then five days), so a late provider does not make the mission look blocked, and it cannot be cancelled or deleted from Tasks while the order is live; cancel the order on the engagement instead. A mission with an unfinished order cannot be deleted (finish or cancel the order, or cancel the mission). A brief or engagement approval that nobody decides raises an Attention item about four hours before it lapses, and another when it does. Notifications by message, e-mail or push for money, contract and brief-sharing approvals name the approval and point to the Approvals screen; their text is shown only on the web app.

## Approvals

**Route:** `/approvals`

The dedicated approval queue -- identical function to Action Center's approval section, presented full-page for when you have many to process. Multi-step approval chains are enforced (see Overview above); only the currently-actionable step of a chain is shown.

A recommendation from one of the business-operation skills (weekly business review, meeting follow-up, project/customer risk review, overdue-payment/vendor-renewal review) appears here as a `CONNECTOR ACTION`-type approval, same Approve/Reject flow -- approving dispatches the real connector call immediately. A proposed Persona edit or new Persona creation appears here as a `persona.apply`/`persona.batch_create` approval, same governance as everything else, though you can also act on it inline from Persona Management (Group 6) without leaving that page.

**Who asked, why, and what it serves (v4.92.0):** each approval lists the agent that asked (name and role), the reason, and the mission and goal the action belongs to, so you can decide without leaving the page. Expand a card for the preview of exactly what will be sent or changed. A gated skill, such as launching an initiative, lists its facts one per line; since v4.116.1 they are written as sentences with names, your local time and translated labels, never an internal name. A launch card lists a capability as missing only when it really is: customers, deals, e-mail, appointments, tasks, documents and invoices are part of the product.

**Sent once, and honest when unsure (v4.107.0):** an approved action is carried out once. If you retry an approval whose first attempt may already have reached the outside service, the page tells you "it may already have been sent. Check the outside system before you retry." and asks you to confirm. Outreach e-mails whose delivery could not be confirmed are listed in a **Delivery unknown** section with the same check-first step. E-mail and invoice sends are always approved one at a time; they are never part of a batch approval and are never approved automatically.

**Not sent (v4.115.1):** an outreach e-mail you approve is sent within a few minutes. When there is no e-mail connection it is not shown as sent: it is listed under **Not sent** with the reason, and an owner sends it with **Send** once e-mail is connected under Connectors. An outreach e-mail approved more than a week ago is not sent by itself; it is listed under **Not sent** and **Send** sends it if it is still wanted. An approved cloud operation is taken up if it was approved within the last 7 days, and its result is shown on the action; an older one is cancelled and you get a notice to request it again.

**Approvals that are yours alone (v4.107.0):** an approval for something sent from your own mailbox, and a browser task, is shown only to the person it belongs to and can be decided only by that person in the web app. Other accounts see a neutral line with no content.

**Held support replies (v4.107.0):** when a venture's automatic support replies are off, or a reply mentions an amount, a refund, a legal promise or an outside link, the AI's reply waits here as its own card with the reason ("Held because: ..."). If a held reply's approval lapses unanswered you get the notice "A held support reply expired unanswered".

**Deciding in chat or by voice (v4.107.0):** ask "what is waiting for my approval?" and answer with the number or position in the list ("approve 2", "the second one", in English, Hebrew or Arabic). For anything that reaches outside ErezAgent the assistant first repeats what you are approving and waits for your yes. If the item was decided elsewhere in the meantime it answers that number N is no longer waiting, and a number that is not in the list is said so. Some approvals are decided only in the web app.

**E-mails you asked for (v4.118.0):** a message sent from the business mailbox at your request (a follow-up, a shared brief or a new e-mail) is titled "An e-mail you asked for". The card shows From, To, Subject and the checks, and then the whole message under "The message:", with "Sent through:" and the name of the connection (for example Gmail). The reason line of a connector action is a plain sentence. An approval to connect a database is labeled **Data source**. Approving or rejecting is listed once in Live Events and lowers the count of waiting approvals once.

Use this page when you have five or more approvals pending and want to process them efficiently, filtering by risk level.

## Attention Feed

**Route:** `/attention`

A prioritized feed of everything that needs your attention: expiring licenses, failing agents, unapproved high-risk actions, board alerts, system degradation warnings. Every raw event is scored and routed to a tier -- Immediate (act now), Batch (review at your next session), Digest (read when convenient), Suppressed (logged, not surfaced), or Rejected (failed a duplicate-validity check). Immediate-tier signals arrive within about 2 minutes via live update, with a toast banner counting new signals. Use this page when you see a sidebar notification badge but aren't sure which screen it belongs to.

**Notices that link and close (v4.116.1):** every notice opens the approval, the meeting, the customer or the mission it is about. A new approval gets a notice at once. A notice closes by itself when its matter is settled: the approval was decided, the meeting was cancelled or its preparation is ready. A customer you e-mailed or booked a meeting with is not reported as not contacted, and a customer with no contact on record is described in words.

**Since v4.118.0:** a scheduled business-data report delivered "In the app" also stays in your Notices, on the web and the phone, with a link to its dashboard, and names its period in words ("The report for week 51 of 2026 is ready."). An agent's token-budget alert is raised per agent and closes by itself when the agent's day is over or its budget was raised.

**Conditions close by themselves (v5.0.0):** an item about something overdue, blocked, idle or expiring now closes by itself as soon as the condition ends, everywhere it is shown. Notices about an event (a deal won or lost, an e-mail sent, an analysis finished) stay until a person dismisses them.

## Operational Workspaces

**Route:** `/workspace`

*(Since v4.50.0.)* Where you monitor and act on an ongoing operational commitment ErezAgent manages on your behalf -- a pricing floor, an SLA credit policy, and similar rule-driven missions that keep running after a project delivers, not just a one-time build. Each workspace shows its live queue, full decision history, and anything genuinely needing your review (a rejected recommendation, a low-confidence match). A new workspace appears automatically when a delivered solution needs one. Saving a layout again updates it instead of adding another, and an item that cannot work yet (for example a policy with no scope to govern) is marked **inert** with the reason. A price or credit that was written to your system but could not be read back yet shows **Verification pending**; it is read again every ten minutes, and after three attempts it shows **Verification failed** for you to check. A write that was not sent shows **Publish failed** or **Issue failed**.

## My Work

**Route:** `/my-work`

*(Since v4.85.0.)* One itemized list of everything on your plate -- your open tasks, pending approvals, and open loops -- pulled from across the system into a single view instead of checking each page separately. Filter by status or item type; each item links straight back to where it lives (its task, approval, or mission step), mission steps show their due date, and the Waiting For entry of an outside order appears for your workspace's users. If you manage staff across one or more ventures, a team workload panel shows who's carrying the most open work.

## Operational Dashboard

**Route:** `/operational-dashboard`

*(Since v4.105.0.)* A **Practice** card and an **Operations practice** panel list the open improvement tasks (PDCA, DMAIC, Theory of Constraints, root cause analysis), what each still needs, the baseline and after values with an honest comparison ("not comparable" says why), the chain of suspected causes and the constraint finding. Operators and the owner can **Record a measurement**, **Measure from recorded data** over a finished period, plan a cause and conclude it on a measurement or a record. A constraint is named only when completed waits demonstrate it; otherwise it says **No constraint demonstrated**. The former "Bottleneck Groups" figure is now **Open Record Groups**: where open records wait right now, not a measure of a constraint.

*(Since v4.85.0.)* A read-only operational health view across your (or your staffed venture's) business records: which records have gone stalled (days in their current stage; editing a record does not reset the count), how work is distributed across your team, and where records tend to bottleneck by type and stage, with the median days per stage and how many records it is based on. Failed tasks are counted separately and do not count as open work. Use it to spot where a process is backing up before it becomes a customer-facing problem.

---

# 4. Strategy & Governance

Where your company's constitution, strategic plans, and top-level policy live -- the rules the rest of the organization operates under.

## Company Foundation

**Route:** `/company-foundation`

Your company's constitution and company priority (the current goal it is working toward). This content is injected into every board deliberation, so every AI decision is grounded in your organizational identity.

**Company Constitution** is your invariant identity: a one-sentence Company Identity statement (the single most important field -- spend time on it), a long-term vision, core values, and **Non-Negotiables** (things the board must never recommend, however good they look on paper -- the board will actively challenge any recommendation that would violate one). Optional fields (target market, value proposition, business model, moat) improve recommendation quality further.

**Company priority** (the Active Mission) is your current, specific, measurable, time-bound goal -- a headline, context, a primary metric and target, 3-5 key results, constraints (budget, team size, technology), and a deadline. "Grow the business" is not a mission; "reach $60K ARR by September 30 with 10 paying customers" is. Mark it **Achieved** when complete (preserved in history, set a new one), or **Pivot** to record why direction changed while simultaneously setting the replacement.

**Drafts** created from a document via Executive Office's Set as Company Mission button (v4.63.0) show up here even before any mission has ever been active -- each has an **Edit** button to correct its fields and an **Activate** button to make it live. Nothing extracted from a document ever becomes your company priority without this explicit step. On the Constitution tab, **Start from a document** (owner only) drafts a constitution from pasted text or a loaded .txt or .md file; it is saved as a draft for you to review.

A **Board Preview** tab shows exactly what the Executive Board reads at the start of every deliberation -- your identity statement first, then the full constitution, then the active mission. If you run more than one business as fully separate accounts, each tenant has a completely independent constitution and mission; the board for one never sees another's foundation data. If instead you're running several ventures under the same account, each one can have its own **Venture Foundation** (see Ventures, Group 9) alongside this Company Foundation, not instead of it.

Set this up during initial configuration and update it whenever strategic direction changes -- it is the single highest-leverage thing to get right, since without it the board reasons without knowing who you are or what you're trying to achieve.

## Objective Center

**Route:** `/objectives`

Manages every initiative -- not just commercial products -- across 8 types: commercial product, internal business tool, personal goal, research, operational automation, knowledge management, investment, and hybrid. Each type carries pre-defined success metrics and a matching executive focus (an investment objective has the CFO weighing risk-adjusted return, for instance).

### Portfolio, Board Room, and Playbooks

The **Portfolio** tab is a dual-lane card grid (commercial products linked to ventures on the left, everything else on the right), each card showing a health dot (green >=70, amber 40-69, red <40), top metrics, and quick actions to snapshot KPIs, run an AI health review, or open the full record.

**Open an objective (v4.92.0):** **Open** on a card opens that objective's own page: its target outcome, success metrics with progress, health and the date of the last AI review, the Board's decisions, its metric history, and a **Board review** link to the deliberation behind it. **AI Review** runs from the page, and **Activate** is offered while the objective is a draft (the capability-gap dialog appears there too).

The **Create Wizard** runs a full Executive Board Deliberation before anything is committed: state your desired outcome in plain English, the board deliberates, you review the full deliberation and accept or re-run it, choose (or accept the board's recommended) organizational strategy from 9 types (Product-Led Growth, Enterprise Focus, Geographic Expansion, Acquisition, AI Automation, Cost Optimization, Hybrid Approach, Organic Growth, Platform Play), confirm success metrics, and set a timeline. The objective is not created until you explicitly accept the deliberation.

The **Board Room** tab holds the full deliberation history -- every executive's Round 1 and Round 2 positions, the CEO's final synthesis, a governance-confidence score, and a CEO Override badge when the CEO's final call diverged from the weighted score. **Re-Deliberate** runs a fresh session and overwrites the record, useful when the outcome text was unclear or new context should change the analysis. Below the deliberation, an **Organizational Context Graph** panel lists the real context items and warnings behind the outcome; it is hidden when nothing relates yet.

The **Playbooks** tab accumulates organizational wisdom across repeated deliberations of the same objective type -- recurring risks, typical conditions, success and failure patterns, confidence ranges, and CEO-override patterns -- and automatically injects those patterns into future deliberations of the same type.

Since v4.44.0, each executive's position card in the deliberation view shows their configured Persona avatar next to their role badge -- identity only, never affecting the deliberation itself.

### How the board actually deliberates

Every objective runs through a structured 3-round deliberation, not a single black-box call. Since v4.116.1 a Board discussion of an objective or a scenario, generating a plan, breaking down a goal and creating the plans under a strategic plan answer at once and run in the background: the page shows that the work is in progress and updates when it is ready, so you can keep working. The rounds:

- **Round 0 -- CEO frames the question**, sharing the core strategic question and domain context with all executives.
- **Round 1 -- independent positions.** CMO, CFO, COO, CTO, and CPO reason in parallel, with no visibility into each other's answers: a position (Proceed / Pause / Proceed with Conditions), confidence, a summary, risks, assumptions, falsifiable assumptions with a metric/target/checkable-by date, and estimated value.
- **Round 2 -- challenge round.** Each executive reviews every Round 1 position and must state who they agree with and why, who they disagree with and why, and whether their own position changed.
- **Round 3 -- CEO synthesis.** The CEO resolves conflicts, names who they sided with, and produces a final decision with conditions (if applicable), falsifiable assumptions, and a CEO Override flag if their call contradicts the weighted governance score (CEO 30%, CFO 20%, CTO 20%, COO 15%, CMO 15%, CPO 15%, scaled to the executives that gave a confidence).

Executives reason from your organization's real live state, not the abstract: the CFO sees real assets/liabilities/budget counts, the CTO sees open security findings, the CMO sees real pipeline and customer counts, the COO sees real mission and approval backlog -- automatically, with no configuration needed.

A Board review also shows what the executives could not settle: an executive that lacks the information to judge shows **Abstained**, with the reason and the missing information; open questions are listed on its card; the CEO synthesis notes when every executive agreed with overlapping reasoning ("Treat as one view, not independent confirmation") and lists the **evidence the Board asked for**.

Falsifiable assumptions aren't hopes; they're commitments the system checks. Every objective's own assumptions are checked automatically against its real progress on a schedule -- when one is confirmed or disproven, ErezAgent writes a Strategic Lesson (Group 7) and carries it into future related decisions on that objective, even across different wording. Any objective can opt in to this automatic tracking; revenue objectives can opt in out of the box using your real closed-deal totals.

### Decision Lab

Decision Lab (the **Decision Lab** tab, formerly Scenarios) tests an important decision before you commit to it: you describe the question and 2-4 options, enter the values the decision depends on, see what each option leads to and what would change the choice, then follow what actually happened. It supports a decision from the inputs you give it. It does not predict the future and makes no claim about how accurate a result is.

1. **Create a scenario** with a title and the real question, then **Add 2-4 options**.
2. **Capture baseline** to freeze what your own data says today (revenue, pipeline, customers and so on). A measurement with no data shows as unknown, never as zero.
3. **Add drivers**: the values each option depends on, as a low, mid and high, or as a formula over other drivers. **Propose structure** suggests which drivers to track; every value it suggests stays empty. When a model chose which measurement of your data a driver uses, press **Confirm mapping** to accept it; until then the figure stays inferred, and editing the driver does not confirm it.
4. **Evaluate** to see a range per option, how much of it rests on your data, and what cannot be estimated yet (`needs a value for "Cost"`). A value nobody knows stays unknown, and anything computed from it cannot be estimated. If a result uses the same input more than once, a note tells you its range may be wider than necessary.
5. **Run sensitivity** to see which inputs would change the preferred option and at what value, and **Stress test** to see a shock such as revenue dropping 30% or the largest customer leaving.
6. **Request Board Deliberation** to have the Executive Board compare the options on those figures. The result lists any abstentions and the evidence the Board asked for. If the Board could not complete its review, the commit review stays locked.
7. **Request Commit Review** once an option is evaluated; it needs at least one grounded assumption (use **Ground via Research** or record one from your own data). If its result cannot be estimated you must tick an acknowledgement first. The owner approves on the Approvals page; the chosen option becomes committed and the others are rejected.
8. **Request conversion** (owner only) turns the committed option into an objective with measurable success metrics, a mission, tasks and watches, through a second approval. Edit the conversion plan until a conversion is requested; after the commit only the committed option's plan can be corrected, and only while no conversion is waiting for approval, being applied or applied. After a rejection, a lapsed approval, a failure or a rollback the owner can press **Request conversion again**. Before the commit, changing anything on a scenario the Board has already reviewed, including its conversion plan, returns it to draft and clears the Board's ranking, so ask the Board again afterwards. **Roll back** (owner only) reverses an applied conversion through another approval.
9. **Expected versus actual** lists each watch with what was expected by a date and what was measured.

Every number carries one of six evidence labels: **Verified** (measured from your data and confirmed by a stronger record), **Observed** (measured from your data), **External evidence** (backed by a completed research session), **Assumption** (typed by a person, with a reason), **Inferred** (computed from other values) and **Unknown** (no value). The labels show where a figure came from, not how likely it is to be right.

Amounts are written the same way on the screen and in Executive Office chat and voice answers: in full with separators (a range reads `$6,000 to $27,000 (mid $19,200)`), a negative amount as `-$2,400`, and only millions abbreviated (`$1.25M`), so a range never mixes whole and abbreviated figures or whole dollars and cents. The evaluation lists the best option first.

A scenario that is under review, committed, rejected or archived is read-only, and observers can read everything but change nothing. In Executive Office you can ask "where does the pricing decision stand", say "what if revenue drops 30%" (calculated for the answer only; nothing is saved), or say "help me decide between ..." to start a draft. Committing and converting are never done from chat.

Use Decision Lab when you're choosing between real alternatives, not just tracking a single plan.

## Strategic Plans

**Route:** `/strategy`

The library of AI-generated strategic plans -- structured plans built from your goals, broken into phases, milestones, and task sequences. Review and approve plans before they execute; each shows its rationale, risk assessment, and expected outcomes.

## Autonomy Score

**Route:** `/autonomy`

A single composite score (0-100) measuring how independently your AI workforce operates -- what fraction of decisions are made and executed without your manual intervention, across Engineering, Marketing, Finance, Sales, and Operations, with trend over time and a "how to improve" checklist. Use it as a quick health check on whether agents are executing effectively or constantly waiting on you.

**Autonomy for internal work (v4.107.0, owners):** a card on this page lists the internal actions (drafts, lead scores, meeting briefs) that can earn the right to run without an approval card. Each shows **Asks first** or **Runs without asking** with its evidence; **Propose** creates a proposal you approve under Self-Improvement, and **Ask again** or **Reset all** returns to asking first. Anything that reaches outside ErezAgent always asks. See the chapter Your Personal Assistant.

## Autonomous Rules

**Route:** `/autonomous-rules`

The rulebook for autonomous behavior: define conditions and actions ("if the customer health score drops below 40, trigger a check-in email"), operating at any risk tier. Use this when you want agents to react to events automatically without a manual trigger each time.

A **Learning** tab measures which rules are actually effective by matching them against completed attribution chains from the last 90 days, updating success/failure counts and a confidence score (0-100) per rule -- green >=60 performing well, amber 40-59 mixed, red <40 needs adjustment, with AI-generated adjustment notes for low-confidence rules where auto-adjustment is enabled. Runs automatically weekly, or trigger it manually from the Learning tab.

## Operating Doctrine (v4.60.0)

**Route:** `/doctrine`

Where you define *how* a business, venture, department, agent, or mission should operate -- communication tone, minimum evidence requirements, research requirements, publishing restrictions, spending boundaries -- without any code change. Pick a scope (company, a specific venture, a department, an agent, or a mission), a rule name, and a value; a more specific scope always wins over a broader one when both set the same rule, and every rule shown tells you exactly which scope it's coming from.

A small set of security- and approval-critical rule names -- the minimum security floor, whether approval is required, autonomy tier floors, and similar -- can never be set here, at any scope, by anyone. If a new rule's value would conflict with a stricter spending-related limit already set at a broader scope, the page warns you before you save and blocks the save outright for that specific conflict; other kinds of conflicts are shown as a warning but don't block you. Every rule is versioned -- open its history to see every prior value and roll back to any of them with one click.

Agents automatically factor in any doctrine that applies to them when they respond, and the Executive Board factors in company-wide doctrine during a deliberation -- you don't need to do anything extra for a configured rule to take effect.

## Agent Policies

**Route:** `/policies`

**An agent with no saved policy (v4.100.0):** a skill rated high or critical waits for your approval for an agent that has no policy yet, exactly as with the approval mode "high risk only"; low and medium skills run as before. The screen tells you so for such an agent. Only a saved policy with the approval mode "never" lifts it.

The permission framework for agent behavior: what each agent can do autonomously, which connectors it can reach, what risk tier it can self-approve, and what topics are out of scope. Set this up initially and revisit whenever you onboard a new agent or change a trust tier. This is the only place authority is ever granted -- a Persona (Group 6) never touches it. The **Send Emails** / **Use Internet** / **Touch Customers** toggles are enforced the moment an agent tries to act, not just recorded as a setting. **Read CRM**, **Create Deals**, **Send WhatsApp**, **Spawn Sub-Agents** and **Modify Agents** are enforced the same way (since v4.93.0) and start ticked on a new policy. If an agent reaches its daily token budget, the message names the agent and says an owner can raise the budget under Agents > Edit settings.

## Business Policies (v4.99.0)

**Route:** `/business-policies`

The rules that decide whether a business action, such as a price, an SLA credit or outside spending, may go ahead. A policy covers one scope (a type and a key, for the whole workspace or for one venture or project); if no active policy covers an action, the action is refused. The page lists every policy with its versions in plain sentences -- floor, ceiling, each guardrail, rate limit, cooldown, allowed and blocked actions, escalation and circuit-breaker state -- and has shortcuts for the two outside-spending policies.

Everyone can read policies. The owner can **Edit as a new version** (saved as a draft; the active version stays in force), **Submit for approval**, **Discard this draft** or **Withdraw from approval**, **Reset the circuit breaker** when one has tripped, and retire an active policy. A version takes effect only when the owner approves it on Approvals; retiring a policy is also approved there, and until a new policy is active the actions it governed are refused. Operators and observers see the controls disabled. A rate limit or cooldown is measured against the decisions ErezAgent has recorded; a policy that sets one where no record can be read blocks the action instead of letting it through. A policy is activated only through its approval, never at creation, and on a workspace with two owners the owner who asked for an activation or retirement cannot approve it.

## Executive Governance

**Route:** `/governance`

The record of every governance event the board has triggered: health degradations, budget overruns, risk alerts, strategic pivots -- each showing the board's response and whether it was resolved. Use it to review how well the board has been performing its oversight role.

**Board reviews close by themselves (v4.120.0):** one review waits per matter, so the same situation no longer opens a new review every hour; a newer review of the same matter replaces the older one, or the open one is brought up to date. A review nobody decided closes by itself when its cause is gone (for example the security finding that convened the Board was resolved), when a newer review replaces it, or after 14 days. It then leaves the waiting list at once, on the web and the phone, and moves to **History** marked **Closed by the system** with the reason. A review you asked for yourself keeps your own words and closes only after 14 days. A link to a Board review in a notice opens that review; if it is already closed, the page says so and where to find its record. The reason the Board met is shown in your language.

**Calibration (v4.99.0):** a Board role shows a rating only after at least five resolved predictions; with fewer it reads "Insufficient data (n of 5)", and the Board is not offered that role's record as a basis for weighting. A result within 15% of the expectation counts as a hit and beyond 30% as a miss; results in between count as neither.

---

# 5. Research & Signals

Everything that scans the outside world -- and your own product and security posture -- for signal worth acting on.

## Research Center

**Route:** `/research`

The AI research workspace. Submit a question and the Research Agent produces sourced answers using live web/neural search; every research output is saved and searchable. Use it whenever you need market intelligence, competitor research, or factual background before a decision.

## Opportunity Radar

*(Formerly "Value Hunter" -- renamed v4.46.0 to describe what it actually does.)*

**Route:** `/value-hunter`

An automated opportunity scanner that runs 12 scanners over your own data -- revenue pipeline, customer expansion, cost reduction, finance savings, objective health, capital efficiency, mission recovery, digital experience, SEO gap, pricing signal, content gap, and product feature gap -- surfacing actionable opportunities ranked by estimated value. Each is scored with an expected value delta (USD), a confidence level, a cost estimate, time to value, and a computed ROI multiple.

Scanners run automatically on a daily schedule; trigger an immediate scan from the Configure tab, where you can also switch each scanner on or off and adjust its minimum confidence and minimum expected-value thresholds if too many low-signal opportunities appear. On any discovered opportunity: **Approve** convenes the Executive Board for deliberation, **Reject** dismisses it, and **Convert to Objective** promotes an approved opportunity into a full strategic objective in Objective Center. Review weekly -- Opportunity Radar surfaces things you wouldn't think to look for yourself. Product opportunities (v4.104.0) are decided on the Product page: here they show **Managed on the Product page** instead of the approve, reject and convert buttons, and the product feature-gap scanner values an opportunity only from revenue recorded on its own signals.

Opportunities that came from asking Executive Office to find you a business idea (**v4.71.0**) show up here too, under a **Market Opportunity** label. Approving one submits it for the same Executive Board review every other opportunity gets -- it stays in **Reviewing** until the Board decides, not instantly approved. If a discovery request produces two ideas that turn out to be the same opportunity worded differently, only the stronger evidence-backed one appears; the other is kept linked to it rather than shown separately.

## Digital Experience

**Route:** `/digital-experience`

The Chief Experience Officer's dashboard for every digital property you operate -- website, app, landing pages, documentation, social profiles, email campaigns, APIs. Each asset shows a health score (0-100), business-impact metrics where set (revenue influenced, monthly visitors, conversion rate, bounce rate, SEO score, page speed), and a **Generate Recommendations** button that produces 3-5 scored improvement recommendations grounded in the asset's current metrics and your active organizational strategy. When any asset's health falls below 50, the Executive Board convenes automatically with a governance trigger. A digital asset can be linked to a venture, showing a "Linked to venture" badge. Check this after every release, and manage a product or digital service through it continuously.

## Product Assurance

**Route:** `/product-assurance`

Automated API health monitoring, defect tracking, and formal release certification. **Auto-Discover** scans your OpenAPI spec to build a coverage map; **Browser Scan** drives a headless browser through your UI routes capturing screenshots and console errors; **HTTP Scan** checks every known route's status and latency. Defects carry a severity and type, classified automatically. A **Certification** reviews open defects and returns Certified, Conditionally Certified, or Blocked -- with a forensic record (git commit, app version, coverage percentage, screenshot count, environment) attached. Run this before shipping anything; a release cannot be certified with critical defects open. The run buttons (HTTP Scan, Browser Scan, Auto-Discover, Certify) are owner-only and disabled with a reason for others. A certification records the scanners that ran, the last test run and the code it was issued for; platform defects and customer-project defects are kept apart.

**Readiness tab (v4.101.0).** Pick a project and ErezAgent shows whether the right quality risks were tested for its changes and whether the evidence is for the code as it is now. It reads the files that changed (paths only) and lists the checks they need: a documentation change needs none, a change to sign-in, access, data or screens needs tests of the right kind, a browser scan, a security scan, a threat model and a release certification. Every check is Passed, Failed, Not tested, Evidence stale or Not applicable, with the reason and a quality-dimension roll-up; there is never a score. **Check now** (owner or operator) recomputes it. Publishing and accepting a project wait for it. Only the owner can waive an open check, with a written reason of 10 to 1,000 characters; the waiver is recorded with your name and holds only for the code as it is now. In the **Defects** tab an owner or operator can classify a defect (when it was found, the quality dimension, which kind of test would have caught it, the component); after repeated verified defects found after release, ErezAgent proposes one more required check for that business, which you approve or not. When you reject a project's acceptance you can say why. You can also list pages every browser scan of the project must cover (for example the checkout). A review policy can require sign-off from several expert domains, each as its own review. Ask "why is this project ready?" in chat or by voice for the short version. Evidence counts only for the code as it is now: a test run counts when a known test runner started it and it parsed at least one test of the requested kind (tag a run `reliability` for the failure-path check a change to data or an integration needs), a scan when every scanner ran and nothing blocking is open, a browser scan when every required page responded. Maintainability, flexibility and safety are shown as not evaluated, because no honest evidence source exists. Certifications and test runs recorded before v4.101.0 carry no code fingerprint, so each project is certified once more before its next publish or acceptance. A platform release certification is Conditionally Certified when routes failed, the HTTP scan tested nothing or the browser scan did not run.

## Security Assurance

**Route:** `/security-assurance`

Three tabs. **Assurance** (the Security Assurance Division) manages security scanning (Bandit, pip-audit, npm-audit, secret scanning, Dockerfile analysis, passive OWASP checks), governed remediation proposals, and independent re-verification of a fix before a finding is closed. **Security Alerts** shows the security score and the findings list. The list (here and on the Assurance tab) can be filtered by severity, status, kind and a text search, lists the most serious findings first, and loads more on request; tick findings to **Acknowledge selected** or **Verify selected** (up to 25 at a time) in one step. Findings are grouped so the ones that matter come first: **Vulnerabilities** (real weaknesses in the code or the libraries it uses), then **Items to review** (things a person should look at once, many of which turn out to be harmless), then **Coding-style notes** as one line per kind, for example "Errors ignored on purpose: 253 of this kind". Each kind line explains in one sentence what it means, in English or Hebrew; select a line to open its findings. The owner can choose **Mark this kind as not a problem**, or set selected findings or one finding aside, and must give a short reason (3 to 500 characters), which is shown once more before anything is saved. Findings set aside stay visible: choose Status > **Not a problem** (or "See them and their reasons" under the summary) to see each one with its reason; a reason written by a rule reads "Set aside automatically" and one written by the owner appears exactly as written. They are not counted as open or as needing attention. Operators and observers see every finding, the summary, the filters and the reasons, but the buttons that change something are not shown; operators can still ask for a repair proposal. A "hard-coded password" note that is really a web address or an empty value is set aside automatically; serious findings, dependency vulnerabilities and real secrets never are. The security score (100 minus severity-weighted deductions per open finding). **Portfolio** shows a Security Passport per protected asset -- your own products plus ErezAgent itself.

A Security Passport is one of six statuses: **PASS** (checks ran recently, nothing open), **WARNING** (something open, nothing critical), **FAILED** (a critical or high-severity problem is open), **NOT_TESTED** (not scanned), **NOT_APPLICABLE** (this check doesn't apply here), or **UNKNOWN**. The distinction that matters most: **NOT_TESTED is never shown as PASS** -- "we haven't looked yet" and "we looked and it's clean" stay visually and semantically distinct, so an unscanned product never gets mistaken for a secure one. Click into a card for the full breakdown -- threat modeling, dependency/secret/container scanning, SBOM and release signing, adversarial testing, open findings, and a trend history.

An **emergency Containment** control lets you block a specific route/method combination, optionally tied to an incident ID and an auto-expiry time -- health, auth, and metrics paths are always exempt. Governed containment actions (revoke a credential, disable a user, rotate a secret, roll back a deployment) all require your approval. Security exceptions are a real, governed, time-limited grant with a reason, approver, and expiry -- never a finding simply marked away with no record.

Every real project build automatically runs the same security scan against that project's own generated code -- see Formal Acceptance and Publish on the Projects page (Group 12) for where this gates; an open check can be passed only by the owner waiving it with a written reason, recorded and valid for the current code. Never ship with an open critical CVE or an unresolved secret leak; both are blocked at the execution layer, not just flagged here.

## Intelligence Graph

**Route:** `/intelligence-graph`

A causal pattern graph built from your organization's historical decisions and outcomes -- surfacing hidden relationships between actions and results: what causes revenue to grow, what triggers agent errors, what predicts deal success. Use it for a monthly strategic review, asking "why" questions directly.

Board deliberations draw on the same underlying organizational context automatically: existing strategic objectives aligned to a new goal, past decisions on related topics, attribution chains that proved or disproved similar strategies, and relevant strategic lessons. A confidence score accompanies every injected item -- 80%+ is proven via a direct reference, 40-79% is inferred, below 40% appears only as a warning and is never injected into board context. A relationship the system discovers automatically can be reviewed by a person: **Confirm** validates it, **Reject** invalidates it with a reason, **Supersede** links it to a newer, better relationship. Every review action is tied to your authenticated identity.

## Contract Intelligence

**Route:** `/contracts`

Upload contracts and the AI extracts key terms, flags risks, and suggests questions to ask before signing. **+ Add Contract** creates a new contract record directly on this page, for one of your businesses or for the whole workspace, and the business filter at the top narrows the list to one business. If an analysis cannot be completed, the contract stays as it was and the page says so; when a contract is longer than 60,000 characters the summary states how much was read. On any contract, **AI Review** lets you choose which review to run -- vendor/reseller agreement, contractor IP-assignment clause, OSS license compliance, or trademark/business-name clearance -- with the result shown inline. The Legal executive behind these reviews also drafts documents on request from anywhere in chat: a mutual NDA, a SaaS Master Services Agreement, SaaS Terms of Service, and more, for any jurisdiction. Use this page before signing any vendor, customer, or employment agreement.

**Jurisdiction, facts, counsel flags and law sources (v4.102.0).** Each contract has a jurisdiction that you state (ErezAgent never guesses it), a version that moves on when the text changes, facts and missing facts, counsel flags and obligations with an owner and a due date. Every item shows who stands behind it: a recorded fact, a legal source, company policy, an assumption or AI analysis. **Analyze** only proposes: what you entered is never overwritten and a status is never lowered, and you accept a suggestion yourself. A suggested counsel flag stays a suggestion until you confirm or dismiss it. **Law sources** are texts you add and link to a contract (jurisdiction, title, citation, optional address); none are bundled and none are fetched. **AI Review** masks identifiers, and in local-only mode uses a local model. If the owner has approved an expert-review policy that lists the triggers (legal exposure, jurisdiction unknown), a contract with a confirmed counsel flag or no stated jurisdiction asks for review by a qualified expert, and sending it for signature waits until that review is decided or the owner waives it; without such a policy nothing is held. Every legal answer ends with: "This is an AI-prepared draft for review by qualified counsel. It is not legal advice." An end date within 30 days or an overdue obligation raises an Attention item.

---

# 6. Knowledge & Learning

Everything your organization has learned, remembers, and can teach its agents to do.

## Memory & Vault

**Route:** `/memory`

The semantic memory system -- every significant agent output, every uploaded document, every imported note is indexed here as searchable vectors. Type a query to search directly; results show similarity percentage, memory type, source, and age, with more recent memories weighted above older ones of similar relevance (a 90-day half-life).

**Uploading documents:** PDF, Word, Excel, PowerPoint, CSV, and Markdown/plain text are all accepted (50 MB limit). Each is converted to clean Markdown, saved to your vault, indexed as a searchable memory with an embedding, and deduplicated against near-identical prior uploads. **Import Evernote** accepts a `.enex` export and converts every note inside it the same way, in one batch.

**Notes folder (.zip) -- import or download:** zip a folder of Markdown notes (for example a zipped Obsidian vault) and upload it. Every `.md` file becomes a note under `imported-notes/` in your part of the vault, with its folder structure kept, and a searchable memory. Notes in a folder named `Personal` (at any depth) stay private and are not used by business agents. Frontmatter title and tags and inline `#tags` are kept; images, PDFs and other attachments are ignored and counted, and hidden folders such as `.git` are skipped. Uploading again adds new notes, replaces changed ones and leaves unchanged ones alone. **Download notes** exports your notes as a zip.

The **Vault Notes** list and the **Vault Browser** tab let you browse and search the notes and files in your vault, including the readable notes the system writes for approved board decisions and completed missions. Deleting a file from the vault is an owner action.

**Who sees a memory (v4.107.0):** each memory is labeled **Private to you**, **Whole workspace** or **Venture: X**. Notes you ask the assistant to keep and its answers in your own conversations are private to you; a memory tied to a venture is used when you work in that venture. The vault's `Personal` folder is each person's own, and operators and observers do not see it. Owners have a **Privacy review** tab for memories that were saved for everyone before this version: **Keep shared** or **Make private to me**, one item at a time. See the chapter Your Personal Assistant.

Open any vault note in the preview panel and click **Summarize** for a real AI summary, or choose a target language and click **Translate** -- both run directly from the preview panel.

**Knowledge Graph tab** renders your entire memory space as a real-time neural network visualization -- 12 cluster lobes by domain (Revenue, Engineering, Growth, Security, Finance, Customers, Research, Knowledge, Decisions, Projects, Intelligence, Personal), node shape by memory type, and color by recency ("heat"). Hover for detail, click to select and highlight connections, drag to reposition, scroll to zoom.

**Business DNA tab** shows organizational patterns synthesized from your decisions, campaigns, finance, and outcomes -- operational, revenue, marketing, technical, leadership categories, each with a confidence bar and validation count. Click **Run Synthesis** to trigger an immediate pass, or **Validate** a pattern to confirm it's accurate (raises its confidence and validation count). Synthesis also runs automatically on a weekly schedule.

Use Memory & Vault whenever you want to find what the system "knows" about a topic, or to audit what agents are drawing on when they make decisions.

## Knowledge Center

**Route:** `/knowledge`

The knowledge workspace. Use it to generate written knowledge from what the system already holds and to check that knowledge for gaps and contradictions. Browse your own notes and the readable trail of decisions and missions on the Memory page.

The **Generate tab** produces runbooks, onboarding material, and (with the **Write Content** option) general written content on request. Anything generated here -- including runbooks and onboarding docs -- can be saved straight into your vault with one click via **Save to vault**.

This is also the organizational reasoning engine -- gap detection, contradiction analysis, and duplicate-memory detection across everything the system knows.

## Skills Registry

**Route:** `/skills`

The catalog of named skills available to agents -- currently 360+, including Israel-market skills that run only where the company's or a venture's market is Israel. Every skill reaches the agents of its department by itself, on a new installation and after an upgrade; a skill you take away from an agent is never given back. Skills write their drafts and summaries in your language. Each skill has a defined input/output contract, permission requirements, and a usage log; skills are the building blocks of agent capability. An agent can call a skill mid-response on its own judgment, still approval-gated for anything high-risk.

**Real action controls (v4.46.0):** any skill's card now expands into real controls, not just catalog stats -- **Evaluate** runs the Skill Creator eval harness against its current version, **Regression Check** replays recent real invocations against the current definition to catch a quality drop, and **Invoke** lets you run it directly against a chosen agent with your own JSON inputs. A **Propose New Skill** button at the top starts the governed create/evaluate/improve flow -- pick a category, describe the gap -- with the resulting proposal reviewed on Self-Improvement below, same as a skill improvement proposal generated automatically. When the nightly quality review flags a skill, a **"Review in Self-Improve >"** button on its warning banner (v4.48.0) takes you straight to the pending revision instead of leaving you to find it.

Use Skills Registry when you want to understand exactly what an agent can do, or when debugging why an agent couldn't complete a task. On an agent's page, the Skills panel lists its skills A to Z; **Grant** adds one, and **Grant all** (owner only) adds every skill that fits the agent's department in one step. Skills that handle personal data are never offered.

## Persona Management (v4.46.0)

**Route:** `/personas`

The central, self-service home for every AI identity in your organization: ErezAgent's own persona, every internal agent's, and any customer-facing **External Representative** persona -- name, avatar, tone, voice, language, and communication style.

### What a Persona is -- and is not

A Persona is presentation only: `display_name`, `title`, avatar, tone, formality, communication style, technical depth, greeting/closing style, approved/prohibited terminology, primary language, and a voice pulled from your existing Settings > Voice Profiles. **It never grants an agent any new capability, connector access, or risk tier** -- authority lives entirely in Agent Policies (Group 4), and that separation is enforced at the code level, not just by convention: the permission-gating logic that decides what an agent is allowed to do never reads Persona data, and a dedicated test suite verifies this holds by deliberately trying to violate it. A Persona's tone and preferred terminology do shape how an agent phrases a response it was already going to give -- identity only, never what it's allowed to do.

### Using the page

Personas are grouped by scope: **System** (ErezAgent itself), **Internal Agents**, and **External Representatives** (customer-facing, scoped to a venture). Each card expands in place into a full edit form covering every editable field, plus a real avatar upload -- drop your own image or have one generated; either way, you review it before it appears anywhere. A **"Configure My Whole Team"** button proposes an identity for every agent that doesn't have one yet, in one batch -- or, since v4.48.0, pick a single agent from the dropdown next to it and click **"Add This One"** to draft just that agent's identity on its own. Either way, nothing is decided for you until you approve the draft.

Every change here is a real, governed proposal -- nothing applies directly. Submitting shows a **Pending Approval** state right on the card with inline Approve/Reject buttons (the same approval endpoints Approvals uses), so a self-service edit never has to leave this page to be approved. Once approved, the change is live everywhere a Persona is shown -- Agent Network, Command Center's 3D/2D Brain, chat, the entity inspector, and (for an External Representative) your Support and Booking Portals -- with no page refresh needed. The "Configure My Whole Team" batch never overwrites a Persona you've already customized, and approving the batch only creates drafts -- each individual identity still needs its own separate approval to go live.

### Setting one up in plain language

You don't have to use this page directly -- ask anywhere you already talk to ErezAgent: *"give my Security Agent a professional identity,"* or *"create a Hebrew and English support representative for Venture X."* ErezAgent extracts the requested fields and routes to the right proposal type automatically, landing on the Approvals page (or right here, inline) exactly the same way.

### What you'll notice once approved

An agent with a configured identity shows its real avatar in Agent Network instead of a department-colored icon, and its real name/avatar on the Command Center Brain (both 3D and 2D). An executive with a configured identity shows an avatar next to its role badge on the Executive Board. In chat, you see who you're really talking to, and -- only when it genuinely happens -- a small "consulted: X" note for a real delegation this turn. Agent Network's live delegation lines show which real identities are talking to each other. If you've configured a Support representative for a venture, your customers see that name and avatar on the Support and Booking Portals instead of the generic "Support" label. Text renders right-to-left automatically in chat, portals, and system notifications whenever the responding Persona's configured language is Hebrew, Arabic, Persian, or Urdu.

Use Persona Management whenever you want to give ErezAgent or an agent a real name and voice instead of a generic label, or configure how a customer-facing AI representative presents itself -- and it's the fastest way to see at a glance which agents still have no identity configured.

## Self-Improvement

**Route:** `/self-improvement`

The self-improvement loop dashboard. On a scheduled review, the system evaluates its own performance across five categories -- cost optimization (agents with high spend where a cheaper model may suffice; it is proposed as a change only when comparable verified results show the cheaper model holds up, and otherwise as a comparison you can set up), prompt optimization (agents with low decision accuracy), budget review (agents hitting their daily ceiling), security review (findings open too long), and architecture review (stale connectors) -- and writes a proposal for each finding: current state, proposed change, expected impact. **Approve** applies the change immediately (a new prompt version is created and activated, for a prompt proposal); **Reject** dismisses it. The system cannot modify its own prompts, budgets, or model assignments without an approved proposal on record -- this rule holds even for background workers, with every applied change logged in the Audit Log (Group 11) and every prompt change roll-backable from the Agent Workspace.

This list also includes Skill Creator proposals (a new or improved skill, same Approve/Reject flow) and Customer Solution Delivery's dynamic delivery-org proposals (a project-scoped agent identity, or a new connector module) -- both of the latter are refused automatically before ever reaching this page if they'd request a capability outside what's already approved elsewhere in the app.

**Changes to a model, routing or quality rating (v4.111.0).** These are proposals like any other, and nothing changes until the owner approves them here. To ask for one, the installation's administrator uses **Request a change** on the AI Model Routing & Cost > Routing tab; a model for one agent can be proposed from its settings or by the cost review. When a proposal is approved, ErezAgent records how the work was performing at that moment and later compares the verified results with it. If they are better, the proposal shows **validated**. If they are worse, a rollback is recommended; you can approve it, or choose **Propose a rollback** on any applied proposal to ask for one yourself. Approving a rollback puts back the setting that was recorded before the change, and nothing else. A change that affects the whole installation is approved by the installation's administrator.

**Move your agents to the current Claude models (v4.114.0).** After the upgrade, and on a new installation, this page shows one proposal, **Current Claude Models**, when any of your agents still uses an earlier version of a Claude model. **Show evidence** lists each agent with its model now and the new model. Approving it once moves all of them; an agent whose model was changed in the meantime is left as it is and named under the list. To undo the move, choose **Propose a rollback** on the applied proposal and approve the rollback: each agent gets back the model it had before, except one whose model you changed since. If you reject the proposal, it is not offered again.

**Try a new model with a spending cap (owner, web app only).**

1. Choose **Compare a new model**. Name the new model and the model in use, choose a kind of text work, write 1 to 12 example tasks with an automatic check each (an exact answer, one of several answers, an answer that contains given words, a number, or JSON with given keys), and type a spending cap in USD. The inputs of the example tasks are sent to the providers of both models when it runs.
2. Choose **Send the request**. Nothing runs and nothing is spent yet.
3. Choose **Review and approve**, type the spending cap again, and choose **Approve and run**. This is available only in the web app, never from chat, voice, Telegram or the phone.
4. The comparison runs the example tasks on both models, stops before it would pass the cap, and shows which model did better, or that there is no demonstrated difference, or that there were not enough checked tasks to conclude, with the amount spent. It never changes routing by itself; if you asked for it, a clear win creates a proposal that needs its own approval.

If your installation was restored from a recovery point while a comparison you had approved was not finished, the Recovery tab asks you what to do with it: let it continue within what is left of its spending limit, or close it without spending anything more. It does not run until you decide.

New models that a provider lists are recorded and given one small test call, then held in the Resource Manager review list. None is used for work until the owner chooses **Promote to active**.

---

# 7. Decisions & History

The institutional memory of the organization -- what happened, why, and what was learned.

## Chronicle

**Route:** `/chronicle`

Two tabs: **Chronicle** is a filterable event log of every system event (agent runs, approvals, errors, governance triggers); **Timeline** renders the same events as a visual chronological timeline, useful during incident investigation. Open any entry (a mission or venture launch) and click **Replay** to step through its recorded events one at a time with Prev/Next, or let it autoplay -- useful for walking back through exactly how a launch or mission unfolded.

## Decision Intelligence

**Route:** `/decisions`

The agent trust and decision-accuracy system. Every agent carries a trust score per decision category (Revenue, Technical, Security, Communication, Strategic, Research Quality, Execution Accuracy): Levels run from **Verified** (85% or more) through **Trusted** (70-84%), **Standard** (55-69%) and **Cautious** (40-54%) to **Unreliable** (below 40%); recent decisions weigh more, and a category with fewer than five verified decisions is Unrated; decisions older than 180 days stop counting, and dismissed notifications can make an agent at most Cautious. **Cautious** decisions are flagged with a caution note; **Unreliable** requires a second-agent check before a decision in that category reaches you at all. That check is an automated check by a model from a different provider where one is set up, named "automated check by <model>" and never described as an expert review; when it cannot run, the approval says the decision has not been independently checked.

Significant decisions create a `decision_record` with a verification window; click **Verify** on any card, select the outcome (Correct / Incorrect / Partially Correct / Not Applicable), and trust scores update automatically. Overdue verifications carry an **OVERDUE** badge and surface in the Attention Feed. Each agent row reads "N verified of M decisions", and an agent whose decisions are all unverified is listed as unrated. An analytics panel shows overall accuracy, a 30-day trend, and the most/least accurate agents. Use this page when an agent seems to be making bad calls -- and periodically anyway, since verifying decisions directly improves future routing accuracy.

## Outcome Engine

**Route:** `/outcomes`

Links every closed deal, confirmed payment, and completed mission to your primary goal. A progress bar shows current value against target; contributing nodes (deals and missions) are ranked by potential contribution and clickable; active blockers (a stalled deal, a blocked mission, a thin pipeline, an open critical security gate) are auto-detected and severity-sorted. A "What Moved the Needle" timeline shows the chronological attribution trail, with a sparkline of cumulative progress over time. Use this for an end-of-quarter accountability review against your stated goals.

## Decision Outcomes

*(Formerly "Attribution.")*

**Route:** `/attribution`

Causal attribution chains -- which agent actions, decisions, and activities contributed to which outcomes (revenue, cost savings, churn events), with a full audit trail of cause and effect. Use this to see which agent activities are actually moving the needle, or to justify a past decision to yourself retrospectively.

## Strategic Lessons

**Route:** `/strategic-lessons`

The institutional memory for lessons learned -- every significant decision outcome, good or bad, generates a lesson stored here and referenced in future board deliberations automatically. A summary bar shows total lessons, high-impact count, "what worked" vs "cautionary" counts, and total value captured (the summed USD outcome delta across measured lessons).

Each lesson carries an impact badge (High/Medium/Low), a type (what_worked, what_failed, assumption_validated, assumption_invalidated, pattern_discovered, risk_identified), and a domain (revenue, growth, security, customers, workforce, finance, operations, knowledge, general). Expand a card for the full text, the action that produced it, the observed outcome, tags, and a **"Mark Reviewed"** button (v4.48.0) -- click it once you've acted on the lesson or decided it needs nothing further, and it drops off this list. **Extract New Lessons** runs an on-demand extraction pass over recent attribution chains and executive decisions; extraction also runs automatically on a weekly schedule.

A lesson generated from one of your objectives' own assumptions shows which objective it traces back to, and how many times it's since been surfaced into a later decision. A question or complaint that recurs across social comments and mentions becomes a written lesson here too, the same way a recurring objective outcome does. Read high-impact lessons weekly, and check cautionary lessons filtered to a matching domain before starting a similar new objective.

## Department Evolution

**Route:** `/department-evolution`

Four tabs. **Department Overview** tracks department-level KPI hits and misses -- record a metric reading for a department, and consecutive misses trigger automatic capability-gap analysis. **Active Gaps** lists the detected gaps with their real status and where each stands in board review; the owner can **Approve** (a dialog asks which capability closes the gap), **Dismiss** (a reason is required) or **Mark Resolved** (a note is required), and the same "Ways to close this gap" list as Capability Engine is available on a gap. **ROI Tracker** lists the checks that run automatically for capabilities active 90 days or more. Agent utilization and cost per department are on Workforce AI (Group 13). Use this for a monthly department review to identify which teams need new capabilities or agent reinforcements.

**Readings and misses (v4.104.0):** readings are entered by people (a signed-in person records them; nothing fills them in). A miss is counted only against readings at least 24 hours apart, so several readings on one day count as one. A workspace that has no protocols starts with the nine department templates and empty targets, a change to a protocol is recorded in the audit log, and a recommendation begins with **Cause not established**: check the cause (process, data, staffing, demand or the target itself) before buying a tool.

**Targets are yours (v4.100.0):** a metric with no target shows "Target: not set", and a new installation has none. The owner enters one with **Set target** before a reading can be recorded (operators are told to ask the owner), and a target of 0 stays 0.

**Practice tab (v4.100.0):** shows the practice in force for a department (Engineering, Marketing, Finance, Legal, Sales, Customer Success, Product or Operations): the built-in library with its public sources and how each source may be used, or your approved pack. **Ask for a draft** requests an AI-generated pack (AI analysis of your business information must be switched on in Settings > Data & Privacy; a second model checks it where another provider is set up; at most five a day), and **Write a draft yourself** lets an owner or operator choose from the library what to lean on, use lightly or leave out. A draft is labeled, saved as a draft and changes nothing until the owner approves it on Self-Improvement; this tab has no activation button. **Proposals** lists suggestions to prefer or deprioritize a practice, which appear only after at least 8 verified results from 5 tasks over 2 weeks. **Results** shows first-pass acceptance with the number of verified results and says "not enough data" below five. The same **Practice and reviews** card (the practice in force and the expert reviews still waiting, with a link to this tab) sits on Engineering, Growth, Finance, FinOps, Contract Intelligence, Sales, Customer Success, Product and the Operational Dashboard.

When you expand a capability-gap recommendation, a tool your organization already owns appears with a green "Acquired" badge and a $0 cost label (the board checks the Capability Registry before recommending a purchase); anything genuinely new to acquire shows its estimated monthly cost.

---

# 8. Cost & Finance

Everything about what your AI organization costs and how well that spend is performing -- collected in one place.

## Token & ROI

**Route:** `/tokens`

Token usage analytics tied to business outcomes -- which AI activities generate the highest ROI per token spent, broken down by agent, model, and mission, with a 14-day usage chart. Use this when optimizing AI spend, to find the activities where cost-per-outcome is too high. Voice has its own row: speech is billed by audio length and characters, so the page shows spoken replies, characters, transcriptions and cost for it, a Voice bar in the by-agent chart's Cost view, and calls and cost beside each speech model. The monthly budget shown is the limit you set under Settings > Budget.

## Finance Department

**Route:** `/finance`

The Finance Division dashboard: P&L, budget vs. actuals, cash flow projections, invoices with a real sent -> overdue -> paid lifecycle (a daily check flips overdue invoices automatically), and CFO recommendations, linked to venture wallets and department budgets. Invoice numbers are issued in order, and an owner records a payment against an invoice (amount, reference, date received, method and an optional evidence note); each payment shows where it came from (processor-confirmed, owner-attested or imported) and a wrong one can be reversed with a reason. These are invoice drafts, not tax invoices.

A **Transactions** tab is the debit/credit ledger (manual, Stripe, model-call cost, or automatic) with net position and a manual-entry form. A **Procurement** tab covers vendor subscriptions -- cost, billing cycle, renewal date, category -- and an owner or operator adds one with **Add subscription** or changes one with **Edit** on its row (type the price for the billing period; a yearly plan is entered as its yearly price and stored as a twelfth of it, and a spend limit can refuse an active subscription), with summary cards for total monthly spend and renewals due, and a **Run Reconciliation** action that compares subscription costs, model-call costs, and manual transactions for the current month against expected spend, flagging Balanced / Overspend / Underspend with a historical report archive.

Use this for your monthly close: review CFO analysis, approve budget adjustments, check Procurement for renewals due.

**Cost review and Accounting & CPA Readiness tabs (v4.110.0).** **Cost review** lists the recurring expenses and findings of the business (price increases, possible duplicate charges, possible overlaps, renewals) with the evidence behind them and the three savings figures kept apart. **Accounting & CPA Readiness** prepares a reporting period for the accountant: the payments with and without their documents, matches for you to confirm, exceptions, a readiness summary and a numbered package. Documents found in a mailbox reach a business only through your approval. See **Your finances: documents, savings and your accountant** in Your Personal Assistant for the steps.

**Budgets, tax and categories (v4.102.0).** On **Budgets**, the actual is always computed from the recorded ledger rows of the budget's department and period. A budget with no recorded spend reads "no recorded spend", not 0%, a monthly budget needs a month and a quarterly one a quarter, and the variance report lists spend that no budget covers. On **P&L** the owner sets the tax rate; until then income before tax is shown and tax reads "not set". On **Transactions** the AI suggests a category for an uncategorized row, and the recorded category changes only when the owner accepts it. Cash and runway are computed from the manual ledger (not a bank balance) and read "unknown" when they cannot be computed. Savings are labeled projected until recorded costs show them.

## FinOps

**Route:** `/finops`

Cross-provider cloud cost management -- spend breakdown by provider, waste detection (resources whose latest cost record carries an `idle_days` tag at or above the threshold, with that record's cost as the monthly saving), a 3-month cost forecast, and a CFO report built from the recorded costs, with each provider's change from the prior month. Budget alerts fire when the month's recorded costs for a budget's provider (or for all providers, on an "all" budget) reach the budget's alert threshold, and a cost-spike signal fires when a provider's current-month spend exceeds last month's by more than 20%. Review monthly. **Import costs (v4.102.0):** upload a CSV or JSON file of recorded costs (provider, service, resource, period, amount, currency); importing the same rows again adds nothing, a rejected line is listed with its reason, and an amount in another currency is converted at the stored rate or refused when no current rate exists. Waste and savings figures are labeled estimates.

## AI Model Routing & Cost

*(Formerly "Intelligence Economy" -- renamed v4.46.0.)*

**Route:** `/intelligence-economy`

The intelligence spend model -- how AI capabilities are being consumed across departments, procurement decisions, budget allocation for intelligence, and ROI per capability. Use this for a monthly FinOps review of AI spend specifically: which capabilities to expand, which to retire based on ROI.

**Why a model was chosen (v4.111.0).** ErezAgent picks the AI model for each agent turn and each step of a mission by the kind of work (for example architecture, writing code, testing, research, copywriting, financial analysis, a routine classification or a spoken conversation), never by what you or a model wrote, and, once enough finished work has been verified, by those results. A model you chose for an agent, a project or a record type, and every privacy setting, always come first; if a chosen engine can no longer be used (removed, switched off or not allowed by your privacy setting), the best available match is used and the explanation says so. To see the reason:

1. **Ask in chat or by voice**, in English, Hebrew or Arabic: "why did you use this model?" or "what did that cost?", with the mission or task open or after an answer. You hear the kind of work, the model, the reason and the cost, including failed or repeated calls. It only explains; it never changes a model. Since v4.116.1 the question is about the previous answer of the conversation, and when that answer needed no model you are told so; "which model did the Board use?" answers about the Executive Board. The reason names the kind of work the choice was made for, a model is described as your choice only when you chose it, and the button opens the Routing tab.
2. **Open the Routing tab** and select **Why this model?** on a recent choice to see what was weighed, who set the model and what the calls cost.
3. **Open Resource Manager > Effectiveness** to see verified results by kind of work, model and venture: how many verified results, the range, retries, and the cost per verified result. Only work that was accepted, rejected, checked or measured counts, and a model's own opinion of its answer never does. Where there are too few results (fewer than 8 results from 5 tasks over 14 days), it says "not enough data" and the standard model is used.

**Savings shown by how well they are proven.** **Estimated** is a cost avoided, worked out from prices; **Projected** carries it forward at today's rate; **Verified** counts only comparable work whose results were confirmed, with retries and rework subtracted. A cheaper model that needs more rework is not counted as a saving, and reusing an earlier result is shown as a rate rather than as money saved. Cost screens can be filtered by venture, project and mission.

**Video and audio creation.** Image creation uses the providers you have connected. Video shows that no provider is configured yet.

## AI Spend Intelligence

*(Formerly "Value Intelligence" -- renamed v4.46.0.)*

**Route:** `/value-intelligence`

A CFO-grade savings dashboard, computed from data AI providers already return on every call -- zero additional token overhead. An all-time savings counter only ever goes up; a period selector (7D/30D/90D/12M/All Time) rescopes everything; an Efficiency Score (0-100) combines cache hit rate, routing efficiency, completed-work rate, compression ratio, and reuse rate (reuse is a usage rate, not money saved). A stacked area chart breaks savings into three types -- cache, routing, compression -- shown as estimates beside a verified tier, and an agent ROI ranking table and model spend distribution round out the picture. Savings Opportunities surfaces 2-3 algorithmic recommendations (low cache hit rate, an unnecessarily expensive model, an uncompressed large prompt) with estimated monthly savings.

**What-If Simulator:** pick a "from" and "to" model and run a simulation against your actual historical usage data -- returns projected monthly savings/cost change, annual impact, a quality/latency verdict, and a confidence level based on call volume, with zero additional AI calls (pure arithmetic against real records).

**AI Spend Forecasting:** projects your spend for the next 30/90/365 days from a linear regression over your actual daily cost history, with a trend direction and a confidence level based on how many days of real data you have.

**Department Spend / Chargeback:** if you organize agents into departments (Custom Departments, Group 11), this page shows per-department AI cost, savings earned, and share of overall spend, with a chargeback report (gross cost, savings, net cost) for finance reporting. Use this page whenever you need to justify ErezAgent's own operating cost.

---

# 9. Revenue & CRM

Everything related to customers, revenue, and commercial operations.

## Sales Department

**Route:** `/sales` (shown in the sidebar as **Revenue Dept**)

A Kanban pipeline (Prospect -> Contacted -> Qualified -> Proposal -> Closed Won) for managing leads from first contact to closed deal. Each lead card shows a 4-cell BANT grid -- Fit, Urgency, Budget, Authority, each 0-100 -- scored by the CRO agent on request, with the reasoning available on hover. **Outreach** generates a personalized first-touch email and routes it to Approvals; it's only sent once you approve it. Every lead has a collapsible interaction timeline (note, call, meeting, email sent/received, proposal, objection, follow-up) with a positive/neutral/negative outcome marker. A **Companies** strip groups leads by company automatically, and each company badge opens a **Company DNA** panel -- stats, an outcome breakdown, a pipeline breakdown, and an AI-written strategic narrative describing the relationship's depth and potential, refreshable on demand. **AI Prospect** queries live web research for real companies matching a description you type, adding them as leads automatically.

A lead can belong to a venture. **Add Lead** has a Venture picker; the **Venture** filter above the board shows one venture's leads, and **AI Prospect** assigns the leads it finds to the venture chosen in that filter. Each lead card has a venture picker, so a lead can be moved to another venture or taken out of one. Leads from the website forms go to the venture whose slug is `erezagent` when your workspace has one. Promoting a lead to a deal keeps its venture.

**Deal readiness (v4.103.0).** The page has a **Deal readiness** panel: choose an open deal to see the practices that apply (lead qualification, SPIN discovery, and MEDDPICC for a complex deal), why each applies, the inputs they used, the inputs that are missing, and for each element whether it is **evidenced**, **present but not evidence** or **missing** (for example "Champion: missing"). The deal you choose is also the deal on screen for chat and voice. Readiness is shown for guidance: nothing is held back because of it, and it never blocks a stage. To record what a buyer said, use **Record evidence** on the card: pick the element, type the statement, choose a label (recorded fact, customer statement, system-derived fact, inference, assumption, AI analysis or human judgment) and, for the first three, the interaction, activity, meeting outcome, case, finding or deal it came from. A statement counts only when its source is found in your workspace and the quoted words are in it; otherwise it is kept as an assumption and the form says so. A contact's job title never counts as evidence. **Withdraw** takes a statement out of the count with a reason; it stays listed. The owner sets the thresholds that make a deal complex (an amount and a number of days in the sales cycle), a customer strategic (an ARR) and an onboarding stalled (a number of days) in **Account practice thresholds**; a threshold that is not set is listed as missing and nothing is assumed. **Delete** on a lead is owner only. A failed AI qualification leaves the deal unchanged and says "unavailable".

## Customer Success

**Route:** `/customer-success`

Customer health monitoring, renewal tracking, and QBR scheduling. Portfolio KPIs at the top (customer count, total ARR, average health, at-risk count, critical count, onboarding-in-progress count); each customer card shows an animated health ring, a churn-risk badge, ARR, NPS, and onboarding status, with an expandable success-task list (categorized onboarding/adoption/renewal/expansion/health, each with status and due date). Filter the board by risk tier. Review weekly -- never let a customer's health score drop to red without a check-in.

**Practice and customer readiness (v4.103.0).** Each customer on the board has the same readiness card and **Record evidence** form as a deal, for the customer-success practice that applies (onboarding and time to value, adoption recovery, churn risk and service recovery, renewal readiness, expansion), and a chip that shows whether the customer is **active** or **churned**. Onboarding complete and value demonstrated are two separate states: finishing the onboarding tasks does not show that the customer got value. A churn score does not state its cause; the cause is recorded as evidence or stays missing. The customer's **Lifecycle** panel (CRM Workspace and Customer Intelligence) lists renewals, expansions, lapses, churn and reactivations and the history of every health and churn-risk change with its reason. **Mark churned** (with a reason) keeps the customer and its history and takes it out of renewals and upsell lists; **Reactivate** reverses it. Each open situation (a churn-risk, renewal, inactivity, expansion or stalled-onboarding finding) becomes one task for the customer-success agent, with the practice's steps.

## Appointments

**Route:** `/appointments`

**Venture-aware since v4.42.0, with Appointment Intelligence since v4.43.0.**

The admin home for the Appointment & Engagement Engine. Scheduling is a real part of how ErezAgent runs your business, not a separate calendar bolted on -- a booked meeting is tracked the same way a mission or a deal is: what it's for, what was prepared for it, what happened, and what it led to.

### Setting up appointment types

An **appointment type** is a reusable template for a kind of meeting -- Sales Discovery, Technical Consultation, Executive Review, Customer Success Review, and others you define. Each type sets who it's for (external, so a customer can book it, or internal-only), duration, notice period and booking window, meeting provider (Google Meet is the one wired provider; Zoom and Microsoft Teams are listed but have no meeting integration yet), and an optional intake questionnaire plus a list of documents you want attached before the meeting. A venture picker in the top bar filters every tab and scopes new types, resources, and availability windows to one venture instead of always being tenant-wide; a venture-scoped, externally-bookable type shows its real public Booking Page link right on its card. You also manage bookable resources (rooms, equipment, demo environments) here.

To schedule a meeting yourself, open **Appointments**, choose **New Appointment** on the Upcoming tab, pick the type, the start time and, optionally, the customer, a title and the attendee's email. ErezAgent checks the time against your availability hours and existing appointments and tells you why when it cannot be booked.

**Meeting hours.** On the **Availability** tab, one window can cover several days of the week at once (for example
Sunday to Thursday, 09:00 to 17:00). Each window can be edited or deleted, and a window that overlaps another one on the
same day is refused with a message. If a venture's connected calendar cannot be checked (for example the connection
expired), the booking page offers no times and tells visitors that online booking is paused and that they can send a
message; owners get one notice a day until the calendar is connected again, and the Readiness Check shows the cause.

**Calendar invitations (v4.107.0):** when a booking is created or moved, Google Calendar now e-mails the attendees the invitation or the update. Each appointment type has a **Google Calendar e-mails** choice on the Types tab: **E-mail all attendees** (the default), **E-mail outside attendees only** or **Send no e-mails**. Choose **Send no e-mails** for a type whose bookings should stay quiet. A booking writes one calendar event; a move changes that event instead of creating a second one.

### The customer booking page

Every venture gets a real public booking page at `/book/{venture_id}` -- share it anywhere: your site, an email signature, a proposal. No login required. The page carries your venture's name (or the brand name you set) and says where each meeting type happens: In person, Video meeting or Phone call. Your availability hours count in the timezone you set them in, and a time that is already booked is shown as taken. The customer follows three clear steps (choose a meeting, pick a day, enter their details) and sees a confirmation with what they booked. The times offered on a day are the real free times: your opening hours, minus meetings already booked and busy times in your connected calendar, shown in the customer's own time zone; when a day is full the page says so and offers the next day that has room. Two people can never book the same time. When no meeting types are open yet, the page explains this kindly and offers to send you a message instead. All customer pages (support, booking, documents and records) open in your venture's language and let a visitor switch between English, Hebrew and Arabic with a small selector in the header; Hebrew and Arabic read right to left. Every support request gets a short reference such as ER-7K4M2Q, shown to the customer when they send it and on their request page; type it in the search box of the AI Service Desk to find the case. You can add links to your own privacy policy and terms of use (Ventures, Customer pages, Name, logo and color); they appear in the footer of the customer pages. A customer sees only externally-bookable types, checks real availability (your actual calendar and existing bookings, never a guess), and requests a booking with their email; a one-click verification link (shared with the Customer Support Portal) lets them return later and see their own upcoming and past appointments, with the ability to cancel. A venture can claim its own custom domain for its booking or support page (Ventures, below) so this never has to live on ErezAgent's own domain.

### When the calendar could not be written (recovery hold)

If ErezAgent is on a recovery hold (after a restore, a recovery on a new machine, or when another copy of your business is live), a booking, cancellation or move is saved, but your calendar is not written, because that also e-mails the attendees. The appointment says **Calendar: waiting**. After the owner releases the hold, each one shows **Calendar: needs your decision** until the owner chooses, in Backup Center, Recovery, whether to write it or leave the calendar as it is (the data may come from a restore, or another copy of your business may have changed the same meeting). **Calendar: not updated** means the calendar refused the write; the reason is shown and it is tried again, and if it keeps refusing the owner is asked to decide. Your customers' booking page never shows any of this.

### Booking in plain language

Ask directly in chat or the command bar -- *"Book a technical consultation with Acme Corp for next Tuesday afternoon"* -- and ErezAgent infers the venture and appointment type from context, books it when confident, and asks a real clarifying question when a customer name or type is ambiguous rather than guessing.

You can also ask for a Google Meet with a customer by voice, in Telegram or on the phone (see Arrange a Google Meet in your own words). A venture's meetings use that venture's own Google connection; if the venture has none, you are asked to connect one, unless an owner chose **Use this connection for every venture** on the workspace's Google connection. Each appointment with a Google Meet link has a **Join** button.

**A change that waits (v4.116.1).** When a booking, a new time or a cancellation needs your approval because it e-mails people outside the workspace, the page and the phone say that it waits and offer **Open Approvals**; the appointment stays as it is until you decide.

**Reminder e-mails to customers.** On the Types tab, each appointment type has **Send customers a reminder e-mail the day before**. Clear it for a type whose customers should not get one.

### Before and after the meeting

Ahead of an appointment, ErezAgent prepares a real **Engagement Brief** grounded in your actual history with that customer or project -- prior conversations, open commitments, past decisions -- honest about gaps rather than inventing history to sound complete. Since v4.43.0, the brief also surfaces **Decisions Needed** (what this meeting must actually decide, given your real open commitments) and a **Recommended Meeting Outcome**, both reasoned only from real evidence. You can also set a real **meeting objective** when booking, and ErezAgent tells you afterward -- yes, partially, no, or unclear -- whether it was actually achieved.

After the meeting, give ErezAgent your notes (or let it use the Google Meet transcript your Google account already holds, when one is available; ErezAgent does not record or transcribe meetings itself) and it produces a summary, the real decisions made, and action items that become tracked commitments alongside your other open loops. Depending on the meeting type, a confirmed outcome updates the right part of ErezAgent automatically: a decision tied to a project becomes a real timeline entry; a risk raised in *any* meeting -- not only a dedicated customer-success review -- now moves that customer's health and churn tracking; a new opportunity carries the actual text raised in the meeting, not a generic summary; anything needing real follow-up work is proposed as a governed action, still requiring your approval. An unanswered question resurfaces in your next brief for that same customer instead of being forgotten. A follow-up email is drafted for you but **never sent automatically** -- it goes through the normal approval step like every other outbound action.

**Meeting transcripts.** After a venture meeting held on Google Meet, ErezAgent fetches the meeting's own transcript and keeps it with the appointment. The appointment's **Transcript** panel says where it stands: waiting, stored, none recorded, not available on this Google plan, or that Google needs to be connected again; **Ask Google now** asks again. Transcripts exist only where your Google plan records them. They are kept for 365 days by default; an owner can change this for the venture in the same panel (**Keep this venture's meeting transcripts for (days)**, **Save**). When a transcript is removed, the meeting's outcome stays. The assistant reads a transcript, for example to draft the outcome, only when AI analysis is allowed in Settings. Meetings booked before this update do not get a transcript automatically.

Commitments coming due, and any already overdue, surface as real attention items; a customer relationship that's gone quiet with no pending activity is flagged the same way. Once an outcome is confirmed, you can ask ErezAgent to propose the next meeting -- it drafts type/objective/attendee for your review, but never books it itself. A summary on this page shows which meeting types actually convert to real pipeline value, broken down by venture.

## Revenue Center

**Route:** `/revenue`

Deal pipeline and revenue events across four tabs: **Deals** (list view, with stage badge, USD/ILS value, probability, weighted value, and Win/Loss reason capture that feeds a recurring-pattern check into Strategic Lessons), **Pipeline** (the same deals as a Kanban board by stage, filterable by venture since v4.87.0), **Attribution** (campaign -> deals -> revenue rollup, with a venture filter when you manage more than one), and **Billing** (below). The header shows only figures that exist, with no sample data: pipeline and weighted value, won deals, cash collected this month, and contracted recurring revenue (MRR) from active subscriptions only; when your Company priority has a revenue target, a goal bar shows progress toward it. A **Needs Action / At Risk** panel surfaces stalled deals, at-risk customers, and renewals due within 30 days automatically. Deal stages are one list of fourteen (the first is **prospecting**, formerly prospect), and the deal readiness card of the Sales page is available here too (v4.103.0).

**Billing (v4.89.0)** is for owners and operators (only owners change things) and has five sections. **Overview** shows, for a month, open drafts, unpaid, overdue and paid invoices, the outstanding balance and cash collected. **Usage** shows what the usage ledger recorded (AI usage and cost, actions, agent runs, capacity), lets an owner add a dated adjustment with a reason, and exports a usage report for your vendor. **Statements & invoices** generates a usage statement from the ledger (prices come only from the unit prices you set; unpriced lines are flagged), drafts and finalizes invoices, and downloads PDF or DOCX documents or sends them by governed email; voiding and credit notes need an owner approval. **Payments** lists and records payments, reverses a wrong one, and imports a bank CSV with a preview. **Integrations** connects your accounting system: signed webhooks, API tokens and exports. Every document is labeled as a usage statement or invoice draft, not a tax invoice. How you are billed or bill others -- metering (you record payments) or a gateway -- is set in Platform Management -> Billing Setup.

Beyond manual entry, ErezAgent can run the front end of your sales pipeline for you: point a web form, automation, or chat widget at the acquire endpoint and every submission becomes a deal automatically; the CRO agent qualifies it and drafts a priced quote with a real payment link (Stripe, PayPal, Rapyd, or Pelecard, whichever you've configured and entered in Billing Setup) -- routed to Approvals like any other outreach. Once a customer's contract approaches its end date, a **RENEWAL DUE** badge appears on their Customer 360 record (below) and **Send Renewal** drafts a renewal email automatically; healthy, low-churn-risk customers show an **EXPANSION CANDIDATE** panel for a consultative upsell pitch. Renewal drafting also runs on a daily schedule for anyone entering the window, so nothing depends on you remembering to check -- it still only ever produces a draft. If you already run HubSpot, Salesforce, or Pipedrive, every newly captured lead syncs out to your existing CRM automatically (best-effort; capture in ErezAgent never depends on the sync succeeding).

## Ventures

**Route:** `/ventures`

Your venture portfolio -- each product or business you're building, with its own wallet, spend gate, and P&L. A wallet enforces daily/monthly spend limits (fail-closed: if the gate check itself errors, the action is blocked, not allowed); live P&L tracks revenue, expenses, gross/net profit, MRR and ARR (from contracted recurring subscriptions only), ROI, burn rate, and runway; and rule-based recommendations surface Scale / Pause / Shutdown / Continue with a rationale and confidence score.

**Act on a recommendation directly (v4.46.0):** the Recommendations tab's Scale/Pause/Shutdown cards now have a real **Apply** button next to each recommendation, calling the same pause/resume/shutdown/scale endpoints directly from this page -- Shutdown asks for confirmation first.

**Status and starting a venture (v4.95.1):** each venture card names its status (Draft, Active, Paused, Shut down). A new venture is a draft; the owner starts it with **Activate** on its card, and a paused venture has **Resume** (owner or operator). **Pause** (owner or operator) and **Shut down** (owner, after a confirmation) are on the card too, and so are **Archive**, **Reopen** and **Delete** (owner; only a venture that owns no data can be deleted). **Edit** (owner) changes the venture's name, slug, business language, description, domain, public URL, providers and market. A shut-down or archived venture no longer counts toward your plan's venture limit.

Each venture card's P&L block sits alongside a separate real "AI cost to build/operate" figure, kept deliberately apart from P&L so your revenue/ROI numbers never silently change. A **Customer pages** button opens one panel for everything the venture's customers touch -- the support, booking and document collection page links, name, logo and color, a support e-mail address and an embeddable support widget snippet for external sites; its **Self-Service Domains** section lets the venture claim a custom domain for its Booking or Support page, which goes live automatically once you add the DNS records shown and they are verified. If you've configured an External Representative Persona for the venture (Group 6), the public Support and Booking Portals show that Persona's real name and avatar instead of the generic "Support" label.

**Venture Foundation (v4.64.0):** a **Foundation** button opens that venture's own identity -- its own mission, target market, and business model, separate from your general Company Foundation (Group 4). Board deliberations, individual agent actions, and customer-facing communications for this venture now reflect its own Foundation alongside your Company Foundation, not instead of it. Often created automatically: when the Executive Board researches and approves a path that results in this venture being created, a draft Foundation is derived from that same approved recommendation, waiting for you to review and activate -- it never goes live on its own. You can also set or edit it manually, or attach a document in Executive Office chat and click "Set as Venture Foundation" while this venture is in focus.

### Venture lifecycle

Each venture moves through a 10-stage lifecycle, shown as a colored pill on its card: idea -> building -> internal testing -> beta -> public -> growing -> revenue positive -> scaling -> maintenance -> sunset (terminal). Not every transition is valid -- the system enforces a defined transition map, and an attempt to skip stages is rejected. Advance manually from the card's dropdown (only valid next stages are offered), or let the background lifecycle sensor auto-advance building -> internal testing when a launch's deploy step completes, and flag sunset risk (ROI below -20%, 90+ days active, under 10% budget remaining) as an Immediate attention signal -- advisory only, never an automatic state change. Each card links to a full transition history.

### Customer pages: what your customers see (v4.107.0)

Each venture has pages your customers open without an account. Open **Ventures**, choose **Customer pages** on the venture's card, and the panel lists each page with its address, **Copy** and **Open**.

| Page | What the customer sees | What makes it live |
|---|---|---|
| **Support** (`/support/your-venture`) | A form to describe the request. After sending, a short reference such as ER-7K4M2Q and a page where they follow the request and reply. | Always available. |
| **Booking** (`/book/your-venture`) | Three steps: choose a meeting, pick a day and time, enter their details. Then a confirmation of what they booked. | At least one meeting type customers can book, and opening hours. |
| **Documents** | Their own list of requested documents, with upload and the reason when a document was not accepted. | Reached only through the secure link in a document request you send. |
| **Customer record** | The fields and actions you allowed for that record type. | Reached through the record's own link. |

- **Languages.** The pages open in the venture's business language and a visitor can switch between English, Hebrew and Arabic in the header. Hebrew and Arabic read right to left. Set the venture's language with **Edit** on the venture card.
- **Reference numbers.** Every support request gets a reference. It is shown on screen when the request is sent and on the customer's request page (no confirmation e-mail is sent for a new request). Type the reference in the search box of the AI Service Desk to open the case.
- **Privacy policy and terms links.** In the Customer pages panel, under **Name, logo and color**, fill **Privacy policy address** and **Terms of use address** (https addresses) and save. They appear in the footer of every customer page; while they are empty nothing is shown.
- **Booking: meeting types and opening hours.** In the panel choose **Set up meeting types and times**. On the Appointments page add a type that customers can book (audience: external), then add your availability hours. The page offers only real free times: your opening hours minus meetings already booked and busy times in your connected calendar. Until a type is open the page says so kindly and offers to send you a message.
- **Documents: how a request reaches a customer.** In the customer's checklist (CRM Workspace or Document Collection) choose e-mail or WhatsApp and **Send request**, then approve it. The customer receives the list of documents with their own secure link. There is no public address to share for documents.
- **Automatic support replies.** The checkbox **Send AI support replies (e-mail and portal) without my approval** decides whether the AI's replies go out by themselves. When it is off, every reply waits on the Approvals page until you send it. Even when it is on, a reply that mentions an amount, a refund, a legal promise or an outside link is held for you. It is off for a new venture. After upgrading to v4.107.0 it is on for ventures that already had a connected support mailbox; a venture that used only the portal should turn it on to keep portal replies automatic.
- The pages scroll and read well on a phone, and follow your logo and color.

## Venture Commerce

**Route:** `/venture-commerce`

A venture's own product, subscription, and refund lifecycle for **its own end customers** -- structurally separate from your own Plan & Billing (that's what you pay for ErezAgent; this is what a venture's customers pay the venture). Select a venture from the venture switcher first -- this page is always scoped to one specific venture, never "all ventures."

- **Products** -- define what this venture sells. Each product follows the venture's billing method or is **Metering only**. With **Metering**, no checkout is created: the subscription is billed from usage statements and invoice drafts and you record payments when they arrive. With **Stripe** or **PayPal**, the customer completes a checkout through the venture's own connected payment credential. Rapyd and Pelecard are not available here.
- **Prices** (on the Products tab) -- add one or more prices to a product (amount, currency, billing interval, optional trial days). A price's real id is shown right after you create it -- you'll need it to start a subscription checkout.
- **Subscriptions** -- start a real checkout for an existing customer: pick the product, the price, the customer, and a payment provider, and a real checkout session opens. Status (trialing, active, past due, canceled) reflects what the provider actually reports. Cancel immediately or at the end of the current period.
- **Refunds** -- request a refund the same governed way every other refund in this system works: it creates a real Action and Approval, and only actually processes once you (or another owner) approve it from Approvals -- never an immediate charge reversal.
- **Usage** -- define the usage units your venture charges for (label, unit, optional price per unit) and see per-customer usage for a month; your own system reports events against a unit.
- **Billing** -- this venture's billing method and gateway credentials (the same screen as Billing Setup, with the venture's own credentials). A method change needs owner approval.

Tax on a subscription's checkout is calculated automatically when the customer's country is known, using the same real tax engine (`v4.77.0`) Domain A billing uses -- never a flat guessed rate.

## Launch Infra

**Route:** `/launch/infrastructure`

Infrastructure provisioning for new ventures -- hosting, domains, databases, and CI/CD for a new product launch. ErezAgent uses a shared infrastructure model: one modest server runs a reverse proxy, and each venture gets its own subdomain, keeping cost minimal as you add ventures. Five tabs cover Providers (Hetzner for hosting, Cloudflare/Namecheap for DNS, Resend for transactional email, PostHog for analytics -- each configured independently via `.env`), Deployments, DNS Records, Emails, and Analytics. Server provisioning always requires approval regardless of budget; DNS creation and read-only analytics queries don't touch the spend gate.

**Add DNS record and Provision a server (v4.99.0, owner only):** a request that needs approval answers "approval required" and does nothing; the form shows "Waiting for your approval" with a link to the approval and a **Continue** button, which repeats the request once after you approve. A cost above the venture's reserve, daily or monthly cap, or the workspace-wide monthly cap, is refused with the reason.

**Railway + Fly.io (v4.58.0):** the Providers tab also has Railway and Fly.io rows with their own **Connect** button -- add your own API token (and, for Fly, an org slug) directly from the UI instead of `.env`. Once connected, they're selectable as a venture's deployment provider from Launch Center. The Deployments table now shows a Region and Est. Cost/mo column for every deployment.

## Customer Intelligence

**Route:** `/customers`

Your CRM layer -- customer records, interaction history, enrichment data, and AI-generated insight per account. The list shows a color-coded health bar, churn-risk badge, ARR, days since last contact, and open incident count, filterable by tier/health/risk. Selecting a customer opens **Customer 360**: KPI tiles, a contacts tab, an incidents tab, and an **AI Recommendation** section that runs health recomputation, churn-risk classification, and a full AI briefing in sequence on request.

The **Contract panel** shows a **RENEWAL DUE** badge and **Send Renewal** button for anyone within 90 days of their contract end date -- clicking it has the CRO agent draft a renewal email with a live payment link and route it through Approvals. A **BRAND & CREATIVE** panel near Expansion has a **Request Brand & Creative Work** button that opens chat pre-filled to generate that customer's own brand identity and an initial creative set -- the same identity a delivery project for that customer automatically pulls into its design context. A **delete** control (owner only) is available from the Customer 360 header, with a confirmation step; a customer who left is marked churned instead, which keeps the record and its history (v4.103.0). The system also monitors every customer automatically, sending Attention Feed signals when health drops below 40, churn risk goes high/critical, a strategic/standard customer goes 30+ days without contact, or a P1 SLA breach occurs.

Review this before any customer conversation, and check contracts approaching renewal proactively rather than waiting for them to lapse.

## CRM Workspace (v4.78.0)

**Route:** `/crm`

One unified view of a customer, pulling together everything already tracked elsewhere in ErezAgent -- contacts, deals, projects, support cases, subscriptions, activity timeline, and next actions -- instead of hunting across separate pages. Search across customers and contacts, scoped by venture the same way Customer Intelligence is.

Selecting a customer opens their workspace: related records grouped by type, next actions with due dates (an overdue one surfaces in the Attention Feed automatically), and a unified activity timeline spanning deals, support cases, documents, commerce, and appointments -- not just the notes you add by hand. Since v4.116.1 the timeline also shows a confirmed meeting outcome and an e-mail that was sent, marks a cancelled meeting as cancelled, and writes every entry as a sentence in your language. A **duplicates** view surfaces AI-proposed matches when two customer or contact records likely refer to the same person or company -- review and merge them yourself; nothing merges automatically. **Import from CSV** lets you bring in a customer list with a dedup preview before anything is written, so you decide row by row whether to create a new record, merge into an existing one, or skip it.

See **Customer Operating Intelligence** below for what needs attention with a customer, the AI Customer Brief, and the portfolio-wide attention view.

## Document Collection (v4.78.0)

**Route:** from a customer's CRM Workspace or Customer Intelligence page

Create a reusable checklist of documents to request from a customer (e.g. "Government ID", "Proof of address") -- either from a saved template or built ad hoc. Each requirement moves through a real status as it progresses: missing, requested, received, needs review, accepted, rejected, or waived, with a full history of who changed what and when. A file arriving does not automatically count as accepted -- that is always a separate, deliberate decision.

**Conditional documents (v4.88.0):** in a checklist template, tick **Only when a condition holds** on an item to require it only for some records, for example a second ID only when a "customer type" field is "self-employed", or only once the record reaches a given stage. The checklist updates automatically when the record changes; rules can also add a requirement to a record's checklist.

**Requesting documents:** choose a channel (email or WhatsApp -- WhatsApp needs to be connected first, see Connectors) and send a request or reminder. Every send requires your approval first, exactly like any other governed outbound action. A reminder respects each contact's quiet hours and opt-out preference, and the same reminder will not go out twice in a short window even if you ask for it again.

**Sending and following a request:** in the customer's checklist choose email or WhatsApp and press **Send request** (or **Send reminder**). It appears in the Approvals queue; approving it sends it to the customer, with a link to their document page and how to reply. The checklist shows where each request stands: waiting for your approval, approved but not sent (press **Send now**), sent, or not delivered, with the reason in plain words. Asking again for the same documents while the first request is still open returns that request instead of a second one. Under **How this contact wants to be messaged** you can stop messages on a channel or set quiet hours; a customer who replies STOP on WhatsApp is opted out of WhatsApp requests. If the contact's quiet hours are on when you approve a request, it is held and sent automatically once they end (checked every 15 minutes); you can also press **Send now**. A contact who opts out in the meantime is not messaged.

**When it is not known whether a request was sent (v4.107.0):** if the mail or WhatsApp service gave no clear answer, the request shows that its delivery is unknown. Check with the customer or in your sent mail, then use **Send again**, which asks you to confirm first. While a request is still being sent there is no **Send again** button.

**Rejecting or waiving a document:** **Reject** and **Waive** accept an optional reason, which the customer sees on their document page. A rejected document can be uploaded again by the customer, or by you, and goes back to *Received*. In the Review Queue, **Dismiss** sets a wrong or unreadable file aside, and **Waive** marks the document as not needed.

**Receiving documents:** a customer can reply by email or WhatsApp with the file attached, or upload it themselves through their own customer portal (the same portal used for support and booking). AI proposes which checklist requirement the file satisfies, showing its confidence -- a confident match advances the requirement automatically, anything uncertain lands in the **Review Queue** for you to resolve by hand. A scanned (non-text) PDF is not auto-classified; it lands in the review queue for a human decision rather than being guessed at. A photographed document (an image) is read by AI only after the owner turns on AI-analysis consent (Settings > Data & Privacy); until then it also lands in the review queue.

**Viewing a submitted file (v4.87.0):** each submission in the **Review Queue**, and each file listed under a requirement in the customer's checklist (including files the customer uploaded in their portal), has a **View file** button that opens the original the customer sent. Access is limited to your own tenant (and, for venture staff, their own venture), and every view is recorded in the Audit Log.

## Customer Operating Intelligence (v4.79.0)

**Route:** from a customer's CRM Workspace, or from Executive Office chat/voice

**Needs attention:** each customer's workspace now opens with a **Needs Attention** section -- open findings like churn risk, a renewal approaching, a stalled deal, an overdue document, an SLA breach, a payment issue, or an overdue follow-up. Each finding shows a confidence label (**verified** when it traces directly to a real record, **inferred** when it's an AI judgment) and, where a direct action exists, an **Execute** button that either sends a governed reminder or hands the task to you as a real to-do -- nothing executes without this explicit step. A portfolio-wide **Needs Attention** tab on the CRM Workspace page lists every customer across your business needing attention, filterable by venture, finding type, and severity. Since v5.0.0 owners and operators can also **Dismiss** a finding with a reason, on the web and the phone.

**AI Customer Brief:** click **AI Brief** from a customer's workspace to generate a governed, versioned summary -- a risk assessment and a recommended focus, grounded only in that customer's real account data. Every section is labeled verified, inferred, or missing, so you always know what's a fact and what's the AI's own read. Ask for it by voice too ("brief me on Acme Corp") -- Executive Office speaks back a one-sentence summary while the full brief is available on screen.

**Ask Executive Office about a customer:** you can now ask about a specific customer's findings, next actions, or commercial status by name -- typed or spoken -- even without that customer open on screen ("what does Acme Corp need from us"). You can also ask what's waiting on you versus waiting on the customer, which customers need attention right now, or which renewals are coming up in the next 30 days.

**Unified timeline:** the customer workspace's activity timeline now spans every subsystem -- deal stage changes, support case updates, document requests, commerce events, and appointments -- alongside your own manual notes, all in one real, chronological view.

## Licensing Department

**Route:** `/licensing-dept`

License management for the ErezAgent platform you distribute to customers -- this is for you as the platform provider, not your end customers' own use of the app. Tabs: Dashboard, Products, Licenses, Customers, Activations, API Keys, Provider Console, Events, Audit Log, and (owner-only, on the platform owner's install) Platform Licenses. Platform Licenses has **Licenses** (issue, download, revoke), **Customers** (contracts, invoice drafts, payments, renewals, license updates and usage reports for the customers you license directly) and **Signing key** (rotate the key licenses are signed with; customers need no action, but rotate only after they have upgraded to v4.89.0 or later). Since v4.120.0 it also has **License server**: the sales, payments, installations and license file requests that arrive from the customer portal, the publication of your catalog to the portal, and the requests you send to the license server (revoke or reinstate a license, sign a requested license file, add an existing customer, grant a subscription, withdraw a release), each after your own approval in the web app. **Provider Console** shows a volume tier charge preview for your managed installs and an owner-only form to record each install's usage report, with its history. Registering a managed install and recording its usage need a license with resale rights.

**Fleet** *(since v4.94.0, owner account on the platform owner install)*: **Route:** `/fleet`. Shows the installations you enrolled for your customers, as they report themselves: version, health, security, AI provider status, license and last contact, next to your own billing records. Create an installation to get a one-time enrollment string for the customer owner, send plain-text notices that installations can answer, assign informational service packages, and generate service reports. Nothing in Fleet changes a customer's server, and a report e-mail is only sent after you approve it in Approvals. On the **Provider staff** tab you can invite your team into one of five roles (NOC, support engineer, security operator, billing operator, auditor), choose the customers each person may see, and deactivate a person; staff sign in with their own account and see the Fleet page only, with just the controls their role allows. See `docs/UI_GUIDE.md` for the screen reference.

---

# 10. Cloud Ops

Infrastructure and operations management for your hosted environments. Both screens show only data recorded in ErezAgent or measured on this installation.

## MSP Operations

**Route:** `/msp`

For managed service providers, IT consultants, and anyone managing multiple customer environments. An **Overview** tab shows portfolio KPIs and a health-distribution chart; **Customers** shows per-customer health cards (score, SLA %, ticket counts, ARR, renewal-risk badge) with full add/edit/delete; **Renewals** surfaces high/critical renewal risk sorted by severity, with a **Draft Renewal Outreach** action producing a ready-to-send message grounded in that customer's real account data; **SLA Reports** generates a markdown compliance report per customer or across all. QBR briefings, SLA reports, and renewal outreach are all written by a real AI pass over the customer's actual account data, and account-level data isolation keeps each customer's health/SLA/renewal data scoped strictly to their own account. Attention Feed signals fire automatically for renewals due, SLA at risk, and critical health.

## Infrastructure

**Route:** `/infrastructure`

The health of this installation: its services, request rate, error rate, response time, live connections and database connections, with recent history.

---

# 11. Governance

Controls, security, and platform oversight.

## System Health

**Route:** `/system-health`

Three tabs. **System Health** is a real-time dashboard covering every major component -- API, database, Redis, worker, connectors, license validity, security service, sandbox executor, document renderer, and Support channels -- each with a green/amber/red status. **Readiness** (v4.65.0, owner-only to run) answers a deeper question than a config checklist: is this installation actually ready to operate. Each of 9 areas -- core platform, AI providers, semantic retrieval (embeddings), the Executive Board, execution/approvals, capabilities, notifications, security, backup -- is checked for real and stated as VERIFIED, CONFIGURED BUT NOT VERIFIED, NOT CONFIGURED, FAILED, or NOT APPLICABLE, never a bare pass/fail. Click **Run Check Now**, or it runs automatically after install and after a real upgrade. **Diagnostics** is the setup checklist and preflight verification: confirms required environment variables are configured, connections are reachable, and migrations are current. Check the System Health tab daily (or whenever something feels slow); use Readiness before trusting the system with real missions; use Diagnostics during initial setup or after a major configuration change.

## Custom Departments

*(Formerly "Departments" -- renamed v4.46.0 to distinguish it from the fixed workforce department pages elsewhere in the sidebar, such as Engineering Department under Workspace -- this screen manages dynamic cost centers, not those.)*

**Route:** `/departments`

The real department hierarchy -- each department's agent count, trailing-30-day AI spend, and monthly budget with a utilization bar (green/amber/red by how close to budget it is). Create new cost centers here and set their monthly budget.

**Full management controls (v4.46.0):** a department card now expands into a real edit view -- rename, adjust budget and alert threshold, delete with confirmation, and manage which agents belong to it, including setting a real department head with a star toggle. A name-collision guard steers you away from naming a cost center after one of the fixed department pages (Engineering, Sales, Growth, Product, Finance).

Use this to see which department is driving AI spend, or to set/adjust a budget before it goes over.

## AI Service Desk

**Route:** `/incidents`

Incident and service-request tracking with AI-assisted analysis. Severity tiers run P1 (Critical, 4h SLA) through P4 (Low, 72h SLA). Open an incident and click **Analyze** to get a root-cause analysis with a confidence score and a remediation runbook, whose medium/high-risk steps each carry an **Approve** button -- approving one is a real governance action that creates an Action, an Approval, and an Audit Log entry, so every risky remediation step stays fully traceable. **Mark Resolved** persists resolution notes to the database. A **Close Incident** button appears once an incident is Resolved -- a distinct, final step beyond Resolved. P1 incidents fire automatic attention signals on creation and on SLA breach (the highest urgency in the system).

**Automated mail to review (v5.0.0, owner).** If a support mailbox was connected before v4.121.0, cases that were created from automated mail (no-reply senders, bounces, Google system notices) are listed under **Automated mail to review**, with the customer and any reply still waiting for approval. The section is hidden when there is nothing to review, and nothing is changed for you: open a case to close it, and reject a waiting reply in Approvals.

## Support Analytics

**Route:** `/support-analytics`

**(v4.14.0)**

Customer Operations dashboard for support cases -- case volume, open backlog, SLA breaches, escalation rate, per-skill performance, and blended cost-per-resolution, filterable by venture. Check weekly for trends, or when verifying a specific support skill's performance.

## Backup Center

**Route:** `/backups`

Backup management -- schedule, status, and restore for database snapshots and configuration exports. A daily full backup runs automatically (database dump, vault archive, config archive, combined with a SHA-256 checksum, stored locally with optional S3/NFS upload); create additional schedules with a cron preset or a custom expression, choosing backup type (full/db/vault/config) and retention period; **Edit** on a schedule changes its name, timing and retention (recovery-point timing is set in the Recovery tab, and turning recovery on keeps your regular schedule). On any completed job: **Verify** re-checks the checksum, and **Restore** opens an inline confirmation with a **Validate (dry-run)** option that checks archive integrity without touching live data, plus a full **Restore Now**. A backup with no schedule (from **Backup Now**, or from a schedule you deleted) is kept while it is among the newest 10 or younger than 30 days, then deleted automatically with its archive file; the newest completed backup is never deleted automatically, and the Jobs tab shows how many backups the next daily run will delete. The owner can also delete a completed backup with **DELETE**: the archive file is deleted too and the backup can no longer be restored. Verify weekly that backups are completing, and test a restore quarterly.

## Audit Log

**Route:** `/audit`

Two tabs. **Full Audit Log** is the immutable, append-only record of every system action -- who did what, when, with what result; it cannot be edited or deleted. **Actions Journal** is a filtered view of agent-initiated actions specifically, easier to scan day-to-day. Use the full log for compliance and security review, and the journal for routine agent-activity review.

---

# 12. Workspace

The operational workspace for projects, engineering, growth, and internal process automation.

## Conversations

**Route:** `/conversations`

Three tabs. **Conversations** logs every conversation between you and agents, searchable by agent, date, or keyword. **Approval Chains** lists your multi-step approval chain templates, with a **New Template** button. **Agent Chat** is a live chat interface -- select any agent and send it a direct task or question; the response streams and genuinely runs as the selected agent, not always the CEO. It has a mic button for voice input and a paperclip for document attachment, and any pending approval for that agent shows inline in the conversation instead of requiring a trip to the Approvals page. When an agent generates a document or presentation here, the reply includes a real, clickable download link. You can also ask for a pure business goal here or from the command bar (see Overview, "Issuing Commands") and get a ranked shortlist of real opportunities back.

## Projects

**Route:** `/projects`

**Deploy waits for approval (v4.91.0):** choosing **Deploy** on a project creates a pending approval in Approvals; the build starts only after an owner approves it, and the page tells you that approval is needed.

Deleting a project is owner-only. The confirmation states that the project, its containers and images, and its source folder are removed and that this cannot be undone; if another project of your workspace uses the same folder, the files are kept while it exists.

Real, running software projects ErezAgent builds and operates for you, each backed by its own isolated sandbox container. Deploy, stop, and monitor build logs and health from the list; a project moves through scaffolded -> building -> running (or failed, with an auto-restart retry loop before it's marked failed and an urgent attention signal fires). If a build genuinely crashes partway through, the mission's own conversation now narrates the failure plainly so you know it needs a retry, instead of the run just going quiet.

Each project's detail panel has four core tabs -- **Overview** (status, health, version, ports, internal URL, originating mission and real cost-to-build, linked deal value when tied to one, a **Publish** panel covering automated Cloudflare/DNS publishing, manual/BYO publishing, or an Unpublish control once live, and a **Request Change** panel that describes a change in plain language and re-enters the build/test/fix pipeline against this exact project), **Architecture** (the deterministic 12-field stack record an agent loaded before writing any code), **Decisions** (every significant technology choice logged, with type, impact level, and rejected alternatives), and **Timeline** (a chronological journal of deploy/build/decision/revenue/customer/incident events).

The **Customer Asset** tab is where a customer-solution-delivery project gets deployed and formally accepted -- see Mission Control (Group 3) above for the full requirements-to-blueprint-to-acceptance flow, including the Android delivery path.

## Engineering Department

**Route:** `/engineering`

Every launched venture automatically owns a persistent Engineering Department; select a project from the dropdown at the top to view or initialize one manually for an existing project.

Seven tabs. **Department** shows the engineering agent role cards (Engineering Manager, Software Architect, Backend/Frontend/DevOps/Database/Security/QA/Performance engineers, Release Manager, Technical Writer) plus a compact Quality Overview and a **Repository Health** widget -- a composite 0-100 score from test coverage, dependency security, code complexity, and open TODOs, with a delta against the previous scan, file/line counts, vulnerability count, and a language breakdown; click **Rescan** for an immediate fresh scan (it also runs automatically every few hours). A detected issue auto-creates a matching Tech Debt item (a vulnerable dependency as critical/security, low coverage as high/testing, high complexity or excess TODOs as medium/low code-quality items).

**Sprint** is a Kanban board (To Do / In Progress / In Review / Done); a **Parallel Work Streams** panel at the bottom lets the Engineering Manager break a large task description into parallel streams across four dependency waves (database first, then backend/auth, then frontend/tests/docs/deployment, then monitoring) -- type a task and click **Decompose**. **Backlog** lists unassigned work items. **Tech Debt** is the debt register with severity counts and per-item business/security impact. **Quality** shows 8 score cards (Architecture, Maintainability, Security, Performance, Testing, Documentation, Deployment Health, Repo Health) plus operational metrics (velocity, lead time, cycle time, bug escape rate).

A **Reviews** tab shows automated checks on the project: architecture, security, tests, performance and release readiness. They are rule-based, run on recorded evidence (scans, test runs, the latest certification), list the inputs each check used and are labeled as automated checks, not a human or independent review. A check with no evidence says so, so a project with no evidence is **Incomplete**, never Approved. A session is **Approved**, **Blocked** (with the specific issue), **Incomplete**, **Failed** (a check that crashed or never finished, with the reason) or **Skipped by owner**. Click **Run checks** to start one on demand. The owner can switch on, per project, "Allow the owner to skip a blocked or unfinished check, with a written reason" (off by default); a skipped check shows who skipped it, when and why. The performance check reads a recorded performance test only, and the share of test files is labeled "Test Files", not coverage.

A **Practice** card shows the practice in force for Engineering (including secure development and threat modeling) and the expert reviews still waiting, with links to decide them on Approvals.

An **Evolution** tab watches your project's engineering health and proposes specific improvements -- click **Run Analysis** to read work-stream history, repo health, and review sessions, and get back prioritized proposals (Security Hardening, Process Change, Architecture Change, Roadmap Item, Refactor, Performance) you can **Approve**, **Add to Sprint**, or **Reject** with a reason.

## Growth Department

**Route:** `/growth`

The Growth Division dashboard, scoped to one venture at a time. **Overview** shows a Growth Health Score (0-100) composed of 8 gauges -- SEO, Brand, Traffic, Content, Social, Ads, Email, Web Performance -- and the full department roster (18 roles, seeded automatically per venture).

**Campaigns** are time-boxed initiatives with a budget, channels, and a goal, moving through draft -> active -> paused; the spend/budget bar turns orange past 70% and red past 90%. **AI Draft** on a campaign card opens a modal to generate a real content draft (Hebrew marketing copy, Hebrew SEO/GEO content, or Israeli social content) grounded in that campaign's own name and goal; these skills are active only when your deployment is scoped to Israel.

**Creative** is a 5-column Kanban board (Backlog -> In Progress -> Review -> Approved -> Published) for content tasks. Any generatable task type -- blog post, social post, email, ad creative, landing page, whitepaper, PR outreach -- can be AI-generated with one click; publishing is a high-risk action that always routes to Approvals before a task can move to `published`. A task must be Approved first; the request shows the whole text, channel, campaign, brand check and a SHA-256, expires like any approval and is decided only by the owner in the web app. It is refused when the campaign does not list the channel, is paused, cancelled or completed, or the text contains a phrase from the venture's communication profile. The task becomes Published only when the post went out (with its link) or, for a channel with no connector, when the owner approves its manual release; a failed send leaves it Approved. Campaigns carry an optional audience size and claim class. A creative task backed by an AI-generated image shows a real thumbnail and a critique-quality badge, with a **Regenerate** button for another version at any time; a coordinated multi-asset brief groups its cards together in the board.

**SEO** shows your live SEO debt backlog (severity, category, description, an AI-generated fix proposal) and a health-score sparkline; **Run SEO Scan** triggers an immediate check (also scheduled daily) that calls PageSpeed Insights, checks your home page's title, description and H1, and recomputes the health score; it does not crawl the rest of the site. Since v5.0.0 the responsiveness measurement is Interaction to Next Paint (INP), which replaced First Input Delay. A new Growth department shows no health score and no budget until they are measured or set; a part of the score that cannot be measured yet says **Measurement unavailable** instead of showing a number.

**Google Search Console** (on the **SEO** tab): once Google Search Console is connected on the Connectors page, the owner chooses the venture's Search Console property -- the one that matches the venture's website is suggested -- and from the next daily read the tab shows clicks, impressions, click-through rate and average position for the last 28 days beside the 28 days before, the top search terms and pages, which inspected pages Google has not indexed (pages checked in the last 30 days), and the sitemaps with their errors. A recent day Google has not reported yet is left out until it is, never shown as zero. Pages Google cannot index and sitemaps with errors become SEO items with the steps to fix them, and close by themselves once Google reports the fix. A figure Search Console did not report shows **Measurement unavailable**. Nothing is changed in Search Console. On the same tab the owner chooses the venture's Google Analytics property when the venture has its own Google Analytics connection.

**Design Studio** is your brand asset registry -- logos, colors, fonts, templates, images, icons, illustrations, video, and short-form brand copy -- each starting `pending` until you explicitly approve it, with version lineage via a parent-asset link and an optional vault path reference. Since v4.36.0, a customer you're delivering software for can have its own separate brand identity here too, reachable from that customer's own page in chat rather than a venture's Growth Department page -- and a delivery project for that customer automatically pulls its real colors and assets into the design work instead of inventing a look from scratch.

**Make an avatar video (v4.121.0).**

When an owner has connected HeyGen and turned on avatar videos (Admin Guide), you can ask for a short video in which
the owner's own avatar speaks a script.

1. Open **Growth > Design Studio > Avatar video**.
2. Choose the avatar and the voice. The avatar's own HeyGen voice is selected for you.
3. Choose the language and the size (up to 1080p), and write the script (up to 5,000 characters).
4. Select **Check the request** to make sure the avatar, the voice and the language fit.
5. Select **Ask for approval**. An owner approves the request under **Approvals**, in the web app or on the phone, and
   types the **Maximum you approve** for the video in US dollars.
6. When the video is ready you receive a notice. Open it in Design Studio to play or download it, and approve the
   draft when you are satisfied.

You can also ask the assistant, by text or by voice: *Make an avatar video that says: "Welcome to our new store."* The
assistant creates the request and tells you that it waits for approval in the app. It never sends a video by itself.

A video shows an **AI-generated** badge everywhere it appears, and the label is part of the picture itself; a
publication that uses it must carry the same line.

**Why a request was not created**

| Message | What to do |
|---|---|
| Avatar videos are turned off | An owner turns them on in Design Studio |
| HeyGen is not connected | An owner connects HeyGen under Connectors |
| Consent is missing for this avatar | An owner gives consent in the Avatar video panel |
| The avatar is not ready at HeyGen | Wait until HeyGen finishes verifying the avatar |
| The voice does not support this language | Choose another voice or language |
| The maximum does not fit the venture's spending limit (shown when approving) | Type a lower maximum, or an owner raises the limit or waits for the next period |
| Avatar videos are paused for this venture | A HeyGen charge was above an approved maximum or could not be checked against it. An owner looks at the charge in the HeyGen account and turns avatar videos back on in the Avatar video panel |
| The monthly number of videos was reached | Wait for next month or change the plan |

Design Studio files are approved only with **Approve**, where a file came from (for example Canva or HeyGen) is kept
with the file, and videos and images open in a preview with a **Download** button.

**Intelligence** shows real, reconciled results from Growth's own autonomous demand-generation loop -- spend, revenue, and ROI from experiments the CRO/Growth agents have actually run and measured, kept distinct from manually-entered campaign metrics and staying honestly empty until a real experiment has been measured. A KPI row (total spend, total revenue, average ROAS, average CAC), signal cards (an active campaign with spend but no attributed revenue, or ROAS under 1.0), a per-campaign ROAS bar chart, and a health-score trend line round it out. The CRO agent can also qualify and quote a lead on its own as part of this loop, and an optional Meta Ads connector lets Growth create real paid campaigns, always subject to your approval and the venture's spend limits.

**Which models made the work (v4.111.0).** When an experiment's result is recorded, it lists the models behind its creative assets, with a note that a result also depends on offer, audience, budget and timing. It counts as evidence for a model only when one model made all of the assets; copy or media made outside ErezAgent is not attributed. Where an experiment has no recorded models it says so and counts for no model.

**Outreach e-mails and practice (v4.100.0):** outreach, quote, renewal and upsell e-mails end with the sender and a signed unsubscribe link, and carry one-click unsubscribe headers; the link opens a page with a confirmation button. Growth lessons appear as guidance only after two agreeing experiments of the same venture and channel. Meta Ads spend read from the ad account is added to the campaign's spend once a day (USD accounts only; the ads are created paused). A **Practice** card shows the practice in force for Marketing and the expert reviews still waiting, with links to decide them on Approvals.

## Social Inbox

**Route:** `/social-inbox`

Every inbound social conversation -- public comments, mentions, and (for Facebook, Instagram, and Twitter/X) direct messages -- in one list-and-detail view. The list shows status, channel type, and platform; the detail pane shows the full thread, what it was routed to (a real lead, support case, or product signal), and a Close/Reopen action with no approval gate, the same class of direct action as resolving a support case. Review daily to see what customers and prospects are actually saying without hunting through each platform separately.

## Product Department

**Route:** `/product`

The product-management operating loop: **Signals** (support cases, Growth findings, Opportunity Radar scans, social messages, sales objections), **Opportunities** (clustered from signals, scored and ranked in one list), **Roadmap** (the same list, with how many are still open) and **Learnings**.

**Who reported it (v4.104.0).** Each signal shows who raised it (a customer, contact, lead or social contact) and what kind it is. An opportunity's reach is the number of **distinct identified reporters** of its signals; signals that name nobody are shown as "signals without an identified reporter" and are never counted as customers, and an incident is not counted as demand. Dismissing or unlinking a signal lowers the count.

**Evidence before the Board.** An opportunity is **validated** by a person, and only when its checks pass: a written problem, at least the minimum number of distinct identified reporters (2 unless the owner sets another number in the page's reporter setting), and an outcome target the owner has confirmed. If a check fails the page says "Do not build yet: the problem is not sufficiently evidenced" and lists what is missing; nothing is sent to the Board. **Request Decision** then sends a validated opportunity to the Executive Board with the CPO's position; the Board's text is advice, and the commitment is yours to approve on Approvals. A request that is not decided before it expires returns the opportunity to validated.

**After you approve.** One delivery mission and one proposed requirement are created (nothing is built or approved by that step). The opportunity then moves on its own as the facts appear: delivering when the mission reaches delivery, released when the project is deployed or accepted, measuring once you have set an outcome target, and realized when a reading you entered meets it. The **history** lists every change with its cause.

**Outcome target and readings.** The owner sets the target (metric, unit, direction, target value and number of days); anyone who can edit enters readings of that metric with the date they were observed. **Evaluate Adoption** shows "measurement unavailable" with the reason until a target and a reading exist, then achieved, partially achieved or not achieved; counts of support signals and defects are shown for context and never decide the result. **Generate Lesson** writes a lesson only from a measured result.

**Practice and validations (v4.105.0).** An opportunity's **Practice readiness** panel shows the practice that applies (problem validation, hypothesis validation, the delivery decision or post-release validation), why it applies, what each step still needs, and a **delivery-decision advice** (for example more reporters, define the outcome, run a validation, ready for the Board) with the facts behind it and the ones still unknown. The advice is shown beside the priority score and changes neither the score nor the Board's decision, and nothing is held back because of it. **Plan a validation** records what you think is true, the result that would support it and the smallest test; later you conclude it as supported, refuted or inconclusive on a measured value, a record in your workspace or your own judgment, and choose proceed, revise, another experiment, defer or reject. An AI suggestion is shown as **AI suggestion, not evidence** until you adopt it. A validation can be planned while the opportunity is new, investigating or validated.

**Validating a new opportunity and recording a release (v4.105.0).** You can validate an opportunity that is still new when its checks pass; you no longer need the AI assessment first. If the change was delivered outside ErezAgent, the owner can use **Record a delivery made outside the platform** (offered while the opportunity is committed or delivering) with the release date so the outcome is measured from that date. When the observation window ends without the target, the page records it as not achieved or partly achieved; the opportunity stays in measuring until it is archived.

Other actions: **Archive**, **Reopen** (for a rejected opportunity), **Unlink** a signal from its opportunity. Each opportunity shows its priority score with the inputs behind it (recorded, floored, defaulted or unknown) and the AI hypothesis labeled **AI draft**. Use this page when deciding what to build next and tracking whether what shipped actually worked.

## Company DNA

**Route:** `/company-dna`

The accumulated organizational knowledge graph -- patterns, decisions, culture, and operational practices extracted from interactions over time, growing automatically as the organization operates. Use it to understand the organization's institutional memory: what it's learned, and how it actually operates versus how it's documented to operate.

## Workflows

**Route:** `/workflows`

Two tabs. **Workflows** lists your workflows (Active, Errored, Inactive) with a venture filter; click a workflow to see the history of its runs -- status, step completion, timing, cost -- and use its details button for **Versions**, **Steps**, **Triggers** and **Settings**. **AI Planner** turns a plain-English objective into a step-by-step execution plan (a DAG) for review and approval before it executes.

A workflow can run steps internally (light automation) or trigger an n8n webhook for visual/external automation. Workflows can also fire automatically on real system events (a new approval, an approval accepted, a new mission, another workflow completing, a new security finding, and -- since v4.81.0 -- a business record being created, changing stage, or matching an automation rule), with optional filter conditions restricting when a trigger fires. A workflow step can now also genuinely pause (v4.81.0): a "wait" step holds for a set duration and resumes exactly where it left off, rather than every step having to run start to finish in one go. Every workflow carries a retry policy (max attempts, fixed or exponential backoff) and can declare a rollback workflow to run automatically if every attempt fails; an SLA in seconds triggers an Attention Feed alert if a running workflow exceeds it. A workflow can link to a mission or venture goal so the Outcome Engine (Group 7) can attribute its runs to a real business outcome.

**Versions, steps and approval (v4.88.0):** every save of an internal workflow's steps creates a new version. The **Versions** tab lists them and an owner can **Restore** an earlier one; restoring writes a new version that copies the old one, so history is never rewritten. Besides the existing steps, a workflow step can now create a task, send a message (email or WhatsApp), add a document requirement, invoke a skill, request a signature, or wait. Steps are checked when you save or activate: an unknown step type is refused, and a run that meets one stops rather than continuing. A workflow can be tied to one venture (it then acts only on that venture's records), and a business-record trigger can be limited to one record type. A workflow marked as requiring approval now genuinely waits for approval in the Approvals queue before it runs; the **Requires owner approval to run** checkbox in the workflow's Settings can be changed by the owner only. Deleting a workflow that is still referenced asks for confirmation and is owner-only.

**Schedules and routines (v4.107.0):** a workflow with a **Schedule** is a routine. Choose Every day, Every weekday, Every week on, Every month on day or Custom, the time and the time zone; **It would run at** shows the next runs. A routine is saved switched off and an owner switches it on (Executive Office, Morning Briefing tab, Routines). A routine created here asks for approval before each run unless an owner clears **Requires owner approval to run** for a routine of internal steps only. **Trigger**, an event or an agent starting a routine asks the same way as its schedule. A workflow without a schedule whose steps reach customers (a message, a signature request, an outside automation) now also asks before a manual run. Changing a routine switches it off until an owner switches it on again. Schedules saved before this version show "Schedule not yet confirmed" and stay off until an owner switches them on. See Routines in the chapter Your Personal Assistant.

## Business Records

**Route:** `/business-records`

Define your own configurable record type for anything that doesn't fit CRM, Support, or Appointments -- vendor onboarding, an internal review process, whatever your business needs to track. Give it a name, add custom fields (text, number, date, checkbox, single-select, multi-select, file, or signature), and define a stage workflow: which stages exist, which one records start in, which stages are final, and which moves between stages are allowed.

The left column lists your record types; click "+" to open the type builder. The middle column lists records of the selected type; click "+" to create one, filling in the fields you defined. Selecting a record opens its detail view, where you can move it to any stage your workflow allows from its current stage, with an optional reason, and see its full stage history.

Editing a type later creates a new version rather than changing existing records -- a record already created keeps validating against the exact version of the type it was created under, so adding a new required field to a type never invalidates records made before that change.

**Rules (v4.81.0):** click the lightning-bolt icon next to a selected record type to open its Rules panel. A rule has one or more conditions (checking a field's value or the record's current stage), combined with AND or OR, and one or more actions: move the record to another stage, hand it off to a teammate as a real to-do, (v4.82.0) request a signature, and (v4.88.0) **create a task** (for a person or a role, with a due date and priority), **send a message** by email or WhatsApp, **add a document requirement**, or **invoke a skill**. Messages and signature requests always wait for approval before anything is sent, and a message is not re-sent to the same record within its repeat window. When a matching record is created or moves stage, every active rule for that type is checked automatically, and every match is logged in the panel's activity history.

**Time-based rules (v4.88.0):** a condition can also use **days in stage**, **days since update** or **days since created** (numbers only), for example "in Review for more than 5 days". These rules are checked every 30 minutes, are marked "time-based" in the panel, and fire once per time a record enters a stage, so a record that stays put is not acted on repeatedly. When you save a new version of a record type, its rules and customer portal pages are carried forward to the new version; a rule that no longer fits the new fields or stages is copied as a draft for you to fix. In the type builder, each field also has a "visible to" control -- restrict a field to specific roles and everyone else simply won't see or be able to edit it. You can also ask Executive Office directly: "how many open vendor onboarding records" or "what has automation done today," by chat or voice.

**Documents and e-signature (v4.82.0):** a record with a file field lets you attach a real document; a record with a signature field lets you send one of those documents out for signature (owner/operator only -- every signature request goes through the normal approval flow before it's sent), and its status updates automatically as the signer acts (sent, delivered, signed, or declined). After attaching a file, use "Suggest values" to have AI propose values for the record's other fields based on what's in the document -- nothing is applied until you accept it, field by field. If two documents on the same record disagree on a value, or a document is approaching or past its expiry date, it shows up in the Documents panel for you to review and acknowledge. Ask Executive Office "what documents need attention" for a portfolio-wide view, or ask about a specific record's signature status directly.

**AI-drafted types and templates (v4.83.0):** don't want to build a record type field by field? Click "Ask AI to build a type," describe what you want to track in plain language, and AI drafts a complete type (fields and stage workflow) for you -- it's sent for your review and approval before anything is created, the same way every AI-drafted change in ErezAgent works. Or click "Browse templates" to install a ready-made type (Vendor Onboarding, Client/Matter Intake, Contract Review) instantly, no review needed since these are pre-built by ErezAgent, not AI-generated on the spot. You can also pin a specific AI capability to a type's own document-extraction calls in the type builder, if the default isn't giving you the quality you need for that particular kind of document.

**Downloading files (v4.87.0):** a file field on a record has a **Download** button that saves the original document; each download is recorded in the Audit Log.

**Sectioned workspace (v4.85.0):** open any record to see it laid out in sections -- its fields, documents, tasks, appointments, approvals, and full stage history together on one page, instead of hunting across other pages for related work. Bookmark or share the direct link to a specific record (`/business-records?id=...`) and it opens straight to that record.

**Customer Portal (v4.85.0):** give a record type its own customer-facing portal -- select the type, click the globe icon next to Rules to open its **Customer Portal** panel, and add which sections a customer can see and act on (their record's fields, a document upload, appointment booking, and three read-only status views: a task checklist, signature status and approval status). The task checklist and approval status show only tasks you tick **Visible to customer** on in the record's Workspace; signature status shows only signature fields tagged `customer`-visible. A customer reaches their own record at a link scoped to their venture and that one record only -- they can never see or reach any other record, even another one of yours. Only a field you've marked `customer`-visible in the "visible to" field control above can ever appear in the Record fields component -- an untagged field is never shown to a customer, even if it's visible to every internal role.

**More portal components (v4.88.0):** **Stage progress** (where the record is in its stages, with no internal notes), **Required documents** (what is still needed, with upload through the existing document page), **Customer form** (a form for the fields you mark **customer editable**, only in the stages you choose; a customer cannot overwrite a newer change made by your team, and each edit is recorded), **Messages** (the customer's conversation with you about this record) and **Requests** (the customer can raise a request, which becomes a support case linked to the record). Like the others, each is available only for that customer's own record.

## Metrics, Findings and Monitors

**Route:** `/metrics`

*(Since v4.117.0.)* The figures of your business that come from your own databases, each with the definition behind it and where it came from. Before anything appears here the owner connects a database as a **data source** (**Connectors > Data sources**, or the **Databases** card on the Credentials tab; see the Admin Guide) and allows the tables to use. The page has five tabs. Until the first dashboard exists, the page shows **Getting started**: the three steps from a database to a dashboard, which one is next and a button for it; after the first approved metric the next step leads to Dashboards.

- **Metrics.** The list of figures the business follows, with the latest value, the period, the unit, the target and whether higher or lower is better. A figure is a **metric** only after the owner approved how it is calculated; **Approved** and **In use** say so. Open one to read the definition in plain words, to see where the figure came from (the data source, the version of the definition and the time the data was read) and to see its history. A figure that cannot be worked out says why instead of showing zero, and a figure that is out of date is marked **not current**. Since v4.118.0 the owner can give a metric **Names in other languages** (English, Hebrew and Arabic) and **Save names**: a question in Hebrew or Arabic then finds the metric by its name in that language; a name never changes how the figure is calculated. **Open metrics** under an explanation in chat opens that metric.
- **Business model.** What your tables mean for the business, in the business's own words, with how each item is known: **stated by the database**, **likely from the names**, or **a suggestion to check**. When the tables cannot tell, a short question with choices appears (a few at a time): answer it, and nothing is guessed in its place. An owner or an operator can answer and accept items.
- **Ask.** Type a question in English, Hebrew or Arabic, for example "What was revenue in March 2025?" or "Tickets this week compared with last week". If an approved metric answers it, you get the figure, the period and where it came from. If two metrics fit you are asked **which one**. If none fits, the answer says "I do not have an approved figure for that". An owner, and an operator who was allowed to, can also ask something no metric answers; the answer is then marked **exploratory**, shows the statement that was read, and is never presented as an approved figure.
- **Findings.** What the monitors found, each with its evidence: the figure, the limit, the period and the source. A finding also appears in **Attention** and **Business Pulse**, and closes by itself when the figure is back within its limit. For a finding you can **dismiss** it, or ask for work on it: a task for yourself or a hand-off to a person, which waits for the owner's approval. On the day chosen, or when the work is done, the figure is measured again and the result is recorded as improved, unchanged or worse, with the numbers. Since v4.118.0 the figures behind a finding are a chart with the periods named, the limit or target drawn as a dashed line and the period of the finding marked; a request for work that waits for the owner's approval shows on the finding ("Waiting for the owner's approval"), so nobody asks twice; and the result is measured from a period that has ended and names the months it compares ("Before: 16.67% (November 2026). Now: 33.33% (December 2026)."). While that period is still running the finding shows the figure so far and the day the result will be measured.
- **Monitors.** A monitor watches one approved metric: a limit it should not cross, a change from one period to the next, an unusual value compared with its own history, the distance from a target, or figures that are out of date. It checks once a day and judges only periods that have ended. For a metric shown as a percentage (a share such as a conversion rate), the limit or target of a monitor and the figure to reach of work on a finding are typed as a percentage: 25 means 25%, as the hint under the field says. Only the owner and operators see monitors and findings.

**Propose a metric.** Choose **Propose a metric**, pick a table, a measure and (unless you count rows) a column, or say it in chat, for example "Define churn as customers with no invoice for 90 days". Since v4.118.0 the form offers only the columns a metric can use: date and time columns for the date, and number columns shown as they are for a sum, average, smallest or largest. A metric proposed from a figure in the business model keeps the measure, column and description that were proposed. When AI-analysis consent is off, a proposal or an explanation is made without an AI model and the note says so and where the owner turns consent on (Settings > Data & Privacy). The proposal is saved as a draft with the definition in plain words and a trial run on your data; ask for approval, and the owner approves it from **Approvals** (also on the phone or in Telegram). Nothing appears as a metric before that.

**Who sees what.** The owner and operators see every figure of the venture. A person with read-only access, or an agent, sees a metric only when the owner gave them permission. A column that holds personal details is hidden, partly hidden or replaced by a code for everyone who has no right to see it. Since v4.118.0 a column that holds a person's name (full, first or last name, a customer or contact name, in English, Hebrew or Arabic) is replaced by a stable code by default, so names never reach a page, an export or the assistant; the owner reads the structure of an existing source again to apply it, and a column you set yourself keeps your choice. Nothing here ever changes your database.

**Periods that have not ended (v4.118.0).** A month, quarter or year that is still running is shown as **so far** everywhere: a chart draws its point hollow or its bar paler and labels it "so far", and tables, the phone, chat and voice answers and the CSV, Excel and PDF exports mark it. A key figure compares it with the same number of days of the period before, monitors judge only periods that have ended, and the Executive Board, Business DNA and Decision Lab use the latest period that has ended, so the first days of a month do not look like a sudden drop. Months and quarters read as words ("November 2026"), and a chart of a percentage shows percentages on its axis.

## Dashboards

**Route:** `/insights`

*(Since v4.117.0.)* A dashboard shows the figures of one venture as **key figures** (the value, the change against the previous period or the same period last year, a small trend line and the target), **line, area, bar, stacked bar and pie charts**, **tables** and **notes**. Every widget says when its data was read, and a large figure on a key-figure card stays on one line; if the database cannot be reached, the last good figure stays with the mark **not current** and the reason. With no dashboard yet, the page shows **Getting started** with the three steps, and **New dashboard** is the button of the last one.

- **Make one.** **New dashboard**, or ask in the Executive Office, for example "Build me a support dashboard with SLA compliance and open tickets by priority". It is made from approved metrics; a figure that does not exist yet becomes a metric proposal for the owner.
- **Change one.** **Edit** to add or remove widgets, change a chart type, move or resize a widget, or ask in words ("Add conversion rate by source to the sales dashboard", "Make it a bar chart"). Every change is a version: **History** goes back to any version, and the last change can be undone.
- **Period, comparison and filters.** Pick the period (today, last 7 days, this month, last month, this quarter, this year, last year or two dates), what to compare with, and filters by a dimension such as priority or source. They are saved with the dashboard. A chart can be opened to the rows behind it if you are allowed to see rows. A long list of months, quarters, weeks or days shows the newest periods ("Latest 12 of 18").
- **Share.** **Share** gives a role, a person, a department or a staff role permission to **see** the dashboard, and separately to **export** it. Nothing is private to one person, and a share never reaches another venture. A person who may see the dashboard but not a protected column sees that column hidden.
- **Export.** **Export** downloads an Excel workbook (one sheet per widget with real numbers and dates, and a sheet that names the source of every figure), a PDF or a CSV file, in English, Hebrew or Arabic, right to left for Hebrew and Arabic. Files are kept for 30 days and each export is recorded.
- **Schedule.** **Schedule** keeps a dashboard's figures current every few minutes, hours, days, weeks or months, or sends it as a report each day, week or month to people of the workspace, as a notice, e-mail, Telegram message or on the phone, with the file attached. Each person gets it once per period and only if they may see the dashboard. A report to an address outside your workspace waits for the owner's approval each time. Say it in chat too: "Send me the sales dashboard every Monday at 8" (a report asked for in chat goes only to you). A report delivered "In the app" also stays in your Notices with a link to the dashboard, and its period is named in words ("week 51 of 2026"). After a report runs, an open list of schedules shows the new next run and delivery at once; a dashboard whose only schedule was stopped says "This dashboard has no schedule yet." The line that shows how much of a plan limit is used ("Scheduled reports switched on: 1 of 250") is up to date each time it is shown.
- **Staff.** A staff member of a venture sees, read only, the dashboards the owner shared with their staff role (**Dashboards** page), and can download one only when their role and the dashboard allow it.
- **Archive.** Archiving removes a dashboard from the list; its figures, history and schedules are kept.

**On the phone.** **More > Dashboards** lists the dashboards shared with you; open one to read its key figures, charts and tables and the period it is saved with, and pull down to refresh. Dashboards are made and changed in the web app or in chat; a chat answer that made a dashboard has a card that opens it. Since v4.118.0 the phone draws a period that has not ended with a hollow point or a paler bar, as the web does, and names months in words. Venture staff see the page when their role has it. While you are the owner and have no dashboard yet, the page shows **Getting started**: the three steps from your database to a dashboard and which one is next; you take them in the web app.

**By chat or voice.** In **Executive Office** or by voice, in English, Hebrew or Arabic, ask for the value of a metric ("What was revenue last month?", "מה היו ההכנסות בחודש שעבר?", "كم كانت الإيرادات الشهر الماضي؟"), a comparison, how a metric is calculated ("How is churn calculated?"), which dashboards you have, to open one, whether the monitors found anything ("Anything unusual in the numbers?") and whether the data sources are connected. The answer comes from the same approved figures as the Dashboards page, with where each came from, and a spoken answer is at most three sentences with a button that opens the dashboard. To create or change a dashboard, propose a metric, schedule a report or watch a metric you can also just say so; when the request is not clear you are asked first, and a spoken request is read back and waits for your yes. A person with read-only access can ask but cannot change anything. Connecting a database, entering a login, approving a source and setting what an AI model may see are done only in the web app.

**Since v4.118.0:** a comparison names the metric, says each figure once and says how it moved and where both figures come from ("Inquiry conversion rate is 16.67% in November 2026; in October 2026 it was 34.38%. It fell by 17.71 percentage points."). A spoken "why did ... drop" says the figure, the earlier figure and the change before the source; "how is it calculated" still says the formula. A dashboard asked for while no venture is chosen is made in the venture its metrics belong to, and the chart you name for a figure ("revenue by month", "conversion rate as a line chart") is the one it shows. When you choose another venture or status on Metrics, Findings, Data sources or Dashboards, the page shows that the list is loading instead of briefly showing the previous list.

## Goal Planner

**Route:** `/goal-planner`

AI-powered goal decomposition for multi-stage business goals. Type an ambitious goal and Claude analyzes it into 2-5 ordered stages, each its own full execution plan; **Approve & Execute** runs them sequentially -- stage 2 only starts once stage 1 completes, and a failed stage skips its dependents unless configured otherwise. Use this when a goal is too large for a single workflow and genuinely needs sequential phases; for a single objective that can run its steps in parallel, use the Workflows AI Planner above instead.

---

# 13. Platform

System configuration, user management, and platform administration.

## Platform Management

**Route:** `/platform`

The platform administration center, covering license status and system vitals, your license tier and comparison, resource usage vs. limits, a license-events log, Diagnostics, Localization (company locale, market profiles with RTL/currency/timezone), Deployment (deployment model, release channels, installer repository, upgrade workflow), What's New, Migrations, an Update Planner, a Support Bundle export, a Benchmark, Recommendations, Installer info, Billing, and a Mail Log. Use it for initial setup and ongoing administration -- Licensing for your current status, Usage for approaching limits, Mail Log to confirm email delivery.

## Connectors

**Route:** `/connectors`

Connect and manage every external account ErezAgent can use -- email, calendar, CRM, payments, and social platforms among them. Each connector card shows real connection status, what it's actually authorized to do, and a manual sync/reconnect option. All credentials are encrypted at rest.

**Connecting a service:** click Connect on the card, enter the specific credential it asks for (a bot token, a secret key, and so on), and the card moves to Online. Gmail and other OAuth connectors redirect you through the provider's own authorization page instead. If you manage multiple ventures, a **Scope** dropdown lets you give one venture its own separate credential (a second Gmail inbox, a different Stripe account) without disturbing the shared connection every other venture still uses -- works for both API-key and OAuth connectors.

**Back on Connectors after signing in (v4.115.1):** when a connector sends you to the app's own sign-in page (for example Google or Microsoft), you come back to Connectors with a short notice saying whether it connected, whether some access was not granted (connect again and allow every permission), or what to do to try again.

**Status meanings:** Online (connected, health check passed), Auth Required (credentials exist but authentication failed -- reconnect), Disconnected (no credentials saved), Error (health check failed, service unreachable).

**Social media:** Facebook, Instagram, Twitter/X, TikTok, YouTube, and LinkedIn do more than publish -- once connected, ErezAgent reads inbound comments, mentions, and replies automatically, classifies them, and routes real leads, support questions, and product feedback to the right place (Social Inbox, above), with no separate setup step beyond connecting the account. Facebook, Instagram, and Twitter/X can also read and reply to direct messages -- an already-connected account needs reconnecting once, since the message-read permission isn't granted retroactively. Drafted replies always go through Approvals before anything posts.

Connections that could expire (Gmail, YouTube, Twitter, TikTok, DocuSign, Google Analytics, and others) are checked and refreshed automatically before they lapse. Use this page to connect a new account, spot a stale connection (look for `Auth Required`), or reconnect one that's expired. If a card shows "Missing permission scope", the account was connected without a permission ErezAgent needs (for YouTube, managing comments); background reading of that account pauses until you click Reconnect and grant access. A connection made for one venture is named in the note and reconnected on its own. Only owners can reconnect.

**Only me (v4.120.1):** the first section of the Credentials tab, **Only me -- my personal assistant**, holds your own mailbox, calendar and files, for every owner, operator and observer account. A connector that has a personal side (Gmail, Google Calendar, Google Drive, Outlook) also offers **Only me (my personal assistant)** in the **Scope** list of its connect dialog. Connections for a venture or the whole workspace are made by the owner. See **Connect your own mailbox, calendar and files**.

**Connected for one venture, and "Not available yet" (v4.107.0):** when a connector is connected for a single venture, the card lists it under **Connected for one venture**, and the owner can check or **Disconnect** that venture's connection without touching the others. Since v4.107.2 every connector card has a Connect button. Under **Recent writes** a change that could not be confirmed offers **Try again**, or **Send again** with a confirmation when the other side may already have received it. Your own Gmail, calendar and Drive are connected in Settings, not here.

**Linear, Airtable and AWS (v4.107.2):** the owner connects each of these on the Connectors page with a key that is checked before it is saved, for the whole workspace or for one venture. After that you can ask the assistant, or an agent, things like "what is open in Linear for the Engineering team", "show the last ten records of the Contacts table" or "are any CloudWatch alarms firing", and it reads the answer from the connected account. When it wants to change something (create or change a Linear issue, add or change an Airtable record, run an AWS Lambda function) it prepares the change and asks first: the approval shows exactly what will be written, and nothing is sent before you approve. A Lambda function can be run only if the owner listed it when connecting AWS, and only the owner can approve a run. If the other app does not answer, the change appears under **Recent writes** as not confirmed, and the owner decides whether to send it again. The Railway and Fly.io cards on this page are the same connections as on the Launch Infrastructure page.

**Slack, Outlook and Zoom (v4.107.2):** the owner connects each of these on the Connectors page by signing in at Slack, Microsoft or Zoom, for the whole workspace or for one venture (your administrator registers the app for each once; the connect dialog lists the steps). After that you can ask the assistant things like "what was said in #sales today", "show the unread mail in the office mailbox", "am I free on Tuesday afternoon", "what did we agree in yesterday's recorded call", or "post the summary to #team", "answer Dana's mail", "set up a Zoom meeting with the supplier on Monday at ten". Reading happens at once; after the assistant has read from one of these apps it answers you from what it read, and you ask for the next step (for example a reply) in your next message. Anything that sends or changes something (a Slack message, a mail or a reply, a calendar event, a new, changed or cancelled Zoom meeting) is prepared for you and waits in **Approvals** with the exact text, the recipients and the account it will go through; nothing leaves before you approve it. Outlook here is a shared or business mailbox; your own private mailbox is connected in Settings and, in this version, that is available for Google accounts. Zoom transcripts exist for meetings recorded to the Zoom cloud with audio transcript on.

**Canva:** connect your own Canva account to a venture and the marketing and design agents can create designs for you, upload Design Studio assets, list your designs and brand templates, and bring finished designs back into the Design Studio as drafts. Canva has its own card at the top of the Credentials tab. To connect it once: (1) sign in to Canva and open its developer portal (canva.com/developers); (2) create an integration, turn on the permissions the card lists and add the redirect address the card shows; (3) copy the integration's client id and client secret (Canva shows the secret once), paste them into the card and choose **Save integration**; (4) choose **Connect Canva** and approve access in Canva. The secret is stored encrypted and is never shown again. Each venture can connect its own Canva account, or choose **Whole workspace** to share one. The card then shows what your Canva plan allows: brand templates and autofill need a Canva plan that includes them (Pro, Teams or Enterprise), and on another plan the card says "Not on your Canva plan" and the agents tell you instead of trying. Every change in Canva waits for your approval first, showing exactly what will be sent, and only the owner can approve it. **Create in Canva** can also export the new design: tick **Also export it as a file**, choose the format and approve once, and the approval lists both steps (the design is created first, then exported). If the export does not work, the design stays in Canva and retrying from **Recent writes** on the Connectors page (**Try again**, or **Send again** when Canva may already have received the request) exports it without creating another design. An exported design arrives in the Design Studio as a pending draft marked untrusted, which you review and approve like any other asset, and Canva never publishes anything by itself. **Disconnect** also removes the access in Canva. A workspace that keeps its data local only sends nothing to Canva. If Canva stops accepting the saved connection, the card says "Connect again". The card and the Design Studio buttons ("Create in Canva", "Export from Canva") follow your interface language.

**Builder tab** *(since v4.50.0):* need to connect to a system that isn't already on this page? Define it yourself -- its address, how it authenticates, and the specific actions it supports -- without waiting on an engineering release. A new connector starts as a draft and won't be used for anything real until you explicitly activate it; **Test** runs a real connectivity check against it at any time.

## AI Resources

**Route:** `/resources`

The AI Resource Manager -- registers and monitors every AI provider (Anthropic, OpenAI, Google, Ollama, DeepSeek, xAI Grok, Mistral, and more) as a resource with capability scores, availability, and cost data. Instead of hardcoding a model, an agent declares what it needs ("reasoning and coding, under $5 per 1M tokens, must stay private") and the router finds the best match.

**My Resources** shows every registered provider with live availability, execution mode (API / Local / Non-LLM API), cost tier, a Privacy Safe badge for local providers, and per-capability quality scores; click **Test** to probe a provider immediately. **Capability Map** is a full grid across reasoning, coding, vision, research, speech-to-text, text-to-speech, embeddings, long context, local, fast, structured output, market data, software engineering, frontend engineering, computer use, and browser interaction -- each cell showing which providers cover it, plus a **Test a resolve()** panel that shows exactly which resource would be chosen for a capability and why, using the router's real scoring breakdown, never a fabricated explanation. **Discovery** lists models a provider's catalog mentioned or that have a configured key but no verified real call yet -- never auto-selected for real work until you click **Promote to Active**. **Effectiveness** shows real 30-day outcomes per (resource, capability): tasks attempted, pass rate, escalation rate, cost, and a verified value-per-dollar figure that honestly reads `INSUFFICIENT_EVIDENCE` rather than guessing when there isn't enough real data yet. **Usage & Cost** rounds out 30-day analytics: total requests, total cost, fallback count, and a breakdown by capability and resource.

If you're processing sensitive data, any agent can request `private_data: true` and the router will only select a provider marked `privacy_safe` -- in practice, a locally-run Ollama instance, so your data never leaves your machine.

**Effectiveness tab and new models (v4.111.0).** The **Effectiveness** tab shows verified results by kind of work, model and venture: the number of verified results and tasks, the first-pass rate with its range (from 5 results), retries, escalations and the cost per verified result; it says "not enough data" instead of estimating, and a model's own opinion of its answer never counts. A new model that a provider lists is recorded, given one small test call and held for review as discovered, then verified or unverified; it is not used for work until the owner chooses **Promote to active**. Image creation uses the providers you have connected; video shows that no provider is configured yet.

**Subscriptions and MCP servers:** interactive subscriptions (Claude Max/Pro, ChatGPT Plus, Gemini Advanced) can't be auto-called in pipelines, but registering one tracks its monthly cost and capabilities for visibility, and shows it (grey, non-routable) on the Capability Map. A **Manual Handoff** flow bridges the gap: package a prompt, copy it into the subscription's own interface, paste the result back -- useful for a subscription-only capability like a large context window you want coordinated through ErezAgent anyway. MCP servers register by URL with an immediate connectivity test; once connected, their tools register as real capabilities. **Discover** scans your environment for installed tools (Claude Code CLI, Ollama, Node.js, Python) read-only, to help you decide what's worth registering.

**MCP tool policy (v4.107.0, owners):** each MCP server card has a **Tool policy**. Tools that only read are always allowed. A tool that may change something runs only if you tick it there and choose **Save policy**, and every call still waits for approval; the approval names the server and its address. If the tool list is not known yet, use **Test** to read it. The built-in browser server only reads pages, on the **Allowed sites** you list (one https address per line); clicks and typing are browser tasks. After upgrading, open each server's Tool policy once and confirm which changing tools you want allowed. Your plan sets how many MCP servers you can connect (the built-in browser server is not counted); the Register MCP Server dialog shows the limit. An outside client that calls into ErezAgent through the MCP Gateway now receives "pending approval" for any tool that changes something, and the approval appears on your Approvals page.

Each resource card shows a live health indicator (Healthy, Stale, Degraded, Unknown), rechecked every few minutes; when a primary resource goes down, a degraded-resource event appears in your event stream. Any agent with declared required capabilities is automatically routed to the best available resource at execution time, falling back to its default model with a warning if nothing currently covers what it needs.

**Provider spend/balance (since v4.77.0, card added v4.86.0):** beyond ErezAgent's own internal Usage & Cost analytics above, a **Provider Spend/Balance** card on this same tab shows the real number your AI provider itself reports -- how much you've actually spent with Anthropic or OpenAI over the last 30 days, or your real remaining prepaid balance with xAI -- via a separate Admin/Management API key for that provider (never the ordinary inference key you already entered; see `env.example`'s `ANTHROPIC_ADMIN_API_KEY`/`OPENAI_ADMIN_API_KEY`/`XAI_MANAGEMENT_API_KEY`/`XAI_TEAM_ID`). Each row is honestly labeled **balance**, **spend estimate**, or **unavailable** -- an estimate is never shown as if it were a real remaining balance. Gemini has no such API, so it falls back to ErezAgent's own internal estimate instead, clearly labeled as such. A row also discloses its real scope: **install**-wide for the three external-API lookups (a shared Admin key reports for the whole install, not per tenant, on a multi-tenant deployment), or **tenant**-scoped for Gemini's own internal estimate.

## Workforce AI

**Route:** `/workforce`

AI workforce analytics -- agent cost allocation, utilization rates, and performance benchmarks across the full agent workforce, with a 7D/30D toggle. A tier leaderboard (Elite, High, Underperforming, Probation, Suspended) ranks agents by ROI and accuracy; an Agent Cost vs. Value table shows cost, attributed revenue, ROI ratio, waste percentage, and a recommendation per agent (expand authority, high value, review allocation, consider suspend). Workforce Actions propose model promotions/downgrades, suspensions, and budget adjustments for your Approve/Reject. Review monthly to spot underutilized agents or disproportionate cost.

## Docs

**Route:** `/docs`

The built-in documentation viewer -- shows the guides, the product overview, the setup checklist, the Kubernetes guide, the release notes and the license, privacy and trademark documents directly in the app, one tab each, with a live search bar that matches whole sections (H1/H2/H3) by keyword. A link from one document to another opens that document's tab. The same documents are published on https://erezagent.com/docs/. Use it to reference documentation without leaving the application.

## Users

**Route:** `/users`

**Confirm with your password (v4.91.0):** creating a user asks you to type your own password in **Your password (to confirm)**. A workspace always keeps at least one active owner.

User management -- owner role only. Add, deactivate, and reset passwords for team members; assign owner/operator/observer roles. See Roles and Access in the Overview section above.

## Venture Staff (v4.84.0)

Separate from Users above: each venture has its own **Staff** panel (open a venture on the Ventures page and click **Staff**) for inviting operational employees who only need to work that one business, not your whole account. Invite by email as a Staff Member or Staff Manager; they set their own password from the invite link and sign in through the normal login page. A staff account can read and write that one venture's business records, review and act on customer-submitted documents, manage support cases, and view/manage appointments and tasks -- and nothing from any other venture, even one you also own. Revoke access from the same panel; it takes effect on their very next request.

Staff seat limits apply: a total across all your ventures, plus an optional cap on any one venture if you want to divide seats unevenly.

**Staff roles (v4.88.0):** open a venture's **Staff** panel and switch to the **Roles** tab to define named roles for that venture (for example "Case handler" or "Reviewer"). For each record type, a role can be allowed to view, create and edit records, move them only to certain stages, and see all records or only those assigned to them; a role also lists the pages and actions (such as request signature, change stage, assign task, review documents) its holders can use. On the **Team** tab, choose a role when you invite someone (the invite cannot be sent until you pick one, or pick **No role (full staff access)** on purpose) or change it later; **No role (full staff access)** keeps the original behavior, so staff invited before this release are unaffected. Editing a role saves a new version; archiving one asks you first, and members who held it have no access until you give them another role. Role changes apply on the staff member's very next request. Defining roles is owner-only. A field restricted by role in a record type stays hidden from roles that are not allowed to see it, and staff can also open the venture's operational workspace views you have built.

**Where staff actually work (v4.85.0):** a staff member signs in to the same My Work and Business Records pages described above, automatically scoped to only the venture(s) they're staffed on -- they never see a venture selector for a venture they aren't a member of. A **Staff Manager** additionally sees their venture's team workload on the Operational Dashboard.

**Staff workspace (v4.86.0):** after signing in, a staff member lands in a focused workspace showing only My Work, the Operational Dashboard, Business Records, Document Review, Service Desk, Appointments and Operational Workspaces, and signs out from the same workspace. Customers can also check their document checklist and upload files from a link in their business-record portal.

**Staff Incidents and Appointments (v4.87.0):** staff see the customers and ventures they are allowed to use in these pages' pickers, owner-only appointment setup controls are hidden, and staff can run AI outcome extraction on appointments in their own ventures (the result is a draft that someone still confirms). Revoking a staff member asks you to confirm first.

## Settings

**Route:** `/settings`

User preferences: notification settings, display options, API key configuration, session management, budget and security-gate thresholds, and a Skill Creator Auto-Trigger toggle (off by default) that turns on a daily job proposing skill revisions on its own -- flips live, no restart needed. A **Voice Interaction** section covers voice output, TTS provider and speed, Executive Conversation Mode's barge-in toggle, its silence threshold, and a Proactive Notifications toggle (off by default).

**Voice Profiles** lets you clone your own voice or pick a curated preset for ErezAgent to speak with, running on your own hardware via a free, open-source local voice server you run yourself -- there's no bundled/managed version; point the relevant setting at your own instance. Cloning needs a short sample plus the exact reference text spoken in it; a preset just needs an engine and voice choice. One profile is active at a time -- that's the one ErezAgent speaks with when Voicebox is your selected TTS provider. Since Persona Management (Group 6) shipped, a Persona can also be given its own distinct voice pulled from this same profile list, independent of your account-wide default.

**OpenAI voice:** with OpenAI selected, speech-to-text uses `gpt-transcribe` and spoken replies use `gpt-realtime-2.1-mini`; if a model is not available to your key, the previous one is tried once. Spoken replies start playing while they are still being generated. ElevenLabs and Voicebox are unchanged.

Two-step sign-in lives here too -- see Two-step sign-in and backup codes in the Overview section.

**Appearance (v4.108.0):** **Settings > Appearance** offers **Light**, **Dark** and **System**. System follows the setting of your device and switches when the device does. The choice is saved with your account, so it follows you to every device you sign in on, and nobody else can see or change it. Dark is the default. Everyone who signs in can change it without opening Settings: owners, operators, observers and venture staff from the footer of the side menu, provider staff and outside reviewers from the page header. A new device shows Dark until you sign in. Your customers' pages (support, booking, documents and records), the staff invitation page, the start-up sequence and the license and activation screens keep their own dark look in both appearances. The high contrast, reduced motion and stronger focus outline options under **Settings > Accessibility** work in both appearances.

**Interface language (v4.109.0, Arabic since v4.116.0):** the same section, **Interface language**, offers **Automatic**, **English**, **עברית** and **العربية** and works like the appearance: applied at once and saved with your account. See "Language: English, Hebrew and Arabic" at the start of this guide.

**Assistant (v4.107.0):** your own language, time zone, quiet hours, what may interrupt you, focus time, the times of the morning message, evening close and weekly review, and the channels each kind of notice uses. The Telegram link is at the bottom of the same section. Every person sets their own.

**My own mailbox, calendar and files (v4.107.0; every owner, operator and observer account since v4.120.1):** connect your own mailbox, calendar and files so the assistant can read them for you and send the replies you approve. It is the same list as **Only me** on the Connectors page, grouped as Mail, Calendar and Files. Each entry shows **Connected as** your address, **In use** or **Use this one**, **Reading only** when sending was not allowed, or that it needs to be reconnected, with **Connect**, **Reconnect** and **Disconnect**. See **Connect your own mailbox, calendar and files**.

**What the assistant learned from your edits (v4.107.0):** the writing preferences proposed from your own edits, each waiting, in use or revoked, with **Revoke**.

The chapter Your Personal Assistant has the steps for all three.

**Browser tasks (v4.107.0, owners only):** Settings > Browser tasks (`/settings/browser`) lets ErezAgent work on a website that has no connection to it, with your approval for every task.

- **Turn them on.** An administrator first allows browser tasks for the installation; then the switch at the top of the page turns them on. While they are off, nothing runs.
- **Profiles.** A profile is one browser identity of yours: a name and the sites it may open (one per line, `https://` addresses; `https://*.example.com` covers the sub-domains). Payment sites cannot be added. Each profile is yours alone; other accounts never see it.
- **Saved secrets.** Save a password or code under a short name (for example `password`). The value is kept encrypted and is never shown again; a task types it as `secret:password`. A password, code or card field can be filled only from a saved secret.
- **Signing in to a site.** A profile becomes signed in when a task you approved signs in on the site with your saved secrets; the profile then shows **Signed in** and later tasks start from there. **Sign out** clears the saved sign-in.
- **A new task.** Under **New task** pick a **Profile**, fill **What the task is for** and write the **Steps** as a short list (the page shows an example: open a page, then read a value from it), then choose **Ask for approval**. Or ask in chat with the word browser ("use the browser to check my order status"), and the assistant writes the steps for you. The task waits on the Approvals page, where you see every step, every site and a short check code. Only you can approve it, and only in the web app.
- **What a task never does.** It does not open a payment site, download or upload a file, or click more than one button that submits a form. Steps cannot be added after you approve, and nothing a web page says changes what the task does.
- **While it runs.** The browser reaches only the profile's sites. If a page changed since you approved (a button now has another name, a form sends somewhere else), the task stops before the click. One task runs at a time; **Stop** ends a running task at once.
- **History.** Each task shows its steps, the text it read and its screenshots (password and card fields are blanked). They are kept for 30 days. A task that may or may not have finished says so; check the site before asking again.
- **Sign in again.** After a restore or a recovery on a new machine, each profile shows "Sign in again" because its saved sign-in was cleared. Choose **I signed in again** to make the profile ready; the next sign-in task you approve signs it in on the site again.
- **Your plan** sets how many browser tasks can run each month. A task is counted when its browser actually opens; a task that was declined or stopped before that is not counted.

**Data & Privacy (owner only):** the **AI analysis of your documents** card turns AI reading of the documents you upload on or off (off by default) and chooses the mode -- Redacted (identifiers masked before text is sent to your AI provider) or Local models only. See Build My Business (Group 2) for what it covers. The same section holds the contact export and erase tools: erasing a contact now covers every table that holds personal data, and can match on a phone number as well as an email.

**Local models only, everywhere (v4.107.0):** when the AI-analysis mode is **Local models only**, every AI feature follows it: agent conversations, e-mail drafts, support replies, search indexing, web search and image generation. If no local model is registered, the feature tells you a private resource is unavailable instead of using a cloud model. Register a local model under AI Resources before choosing this mode, or choose Redacted. **Your data export (v4.107.0):** the export carries the business data and the personal items of the owner who requests it; each owner exports their own.

**License and installation (v4.120.0):** this section shows the license's state (Active, Ends soon, Grace period, Limited mode), the plan, its end date, the installation ID, whether the installation is connected to the license server, the last and the next check and any notice from the vendor. The system administrator of the installation manages it: **Connect with a code** takes the one-time activation code from the customer portal, after which the license arrives online and stays current by itself; **Check now** asks the license server at once, for example after a payment; **Daily license check** switches the online check off or on; **Request a license file** prepares a request for a site without internet, which you paste or upload in the customer portal; **Deactivate this installation** disconnects it from its license and frees its place in the subscription (you confirm by typing the last 8 characters of the installation ID). **What a daily check sends** lists exactly what leaves the installation: the installation ID, the license ID, the version, the time of the request, a request counter, a random value used once and the kind of request, and for a provider plan the number of managed installations; no business data. Other people see the state and that the administrator manages the license.

**Limited mode (v4.120.0):** when the license has ended past its grace period, was paused or ended by the vendor, was moved to another installation or disconnected, or its file cannot be read, a banner at the top of every page says so, with the reason, **Check now** and a link to the customer portal. You can still sign in, read, search, export, back up and recover, and nothing is deleted. New AI work, sends, automations, schedules and connectors wait, and an action that waits says why. During the grace period the banner counts the days that everything keeps working and names the day they end. Full use returns within minutes once the license is active again.

**Platform License (v4.89.0):** this section shows the installed license's edition, status, expiry and limits, or your trial and its days remaining. A licensed install never shows the trial screen. To install a license file, the owner chooses **Enter License Key**, pastes the file and presses **Activate**; a file that is unsigned, edited, expired or made for another installation is refused with a message and nothing changes. **Trial and license reminders (v4.91.1):** a trial banner appears from 14 days before the trial ends, and an installed license's banner appears from 30 days before it ends; the banner shows the days remaining with **Renew / Buy license** (opens the customer portal), **Request license by email** (opens an email to the vendor with your machine fingerprint, the end date and your installation owner's name and email already filled in) and **Enter license**. It is amber at first and turns red at 3 days. You can dismiss it for the rest of the day; it returns the next day, and at 1 day left or on the last day it cannot be dismissed. When a trial has ended, a "Trial Expired" screen explains in three steps how to continue: get a license, enter it, and select **Activate License**. Your data is kept untouched and everything returns as soon as a license is entered. The machine fingerprint is shown there with a **Copy** button, and only the owner can paste a license.

**Branding (v4.120.0, instance administrator):** when your license includes white label, this section sets the product name, short name, e-mail sender name, the accent colors, the logos and the icon, and whether customer pages show the "Powered by" line. A saved change shows at once on every open page and on the phone. See the Admin Guide, section 11, "Your brand (white label)".

**Provider / Managed Service (v4.94.0, owner only):** if a provider manages ErezAgent for you, this section connects the installation to it. Paste the enrollment string the provider gave you and select **Check enrollment string**; the section shows the address that would receive the report. Read the lists of what is shared and what is never shared, tick the consent box and select **Connect**. Nothing is sent before then. If a later version changes the list, reporting pauses until you confirm the updated list. Afterwards the section shows the provider's name, the managed-install ID, the last report, the support contact and the latest version the provider knows, with **Show what is reported** (the exact report last sent), **Pause reporting**, **Resume reporting** and **Disconnect**. Notices from the provider appear here and in a strip at the top of the page, with four answers: I will update, Remind me later, Request assistance, Request professional services. The provider can see operational state only and cannot change anything on your server. See ADMIN_GUIDE.md section 24.

**Voice and local-only mode (v4.99.0):** when AI-analysis consent is granted in Local models only mode, voice input and output work only through a local Voicebox service inside your own network; otherwise the app says so instead of sending audio or text to a cloud provider.

**Voice profiles and the wake word (v4.100.0):** cloning a voice needs the speaker's agreement (a checkbox) and, like activating the workspace-wide voice, is owner-only; operators can create a preset and activate a venture's voice, which no longer replaces the workspace voice. Every voice profile change is recorded. The wake word is off in Local models only mode and shows a notice that the browser may send the audio to its speech service while it listens. Revoking AI-analysis consent keeps a saved Local models only mode; only changing the mode to Redacted lifts it.

**Experts and review (v4.100.0, owner):** the card holds four parts. **Experts** registers the people who may review: a team member with an account, or a named outside person with the domains they cover (engineering, security, marketing, finance, legal, sales, customer success, QA or other), optional credentials (CFO, accountant, tax, counsel) and jurisdictions that you enter and that are shown as owner-attested (ErezAgent does not verify a license), the ventures and projects they may see and how they answer. Sign-in access gives an outside person a restricted reviewer login; "owner records" means you record their answer yourself. Contact details are personal data and only the owner sees them. **Review policy** sets, per department, venture or project, whether a review is optional, recommended or required, what brings it into force (risk level, production impact, security findings, certification, a spending threshold, campaign scale, your own rule, the project's quality assessment) and how many days a review may wait (7 by default). A policy cannot be drafted before an expert exists and takes effect only when you approve it on Approvals. **Before the first review** is a checklist of what is still missing, and **Reviews** lists every review with its status. Nothing is reviewed or held back until an expert is registered and a policy is approved. A recommended review raises an attention item and never blocks; an unanswered review raises one item after its lifetime and is never approved or cancelled automatically.

**How a review works (v4.100.0):** from a mission's Expert review panel, a project's publish or acceptance, a campaign card or an expanded approval, an owner or operator requests a review. ErezAgent prepares a package from records it already holds (the objective, the chosen practice, a work summary, the risks, test, scan and certification results, open concerns, the decision asked and the questions you add); code builds it, no model writes it, and it carries no confidence percentage, only what was observed, assumed or missing. As owner you choose which documents may be shown and acknowledge any image, because images cannot be scanned for private details; the package is checked for names, contact details, payment details and secrets before it can be shared. A named person then records one decision. **Approve** lets the work go ahead; **Approve with conditions** adds conditions that become tasks owned by the person who asked (a blocking condition keeps the work held back until its task is done); **Changes required** and **Reject** hold the work back and need a reason of at least 10 characters. Changes required, reject, expiry, cancellation and any later change to the work keep it blocked until a new review is approved or you waive it. The decision is labeled "reviewed by <name>", "self-review" (the reviewer is also the requester), "recorded by the owner on behalf of <name>" or "waived by the owner", and the label appears only when the record exists. **Waive** (owner, written reason of at least 10 characters) is audited and shown on the review.

**Inviting an outside reviewer (v4.100.0):** on the expert's row choose **Invite**. The person receives a one-time link by e-mail (valid for 7 days by default) and, if e-mail is not set up, you see the link on screen to hand over yourself. **Share with the reviewer login** asks for your approval on Approvals, which shows the reviewer, the access window (14 days by default) and every document with its hash; nothing is visible to the reviewer until you approve it. **Resend** replaces the link, **Revoke** ends the login and every session at once, and withdrawing a share or deactivating the expert ends access on the reviewer's next request. If the person answers by e-mail or in person instead, use **Record a decision on their behalf** with the date and how you received it; it is labeled as recorded by you.

**External sourcing (v4.99.0, owner only):** the card after AI analysis of your documents holds the switch (off by default; turning it on asks you to confirm what can leave the installation: only the approved brief text, which you copy yourself, and the description of a need if you ask the AI to help write a brief), a cap per engagement, a monthly cap, a Decision Lab threshold (above it an engagement needs a committed Decision Lab comparison first) and the number of engagements needed before provider history is shown. **Before the first engagement** is a checklist of what is still missing; each missing item says what to do, and for the two outside-spending business policies a button creates the draft and puts it to you, and you approve it on Approvals. With both caps empty nothing can be reserved (one cap alone limits what it covers), and with an empty threshold every engagement needs a committed Decision Lab comparison first.

**Plan & Billing (v4.51.0, updated v4.89.0 and v4.107.1):** this install's plan, limits and billing, with a badge for what governs it: **Platform owner instance - everything enabled** (every limit unlimited), **Licensed install** (plan, status and expiry read from the license; capacity and add-ons are changed by your vendor through an updated license), **Subscription** (billing term, upgrade or downgrade with proration shown first, add-ons that stay pending until payment is recorded, promo codes, cancel at period end) or **Trial**. Only an owner sees the controls; see ADMIN_GUIDE.md section 11 for billing methods, Billing Setup and invoicing.

**Your country, shekels and VAT at checkout (v4.107.1).** Plan and add-on prices are listed in US dollars. What you pay follows the country you state when you buy:

- **Your country.** When you buy a plan, move to a larger plan or buy an add-on, Plan & Billing asks for your country. Choose Israel and the price is shown and charged in shekels with Israeli VAT; choose any other country and it is shown and charged in US dollars, without Israeli VAT. If your workspace is in Hebrew or your computer is set to Israel time, Israel is suggested and you can change it. The country is always shown and you confirm it yourself. The country you choose is your own statement of where you buy from: it decides the currency and whether Israeli VAT applies, so choose the country you actually buy from. Israeli VAT applies when you state Israel.
- **The full price before you pay.** Before you are sent to the payment page you see the price, the VAT line and the total, for example "₪359 + VAT 18% = ₪423.62", together with the exchange rate that was used and its date. The shekel price before VAT is a whole number of shekels. If the price changes between the moment you saw it and the moment you confirm (for example because the exchange rate was refreshed), you are shown the new total and asked to confirm again, so you always pay a total you have seen. If today's exchange rate has not been updated yet, shekel prices pause for a short while: the seller is told, and you can try again later.
- **One currency per subscription.** Your subscription keeps the currency of its first payment. Renewals, plan changes and add-ons of a shekel subscription are in shekels with VAT; those of a dollar subscription are in dollars. A renewal your payment provider collects on its own (Stripe, PayPal) keeps the shekel price and VAT rate of your purchase; a renewal charged or invoiced by ErezAgent itself uses the exchange rate of your purchase and the VAT rate of the day. Starting a plan change and not paying for it leaves your current price as it was. If you change your country before paying, the earlier payment page is closed where the provider allows it, and an add-on waiting for payment in the other currency is withdrawn so you can buy it again. A subscription you already had before v4.107.1 stays in dollars.
- **Discounts.** A discount or promotion code is taken off the dollar price first; the result is then converted to shekels.
- **Billing history.** Each line of your billing history shows the amount in the currency that was charged, and "incl. VAT" with the rate when VAT was part of it (another tax keeps its own name). An invoice keeps the VAT rate it was issued with, also when the rate changes later. In a Hebrew workspace the purchase messages, the subscription status and the billing history are in Hebrew.
- **A declined renewal.** If your payment provider reports that a renewal payment did not go through, the subscription is marked past due and you see an item in Attention. Check the card or payment method with the payment provider so the next attempt succeeds.
- **Refunds.** A refund is made in the currency you paid: a shekel payment is refunded in shekels, up to the shekel amount that was collected.
- **Payment providers.** Stripe, PayPal and Rapyd take shekel payments for plans. If the provider in use cannot take a shekel payment for a plan, you get a short message and can choose another provider.
- **Not a tax invoice.** Billing documents remain usage statements and invoice drafts. They are not tax invoices; if you need an Israeli tax invoice, it comes from the seller's own invoicing system.

**What each plan gives the assistant (v4.107.0).** Every plan includes the personal assistant, My Day, reminders, commitments, your own mail, calendar and Drive, the phone app, Telegram, voice, the autonomy dial and learned preferences. Plans differ in how many routines can be switched on at the same time, how many browser tasks can run each month, how many MCP servers you can connect, and whether the Canva connector is included:

| Plan | Routines switched on | Browser tasks a month | MCP servers | Canva connector |
|---|---|---|---|---|
| Starter | 5 | 5 | 3 | not included |
| Builder | 20 | 60 | 10 | included |
| Agency | 75 | 200 | 30 | included |
| Business | 200 | 600 | unlimited | included |
| Business Plus | unlimited | unlimited | unlimited | included |
| Enterprise and Provider | set in your contract | set in your contract | set in your contract | included |

Plan & Billing shows how much of each you use, under "Assistant limits of your plan". Browser tasks are counted when the browser actually opens, from the first day of each month in your business time zone; the built-in browser server is not counted as an MCP server. When you reach a limit, the assistant tells you the limit, what you use now and how to get more: pause a routine you no longer need, remove a server you no longer use, add "+10 routines" or "+50 browser tasks per month" from the add-on list, or move to a larger plan. Nothing that is running stops and nothing is deleted.

---

# Reviewing for ErezAgent (outside experts)

*For a person who was invited to review work. You do not need an ErezAgent account.*

**Accepting the invitation.** Open the one-time link in your invitation (it works once and expires), choose a password of at least 12 characters, then scan the QR code with an authenticator app and enter the 6-digit code. You cannot sign in until the authenticator is confirmed.

**Signing in.** Go to the reviewer page the owner gave you, enter your e-mail address and password, then the code from your authenticator. A session lasts two hours. After repeated wrong attempts you must wait before trying again; the error never says which part was wrong.

**What you can see.** Only the reviews the owner shared with you, for the access window the owner set, and only the documents the owner listed. Each review shows a title, the questions from the owner, the package ErezAgent prepared (what was done, the risks, the evidence and the decision asked of you) and the documents as plain text or an image. Everything is read-only: there is no download button (what is on screen can still be copied, so the owner shares only what you may see), no navigation to anything else in the company, and each time you open a document it is recorded.

**Recording a decision.** Choose Approve, Approve with conditions, Changes required or Reject, add a comment (at least 10 characters for Changes required or Reject), and for conditions list each one and whether it blocks the work. The decision is stored under your name with the package fingerprint you were shown; if the package changed meanwhile you are asked to read it again. You cannot see the decision of any other review, and the owner can end your access at any time.

**A reporting-period package (accountant).** For a period package you review documents one at a time inside the page: they open in the page, there is no download, and each is named by a reference such as doc-0001-f1. Names and tax numbers are hidden until the owner has acknowledged them for that package version. The package lists what is still open; your decision records your own judgment of the records, not a statement about any law.

**What it is not.** Your decision is a named person's judgment on the package. It is not a certificate or an audit, and ErezAgent does not describe the work as certified or compliant because of it.

**Your data.** Your name and e-mail address are kept for the reviewer login until the owner erases them; the decisions you made stay as the record of the work. See the Privacy Policy.

---

# Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| System Health shows the AI Provider in mock mode | Running without a live model provider | Set `ANTHROPIC_API_KEY` and leave `MODEL_PROVIDER_OVERRIDE` empty in `.env`, then rebuild |
| Agent responses are generic, not specific | Mock provider active | Same as above |
| Login fails | Wrong password, or migrations haven't run | Check `ADMIN_PASSWORD` in `.env`; run migrations |
| Live-update indicator is offline | Redis down or connection dropped | `docker compose restart redis api` |
| Approval badge not updating | Live connection interrupted | Check the connection indicator; refresh if needed |
| Telegram notifications not arriving | The chat is not linked to your account, Telegram is switched off in your channels, or it is inside your quiet hours | Settings, Assistant: link the chat (Connect Telegram), tick Telegram under Channels and check Quiet hours. After a restore, link the chat again |
| The Telegram bot answers that the chat is not linked | Messages are acted on only from a chat an owner linked | Settings, Assistant, Connect Telegram; send `/link` and the code in a private chat, then type the six-digit number the bot sends |
| A reminder arrived later than its time | It fell inside your quiet hours, or ErezAgent was paused | Held reminders arrive when quiet hours end; after a pause you get one message listing them |
| A reminder was not created | The time was not certain (no time of day, "at 6", a time already past) | Answer the assistant's question, or say the full time, for example "tomorrow at 18:00" |
| A routine does not run | It is switched off, paused, waiting for approval, or your plan's routine places are in use | Executive Office, Morning Briefing tab, Routines: read its state and reason; an owner chooses Switch on, or approve the waiting run on the Approvals page |
| "Reading only" on my mailbox card | Sending was not allowed when you connected, or, for a mailbox connected by IMAP, no outgoing mail server was set up | Connectors, Only me: **Reconnect** and allow sending, or **Change settings** and add the outgoing mail server |
| The assistant says a private resource is unavailable | The workspace is set to Local models only and no local model is registered | Register a local model under AI Resources, or choose Redacted in Settings, Data & Privacy |
| A browser profile says "Sign in again" | A restore or recovery cleared its saved sign-in | Settings, Browser tasks: sign in on that profile, then choose I signed in again |
| The assistant says a plan limit is reached | Your plan's routines, browser tasks this month or MCP servers are in use | Settings, Plan & Billing: pause or remove what you no longer need, add an add-on or move to a larger plan |
| Outcome Engine shows $0 | No `closed_won` deals yet | Close a deal in Revenue Center; revenue events are picked up within about 30 minutes |
| AI cost seems high | Budget limits not tuned, or an expensive model on a low-complexity task | Review Token & ROI; approve any pending model-downgrade proposal on Self-Improvement |
| Agent not responding | Worker container down | `docker compose restart worker` |
| The reply says an agent has used its daily token budget | The agent reached its budget for the day (UTC) | Wait for the next day, or an owner raises it: **Agent Network**, select the agent, **Edit settings** |
| Document upload fails | File too large or unsupported format | 50 MB limit; supported: PDF, DOCX, XLSX, PPTX, CSV, MD, TXT, ENEX |
| A file is refused with a message about its content | Files are checked by their real content: a macro-enabled Office file, a PDF with scripts or an encrypted PDF, a damaged image or a ZIP renamed to .docx is refused | Save an unprotected, plain copy and upload that; ErezAgent has no malware scanner, so scan files yourself first |
| Voice says it needs a local provider | AI-analysis consent is in Local models only mode | Run a local Voicebox service inside your network and point `VOICEBOX_API_URL` at it, or switch the mode in Settings > Data & Privacy |
| A publish, send, deploy or acceptance waits and names a step | A required practice step has no matching record yet, or a required expert review is not approved | Open the mission's Practice panel and complete the step (or ask the owner to waive it with a reason), or get the review approved or waived |
| A step cannot be completed from the panel | ErezAgent looks for a matching record itself and found none in this workspace and project | Produce the record (for example run the tests or the scan on the current code), then try again; a typed claim is never accepted |
| A publish or acceptance waits and names a quality check | The project's quality assessment has an open check (Failed, Not tested or Evidence stale), for example a test run, scan or certification made before the latest change | Open Product Assurance > Readiness, run what is missing on the current code, or ask the owner to waive the check with a written reason |
| Practice figures say "not enough data" | Fewer than five verified results | Accept or reject finished tasks with Record how it ended; results from a model never count |
| A review cannot be shared with an outside reviewer | The package holds names, contact details, secrets or an unacknowledged image, the expert has no active login, or the review is outside the expert's ventures and projects | Edit the package or the document list, acknowledge the images you accept, or invite the reviewer first |
| A reviewer cannot sign in | The invitation was used, expired or replaced, the authenticator was not confirmed, the login was revoked, or the expert is deactivated | Send a new invitation from the expert's row (Resend) |
| A new agent's high-risk skill waits for approval | The agent has no saved policy, so skills rated high or critical need approval | Save a policy for the agent in Agent Policies |
| "Edit the brief and ask for approval again" appears when getting the approved text | The brief changed after the owner approved it | Edit the brief, check it and request approval again |
| A mission cannot be deleted, or a review task cannot be cancelled or deleted | An outside order of the mission is not closed, rejected or cancelled | Finish or cancel the order on the engagement, or cancel the mission |
| "Source outside help" is not offered, or an engagement cannot be approved | External sourcing is off, the gap is not marked, no cap is set, or the two outside-spending business policies are not active | Follow the checklist under Settings > External sourcing |
| Build My Business: Analyze is disabled | The list under the buttons says why: owner role missing, AI-analysis consent not granted, no files, or cost not yet estimated or confirmed | Turn on consent in Settings > Data & Privacy (owner), add files, then Estimate cost (and confirm it if asked) |
| Build My Business: a file shows "Could not be read" or "Skipped" | Unsupported format (.doc, .xls, .ppt, Outlook .msg) or a file with no readable content | Save as .docx/.xlsx/.pptx or export the message as .eml, then upload again; the reason is shown under the file |
| Build My Business: analysis stops in local-only mode | No locally hosted model is available (images need a local vision model) | Start your local model server, or switch the mode to Redacted in Settings > Data & Privacy |
| A scanned or photographed customer document sits in the Review Queue | AI-analysis consent is off (photos), or the PDF has no text layer | Grant consent to have photos read by AI, or review the file yourself |
| Approval expired before you could act | Expiry window too short for your workflow | Raise the matching `APPROVAL_TIMEOUT_<RISK>_HOURS` value in `.env` and restart the api; re-trigger the action |
| Memory search returns weak results | Too few memories, or embeddings still queued | Upload more source material; wait for the embedding worker |
| Connector shows Error after saving | Wrong token, or the service is unreachable | Click Sync to see the live health-check error; verify the token in the provider's own dashboard |
| A cloud provider page shows empty/"not connected" | Credentials not set in `.env` | Add the provider's credentials, then `docker compose up -d api` to reload env vars (no rebuild needed) |

---

*(c) 2026 Erez Rozenbaum. All Rights Reserved.*
