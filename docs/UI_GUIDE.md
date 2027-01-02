# ErezAgent -- UI Guide

**Version: v5.3.0**

This guide explains every screen in ErezAgent: what it does, when to use it, and what actions are available. Use this as your reference when navigating the system.

---

## How the navigation works

The sidebar is organized into **13 groups** holding **93 screens** (92 on an installation that is not the platform owner's, since Fleet is shown only there). Each group contains related screens. Some screens have multiple tabs -- you stay on the same page but switch between views using the tab bar at the top.

**Core and All screens:** above the groups, two buttons switch the sidebar view. **Core (13)** is the default for new accounts and shows thirteen screens: Command Center, Setup Wizard, Videos, Executive Office, Build My Business, Mission Control, Approvals, Ventures, Metrics, Dashboards, Connectors, Docs and Settings. **All screens (93, or 92 where Fleet is hidden)** shows every screen in all 13 groups. The screen you are currently on always stays visible in the Core view. Your choice is remembered in this browser; an existing account that had no saved choice keeps All screens. Venture staff accounts see their own focused sidebar without the switch. **Appearance (v4.108.0):** the footer of the side menu has a small **Light / Dark / System** control for everyone who signs in (provider staff and outside reviewers find it in the page header); it is the same choice as Settings > Appearance and is saved with your account. **Language (v4.109.0, Arabic since v4.116.0):** next to it a small language menu shows the current language (**EN**, **HE** or **AR**) and switches the whole application between English, Hebrew and Arabic (Hebrew and Arabic are laid out right to left, so the side menu moves to the right); it is the same choice as Settings > Appearance > Interface language and is saved with your account. The rest of this guide describes the full set, so choose **All screens** to follow along.

Screens with a **badge** (a red or amber number) have items requiring your attention.

**Roles and disabled controls (v4.87.0):** What you can change depends on your role. Observers are read-only everywhere. Operators do daily work (tasks, notes, customers, departments, campaigns, leads, plan cancellation) but do not approve actions (except a step assigned to a business approver role they hold) or run agents. Hard-deleting or cancelling higher-impact records (missions, projects, contracts, deals, customers, leads, subscriptions, budgets, resources, policies, workflows, domains, voice profiles) and rotating or revoking keys are owner-only. A control you are not allowed to use is shown disabled with an "Owner role required" tooltip; if an action is refused, the change is rolled back and the reason is shown. Venture staff accounts see only a focused set of pages (see Ventures below). Since v4.88.0 the Build My Business screens, AI-analysis consent, staff role definitions and agent settings are also owner-only to change and read-only for everyone else.

**Venture Switcher (v3.90.0+):** Just above the navigation groups, a compact dropdown lets you select the venture you're currently focused on. The selection persists across navigation and reload (unlike the old per-page venture filters) and scopes the Command Center's mission list and the 3D Brain to that venture. Selecting "All Ventures" (or leaving it unset) shows everything. You can also enter this scope directly from a venture's card on the Ventures page via its "Drill In" button.

**Readiness banner (v4.25.0+):** A small amber banner may appear at the top of every page,
above the sidebar/content area, listing anything still needed before your company is fully
operational -- Company Foundation, timezone, access/domain, backup protection, owner
communication, or platform health. Each item links straight to the real page that resolves it.
Dismissing it hides it until something new becomes unresolved; once everything is resolved, it
stops appearing entirely. This replaces the narrower banner that only checked Company
Foundation.

---

## Group 1: Getting Started

### Setup Wizard (v4.46.0)
**What it is:** A step-by-step checklist from a new install to your first measured result. It
shows the same seven steps as the **Start here** panel on Command Center and Executive Office, read
from your account's real data: set up your company foundation, state your first goal, connect a
tool, ask the Executive Board, approve your first action, protect your business, and record your
first measured result. A **Next** card at the top names the one step that matters now, with a
**Go** button. A progress bar and "n of 7 steps complete" count the finished steps; each step shows
a done mark and an **Open** (or **Review**, once done) button that jumps to the screen that
completes it. A step that a video explains also has a **Watch how** button that opens that video
on the Videos screen. An **Optional** section links to Persona Management (identity), Agent
Network (agents) and Build My Business. The wizard sits in the Getting Started group and is one
of the thirteen **Core** screens.

**When to use it:** Right after your first login, or any time you want a guided path through the
remaining setup steps instead of hunting for them individually.

**Set up your assistant (v4.107.0):** the wizard's Optional section also lists **Set up your assistant** ("Your language, quiet hours, how and where to be reached, and Telegram."), that opens Settings, Assistant.

### Videos (v4.118.0)
**What it is:** four short videos that show how to get started: **What ErezAgent is**, **First
setup**, **Start your business** and **Chat and voice**, each with one line on what it shows.
Press play on a video to watch it; nothing is downloaded before you do. The videos are part of
the application, so they play without an internet connection to anywhere else. They are in
English with English captions in the picture; when the interface is in Hebrew or Arabic, a note
under each title says so. A **Watch how** button in the Setup Wizard opens the matching video.
The Videos screen sits in the Getting Started group and is a **Core** screen.

**When to use it:** before or during your first setup, or to show someone what ErezAgent does.

---

## Group 2: Executive

The executive group is the high-level view of your AI company. This is where you review performance, ask the board for advice, and see the overall state of the organization.

### Executive Office
**What it is:** Your daily command post. The CEO (your AI executive) greets you with a briefing of everything that happened since your last visit: new opportunities, risks, recommendations, and board-level insights.

**When to use it:** Start here every morning. Type a goal or question in the input box to trigger a full board deliberation. The board (CEO, CFO, CMO, COO, CTO, and other executives) will debate the question and give you a structured recommendation.

**New conversation and chat replies (v4.118.0):** the page reopens your newest conversation; a **New conversation** button above the chat starts an empty one (nothing is deleted; the earlier one stays in the history). While an answer takes longer the chat says "Still working on it. Some answers take a little longer.", and a reply taller than the conversation area is shown from its first line. A dashboard made from the chat shows as a **Dashboard Created** card. When an agent has used its daily token budget the reply says so in a sentence, and the events in the right panel read as sentences in your language. In a voice conversation, words said while the assistant is still preparing its answer get "I could not hear you while I was preparing the answer. Please say it again.", a reply that is not spoken goes back to listening, and a spoken request that opens another page says its answer first. Voice Mode shows its messages under the **LISTENING** label.

**Personal Finances tab (v4.110.0).** Executive Office has a **Personal Finances** tab (the same screen opens at `/personal-finance`), for owner accounts only; any other account sees one sentence saying these pages are private, and nothing is loaded. It holds: **At a glance** (documents to check, open findings, renewals coming up, the mailbox state); **Documents to check** (each document with its fields marked read, inferred or missing, **Confirm** with corrections, **Reject**, **View original**, **Move to a business**, which opens an approval showing exactly what will move); **Money found** (recurring expenses with their price history, findings with their evidence, the three savings figures side by side, researched alternatives with their source and read date, **Ask the supplier**, which shows the recipient and the exact text and says "not sent yet", an optional website-cancellation step list you edit, and the link to the approval); **Mailbox monitoring** (the permission text as it was read, the reading window in months, **Pause**, **Resume**, **Stop reading** with the keep-or-erase choice, **Show the read log**); **Sender rules**; **Add a document**; **Statement import and the private ledger**; and a link to **How long financial records are kept**, which since v4.115.0 is in **Settings**, **Data** (one setting for the whole workspace, what is due in the next 30 days, **Download first** and the holds). **Add a document** offers **Keep anyway** for a document the retention setting removed before. A notice or a My Day line about money opens this tab at that finding.


**A briefing that leads with what needs you (v3.91.0+):** The Morning Briefing now opens with your organization's real state before markets and news: missions that have stalled or gone overdue, decisions waiting on your approval, and (from your second briefing onward) what changed since the last one -- missions completed, new missions launched, work handed off between agents. These render as clickable cards, not just sentences in the narrative -- click one to jump straight to that mission or approval.

**New and unfinished ventures (v4.95.4+):** A venture launched in the last week, or one whose required setup is not finished, is named in the briefing with how far its setup is (for example "2 of 6 required steps done") and the single next step. The same item appears as a "Finish setting up ..." card that opens the Ventures page. If the briefing could not be written you receive a message saying so (an earlier briefing from the same day is kept); press **Regenerate** on the Morning Briefing tab.

**A Chief of Staff digest, not just a briefing (v3.105.0+):** The Morning Briefing tab now opens with a compact row of five tiles above the narrative: Needs You Now, Prepared For You, Handled For You, Waiting For, and Watch. Each tile shows a count and clicks through to the existing Focus Mode, Decision Queue, or Personal Tasks tab -- nothing new to navigate, no change to page density. Personal Tasks gained a Waiting For section for tracking commitments (things you owe, things owed to you), and every approval anywhere in the app now carries a short Decision Preparation brief (why now, recommendation, precedent) inline on its card.

**Needs You Now and Watch now reflect real assumption tracking (v4.24.0+):** Every board
decision's stated assumptions are now tracked through a real lifecycle. If real-world evidence
disproves one, it shows up in **Needs You Now** automatically. Assumptions still being tested show
up in **Watch**. Both are additive to what these tiles already surfaced (approvals, stalled
missions) -- nothing you rely on today changes.

**Personal Goals (v3.106.0+):** A new Personal Goals section on the Executive Office page -- add a goal, set a category and target date, and track it through active/achieved/paused/abandoned. Separate from the business Goal Planner: this is for goals that are yours, not the organization's. If you share an account with other users, your Personal Goals, Personal Tasks, and Waiting-For commitments are now private to you -- other users on the same account don't see them, enforced by the database, not just the screen.

**Waiting For links (v4.99.0):** a commitment can be tied to a venture and a project (both shown in the list) and to a team member or an AI agent -- anyone who can edit Waiting For picks a team member from the team list (every role can read it), or an agent, or types a name. The entry that belongs to an outside order has **Open the engagement**, which opens the External work tab on that engagement. An overdue entry is raised in the Attention Feed on days 1 to 3 and then weekly, from day 7 with higher urgency.

**Blocked across the workforce (v4.45.0+):** The Waiting For panel on the Personal Tasks tab now has a second sub-list, "Blocked across the workforce," sitting below your existing private "Waiting on you" list -- never merged into it, since this one is tenant-wide rather than personal. It surfaces overdue human-owned work and the AI work genuinely stalled behind it anywhere in your organization, not just what's waiting on you personally. Humans and AI agents can now own the same kind of work item and be marked as waiting on each other; an AI agent that hits a blocker only a person can resolve can hand that work to them directly (a real task plus one notification, never a broadcast), and pick it back up automatically once they finish it. Reassigning a task's owner between a human and an AI agent always goes through the same approval flow as any other change -- AI can never silently reassign human work. Ask in plain language: "what's waiting on me," "what's blocked by \<person\>," or "who's overloaded."

**Personal Tasks got a real visual pass, not just tidier spacing (v4.25.0+):** Tasks, Waiting For, and Personal Goals each sit in their own bordered card with a header. Each row also gained an icon box for its category/type (matching Focus Mode's own card style), a priority-colored left border, and real motion when you add, complete, or remove something. The "Add" forms for all three sections were rebuilt too -- category/priority/type are now icon-labeled chips you can actually read, not 9px text pills.

**Business Pulse (v4.60.0+):** A new section below the Chief of Staff digest strip continuously answers "what changed, why does it matter, does anything need to happen" -- built entirely from your existing Attention Feed signals classified into 7 levels, from purely informational up through Critical. A venture selector switches between the company-wide picture and one venture's own. Three expandable tiles: Needs You (a decision, an approval, or something board-level), Already Handled (safe enough that ErezAgent already dispatched it, through the same approval-gated path as any other autonomous action), and Watch (worth knowing, nothing to do yet). Dismissing an item here dismisses the same real Attention Feed signal, not a separate copy. Clicking through to a venture's Health tile shows a daily revenue/missions/customers score -- an honestly partial subset of the full Company Health score, since a handful of domains have no real per-venture data source yet.

**Real root-cause correlation, not just symptom lists (v4.66.0+):** each item now shows a venture/mission label and, when the real cause is known, a **Fix** button linking straight to it -- e.g. "Mission 'Q4 Outbound' is blocked because Gmail is not operational" instead of separate, unexplained alerts for a stalled mission, a failed send, and a disconnected connector. Built only from data that genuinely links a mission to what blocked it, never a guessed cause. "Already Handled" now shows a real, specific description of what ErezAgent did (previously always empty). Dismissing a combined item clears every signal it represents.

**Start here (v4.67.0+, one panel since v4.89.0):** A slim **Start here** panel at the top of
Executive Office (above the tabs, visible on every tab) and at the top of Command Center shows
the single most important next step toward a first real business outcome -- activate your
Company Foundation, state your first goal, connect a capability, send your goal to the Executive
Board, or review a pending approval. It has a **Go** button, an optional secondary link, and a
progress bar with "n of m" over the Setup Wizard steps. It disappears on its own once a real,
measurable outcome is recorded; there is no dismiss button. Every milestone it tracks is read
from your account's own existing data. It also shows an **Explain** link whenever a blocking
reason is present, asking Executive Office directly what's blocking progress. The same steps
appear in full in the Setup Wizard.

**Real deterministic actions in Executive Office chat (v4.68.0+):** Chat now shares the
command bar's real actions -- switch venture, approve/reject an approval, launch a venture,
build a mobile app -- plus five new ones: "run a readiness check", "explain what's blocking
X", and "summarize the company / a venture / a mission", each answered from real existing
data with zero guessing. A reply carrying a real next step now shows a clickable button. A
matching **Explain** button appears on Business Pulse's Needs-You items. Approval Center and
Capability Engine now support opening one specific item via a link, the same way Mission
Control already did -- the matching card is highlighted and scrolled into view. Creating a
mission or starting a Board deliberation from chat now requires your approval first, visible
in the Approvals queue, before it actually runs.

**Business Record actions in chat/voice (v4.85.0):** six more governed actions reachable
the same way -- change a record's stage, request a signature, request missing documents,
schedule an appointment, send a reminder, and reassign a task (always proposed for
approval, never applied immediately). The same actions are also reachable by an external
MCP client through the Inbound MCP Gateway, dispatched through the identical governed path
as chat and voice -- one skill, three surfaces.

**One assistant, everywhere you talk to it (v4.35.0+):** The Board conversation here, the global command bar, voice, and the Agent Chat tab (Conversations, Group 12) now all run through the same underlying assistant. Conversations resume automatically when you reload the page, and a background task's result now appears back in the conversation once it finishes instead of going quiet. You can also ask directly in chat about connector and system health, the shipped documentation, what a department can do, and how two specific records relate to each other. Since v4.44.0, a reply here shows the real agent's configured Persona (avatar + name) instead of a generic bot icon, and a small "consulted: X" note when the agent genuinely delegated part of the answer to another agent this turn -- never shown unless a real delegation happened. Text renders right-to-left automatically when the responding Persona's configured language is Hebrew/Arabic/Persian/Urdu.

**Key actions:**
- Type a goal statement -> triggers board deliberation
- Review the morning briefing
- See outstanding recommendations and whether they were acted on

**Continuing a conversation (v3.88.0+):** When a chat here creates a mission, that conversation is now linked to the mission -- it's no longer lost once you leave the page. Open the mission in Mission Control and click "Continue Conversation" to jump straight back into this same chat, with full history, and keep talking. Older missions created before this feature have no linked conversation and will show "No linked conversation for this mission" instead.

**Attachment chips and masking (v4.88.0):** an attached document appears under your message as a chip with its name and size, in Executive Office chat, the command bar and Agent Chat; the transcript keeps the chip, not the text. The server masks identifiers in the attachment before the AI sees it (the response carries a counts-only note, which the screens do not display); your typed text is never masked. In Local models only mode the send is refused with a message and nothing is stored.

**Add document (v4.89.0):** Attach a document with the paperclip button (PDF, Word, Excel, PowerPoint, CSV, Markdown or plain text) and one **Add document** button appears under it. It reads the document and proposes where it belongs ("This looks like: ..." with a short reason); you can pick another destination in the **Send it to** list. Nothing is created until you press **Confirm**. The destinations are: a goal to shape (opens the Goal brief), a customer solution, business material for Build My Business, the company priority (a draft), the company constitution (a draft), and the venture foundation (a draft, needs a venture selected in the sidebar). The company priority and constitution destinations are owner only. If a document is long, a note says only its first 40,000 characters were used. As of v4.11.0, a first-time visitor also sees an empty-state hint above the composer explaining this option.

**Advanced (under Add document):** the three earlier buttons remain here for direct use. *Start Customer Solution* creates a governed solution-delivery mission from a customer's requirements document, preserves the original file and extracts structured requirements; a confirmation posts into this chat with a link to the new Requirements panel (see Mission Control), and nothing extracted is auto-approved. *Set as company priority* extracts a structured draft (headline, primary metric, target, deadline, key results, constraints) into Company Foundation, never activated automatically; owner only. *Set as Venture Foundation* appears when a venture is in focus (scoped via "Drill In" from its Ventures card) and creates a draft Venture Foundation; see Group 9's Ventures section for reviewing and activating it.

**Stating a goal in chat or voice (v4.89.0):** Describe an outcome you want (for example "reach 20,000 USD monthly revenue within 6 months") and Executive Office asks up to five short questions, then offers a button that opens the Goal brief. When it is not sure you meant to take an action that writes something, it first asks "Did you mean ...?" and waits for yes or no. Since v4.116.1 a sentence that already carries the number and the period ("Win three new kitchen projects this quarter") fills the brief without further questions, a short answer such as "This quarter" updates a brief that was just shown, and goal shaping is available in Arabic.

**Decision Queue is now real (v3.92.0+):** The chat/mission-launcher tab is now labeled **Chat & Launch** (not to be confused with the Command Center in the sidebar). The **Decision Queue** tab shows the same real pending approvals as the Command Center and Approvals page, with working Approve and Reject buttons.

**Executive Conversation Mode (v4.7.0+):** The Chat & Launch tab is now two columns -- the
Neural Core on the left, your full typed conversation on the right, both always visible. Press
"Executive Conversation" to start a hands-free back-and-forth: talk, the system transcribes and
responds, speaks the reply out loud, then automatically starts listening again -- no need to press
the mic for every turn. Everything you say and every reply is also written into the same chat
transcript on the right, exactly like typing. The core's color and motion reflect what's actually
happening (listening, thinking, an agent being delegated to, waiting on your approval) -- when the
board delegates work to an agent mid-conversation, a badge for that agent appears around the core;
if it needs your approval, the approval card appears right there instead of sending you to the
Approvals page. The original mic button for single press-and-release commands still works exactly
as before. In Settings > Voice Interaction, you can turn on **barge-in** to interrupt the
assistant by speaking over it (off by default -- works well with headphones, less reliably through
open speakers), and adjust how long a silence needs to last before your turn is considered
finished.

**Voice buttons and messages (v4.105.x):** in the Voice Assistant a quick click starts recording and the next click sends it, and holding the mic (or Space) and releasing also sends. **Cancel** appears while a recording is being transcribed, and a wait longer than 30 seconds ends with a message. A voice problem is shown as a red message in the command bar and the modal. Settings > Voice Interaction lists the providers this installation can use ("Server default" uses what is set up) and has a **Test voice** button.

**Voice panel position (v4.109.0):** the voice panel stays above the chat history that opens for a spoken reply, so the microphone button can be pressed again, and its first message reads as one sentence. A reply with several lines (a list of approvals, for example) is shown line by line, and in mixed text (Hebrew or Arabic with English) each line reads in its own direction.

**Clearer voice panel, Focus Mode empty state (v4.25.0+):** The voice panel on the left of Chat
& Launch now shows a "Voice Mode" label before you start a conversation, explaining what it's
for. The input area's caption underneath is shorter -- shortcut hints only, since the icon
buttons above it already show what they do. Focus Mode, when there's genuinely nothing needing
your attention, now says so directly instead of showing "Complete these 0 things..." with an
empty list.

**Practice and expert reviews (v4.100.0):** ask "what method are we using for this mission", "how well does our practice work" or "what expert reviews are open", in chat or by voice (also in Hebrew and Arabic; every role can ask). Answers carry counts and titles only, at most three spoken sentences, and say "not enough data yet" below five verified results. Asking to approve, reject or share a review or to waive a step is refused: those are done only in the web app. Telegram answers the same three questions read-only and cannot decide a review. "Why is this project ready?" (v4.101.0) answers from the stored quality assessment with the status, counts and open check titles. Ask "which budgets are over?" or "which contracts need attention?" (v4.102.0, also in Hebrew and Arabic; every role, read only) for counts and names from stored data; Telegram answers the budget question too. Ask "is this deal ready?" or "is this customer ready?" (v4.103.0, also in Hebrew and Arabic; every role, read only) for what the sales or customer-success practice still lacks for the deal or customer named in your message or open on screen; two matching names, or none, ask which one.

**Your personal assistant on this page (v4.107.0):** five additions, all private to the signed-in person.

- **Today card** (Morning Briefing tab, top). Sections **Reminders**, **Tasks due or overdue**, **Commitments due or overdue**, then the business's **Appointments**, **Customer commitments** and, since v4.116.1, **Business tasks due or overdue** (the business tasks assigned to you; your personal tasks stay private). An empty day reads "Nothing is scheduled or due today." It follows your time zone and language (right to left in Hebrew) and refreshes when a reminder fires or a task changes. Since v4.115.0 a meeting with a Google Meet link has a **Join** button.
- **Share a brief** (Morning Briefing tab). Opens a panel: choose **Today**, **Evening close** or **Weekly review**; the preview shows the exact text and the line "N private item(s) left out, N identifying value(s) masked."; choose **E-mail** or **WhatsApp**, enter the recipient and an optional line of your own; **Prepare the message for approval** puts it on the Approvals page. Nothing is sent before you approve.
- **Routines panel** (Morning Briefing tab). One card per routine: its state (**On**, **Paused**, **Schedule not yet confirmed**), "Next run ...", whether "Each run asks for your approval" or "Internal steps only: runs without asking", the token limit of a run, and the buttons **Switch on** (owner only), **Pause** and **Run now**. **Recent runs** lists each run's state (Starting, Running, Waiting for your approval, Finished, Stopped, Did not run, Missed), "N missed while off" and "N tokens used". A paused routine shows "Paused:" with the reason. When your plan's routine places are in use the panel shows the limit with a link to Plan & Billing.
- **Personal Tasks tab.** **Add Task** has **Reminder time** and **Repeat** (Does not repeat, Every day, Every weekday, Every week (same weekday), Every month (same day)). A task with a reminder shows "remind" with its time and repeat rule and two snooze buttons, **1h** and **Tomorrow**; a confirmation shows the new time ("Snoozed until ..."). In **Waiting For**, a row whose other side is a person outside ErezAgent has a **Message** button ("Draft a message to this person (needs your approval to send)"). The **Decision journal** panel has the fields **Decision**, **Reason**, **What you expect** and **Check on**; an open decision shows what you expected and its check date, and when the date has come you record **As expected**, **Better**, **Worse** or **Unclear**.
- **Chat & Launch tab.** Everyday requests work in words, in English, Hebrew and Arabic ("remind me tomorrow at 9 ...", "move my meeting with Dana to Thursday at 15:00", "what did Dana say about the lease?"). A question from the assistant carries **Yes** and **No** buttons that answer only that question; since v4.116.1 a question with several possible answers (which person, which calendar, which free time) carries one button per answer, and a reply that ends at an approval carries a button that opens it. "What needs my attention today?" gives one ranked answer and "Just the urgent one" the single most urgent item; "Send Dana Levi a follow-up e-mail about her kitchen quote" prepares the e-mail as one approval. An answer taken from your records ends with a **Source** line and its time. When work you asked for finishes later, one line is added to the same conversation and the bell counts it. In the chat history, **That's not what I meant** under a reply marks a misunderstood turn. A change asked for by voice is read back ("I heard: ... I will ... Say yes to confirm.") and runs after your yes.

### Goal brief (v4.89.0)
**What it is:** The page where a stated goal becomes a short, reviewable brief before anything is created. Route `/start`, reached from the Start here panel, from Executive Office chat or voice, and from **Add document** (it is not a sidebar entry). Without a brief open it shows a "What do you want to achieve?" box with **Shape this goal**, and a **Resume a brief** list of your open briefs. A brief page has three numbered sections:

- **1. Review the brief** -- a short question box ("Question n of 5") when something is unclear, then editable fields: *Goal*, *Success metric* (what is measured, target, unit, direction, optional starting value), *Timeframe* (within a number of days, or by a date), *Scope* (the whole company, a new venture, or an existing venture), constraints, and the language of the brief (English, Hebrew or Arabic). A "Still missing" line names what is not filled in yet; assumptions and the quote your words came from are shown. Save with **Save changes**.
- **2. Create drafts** -- a checklist of *Company priority draft*, *New venture (needs approval)*, *Venture foundation draft* and *Objective draft*. Each row says whether it is available, created, waiting for approval, or not needed, and why. **Create selected drafts** saves drafts for your review; nothing is created active. A new venture goes through Approvals first. Company priority is owner only.
- **3. Ask the Executive Board** -- **Send to Board** is available once the metric, target and timeframe are set. If they are not, **Let the Board propose the metric** (after a confirmation) sends the brief anyway and records the metric as an assumption the Board will challenge. Since v4.116.1 the request answers at once: the page shows **The Board is reviewing this brief** with the hint that it usually takes a minute or two, updates by itself, and can be left and reopened. The Board's answer is shown in Objective Center, and a **View the Board review** link appears afterwards. When the Board could not be reached, the brief is open again with the reason.

Operators and owners can edit; observers see the brief read-only. **Discard this brief** closes it.

Since v4.118.0 a goal to win customers or revenue is set to increase rather than "reach exactly", a venture named in the goal is the brief's venture, and the Board Room in Objective Center lists every goal the Board reviewed, also one without an objective. Ask "how is my goal doing?" or "what did the Board recommend?" in chat or by voice for its state.

**When to use it:** When you have a goal in mind and want a checked brief, optional drafts, and a Board review in one place.

### Build My Business (v4.88.0)
**What it is:** The screen where you show ErezAgent how a venture works and have it build the matching system. Route `/business-twin`, in the Executive group. It needs a venture selected in the Venture Switcher (otherwise it asks you to pick one). A banner reads "Read-only access" for operators and observers; every change control is disabled with an "Owner role required" tooltip, and venture staff cannot open it. A stepper across the top shows progress through eight tabs:

- **Sources** -- *Your material*: name a bundle, drop files (PDF, Word .docx, Excel .xlsx, PowerPoint .pptx, CSV, Markdown, text, .eml and PNG, JPEG or WebP images; limits shown under the drop zone; Outlook .msg and the older .doc, .xls and .ppt formats are not accepted -- export the message as .eml or save the file in the current format), remove a file, delete a bundle. *Estimate, confirm and analyze*: **Estimate cost**, **Confirm cost** (when above the threshold) and **Analyze**, with a list of what is blocking you and live progress per file. *Or describe your business*: a text box and **Understand my business**. A collapsible *AI-analysis consent* card (the same one as Settings > Data & Privacy) sits at the bottom and opens by default while consent is off.
- **Understanding** -- items grouped into Business, Operations, People, Customer experience, AI, Integrations and Management; a count per evidence label (Verified from source, Inferred, Assumption, Missing information); *Questions for you* with an answer box; *Value hypothesis and assumptions*; *Not covered by your material* (the open gaps, with a count).
- **Preview** -- per-area items with their AI-assisted / rule-based / needs-a-human label; dependency problems that block the build; *What it takes to deliver* (A: Ready now, B: Configuration, C: Extension, D: New development, Blocked); *Connected systems readiness*; *What your staff will see* (pages, actions and record types per role); *What your customers will see* (each customer-visible field has a confirmation checkbox).
- **Decisions** -- Approve, Reject, Edit, Ask a question and Regenerate on each item, **Regenerate section** and **Reject section** on each area, and **Approve in bulk** (never includes items with missing information).
- **Build** -- **Prepare the build**, then *What this will affect* (record types, live records, records failing new checks, rules, portal pages, workflows, document checklists, role changes, integrations, customer exposure, risks, reversibility per step), *Existing records* (Apply to new records only / Migrate existing records / Cancel this change), *Executive Board review* (advisory), *Capabilities that are not ready* (accept the gaps to proceed), **Submit for approval**, then *Build progress* with a step table, **Resume build** after an interruption, and a result banner.
- **Operate and explain** -- *Ask about your business* (Overview, Explain a process, Who handles something, What happens after a stage, Why a document is required, Which system sends a message, What is automated), *Ask in Executive Office* (opens the chat with your question) and *Change how we do this* (a plain-language change request that becomes a draft change in Build).
- **History** -- *Versions*, *Changes* (who requested and approved), *Rollback* (preview of what can and cannot be undone, then confirm), *Drift* (parts changed outside the model), and the status of any record migration (a migration is reverted through Rollback).
- **Templates** -- *Templates* (Install, Review and publish, Archive) and *Turn this into a template* (pick items, name it, review the sanitization report, **Acknowledge and publish**).

A version picker appears on the tabs that work on a specific version. A drift banner appears at the top of the page whenever something built from the model was changed directly elsewhere. Deep links `?version=<id>` and `?change=<id>` open the Preview and Build tabs. The Mission Control requirements panel has a **Business Twin** tab that links here.

**Names, not keys (v4.118.0):** the impact, migration plan, change set, customer exposure and build progress show record types, roles, rules and steps by their titles, fields by their names and step kinds in words. **Regenerate** on an item that needs a record type, field or role the business does not have yet says "Regenerate the whole section instead, so it is added with it." The rollback preview gives its reasons and notes in your language and names each entry, and the same gap found twice is listed once.

**When to use it:** When setting up a new venture from its existing paperwork, when turning an approved customer requirements document into configuration, and whenever you want to change how the business runs and see the impact before it happens.

### Briefing History
**What it is:** An archive of every morning briefing and board deliberation output, searchable by date.

**When to use it:** When you want to revisit a past recommendation, understand why a decision was made, or track how the organization's thinking has evolved.

### Company Health
**What it is:** A real-time KPI dashboard for your organization. Shows revenue metrics, agent performance, goal completion rates, system stability, and budget health in one view, rolled into a single weighted score across 8 domains: Revenue (20%), Operations (15%), AI Workforce (15%), Security (10%), Customers (15%), Knowledge (10%), Integrations (5%), and Assets (10%, v4.6.0 -- the % of your real projects and ventures that are healthy right now, feeding the same overall score every other domain does).

**When to use it:** Weekly review. Quickly spot which departments are underperforming before your board meeting.

**Health Metrics (v4.24.0+):** A new view alongside the domain scores showing how often the board
catches its own contradictions, how often past lessons actually get reused in a new decision, and
how accurate the board's own predictions have been over time (calibration trend).

**Verified first-pass success (v4.111.0).** The AI workforce card shows **Provider call success** (the share of calls a provider answered; that is not the same as the work passing checking) and, beside it, **Verified first-pass success**: work accepted the first time. An average or a return is shown as "not enough data" until enough results stand behind it.

---

## Group 3: Command

This group is where execution happens. Missions are created, agents are dispatched, actions are approved, and runs are monitored.

### Command Center (Dashboard)
**What it is:** The live operations dashboard. Shows active missions, pending approvals (with count badge), recent agent activity, and system alerts in a real-time feed.

**When to use it:** The starting point when you want to see "what is happening right now." All time-sensitive items surface here.

**The 3D Organizational Brain (v3.90.0+):** The centerpiece visualization is a live digital twin of your organization, not a decorative animation. Each glowing sphere is a real agent, colored by department (so you can tell at a glance who belongs to which team) and clustered by department in 3D space. A sphere pulses faster and larger while that agent has an active mission. Solid colored lines between spheres are real relationships -- gold for "this agent owns an active mission" (drawn to the executive hub), magenta for an active agent-to-agent delegation. Hover any sphere for a tooltip with that agent's name, role, department, status, and trust level. Scroll to zoom in or out. Selecting a venture in the Venture Switcher filters the Brain to just that venture's activity. Since v4.46.0, a sphere whose agent has a configured Persona shows its real display name and avatar instead of the raw agent name -- the same identity Agent Network already shows, kept in sync live: approving a Persona change (see Persona Management, Group 6) updates the Brain immediately, no refresh needed.

**Click to inspect, not navigate away (v3.91.0+):** Clicking a sphere now opens an inspect panel right there -- that agent's profile, current mission, a "Continue Conversation" button back to the Executive Office session driving it, and their recent delegation history -- instead of leaving the Command Center. A "View Full Profile" link inside the panel still takes you to the agent's dedicated page if you want it.

**Live Operations and a CEO Snapshot, in the right sidebar on every page (v4.48.0):** The right-hand sidebar -- the same one showing Approvals and Live Events on every screen, not just here -- carries two more sections: Live Operations (who's executing right now, and the most recent delegations between agents from the last 3 days, each showing that agent's configured Persona name where one exists, v4.46.0) and a CEO Snapshot: one glanceable row per business domain (Revenue, Customers, Pipeline, Security, Team, Operations) with its current value and a status dot. Click any row, or the "View >" link at the top, to jump to the full CEO View grid on Command Center. Because this lives in the shared sidebar, both stay visible no matter which page you're on -- not only while looking at the Brain. The sidebar's Pending Approvals section has real Approve / Reject / Discuss buttons on each item -- Discuss opens a quick chat with your chief of staff about that specific approval without leaving the page.

**The full OPERATIONS/CEO VIEW toggle still has its own dedicated section** further down the Command Center page -- the sidebar's CEO Snapshot is a condensed, always-visible preview of the same 6 domains, not a replacement. Toggling to CEO VIEW there shows the complete picture: each domain's full card, trend direction, and secondary metric.

**The 2D Brain view can now inspect too (v3.92.0+):** If you've switched to the classic 2D view (the "2D" toggle next to the Brain), it now has a department legend across the top and the same click-to-inspect the 3D view has -- click a department's glow or its legend entry to open that department's most active agent in the same inspect panel. Persona names/avatars render here too (v4.46.0).

**CEO view cards and agent counts (v4.118.0):** the six CEO view cards and the CEO Snapshot rows read in your language, with amounts in your language's money format. A card with nothing recorded shows "No data yet", "No payments recorded yet" or "No deals yet" instead of 0 with a red dot, and shows a change in percent only when there is a real earlier period. The header's "N ACTIVE / M TOTAL" counts agents that are switched on, the same as the Agent Network.

**Assets panel (v4.6.0):** A real rollup of every project and venture your company operates -- Operated, Healthy, Attention, real Cost, and real Value (when attributable), next to the existing Active Missions and Ventures panels. "View All" opens the Projects page.

### Launch Center
**What it is:** The wizard for starting something new -- a mission, a strategic initiative, a new venture, or a major project. Walks you through defining the goal, assigning agents, setting a budget, and getting board approval before anything executes.

**When to use it:** When you want to kick off a new objective. Do not skip this for significant initiatives -- the Launch Center ensures the board reviews resource requirements before you commit.

### Agent Network
**Live operations (v5.1.0):** the page opens on the **Live operations** tab: your departments around the center with the agents of each one and what each agent is working on now (running missions and steps, open tasks, runs in progress, approvals waiting, work waiting for a person, and what failed in the last day). Select a department to open it and an agent to see its skills, each marked as reading, changing data or acting outside, and whether it works only in one market. **Where it is stuck** highlights departments with approvals waiting, overdue tasks, failed runs, blocked missions or a budget overrun. **Setup health** lists agents with no skills, skills no agent holds and skills that do not apply to your market, with a link to set it. Filter by venture and project; observers can look but not act. The view updates by itself. The **Organization chart** tab keeps the department tree described below.

**Organization chart:** A centered department tree of all 41 specialized agents (the default install holds 46 agent records: these 41 plus 5 internal system entries used only for cost attribution) (redesigned in v4.0.0 for legibility). Executives sit at the top; each department branches below in its own color, with team members rolled into avatar stacks. A gold crown badge marks a department's real, admin-declared head. Since v4.44.0, an agent with a configured Persona shows its real avatar (a corner badge on its department icon, or in place of its initials in a team roster stack) instead of just initials -- shown only when one is configured, never replacing the department color, status dot, trust badge, or skill/mission counts. Clicking an agent opens an in-place inspector (a Persona header when one is configured, plus status, role, real trust level, skill count, performance tier, and a "Set as Department Head" control) without leaving the page. Search by name/role and filter by department, status, or tier using the controls above the tree.

**When to use it:** When you want to understand who is working on what, or investigate why an agent is underperforming.

**Counters and the inspector (v4.118.0):** the counters above the tree include **Disabled** (agents switched off), so Total equals Idle plus Active plus Disabled. In the inspector the skill list shows "Loading..." until the skills arrive and "The skills could not be loaded right now." if they cannot be read, never "no skills" for an agent that has some.

**Per-organization agent settings (v4.88.0):** the shared core agents show your organization's own values -- enabled, status, daily token budget, default model, prompt override and department -- and carry markers telling you when a value is the shared default or your own ("Shared template, using the default settings", "Shared template, customized for your workspace", or "Your own agent"; "Custom instructions" appears when the prompt is overridden). A **Workspace settings** panel with an **Edit settings** button appears in the Agent Network inspector and on the agent's workspace page. The button opens the **Settings for <agent>** dialog with Daily token budget (a whole number of 1 or more, or tick **No limit** to remove the budget), Default model, **Enabled in this workspace**, and **Replace the agent's instructions** (the current override is never shown; saving replaces it and asks you to confirm). When the agent has a custom override, a checkbox lets you remove it and use the template instructions again (this asks you to confirm too). Only an owner can save; the button is disabled with an "Owner role required" note for everyone else. Each change is recorded as an owner-approved change proposal in the audit log and affects only your organization, never the shared template.

### Live Task Runs
*(Formerly "Agent Tasks" -- same screen, renamed v4.46.0 for clarity.)*

**What it is:** The screen where you give an agent a task and see how it runs.

Give an agent a task in plain words and the agent plans it into steps.

- **Safe steps run through the agent**, one after another, and each keeps its real output (for example the drafted email). Later steps are given the results of the earlier ones.
- **A step that sends, publishes or changes something needs your approval**; the plan's own "safe" label does not skip this. When a connector is authorized for it (for example a connected email account), the step becomes an approval. An email shows its recipient, subject and text, and goes to an address you wrote in the task. When no connector is authorized, the step is shown as **Blocked** with the reason, and nothing is asked of you.
- **After you decide**, the run shows the outcome of each approved step: done, failed or rejected.

Executing a task waits for its result, which takes a few minutes when the plan has several steps; the screen waits up to 20 minutes and the run carries on even if you leave the page (open the agent's recent runs to see it). Recent runs of the selected agent are listed beside the form with their status, tokens and estimated cost (the total of the model calls the run made).

**When to use it:** When you want an agent to do a piece of work and see, step by step, what it produced and what is waiting for you. A run's cost shows beside it, so you can see what a task costs in AI tokens.

### Mission Control
**What it is:** The master list of all active and completed missions. A mission is a multi-step objective with assigned agents, a defined goal, a budget, and measurable success criteria.

**When to use it:** When you need to see the status of an ongoing initiative, reassign agents, or close a completed mission.

**Continue Conversation (v3.88.0+):** Every mission card has a "Continue Conversation" button. If the mission was created from an Executive Office chat, this reopens that exact conversation (full history) so you can keep discussing it without losing context. Fresh installs start with an empty Mission Control until you create your first real mission.

**Lifecycle controls (v4.46.0):** An active mission's card now has real **Pause** and **Cancel**
buttons; a paused mission shows **Resume** instead. A mission stalled at the planning stage
(rare -- happens when the AI's own plan validation fails) shows a **Replan** button to retry.
These call the same real backend endpoints Executive Office already used internally for its own
mission actions.

**Status rules and outside work (v4.99.0):** a cancelled mission cannot be resumed or advanced, and a completed mission cannot be cancelled, resumed or paused; a refused action shows the server's reason. Every mission card has an **Outside work** button that lists the engagements linked to the mission (title, state and due date only). Cancelling a mission with a live outside order keeps the order and says how much was kept open, because only the owner can cancel an order. A mission with an unfinished outside order cannot be deleted: the message says to finish or cancel the engagement, or cancel the mission. Blocked missions appear in the morning briefing.

**Completion and customer e-mail (v4.116.1):** a mission whose plan is finished is shown as completed; one that still needs the record of a required step says so and stays below 100%; one whose plan failed is shown as blocked. A plan step that writes to a customer appears as one outreach approval that shows the whole message.

**Stage badge and the steps the agents ran (v4.118.0):** the stage badge reads IN PROGRESS, WAITING, BLOCKED or COMPLETED for a mission whose plan is running, on the web and the phone, instead of "N/A". The **Tasks** panel has a **Steps the agents ran** section: each step of the mission's latest plan ("Step 1", ...) with its status (for example Not started or Skipped) and **Show what this step produced**, which opens the step's result as formatted text. A mission whose work ran as plan steps no longer says it has no tasks. When a mission stops, its card says why in a sentence and whether to choose **Resume** or **Replan**.

**Practice, required steps and expert review (v4.100.0):** a mission card shows the practice chosen for its work, the number of required steps still open and the state of any expert review; the mobile app also shows "k of n steps done" (waived steps counted apart) and up to two open step titles. **Practice** explains the choice: why, which inputs were observed, assumed or missing (never a score), and each required step. An owner or operator completes a step when ErezAgent finds a matching record itself (a document, a passing test run, a finished scan on unchanged code, a browser scan of the required routes, a release certification for the current code, a threat model, a person's approval, a decision record); a typed claim is refused with the reason. A work item can select up to five practices. A matching record shows the work was done and recorded, not that it is good. Only the owner can waive a step, in the web app, with a written reason of at least 10 characters. While a blocking step has no matching record, publishing, sending, committing, deploying and a project's acceptance wait and the message names the step. The **Expert review** panel requests a review and shows its label ("reviewed by <name>", "self-review", "recorded by the owner on behalf of <name>", "waived by the owner"), only when a record exists. **Tasks** lists the mission's tasks: the owner can run an open agent task and read its result, and the owner or an operator can **Record how it ended** (accepted the first time, accepted after rework, rejected, abandoned), which feeds the practice results. For finance and legal work, a venture spend, committing a Decision Lab option and sending a contract for signature are held while the task they belong to has an open required step; voiding or crediting an invoice and changing the billing method are held only if a task, mission or project was linked to them.

**Requirements panel (v4.9.0+):** Any customer-solution-delivery mission (started via "Start
Customer Solution" in Executive Office chat -- see above) shows a "Requirements" button on its
card. Opens a four-tab panel: **Requirements** lists every extracted requirement with its type
(explicit, inferred, recommendation, assumption, open question, conflict, or out of scope) and
lets you approve, reject, or amend it; **Coverage & Feasibility** shows gaps/contradictions/
duplicates/systems-of-record and lets you re-run the analysis, with a prioritized list of
clarification questions; **Blueprint (v4.10.0+)** generates a technical solution plan from your
approved requirements (architecture, security model, deployment plan, delivery waves, open
decisions), lets you submit it for a real Executive Board approval, and shows the board's
assessment once reviewed; **Business Twin (v4.88.0)** proposes a model of the customer's business from the approved requirements, sorted by what each takes to deliver (A/B/C/D), and links to Build My Business to review it. When every approved requirement is configuration only, no standalone application is generated and the Blueprint tab says so. Nothing is ever auto-approved.

### Action Center
**What it is:** A live feed of all high-risk agent actions that are awaiting your approval before they execute (sending emails, publishing content, making financial transactions, deploying code). Each action shows its risk level, which agent requested it, and what exactly it will do.

**When to use it:** Multiple times a day. Never let the approval queue build up -- unapproved actions block agents from completing their work.

**Key rule:** A gated action waits for your explicit approval: an action is gated when its skill or action is marked as requiring approval (by default sending, publishing, deploying, deleting and spending), when an agent or autonomy policy requires it, or when its estimated cost is above the approval threshold (default $5). Other actions run and are logged.

**Real edit persistence (v4.46.0):** The pencil icon on any pending action now saves your edited
summary to the server, so it sticks across a refresh instead of reverting.

### Autonomy Policy Console
*(Formerly "Execution Hub" -- same screen, renamed v4.46.0 to describe what it actually controls: how much autonomy agents have, not a generic run monitor. For an agent's own task runs, see Live Task Runs above.)*

**What it is:** The monitoring dashboard for autonomy tiers and execution policy across your AI workforce.

**Unknown outcome (v4.107.0):** a run whose result an outside service did not confirm shows the panel "Whether this happened is unknown: the provider gave no definite answer. Check the outside system, then record what you found. Nothing is sent again from here." Fill **What you checked** and choose **It happened** or **It did not happen**.

**When to use it:** When reviewing or adjusting how much agents are allowed to do without a manual approval.

### Capability Engine
**What it is:** Three tabs.
- **Connectors tab:** The marketplace for external integrations. Search the connector catalog and activate a connector; the Marketplace, Active, Capability Gaps and Registered Actions views show what is available, what is running and what agents can call.
- **Capability Registry tab:** Catalog, Find by Need, Readiness and Add Capability views for the AI tools, APIs and MCP servers your organization owns or is acquiring. Each capability goes through an 8-stage lifecycle from discovery to active use; the Catalog shows its maturity stage, which departments use it, and its performance metrics. A **Readiness** sub-tab (v4.59.0) lets you check, on demand, the real evidence-backed status of any capability by name -- OPERATIONAL, CONFIGURED, DISABLED, UNAVAILABLE, and more, never a guess -- and, for any mission, view its recorded capability dependency chain. Moving a capability to its next stage is an owner action and is checked: a recorded evaluation score of 60 or more to recommend, a recorded recommendation, the owner's approval (the Approve button at the approval stage), a configured integration, a healthy health check and written usage and ROI notes. When a check is not met the screen lists what is missing. Configure records an evaluation and can return a capability to discovery. A weekly review re-runs the health check on deployed capabilities and tells you when one stops responding.
- **External work tab (v4.99.0):** engagements, providers and history for work that needs an outside person; described below.

**When to use it:** Use Connectors when you want to extend what your agents can reach (e.g. add a web search tool or a GitHub integration). Use Registry to see what's already available before acquiring something new, or Readiness to verify a specific capability is actually working before relying on it.

**Capability Gaps (v4.99.0):** the Capability Gaps view lists each gap with its real status (Detected, Recommendation pending, Board review, Approved, Acquiring, Monitoring, Resolved, Dismissed), its venture and project, and counts a gap as open until it is resolved or dismissed. The owner resolves, dismisses (a reason is required) or approves a gap; for other roles the buttons are shown disabled with "Owner role required". A refused change is shown in words. Active and failing connector cards also have **Check health** and, for the owner, **Deactivate** (with a confirmation).

**Ways to close this gap (v4.99.0):** inside a gap card, a list of every real option -- existing skill or agent, existing connector, a generated skill or connector (at least 48 hours), a person on your team, AI with human review, and an outside specialist when that is switched on -- ranked by stated rules, with the chosen option and the reason. A cost or lead time shows only when recorded, otherwise "unknown". **Assess again** recomputes, **Compare in Decision Lab** builds a scenario of the best options (at most four), **Source outside help** starts an engagement (when it is not offered, the same place says why), and the owner's **Mark if an outside person is needed** control lets the outside specialist appear in the ranking.

**External work tab (v4.99.0):** Engagements, Providers and History. An engagement shows its status in words (Draft, Brief awaiting your approval, Brief approved, Finding a provider, Engagement awaiting your approval, Engaged, Delivered, In review, Accepted, Closed, plus Revision requested, Rejected, Cancellation waiting for the owner, Cancelled and Approved, not applied), provider, due date, price in its own currency with the USD value the owner typed (the box is disabled for other roles, and changing the price or currency clears it so it is entered again), venture and project; every typed value carries an "owner-reported" mark. Inside an engagement: the brief editor (typed fields, **Check the brief**, the exact text and SHA-256, AI suggestions marked "AI draft" that count only once accepted, attachments by name and SHA-256, with a box the owner ticks to share the author, company or manager a PDF or Office file names; pictures are re-saved without camera, time and place), **Get the approved text and search guidance** with copy buttons (if the brief changed after approval it says "Edit the brief and ask for approval again" and hands out nothing), **I have shared the brief**, the facts form, the request to engage, the spend ledger, payment requests (the amount typed twice, with **Take back this request** while one waits for the owner or could not be applied), deliveries with their checks in words (Passed, Failed, Note) and an advisory AI review, **Accept**, **Request revision**, cancel, **Keep the order** and **Close**. Approvals of a brief, an engagement and a payment are decided on the Approvals screen, owner only, web app only; a message, e-mail or push about them points to that screen without repeating their text. The engagement approval covers the provider's name, platform and contact details, so editing the provider before the decision stops it. The review task and delivery step read "Waiting on an outside provider"; the review task has no due date until work is delivered and cannot be cancelled or deleted from Tasks while the order is live. Providers lists sellers (erasing one replaces the name and contact details); History shows counts and "Insufficient data (n of minimum)" below the minimum. The views are plain navigation buttons, and focus moves into an opened engagement and back to the view list when it closes. A form you are typing in keeps your text when the record refreshes and names the fields that changed elsewhere; a file can be attached to or removed from a brief only after its unsaved changes are saved. The tab opens from links such as `/capability-engine?tab=external` and `?engagement=<id>`.

**When to use it (outside work):** only for work ErezAgent cannot do itself and where you want a person outside the company to be accountable. Nothing is sent, ordered or paid for automatically; you contact the seller yourself.

### Approvals
**What it is:** The dedicated approval queue. Identical function to the Action Center approval section but presented as a full-page view for when you have many approvals to process. As of v3.97.0, multi-step approval chains are enforced, not just templated -- a later step can't be approved before the one before it, and rejecting one step cancels the rest of the chain; only the currently-actionable step of a chain is shown.

**Connected Business Operations (v4.31.0):** a recommendation from one of the 6 new business-operation skills (weekly business review, meeting follow-up, project/customer risk review, overdue-payment/vendor-renewal review) appears here as a `CONNECTOR ACTION`-type approval, same Approve/Reject flow as everything else. Approving it dispatches the real connector call immediately.

**Avatar video approvals (v4.121.0, web and phone):** the card shows the script, the avatar, the voice, the language and the size. It has the required field **Maximum you approve (US dollars)**, up to 1,000; **Approve** is available once an amount is typed. On the phone a finished video can be played from the same screen.

**Persona changes (v4.44.0, self-service UI v4.46.0):** A proposed Persona edit or a new Persona
creation appears here as a `persona.apply`/`persona.batch_create` approval, same governance as
everything else -- but you can also approve or reject it inline from Persona Management (Group 6)
without leaving that page.

**Who asked, why, and what it serves (v4.92.0):** each approval lists the agent that asked (name and role), the reason, and the mission and goal the action belongs to, so you can decide without leaving the page. Expand a card for the preview of exactly what will be sent or changed. A gated skill, such as launching an initiative, lists its inputs one per line.

**Cards in plain words (v4.116.1):** a card names what will happen (*Book the meeting "Kitchen quote" with Dana Levi*) and lists the facts you decide on as sentences: the person by name, the time in your own time zone, whole numbers without ".0", and translated labels (**To**, **Subject**, **Text**, **Amount** and others) in Hebrew and Arabic. A completed booking is shown as completed in the history; a step that could not be carried out is shown as not done. An appointment whose booking, new time or cancellation waits for approval says so on its page with **Open Approvals**.

**Full text, labels and retries (v4.99.0):** an outbound message, connector write or document request is shown in full with its SHA-256 on its own line, and the sender checks the hash again just before sending. Cards are labeled OWNER ONLY or WEB APP ONLY; money, contract and outside-work approvals can be decided only by the owner in the web app. A payment approval needs the amount retyped before Approve is enabled. Approved decisions whose apply failed are listed under **Approved, not applied** with the reason, attempt count and failure kind in words, and an owner-only **Retry**. The three outside-work approvals show their facts (provider, price, due date, brief version) as a list above the full text.

**Personal approvals, routine runs and unknown deliveries (v4.107.0):**

- **Yours alone.** An approval for a reply, follow-up, shared brief or recap from your own mailbox, and a browser task, is shown only to its person and decided only by that person in the web app. The card shows **From:** with the address and whether it is your own mailbox or the business mailbox, the recipient, the subject and the whole text.
- **A routine run.** The card is titled with the routine and the run time (for example: Routine "Weekly report": run of Monday 09:00) and lists what the run does, one numbered line per step with its exact values, for example "1. Create a task: Prepare the weekly report" and "2. Send a message ... It asks for its own approval with the exact content before anything is sent." It also shows how many times a failing step is retried and, when there is one, the undo workflow. "Approving starts this one run only." Switching a routine on has its own card ("Switch on the routine ...", then "Each run does:").
- **A browser task.** Every step, the sites it may open and a short check code. Owner only, web app only.
- **Canva.** One card can cover "create this design, then export it"; both steps are listed.
- **Held support replies.** A reply the AI wrote for a customer that needs your decision, with "Held because: ...".
- **Delivery unknown.** A section above Pending for outreach e-mails whose delivery could not be confirmed; check your sent mail before sending again.
- **Not sent (v4.115.1).** A section for approved outreach e-mails that were not sent, one row each with the e-mail and the reason: "Not sent: there is no e-mail connection. Connect e-mail under Connectors, then send it." or "Not sent: it was approved more than a week ago. Send it if it is still wanted." **Send** (owner) sends it and the button then reads **Sent**.
- **Retry.** Retrying an approval whose first attempt may have gone through shows "it may already have been sent. Check the outside system before you retry." and asks you to confirm.

**Review approvals and who sees what (v4.100.0):** a review decision has its own card with the package ErezAgent prepared, its SHA-256 and the four decisions (Approve, Approve with conditions, Changes required, Reject); plain Approve and Reject are not offered for it. Sharing a review with an outside reviewer is an owner-only approval that lists the reviewer, the access window and every document. Both are web-app only. Operators and observers see owner-only and web-only approvals only when they are addressed to them, and the mobile app shows a web-only approval as a title with a pointer to the web app. An older decision can be loaded with "Show 10 more".

**E-mails you asked for and data sources (v4.118.0):** a message from the business mailbox that you asked for (a follow-up, a shared brief or a new e-mail written from chat or voice) is titled "An e-mail you asked for" and shows From, To, Subject and the checks, then the whole message under "The message:", with "Sent through:" and the connection's name (for example Gmail). The reason line of a connector action is a plain sentence, and the rollback line of an action that has not run says so in your language. An approval to connect a database is labeled **Data source**. Approving or rejecting appears once in Live Events and lowers the waiting count once. A build in Build My Business is described in full in your language: counts, policy, customer-visible fields, roles, steps that cannot be undone, removed items, risks, connectors, the goal and the Board's advice.

**Edit an e-mail before approval (v4.120.0):** a waiting outreach e-mail, support reply, reply from your own mailbox, meeting recap or e-mail you asked for has **Edit e-mail** under its preview ("Change the subject and text before you decide. The recipient stays the same."). The editor shows **To** and **From** read only, the subject and text fields with **Characters: N of M**, an outreach e-mail's unsubscribe line as "Added under the text as it is", **Save changes** and the current **Check code**. After saving, the card says "The e-mail was changed. Its new check code is ..." and lists the earlier changes (**Change N**, by you, by a named person or by another person, from the Web app or the Phone app) with the text **Before** and after. While the editor is open, Approve is off. If someone else changes the draft while you edit, your text is kept with **Show the new draft** and **Start again from the new draft**.

**When to use it:** When you have 5+ approvals pending and want to process them efficiently.

### Attention Feed
**What it is:** A prioritized feed of everything that needs your attention right now: expiring licenses, failing agents, unapproved high-risk actions, board alerts, system degradation warnings.

**Links and closing (v4.116.1):** every notice opens the approval, the meeting, the customer or the mission it is about; a new approval gets a notice at once; and a notice closes by itself when the approval is decided, the meeting is cancelled or its preparation is ready.

**Reports and budget alerts (v4.118.0):** a scheduled report delivered "In the app" also stays in Notices (web and phone) as **Scheduled report: "<dashboard>"** with a link to the dashboard and its period in words ("The report for week 51 of 2026 is ready."). An agent's token-budget alert is one per agent and closes by itself when the agent's day is over or its budget was raised. A goal the Executive Board reviewed that waits for your decision appears in "what needs my attention".

**When to use it:** When you see a notification badge in the sidebar but are not sure which screen it is on.

### My Work (v4.85.0)
**What it is:** One itemized list across your open tasks, pending approvals, and open loops -- the same five sources Command Center's counts are drawn from, but as real rows you can filter (by status or item type) and click through to, instead of just a number. If you manage staff, a team workload panel shows who's carrying the most open work across your venture(s). A staff member sees only their own scoped venture(s) here. Mission steps show their due date, and the Waiting For entry of an outside order is listed for your workspace's users (not for venture staff).

**When to use it:** As your own daily work queue, or a manager's view of who's overloaded, without checking each source page separately.

### Operational Dashboard (v4.85.0)
**What it is:** A read-only operational health view over Business Records -- which records have stalled (days in the current stage past a disclosed threshold; an edit does not reset the count), workload distribution across your team (failed tasks are counted separately and are not open work), and where records bottleneck by type and stage, with the median days per stage and the number of records it rests on.

**Operations practice (v4.105.0):** a **Practice** card and an **Operations practice** panel below the figures list the open improvement tasks (PDCA, DMAIC, Theory of Constraints, root cause analysis) with what each still needs. Open a task to see its baseline and after values with a comparison (**not comparable** says why), the chain of suspected causes, and the constraint finding (**No constraint demonstrated** unless completed waits show one). Operators and the owner can **Record a measurement**, **Measure from recorded data** over a finished period, plan a cause, conclude it on a measurement or a record, and **Open a constraint analysis**. The former Bottleneck Groups figure is now **Open Record Groups**: where open records wait right now, not a measure of a constraint.

**When to use it:** A periodic check for a process quietly backing up, before it becomes visible to a customer.

### Operational Workspaces (v4.50.0)
**What it is:** Where you monitor and act on an ongoing operational commitment ErezAgent manages
on your behalf -- a pricing floor, an SLA credit policy, and similar rule-driven missions that
keep running after a project delivers, not just a one-time build (the Business Operations
Runtime). Each workspace shows its live queue, full decision history, and anything genuinely
needing your review. A new workspace appears automatically when a delivered solution needs one. Saving a layout again updates the existing one, and an item that cannot work yet is marked **inert** with the reason. A pricing or credit write that could not be read back yet shows **Verification pending** (read again every ten minutes, three attempts, then **Verification failed** for you to check); a write that was not sent shows **Publish failed** or **Issue failed**.

**When to use it:** Review the same way you'd review the Approvals queue -- a tripped circuit
breaker or a growing exception queue is the earliest sign something needs attention.

---

## Group 4: Strategy & Governance

Where your company's constitution, strategic plans, and top-level policy live -- the rules the rest of the organization operates under.

### Company Foundation
**What it is:** Your company's constitution and company priority -- its identity, values and strategic principles, and the current goal it is working toward. Three tabs: **Constitution**, **Company priority** (called the mission before v4.89.0) and **Board Preview**. This content is injected into every board deliberation so that all AI decisions are grounded in your organizational identity. A warning shows on a tab when no constitution or no active company priority is set.

**When to use it:** Set this up during initial configuration. Update it whenever your strategic direction changes. This is the most important thing to get right.

**Constitution from a document (v4.89.0):** On the Constitution tab, a **Start from a document** card (owner only) takes pasted text or a loaded .txt or .md file; **Create draft from document** extracts a draft constitution. A note appears when only part of a long document was used. Drafts are listed under **Draft constitutions** with an **Activate** button -- nothing goes live automatically. Executive Office's **Add document** can also send a document here.

**Draft company priority (v4.63.0+):** A company priority created via Executive Office's Set as company priority button, or from the Goal brief, shows up here as a draft, visible even before you've ever had an active priority. Each draft has an **Edit** button to correct its fields and an **Activate** button to make it live -- nothing from a document becomes your active company priority without this explicit step. Every write action here (create, edit, activate, pivot, amend for either Constitution or Company priority) requires the owner role.

**Venture Foundation (v4.64.0+):** this page covers your general, tenant-wide identity. Each
individual venture (Group 9, Ventures) can additionally have its own Venture Foundation --
opened from a **Foundation** button on that venture's card, not from this page -- injected
alongside (never instead of) what's configured here.

### Objective Center
**What it is:** The strategic layer above projects. Create and track objectives of any type: commercial product, internal automation, personal goal, investment, research. Each objective has measurable success metrics, a health score, and an AI review history. Its **Decision Lab** tab (called Scenarios before v4.97.0; the old `?tab=scenarios` link still opens it) lets you test a decision before committing to it -- see below. Since v4.44.0, each executive's real position card shows their configured Persona avatar next to their role badge, when one exists -- identity only, never affecting the real per-executive deliberation itself.

**When to use it:** When you want to manage something strategic that spans multiple projects and missions. The Objective Center answers "are we achieving what we set out to achieve?" Use the Decision Lab tab specifically when you're choosing between real alternatives, not just tracking one plan.

**Decision Lab:** Frame a real decision as 2-4 competing options and test it from stated inputs. It does not predict the future: every figure comes from a driver whose source and evidence label you can see, and a value nobody knows stays unknown. A scenario opens at `/objectives?tab=decision-lab&scenario=<id>`. For the selected scenario the tab shows, top to bottom:
- **Baseline** -- **Capture baseline** freezes what your own data says now (revenue, pipeline, customers and so on) with its source and time. A measurement with no data shows as unknown, never zero. Baselines are kept, not replaced.
- **Options** -- up to four, each with **Check capital and capability** and **Request Commit Review**. If an option's result cannot be estimated, an acknowledgement box must be ticked before its review can be requested.
- **Drivers** -- a table of the values the decision depends on: low / mid / high, unit, evidence label, source, the result it feeds and the stress tests that change it. **Add driver**, edit and delete need the operator or owner role. A derived driver is a formula over other drivers (numbers, driver keys, + - * /, min, max, abs). **Propose structure** asks the model for the structure only -- which drivers exist, their labels, units and formulas; every value it suggests is left empty, and nothing is invented. When a model chose which measurement of your data a driver uses, the row says so and shows the measurement, its unit and its usual evidence class; the figure stays inferred until you press **Confirm mapping** (operator or owner). Renaming or editing such a driver never confirms it.
- **Evaluation** -- **Evaluate** computes a range per option and ranks them on one result. Each option shows its confidence, what the figure rests on, and, for an option that cannot be estimated, the missing input (`needs a value for "Cost"`); results other than the main one are listed apart, under "Other results (not ranked)", and a figure that cannot be estimated carries no evidence label. When a result uses the same input with a range more than once (for example `10/price - 3*price`), a note says the range may be wider than necessary, because each use is treated as independent. Options are listed best first. Amounts are written in full with separators (a range reads `$6,000 to $27,000 (mid $19,200)`, a negative `-$2,400`), every dollar figure carries its `$` sign (the drivers table included), a range never mixes whole dollars with cents, and only millions are abbreviated. A banner appears when inputs changed since the last run.
- **What would change the decision** -- **Run sensitivity** moves each input that has a range to its low and high and shows which ones flip the preferred option, and at what value. **Stress test** applies a shock (revenue drops, costs rise, demand rises, churn, capacity lost, the largest customer lost) to the drivers tagged for it; a shock that reaches no driver says so instead of showing a number. A result can be kept in the record or computed for the view only.
- **Executive Board** -- **Request Board Deliberation** shows the ranking and rationale, any abstentions, the evidence the Board asked for, and a notice when the Board could not complete its review (the commit review then stays locked).
- **Turn the decision into work** -- each option has a conversion plan (objective with measurable success metrics, mission, tasks with a person or agent as owner, and watches). The plan can be edited until a conversion is requested; after the commit only the committed option's plan can be corrected, and only while no conversion is waiting for approval, being applied or applied. After a rejection, a lapsed approval, a failure or a rollback the plan is shown again and the owner can press **Request conversion again**. Changing a scenario the Board has reviewed returns it to draft and clears the Board's ranking, and the screen says so before you save. After the owner approves the commit, **Request conversion** (owner only) creates a second approval; once applied, **Roll back** (owner only) reverses it through another approval.
- **Expected versus actual** -- each watch shows what was expected by a date and what was measured; a metric with no data is shown as "could not be measured".

The six evidence labels, written on every number: **Verified**, **Observed**, **External evidence**, **Assumption**, **Inferred** and **Unknown**. A scenario that is under review, committed, rejected or archived is read-only. Observers can read everything and change nothing. The same decisions can be asked about in Executive Office chat or by voice ("where does the pricing decision stand", "what if revenue drops 30%", "help me decide between ..."); a what-if is calculated for the answer only and nothing is saved.

**Open an objective (v4.92.0):** **Open** on a card opens that objective's own page: its target outcome, success metrics with progress, health and the date of the last AI review, the Board's decisions, its metric history, and a **Board review** link to the deliberation behind it. **AI Review** runs from the page, and **Activate** is offered while the objective is a draft (the capability-gap dialog appears there too).

**Board Room: questions, abstentions and evidence requests (v4.89.0):** A Board review shows each executive's position card with confidence. An executive who lacks the information to judge shows **Abstained**, with the reason, the **Missing information**, and whether that information can be acquired. Open questions an executive raised are listed on its card. The CEO synthesis can add a note when every executive agreed with overlapping reasoning ("Treat as one view, not independent confirmation") and an **Evidence the Board asked for** list. A review of a Goal brief opens here from the brief's **View the Board review** link.

**Automatic learning (v4.26.0+):** An objective's own assumptions are checked automatically
against its real progress. When one is confirmed or disproven, ErezAgent writes down what it
learned as a Strategic Lesson and carries it into future related decisions on that same
objective. Any objective can opt in; revenue objectives can opt in out of the box.

### Strategic Plans
**What it is:** The library of AI-generated strategic plans -- structured plans created from your goals, broken into phases, milestones, and task sequences.

**When to use it:** Review and approve plans before they execute. Each plan shows its rationale, risk assessment, and expected outcomes.

### Autonomy Score
**What it is:** A single composite score (0-100) measuring how autonomous your AI organization is -- what fraction of decisions are made and executed without your manual intervention. Tracks trend over time.

**Autonomy for internal work (v4.107.0, owners):** a card on this page. Each internal action (e-mail, content, social-reply and LinkedIn drafts, lead scoring, qualifying and ranking, meeting briefs) shows its level, **Asks first** or **Runs without asking**, and its evidence ("N of 10 approved runs", with reversals when there are any). **Propose** is available once the evidence is complete and answers "Proposal created. Approve it under Self-improvement."; a waiting proposal is marked. **Ask again** returns one action to asking first and **Reset all** returns every action. Actions that reach outside ErezAgent are not on the card and always ask.

**When to use it:** A quick health check on whether agents are operating effectively or constantly waiting for you.

### Autonomous Rules
**What it is:** The rulebook for autonomous agent behavior. Define conditions and actions: "if the customer health score drops below 40, trigger a check-in email." Rules can operate at any risk tier.

**When to use it:** When you want agents to react to events automatically without waiting for your manual trigger.

### Operating Doctrine (v4.60.0)
**What it is:** Where you define how a business, venture, department, agent, or mission should operate -- communication tone, minimum evidence requirements, research requirements, publishing restrictions, spending boundaries -- without any code change. Pick a scope and a rule; a more specific scope (say, one mission) always wins over a broader one (the whole company) when both set the same rule, and every resolved rule discloses exactly which scope it came from. A fixed set of security- and approval-critical rule names can never be set here, at any scope, by anyone -- enforced structurally, not as a setting. A conflicting spending-related rule against a stricter broader-scope limit is rejected outright with a clear reason; other conflicts show as a non-blocking warning. Every rule is versioned, with one-click rollback to any earlier version.

**When to use it:** Whenever you want a specific business, venture, department, agent, or mission to behave differently from the platform's defaults, without waiting on an engineering change.

### Agent Policies
**What it is:** The permission framework for agent behavior. Define what each agent can and cannot do autonomously -- which connectors they can access, what risk tier they can self-approve, what topics are out of scope. As of v4.49.0, the Send Emails / Use Internet / Touch Customers toggles are enforced the moment an agent tries to act, not just recorded as configuration. Since v4.93.0 Read CRM, Create Deals, Send WhatsApp, Spawn Sub-Agents and Modify Agents are enforced as well and start ticked on a new policy; untick what an agent must not do. Modify Budgets is retired. A notice lists any agent whose policy has all five of those flags switched off, with **Allow all five** per agent and a confirmed **Allow all**; the page shows a loading state until the policies have loaded.

**No saved policy (v4.100.0):** for an agent with no policy, a skill rated high or critical waits for approval, as with "high risk only"; the screen says so. Only a saved policy with approval mode "never" lifts this. The two connector boxes and the Notes box have their own text and accessible names.

**When to use it:** Initial setup and whenever you onboard a new agent or change a trust tier. Each workspace keeps its own policy for a shared agent (v4.92.1).

### Approval Rules
**What it is:** The owner's list of auto-approve rules. When an action already needs your approval, a rule that matches it approves it automatically: the action's risk must be at or below the rule's limit (Low, Medium or High), and its action type and agent must match if the rule names them. Rules never apply to actions that do not need approval, and a Critical-risk action always waits for you. Each rule shows whether it is on, its limit, its action type and its agent. Create, edit, switch on or off, and delete (with a confirmation); a rule cannot be switched on if it would cover Critical risk. Every change is recorded in the Audit Log. Only the owner can open this screen; it is also linked from Approvals. Ask Executive Office "what do I auto-approve?" (typed or spoken) for a summary; rules are never created from chat.

**When to use it:** To let routine, low-risk actions go ahead without a click, and to review what is approved without you.

### Business Policies (v4.99.0)
**What it is:** The rules that decide whether a business action, such as a price, an SLA credit or outside spending, may go ahead. A policy covers one scope (a type and a key, for the whole workspace or one venture or project); with no active policy the action is refused. The page opens on an overview of every policy, has shortcuts for the two outside-spending policies (`engage_external_provider` and `release_external_payment`, scope type `external_spend`) and a lookup by scope. Each version shows its status in words and every rule as a sentence: floor, ceiling, guardrails, rate limit, cooldown, freshness, allowed and blocked actions, escalation and the circuit-breaker state. Owner only: **Edit as a new version** (a draft; the active version stays in force), **Submit for approval**, **Discard this draft** or **Withdraw from approval**, **Reset the circuit breaker**, **Create the first version**, and **Ask for approval to retire it**. Activation and retirement happen only when the owner approves them on Approvals. Operators and observers can read everything and see the controls disabled.

**When to use it:** Before the first outside engagement, to create and approve the two outside-spending policies, and whenever a pricing floor, SLA threshold or spending rule changes.

**Limits and approvals (v4.104.0):** a rate limit or cooldown is measured against the recorded decisions, and a policy that sets one where no record can be read blocks the action. A policy is activated only through its approval (not at creation); on a workspace with two owners, the owner who requested an activation or retirement cannot approve it. An SLA policy can carry a credit per unit of breach; without it a credit needs an amount typed for the case.

### Executive Governance
**What it is:** The record of every governance event triggered by the board: health degradations, budget overruns, risk alerts, strategic pivots. Shows the board's response to each event and whether it was resolved.

**Board reviews that close by themselves (v4.120.0):** one review waits per matter; a newer one replaces the older. A review nobody decided closes when its cause is gone, when a newer review replaces it, or after 14 days, and is shown under **History** with the badge **CLOSED BY THE SYSTEM** and the reason ("what convened the Board is no longer true", "nobody decided it within two weeks", "a newer review of the same subject is open"). It leaves the waiting list at once on every open page and on the phone. A notice's link (`/governance?event=<id>`) opens that review; a closed one says "The Board review this link opens is closed. Its record is under History." The reason the Board met is shown in your language.

**Calibration (v4.99.0):** a Board role shows a rating only after five resolved predictions; with fewer it reads "Insufficient data (n of 5)" with no rating, percentage or score. A result within 15% of the expectation is a hit and beyond 30% a miss.

**When to use it:** When reviewing how the board has been performing its oversight role.

---

## Group 5: Research & Signals

Everything that scans the outside world (and your own product/security posture) for signal worth acting on.

### Research Center
**What it is:** The AI research workspace. Submit research questions and the Research Agent will use Perplexity and other sources to produce sourced answers. All research output is saved and searchable.

**When to use it:** When you need market intelligence, competitor research, or factual background before making a decision.

### Opportunity Radar
*(Formerly "Value Hunter" -- same screen, renamed v4.46.0 to describe what it actually does.)*

**What it is:** An automated opportunity scanner. Runs 12 scanners over your own data (revenue pipeline, customer expansion, cost reduction, finance savings, objective health, capital efficiency, mission recovery, digital experience, SEO gap, pricing signal, content gap, product feature gap) and surfaces actionable opportunities ranked by estimated value.

**When to use it:** Weekly. Opportunity Radar finds things you would not think to look for.

**Product opportunities (v4.104.0):** a product opportunity shows **Managed on the Product page** instead of approve, reject and convert; decide it there.

### Digital Experience
**What it is:** The CXO (Chief Experience Officer) dashboard. Monitors the health of your digital assets -- websites, apps, APIs -- and generates improvement recommendations. Triggers board alerts when health scores drop below thresholds. A digital asset can now be linked to a venture (v4.6.0) -- when it is, a "Linked to venture" badge appears on its card.

**When to use it:** When managing a product or digital service. Check it after releases.

### Product Assurance
**What it is:** The QA Division dashboard. Tracks defects found by Playwright UI tests, code coverage, and release certification status. A release cannot be certified if critical defects are open.

**Owner-only runs (v4.100.0):** HTTP Scan, Browser Scan, Auto-Discover and Certify are owner-only (disabled with a reason for others). A certification records the scanners that ran, the last test run and the code it was issued for; platform defects and customer-project defects are separate.

**Readiness tab (v4.101.0):** one project at a time. A status badge (Ready, Needs fresh evidence, Not ready), the facets of the change, nine quality dimensions with a verdict each (Not applicable means the dimension is not evaluated for this change), and the checks with their verdicts and reasons. **Check now** recomputes (owner or operator); an owner can **Waive** an open check with a written reason, valid for the current code only. **Pages every browser scan must cover** can be listed and saved by an owner or operator. Defects can be classified from the Defects tab. There is no score. A test run counts only when a known test runner started it and it parsed at least one test of the requested kind, on the current code; a project certified before v4.101.0 is certified once more before its next publish or acceptance. A platform release certification is Conditionally Certified when routes failed, the HTTP scan tested nothing or the browser scan did not run. In a review policy, **Required domains** (up to three) add one sign-off review per domain; such a review shows a domain badge.

**When to use it:** Before shipping a new version of anything. The release certificate and the Readiness tab are the gate.

### Security Assurance

**Secret scan (v4.91.0):** the scheduled secret scan checks a copy of the source files and finishes in a few minutes. Tests, installed packages, build output and similar folders are skipped; a project's own scan reads the project's files, including its tests and fixtures (v4.108.0). A scan that could not finish shows as **failed**, never clean. Findings include credentials found in vault notes; rotate them and remove them from the note.
**What it is:** Three tabs.
- **Assurance tab:** The Security Assurance Division manages security scanning (Bandit, pip-audit), OWASP passive testing, and governed remediation proposals. Critical CVEs block deployment.
- **Security Alerts tab:** Live security alerts, CVE findings, secret scan results, and remediation status.
  The nightly scan of the platform's own code lists medium and high findings only; coding-style notes about the platform are not recorded. Findings are grouped: **Vulnerabilities** first, then **Items to review**, then **Coding-style notes** as one line per kind (for example "Errors ignored on purpose: 253 of this kind"), each with a one-sentence explanation in English or Hebrew. Select a kind line to open its findings. The owner can **Mark this kind as not a problem**, or set selected findings or one finding aside, with a written reason of 3 to 500 characters that is shown once more before anything is saved. Findings set aside stay visible under Status > **Not a problem** with their reasons and are not counted as open; a reason written by a rule reads "Set aside automatically". Operators and observers see everything but the buttons that change findings are not shown. The filters (severity, status, kind, search), counts, **Select all shown**, acknowledge, verify and **Show more** are unchanged.
- **Portfolio tab (v4.40.0):** One card per Protected Asset -- your own products plus ErezAgent itself -- each showing its Security Passport status. Click through for full detail and a trend history.

**When to use it:** Before any deployment. Never ship with open critical CVEs.

**Real gates on generated customer code (v4.20.0):** Every real project build now automatically
runs the same real security scan against that project's own generated code -- see Formal
Acceptance and Publish in the Projects page for where this now blocks (an open check passes only
when the owner waives it with a written reason) rather than just informing.

### Intelligence Graph
**What it is:** A causal pattern graph built from your organization's historical decisions and outcomes. Surfaces hidden relationships between actions and results -- what causes revenue to grow, what triggers agent errors, what predicts deal success.

**When to use it:** Monthly strategic review. Ask "why" questions: why is churn increasing, why are agent costs rising.

### Contract Intelligence
**What it is:** Contract parsing and risk analysis. Upload contracts and the AI extracts key terms, flags risks, and suggests questions to ask before signing.

**When to use it:** Before signing any vendor, customer, or employment agreement.

**Add Contract and AI Review (v4.33.0):** **+ Add Contract** creates a new contract record
directly on this page, for one business or for the whole workspace; the business filter narrows
the list. A failed analysis leaves the contract unchanged and reports the failure. On any contract, **AI Review** lets
you pick which review to run -- vendor/reseller agreement, contractor IP-assignment clause, OSS
license compliance, or trademark/business-name clearance -- and shows the result inline. A
risk score outside 0 to 100 is left empty, and text beyond 60,000 characters is analyzed up to that
limit with the summary stating how much was read (v4.100.1). Every legal answer ends with the
statement that it is an AI-prepared draft for qualified counsel, not legal advice.

**Jurisdiction, facts, counsel flags and law sources (v4.102.0):** a contract shows its stated jurisdiction and version, **Facts** and **Missing facts** (not assessed, confirmed none, or listed), **Counsel flags** (suggested, confirmed or dismissed by you), **Obligations** (owner, due date, status) and **AI suggestions**, each item labeled with who stands behind it. **Analyze** proposes and never overwrites what a person entered. A **Law sources** panel adds, edits and deactivates the texts you supply (none are bundled), and a contract links the ones its review relies on. **AI Review** masks identifiers. Operators and owners edit; observers read.

---

## Group 6: Knowledge & Learning

Everything your organization has learned, remembers, and can teach its agents to do.

### Memory & Vault (Memory Center)
**What it is:** The semantic memory system. All information the agents have learned, extracted from interactions, documents, and imported notes is indexed here as searchable vectors. You can query the memory vault directly. **Document Ingestion > Notes folder (.zip)** imports a zipped folder of Markdown notes (for example a zipped Obsidian vault) into your vault as searchable memories, and **Download notes** exports them again as a zip. The **Vault Notes** list and the **Vault Browser** tab show the notes and files in your vault, including the readable notes the system writes for approved board decisions and completed missions.

**Privacy labels and the Privacy review tab (v4.107.0):** each memory carries a badge: **Private to you**, **Private, no owner yet**, **Whole workspace** or **Venture: X**. Owners see a fifth tab, **Privacy review**, beside Memory List, Knowledge Graph, Business DNA and Vault Browser. It has two lists. **Saved for everyone before this update**: each item has **Keep shared** and **Make private to me**. **Private, with no owner**: each item has **Give to** (choose an account, then **Assign**) and **Make business memory**. A third block, **Already decided by another owner**, shows "Made private by ..." without the text. Nothing changes until you choose, each choice applies to one item, and an empty tab reads "Nothing to review." The tab follows your own language.

**When to use it:** When you want to find what the system "knows" about a topic. Also useful for auditing what the agents are drawing on when making decisions.

**Summarize and Translate (v4.33.0):** open any note in the preview panel and click
**Summarize** for a real AI summary, or choose a target language and click **Translate** for a
real translation -- both run directly from the preview panel.

### Knowledge Center
**What it is:** The knowledge workspace: generate runbooks, onboarding material and written content, and run the organizational reasoning checks (gap detection, contradiction analysis, duplicate-memory detection) across everything the system knows.

**When to use it:** When you want written knowledge produced from what the system already holds, or want to check what it knows for gaps and contradictions. Browse your notes on the Memory page.

**Generate tab -- Write Content, and Save to vault (v4.33.0):** alongside the existing runbook
and onboarding-material generators, the Generate tab now has a **Write Content** option for
general written content. Anything generated here can be saved straight into your vault
with one click via **Save to vault**, instead of copying it out manually.

### Skills Registry
**What it is:** The catalog of 360+ named skills available to agents (including Israel-market skills, which run only where the company's or a venture's market is Israel; every skill reaches the agents of its department by itself) -- each with an input/output contract, permission requirements, and usage log. Skills are the building blocks of agent capability. As of v3.99.0, an agent can call a skill on its own mid-response (approval-gated for high-risk skills), not just via an explicit invoke call. As of v4.2.0, the catalog itself is no longer purely static -- a new skill (or an improved version of an existing one) can be proposed by the system via Skill Creator; review it on the Self-Improvement page, not here.

**When to use it:** When you want to understand exactly what an agent can do, or when debugging why an agent could not complete a task.

**Real action controls (v4.46.0):** Any skill's card now expands to real controls, not just
catalog stats: **Evaluate** runs the Skill Creator eval harness against its current version,
**Regression Check** replays its recent real invocations against the current definition to catch
a quality drop, and **Invoke** lets you run it directly against a chosen agent and JSON inputs --
all three are available directly in the UI. A **Propose New
Skill** button at the top of the page starts the governed create/eval/improve flow (pick a
category, describe the gap); the resulting proposal is reviewed on Self-Improvement, same as
today. When the nightly quality review flags a skill (an "Underperforming Skill" banner at the
top of the page), a **"Review in Self-Improve >"** button on that banner (v4.48.0) takes you
straight to its pending revision proposal instead of leaving you to find it yourself.

### Persona Management (v4.46.0)
**What it is:** The central, self-service home for every AI identity in your organization --
ErezAgent's own persona, every internal agent's, and any customer-facing External
Representative persona -- name, avatar, tone, voice, language, and communication style. Personas
are grouped by scope (System, Internal Agents, External Representatives); each card expands
in-place into an edit form covering every real editable field, plus a real avatar upload. A
**"Configure My Whole Team"** button proposes an identity for every agent that doesn't have one
yet, all at once -- or, since v4.48.0, pick a single agent from the dropdown next to it and click
**"Add This One"** to draft just that one agent's identity instead. Either path only ever
produces a draft; nothing is decided for you until you approve it below.

Every change here is a real, governed proposal -- nothing applies directly. Submitting shows a
**Pending Approval** state right on the card with inline Approve/Reject buttons (calling the same
approval endpoints as the Approvals page), so a self-service edit never has to leave this page to
be approved. Once approved, the change is live everywhere a Persona is shown -- Agent Network,
Command Center's 3D/2D Brain, Chat, and the entity inspector -- without a page refresh. A Persona
is identity and presentation only; it never grants an agent any new capability, connector access,
or risk tier -- those still live in Agent Policies (Group 4).

**When to use it:** Whenever you want to give ErezAgent or an agent a real name and voice instead
of a generic label, or configure how a customer-facing AI representative presents itself. Also
the fastest way to see which agents still have no configured identity yet.

### Self-Improvement
**What it is:** The self-improvement loop dashboard. Shows all improvement proposals generated by the AI (prompt upgrades, model swaps, workflow changes), their approval status, and outcome after implementation. As of v4.2.0, this list also includes Skill Creator proposals (a new or improved skill) alongside prompt/model/budget proposals -- same badge-and-card layout, same Approve/Reject flow. As of v4.10.0, also includes Customer Solution Delivery's dynamic delivery-org proposals: a project-scoped agent identity, or a new connector module -- both refused automatically before they ever reach this page if they'd request a capability outside what's already approved elsewhere in the app.

**When to use it:** Review and approve AI self-improvement proposals, including any new or revised skill the system has drafted. Nothing changes without your explicit approval here.

**Model changes (v4.111.0).** An approved model, routing or quality change is compared with how the work was performing before it: **validated** when verified results are better, a recommended rollback when they are worse. **Show evidence** opens the comparison, the spending cap and the baseline. The owner has **Propose a rollback** on an applied change and **Compare a new model**, where example tasks with automatic checks and a typed spending cap are sent for approval; **Review and approve** asks for the cap to be typed again, and this is decided in the web app only.

---

## Group 7: Decisions & History

The institutional memory of the organization -- what happened, why, and what was learned.

### Chronicle
**What it is:** Two tabs.
- **Chronicle tab:** Filterable event log -- every system event (agent runs, approvals, errors, governance triggers) with type and timestamp filters.
- **Timeline tab:** The same events rendered as a visual chronological timeline -- useful for understanding what happened and in what order during an incident.

**When to use it:** During incident investigation (timeline view) or routine activity review (chronicle list view).

**Replay mode (v3.91.0+):** Open any chronicle entry (a mission or venture launch) and click **Replay** to step through its recorded events one at a time with Prev/Next -- or let it autoplay -- instead of scrolling the full list at once. Useful for walking back through exactly how a launch or mission unfolded, step by step.

### Decision Intelligence
**What it is:** The agent trust and decision accuracy system. Shows each agent's trust score, decision history, accuracy rates, and where decisions diverged from outcomes.

**Verified counts (v4.99.0):** each agent shows "N verified of M decisions", and an agent whose decisions are all unverified stays in the list as unrated.

**When to use it:** When an agent seems to be making bad decisions. Low trust scores trigger a second-agent check before recommendations reach you; it is an automated check by a model from a different provider, named "automated check by <model>", never an expert review. An agent needs five verified decisions to be rated, and decisions older than 180 days stop counting.

### Outcome Engine
**What it is:** The outcome tracking layer -- did we actually achieve what we said we would? Maps objective targets to measured results and calculates the gap.

**When to use it:** End-of-quarter review. Hold the organization accountable to its stated goals.

### Decision Outcomes
**What it is:** Causal attribution chains -- which agent actions, decisions, and activities contributed to which outcomes (revenue, cost savings, churn events). Full audit trail of cause and effect.

**When to use it:** When you want to understand which agent activities are actually moving the needle, or when you need to justify a decision to yourself retrospectively.

### Strategic Lessons
**What it is:** The institutional memory for lessons learned. Every significant decision outcome -- good or bad -- generates a lesson that gets stored here and referenced in future board deliberations.

**When to use it:** Before making a similar decision to one you have made before. The system will surface relevant past lessons automatically.

**Objective linking (v4.26.0+):** A lesson generated automatically from one of your objectives'
own assumptions now shows which objective it traces back to, and how many times it has been
surfaced into a later decision.

**Mark Reviewed (v4.48.0):** Expand a lesson card and click **"Mark Reviewed"** to archive it once
you've acted on it or decided it needs no further action -- it drops off this list immediately
(list_strategic_lessons only ever shows active lessons). Archiving is the real action behind a
lesson's warning styling; nothing else on the card is dismissible.

**Social themes (v4.27.0+):** A question or complaint that comes up repeatedly across your
social comments/mentions becomes a written lesson here too, the same way a recurring objective
outcome does.

### Department Evolution
**What it is:** Four tabs.
- **Department Overview tab:** Department-level performance tracking. Shows which departments are hitting their KPIs and which are missing consecutively -- record a metric reading for a department, and consecutive misses trigger automatic capability gap analysis.
- **Active Gaps tab:** The detected capability gaps with their real status and where each stands in board review. The owner can **Approve** (a dialog asks which capability closes the gap), **Dismiss** (a reason is required) or **Mark Resolved** (a note is required); other roles see the buttons disabled with "Owner role required". A refused change shows an alert above the list and the list stays. The gap row has the same "Ways to close this gap" list as Capability Engine.
- **ROI Tracker tab:** The checks that run automatically for capabilities active 90 days or more. Agent utilization and cost per department are on Workforce AI (Group 13).

- **Practice tab (v4.100.0):** the practice in force for a department (Engineering, Marketing, Finance, Legal, Sales, Customer Success, Product or Operations): the built-in library with its public sources and how each may be used, or your approved pack. **Ask for a draft** requests an AI-generated pack (needs AI analysis of your business information; checked by a second model where another provider is set up; at most five a day), and **Write a draft yourself** lets an owner or operator choose from the library what to lean on, use lightly or leave out. A draft changes nothing until the owner approves it on Self-Improvement; the tab has no activation button. **Proposals** lists suggestions to prefer or deprioritize a practice, and **Results** shows first-pass acceptance with the number of verified results ("Not enough data" below five). The same **Practice and reviews** card appears on Engineering, Growth, Finance, FinOps, Contract Intelligence, Sales, Customer Success, Product and the Operational Dashboard.

**Targets (v4.100.0):** a metric with no target shows "Target: not set"; the owner enters one with **Set target**, and a target of 0 stays 0. A new installation has no targets.

**Readings and misses (v4.104.0):** readings are entered by people. A miss counts only against readings at least 24 hours apart. A workspace with no protocols starts with the nine department templates and empty targets, a protocol change is recorded in the audit log, and a recommendation begins with **Cause not established**.

**When to use it:** Monthly department review. Identify which departments need new capabilities or agent reinforcements.

---

## Group 8: Cost & Finance

Everything about what your AI organization costs and how well that spend is performing -- collected in one place instead of scattered across three other groups.

### Token & ROI
**What it is:** Token usage analytics tied to business outcomes -- shows which AI activities are generating the highest ROI per token spent. As of v4.3.1, the by-agent/by-model/by-mission breakdowns and the 14-day usage chart are sourced from a real endpoint (`GET /api/analytics/token-usage`) rather than sitting permanently empty, and the "Today" tiles genuinely reflect today rather than month-to-date. Skill invocations and Executive Office chat now also correctly tag their own agent on every real LLM call (previously most calls had no agent attributed), so the By Agent chart actually populates.

**Voice and budget (v4.105.x):** speech calls have no token count, so a **Voice This Month** card shows spoken replies, characters, transcriptions and cost, the by-agent chart has a Tokens and a Cost view with a Voice bar, and each speech model shows its calls and cost. The monthly budget is the limit set under Settings > Budget.

**When to use it:** When optimizing AI spend. Find the activities where cost-per-outcome is too high.

### Finance Department
**What it is:** The Finance Division dashboard -- P&L, budget vs. actuals, cash flow projections, invoices, and CFO recommendations. Links to venture wallets and department budgets. A **Procurement** tab (v4.22.0) covers vendor subscriptions and monthly spend reconciliation; since v4.102.0 an owner or operator adds a subscription with **Add subscription** or changes one with **Edit** on its row (the price is typed for the billing period and stored as its monthly equivalent).

**Invoices and payments (v4.89.0):** The **Invoices** tab filters by All, Draft, Sent, Paid and Overdue. Each invoice number carries its series tag, and numbers are issued in order. **Send** (draft invoices) and **Record payment** (sent or overdue invoices) are owner only. Recording a payment asks for the amount (prefilled with the balance due), a reference, the date received, the method and an optional evidence note. A **Payments** button under each invoice lists what was recorded, with its source (processor-confirmed, owner-attested or imported); the owner can **Reverse** a wrong payment with a reason, and it stays on file as evidence. Invoices here are invoice drafts, not tax invoices. **Budgets, tax and categories (v4.102.0):** the **Budgets** tab computes each actual from the recorded ledger (a budget with no recorded spend reads "no recorded spend", never 0%) and lists spend no budget covers; the **P&L** tab has a tax rate control (owner) and shows income before tax until a rate is set; **Transactions** shows the AI's suggested category next to a row, and the owner accepts it. Figures that cannot be computed show as unknown.

**When to use it:** Monthly close. Review CFO analysis, approve budget adjustments, and check the Procurement tab for renewals due and reconciliation variance.

**Cost review and Accounting & CPA Readiness tabs (v4.110.0).** **Cost review** shows a business's recurring expenses and findings with the same three savings figures kept apart (expected, recorded by you, confirmed by a later bill). **Accounting & CPA Readiness** shows a business's reporting periods: choose or create a period, then **Readiness** (each check in one of five states with its counts, and one headline word, never a score; a line states that the checks do not say the books meet any rule), **Requirements** (shown as your statements), **Exceptions** (a decision dialog; accepted and waived need a written reason), **Matches** (the system proposes, you confirm or reject), **Supplier bills**, and **Packages** (issue a numbered version, **Acknowledge identifiers** with a wording that applies to that version only and cannot be taken back, **Download the ZIP** with a notice when documents were left out, **Ask the accountant to review**). Owner-only buttons are disabled for other roles; an observer can read only.


### FinOps
**What it is:** Cloud cost management -- spend by provider, waste detection from `idle_days`-tagged cost records, and cost forecasting. Budget alerts compare the month's recorded costs for the budget's provider (an "all" budget counts every provider) with its limit, and the CFO report shows each provider's change from the prior month (v4.100.1). **Import costs (v4.102.0):** the **Import costs** button reads a CSV or JSON file of recorded costs; the same rows imported again add nothing and each rejected line is listed with its reason. Waste and savings are labeled estimates.

**When to use it:** Monthly cloud bill review. The CFO report and the waste list are built only from the cost records you or a connector have recorded.

### AI Model Routing & Cost
*(Formerly "Intelligence Economy" -- same screen, renamed v4.46.0 to describe what it actually shows.)*

**What it is:** The intelligence spend model. Shows how AI capabilities are being consumed across departments, procurement decisions, budget allocation for intelligence, and ROI per capability. This is where you manage your AI "economy."

**When to use it:** Monthly FinOps review of AI spend. Decide which capabilities to expand and which to retire based on ROI.

**Routing tab (v4.111.0).** Lists the recent model choices; select **Why this model?** on one to see the kind of work, who set the model, what else was weighed, the privacy rule that applied and the calls with their cost. Below it are the verified results by kind of work and model, the three savings tiers (**Estimated**, **Projected**, **Verified**) with the cost per verified task, and, for the installation's administrator, **Request a change**, which sends a routing change for approval in Self-Improvement. Reuse of an earlier result is shown as a rate, not as money saved.

**Standard model per kind of work (v4.115.0).** The Routing tab also has a **Standard model per kind of work** panel: each kind of work (conversations, classification and summaries, mission planning, goal breakdown, the Executive Board and others) with its tier and model, and a line saying whether the standards are in use in this workspace: **In use in this workspace.**, **Not in use yet** (a proposal waits in Self-Improvement), or **Not in use** (declined or not proposed). A model chosen for an agent always stays as it is. On an upgraded installation, approving the proposal **Use a standard model for each kind of work** in Self-Improvement puts the standards in use; the installation's administrator approves **Run planning and the Board on the premium model** separately (offered once more after the upgrade to v4.116.1, because it now includes the Board's own discussion). **Propose a rollback** undoes either in one step. Since v4.116.1 the tab can be opened directly (the **Routing** button under the assistant's model explanation leads here), and a recent choice names the kind of work it was made for; a model is shown as the owner's choice only when an owner chose it.

**Newer models in the catalog (v4.116.0).** When a tier of a provider still uses an older model than the catalog's current one, the same panel lists **Newer models in the catalog**: for each tier the model **In use** and the **Newest** one. A tier changes only after the proposal **Use the current models of each tier** (shown in Self-Improvement as **Current Model per Tier**) is approved by the installation's administrator; each new model is tried once on your own provider account first.

### AI Spend Intelligence
*(Formerly "Value Intelligence" -- same screen, renamed v4.46.0 for clarity next to the other Cost & Finance screens.)*

**What it is:** The AI savings dashboard. Shows how much money the AI organization is saving you through automation, reduced manual work, and better decisions. Tracks 4 value types: automation savings, decision quality, time reclaimed, cost avoidance.

**When to use it:** When you need to justify the operating cost of ErezAgent.

---

## Group 9: Revenue & CRM

Everything related to customers, revenue, and commercial operations.

### Sales Department
**What it is:** The Sales Division command center. Manages pipeline, prospect research, outreach campaigns, and deal tracking. The CMO and Sales Agent operate here.

**When to use it:** Daily if you are actively selling. Review pipeline, approve outreach, track deal progress.

**Deal readiness and thresholds (v4.103.0):** a **Deal readiness** panel lists the practices that apply to the open deal you choose (lead qualification, SPIN discovery, and MEDDPICC for a complex deal), why, the inputs used and missing, and each element as evidenced, present but not evidence, or missing; the deal you choose is the deal on screen for chat and voice. **Record evidence** (owner or operator) takes an element, a statement, one of seven labels and, for the first three labels, the source it came from; a statement counts only when its source is found and the quoted words are in it, otherwise it is kept as an assumption. **Withdraw** needs a reason. **Account practice thresholds** (owner only) holds the complex-deal amount, sales-cycle days, strategic ARR and stalled-onboarding days; a value that is not set is listed as missing. Readiness blocks nothing. **Delete** on a lead is owner only.

### Customer Success
**What it is:** Customer health monitoring, renewal tracking, and QBR (Quarterly Business Review) scheduling. The CS Agent flags customers at risk of churn.

**Venture-aware (v4.72.0):** When a venture is selected in the Venture Switcher, this page and its summary show only that venture's customers and support cases. With no venture selected, you see everything, as before.

**When to use it:** Weekly. Never let a customer's health score drop to red without a check-in.

**Readiness and lifecycle (v4.103.0):** each customer shows a readiness card for the customer-success practice that applies (onboarding and time to value, adoption recovery, churn recovery, renewal readiness, expansion) with the same **Record evidence** form, and an **active** or **churned** chip. Operational onboarding and demonstrated value are two separate states. The **Lifecycle** panel on CRM Workspace and Customer Intelligence lists renewals, expansions, lapses, churn and reactivations and the history of each health and churn-risk change; **Mark churned** (reason required) and **Reactivate** are for owners and operators.

### Appointments (v4.41.0, venture-aware since v4.42.0, Appointment Intelligence since v4.43.0)
**What it is:** Admin home for the Appointment & Engagement Engine -- create and edit appointment types (including the intake questionnaire and required documents), schedule an appointment (**New Appointment** on the Upcoming tab: a type, a start time, an optional title and attendee email and, for an owner or operator, a customer; the time is checked against availability and existing appointments), set availability windows (a new window starts in your own timezone), and manage bookable resources (rooms/equipment/demo environments). A venture picker in the top bar (v4.42.0) filters every tab and scopes new types/resources/windows to one venture instead of always being tenant-wide; a venture-scoped, externally-bookable type shows its real public Booking Page link right on its card. Since v4.43.0, opening an appointment also shows AI-proposed business-context links (confirm-only), a verified meeting objective, richer post-meeting outcome fields, and a "Suggest Next Meeting" action; the Upcoming tab shows a real meeting-conversion summary.

**Calendar state (v4.106.0):** a booking, cancellation or move made while the installation was on a recovery hold is saved but not written to the calendar; the appointment card and its detail say *Calendar: waiting*, *Calendar: needs your decision* (the data may come from a restore, a rollback or another live copy, or the calendar kept refusing it, so the owner decides under Backup Center, Recovery), *Calendar: not updated* (the calendar refused it, with the reason; it is tried again), *Calendar: updated*, *Calendar: left as it is* or *Calendar: nothing to write*. Nothing is shown for an appointment that never skipped a write, and the customer's booking page never mentions the hold.

**Availability tab (v4.121.0):** the window form has a day picker for several days of the week at once, with a start and an end time; each window has **Edit** and **Delete**, and a window that overlaps another one on the same day is refused with a message. When a venture's calendar cannot be checked, its booking page says that online booking is paused and the Readiness Check shows a booking calendar line.

**Google Calendar e-mails (v4.107.0):** each card on the Types tab has a choice of who Google e-mails when a booking of that type is created or moved: **E-mail all attendees** (default), **E-mail outside attendees only** or **Send no e-mails**.

**Join, transcripts and reminders (v4.115.0):** an appointment with a Google Meet link shows **Join** (only real Google Meet links open). Its **Transcript** panel shows where the meeting's transcript stands (waiting, stored with each speaker's lines and **Kept until** a date, none recorded, not available on this Google plan, connect Google again, or not part of your plan), with **Ask Google now**; for owners, **Keep this venture's meeting transcripts for (days)** and **Save** (365 by default). Each card on the Types tab has **Send customers a reminder e-mail the day before**.

**When to use it:** Once, to set up your appointment types and availability; then whenever you add a new meeting type or a client needs a new bookable resource.

### Revenue Center
**What it is:** Your deals, pipeline and billing in one place. The header shows only figures that exist, with no sample data: **Pipeline** and **Weighted** value of your deals, **Won deals**, **Cash collected this month** (recorded payments, split by where each came from), and **Contracted recurring (MRR)**, which counts active subscriptions only and is labeled as contracts, not cash. A tile shows "-" with a short reason when there is nothing to count. When a company priority with a revenue target is set, a goal bar shows progress measured on closed-won deals, contracted MRR or contracted ARR, as the target states; with no target set, a link to Company Foundation replaces the bar. A **Needs Action / At Risk** panel lists stalled deals, at-risk customers and renewals due. Four tabs: **Deals** (pipeline list, with New Deal), **Pipeline** (Kanban by stage), **Campaign Attribution** (campaign -> deals -> revenue rollup, with a venture filter when multiple ventures exist), and **Billing**.

**Billing (v4.89.0):** The Billing tab is visible to owners and operators, and only owners change things. A link at the top opens Billing Setup (Platform Management). Five sections:
- **Overview** -- for a chosen month: open drafts, finalized and unpaid, overdue, and paid counts; outstanding balance per currency; cash collected with its source split; contracted recurring (MRR); and a **Needs attention** list that opens the item.
- **Usage** -- usage by dimension (AI tokens, AI cost, actions, agent runs and more) for a month, venture and customer reference, with capacity high-water marks and the ledger underneath. Owners can **Refresh from activity**, **Add adjustment** (a new entry with a required reason; existing entries are never edited) and **Export usage report for my vendor** (one ended month, aggregate figures only, no customer names).
- **Statements & invoices** -- a switch between **Invoices** and **Statements**. **Generate statement** computes a usage statement from the usage ledger; prices come only from unit prices you set, and lines without a price are flagged. **Create invoice draft** builds a draft from a statement or manual lines; **Finalize** assigns the final number. Void and credit note need owner approval. Each document downloads as PDF or DOCX, and **Send by e-mail** needs owner approval. **Document settings** sets the document defaults. All documents are labeled "Usage statement / invoice draft - not a tax invoice".
- **Payments** -- every recorded payment with its source, filters, **Record payment** against an invoice (amount, method, date received, reference, evidence note; partial payments are fine), **Reverse** with a reason, and **Import bank payments (CSV)** with a preview before confirming; running the same file again records nothing new.
- **Integrations** -- how an outside accounting or billing system connects: signed **Webhooks** (add, edit, test; a private-network address needs owner approval), **API tokens** (created once, shown once, rotate or revoke), and **Exports** of statements, invoices, payments or the usage ledger as CSV or JSON.

**When to use it:** Monthly financial review. Cross-reference with Finance Dept for full P&L picture. Use Attribution to see which acquisition channel/campaign is actually producing closed-won revenue.

### Ventures
**What it is:** Your venture portfolio. Each venture is a product or business you are building. Shows financial status, connected agents, active missions, and strategic objectives. Each venture card's P&L block (Revenue/Expenses/MRR/ROI) now sits alongside a separate real "AI cost to build/operate" figure (v4.6.0) -- kept deliberately apart from P&L so your existing revenue/ROI numbers never silently change. Each card also has a **Customer pages** button (called Support until v4.95.3; see below) opening that venture's customer pages panel -- the public portal link, branding (logo/color/name), a custom support domain, and a copy-paste embeddable widget snippet for external sites. That same panel has a **Self-Service Domains** section (v4.42.0) -- claim a real custom domain for the venture's Booking or Support page and it goes live once you add an A record and one TXT ownership record (the card shows the exact record with copy buttons, a status for each half, **Verify now** and **Regenerate token**; since v4.91.0). Once the record is verified (Verify now, or the automatic check about every 30 minutes) the certificate is issued on the first visit to the domain. The first organization to prove a name owns it; a claim that loses a name to another organization is closed. A domain that was active before then is labeled "Verified before ownership proof existed" and offers **Prove ownership**. Since v4.44.0, if you've configured an External Representative Persona for the venture (via natural-language request, e.g. "create a support representative for Venture X"), the public Support and Booking Portals show that Persona's real name and avatar instead of the generic "Support" label -- falling back to the existing generic identity when none is configured.

**Your own web address (v4.121.0):** the venture section has three plain steps and a table of Type, Name and Value with a copy button on every name and value: the CNAME (the short name pointing to the installation's public name) and the TXT record that proves ownership, with the full name shown small under each short name. Notes say to type only the short name, that at Cloudflare the proxy status must be "DNS only" (grey cloud), and that some providers refuse a CNAME on the domain's main name. Three checks show **Name points here**, **Ownership proven** and **Secure certificate**, each Yes, Not yet or No with the reason. **Verify now** stays available after ownership is proven.

**Act on a recommendation directly (v4.46.0):** The Recommendations tab's Scale/Pause/Shutdown
cards now have a real **Apply** button next to each recommendation -- calling the same
pause/resume/shutdown/scale endpoints Ventures already exposes. Shutdown asks for confirmation first.

**Customer pages (v4.95.3):** The **Customer pages** button on a venture card (it was called Support) opens one panel for everything the venture's customers touch. *Where customers find you* lists the support page, booking page, document collection page and customer records, each with its readable address (for example `/support/aquasync`), Copy and Open buttons (the document collection page has no address to share: customers get their own secure link when you request documents from them) and a plain statement of what is missing: a booking page is live once the venture has a meeting type customers can book and opening hours, and **Set up meeting types and times** opens the Appointments page for this venture. **Open Business Records** and **Open the CRM** do the same for records and customers. *Name, logo and color* (owner) sets the name customers see, the optional **privacy policy** and **terms of use** addresses (https only; they appear in the footer of every customer page, and nothing is shown while they are empty), uploads a logo (a PNG, JPEG or WebP up to 1 MB; it is resized) or takes an image address, picks the color and sets the support e-mail address; an empty field clears it. *Your own web address* explains in three steps how to use a name such as `support.yourcompany.com` (suggestions are filled in from your website's address; the website's own address is not used for a page), and *Put support on your own website* gives the one-line widget. The customer pages share one design: a header band in your color with your logo and name, the form or the case on a card below it, readable on a phone and in dark mode. You can also ask the Executive Office, by typing or by voice: "What is my booking link?" or "Where do I set up appointments for this venture?"

**Customer pages, additions in v4.107.0:** the panel also has the checkbox **Send AI support replies (e-mail and portal) without my approval** (owner). Off: every reply the AI writes to the support mailbox or on the customer portal waits on the Approvals page. On: replies go out by themselves, except one that mentions an amount, a refund, a legal promise or an outside link, which is still held. The customer pages themselves were redesigned: they scroll on every screen size, open in the venture's language with an English / Hebrew / Arabic selector in the header, show a reference (for example ER-7K4M2Q) after a support request is sent, and guide a booking in three steps with only real free times.

**What to do next, and spending limits (v4.95.3):** Under its name and status, a draft, active or paused venture shows a **What to do next** panel with a progress bar (for example "2 of 6 done"). It lists the steps a venture needs: start it, describe what it is (**Open Foundation**), say where it lives (**Edit venture** for the address), connect how it gets paid (**Open Connector Center**), set a monthly spending limit (**Set limits**) and give it a goal (**State a goal**). The first open step is shown with a sentence on why it matters and one button that goes there; **Show all steps** lists them all, and inviting your team is an optional extra. A step turns done by itself once the thing exists, and a button that changes something is for the owner only. The card's **Limits** button and the Wallets tab's **Edit limits** (owner) set the monthly and daily limit, the reserve, advertising spend, automatic shut-down and shared infrastructure; an empty limit means no limit. The **Payment provider** field in **Edit** is only a label on the card; the payment account is added in the Connector Center. The card's rows wrap on a narrow screen, and every drop-down list follows the dark theme. From v4.95.4 you can also ask the Executive Office, by chat or voice, "what is left to set up for my venture?" and it answers with the progress, the next step and a button to the page where it is done.

**Status and starting a venture (v4.95.1):** Each venture card names its status next to the name (Draft, Active, Paused, Shut down). A new venture is a **draft** (created, not started): the owner starts it with **Activate**. A paused venture has **Resume** (owner or operator). A button that does not apply to the venture's status is not shown, and a change the server refuses is reported on screen. **Pause** (owner or operator) stops an active venture, **Resume** restarts a paused one, and **Shut down** (owner, after a confirmation) stops it; it no longer counts toward your plan's venture limit and can be reopened. **Edit** (owner, v4.95.2) changes the name, slug, business language, description, domain, public URL, providers and market; the status moves only through the buttons. A domain is a bare host name such as example.com; saving it sets up no DNS or hosting, and it is the same address the Support settings use for the customer portal. The name cannot change once the venture has deployments (their folder and container names come from it), and a new slug for the venture the website uses keeps new website leads tagged to it. A draft or shut-down venture can be **archived** (hidden from the list; tick **Show archived** to see it), a shut-down or archived one **reopened** as a draft (it takes a plan slot again), and a draft, shut-down or archived one that owns no data **deleted**; a venture with data is refused and lists what it holds. A shut-down or archived venture does not count toward the plan's venture limit, takes no new support cases or bookings, and its venture staff cannot sign in to it until it is reopened.

**Foundation (v4.64.0):** Each venture card now also has a **Foundation** button, opening that
venture's own identity -- its own mission, target market, and business model -- as a draft-
review-activate modal (mirroring Company Foundation's own Edit/Activate/Pivot pattern, scoped to
just this venture). Often pre-filled as a draft automatically when the venture was created from
an Executive Board-approved recommendation.

**Staff (v4.84.0):** Each venture card also has a **Staff** button -- invite operational employees scoped to just this one venture. They set their own password from an emailed invite link and sign in through the normal login page from then on; a staff account can read and write that one venture's business records, documents, support cases, appointments, and tasks, with no access to any other venture. The same panel lists every invited/active staff member and lets you revoke access, which takes effect on their very next request.

**Staff roles (v4.88.0):** the Staff dialog has two tabs, **Team** and **Roles**. *Roles* lists the venture's named roles and has **New role** / Edit / Archive. The role editor has a role key (fixed once created), name, description and responsibilities, a *Record type access* matrix per type (view, create, edit, which stages they may move records to, all records or only assigned to them), *Pages* and *Actions* checkboxes. Saving an edit creates a new version. On *Team*, each member row has a role dropdown (**No role (full staff access)** keeps the earlier behavior) and the invite form has a *Role definition* picker that you must set before sending: choose a role, or **No role (full staff access)** on purpose. Archiving a role asks first and reports how many members it affects; those members keep the assignment but have no access until you give them another role. Defining roles is owner-only.

**When to use it:** When managing multiple products or revenue streams simultaneously. Use the Customer pages button to set up or check what customers see for any one of them (support and booking pages, name and logo, your own web address), the Foundation button to give it its own identity separate from your other ventures, and the Staff button to bring on employees who only need to work this one business.

**Staff and customer access (v4.86.0, refined v4.87.0):** venture staff land on **My Work** and see a focused sidebar (My Work, Operational Dashboard, Business Records, Document Review, Service Desk, Appointments, Operational Workspaces) with a dedicated sign-out; any other address redirects back to My Work. Their customer and venture pickers list only their own venture(s). Owner-only appointment setup controls are hidden for staff, and staff can run AI outcome extraction on their own ventures' appointments (the result is a draft until confirmed). Revoking a staff member asks for confirmation first. Customers have a document portal page at the link shown in their business-record portal.

### Venture Commerce (v4.86.0)
**What it is:** A venture's own product/subscription/refund lifecycle for its own end customers (Domain B) -- structurally separate from your own Plan & Billing (Domain A). Always scoped to one venture, selected from the venture switcher. Five tabs:
- **Products** -- what the venture sells. Each product's **Billing** is either *Follow the venture billing method* or *Metering only* (always billed from usage statements, whatever the method).
- **Subscriptions** -- start a subscription for a customer (cancel immediately or at period end). The form shows the venture's billing method: with **Metering**, no checkout is created, the subscription is billed from usage statements and invoice drafts, and you record payments when they arrive; with **Stripe** or **PayPal**, the customer completes a checkout with the venture's own gateway credentials.
- **Refunds** -- a governed proposal, never an immediate charge reversal.
- **Usage** -- *Usage units* the venture's owner defines (label, unit, optional price per unit), and per-customer usage for a month with the ledger underneath. The venture's own system reports events against a unit.
- **Billing** -- the venture's billing method (Metering, Stripe or PayPal) and gateway credentials, the same screen as Billing Setup but with this venture's separate credentials. A method change needs owner approval.

**When to use it:** Whenever a venture sells directly to its own customers and you need to define what it sells, start a subscription checkout for a specific customer, or process a refund.

### Launch Infra
**What it is:** Infrastructure provisioning for new ventures -- set up hosting, domains, databases, and CI/CD for a new product launch. Railway and Fly.io (v4.58.0) are now selectable deployment providers alongside Vercel/Hetzner/Local, connected via their own **Connect** button on the Providers tab; the Deployments table shows region and estimated monthly cost.

**Add DNS record and Provision a server (v4.99.0, owner only):** a request that needs approval answers "approval required" and does nothing; the form then shows "Waiting for your approval" with a link to the approval and a **Continue** button that repeats the request once after you approve. A refusal (venture reserve, daily or monthly cap, workspace cap) is shown in words.

**When to use it:** When launching a new product that needs its own infrastructure.

### Customer Intelligence
**What it is:** CRM layer -- customer records, interaction history, enrichment data, and AI-generated insights about each customer. Selecting a customer opens Customer 360, whose Contract panel shows a **RENEWAL DUE** badge and a **Send Renewal** button (v3.86.0 -- Revenue OS Phase 2) for any customer within 90 days of `contract_end`. Clicking it has the CRO agent draft a renewal email with a live payment link and route it through Approvals, same governance as everything else. A **BRAND & CREATIVE** panel (v4.36.0) sits near the Expansion panel with a **Request Brand & Creative Work** button that opens chat with a pre-filled request to generate that customer's own brand identity and an initial creative set -- the same customer-owned brand identity a delivery project for that customer now automatically pulls into its design context. A **delete** control (v4.46.0) is now available from the Customer 360 header, with a confirm step.

**Venture-aware (v4.72.0):** With a venture selected in the Venture Switcher, the customer list and support-case history here now scope to that venture only, matching Customer Success above.

**When to use it:** Before any customer conversation. Review their history and the AI's assessment of their health and opportunities. Check contracts approaching renewal proactively rather than waiting for them to lapse.

### CRM Workspace (v4.78.0)
**What it is:** One unified customer view pulling together contacts, deals, projects, support cases, subscriptions, activity timeline, and next actions -- everything already tracked elsewhere in ErezAgent, in one place. Search across customers/contacts, venture-scoped. A duplicates view surfaces AI-proposed customer/contact matches for a human-approved merge; a CSV import flow stages rows with dedup proposals before anything writes to the database. When you merge a duplicate (v4.87.0), you pick it with a customer search box (scoped to the same venture) instead of pasting an ID. Since v4.116.1 the activity timeline is written as sentences in your language, marks a cancelled meeting as cancelled, and includes a confirmed meeting outcome and an e-mail that was sent.

**When to use it:** When you want the full picture on one customer without navigating between Revenue, Projects, and Support separately, or when cleaning up duplicate records / importing a customer list.

### Document Collection / Document Review (v4.78.0, View file v4.87.0)
**What it is:** A reusable checklist of documents to request from a customer, reachable from their CRM Workspace or Customer Intelligence page. Each requirement moves through a real status (missing -> requested -> received -> needs review -> accepted/rejected/waived) with a full audit trail -- a received file is never auto-accepted. Send a request or reminder by email or WhatsApp (governed -- requires your approval, respects quiet hours/opt-out, never double-sends a reminder). A customer can reply with the file, or upload it themselves through their own portal. AI proposes which requirement a file satisfies with a visible confidence score; anything uncertain lands in the Review Queue for a human decision. The sidebar page is **Document Review** (the "Document Review Queue"): each item has a **View file** button that opens the submitted file (v4.87.0). Access is limited to your own tenant and venture, the file downloads as an attachment, and every download is recorded in the audit log.

**Requests and contacts:** a checklist is named by its template and contact. It has **Send request** and **Send reminder** (email or WhatsApp), a list of requests with their state (waiting for your approval, approved and not sent with **Send now**, sent, not delivered with the reason), each requirement's files with **View file**, an optional reason when you **Reject** or **Waive** (shown to the customer), and **How this contact wants to be messaged** (stop a channel, set quiet hours). The checklists sit right under the customer header in the CRM Workspace. A customer named by an email address is shown under its contact's name (display only; the stored name is unchanged). **New checklist** asks which contact to address. The Review Queue shows why a file is there and has **Accept**, **Reject**, **Waive** and **Dismiss**. The CRM Workspace has a **New customer** button; a customer created while a venture is selected belongs to that venture.

**Checklist templates (v4.88.0):** each item has an **Only when a condition holds** checkbox that opens the same condition editor used by rules (field or stage, operator, value; AND/OR), so an item is required only for some records. Photographed documents are read by AI only after AI-analysis consent is granted in Settings; otherwise they go to the Review Queue.

**When to use it:** Onboarding a new customer that needs to submit paperwork (KYC, contracts, compliance docs), or any recurring document-collection workflow.

### Customer Operating Intelligence (v4.79.0)
**What it is:** Turns the CRM Workspace into a Customer Operating Workspace. A **Needs Attention** section opens each customer's workspace with open findings (churn risk, renewal approaching, stalled deal, overdue document, SLA breach, payment issue, overdue follow-up), each tagged verified or inferred, with an **Execute** button where a direct action exists. An **AI Brief** button generates a governed, versioned Customer Brief -- risk assessment and recommended focus, every section labeled verified/inferred/missing. A **Needs Attention** tab on the CRM Workspace page gives a portfolio-wide view across every customer, filterable by venture/finding type/severity. The activity timeline is now unified across deals, support, documents, commerce, and appointments, not just manual notes.

**When to use it:** Any time you open a customer and want to know what actually needs your attention right now, before your next call with them, or when triaging which customers across your whole portfolio need a look today.

### Licensing Department
**What it is:** License management for the ErezAgent platform you distribute to customers. **This is for you as the platform provider, not for your end customers.** Tabs: Dashboard, Products, Licenses, Customers, Activations, API Keys, Provider Console, Events, Audit Log, and Platform Licenses. The Platform Licenses tab appears only for the owner account on the platform owner instance.

**When to use it:** When managing customer license issuance, renewals, and activation tracking. The Platform Licenses tab (owner-only) is where you issue special unlimited licenses to trusted partners; it also holds the **Commercial Catalog** editor (Plans, Add-ons, and Discounts sub-tabs), the master price book every install's own Plan & Billing section reads from, visible only on the platform owner's own install. The Plans sub-tab sets every plan limit (empty = unlimited) and every plan feature (Canva, financial administration, meeting transcripts, business data and dashboards); the Add-ons sub-tab offers every limit as an add-on kind, and since v4.120.1 each add-on has **Edit**, which fills the form with that add-on so you can change its prices or limits and publish a new version of it (its code and kind stay as they are; a subscription that already holds it keeps the version it bought). Prices there are in US dollars. Since v4.107.1 the Plans sub-tab has the setting **Israeli VAT for plan purchases** (18% to start, any rate from 0 to 100; a change applies to purchases from then on, every change is listed with its date, and documents already issued keep their rate) and shows next to each dollar price what a buyer in Israel sees in shekels at today's rate. The dollar price stays the one you edit.

**Platform Licenses (v4.89.0, updated v5.0.0):** five views, owner only (*License server* since v4.120.0 and *Wholesale* since v5.0.0, described below). *Licenses* lists issued licenses with **Issue License**, copy or download of the license file, a **Customer** link and **Revoke**; licenses you issue include all features and the five capacity limits. *Customers* is the registry of your license customers: search, status filter, **New customer**, and per customer the tabs **Contracts** (licenses, renewal draft, license update with a prorated draft invoice, the old license marked superseded), **Invoices** (with payments received), **Statements** (generated from imported usage reports), **Usage reports** (import a customer's monthly report file; differing figures wait for your review) and **Data rights** (export or erase personal data; invoices and the audit trail are kept). *Signing key* shows the active key version, certified chain depth, rotations remaining and whether the configured private key matches; **Rotate signing key** asks you to confirm a backup and that customers run a release that verifies key certificates, then shows the new private key once for you to set as LICENSE_PRIVATE_KEY and restart the api and worker services.

**License server (v4.120.0, owner, platform owner instance):** the connection of your installation to the license servers (production and staging). It shows the sales, payments, refunds, tax documents, installations and license file requests that arrive every quarter of an hour, how many portal account requests wait (with a link to approve them in the license server's admin area), the catalog publication with **Publish**, the signing-key status, and **Requests to the license servers**: revoke or reinstate, sign a requested license file, add an existing customer with their license files, grant a subscription paid outside the portal, and **Withdraw** a published release. Every request waits for your approval on Approvals (owner, web app only) before it is sent. Each server's card has three links that open in a new tab: **Open the license admin site**, **Open the customer portal** and **Open the portal preview** (the portal as customers will see it, for you only, while it is still closed). **Set up this license server** on the card prepares the keys and lists each value the server keeps (`KEY_WRAPPING_SECRET`, `FOUNDER_LINK_PUBLIC_KEY`, `FOUNDER_TRUST_ANCHORS`, `TRUST_ANCHOR_KEYS`, `RELEASE_PUBLIC_KEY`) with its exact name, where it goes and **Copy**; `KEY_WRAPPING_SECRET` stays hidden until you press **Show the value** and enter your password and an authenticator code, and **Send a new key now** sends a signing key at once. Since v4.120.1 the block also names `RELEASE_UPLOAD_TOKEN` (one value you make yourself, used on both servers and on GitHub), gives the Cloudflare dashboard steps for a secret beside the command, has a **Turn on two-step sign-in** link in the **Show the value** form (showing the value needs two-step sign-in on your own account), and lists **Other settings of this license server**: the Turnstile keys, e-mail sending, the alerts address, the bank transfer details and the backup key, each with where it goes. On a linked server the block is behind **Show the set-up values**. **Grant subscription** takes the plan from a list of your catalog and has boxes for **White label** and **Partner phone app** where the plan offers them. The catalog card shows a **Before you publish** note when the white-label or partner phone app add-on is missing from the catalog or is not at the decided price; you can still publish. An event that was not applied has **Apply again**. **Time correction for a customer** signs a time correction for one installation id, with **Copy** and **Download the file**. In **Issue License**, a **White label** box appears on Agency, Business and Business Plus; Provider and Enterprise include white label, and Starter and Builder do not offer it.

**Wholesale (v5.0.0, owner, platform owner instance):** selling through partners (distributors and resellers). **Add partner** turns one of your platform customers into a partner. Per partner: agreements with versions and a price book, a price preview (indicative, beside the retail reference and the margin), and **Publish** or **Withdraw** for an agreement; a credit line request (you type the limit, and type it again when approving); an order with a highest total you type; moving a customer between the partner and direct sales; turning a partner portal user off or on; and the partner's purchases, invoices, credit movements, statements (with CSV export) and reports. The wholesale report shows contract MRR and ARR, confirmed revenue and outstanding balances per currency, kept apart from retail. Every change waits for your approval on Approvals (owner, web app only). A customer's **Contracts** tab shows a license a partner provides as "Provided by" with the partner's name; it is renewed and paid with the partner, so only revoke or reinstate on the license server is offered. A customer that so far exists only on the license server is shown as "Customer on the license server". On the **License server** view, an event that names an order, customer move, invoice or license that never arrived is tried a few times and then waits with an explanation until you choose **Apply again**. Since 5.0.4: when you move a customer to a partner that has more than one agreement in force, the form asks you to **Choose a published agreement**; a request still waiting for your approval is shown only on the partner it was made for; changing the lines or the fee of a price preview clears the old totals until you price again; a customer's **Invoices** totals and the Fleet's provider records show one total per currency; and an attention item tells you when a partly paid order waits for your decision in the license server admin app.

**Wholesale > Tax settings (v5.0.2, owner, platform owner instance):** your accountant's answers for partner sales, for every partner on the license server. **In force** shows the settings in use (or "No tax settings are recorded yet. Partners cannot buy on credit until they are."); **Record new tax settings** asks **Partner outside Israel** (0% VAT as an export of services, or the catalog tax rate of the partner's country), **Partner in Israel** (Israeli VAT at the catalog rate, or a fixed rate), **Tax document for a credit sale** (a tax invoice when the invoice is issued and a receipt when it is paid, or a tax invoice-receipt when it is paid), **Accountant's name**, **Date decided**, **Note** and **Allow credit sales** (available once the name and date are filled in; if you clear the name or the date afterwards, the form tells you and does not send until you fill them in or untick it); **Send for approval** opens an approval on Approvals. **History** lists every version with its status (Waiting for your approval, Applied, Refused by the license server, Outcome not known yet, Rejected, Closed). A partner's price preview says whether its tax treatment is approved and whether credit sales are allowed.

**Provider Console (v4.51.0, any install's own owner):** Since v4.120.0, registering a managed install and recording its usage need a license with resale rights; reading the list and deactivating stay open. for distributing your product further downstream. A **Signing Keys** panel shows the current Ed25519 key version and lets you rotate it (previously signed licenses stay valid). A **Purchase Webhook** panel configures the HMAC secret your own marketing site uses to trigger real license issuance, and shows its status and last event. A **Volume tier charge** panel shows how many managed installs are active, the tier from your provider contract that applies, and the amount -- a preview, not an invoice. Below that, a form registers a downstream managed install. Each managed install in the list shows its status and last usage report, and offers **History** (usage reports with period, customers, ventures and active users), **Record usage report** (enter customer, venture and active-user counts; owner only) and a deactivate action that revokes that install's signed license.

### Fleet (v4.94.0, provider)
**What it is:** The installations you enrolled for your platform customers, as they report themselves. The screen and its sidebar item (**Fleet**, in Revenue & CRM) appear for the owner account on the platform owner instance; provider staff the owner invited see the Fleet page only. The customer owns the server and makes every change there; Fleet shows information and never reaches into an installation.

**Installations:** summary tiles (all, active, waiting for enrollment, revoked) and nine filter chips (offline, unhealthy, update available, unsupported version, security attention, AI provider issue, license expiring, subscription attention, support required) narrow the list; you can also search, filter by tag or status, and sort. Open an installation to see what it reported (components, security, AI and voice provider status, connectors, readiness, resources, license and subscription) next to your own records for the customer (license issuance, contracts, invoices). The two sources are labeled separately. A report history lets you open any earlier report.

**Enrolling an installation:** choose **New installation**, pick the platform customer, give it a label and optional tags and contact, and create it. The one-time enrollment string is shown once, expires in 7 days and can be used a single time; copy it and send it to the customer owner, who pastes it under Settings, Provider / Managed Service and decides whether to connect. **Regenerate enrollment string** replaces it; **Revoke** ends the installation record.

**Notices:** write a plain-text notice (update, security update, information or service offer; information, important or critical) and send it to chosen installations or all active ones. The installation shows it and may answer; you see delivered and answered counts and each installation's answer. A request for assistance or professional services opens a case, listed under **Cases**.

**Cases and notices on an installation:** in an installation's **Cases** section, **Open a case** records a case for that installation (title, optional description, severity, and a professional services flag); the owner can also **Link an existing case**. The case lists show who each case waits on (the customer, the provider or engineering) and carry a professional services badge; the **Cases** tab can be narrowed by who a case waits on and by that flag. Open a notice and choose **Add recipients** to address it to more installations (chosen ones or all active ones); installations it already reaches are not repeated.

**Packages and service reports:** a package (the standard four can be added in one click) is a label for the service you agreed with a customer. It is informational and never grants remote access. A service report covers a chosen period in English, Hebrew or Arabic and downloads as PDF or DOCX. **Send by e-mail** only proposes the message; nothing is sent until the owner approves it in Approvals.

**Provider staff (owner):** the **Provider staff** tab invites people into one of five roles: NOC / Operations, Support engineer, Security operator, Billing operator or Auditor (read-only). Choose the role and the customers the person may see; with no customers assigned they see nothing. Change a role or the customers at any time (it applies on their next action) or **Deactivate** a person; deactivating ends their sessions at once. If the invitation cannot be e-mailed, the one-time link is shown once for you to pass on.

**Signing in as provider staff:** staff open the invitation link, set a password and sign in with their own account. They land on the Fleet page only. The page shows the customers assigned to them and only the controls their role allows; for example a NOC member can send update and information notices but cannot see cases or commercial records, a billing operator sees the commercial records and can assign packages, and an auditor can look at everything and change nothing.

---

## Group 10: Cloud Ops

Infrastructure and operations management for your hosted environments.

### MSP Operations
**What it is:** Managed Service Provider operations -- manage client environments, SLAs, incident response, and billing from a single dashboard.

**When to use it:** If you run a managed services business on top of ErezAgent.

**Real AI-written content and Draft Renewal Outreach (v4.33.0):** QBR briefings, SLA reports, and
renewal outreach are now written by a real AI pass over the customer's actual account data
(health score, ARR, SLA compliance, open tickets). On the Renewals tab, **Draft Renewal
Outreach** produces a ready-to-send outreach message for an at-risk renewal. Account-level data
isolation for this page has also been hardened -- customer health, SLA, and renewal data is always
scoped to that customer's own account.

**SLA figures (v4.94.0):** the overview's **Avg SLA Compliance (as entered)** is the average of the SLA
figures you typed on your customer records; ErezAgent does not measure SLA compliance. With no customer
record the card shows an empty state instead of a percentage.

### Infrastructure
**What it is:** The health of this installation -- its services, request rate, error rate, response time, live connections and database connections, with recent history.

**When to use it:** When you want to see how the installation itself is running.

---

## Group 11: Governance

Controls, security, and platform oversight.

### System Health
**What it is:** Four tabs.
- **System Health tab:** 20-component real-time health dashboard -- API, database, Redis, worker, connectors, license validity, security service, sandbox executor (v4.4.0), document renderer (v4.32.0), Support channels (v4.14.0 -- portal reachability, email connection, worker queue). Green/amber/red status for each.
- **Readiness tab (v4.65.0):** A real Customer Readiness Check, not a config checklist -- 9 areas (core platform, AI providers, semantic retrieval, Executive Board, execution/approvals, capabilities, notifications, security, backup) each genuinely verified and reported as VERIFIED / CONFIGURED BUT NOT VERIFIED / NOT CONFIGURED / FAILED / NOT APPLICABLE, with an overall READY / READY WITH ACTIONS REQUIRED / NOT READY badge. "Run Check Now" is owner-only (it makes real AI-provider calls and creates a real approval); also runs once after install and once after a real upgrade. The notifications area includes an **Email delivery** item: not configured (email is only logged, so trial and license reminders, approval alerts and briefings are not emailed), configured but not verified, verified (the provider accepted the credentials; the check never sends an email) or failed. Since v4.116.1, when e-mail is set up but the installation's address is this machine only (`localhost`), the item says that the links in an e-mail would not open for the person who receives it and that the address is set with `DOMAIN` (or `API_BASE_URL`) in `.env`.
- **Diagnostics tab:** The system setup checklist and preflight verification. Confirms all required environment variables are configured, connections are reachable, and migrations are current.
- **Voice tab (v4.115.0, owner):** how long each step of a spoken request took over the last 24 hours (the last 50 requests), for the server and the phone, with the typical (p50) and slow (p90) time of each step and the speech calls. Phone figures are measured from the moment you stopped speaking. Other accounts see "Only the account owner can see voice timing."

**When to use it:** System Health tab daily (or when something feels slow). Voice tab when spoken answers feel slow. Readiness tab before trusting the system with real missions, or any time something seems off. Diagnostics tab during initial setup or after a major configuration change.

### Custom Departments
*(Formerly "Departments" -- same screen, renamed v4.46.0 to distinguish it from the fixed
workforce department pages elsewhere in the sidebar, e.g. Engineering Department in Workspace --
this screen manages dynamic cost centers, not those.)*

**What it is:** The real department hierarchy -- each department's agent count, trailing-30-day AI spend, and monthly budget with a utilization bar (green/amber/red by how close to budget it is). Create new departments and set their monthly budget here.

**Full management controls (v4.46.0):** A department card now expands into a real edit view --
rename, adjust budget and alert threshold, delete (with confirmation), and manage which agents
belong to it, including setting a real department head with a star toggle.
A name-collision guard and banner point you to the right place if you try to create a cost center
named after one of the fixed department pages (Engineering, Sales, Growth, Product, Finance).

**When to use it:** When you want to see which department is driving AI spend, or to set/adjust a department's budget before it goes over.

### AI Service Desk
**What it is:** Incident and service request tracking for your AI organization. Log issues, track resolution, and review SLA performance.

**When to use it:** When something goes wrong and you want to formally track the issue to resolution.

**Closing an incident (v4.23.0):** Once an incident is Resolved, a **Close Incident** button appears -- a distinct final step beyond Resolved.

**Real resolution verification (v4.74.0):** Marking a case Resolved now runs it through a real evidence check first -- if the AI can't point to actual confirmation the fix worked, the case lands in a "proposed resolution" state instead of closing. Severity and SLA deadlines are now set for real at triage time, so the SLA countdown on a case genuinely reflects when it needs attention. An approved runbook step (Runbook tab on an incident) gets an execution record. A connector-reconnect suggested by diagnosis appears as a normal pending item on the **Approvals** page like any other governed action -- approving it force-refreshes the connector's credential for real.

### Support Analytics (v4.14.0, expanded v4.74.0)
**What it is:** Customer Operations dashboard -- case volume, open backlog, SLA breaches, escalation rate, per-skill performance, and blended cost-per-resolution across your Support Cases. Filterable by venture.

**When to use it:** Weekly, to see how Support is trending, or when checking whether a specific support skill is performing well.

**Real metrics (v4.74.0):** Escalation rate and reopen rate now come from real, tracked data. Time-to-first-response, AI-contained rate, and verified-resolution rate are new. You can also just ask -- "how's support doing" in the command bar or Executive Office chat gives you the same real numbers without opening the dashboard.

### Backup Center
**What it is:** Backup management -- schedule, status, and restore for database snapshots and configuration exports.

**Recovery tab (v4.106.0):** the first thing to look at. One word -- **Protected**, **At risk** or **Not protected** -- with the first reason and the next step, then how much work you would lose if this computer failed now. Follow its checklist: add a destination away from this computer (an S3-compatible bucket, with **Amazon S3**, **Cloudflare R2** or **Other S3-compatible storage** as the provider, or an external folder; for R2 you enter the Cloudflare account ID and jurisdiction and the page shows the address it worked out, with the token steps and the recommended bucket lock rule, with a duration equal to your retention period and never indefinite, explained beside the form; the destination summary shows "lock seen on the test object (rule not read; its length is unknown)" for R2 and never "deletion resistant"), create your **recovery key** (shown once; print the Recovery Sheet and keep it away from this computer), take the first recovery point, then press **Test recovery now**. After a restore or a recovery the tab also shows the **hold** and the records you must decide before anything is sent, charged or published again. Restoring is owner-only and web-only. If you lose the recovery key while this computer still works, use **I lost my recovery key** on the key card: it needs your password, an authenticator code if you use one, and the typed words `I HAVE LOST MY RECOVERY KEY`; the copies made with the lost key are kept but listed as sealed under a replaced key and not counted as protection. On the **Recovery points** page the **Project data in Docker volumes** card sets how the data of deployed customer projects is copied (on/off, the pause for a project with a database, the size limits up to 1 TiB, and a "do not copy this volume" box per volume; Save sends only what you changed) and shows, per project and volume, whether the last recovery point protected it, when, and how it was copied (a volume in a recovery point that is itself not fully protected carries that caution next to it, and a copy that crashed is shown as failed, not as "no data yet"); each point in the list shows its project-data counts, and the restore wizard has a box to replace project volumes that already hold data. **Technical details** also lists what your recovery points do not protect, such as projects of other workspaces, a database container with no volume and unnamed volumes. The same guide opens from the Recovery tab and from the Docs page. Step by step, including recovering on a new computer: `docs/RECOVERY_GUIDE.md`. Since v4.121.0 the records to decide also include a WhatsApp notice that was waiting or being sent and an approved avatar video that had not been made.

**Retention link (v4.87.0):** a **We back up externally** toggle tells ErezAgent you back up outside it. The daily data-retention job only deletes aged data after a backup completed within the last 48 hours (or when this toggle is on); otherwise it skips and raises an attention signal. Restore is owner-only.

**Retention and deleting (v4.91.2):** a backup with no schedule (from **Backup Now**, or from a schedule you deleted) is kept while it is among the newest 10 or younger than 30 days, then deleted automatically with its archive file; the newest completed backup is never deleted automatically, and the Jobs tab shows how many backups the next daily run will delete. The owner can also delete a completed backup with its **DELETE** button: the archive file is deleted too and the backup can no longer be restored.

**When to use it:** Verify weekly that backups are completing. Test restore quarterly.

### Audit Log
**What it is:** Two tabs.
- **Audit Log tab:** The append-only record of every system action -- who did what, when, with what result. Entries cannot be edited; those older than the audit retention window (730 days by default) are removed automatically.
- **Actions Journal tab:** A filtered view of agent-initiated actions specifically -- easier to read than the full audit log when you want to see what agents have been doing.

**When to use it:** Audit Log for compliance and security review. Actions Journal for day-to-day agent activity review.

---

## Group 12: Workspace

The operational workspace for projects, engineering, growth, and internal process automation.

### Conversations
**What it is:** Three tabs.
- **Conversations tab:** Log of all conversations between you and agents. Search and filter by agent, date, or keyword.
- **Approval Chains tab:** Your multi-step approval chain templates, with a **New Template** button.
- **Agent Chat tab:** Live chat interface. Select any agent and send it a direct task or question. The response streams in real time, and (as of v4.35.0) genuinely runs as the agent you selected rather than always answering as the CEO. As of v4.37.0, it also has a mic button for voice input, a paperclip button to attach a document, and shows any pending approval for that agent right in the conversation instead of requiring a trip to the Approvals page -- matching the command bar and Executive Office chat. When an agent generates a document or presentation for you here, its reply now includes a real, clickable link to download the file. As of v4.38.0, you can also ask for a pure business goal here or from the command bar (e.g. "find me something that can make $5K/month") and get back a ranked shortlist of real, researched opportunities -- reply "go with #2" to move one forward for review.

**When to use it:** Agent Chat tab for direct one-off tasks. Conversations tab when you want to review what was discussed with a specific agent.

### Projects

**Deploy waits for approval (v4.91.0):** the Deploy action creates a pending approval (high risk) in Approvals; the build starts only after an owner approves it, and the project is not shown as building until then. Project names must be plain names (no slashes or `..`), and each workspace has its own project folders.
**What it is:** Real, running software projects ErezAgent builds and operates for you -- each backed by its own isolated Sandbox Executor container (v4.4.0). Deploy, stop, and monitor build logs and health from the list. Each project's detail panel has Overview (status, health, version, ports, internal URL), Architecture, Decisions, Timeline (real deploy/build/publish history), and Customer Asset (v4.11.0+) tabs. The Overview tab also shows the originating mission (if the project came from one), real cost-to-build, and -- when this project is tied to a deal -- its real linked deal value (v4.6.0); a Publish panel (v4.5.0) covering all three publish modes: an automated form (Cloudflare Tunnel or direct DNS, submitted as an approval-gated request), a manual/BYO flow showing your real published port and setup instructions, or -- once published -- the live public URL with an Unpublish control; and a Request Change panel (v4.6.0) -- describe a change in plain language and it opens a real Mission against this exact project, re-entering the same build/test/fix pipeline v4.5.0 built (still gated by an approved execution session before any real work happens).

**Customer Asset tab (v4.11.0+, real execution wired up v4.12.0+):** Deployment status line shows the real current state (not started / export generated / deployment pending / deployed / verified healthy). Deployment target buttons -- "Docker export" downloads a real self-contained bundle (real clone URL + real observed ports); "Kubernetes manifest" shows a real Deployment+Service YAML (honestly ships a placeholder image reference -- build/push it to your own registry first, this isn't a fake one-click deploy, since no Kubernetes deploy automation exists yet). When an SSH Deploy Target connector is connected for this project's venture, a "Deploy to connected SSH target" button also appears -- this is a real, approval-gated deployment, not an export. A Requirement Verification section shows how many approved requirements currently have real passing evidence behind them. A Formal Acceptance section -- "Propose acceptance criteria" builds a checklist from only what's already been reviewed (approved requirements + the blueprint's test strategy); Accept only succeeds if every requirement criterion shows real passing evidence and the project's quality assessment (Product Assurance > Readiness, v4.101.0) has no open check, otherwise it prompts for an explicit reason and records an owner-only waiver; Reject records a real, permanent decision either way. Asset facts -- support responsibility, operating cost, known limitations, recent change history.

**Deleting a project (v4.91.2, owner only):** the confirmation states what is removed: the project, its containers and images, and its source folder. It cannot be undone. If another project of your workspace uses the same folder, the files are kept while that project exists.

**When to use it:** When a mission has produced (or you've manually registered) a real software project you want to build, test, review, and publish.

### Engineering Department
**What it is:** The Engineering Division dashboard -- active sprints, code quality metrics, deployment pipeline status, and CTO recommendations.

**Reviews tab (v4.100.0):** automated checks (architecture, security, tests, performance, release readiness), rule-based and run on recorded evidence; not a human or independent review. Each lists the inputs it used, and a project with no evidence is Incomplete, never Approved. A session is Approved, Blocked, Incomplete, Failed (with the reason) or Skipped by owner. **Run checks** starts one. The owner can switch on, per project, "Allow the owner to skip a blocked or unfinished check, with a written reason" (off by default). The share of test files is labeled "Test Files", and the performance check reads a recorded performance test only. A **Practice** card shows the practice in force and the expert reviews still waiting; rescan, decompose, run checks and the analysis controls are disabled for read-only roles.

**When to use it:** When overseeing software development work.

### Growth Department
**What it is:** The Growth Division dashboard -- marketing experiments, content pipeline, SEO performance, and CMO-driven growth recommendations. The Intelligence tab's **Growth Experiments (reconciled)** section (v4.17.0) shows real, measured results from Growth's own autonomous demand-generation loop -- spend, revenue, and ROI from experiments the CRO/Growth agents have actually run and reconciled, distinct from the manually-entered campaign metrics shown above it. Stays empty (an honest "no reconciled experiments yet" state, never a fabricated number) until a real experiment has been measured.

**Google Search Console (v5.0.0, SEO tab, read only):** once Google Search Console is connected on the Connectors page, the owner chooses the venture's site (the one that matches the venture's website is suggested). From the next daily read the panel shows clicks, impressions, click-through rate and average position for the last 28 days beside the 28 days before, the top searches and pages, pages Google has not indexed and the sitemaps with their errors; a figure Search Console did not report shows **Measurement unavailable**. Indexing and sitemap problems become SEO items with the steps to fix them and close by themselves once Google reports the fix. Not connected yet, the panel says so and offers **Open connectors**. Nothing is changed in Search Console. On the same tab the owner chooses the venture's Google Analytics property when the venture has its own Google Analytics connection. Search Console counts its days in Pacific time, and a recent day Google has not reported yet is left out until it is, never shown as zero. Index status shows pages checked in the last 30 days. Only the owner sees the lists of sites and Google Analytics properties to choose from; everyone else sees the figures. Switching to another venture clears the panel, so one venture's choices are never shown under another.

**Avatar video (v4.121.0, Design Studio):** a panel with the **Avatar videos** switch (owners), the avatar and its consent (**Give consent**, and **Consents** to withdraw one), the voice, the language, the size, the script, **Check the request** and **Ask for approval**, the list of requests with the maximum and HeyGen's charge for each video ("Awaiting HeyGen's charge" until it is reported), the paused notice with **Turn back on**, and the storage used.

**Design Studio files (v4.121.0):** videos play in the page; every file has **Download**; a file from Canva or HeyGen shows where it came from; an AI-made video shows the **AI-generated** badge. A file is approved only with **Approve**.

**Creative board, AI-generated graphics (v4.28.0):** A creative task backed by a generated
image (Instagram post, LinkedIn post, ad creative, etc.) now shows a real thumbnail and a
critique-quality badge directly on its card, plus a "Regenerate" button to request another
version at any time. Cards that share one coordinated multi-asset brief are labeled and grouped
together within their status column.

**AI Draft for campaigns (v4.33.0):** on any campaign card, **AI Draft** opens a modal to choose
a content type -- Hebrew marketing copy, Hebrew SEO/GEO content, or Israeli social content -- and
generates a real draft from that campaign's own name and goal. These skills are active only when
your deployment is scoped to Israel.

**Go-to-Market (v4.75.0):** the Intelligence tab's new **Go-to-Market** section, right below
Growth Experiments, shows every active GTM motion for this venture (founder-led, outbound,
partner, etc.) and whether it's backed by real evidence or still an unvalidated assumption, plus a
count of any open commercial risk (a channel/offer mismatch or a real shift in how a segment is
converting). Stays empty until you define a first motion. You can also just ask "how's our
go-to-market doing" in chat for the same picture in plain language.

**Publishing and outreach (v4.100.0):** publishing a creative task needs it Approved first; the request shows the whole text, channel, campaign, brand check and a SHA-256, and only the owner decides it, in the web app. A task becomes Published only when the post went out, or when the owner approves a manual release. Campaigns carry an optional audience size and claim class. Outreach, quote, renewal and upsell e-mails end with a signed unsubscribe link, and the link opens a confirmation button. A new department shows no health score or budget until measured or set. The SEO scan checks the home page only. A **Practice** card shows the practice in force for Marketing and the expert reviews still waiting.

**When to use it:** When managing growth initiatives.

### Product Department
**What it is:** The product-management operating loop dashboard -- Signals (support cases, Growth findings, Opportunity Radar scans, social messages, sales objections), Opportunities (clustered from signals and ranked in one list), Roadmap (the same list with the number still open), and Learnings.

**When to use it:** When deciding what to build next and tracking whether what shipped actually worked.

**Reporters, evidence and the Board (v4.104.0):** each signal shows who reported it and its kind; an opportunity's reach is the number of distinct identified reporters (signals that name nobody and incidents are not counted as customers). **Validate** is a person's action and works only when the checks pass: a written problem, the minimum number of distinct identified reporters (2 unless the owner sets another number in the reporter setting) and an outcome target the owner confirmed. A failing check shows "Do not build yet: the problem is not sufficiently evidenced" with what is missing. **Request Decision** then sends a validated opportunity to the Executive Board; the commitment is approved on Approvals, creates one delivery mission and one proposed requirement, and an expired request returns the opportunity to validated.

**Practice readiness (v4.105.0):** each opportunity shows a **Practice readiness** panel: the practice that applies and why, the steps and what each still needs, and a delivery-decision advice (investigate, more reporters, define the outcome, run a validation, ready for the Board, defer, reject recommended, awaiting the Board, in flight, measure the outcome) with the facts behind it. The advice sits beside the priority score and changes neither it nor the Board's decision. **Plan a validation** records the hypothesis, the expected result and the smallest test; concluding it as supported, refuted or inconclusive needs a measured value, a record in your workspace or your own judgment, and a decision. An AI suggestion is badged **AI suggestion, not evidence** until you adopt it. You can validate an opportunity that is still new when its checks pass, and the owner can use **Record a delivery made outside the platform** so the outcome is measured from the release date.

**Outcome (v4.104.0):** the owner sets an outcome target (metric, unit, direction, value, days) and people enter readings. **Evaluate Adoption** says "measurement unavailable" with the reason until a target and a reading exist; support-signal counts and defects are context and never decide the result. The opportunity moves to delivering, released, measuring and realized by itself from recorded facts, and its history lists every change with the cause. Other actions: **Archive**, **Reopen**, **Unlink** a signal, and **Generate Lesson** (from a measured result only). The priority score shows which inputs were recorded, floored, defaulted or unknown, and the hypothesis is labeled **AI draft**. The Roadmap tab's Recompute Priority action was removed: the list is always current.

### Social Inbox (v4.28.0)
**What it is:** Every inbound social conversation -- public comments, mentions, and (for
Facebook, Instagram, and Twitter/X) direct messages -- in one list-and-detail view. The list
shows status, channel type, and platform; the detail pane shows the full thread in order, what
it was routed to (a real lead, support case, or product signal), and a Close/Reopen action.
Closing or reopening is a direct action with no approval gate -- the same class of action as
resolving a support case.

**When to use it:** Daily, to review what customers and prospects are actually saying across
your connected social accounts without hunting through each platform separately.

### Company DNA
**What it is:** The accumulated organizational knowledge graph -- patterns, decisions, culture, and operational practices extracted from interactions over time. This grows automatically as the organization operates.

**When to use it:** When you want to understand the organization's "institutional memory" -- what it has learned and how it operates in practice vs. theory.

### Workflows
**What it is:** Two tabs.
- **Workflows tab:** Your workflows as cards under Active, Errored and Inactive counters, with a venture filter and a **New** button. Click a card for the history of its runs -- status, step completion, timing, and costs. The details button on a card opens the **workflow details drawer (v4.88.0)** with four tabs: **Versions** (every saved version; an owner can **Restore** an earlier one, which writes a new version), **Steps** (add or remove steps -- create task, send message, add document requirement, invoke skill, request signature, wait, and the existing step types -- then **Save steps**, which creates a new version), **Triggers** (event type, and for business-record events an optional record type key) and **Settings** (Activate/Deactivate, the venture it is tied to, the **Requires owner approval to run** checkbox, which only an owner can change and which is disabled with an "Owner role required" note for everyone else, and **Delete workflow**, which always asks you to confirm and, if the workflow is still referenced, shows the reason and offers a second, separately confirmed **Delete anyway (force)** for owners).
- **AI Planner tab:** The AI-powered workflow planner. Type an objective in plain English and the system generates a step-by-step execution plan (a DAG) that agents will follow. Review and approve plans before they execute.

**Schedule and routines (v4.107.0):** the new-workflow form has a **Schedule** picker: **No schedule**, **Every day**, **Every weekday (Monday to Friday)**, **Every week on** (pick days), **Every month on day**, or **Custom (cron)**, with **Time** and **Time zone**. **It would run at** previews the next runs, and "This schedule cannot be used" appears for a schedule that cannot be used (a routine runs at most every 15 minutes). A workflow with a schedule is a routine: it is saved switched off, and an owner switches it on from Executive Office, Morning Briefing tab, Routines. A new routine asks for approval before each run; an owner can clear **Requires owner approval to run** in the details drawer for a routine of internal steps only.

**When to use it:** Workflows tab to monitor and adjust ongoing automations. AI Planner tab to create new structured workflows.

### Business Records (v4.80.0, automation added v4.81.0, documents added v4.82.0, AI drafting + templates added v4.83.0, sectioned workspace + Customer Portal added v4.85.0)
**What it is:** A configurable business object for anything that doesn't fit CRM, Support, or Appointments. Define your own record type -- name, custom fields (text, number, date, checkbox, single-select, multi-select, file, signature), and your own stage workflow (which stages exist, the starting stage, the final stages, and which moves between stages are allowed). Create records against a type and move them through your declared stages; every move is validated against that workflow and kept in a full history. Editing a type later creates a new version -- existing records keep validating against the exact version they were created under, never silently re-pointed at a changed schema. Each field can also be restricted to specific roles (v4.81.0) -- everyone else neither sees nor can edit it. A type can also declare a preferred AI capability (v4.83.0) for its own document-extraction calls.

**Rules (v4.81.0, signature action added v4.82.0, more actions and time conditions added v4.88.0):** a Rules panel per record type (the lightning-bolt icon) -- condition rows (field/operator/value, AND/OR) plus one or more actions. The action list is: Log only, Transition stage, Hand off to human, Request signature, **Create task** (human or agent owner, assignee or role, due in days, priority, customer-visible), **Send message** (email or WhatsApp, subject, body, repeat window in hours; approval-gated), **Add document requirement** and **Invoke skill** (skill and JSON inputs). The condition field list also offers *days in stage*, *days since update* and *days since created*; a rule that uses one shows a "time-based, evaluated every 30 minutes" badge. Matching records are acted on automatically the moment they're created or change stage (time-based rules are checked every 30 minutes, once per stage entry); every match is logged in the same panel.

**Documents (v4.82.0):** a record's Documents panel (visible when its type has a file or signature field) -- upload a file, "Suggest values" to get AI-proposed values for the record's other fields (accept/reject each one, nothing applies automatically), "Request signature" to send an attached file out via DocuSign (owner/operator, approval-gated, status updates automatically), and a findings list for cross-document mismatches and upcoming/past expiry dates, each acknowledgeable.

**AI drafting + templates (v4.83.0):** next to the "+" new-type button, "Browse templates" installs a ready-made type (Vendor Onboarding, Client/Matter Intake, Contract Review) instantly, no review needed. "Ask AI to build a type" drafts a full type from a plain-language description -- it's sent for review through the existing Self-Improvement approval screen (owner-gated) before anything is created, never active immediately.

**Sectioned workspace (v4.85.0):** opening a record now shows a full workspace -- its fields alongside documents, tasks, appointments, approvals, and stage history in one page, instead of separate lookups. Deep-linkable directly (`?id=`). A file field shows a **Download** button next to the uploaded file (v4.87.0; same tenant/venture limits and audit logging as Document Review's View file).

**Customer Portal (v4.85.0):** select a type, click the globe icon next to Rules to open its **Customer Portal** panel -- add which components (fields, document upload, appointment scheduler, and the read-only task checklist, signature status and approval status) a customer sees for their own record. Only a field already tagged `customer`-visible in the Fields section is selectable for the Record fields component; an untagged field is never shown to a customer, even one visible to every internal role. The task checklist and approval status show only tasks ticked **Visible to customer** in the record's Workspace. The component list also includes (v4.88.0) **Stage progress**, **Required documents**, **Customer form** (shows the fields marked *customer editable*; toggle the stages in which it can be edited), **Messages** and **Requests**. A customer reaches only their own record, at a link scoped to their venture; they can never browse or reach any other record, styled with the same branded portal design as Support and Booking.

**When to use it:** Any internal or operational process that needs its own tracked lifecycle -- vendor onboarding, an internal review, anything you'd otherwise track in a spreadsheet. Rules are for the parts of that process you want handled without someone having to notice and act manually. This completes the 4-release Configurable Business Operations Layer program.

### Metrics (v4.117.0)
**What it is:** The figures of a business that come from its own databases, each with the definition behind it and where it came from. It has the list of approved metrics, the business model ErezAgent proposes from the tables you opened (every item marked stated by the database, likely from the names, or a suggestion to check), an Ask box for questions in English, Hebrew or Arabic, the findings the monitors raised and the monitors themselves. A figure counts as a metric only after the owner approves it.

**When to use it:** To agree on what a number means before anyone relies on it, to ask a question about your business, or to be told when a figure crosses a limit. A database is connected first under Connector Center, Data sources; the Databases card on the Credentials tab leads there. Until a dashboard exists, the page shows the three steps from a database to a dashboard, with the next one marked and a button for it; after the first approved metric the next step leads to Dashboards.

**Since v4.118.0:** an open metric has **Names in other languages** (Name in English, Name in Hebrew, Name in Arabic, **Save names**; owner only), so a question in Hebrew or Arabic finds it by its name; a name never changes the calculation. A finding shows its figures as a chart with the periods named, the limit or target as a dashed line ("Limit ...", "Target ...") and its period marked, and a request for work that waits shows "Waiting for the owner's approval". For a metric shown as a percentage, a monitor's limit or target and the figure to reach are typed as a percentage, with the hint "This figure is a percentage: enter 25 for 25%." **Propose a metric** offers only the columns a metric can use. A period that has not ended is marked **so far** ("November 2026, so far"), and the result of work on a finding waits until the period ends ("So far in ...: ... The result is measured once ... ends, on ..."). When AI-analysis consent is off, the note under a proposal or explanation says so and points to Settings > Data & Privacy. Choosing another venture or status shows that the list is loading instead of the previous list.

### Dashboards (v4.117.0)
**What it is:** Key figures, charts and tables of one business, built from approved metrics. A dashboard can be shared (see and export are separate permissions), exported to Excel, PDF or CSV, refreshed on a schedule and sent as a report. A staff member sees the dashboards shared with their staff role on the Dashboards page. The phone app shows them read only under More.

**When to use it:** For a regular look at the same figures, a weekly report to a team, or a view a staff member opens without asking you. With no dashboard yet, the page shows the same three getting-started steps as Metrics.

**Since v4.118.0:** a chart marks a period that has not ended with a hollow point or a paler bar and the note "The last period has not ended yet: its figure covers the days so far."; a key figure then compares it "with the same days of the period before". A chart of a percentage shows percentages on its axis, months read as words, a long list of periods shows the newest ("Latest 12 of 18"), and a large figure on a key-figure card stays on one line. In **Schedule**, a dashboard whose only schedule was stopped says "This dashboard has no schedule yet.", and after a report runs the list shows the new next run at once.

### Goal Planner
**What it is:** AI-powered goal decomposition. Enter a high-level goal and the system decomposes it into sub-goals, assigns them to appropriate agents, and sequences them into an executable plan.

**When to use it:** When you have a complex multi-step goal that needs to be broken down before execution can begin.

---

## Group 13: Platform

System configuration, user management, and platform administration.

### Platform Management

**Instance administrator only (v4.91.0):** the Diagnostics, Preflight and Support bundle views, model routing overrides, revisions of shared platform skills, the licensing catalog and Value Hunter scanner settings are available to the instance administrator (the owner, on a single-workspace install). A model routing override or a shared-skill revision is sent for approval and takes effect after the owner approves it in Self-Improvement.
**What it is:** The platform administration center. Tabs include: Overview (license status and system vitals), Licensing (your license details and tier comparison), Usage (resource consumption vs. limits), Events (license events log), Diagnostics, Localization, Deployment info, What's New, Migrations, Update Planner, Support Bundle, Benchmark, Recommendations, Installer info, Billing Setup, and Mail Log (16 tabs total).

**Billing Setup (v4.89.0):** choose how your own plan and usage are paid for, and enter gateway credentials. Owners edit; operators see status; other roles see a short notice.
- **Billing method** -- Metering (usage statements and invoice drafts; you record payments received), Stripe, PayPal, Rapyd or Pelecard (Pelecard cannot bill plans or subscriptions; it stays available for deal payments). Owners pick a method and press **Request change**; the change takes effect once you approve it in Approvals, and can be withdrawn while waiting. Moving a running subscription to a gateway needs the customer to complete a checkout. Invoices already issued keep their original provider, and refunds go to it. A history list shows earlier changes.
- **Payment gateways** -- one card per gateway with its status, where its credentials come from, and the webhook URL to add in the gateway's dashboard (with a Copy button; a second URL covers deal payments in the Revenue Center). Owners enter credentials in the card (for example Stripe secret key and webhook signing secret); they are stored encrypted, never shown again, and **Replace credentials**, **Test connection** and **Remove credentials** are available. Keys in the server environment keep working as a fallback for gateways not configured here.
- **Pelecard status codes** -- the instance administrator edits which Pelecard codes count as a card refusal and which are never retried; adding a refusal code asks for confirmation, and every change is audited.

**When to use it:** Initial setup and ongoing platform administration. The Licensing tab shows your current license status. The Usage tab tells you if you are approaching limits. Mail Log confirms email delivery.

### Connectors
**What it is:** Connect and manage every external account ErezAgent can use -- email, calendar,
CRM, payments, and social platforms among them. Each connector shows its real connection status,
what it's actually authorized to do, and a manual sync/reconnect option.

**After signing in with an app (v4.115.1):** when a connector sends you to the app's own sign-in page, you return to this page (your own connections return to the page you started from, this page or Settings) with one notice: "Connected. The connection is ready to use.", "Connected, but some access was not granted. Connect again and allow every permission it asks for.", "The connection was not completed because access was not allowed.", "The connection took too long or was already used. Start it again from this page.", "Sign in again, then start the connection from this page." or "The connection could not be completed. Try again in a few minutes."

**Only me -- my personal assistant (v4.120.1):** the first section of the Credentials tab holds your own connections, for every owner, operator and observer account. They are grouped as **Mail** (Gmail, Outlook mail, Other mailbox (IMAP)), **Calendar** (Google Calendar, Outlook calendar) and **Files** (Google Drive, OneDrive). Each row says what the assistant can read with it and shows its state, with **Connect**, **Reconnect** and **Disconnect**. Only your own requests use these connections: no venture, agent or other account does. When you connect more than one of a kind, one row carries the **In use** badge and the others offer **Use this one**; the assistant works with the one in use. A provider your administrator has not registered yet shows "Not set up on this installation". **Other mailbox (IMAP)** opens a short form with **Set up**: e-mail address, user name (if different), password or app password, incoming mail server and port, and an optional **Sending** part with the outgoing mail server. Many mail providers need an app password, which you create in the security settings of your mail account. Only secure connections are used (IMAP on port 993, SMTP on port 465 or 587), the sign-in is checked before anything is saved, and a message the assistant sends for you through SMTP may not appear in your Sent folder. An observer account can connect and read; sending e-mail and adding meetings are offered to owners and operators. Operators and observers also see the note "Reading uses the AI providers chosen by your workspace owner."

**Scope in the connect dialog (v4.120.1):** the **Scope** list offers **Whole workspace (every venture without its own connection)**, each venture by name, and, for Gmail, Google Calendar, Google Drive and Outlook, **Only me (my personal assistant)**. Choosing **Only me** starts your own connection: the page goes to the provider's sign-in page and comes back here. For Outlook you can tick **Outlook mail**, **Outlook calendar** or both; with both, the sign-in page opens once for each. Operators and observers connect only for themselves, so their dialog shows **Only me** as a fixed line, and the Connect button of a connector that has no personal side is switched off for them with the note "Owner role required".

**HeyGen (v4.121.0):** a card for the HeyGen API key, for the whole workspace or one venture.

**Account on each connection (v4.121.0):** every connection shows the account it is signed in to, for the workspace and for each venture.

**Canva:** Canva has its own card at the top of the Credentials tab. Choose the venture (or **Whole workspace**), follow the four steps on the card to create your own Canva integration (the card shows the redirect address to add and the permissions to turn on), paste its client id and client secret, choose **Save integration** and then **Connect Canva**. Once connected, the card lists what your Canva plan allows (autofill and brand templates: Available, Not on your Canva plan, or Not checked yet), **Check my plan again** asks Canva again, and **Disconnect** removes the access in Canva too. Only the owner can connect, disconnect or change the integration. In Growth -> Design Studio, **Create in Canva** and **Export from Canva** ask for your approval on the Approvals page; nothing is sent to Canva before you approve, and an exported file arrives as a pending draft in the same tab. **Create in Canva** has the option **Also export it as a file** with a format choice: you approve once, and the approval shows both steps (create the design, then export that design). The card and the buttons follow your interface language.

**Venture connections and availability (v4.107.0):** under a connector card, **Connected for one venture** lists each venture that has its own connection, with **Disconnect** (owner). The confirmation reads "Only this venture stops using the connection. Other ventures and the workspace-wide connection stay as they are." Since v4.107.2 every connector card has a Connect button. **Recent writes** shows each change sent through a connector and offers **Try again**, or **Send again** with a confirmation, when one did not complete. A Canva export is saved in the background and can take up to 15 minutes for a video.

**Linear, Airtable, AWS, Railway and Fly.io (v4.107.2):** each of these cards has a **Connect** button. The dialog lists the steps to take at the provider first, then asks for the key and, where needed, a few more fields: Airtable takes an optional default base and an optional reference field; AWS takes the access key ID, the secret access key, the default region, other allowed regions and the Lambda functions that may be run; Railway takes an optional default project and Fly.io an optional organization. The key is checked when you press **Connect**; if it is not accepted, the dialog says why and nothing is saved. Linear, Airtable and AWS can be connected for the whole workspace or for one venture. Railway and Fly.io are always connected for the whole workspace, so their dialog shows no scope choice; they are the same connections as on Launch Infrastructure > Providers. The dialog follows the page language.

**Slack, Outlook and Zoom (v4.107.2):** each of these cards has a **Connect OAuth** button (owner). The dialog shows the steps for the app your administrator registers once, the list of permissions to add at the provider, a note about what the connection does, a link to the provider's setup guide and the usual **Scope** choice (whole workspace or one venture); in Hebrew the steps and notes are shown in Hebrew. **Connect via OAuth** opens the provider's sign-in page in a new tab; after you approve there, come back and press **Refresh**. If the app's keys are not saved on the installation yet, the dialog says which two settings are missing. A connected card shows the Slack workspace, the mailbox or the Zoom account it is connected to, with **Sync** to check it and **Disconnect**. When the provider stops accepting the connection the card moves to **Requires Authentication** with a short reason; connect again to continue. Messages, mails, events and meetings prepared by an agent appear in **Approvals** and, once decided, under **Recent writes**.

**Social media (v4.27.0+):** Facebook, Instagram, Twitter/X, TikTok, YouTube, and LinkedIn now do
more than publish -- once connected, ErezAgent reads inbound comments, mentions, and replies
automatically, classifies them, and routes real leads, support questions, and product feedback
to the right place. No separate setup step: connecting the account is enough. Drafted replies
always go through the existing Approvals page before anything posts.

**Direct messages (v4.28.0+):** Facebook, Instagram, and Twitter/X can also read and reply to
direct messages, shown alongside comments in the Social Inbox screen (Workspace group). An
already-connected account needs to be reconnected once for this -- the new permission scopes
aren't granted retroactively. LinkedIn, TikTok, and YouTube don't offer a direct-message option
to connect.

**Builder tab (v4.50.0):** need a system that isn't already listed here? Define it yourself --
its address, how it authenticates, and the specific actions it supports -- without waiting on an
engineering release. A new connector starts as a draft and won't be used for anything real until
explicitly activated; Test runs a real connectivity check against it at any time.

**When to use it:** Connect a new account, check whether an existing connection has gone stale
(look for `needs_auth`), or reconnect one that's expired. A card note "Missing permission scope" means the account was connected without a permission ErezAgent needs; background reading of it pauses until you click **Reconnect** and grant access. If the account was connected for one venture, the note names that venture and Reconnect renews that connection (owners only); the Social Inbox header shows the same notes.

### AI Resources
**What it is:** The AI Resource Manager -- registers and monitors all AI providers (Anthropic, OpenAI, Google, Ollama, and as of v4.29.0 DeepSeek, xAI Grok, and Mistral) as resources with capability scores, availability status, and cost data. The routing engine uses this to select the best provider for each task. 7 tabs: My Resources, Subscriptions, MCP Gateway (v4.56.0), Capability Map (now with a real "Test a resolve()" explainability panel), Discovery (v4.29.0 -- newly detected/unverified models awaiting a "Promote to Active" review before they can be used), Effectiveness (v4.29.0 -- real 30-day usage/cost/pass-rate outcomes per model, honestly labeled `INSUFFICIENT_EVIDENCE` where a verified figure doesn't exist yet), and Usage & Cost.

**When to use it:** When adding a new AI provider key, troubleshooting why a specific model is not being used, reviewing a newly discovered model before trusting it with real work, checking whether a model is actually earning its cost, or letting an external MCP client like Claude Desktop call into your own agents' skills.

**Effectiveness tab and new models (v4.111.0).** The **Effectiveness** tab shows verified results by kind of work, model and venture: the number of verified results and tasks, the first-pass rate with its range (from 5 results), retries, escalations and the cost per verified result; it says "not enough data" instead of estimating, and a model's own opinion of its answer never counts. A new model that a provider lists is recorded, given one small test call and held for review as discovered, then verified or unverified; it is not used for work until the owner chooses **Promote to active**. Image creation uses the providers you have connected; video shows that no provider is configured yet.

As of v4.87.0, the model catalog's per-token prices were re-verified against vendor pages (for example Claude Fable 5.1 at 10/50 per 1M tokens, Opus 5.5 at 4/20, Opus 5 at 5/25, Sonnet 5 and 5.5 at 2/10, Haiku 4.5 at 1/5, Haiku 5.5 -- the fast tier since v4.90.0 -- at 0.10/0.50 up to a 100K-token prompt; Grok 4.7 and GPT-6.1 Sol are selectable; since v4.116.0 the OpenAI tiers are GPT-6 Luna, GPT-6.1 Terra and GPT-6.2 Sol), so cost figures on Usage & Cost use current rates; an owner's customized values are never overwritten.

As of v4.53.0, a registered custom MCP (Model Context Protocol) server's tools can actually be invoked by an agent -- every invocation is gated by the same approval flow as any other sensitive action, never auto-run.

**MCP tool policy (v4.107.0, owners):** an MCP server's card has a **Tool policy** editor. It lists the server's tools; a tool that only reads is marked "reads only" and is always allowed, and a tool that may change something has a checkbox. **Save policy** stores your choice ("Policy saved."). When the list is empty the editor says "The tool list is not known yet. Use Test to read it." For the built-in browser server the editor shows **Allowed sites** (one per line, https only) and the note that it only reads pages. The **Register MCP Server** dialog shows your plan's MCP server limit.

As of v4.56.0, the reverse direction is also real: the **MCP Gateway** tab lets you issue a credential an external MCP client (Claude Desktop, another agent) can use to call into ErezAgent itself. Each credential is bound to one of your existing agents and can do exactly what that agent's own skill permissions already allow -- pick a dedicated, low-privilege agent for this rather than reusing a powerful one. The credential's key is shown exactly once at creation; copy it immediately, it can't be retrieved again. Revoke a credential any time from the same tab.

As of v4.77.0 (card added v4.86.0), the Usage & Cost tab's **Provider Spend/Balance** card shows real spend or remaining balance per configured provider (Anthropic/OpenAI spend over the last 30 days, xAI's real prepaid balance, Gemini's own internal cost estimate), each labeled with an honest confidence level (balance / spend estimate / unavailable) and a real scope (install-wide for the three external-API lookups, tenant-scoped for Gemini's own estimate) -- never shown unless the corresponding Admin/Management key is actually configured.

### Workforce AI
**What it is:** AI workforce analytics -- agent cost allocation, utilization rates, and performance benchmarks across the full agent workforce.

**When to use it:** Monthly workforce review. Identify underutilized agents or agents generating disproportionate cost.

### Docs
**What it is:** The built-in documentation viewer, with search. Seventeen tabs for everyone: User Guide, UI Guide, Admin Guide, Deployment, Setup Checklist, Kubernetes Guide, Recovery Guide, Solution Guides, Overview, Release Notes, EULA, Commercial License, Privacy Policy, Data Handling, Security, Third-Party Notices and Trademark Notice. The Security tab describes how security reports are handled and how to report a security concern. The owner of a provider's own installation (the person who sees **Fleet**) also sees two more tabs: the MSP Guide and the Data Processing Agreement, a template a provider can adapt and sign with a customer whose installation it runs. Nobody else sees those two tabs, and a link to them inside another document is shown as plain text. A link from one document to another opens that document's tab. The Partner Agreement for companies that resell licenses, the MSP Guide and the data processing agreement template are published on https://erezagent.com/docs/, together with the other documents.

**When to use it:** When you need to reference documentation without leaving the application.

### Users

**Password confirmation (v4.91.0):** adding a user asks for your own password in the **Your password (to confirm)** field. The last active owner of a workspace cannot be demoted or deactivated, and an enrolled authenticator can be replaced only after it has been disabled.
**What it is:** User management -- add, remove, and manage user accounts and their roles (owner, operator, observer). As of v4.49.0, changing another user's role or resetting their password prompts a step-up confirmation modal asking for your own current password before the change is applied, and the reset-password form enforces the same 12-character minimum used everywhere else.

**Roles:** owner (full access, including approvals, agent execution and owner-only deletes/rotations), operator (daily work; no approvals except a step assigned to a business approver role they hold, and no agent execution), observer (read-only). Venture staff are invited from a venture's Staff panel, not here. The User Guide's Roles and Access section lists what each role can do.

**When to use it:** When adding team members or managing access control.

### Settings

**What it is:** User preferences -- notification settings, display options, API key configuration, and session management. As of v4.3.0, includes a Skill Creator Auto-Trigger toggle (off by default) that turns on the daily job proposing skill revisions/new skills on its own -- flips live, no restart needed. The Demo Management section is visible only on the platform owner's own instance (v4.8.0 -- previously gated only by the account-owner role, which every customer administering their own instance also holds; now correctly hidden from every customer deployment regardless of role). As of v4.7.0, a Voice Interaction section covers voice output, TTS provider and speed, Executive Conversation Mode's barge-in toggle, and its silence threshold. As of v4.52.0, the same section also has a Proactive Notifications toggle (off by default) that, while a voice session is active, speaks an urgent alert to you unprompted instead of waiting for you to ask; speech-to-text also auto-detects the spoken language instead of assuming English, and a voice command that resolves to "here's the page for that" navigates you there automatically.

**Installation > Reference figures (v5.1.0, instance administrator):** the dated figures the Israel-market skills use, each with its dates, its status (**In force**, **Published, not yet in force**, **Draft**, **Not published yet**), where it came from and its official source. New figures arrive once a day in a signed update; **Check for an update now** checks at once. **Enter a figure** records a figure with its official source address. When a signed update gives a different figure for the same dates, the entered figure stays in use until you choose **Keep the entered figure** or **Use the signed update**; **Stop using this entry** takes an entry back and keeps it for the record.

**Installation > Installation settings, New workspaces (v5.1.0):** the market a new workspace starts with, until its owner chooses one in **Platform Management > Localization**. Each venture can also have its own market in its settings.

**Appearance (v4.108.0):** **Light**, **Dark** or **System** (follow the device). The choice is applied at once, saved with your account and follows you to every device; Dark is the default. The same control is in the footer of the side menu. Customer pages and the staff invitation page keep their own dark look.

**Interface language (v4.109.0, Arabic since v4.116.0):** under Appearance, **Interface language** offers **Automatic** (your business language, then your browser), **English**, **עברית** and **العربية**. The choice is applied at once, saved with your account and follows you to every device. In Hebrew and Arabic the whole layout is mirrored: the menu is on the right and the side panel on the left, arrows, steps and sliding panels point the other way, notifications appear at the bottom left, and the arrow keys move along tabs in the direction you read. Dates, numbers and money follow the language (19.11.2026 and 1,234.50 in Hebrew; day-month-year with Western digits 0-9 in Arabic, where counts also take the correct Arabic word forms); the date and time fields you type into are the browser's own and follow your browser's language. Charts, code, identifiers, addresses and amounts stay left to right. The names and descriptions of the built-in agents, skills, connectors, add-ons and templates are shown in the chosen language; text you typed, and text an AI model wrote, is shown as written; the practice libraries, the guides on the Docs page and the legal documents stay in English. The setting is separate from **Language the assistant answers in** and **Language you speak** (Assistant section), which keep deciding what the assistant answers in and what the microphone listens for. Customer pages and the staff invitation page keep their own language choice and use the same Arabic terms.

**Assistant (v4.107.0):** each person's own settings. Fields: **Language the assistant answers in** (Automatic, English, עברית, العربية), **Language you speak** (Not set, English, עברית, العربية, More than one; a language the speech provider in use cannot handle is marked "Not available with the speech provider in use", and spoken notices in it are shown as text), **Time zone**, **Quiet hours** (start and end; "No quiet hours: you can be reached at any time." when empty), **What may interrupt you** (Off, Urgent only, Normal, Everything, each with a one-line explanation), **Focus until**, **Morning message at**, **Evening close at**, **Weekly review** (day and time; clear a time for none), and a **Channels** table with the rows In the app, Browser notifications, Mobile app, Telegram and E-mail and the columns **Use**, **Reaches you with** (Urgent only, Urgent and regular, Everything) and **In the morning message**. **Save** shows "Saved". The morning message, the evening close and the weekly review are messages you schedule, so they reach every channel you enabled with each setting of **What may interrupt you**, including the default Urgent only; Off, a channel you switched off and quiet hours still apply (v4.111.0). E-mail needs an e-mail provider set up by the administrator.

**Live voice conversation (v4.115.0, Voice Interaction):** an **On** / **Off** switch for the workspace with a short explanation; only the owner changes it, and other accounts read "The owner switches live voice conversation on or off for the workspace." When it is on, the web voice window has **Start live voice conversation** / **End live voice conversation** and shows "Live voice conversation: speak at any time"; when it cannot start it says "Live voice conversation is not available right now. Hold the microphone to talk, as before." In a browser without echo cancellation it says the microphone pauses while the assistant speaks.

**Reminder before a meeting (v4.115.0, inside Assistant):** **No reminder** or a number of minutes before (ten by default); the reminder carries the join link.

**Personal Google Calendar card (v4.115.0):** two switches, **Allow adding meetings** and **Allow finding people in my contacts**. Each opens Google once to confirm; until then the calendar stays read only and contacts are not read.

**Data (v4.115.0):** the **How long financial records are kept** card -- the period in days for the whole workspace, what is due for removal in the next 30 days with **Download first** (a ZIP with the original files), **Keep (hold)** per document and **Hold all records of this venture**, and, after a shorter period is saved, the date until which nothing is removed.

**WhatsApp (v4.121.0, owners; inside Assistant):** the workspace switch **Use WhatsApp for this workspace**, the assistant's number (when several are connected), the **WhatsApp Business account ID**, the daily limit of template notices with "sent in the last 24 hours", the template table (template, language, status) with **Set up WhatsApp** and **Refresh status**, and **Your WhatsApp number**: **Link my number** shows a one-time code, **Open WhatsApp with this message** and a QR code, then the six-digit number to type with **Confirm** or **Not mine, cancel**, and **Unlink my number**. The channel table of the page has a WhatsApp row.

**Telegram link card (v4.107.0, owners; inside Assistant):** **Connect Telegram** shows a one-time code with the instruction to send it to your bot in a private chat ("The code works once and expires after 10 minutes. The bot then answers with a number to type here."), and **New code**. After the bot received the code, the card shows where and when, the field **Number from the bot**, **Confirm** and **Not mine, cancel**. Once linked it shows "Linked to @name" and **Unlink Telegram**. If the installation used a chat set by the administrator, the card says so and offers **Stop using that chat**. The card follows your language.

**My own mailbox, calendar and files (v4.107.0; every owner, operator and observer account since v4.120.1):** the same card as the **Only me** section of the Connectors page. Your connections are grouped as **Mail**, **Calendar** and **Files**: Gmail, Outlook mail and Other mailbox (IMAP); Google Calendar and Outlook calendar; Google Drive and OneDrive. Each row says what the assistant can read, its state (**Connected as** your address, **Not connected**, **Reading only**, "Not set up on this installation", or "The connection expired or was refused. Reconnect it.") and the buttons **Connect**, **Reconnect** and **Disconnect**. With more than one connection of a kind, **In use** marks the one the assistant works with and **Use this one** changes it. A calendar row also offers **Allow adding meetings** and **Allow finding people in my contacts** to owners and operators. A note explains that reading also needs the consent to AI analysis, which the workspace owner grants under privacy. After **Disconnect** the card says what happened at the provider: Google confirms that the access was removed; for Microsoft the card tells you where to remove the permission in your Microsoft account; for a mailbox connected with a password, the stored sign-in details are deleted.

**What the assistant learned from your edits (v4.107.0):** the writing preferences proposed from your own edits, each waiting for approval, in use or revoked, with its evidence and **Revoke**. "Nothing learned yet." when empty.

**Browser tasks** (`/settings/browser`, owners only, v4.107.0): the on/off switch (with a note when the installation does not allow browser tasks), your browser profiles with their allowed sites, write-only saved secrets, "Sign in again" after a restore, a form for a new task (goal and steps), and the history of your tasks with their steps, the text they read, screenshots and a **Stop** button for a running task.

**Voice Profiles (v4.8.0+):** A new section lets you clone your own voice or pick a curated preset voice for ErezAgent to speak with, running entirely on your own hardware via [Voicebox](https://github.com/jamiepine/voicebox) -- a free, open-source, local voice server you run yourself (there's no bundled/managed version; point `VOICEBOX_API_URL` at your own instance, most simply your own Voicebox desktop app). To clone a voice, record or upload a short sample and type exactly what's said in it (the reference text) -- Voicebox uses that to condition the clone. To use a preset instead, just pick an engine and a voice, no recording needed. One profile is active at a time; that's the one ErezAgent speaks with when TTS Provider is set to Voicebox.

**OpenAI voice:** with OpenAI selected, speech-to-text uses `gpt-transcribe` and spoken replies use `gpt-realtime-2.1-mini`; if a model is not available to your key, the previous one is tried once. Spoken replies start playing while they are still being generated. ElevenLabs and Voicebox are unchanged.

**Arabic speech (v4.116.0):** OpenAI listens to and speaks Arabic, ElevenLabs speaks Arabic, and the local Voicebox understands Arabic but Arabic speech is not offered with it, because it depends on the engine of the voice profile. When the provider in use cannot speak Arabic, the voice card says **Arabic speech is not available with this provider**, and a spoken answer or notice in Arabic is given as text.

**Data & Privacy -- AI analysis of your documents (v4.88.0, owner only):** a card with the current status (GRANTED or NOT GRANTED, by whom and when), an *Analysis mode* choice -- **Redacted (default)** or **Local models only** -- and **Grant consent** / **Revoke consent** (granting asks you to confirm). It is off by default; Build My Business and AI reading of customer-document photos do nothing until it is granted. Features you start yourself on your own documents (requirements intake, contract analysis, knowledge generation, document ingest, mission extraction, writing style, meeting notes) keep working without it and always mask identifiers first (Israeli ID numbers, IBANs, payment cards, phone numbers, email addresses and secrets; names, other countries' ID formats and free-text addresses are not detected). Documents attached to a chat message are masked the same way, and a chat attachment is refused in Local models only mode. The same section has the contact export and erase tools, which now cover every table that holds personal data and can also match on a phone number; erasing asks you to confirm first and cannot be undone.

**Voice and local-only mode (v4.99.0):** with AI-analysis consent granted in Local models only mode, voice input works only through a local Voicebox service inside your own network and voice output likewise; otherwise the app shows the server's sentence and does not send audio or text to a cloud provider.

**External sourcing (v4.99.0, owner only):** the card after "AI analysis of your documents". An ON/OFF switch (off by default; turning it on asks for a confirmation that says what can leave the installation), **Cap per engagement (USD)**, **Monthly cap (USD)**, **Decision Lab threshold (USD)**, **Minimum engagements before history is shown**, **Save settings**, and **Before the first engagement**, a checklist in which each missing item says what to do next. For the two outside-spending business policies a button creates the draft and puts it to the owner; the owner approves it on Approvals. With both caps empty nothing can be reserved (one cap alone limits what it covers), and with an empty threshold every engagement needs a committed Decision Lab comparison first. Links go to Business Policies and Approvals. Other roles see the card read-only.

**Voice profiles (v4.100.0):** cloning a voice needs the speaker's agreement (a checkbox) and, like activating the workspace voice, is owner-only; operators can create a preset and activate a venture's voice. The wake word is off in Local models only mode and shows a notice that the browser may send the audio to its speech service. Revoking AI-analysis consent keeps a saved Local models only mode.

**Experts and review (v4.100.0, owner):** a card after External sourcing. **Experts** registers team members and named outside people (domains, including sales and customer success, optional credentials and jurisdictions you enter, ventures and projects they may see, sign-in access or owner-recorded answers; contact details are visible to the owner only), with **Invite**, **Resend**, **Revoke** and a one-time link with a copy button when e-mail is not set up. **Review policy** sets optional, recommended or required review per department, venture or project, with the triggers explained and a lifetime in days; it takes effect when you approve it on Approvals. **Before the first review** lists what is missing, and **Reviews** lists every review with its status, the document list, **Share with the reviewer login**, **Record a decision on their behalf** and **Waive the review**. Operators draft policies and request, refresh or cancel reviews; observers read status.

**License Agreement (v5.0.2):** placed after Platform License, and shown only to the system administrator of the installation. It shows the current version of the License Agreement, whether it is accepted, and every acceptance with **Document**, **Version**, **Accepted by** (the name typed in the installer, or the administrator's display name for an acceptance in the app; never an e-mail address), **Accepted on** and **How** (Installer, Web installer, Recovery on a new computer, Installation by a service provider, In the app). When the current version is not accepted, the system administrator sees a full-page **License Agreement for this installation** screen with **Read the License Agreement**, the box **I accept the License Agreement for this installation** and **Accept and continue**. **Read the License Agreement** opens the agreement on a page of its own; **Back to the acceptance** returns to the screen, and **Read this version on the website** opens the same version on https://erezagent.com/docs/eula/. Until the agreement is accepted, the system administrator can read everything, but changes they try to make are paused with "Accept the License Agreement for this installation first. Then you can make this change." Everyone else sees a notice at the top of every page ("The system administrator of this installation still needs to accept the License Agreement. You can keep working as usual.") and keeps working normally. The phone app shows the same screen to the administrator.

**License and installation (v4.120.0, instance administrator):** placed after Platform License. It shows **State** (Active, Ends soon, Grace period, Limited mode or No license installed), **Reason**, **Plan**, **Ends on**, **Installation ID**, **License server** (Connected or Not connected), **Last contact** (with the number of days since then), **Next check**, **Last check** (in words, for example "The license server could not be reached") and **Notices** from the vendor. **Check now** asks the license server at once and says whether anything changed. **Connect with a code** has a **Code from the customer portal** field and **Connect**; on an installation that runs on a license file it says the license is received online from then on. **Daily license check** is an On/Off switch; when `LICENSE_SYNC=off` is set it says the check is switched off in the configuration. **What a daily check sends** lists the installation ID, the license ID, the version, the time of the request, a request counter, a random value used once, the kind of request and, for a provider plan, the number of managed installations, with "No business data is sent." **Request a license file** (for an installation without internet): **Make the request** shows the request on one line with **Copy** and **Download as a file**, and what to do next in the customer portal. **Deactivate this installation**: **Deactivate...** asks you to type the last 8 characters of the installation ID, then **Deactivate this installation**. People who are not the instance administrator see the state and "The system administrator of this installation manages the license." The page can be opened directly at `/settings?section=licence`.

**Limited mode banner (v4.120.0):** while the license cannot be used, a banner at the top of every page reads "<product> is in limited mode" with the reason, what still works (sign in, read, search, export, back up and recover), what waits (new AI work, sends, automations, schedules and connectors), the next step, **Check now** and **Customer portal**. In the grace period it counts the days that everything keeps working. A refused action shows "This action waits because ..." with the reason.

**Platform License and trial (v4.89.0, updated v4.91.1 and v4.120.0):** the *Platform License* section shows the edition, status, expiry and limits of the installed license, or the trial and its days remaining. A licensed install never shows the trial screen. A trial banner appears from 14 days before the trial ends, and an installed license's banner from 30 days before it ends; the banner shows the days remaining with **Renew / Buy license** (opens the customer portal in a new tab), **Request license by email** (an email to the vendor with the machine fingerprint, the end date and the installation owner's name and email filled in) and **Enter license** (this section). It is amber at first and red from 3 days; **x** hides it for the rest of the day, it returns the next day, and it cannot be hidden at 1 day left or on the last day. When a trial has ended, a full-screen "Trial Expired" gate explains the steps (get a license, paste it, select **Activate License**), states that your data is kept untouched, shows the machine fingerprint with a **Copy** button, and has a field to paste a new license; an ended license shows the limited mode banner instead. The first-run trial screen states the 30-day length and that reminders start 14 days before the end. To install a license file, choose **Enter License Key**, paste the file and press **Activate**; a license that is unsigned, edited, expired or made for another installation is refused with a message and nothing changes. Installing a license is owner only. A license that is close to its end can be replaced from here too.

**Installation (v4.121.0, instance administrator):** two pages. **Installation settings** lists the settings of the whole installation in groups (Owner, E-mail, Voice, Local AI, Approvals, Spending, Retention, Recovery points, Security); each value shows whether it is saved on this page or comes from the installation file, the allowed range and the installation default, with **Use the installation default** and **Save changes**. Raising an approval threshold asks **Raise the approval threshold?** first. **Connection keys** lists the installation's keys in groups, each with a sentence that says where the provider shows the key; a saved key is never shown again and can be replaced or cleared.

**Your weather and voice (v4.121.0, inside Appearance):** **City for your weather** and **Voice of the assistant**, saved to your account; empty uses the installation's standard city and voice.

**Branding (v4.120.0, instance administrator):** placed after License and installation. Fields **Name**, **Short name**, **E-mail sender name**, an accent color for the light and for the dark appearance (a color picker and a `#rrggbb` field each), a live preview of each appearance with the two readability checks, **Logo**, **Logo for the dark appearance** and **Icon** with upload and remove, the "Powered by" switch for customer pages, and since v4.121.0 **Contact e-mail for licenses** and **Renewal page**; **Save branding** and **Back to the standard look** (after a confirmation). Without white label in the license the section says that branding is not part of your current plan, the fields are read only, and removing a picture and the reset still work.

**System Updates (updated v4.113.0 and v4.120.0):** shows the version you run and the result of the last check of the release information the vendor signs (read from `license.erezagent.com` and used only when its signature checks out; a version the vendor withdrew is never offered): **up to date**, **update available** (with the version and its release notes), **not checked yet**, or **The update check could not be completed** with the reason in plain words (no release found, the release service limiting requests, no answer in time, the server cannot reach the internet or a proxy is in the way, or an answer that could not be read). The check runs by itself every 6 hours and the refresh button (**Check for updates now**) runs it at once. A failed check never hides the last good result, and a version that is not newer than the one you run is never offered. When an update is available the card shows the upgrade command for **Linux and macOS** (`bash installer/upgrade.sh <version>`) and for **Windows** (`.\installer\upgrade.ps1 <version>`) to run in the install folder, or you start the web installer again and choose **Upgrade**. Since v4.119.0 a line under the commands says where to run the Windows one: in PowerShell as administrator, from the folder of the new release you downloaded (ErezAgent on Windows runs inside WSL 2); an installation that runs on Docker Desktop is updated from its own install folder. The command takes a backup first, applies the database changes and goes back to the current version if a step fails, so use it instead of pulling images by hand.

**System Updates on an installation with several workspaces (v4.114.0):** **Check for updates now** is offered only to the installation's administrator (at most six checks an hour); people of the other workspaces see whether an update exists and the version numbers, without the release notes or the upgrade commands. When the release information cannot be read, the card says so and that ErezAgent keeps working normally.

**Two-step sign-in (v4.114.0):** a card with the state (**Two-step sign-in is on** or **off**) and, when it is on, **Backup codes left: N** (a note asks for a new set when few are left). **Turn on** shows a QR code to scan with an authenticator app, the key to type instead, a **6-digit code** field and **Your password**, then **Confirm**. The next screen, **Your backup codes**, shows ten codes once with **Download as a text file** and **I saved these codes**. **Create new backup codes** and **Turn off** each ask for your password and a code from the app; the old codes stop working, and turning it on or off signs out your other sessions. When your workspace asks for it, the card says "Your workspace asks for two-step sign-in, so it stays on." and **Turn off** is not offered. Owners also see **Who must use two-step sign-in** with four choices (**Venture staff**, **Operators, observers and provider staff**, **Owners**, **Everyone**), and each change is recorded in the audit log. Venture staff open the same page from **Two-step sign-in** in their menu. On the sign-in page the code step has **Use a backup code instead** (and back, **Use a code from the app instead**); a person the requirement covers who has not set it up sees **Set up two-step sign-in** right after the password.

**Phone app (v4.114.0):** one card in the Mobile App section with two steps. **Step 1: Install the app** shows a QR code with the address of the Android app this server offers (`/app/erezagent.apk`), a **Download the app** link, the **Version**, the **File size** and the **SHA-256** of the file, and how to allow the install on Android (the browser asks once for permission to install apps from this source). When the installation does not include the app, the step says "The phone app is not included in this installation yet." and that it arrives with an update. "iPhone: not available yet." is shown in both cases. **Step 2: Connect the app to this server** shows the **Server address**, which you can edit, **Save** and **Copy**, and since 5.3.0 a QR code with the connect link and the link itself with **Copy link**: scanned with the phone's camera, it opens the app, which asks **Connect to** the address before the sign-in. The link holds only the server address. For an address that is not HTTPS no code or link is shown, only a note, because the app connects over HTTPS only. Below the card stay the network note, **Registered devices** and the test notification. **Partner phone app (v4.120.0, instance administrator, when the license includes it):** two file fields (the app `erezagent.apk` and its description `erezagent.json`) and **Check and upload**; after the upload the card shows the partner app's package id, version, size and SHA-256, and **Back to the standard app** removes it. Without the add-on the card says so and keeps an uploaded app for later.

**Provider / Managed Service (v4.94.0, owner only):** placed after System Updates. Not connected: an *Enrollment string* box, the lists **Shared with the provider** and **Never shared**, a consent checkbox and **Connect** (disabled until the string is entered and the box is ticked; for anyone but the owner the controls are disabled with an "Owner role required" note). Connected: the state (Connected, Paused, or "Connected, last reports failed"), Provider, Managed-install ID, Package, Last report accepted, Last attempt, Support contact, Connected since, a notice when a newer version is available (with a Release notes link), **Show what is reported** (the last report sent as JSON and a preview of the next one), **Pause reporting** / **Resume reporting**, **Disconnect** (asks you to confirm) and the list **Notices from your provider**, each with the answers I will update, Remind me later, Request assistance and Request professional services. A strip "Message from your provider" with a **View and answer** link appears under the other banners for the owner while a notice is unanswered; **x** hides it until a new notice arrives. All notice text is shown as plain text.

**Plan & Billing (v4.51.0, updated v4.89.0, v4.107.0 and v4.107.1):** this install's plan, limits and billing. Since v4.107.0 the usage bars also show routines switched on, browser tasks this month and MCP servers, and an **Assistant limits of your plan** box (in your interface language) shows whether the Canva connector is included, what every plan includes and the add-ons that raise these limits. Routines, Browser tasks, the Register MCP Server dialog and the Canva card show the same limit where it applies, with a link back to Plan & Billing. What it shows depends on what governs the install, shown as a badge:
- **Platform owner instance - everything enabled** -- the platform owner's own install: every limit is unlimited and every feature is on. Capacity bars only.
- **Licensed install** -- the plan, status, expiry and time left from the installed license, read-only. Capacity comes from the license file, so there is nothing to buy or cancel here; a note says your vendor provides an updated license for more capacity, and add-ons for licensed installs are provided by your vendor through an updated license.
- **Subscription** -- the plan with its status, a billing-term switch (monthly, annual, lifetime), plan cards to upgrade or downgrade with proration shown before you confirm, add-ons, a promo-code redeem and apply flow, and **Cancel Subscription** (at the end of the current period; you keep full access until then). Only an owner sees the controls. An add-on starts as **PENDING PAYMENT** and is not counted until its payment is recorded. A line shows the **billing method** in force (Metering, Stripe, PayPal, Rapyd or Pelecard) with a link to Billing Setup. A collapsed **Advanced: Contract Overrides & Value Share** panel records negotiated Enterprise/Provider terms and value-share contracts agreed directly with the platform owner. On the platform owner's installation a **Workspace** list in the panel chooses whose overrides are shown and changed. A new override can set the five capacity limits (empty keeps the plan's limit, a whole number replaces it, "unlimited" removes it); **Attach** applies an override's limits to the subscription and **Detach** removes it (owner only). An unpaid subscription shows **GRACE PERIOD** with the date it is suspended; once suspended it shows that the plan's limits no longer apply and that a confirmed payment restores it.
- **Trial** -- the days remaining, a note to install a license to continue, and the **Renew / Buy license** and **Request license by email** links.
- **No active plan** -- a note to install a license or start a trial. A subscription that is no longer active names the vendor contact to renew with, with the same two links.

**Usage bars** show live consumption against each limit: Ventures, Active projects, Active users, Client workspaces and Staff seats; a limit that is not set shows "Unlimited" with no bar. **Usage this period** lists AI tokens, AI cost, actions and agent runs for the month. **Billing History** lists the install's plan invoices with number, date, status and total; statements, invoice drafts and payments live in Revenue Center > Billing. Documents are usage statements and invoice drafts, not tax invoices. All actions apply to this install's own plan only.

**Country, shekels and VAT at checkout (v4.107.1):** three additions on the Subscription view.
- **Country selector** -- buying a plan, moving to a larger plan and buying an add-on each ask for your country. Israel is suggested when the workspace is in Hebrew or the computer is set to Israel time; the country is always shown and you can change it. Israel shows and charges the price in shekels with Israeli VAT; any other country shows and charges US dollars without Israeli VAT. A subscription keeps the currency of its first payment, so later plan changes, add-ons and renewals stay in that currency.
- **Review before payment** -- before you are sent to the payment page you see the price, the VAT line, the total and its one-line form (for example "₪359 + VAT 18% = ₪423.62"), with the exchange rate that was used and its date. If the total changed since you saw it, the new total is shown and you confirm again. If the provider in use cannot take a shekel payment for a plan, a short message says so and you can choose another provider.
- **Billing History** -- each line shows the amount in the currency that was charged, with "incl. VAT" and the rate when VAT was part of it.

**When to use it:** Initial setup and when your preferences change.

---

## The phone app (redesigned in v4.114.0)

**What it is:** the ErezAgent app for Android, installed from Settings, **Mobile App**, in English, Hebrew or Arabic (both right to left). Five tabs: **Today**, **Chat**, **Voice** (the orb in the center), **Approvals** and **More**. The header shows "Live" while changes arrive live; without a connection a banner says so and shows what was loaded and when. A new notice while the app is open is a quiet line at the top.

- **Since 5.3.0:** a venture selector (one venture or **All ventures**) at the top of the business screens -- Approvals, Missions, Notices, Ventures, Dashboards, Live operations and Customers -- kept after a restart and never applied to personal pages; **Light**, **Dark** or **System** under Settings > Appearance (the account's choice, shared with the web app); text up to 200% of the phone's size; on a tablet or a phone held sideways, a list and its detail side by side; one set of states on every screen (loading, offline with the time it was loaded, an error with **Try again**, empty).
- **Sign in:** **Server address** (`https://` only), username and password, then for an account with two-step sign-in the 6-digit code, with **Use a backup code instead**. A person whom the workspace asks for two-step sign-in and who has not set it up goes through **Set up two-step sign-in** (open the authenticator app or type the key, one code, the password, then the backup codes shown once). With two-step sign-in and a screen lock on the phone, the app opens with the fingerprint or the screen lock and locks again after five minutes without use. Screenshots are blocked while signed in.
- **Today (5.3.0):** first the decisions (approvals waiting, urgent notices, website requests), then the pinned cards (up to 12; **Edit** opens **Choose what Today shows**: add, move and remove cards and choose **Put first**: **Business**, **Balanced** or **My day**), **What changed since you last looked** (up to six items) and, for the owner, **Your own finances** ("Only you see this."). A figure with nothing recorded reads "Not available yet" with the reason. An older server keeps the earlier Today with one line asking to update.
- **Today (earlier parts):** what needs you (since v4.120.0 the items of the Attention Feed, urgent first with a red dot, others with an amber one; a tap opens the item's screen, and an item settled elsewhere leaves by itself), the next meeting or reminder with a countdown, your day in time order (your own calendar, the workspace's appointments, reminders, tasks, commitments, and since v4.116.1 the business tasks assigned to you with overdue ones marked), Business Pulse and, for owners, the money counts. **+** opens quick capture: type or hold the microphone, choose **Reminder**, **Task**, **Commitment**, **Decision** or **Note**, check what will be saved, **Save**. Focus: 30 minutes, 1 hour or until tomorrow morning.
- **Chat:** the conversation in your persona's name with the steps of each request, a mission it opened and an approval card it waits for (decided with the same confirm sheet as the Approvals tab); the list of earlier conversations; **Not what I meant** and, since 5.3.0, **Report this answer** (harmful or offensive, wrong, other, optional note) on a long press or the flag under an answer, also in the voice transcript and an agent's or mission's conversation; the owner reads **Reported answers** from the conversations sheet; the microphone beside the box puts your words in it to check before **Send**; the attach button asks first where a document goes (**Workspace documents**, a venture or **Only me**).
- **Voice:** the orb with **Start**, **Interrupt**, **Mute** and **Brief me**; changes are read back and wait for **Yes**. A long press on the tab opens quick capture already listening. With live voice conversation on (v4.115.0), a "Live voice conversation" line shows under the orb and you can interrupt by talking; it is turned off for yourself under More > Settings.
- **Meetings (v4.115.0):** Today and Meetings have **New meeting** (say or type the meeting in your own words; it is read back, and since v4.116.1 an owner's spoken yes books it, while a typed request waits for approval; a cancel or a new time that needs approval says that it waits) and a **Join** button on each Google Meet meeting. Meetings also holds the personal Google Calendar switches, including **Allow finding people in my contacts**, and an appointment shows its transcript state.
- **Approvals -- the Action Center (5.3.0):** four groups, **Requires immediate attention**, **Waiting for your decision**, **Prepared for you** and **Waiting for others**, each with **Show everything**; a decided request carries one chip (Waiting, Approved, Running, Done, Failed, Outcome unknown, Rejected, Expired, Cancelled); a swipe opens the decision sheet where the phone may decide, otherwise "Decide in the web app"; with a venture chosen, "N more waiting outside this venture". Notices filter by urgency and dismiss by swipe with **Undo** for five seconds.
- **Approvals (each request):** what waits for you and what was decided recently, with the risk, who asked and when. **Approve** and **Reject** open the confirm sheet; high and critical requests ask for the fingerprint first; "This request changed" when it changed after you opened it. Web-only requests show only **Review**. **Edit an e-mail (v4.120.0):** a waiting e-mail shows **To**, **From**, the subject and the text; **Edit** opens the subject and text with a character count, **Save** gives a new check code, and the changes are listed newest first with the text before and after on request. Edit and Save are off without a connection.
- **More:** who is signed in and whether focus is on; **My day** (Reminders, Tasks, Meetings, Commitments, Waiting for, Decisions, Goals, Routines, Evening close, Weekly review); **Business** (Missions, Agents, Ventures, Dashboards, Notices, System health for the owner, Prepared for you for owners and operators), then **Videos** (since v4.118.0: the four getting-started videos, inside the app, so they play without a connection; in Hebrew and Arabic a note says they are in English) and **Settings**. Since v4.120.0 also **Board reviews** (why the Board met, its recommendations; the owner chooses **Accept**, **Defer** or **Dismiss**; a review the system closed says why), **Security findings** (open and all, with where, what and what to do; resolving is done in the web app) and **Customers** (segments **Customers**, **Leads** and **Cases**; a customer shows contacts, open items, the timeline and **Prepare a brief**; a lead has **Reply**, which drafts an e-mail for your approval).
- **More since 5.3.0:** categories **My day**, **Work**, **Business**, **Assurance** and **App**; up to six favorites at the top (long press a tile); **Search** over pages and the missions, agents, ventures, customers, leads and approvals loaded on the phone. **Workforce** (tabs **Live** and **Agents**; a stuck item says what it waits for; give work to a department); an agent's page with **Talk**, **Give work** and why its model was chosen; **Missions** with state filters and search, and a mission with **Overview**, **Steps**, **Evidence**, **Costs** and **Conversation**, **Pause** and **Resume** for the owner; **Money** (revenue, pipeline, AI spend, the three savings figures never added together, personal finances for the owner); **Recovery** for the owner (Protected, At risk or Not protected, read only). **Customers > Leads > Website requests** with form filters; a request shows the visitor's message, the landing page and its stage (new, replied, meeting booked, closed), a reply you write or ask to draft, a preview, **Send for approval**, status, notes, next step and **Book a meeting** (free times for 14 days; the invitation waits for approval).
- **Settings:** **Appearance** (Light, Dark, System; since 5.3.0), **Languages** (Phone app language, Language the assistant answers in, Language you speak), **Security** (two-step sign-in: set up, new backup codes, turn off), **Notifications** (What a notification says, Details on the lock screen, Where to reach me), **Voice conversation** (Keep the conversation going when the screen is off, and its time limit), **Your phones**, **Server** (Change the address, which signs you out first), **About** and **Sign Out**.
- **Notifications:** four kinds in Android's settings (Approvals, Reminders, Your day, Updates). A reminder or commitment has **Done**, **In 30 minutes** and **Tomorrow morning**; an approval has **Review** and, where allowed on the phone, **Approve** and **Reject**. Each button opens the app, which checks the lock before it acts.
- **Shortcuts, widgets and tile:** a long press on the app icon offers **Talk**, **Capture**, **Action Center**, **Search** and your first favorite; three widgets -- the counts widget (approvals waiting, items due today), **Business glance** (approvals, blocked missions, urgent notices) and **Quick actions** (Talk, Capture, Action Center) -- show numbers only in your appearance, or a dash when signed out, locked or unknown; the **Talk** tile in Quick Settings opens the Voice tab.
- **Notifications since 5.3.0:** an approved action that failed or whose outcome is not known (to the approver), a blocked mission (owners and operators) and a website request (naming its kind, with **Review** and **Reply**).
- **Venture staff** see **My Work**, **Records**, **Calendar** and **More** (Tasks, Documents, Incidents, Dashboard, Settings), only for their own ventures and as their role allows; there is no chat, voice or approvals for staff.

---

## Customer pages your customers open (v4.107.0)

**What they are:** the public pages of a venture, opened without an account. They share one design (your color, logo and name in the header; the form or the case on a card below), scroll on every screen size, follow light and dark mode, and have a language selector for English, Hebrew and Arabic.

- **Support page** (`/support/your-venture`): a request form. After sending, the customer sees the request's reference (for example ER-7K4M2Q) and can follow the case and reply after confirming their e-mail with a one-click link.
- **Booking page** (`/book/your-venture`): three steps (choose a meeting, pick a day and time, enter details) and a confirmation. Only real free times are offered, in the visitor's time zone; a full day offers the next day with room. With no meeting type open yet, the page says so and offers to send a message.
- **Document page**: opened from the secure link in a document request. Lists what is asked for, accepts uploads and shows the reason when a document was not accepted.
- **Customer record page**: opened from a record's own link; shows the fields and actions configured for that record type.
- **Footer:** your privacy policy and terms of use links, when you set them in Ventures, Customer pages, Name, logo and color.

**Since v4.121.0** the customer pages have a new design, the booking page shows the venture's name, and when the venture's calendar cannot be checked the booking page says that online booking is paused and offers to send a message.

**Staff and reviewer pages** (the staff invitation and the reviewer pages) use the same light look and are in English.

---

## Reviewer pages (v4.100.0)

**What they are:** the pages an invited outside expert uses at `/expert-reviewer`: accept the invitation (password, then a required authenticator code), sign in with password and authenticator code, see the reviews shared with them, read the package, the owner's questions and the shared documents as plain text or an image, and record one of four decisions. The pages follow the reviewer's own appearance (Light, Dark or System, chosen in the page header and saved with the reviewer's account; v4.108.0) and own interface language (English, Hebrew or Arabic with the small language menu in the page header; v4.109.0, Arabic since v4.116.0). They are read-only, offer no download button and no navigation into the rest of the company, show a notice when the two-hour session ends, and record every view. The owner invites and revokes from Settings -> Experts and review.

**A reporting-period package (v4.110.0).** For an accountant's package the page also lists the package's documents by reference (such as doc-0001-f1); choosing one opens it in the page, one at a time, with no download. Names and tax numbers stay hidden until the owner has acknowledged them for that package version.


---

## Accessibility (v4.55.0)

**Phase 2 of an ongoing effort.** Phase 1 covered global navigation, Command Center, and
Approval Center. Phase 2 adds: 21 of the app's 53 modal dialogs (up from 5; the remainder were completed in v4.57.0), the Right Context
Panel (visible on almost every screen), the shared chat history panel, the Executive Office chat
transcript, the Governance trigger toggles, every data table's column headers, and a baseline
screen-reader label on every chart. Later releases extended it further -- see Known limitations below for exactly what's still open.

**Keyboard navigation:** every dialog, drawer, and popover from Phase 1, plus (Phase 2) the
Licensing modals, Users password-reset/step-up-auth dialogs, Backup restore/DR-secrets dialogs,
the Connector "Connect" dialog, the Voice Profile creation dialog, the Capability Engine
activation/configuration dialogs, the Mission Solution panel, the Protected Asset Passport panel,
and the Voice Assistant panel -- all trap focus while open, close on Escape, and return focus to
whatever you had focused before you opened them. A "Skip to main content" link is the first
focusable element on every page. Real landmarks (navigation, main content, distinct panel
regions) let a screen-reader or keyboard user jump directly to a section instead of tabbing
through everything above it.

**Settings -> Accessibility:** larger text (root-level scale, not per-component), high contrast,
reduced motion (covers every animation in the app through one switch, not a per-component
setting), and a more visible keyboard-focus outline. Reduced motion also automatically follows
your OS's own "reduce motion" preference even before you touch this toggle.

**Screen readers:** the Command Center's pending-approval count is announced as it changes (only
that count, not the full live event feed); the Right Context Panel announces the latest live
event the same restrained way; the shared chat history and the Executive Office chat transcript
announce new messages as they arrive; approval risk level, the CEO Snapshot health status, and
the Governance trigger on/off state are all shown as text or a real switch control, never color
alone; every data table's column headers are marked up for screen readers; every chart carries a
real, specific description of what it shows.

**Text contrast (v4.99.0):** the text colors written in the interface (Tailwind text classes and `color:` styles, including both branches of a conditional such as an active and an inactive tab) meet the WCAG AA contrast ratio (4.5:1) against the dark background and against a raised card, and, since v4.108.0, against the light appearance's surfaces too, and a permanent test checks them in both appearances. The test leaves out placeholders, disabled controls, icons, black text on bright buttons, and colors kept in shared lookup tables and applied later by name (status dots and badges), so those are reviewed by hand. Owner-only buttons are shown disabled with the reason "Owner role required" instead of failing after the click, and the sidebar highlights exactly one item when two entries share a path.

**Known limitations right now:** all 53 modal dialogs trap focus and close on Escape (completed in
v4.57.0), and accessibility lint rules are now enforced on 20+ additional pages and components
(v4.87.0); charts have a baseline spoken description but not yet a full accessible-data-table
alternative; some screens haven't had a full manual accessibility pass yet; there's no full translation/i18n layer (the existing localization covers business
number/date/currency formatting, not UI text); complex visualizations (the 2D/3D Agent Network
graph in particular) don't yet have a non-visual equivalent.

---

## Quick Reference: Where do I go to...

| I want to... | Go to... |
|---|---|
| Complete initial setup | Getting Started -> Setup Wizard (a Core screen), or the Start here panel |
| Turn a goal into a checked brief and a Board review | Goal brief (from Start here or Executive Office) |
| Choose how payments are collected, or enter gateway keys | Platform Management -> Billing Setup tab |
| See usage, statements, invoice drafts and payments | Revenue Center -> Billing tab |
| Check my plan, limits or license | Settings -> Platform License and Plan & Billing |
| Have ErezAgent build my business system from my documents | Build My Business -> Sources |
| Ask how my business runs, or change how it runs | Build My Business -> Operate and explain, or Executive Office |
| See what changed outside the business model | Build My Business -> History -> Drift |
| Allow or stop AI reading of my documents | Settings -> Data & Privacy |
| Connect to, pause or leave a managed-service provider | Settings -> Provider / Managed Service |
| Register experts, set a review policy, invite an outside reviewer | Settings -> Experts and review (owner) |
| Allow a mailbox for invoices and receipts, check the documents found, see savings | Executive Office -> Personal Finances |
| Prepare a business's period for the accountant | Finance Department -> Accounting & CPA Readiness |
| Set how long financial records are kept | Settings -> Data -> How long financial records are kept |
| Download documents before they are removed, or hold them | Settings -> Data -> How long financial records are kept -> Download first / Keep (hold) |
| See why a practice was chosen, complete or waive a required step | Mission Control -> Practice |
| See how well a practice works, or write a practice pack | Department Evolution -> Practice |
| Define what a staff member can see and do | Ventures -> Staff -> Roles |
| See or restore an earlier workflow version | Workflows -> workflow details -> Versions |
| Start the day with a briefing | Executive Office |
| Set a reminder, snooze it or keep a decision journal | Executive Office -> Personal Tasks, or say it in chat |
| See my day | Executive Office -> Morning Briefing -> Today |
| Choose quiet hours, channels and the times of my daily messages | Settings -> Assistant |
| Link or unlink my Telegram chat | Settings -> Assistant -> Telegram |
| Connect my own mailbox, calendar and files (Google, Outlook, OneDrive or another mailbox) | Connectors -> Only me, or Settings -> My own mailbox, calendar and files |
| Switch a routine on, pause it or see its runs | Executive Office -> Morning Briefing -> Routines |
| Let internal drafts run without asking | Autonomy Score -> Autonomy for internal work |
| Decide who sees memories saved before v4.107.0 | Memory & Vault -> Privacy review (owner) |
| Run steps on a website that has no connection | Settings -> Browser tasks (owner) |
| Choose which tools of an MCP server may change things | AI Resources -> the server's Tool policy |
| Set privacy and terms links, or automatic support replies | Ventures -> Customer pages |
| Ask the board a strategic question | Executive Office -- type goal in input |
| Approve a pending agent action (owner only) | Action Center or Approvals |
| See what agents are doing right now | Command Center |
| Start a new mission or project | Launch Center |
| Monitor an ongoing mission | Mission Control |
| Pause, resume, cancel, or replan a mission (pause, resume, cancel and delete are owner-only) | Mission Control -- card actions |
| Chat directly with an agent | Conversations -> Agent Chat tab |
| Review past conversations | Conversations -> Conversations tab |
| Give ErezAgent or an agent a real name/voice | Persona Management |
| Add a new connector (Gmail, GitHub, etc.) | Connectors -> Credentials tab |
| See all active connectors | Connectors -> Credentials tab |
| Add a new AI provider (OpenAI key, etc.) | AI Resources |
| Check system health | System Health -> System Health tab |
| Verify setup is correct | System Health -> Diagnostics tab |
| Review security findings | Security Assurance -> Security Alerts tab |
| Check Bandit / CVE scan results | Security Assurance -> Assurance tab |
| Issue a license to a customer | Licensing Department -> Platform Licenses tab |
| Rotate the license signing key | Licensing Department -> Platform Licenses -> Signing key |
| See my own license status | Platform Management -> Licensing tab |
| Find out why costs are rising | Token & ROI, AI Spend Intelligence, FinOps |
| Review agent trust scores | Decision Intelligence |
| Check if backups are working | Backup Center |
| See everything I own across tasks and approvals | My Work |
| See which records are stalled or piling up | Operational Dashboard |
| Record a baseline or after value, or see whether a constraint is demonstrated | Operational Dashboard -> Operations practice |
| Plan a validation or record a delivery made outside the platform | Product Dept -> open an opportunity -> Practice readiness |
| See whether a project's quality checks passed on the current code | Product Assurance -> Readiness |
| Record what a buyer said as evidence for a deal | Revenue Dept -> Deal readiness -> Record evidence |
| Open a file a customer submitted | Document Review -> View file |
| Download a file stored on a business record | Business Records -> open record -> Download |
| Sell a venture's own products or process refunds | Venture Commerce |
| Merge duplicate customers | CRM Workspace -> duplicates / Merge |
| Invite or revoke venture staff | Ventures -> Staff |
| See the full audit trail | Audit Log -> Audit Log tab |
| Add a new capability or tool | Capability Engine -> Capability Registry -> Add Capability (integrations: Connectors tab) |
| See the ways to close a capability gap | Capability Engine -> Connectors -> Capability Gaps -> Ways to close this gap |
| Get outside help for work ErezAgent cannot do | Capability Engine -> a gap -> Source outside help, then the External work tab |
| Allow outside sourcing and set spending caps | Settings -> External sourcing |
| See or change the rules for prices, SLA credits and outside spending | Business Policies |
| Retry an approval that was granted but not applied | Approvals -> Approved, not applied |
| Browse installed capabilities | Capability Engine -> Capability Registry tab |
| Create a new workflow | Workflows -> AI Planner tab |
| Monitor running workflows | Workflows -> click a workflow (run history) |
| Review event history (list) | Chronicle -> Chronicle tab |
| Visualize event history (timeline) | Chronicle -> Timeline tab |
| See who's actively working right now | Command Center -- the 3D Brain (pulsing hubs = active mission) |
| Focus the dashboard on one venture | Sidebar Venture Switcher, or Ventures -> Drill In |
| Check a department's AI spend/budget | Custom Departments |
| Manage which agents are in a cost center | Custom Departments -> expand a card |
| Connect a Twitch channel | Connectors -> Credentials tab -> Twitch |
| Scan for revenue opportunities | Opportunity Radar |
| Track goal progress | Objective Center |
| Set up autonomous behavior | Autonomous Rules |
| See what changed and what needs you across the business | Executive Office -> Business Pulse |
| Check one venture's daily health score | Executive Office -> Business Pulse -> venture Health tile |
| See the one next step toward first real value | Start here panel (Executive Office and Command Center) |
| Define how a venture/department/agent should operate | Operating Doctrine |
| Manage customer health | Customer Success |
| Delete a customer record (owner only; mark a customer churned instead when they left) | Customer Intelligence -> Customer 360 header |
| Set when a deal is complex or a customer strategic (owner) | Sales Department -> Account practice thresholds |
| Review vendor contracts | Contract Intelligence |
| Invoke, evaluate, or regression-test a skill | Skills Registry -> expand a skill |
| Propose a brand-new skill | Skills Registry -> Propose New Skill |

---

*(c) 2026 Erez Rozenbaum. All Rights Reserved.*
