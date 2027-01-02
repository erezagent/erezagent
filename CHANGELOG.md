# Changelog

All notable changes to ErezAgent are documented in this file.

Format: [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
Versioning: [Semantic Versioning](https://semver.org/spec/v2.0.0.html)

```text
MAJOR version   a change that needs planning before you upgrade
MINOR version   new capabilities
PATCH version   corrections and small improvements
```

---

## [v5.3.0] -- 2027-01-01

### Added

- **Today on the phone opens with your business.** The first thing you see is what needs a decision -- approvals waiting, urgent notices and new website requests -- then the figures you pinned, then your day. Pin up to 12 cards (health, missions, agents, revenue, pipeline, AI spend, savings, customers and more), put them in your order, and choose whether Today leans to the business, to your own day or to both. **What changed since you last looked** lists up to six changes since you last left Today. A figure that has nothing recorded yet reads "Not available yet" with the reason, never zero. Your layout is kept with your account.
- **Choose a venture once.** A venture selector at the top of the business screens (Approvals, Missions, Notices, Ventures, Dashboards, Live operations and Customers) shows only the chosen venture, or **All ventures**, and the choice is kept after the app restarts. Your personal pages are never filtered by venture.
- **The Action Center.** The Approvals tab now groups everything in four parts: **Requires immediate attention** (urgent notices, and approved actions that failed or whose outcome is not known), **Waiting for your decision**, **Prepared for you** and **Waiting for others**. A decided request shows where it stands now: Approved, Running, Done, Failed, Outcome unknown, Rejected, Expired or Cancelled. Where a request may be decided on the phone, swipe it to open the decision sheet; nothing is decided by the swipe alone. Notices can be dismissed with a swipe and brought back with **Undo** for five seconds.
- **Website requests and demo bookings on the phone.** A new demo request, early access request, partnership request or license request from your website sends a phone notification that names the kind of request, with **Review** and **Reply**. **Customers > Leads > Website requests** lists them with the visitor's message, the page they came from and where each one stands: new, replied, meeting booked or closed. On a request, write the reply yourself or ask for a draft in the visitor's language (the plain draft prepared when no AI model is available, and the unsubscribe line under the reply, are in that language too), edit it, preview it and send it for approval: it goes out only after you approve it. Change the status, notes and next step, and book a meeting from the venture's free times; the invitation waits for its own approval. A repeat request from the same address within a day is kept on the same lead with its newest message and does not notify you again.
- **Workforce and missions.** **More > Workforce** shows your agents live and by department, with what a stuck item waits for. On an agent's page, **Talk** opens a conversation with that agent and **Give work** hands it a task; you can also give work to a whole department. The agent's page shows why its model was chosen. A mission opens on its own workspace: overview, steps, evidence, costs and conversation, and you can add an instruction. The owner can pause and resume a mission from the phone after confirming with the phone's screen lock.
- **Money.** A Money page shows revenue, pipeline, AI spend and savings. Estimated, projected and verified savings are shown separately and never added together. For the owner, personal finances appear in a separate card when the plan includes Financial Administration.
- **Recovery status on the phone.** The owner can see whether the business is protected, the last off-device copy and the last restore test. Changes are still made in the web app.
- **Report this answer.** Any AI answer in chat, voice or a conversation with an agent or mission can be reported with a long press: harmful or offensive, wrong, or other, with an optional note. The report stays on your own installation, and the workspace owner reads the reported answers on the phone, from the conversations list of the Chat tab.
- **Light, dark or system on the phone.** Choose the appearance in the phone's Settings; it is the same choice as in the web app and follows you between devices. A partner's colors and logo are used in both appearances.
- **Connect the phone by scanning a code.** In the web app, **Settings > Mobile App** shows a code and a connect link: scan it with the phone's camera after installing the app, confirm the server address and sign in. This works whether the app is already open or not. The link carries only the server address, never a password or a code.
- **Widgets, a Quick Settings tile and more shortcuts.** Two new widgets, **Business glance** (approvals, blocked missions and urgent notices) and **Quick actions** (Talk, Capture, Action Center), join the counts widget. They show numbers only and a dash when the app is locked or signed out. A **Talk** tile in Quick Settings opens the Voice tab. A long press on the app icon now also offers **Search** and your first favorite page.
- **Favorites and search.** More is arranged in categories, with up to six favorite pages at the top (a long press on a tile adds or removes it). **Search** finds pages, missions, agents, ventures, customers, leads and approvals already loaded on the phone.
- **Notices when approved work does not finish.** When an action you approved fails, or its outcome is not known, you get a notice that opens the request; an action whose outcome is not known is never sent again by itself. Owners and operators get a notice when a mission becomes blocked. Quiet hours apply to these notices.

### Changed

- **Larger text and tablets.** Text follows the phone's font size up to 200%. On a tablet or a phone held sideways, lists and their details are shown side by side.
- **Clearer screens.** Every screen shows the same calm states while loading, without a connection, after an error and when there is nothing yet, with **Try again** where it helps.
- **A faster, smaller app.** The phone app is about 70 MB smaller: the getting-started videos now play from your own installation instead of being part of the app, and a video you watched once also plays without a connection. Screens load faster and live updates are gathered into fewer reloads.
- **Up-to-date building blocks.** The phone app moved to a newer version of its framework and of Android. It no longer asks to start when the phone starts. Mobile apps that ErezAgent builds for you use the same newer version.
- **Languages.** Every new phone screen, notice and widget is available in English, Hebrew and Arabic.

### Fixed

- **Notices for approved work on every path.** A failed or unknown outcome of approved work now reaches the person who approved it however the work was carried out, including e-mails, connector actions, browser tasks and work interrupted by a restart, and each event is told only once. Nothing is sent again after a recovery.
- **"Waiting for you" on the phone.** Today's "Waiting for you" and the number on the Approvals tab count only the approvals you decide. An observer, or a person looking at an approval meant for someone else, no longer sees a number they cannot act on.
- **Signing out on the phone.** After signing out, the back button no longer leads to the screens of the person who was signed in.
- **Days left of the trial.** A new 30-day trial now shows 30 days left, and the last day shows 1 day left instead of 0. The same count is used for the days left of a license's grace period.
- **Changing the text size on the phone.** Making the phone's text or display larger while the app is open now takes effect at once, and you stay signed in.
- **Phone app start screen.** On Android 12 and later the start screen shows the app's mark in the middle of a light or dark background, matching the phone's appearance, instead of a small dark box.
- **Website request notices.** A notice about a new website request names the form, such as "Demo request", in your language on the web and on the phone, instead of a short code.
- **Leads.** Only owners and operators can add an interaction to a lead, on the web and on the phone; observers read.

### Upgrade notes

- Installs over v4.119.0 or newer. The upgrade adds three database updates (System Health shows migration head 737). Nothing needs to be edited.
- After the upgrade, people download the phone app again from **Settings > Mobile App** and install it over the current one; the app keeps its data. The new app is smaller and plays the getting-started videos from your installation.
- **Partners with their own phone app:** build your phone app again with 5.3.0 and upload it. A partner app built for an earlier version is not accepted by a 5.3.0 installation; until the new build is uploaded, the app uploaded before stays offered.
- After the upgrade, the first Android build of a mobile project may prepare the updated build environment once, so it can take longer.

---

## [v5.2.0] -- 2026-12-31

### Added

- **Start your trial or enter your license from the first screen.** The first screen offers two choices: **Start free trial** (30 days, no credit card) or **I have a license**. With **I have a license**, sign in as the system administrator and enter your activation code or your license file (paste it or upload it) right there. The same panel is in **Settings > Platform License** and on the screen shown when the trial ends. If the installer already received your activation code, the first screen says your license is being connected; choose **Check now** if it takes longer than a minute.
- **The installers ask for the activation code.** A new installation with someone at the keyboard asks once, after the other questions, for the optional activation code. It is hidden while you type and never shown; press Enter to start with the free trial instead. Unattended installations, an existing settings file and a code given on the command line are not asked. The web installer and the installers' closing lines point to **I have a license** on the first screen.
- **Ask for a license.** During the trial (**Settings > Platform License**, and a link in the trial banner in the last 7 days) and on the trial-ended screen, the system administrator can send a short license request: name, company, e-mail and a message. Before anything is sent, the page shows exactly what will go to the vendor -- those fields, the language and the installation ID, nothing about your business or usage. It is sent only after you tick the consent box and press **Send**. If sending is not available, the page offers the same text as an e-mail.
- **What your trial achieved.** A short card shows what the trial did, counted from your own records: missions and tasks completed, approvals decided, setup milestones reached and verified AI savings. A figure with nothing recorded yet reads "Not enough data yet"; nothing is estimated. When nothing at all was recorded, the card is not shown.
- **Website leads show where the visit started.** A lead from the website records the page the visit started on, beside the page the form was on. Only the path of the page is kept, never a query string or another site's address; a value that is not a page path is left out and the lead is still saved. The owner's e-mail about a new lead shows the landing page, the visitor's segment in the owner's language and the campaign in one line. The website can also send a license request with the customer's installation ID, and the lead's notes and the owner's e-mail name the request and the installation.

### Changed

- **License time keeps running.** License time now keeps running while the installation runs. Setting the computer's clock back, or stopping it, no longer pauses a license or the free trial. Time while the computer is switched off is not counted. Restoring an older recovery point inside the app keeps the license time the installation had already reached.
- **When the free trial ends, ErezAgent goes into limited mode instead of locking the screen.** You can still sign in, read, search, export, back up and recover your data, and choose **Continue to read and export** from the trial-ended screen. New work waits until a license is entered. The screen says the trial has ended and that your data is kept, and the License page and the phone app explain it in their own words, with what still works and what to do next.
- **No AI usage after the trial ends.** While ErezAgent is in limited mode, and also while its license state cannot be checked, no AI model is used at all, so no AI usage is charged to your provider keys. This covers chat and voice, agents, routines, image generation, speech, local models and web searches. Work that was running when the trial ended waits, and it continues by itself when a license is entered.
- **One free trial per installation.** Once a license has been installed, a free trial can no longer be started on that installation, also after the license ends or its file is removed; the installation stays in limited mode until a renewed license is entered. The trial's start and end dates come from one place, so the screens, reminders and plan limits always agree.
- **The License Agreement comes first.** If the License Agreement has not been accepted yet, the system administrator sees it right after signing in, before entering a license or starting the trial, and the license panel follows the acceptance.
- **Time corrections wait for your approval.** On the installation that signs licenses, asking for a time correction for a customer no longer signs it at once. The request waits on the Approvals page; the owner approves it in the web app, and only then is the correction signed, once. Chat, voice, Telegram, WhatsApp and the phone app show the request but cannot approve it. The "Time correction for a customer" card shows each request with its status, a link to its approval while it waits, and the signed correction to copy or download for the seven days it stays valid. A request whose approval was decided without a signature no longer holds up a new request for the same installation. A correction approved but not signed at the time of a recovery point is listed among the items to review after recovery, and it is signed only if the owner chooses **Sign now**.
- **Website lead addresses are kept short.** The referring address of a lead is kept as its site and page only; any query string, user name or password in it is no longer stored. The Telegram message about a new lead is unchanged.
- **Up-to-date building blocks.** Several third-party components of the web app and the phone app were updated to their latest security releases. The web app is now built with Node.js 24, because Node.js 20 no longer receives security updates. Projects that are built and tested for you now use Node.js 24 instead of Node.js 20.
- **Privacy.** The e-mail address of the person who started the free trial is no longer written to the logs. It is included in that person's data export and removed when their data is erased.
- **Languages.** The messages shown when a trial cannot be started, the limited-mode message after the trial ends, the license request and the trial results card are available in English, Hebrew and Arabic.

### Fixed

- **A license or answer from the test license service** is never accepted by a production installation.
- **Goals stated on the last day of a period.** Saying "this quarter", "this month" or "this year" on the last day of that period now sets the end of the next one, as "the end of the year" already did on 31 December. Before, the goal was left without a deadline and the assistant asked for one again.

### Upgrade notes

- Installs over v4.119.0 or newer. The upgrade adds two database updates (System Health shows migration head 734). Nothing needs to be edited.
- The `EREZAGENT_INSTALL_DATE` setting is no longer used. You can leave it in your `.env` file; it is ignored.
- An installation whose free trial already ended before the upgrade opens in limited mode after it: your data stays readable and exportable, and full use returns when a license is entered.
- After the upgrade, the first project task prepares the updated build environment once, so that task can take a few minutes longer. Current projects build as before. If a project depends on an old Node.js version, update its packages.

---

## [v5.1.0] -- 2026-12-29

### Added

- **Live operations view.** Agent Network now opens on a live view of your company: your departments, the agents in each one and what each agent is working on right now, what is waiting for an approval or a person, and what failed in the last day. Turn on **Where it is stuck** to highlight departments with waiting approvals, overdue tasks, failed runs, blocked missions or a budget overrun. Select an agent to see its skills, and whether each one reads, changes data or acts outside. A **Setup health** panel lists agents with no skills, skills no agent holds and skills that do not apply to your market. Filter by venture and project; every item opens its own page. The organization chart is one tab away, and on the phone the same view is under **More > Agents > Live operations**.
- **25 new skills built on features you already have.** Agents, workflows and connected MCP clients can now read open security findings, a customer's brief and the customers that need attention, Business Pulse, business records and the documents that need attention, recent Executive Board reviews, the assumption ledger, the Readiness Check, the operating rules in force, recorded AI spend, a venture's savings findings, billing status, the operational dashboard, Business Twin drift, the next step to first value, license status, venture subscriptions and, for providers, fleet status. A risk classification skill uses the risk matrix. Four skills prepare something for your decision -- a security repair proposal, a question to the Executive Board, a drafted social reply and an expert review -- and nothing is applied, posted or decided without you. A trademark search of public sources gives a preliminary result, prepared for your lawyer's review, and never says that a name is free to use.
- **Reference figures.** **Settings > Installation > Reference figures** lists the Israeli figures the skills use -- the VAT rate, National Insurance thresholds and rates, reserve-duty payments, income tax brackets and credit points, the minimum wage, the exempt-dealer ceiling and others -- each with its date, its status and its official source. New figures arrive once a day in a signed update, without a new version. The instance administrator can also enter a figure with its official source; the entry is recorded, and a later update never replaces it without asking. When a figure a skill needs is not published yet, or exists only as a draft, the owner gets one notice and the skill shows the last published figure instead of guessing.
- **Israeli skills for finance and the business.** For Israeli businesses: a VAT period report from confirmed supplier documents, proposed purchase categories, allocation-number readiness, a salary-or-dividend comparison, withholding on a supplier payment with the cash-limit check, journal entry proposals, calm follow-ups for overdue invoices in Hebrew, Arabic or English, business tax-year preparation, a payslip calculation, National Insurance for employers and the self-employed, a new-employee onboarding checklist and reserve-duty employer obligations. Legal skills draft and review employment agreements, assess privacy, review an online store, list employer obligations, review a business lease, prepare an accessibility statement and an AI governance kit. Marketing skills write Arabic-first content for the Arab-Israeli audience, optimize Hebrew and Arabic search with your Search Console data, and build surveys in Hebrew, Arabic and English. Figures are always calculated from the reference figures, never estimated. Finance and tax answers are prepared for your accountant's review, legal answers for your lawyer's.
- **Allocation numbers in Financial Administration.** The allocation number on a tax invoice is read from the document, and you can enter or correct it when you confirm the document. For a business, a new check lists the invoices it received that need an allocation number and do not have one, with the VAT at stake until the supplier sends a corrected invoice. Accounting readiness can also watch the exempt-dealer yearly ceiling.
- **Personal skills, private to you.** The personal assistant gains skills that only you can use and that store nothing: a CV, the job market, your LinkedIn profile, interview preparation, an offer and salary negotiation, unemployment benefit, a salary tax reclaim check, an individual tax return guide, a National Insurance benefits guide, a check of your own employment contract, and your rights at work. The CV is shown only in the reply to you and is never saved to the workspace's documents.
- **Your main market.** The installers ask for the company's main market (a Hebrew system language suggests Israel). The instance administrator can change the starting market for new workspaces in **Installation settings**, the owner chooses the company's market in **Platform Management > Localization**, and each venture can have its own market in its settings. Skills made for one country appear and run only where that country applies, including in a conversation inside a venture whose market differs from the company's.

### Changed

- **Skills reach the right agents by themselves.** On a new installation and after an upgrade every skill is given to the agents of its department, and a skill no agent holds is given automatically. A skill you took away from an agent is never given back. The Chief Experience Officer agent now has its design and experience skills.
- **Skills answer in your language.** Drafts and summaries that skills write come back in each person's language: English, Hebrew or Arabic.
- **Figures come from your data.** KPI and cohort figures come only from approved metrics, and anything not computed is shown as unknown. Financial scenarios are computed, with every input labeled. The FinOps report, forecast and waste skills work from recorded costs. Context retrieval searches the venture's and the workspace's memory only. The security review explains the security gate's decision. Churn risk is a band of the customer health score.
- **Newer skills replace older ones.** Several older skills were replaced by the new ones that do the same work better, and the overlapping Hebrew writing, support, e-mail and right-to-left skills became one skill each. Every agent keeps its access through the new skill, including permissions you set or removed. Every skill now has defined inputs and outputs, and skills that work from a prompt say what they cannot know.
- **Israeli conventions for Israeli ventures.** For a venture whose market is Israel, Write Content, support replies, e-mails and documents follow Israeli conventions, and Generate Document adds Israeli layouts: an employment agreement, a meeting protocol, a board resolution, a price quote, an accessibility statement and a survey.
- **A turned-off skill never runs**, and a clear message says so. When a skill does not apply to the current market, the message says how to set the market.
- **Current models for subscriptions.** A ChatGPT Plus or Google AI Pro subscription you add now lists the model it includes today. Subscriptions you already added keep their own settings.
- **AI model routing everywhere.** Meeting briefs and recaps, mail replies, new e-mail drafts, communication drafts and their quality check, knowledge summaries, writing-style learning and contract reviews use the AI model from the installation's model routing.

### Fixed

- **Upgrading on Rocky Linux, AlmaLinux and RHEL 8.** The upgrade scripts find OpenSSL 3 when the system's default `openssl` is older, and when OpenSSL 3 is missing they name the package to install (`sudo dnf install epel-release openssl3`) and change nothing.

### Upgrade notes

- Installs over v4.119.0 or newer. The upgrade adds six database updates (System Health shows migration head 732) and one optional setting, `COMPANY_MARKET`, which the upgrade scripts add empty; nothing needs to be edited. On Kubernetes the same setting is the optional value `configMap.COMPANY_MARKET`.
- After the upgrade, an Israeli company whose main market was never chosen sees one notice inviting the owner to choose it in **Platform Management > Localization**.
- The installation fetches the signed reference figures from `downloads.erezagent.com` once a day, the same address it already uses to check for updates. An installation without internet keeps the figures it has, and the administrator can enter new ones by hand.

## [v5.0.4] -- 2026-12-29

### Changed

- **Accepting the License Agreement in the app.** The instance administrator accepts the current License Agreement once, in the app. Until then the administrator can read everything, and a change shows a short message that opens the agreement. The agreement has its own page, outside the application, with the full text and a link to the same version on the website. Signing in, accepting the agreement, the emergency stop and the pause of automatic AI work always stay available, and nobody else is affected. Once accepted, nothing changes in how the product works.
- **Acceptance details are the administrator's.** The record of who accepted the License Agreement and when is shown only to the instance administrator, the name recorded is the person's display name (never an e-mail address), and each acceptance now keeps the fingerprint of the exact text that was accepted. Installers link to the exact version of the agreement on the website, and the record is kept when a person's data is erased, as a legal record.
- **Installers and names.** The name typed when accepting the License Agreement keeps quotation marks and apostrophes (for example a company name in Hebrew or an Irish surname), leaves out characters that cannot be shown and is kept up to 120 characters, the same way in every installer. On Windows, an acceptance given before the restart that turns on WSL is kept after it, and an unattended installation stays unattended across the restart.
- **Docs page.** The Partner Agreement is published on the website only. The MSP Guide and the Data Processing Agreement template are shown in the Docs page only to the owner of the vendor's own installation (the one with Fleet), and stay on the website for everyone.

#### Search Console and Google Analytics

- **A more dependable daily read.** Search figures and sitemaps are saved first and each page is checked on its own, so the day's figures are always kept. When Google asks to slow down, the checks continue the next day, and when the Google connection needs renewing the panel says so.
- **Days as Google counts them.** Days follow Google's own day, and a day Google has not reported yet is left empty instead of being shown as zero. Page check results are kept for 30 days.
- **Owner-only choices.** Choosing which Search Console site and which Google Analytics property a business uses is the owner's; the lists of sites and properties of the owner's Google account are shown to the owner only. The panel follows the business you switch to.

#### For vendors who sell through distribution partners

- **One open request at a time.** A credit line, a transfer, a tax settings version or a portal user change has at most one open request per subject, also when the same request is sent twice at the same moment.
- **Requests that never got an answer.** A request whose sending was interrupted is shown as "outcome unknown" after 30 minutes, so you can check it on the license server and decide what to do.
- **Credit and tax settings approvals match the request.** An approval whose amount or content differs from the request is refused, and a replaced tax settings version is marked as such.
- **Totals per currency.** Invoice totals of a customer and of a partner are shown per currency instead of being added together.
- **The partner's exchange rate.** A partner invoice keeps the exchange rate fixed on the license server on the day it was issued; an invoice in another currency without that rate is recorded and shown for your attention.
- **Transfers.** Moving a customer between partners checks that the new partner is active, in the same environment and under an agreement in force, and asks which agreement when there is more than one.
- **Orders paid in part.** A partner order that was paid in part is no longer canceled when it expires; it waits for your decision in the license server's admin area to fulfill it or refund the part paid, and the decision is recorded here with its credit note.
- **Assigning a license is an invitation.** When a partner assigns a license to a customer, the customer receives an invitation and the license is linked only when they accept it. The partner always sees "invitation pending" and never learns whether the address already had an account. A partner can send at most 10 team invitations and 50 license assignments a day.
- **Exports open cleanly.** The wholesale CSV export opens in a spreadsheet with every cell shown as a plain value.
- **Clearer screens.** A pending request notice belongs to its partner, a price preview clears when you change the agreement, and the tax settings form does not send credit sales without the accountant's name and date.

### Upgrade notes

- Installs over v4.119.0 or newer. The upgrade adds two database updates (System Health shows migration head 726) and one setting, `EREZAGENT_EULA_ACCEPTED_SHA256`, which the upgrade scripts add on their own; nothing needs to be edited.
- After the upgrade, if the License Agreement has not been accepted yet for this installation, the instance administrator accepts it once on the agreement page; until then their changes are paused.

## [v5.0.3] -- 2026-12-28

### Fixed

- **A release check that could fail by chance.** Before each release, an automated check confirms that each person's private items stay private. It made its test values at random, and now and then a value looked like a phone number, which the product rightly hides, so the check failed although the product was correct. The check now uses values that never look like personal data, a check of the web installer no longer depends on the order in which the checks run, and a check of the license server settings screen no longer depends on how busy the computer is. Nothing changes in how ErezAgent works: there is no database update and no new setting, and upgrading from 5.0.2 is optional.

## [v5.0.2] -- 2026-12-28

### Added

- **Accepting the License Agreement.** Every installer (Windows, Linux and macOS, the Python installer and the web installer) now shows the License Agreement and asks you to accept it before it changes anything, including when you recover an installation on a new machine or reinstall with an existing settings file. The installation records which version was accepted, when, by whom and how. For an installation a provider sets up without a person at the screen, the installers have an acceptance option (`--accept-eula --accepted-by "<name>"` on Linux and macOS, `-AcceptEula -AcceptedBy "<name>"` on Windows); without it an unattended run stops before changing anything.
- **Acceptance in the application.** After upgrading, and whenever a new version of the License Agreement is published, the instance administrator is asked to accept it once, in the web app or the phone app. Everyone else sees a short notice and can keep working. The **License Agreement** section of **Settings** shows who accepted which version, when and how. The upgrade adds four empty acceptance lines to `.env` so it matches `env.example`; leave them empty, the acceptance is given in the app.
- **Acceptance in the customer portal.** Buying a plan, paying a renewal and a partner's purchase now ask you to tick that you accept the License Agreement and the Commercial License Terms and that you are buying for your business or professional work. The portal keeps a record of each acceptance, and the account export includes it.
- **Security and vulnerability reporting.** A new document in the Docs page explains how to report a security problem to security@erezagent.com, what happens next, and which versions receive security updates.

#### For vendors who sell through distribution partners

- **Tax settings for partner sales.** **Licensing Department > Platform licenses > Wholesale** has a new **Tax settings** tab where you record your accountant's answers: how a partner outside Israel is taxed, how a partner in Israel is taxed, and which tax document a sale on credit receives (a tax invoice when the invoice is issued and a receipt when it is paid, or one document when it is paid). You also record the accountant's name and the date, and choose whether credit sales are allowed. Each change goes through your approval and is sent to the license server, which shows the settings in force on its admin site. Credit sales stay off until you allow them here.
- **Tax on partner purchases follows your settings.** Once tax settings are in force, both prepaid and credit purchases by a partner are taxed by them. Each agreement shows whether tax settings are recorded and whether credit sales are allowed.

### Changed

- **Legal documents.** The License Agreement now carries its own agreement version, so an upgrade asks you to accept again only when its text changes. It sets out the security-update period (the latest release and any release from the previous 90 days are supported, a high or critical problem is fixed within 30 days, upgrades are included in every active license) and adds partner agreements to the order of precedence. The Commercial License Terms add the Partner / Reseller license type and what applies when you bought your license through a partner. The Privacy Policy is now the one privacy policy for the website and the customer portal and covers website forms, partners and acceptance records. The Data Handling notice now also covers the WhatsApp channel for the owner, avatar videos, reading your own databases, Google Search Console, the partner phone app and acceptance records.
- **Partner Agreement and data processing agreement template.** The Docs page and the website now carry the Partner Agreement, the standard agreement for companies that resell licenses, and a Data Processing Agreement template a provider can adapt and sign with a customer whose installation it runs.

### Fixed

- **A page address with a malformed reference.** Opening an approval or any other item with an address whose reference is not valid now answers "not found" instead of a server error.
- **Documents in Hebrew and Arabic.** The guides and legal documents on the Docs page, which are in English, are now shown left to right when the interface is in Hebrew or Arabic, so punctuation and lists read correctly.
- **Dates without a time.** A date such as a decision date or an agreement version is now shown on the same day everywhere; in a time zone west of UTC it was shown one day earlier.

## [v5.0.1] -- 2026-12-27

### Fixed

- **Windows installation on a computer with 8 GB of memory.** On Windows, ErezAgent's Linux environment gets part of the computer's memory, and an 8 GB computer could not give it the full 8 GB the installer asked for, so the installation stopped. The installer now gives it the memory less 2 GB on a computer with less than 12 GB (about 6 GB on an 8 GB computer), restarts WSL so the new setting applies when nothing else runs in WSL, and continues with a warning instead of stopping. A computer with less than 8 GB still stops, as before. The web installer follows the same rule.
- **Options typed in the Linux spelling on Windows.** `install.ps1`, `upgrade.ps1`, `rollback.ps1` and `harden-env.ps1` now stop before changing anything when they are given an option they do not know, and name the Windows spelling when the Linux one was typed (for example `-SkipHardwareCheck` instead of `--skip-hardware-check`). Before, such an option was taken as the value of another option and the run went on as if it had not been typed. Messages from an installation started on Windows now name the Windows options.

### Changed

- **Legal documents.** The End User License Agreement, the Commercial License Terms, the Privacy Policy and the Trademark Notice were revised after a legal review: clearer definitions and order of precedence, a liability cap with a minimum amount, permitted copies for backup, recovery and testing, the trial, renewal and limited-mode terms, ErezAgent offered to businesses and professionals, and a privacy policy that covers only what the vendor receives, with its service providers named. A new **Data Handling** notice describes what the software does with data inside your own installation; it is in the **Docs** page with the other legal documents.
- **Connector count.** The product overview names 41 managed connectors.

## [v5.0.0] -- 2026-12-26

### Added

- **Google Search Console for each venture (read only).** On the **Growth** page, **SEO** tab, the owner connects Google Search Console with the Google sign-in the installation already uses and chooses the venture's site; the site that matches the venture's website is suggested. From the next daily read the tab shows clicks, impressions, click-through rate and average position for the last 28 days beside the 28 days before, the top searches and pages, pages Google has not indexed, and the sitemaps with their errors. ErezAgent only reads: it never adds, removes or submits a site or a sitemap. Included in every plan.
- **Search Console problems become SEO items.** Sitemap and indexing problems found in Search Console appear as SEO items with their source and the steps to fix them, and close by themselves once Google reports the fix. A problem that is found again refreshes its item instead of being listed twice.
- **Search performance for the Executive Board and Business Pulse.** The Board sees each venture's Search Console summary beside the other growth evidence, and the assistant can answer how a venture's search performance is doing from the stored figures.
- **A Google Analytics property for each venture.** A venture with its own Google Analytics connection can choose its property, on the same SEO tab, from the properties its Google sign-in can see. The workspace-wide property stays the fallback.
- **Licenses provided by a partner.** A customer who buys ErezAgent through a partner (a distributor or reseller) signs in to the customer portal with the address the partner gave and finds the license under **Provided by** with the partner's name, its installations and the activation code. Prices, payment and renewal of that license are handled with the partner, so the portal shows no amounts for it and does not offer retail payment or renewal. The installation connects and checks its license exactly as before.
- **A Partner area in the customer portal.** Companies the vendor approves as partners get a Partner area, in English, Hebrew and Arabic: an overview, the price list with list price, wholesale price and indicative margin, buying licenses with the exact total shown before confirming, purchases, licenses with assignment to a customer and activation codes, invoices with the bank-transfer details, payments, statements and revenue reports. A partner's administrator invites colleagues with one of three roles (administrator, purchasing, billing viewer), and each person sees the parts their role allows. If a price changes while a partner reviews a purchase, the portal shows the new total and asks to confirm again; nothing is bought at a price the partner did not see.
- **Automated mail to review.** If your support mailbox was connected before version 4.121.0, some cases may have been created from automated mail, such as no-reply senders, bounces or Google system notices. The owner now sees these in the **AI Service Desk** under **Automated mail to review**, with the customer and any reply still waiting for approval. Nothing is changed for you: open each case to close it, and reject any reply still waiting in **Approvals**.
- **Dismiss on the phone.** Alerts on **Today** can be dismissed, and owners and operators can dismiss a customer finding with a reason, on the phone and on the web.

#### For vendors who sell through distribution partners

- **A Wholesale tab.** **Licensing Department > Platform licenses** has a new **Wholesale** tab on the vendor's own installation: add partners from your platform customers, write partner agreements with versions and a price book, preview prices (shown as indicative, with the retail reference and margin), and publish or withdraw an agreement through your approval.
- **Credit, orders, transfers and reports.** From the same tab you can request a partner credit line (you type the limit, and type it again when approving), place an order with a highest total you type, transfer a customer between a partner and direct sales, turn a partner portal user off or on, see the partner's purchases, invoices, credit movements, statements and reports, export a statement as CSV, and read the wholesale report (contract MRR and ARR, confirmed revenue and outstanding balances), kept apart from retail.
- **Contracts show who keeps a license.** A platform customer's **Contracts** tab offers only the actions that apply: a license a partner provides shows "Provided by" with the partner's name, one the license server keeps says so, and both offer revoke or reinstate on the license server after your approval.
- **Clear approvals.** Approvals for partner agreements, partner changes (withdrawal, transfer, portal sign-in), credit lines, order exceptions, partner orders and license server changes show their kind, summary, preview and undo plan in English, Hebrew and Arabic, on the web and in the phone app.
- **A Partners page on the license server.** The license server's admin area has a **Partners** page: agreements, credit standing, purchases, licenses, invoices, payments, credit notes, statements, reports and tax documents. Record a partner's payment and allocate it across invoices (now or later), write a credit note that keeps or ends the licenses, cancel a waiting purchase, and retry a tax document or record its number.

### Changed

- **Attention items close by themselves.** Items about something overdue, blocked, idle or expiring now close by themselves as soon as the condition ends, on the web and the phone. Notices about an event (a deal won or lost, an e-mail sent, an analysis finished) stay until someone dismisses them.
- **Page speed measured with INP.** Page speed measurements now use Interaction to Next Paint (INP) instead of First Input Delay, which Google retired.
- **Measurement unavailable instead of an estimate.** The growth health score shows "measurement unavailable" for a part that has no data, instead of an estimated number.
- **Contract overrides.** Contract overrides show that margin, revenue share and contract terms are recorded for reference only; negotiated prices are set in a partner agreement.
- **Clearer messages.** When something cannot be done, the customer portal and the license server's admin area say why in a full sentence, and name a purchase's, license's or tax document's status in words in English, Hebrew and Arabic. A canceled purchase is shown as canceled, not as an ended license.
- **Events that wait for you.** On the **License server** tab, an event that names an order, customer move, invoice or license that never arrived is tried a few times and then waits with an explanation until the owner chooses **Apply again**, instead of being tried every day.
- **Fleet and major versions.** For providers, the Fleet page counts releases behind across a major version, so an installation on the latest 4.121 release is one release behind 5.0.0, not unsupported.
- **Helm chart version.** The Helm chart version now equals the application version (5.0.0).

### Fixed

- **Customers on the phone.** The customer list and customer pages in the phone app open again.
- **Alerts open what they name.** An alert on the phone opens the customer or the Board review it is about.
- **American spelling.** The installers, the web installer and the notice document now use American spelling, as the rest of the product does.
- **Online licenses show as active.** An installation whose license comes from the license server and checks in normally now shows its license as active instead of a warning about the days left.
- **Customers known only on the license server.** In **Licensing Department > Platform licenses**, a customer the license server reported before you added their details is shown as "Customer on the license server" with its license server id beside it, and **Edit** opens with empty name and email fields for you to complete.
- **Plan names on approval cards.** Partner order and subscription grant approvals name the plan and add-ons as your catalog does.
- **Clearer license server messages.** Event errors on the License server tab read as full sentences, and a refusal from the license server no longer shows empty brackets.
- **Customers table at narrower widths.** Long names and email addresses wrap, so the customers table fits the page.
- **Fewer false security alerts.** The daily security check no longer lists names of settings and error codes (for example the name of an API key setting) as possible secrets. Alerts of this kind that are open now close by themselves after the first check on version 5.0.0; nothing needs to be rotated.

### Upgrade notes

- **Version 5.0.0 installs over version 4.119.0 or newer.** If your installation runs an older version, the upgrade stops before anything changes: first upgrade to the latest 4.121 release, then to 5.0.0.
- Upgrade as usual from **Settings > System Updates** or with the upgrade script; take a recovery point first (Backup Center). Two database updates run by themselves; there is nothing to do by hand and no new setting in `.env`. System Health then shows migration head 722.
- **Google Search Console.** To use it, the instance administrator opens the Google Cloud project you already use for Google sign-in and:
  1. Under **APIs & Services > Library**, turns on the **Google Search Console API**, and the **Google Analytics Admin API** for choosing a venture's Analytics property.
  2. Under **APIs & Services > OAuth consent screen**, **Data access** (or **Scopes**), adds `https://www.googleapis.com/auth/webmasters.readonly`. An app in **Testing** with its test users, or an **Internal** app, needs no review by Google; an **External** app published to production goes through Google's verification for this scope first.
  3. Keeps the redirect address as it is.

  Then an owner presses **Connect** on **Google Search Console** under **Connectors** (for the workspace or a venture) and chooses each venture's site on the Growth page, **SEO** tab. The Admin Guide, "Sign-in with Google", has the steps.
- **Support mailboxes connected before 4.121.0.** Look at **Automated mail to review** in the AI Service Desk once after the upgrade. Nothing there is closed or changed automatically.
- **Kubernetes.** The chart moves from 0.121.0 to 5.0.0; `helm upgrade` treats it as an ordinary newer chart. No new chart value or Secret key is needed (Kubernetes guide).
- **The phone app** shows the corrected customer screens and dismissing after you download it again from **Settings > Mobile App** and install it over the current one.

## [v4.121.0] -- 2026-12-25

### Added

- **WhatsApp for the owner (optional).** A workspace can turn on WhatsApp under **Settings > Assistant > WhatsApp**. The owner links their own number and then receives approvals, reminders and security notices on WhatsApp, approves or rejects with a button and a check code, and sends short business commands in text or as a voice note: what is waiting, my day, reminders, status questions. When a voice note asks to change something, the assistant repeats what it heard and waits for a yes. WhatsApp is for business operations; open conversations stay in the web app and the phone app. Included in every plan and off until the owner turns it on.
- **Link your number in one tap.** **Link my number** shows a one-time code with **Open WhatsApp with this message** and a QR code: WhatsApp opens on the assistant's number with the message ready, and you only press send. The assistant answers with a six-digit number that you confirm in Settings. The phone app has the same steps under **Settings > WhatsApp**, with a button that opens WhatsApp on the same phone.
- **WhatsApp templates and the 24-hour rule.** More than 24 hours after the owner's last message, only approvals, reminders and security notices are sent, as message templates approved by Meta, up to a daily limit of 20 that the owner can lower (0 sends none). **Set up WhatsApp** creates the templates in English, Hebrew and Arabic in your WhatsApp Business account and shows Meta's answer for each. Meta charges template messages to your own WhatsApp Business account. The Readiness Check has a WhatsApp line.
- **WhatsApp document requests reach more customers.** A document request now also reaches a customer who has not written in the last 24 hours, as an approved template, is written in the venture's content language, and customers can stop the messages with the Arabic stop word as well as the English and Hebrew ones. Delivery failures that Meta reports later are shown on the request.
- **Avatar videos with your own HeyGen avatar (optional).** Connect your own HeyGen account under **Connectors** and ask, in **Growth > Design Studio > Avatar video** or by text or voice, for a short video in which your own verified avatar speaks a script. Only avatars from your own HeyGen account that HeyGen has finished verifying, and for which an owner has given consent in the web app, can be used; consent can be withdrawn at any time. The finished video arrives in Design Studio as a draft you can play, download and approve, on the web and on the phone. Off until an owner turns it on, and nothing is sent to HeyGen before that.
- **You set the most a video may cost.** Every avatar video needs its own owner approval of the exact script, avatar, voice, language and size. HeyGen gives no price before a video is made, so the owner types the **Maximum you approve** in US dollars, at most 1,000 US dollars for one video, inside the venture's spending limit and the plan's videos for the month. After the video is made, Design Studio shows what HeyGen charged beside that maximum, and "Awaiting HeyGen's charge" until HeyGen reports it; an unknown amount is never shown as zero.
- **A charge that is too high or cannot be checked pauses avatar videos.** If HeyGen charged more than the maximum, reports the charge in a form that cannot be checked against it, or does not report it within about three days, every owner gets a notice and avatar videos are paused for that venture until an owner has looked at the charge in the HeyGen account and chooses **Turn back on** in the Avatar video panel. Videos already sent are still finished.
- **Every avatar video carries an "AI-generated" label.** The label, in English, Hebrew or Arabic according to the video's language, is added to the picture itself before the video is saved, so it is in the file you play, download and publish, whatever your HeyGen plan includes. It cannot be turned off, and a publication that uses the video must carry the same line.
- **Avatar videos a month by plan.** Trial 3, Starter 3, Builder 5, Agency 15, Business 30, Business Plus 60; Enterprise and Provider by contract. HeyGen's own charges are paid by you to HeyGen and are not part of the plan price.
- **Installation settings in the app.** The instance administrator now changes the installation's everyday settings under **Settings > Installation > Installation settings**, without editing a file or restarting anything: the owner's name and e-mail, the e-mail service, voice, the local AI server, approval timeouts, the venture spending cap, retention, recovery points, and security values (session length, phone session length, approval thresholds, audit log retention) within safe ranges. Every change is recorded in the audit log, and raising an approval threshold asks for a confirmation first.
- **Connection keys in the app.** **Settings > Installation > Connection keys** holds the installation's own keys for the apps it connects to (Google, Microsoft, Meta and WhatsApp, Telegram, Slack, Zoom, Stripe and PayPal webhooks, and others), each with a line on where to find it. A key is stored encrypted, is never shown again, and is used at once by every part of the installation. A key still in `.env` keeps working until you save one here. A few values that are not secret are shown in clear beside their connection and checked when saved: the Google Analytics property ID, the PostHog address, the Resend sender domain, whether TikTok approved your app, and the Hetzner server type and shared server address.
- **More settings and optional automatic work in the app.** **Installation settings** also holds the amount above which a Build My Business analysis asks first, when memory items count as stale, how often a restore test runs and how long safety points taken before a change are kept. Its new **Optional automatic work** section turns the model quality review and renewal drafts on or off. A value still in `.env` keeps working until you change it here.
- **Monitoring alerts on your linked Telegram chat.** Grafana's alerts now reach the owner through the application: as notices in the app and on the Telegram chat linked in Settings, using the Telegram connection saved under Connection keys. A new problem is sent at once; a cleared one respects quiet hours. Each alert is told in the person's own language, English, Hebrew or Arabic.
- **Your own weather city and assistant voice.** Every person sets their own city for the weather and their own voice of the assistant under **Settings > Appearance > Your weather and voice**. They follow you to every device; the installation's standard city and voice apply when you leave them empty.
- **Your contact address for partners.** With white label, **Settings > Branding** also sets the e-mail address and the renewal page your customers are told about for a license.
- **Review settings and restart.** The installers have a new mode for an installation that already exists: `bash installer/install.sh --reconfigure`, `.\installer\install.ps1 -Reconfigure`, `python installer/setup.py --reconfigure`, or **Review settings and restart** in the web installer. It asks the review questions, keeps a copy of `.env` when a value changes and restarts the services. Nothing else is changed.
- **Plain DNS steps for a venture's own web address.** The venture page's **Your own web address** section lists the exact records to add, with a copy button on each name and value, notes for Cloudflare ("DNS only", grey cloud) and for typing only the short name, and three checks with a plain reason each: the name points here, ownership is proven, the secure certificate. **Verify now** stays available after ownership is proven.
- **Meeting hours for several days at once.** In **Appointments & Engagement > Availability**, **Add Window** now lets you choose several days in one step, with quick choices for Sunday to Thursday, Monday to Friday and every day. Each day is saved as its own window, and hours that overlap hours you already set for the same day are refused with a clear message. Windows can now also be edited and deleted.
- **A booking calendar check in the Readiness Check.** For each venture that offers meetings, the Readiness Check shows whether its connected calendar can be checked for busy times.
- **Which account each connection uses.** Every connection on the Connectors page now shows the account it is signed in to, for the whole workspace and for each venture. Connections made before this version show it within about an hour after the upgrade.

### Changed

- **New look for your customers' pages.** The Support, Booking, document and record pages your customers see open with a band in the venture's own color, the logo and name on it, and the content in one raised card. On a wide screen the Support page shows what happens after a request is sent, and the Booking page shows how booking works and then the chosen meeting's length, place and time beside the form. On a phone everything sits in one column. Hebrew and Arabic read right to left as before.
- **The Booking page shows the business name.** The header now shows the venture's name instead of its support name.
- **Support mail answers only support mail.** A venture's mailbox with a support address set handles only messages sent to that address, also in the venture's own dedicated mailbox. Messages from automatic senders (no-reply addresses, delivery notices, mailing lists and provider notices) never become support requests and are never answered, and a newly connected support mailbox handles only mail that arrives after it was connected.
- **Fewer notices for support.** After the first new support request or support approval, further ones in the next ten minutes arrive as one grouped notice with a count instead of one notice each. Each one is still listed in the app, and each approval is decided on its own.
- **Design Studio files.** A file is marked approved only with **Approve**; editing a file's details can archive it but not approve it. Where a file came from (for example Canva or HeyGen) is kept permanently with the file. Videos and images open in a preview with a **Download** button, through your own signed-in session. Design Studio files are part of a person's data export and erasure.
- **A venture's web address follows the installation's name.** A venture domain counts as pointing to your installation when it resolves to the same address as the installation's own name, so a home connection whose address changes, and a CNAME record to the installation's name, both work. Setting the server's public address in `.env` is now optional, needed only when the installation's own name is behind a proxy.
- **Telegram notices use your linked chat first.** Every notice for an owner goes to the Telegram chat the owner linked; the chat configured for the installation is used only when no owner has linked one.
- **Saved keys are used everywhere.** The OpenAI key saved in the app is also used for memory search, and a workspace's GitHub connection is used by the GitHub skills before any key in `.env`.
- **The payment link provider follows your billing method.** The provider of a payment link is the one the venture or workspace chose as its billing method.
- **A shorter `.env`.** Settings nothing reads any more were removed from new installations' `.env`, and fine-tuning values that customers never needed to change are no longer written into it; each keeps its built-in default. An existing `.env` that still has them starts and works as before.
- **Faster releases.** The release build keeps more of its work between runs, so new versions are ready sooner. What you download and install is unchanged.

### Fixed

- **The Booking page when a calendar cannot be checked.** If the venture's calendar cannot be checked for busy times, the page now says that online booking is paused and offers to send a message, instead of saying there are no free times. No time is offered unchecked, and the owner gets one notice a day until the calendar works again.
- **Canva uploads take only your own files.** A Canva upload now takes a file only from your own workspace's Design Studio files.
- **Webhook signing values are always encrypted.** The Stripe signing secret and PayPal webhook id of a workspace are now always stored encrypted; values saved by earlier versions are moved during the upgrade.
- **WhatsApp connections.** Messages are answered reliably when Meta delivers the same message more than once, large voice notes and files are refused calmly, and a WhatsApp number can be connected to one workspace only, so one workspace can no longer receive another's messages.

### Upgrade notes

- Upgrade as usual from **Settings > System Updates** or with the upgrade script. The database updates run by themselves.
- **One database update cannot be undone.** The update that encrypts the stored webhook signing values (migration 719) is one-way. The recovery point the upgrade takes before it starts is the way back to v4.120.1; keep it until you are satisfied with the new version. If a workspace's Stripe or PayPal webhooks are refused after the upgrade, enter its webhook signing secret again on the gateway's card in **Billing Setup** (Platform Management), or in the venture's **Billing** tab for a venture's own credentials.
- **A larger document renderer image.** The document renderer image grows by about 577 MB, because it now adds the "AI-generated" label to avatar videos. Make sure the server has that much more free disk space before you upgrade.
- **WhatsApp and avatar videos stay off** until a workspace owner turns them on and connects their own WhatsApp number or HeyGen account. WhatsApp needs a public HTTPS address for the installation and one Meta app per installation; the instance administrator enters its App Secret and verify token under **Settings > Installation > Connection keys** (or keeps them in `.env`). The Admin Guide has the steps under "WhatsApp for the owner" and "Avatar videos (HeyGen)".
- **A WhatsApp number connected in more than one workspace** stays connected in the workspace that connected it first; the other workspaces connect a number of their own in **Connectors**.
- **Support mailboxes.** Set each venture's support address (or connect a dedicated support mailbox) so only support mail is handled. Approvals already drafted from earlier mail stay in **Approvals** for you to reject.
- **Google Calendar for bookings.** If the Readiness Check says a venture's booking calendar cannot be checked, open the Google Cloud project of your Google sign-in app and turn on the Google Calendar API, then run the Readiness Check again.
- **Grafana alerts** now go through the application. The upgrade adds the shared secret Grafana uses to `.env` and updates the Grafana alerting files by itself (a file you edited is kept, with the new copy beside it). The alert that the application itself is down still goes straight to Telegram while the bot token and chat are in `.env`, so keep those two values there if you want that alert. If you run your own reverse proxy instead of the bundled one, do not pass addresses under `/api/internal/` to the API.
- **Optional automatic work.** The model quality review and renewal drafts keep the on or off value of your `.env` until you change them under **Installation settings**.
- **Kubernetes.** The chart no longer sets six fine-tuning values (the two sandbox session limits, the retention batch size, the two recovery-point intervals and the restore wait); they keep their built-in defaults, and a value for them in your values file is ignored. It also no longer sets `SANDBOX_EXECUTION_BACKEND`, which nothing read. A new optional setting, `networkPolicy.monitoringIngressFrom`, lets your own monitoring reach the application's alert address when the network policy is on (Kubernetes guide).
- **The phone app** shows WhatsApp linking and the avatar video approval after you download it again from **Settings > Mobile App** and install it over the current one.

## [v4.120.1] -- 2026-12-23

### Added

- **Your own mailbox, calendar and files, for every account.** Every owner, operator and observer account can now connect its own mailbox, calendar and files, so the assistant can tell you what needs a reply, find free time, prepare you for a meeting and read a document you ask about. Open **Connectors**: the first section, **Only me -- my personal assistant**, lists them under Mail, Calendar and Files. The same list is in **Settings > My own mailbox, calendar and files**. These connections are yours alone: no venture, agent or other account uses them, and nobody else sees them, the workspace owner included. Until now only owners could connect their own.
- **Only me, in the connect dialog.** When you press **Connect** on Gmail, Google Calendar, Google Drive or Outlook, the **Scope** list offers **Only me (my personal assistant)** beside the whole workspace and each venture. For an operator or observer account it is the scope that is offered.
- **Outlook mail and Outlook calendar.** Connect a Microsoft work or school account, or a personal Outlook.com account when your administrator allowed it. The assistant reads your inbox and sent mail, drafts a reply in the same conversation and sends it only after you approve it. On the calendar it reads your events and free time, and adds a meeting you approve after you choose **Allow adding meetings**. A meeting gets a Teams link when your account offers Teams meetings.
- **OneDrive.** Ask about a file and the assistant reads its text: text files, PDF, Word, Excel and PowerPoint, up to 10 MB. It cannot create, change or delete files.
- **Any other mailbox, by IMAP.** Next to **Other mailbox (IMAP)** choose **Set up** and enter your address, your mail provider's incoming server and a password; many providers ask for an app password, which you create in your mail account's security settings. Add the outgoing mail server if the assistant should also send the messages you approve; without it the mailbox is read only. The sign-in is checked before anything is saved. Only secure connections to public mail servers are used, your mailbox is never changed (reading does not mark a message as read), and a message the assistant sends may not appear in your Sent folder. One mailbox can be connected this way per person. If the mail server later stops accepting the password, the card asks you to reconnect.
- **Choose which connection is in use.** You can connect more than one mailbox, calendar or file store. One of each kind is marked **In use**; choose **Use this one** to switch. A reply or meeting that already waits for your approval goes from the connection it was prepared with.
- **A Join button for Teams meetings.** Today, Meetings and each appointment, on the web and on the phone, show **Join** for a Microsoft Teams meeting as they do for Google Meet.
- **Personal Finances can read an Outlook or IMAP mailbox.** An owner who allows mailbox monitoring under **Executive Office > Personal Finances** now has it read their own mailbox in use, whether Gmail, Outlook or a mailbox connected by IMAP. The form shows which mailbox will be read. It stays read only, and a business's monitored mailbox stays a Gmail connection.

### Changed

- **Who approves what from an own mailbox.** A reply, a meeting recap or a meeting on your own calendar is approved by you alone, whether you are an owner or an operator; nobody else sees or decides it. An observer account reads with its connections and does not send e-mail or add meetings.
- **Follow-ups for operators.** The daily follow-up proposal for overdue commitments is now also prepared for operator accounts, each from their own mailbox and each waiting for their own approval.
- **Clearer messages when a connection is removed.** Disconnecting says what happened at the provider: Google confirms the access is removed; for Microsoft the message says where to remove the permission in your Microsoft account; for a mailbox by IMAP the stored password is deleted.

### Fixed

- **Plans and add-ons in the Licensing Department open again.** The Commercial Catalog could fail to show plan and add-on prices; it now shows them and saves changes as before.
- **Figures that add up correctly.** The monthly cost total in the Capability Engine now adds every active capability instead of showing $0, and Company DNA no longer shows "NaN" as the return of a venture with no recorded cost. Prices, budgets, success rates and scores on other pages are read the same careful way.
- **A new venture price shows at once.** A price you add in Venture Commerce now appears under its product straight away, with the price id you need to start a subscription.
- **Security findings close when the problem is gone.** When the scheduled scan or the live-site check no longer finds something you had acknowledged, for example after a package was updated to a fixed version, the finding is now marked resolved. Findings you marked as not a problem, or granted an exception for, stay as you decided.

### Changed

- **Edit an add-on.** Each add-on in **Licensing Department > Platform Licenses > Commercial Catalog > Add-ons** has **Edit**. It fills the form with the add-on so you can change its prices or limits and publish a new version; its code and kind stay the same, and a subscription that already holds it keeps the version it bought.
- **License server set-up, step by step.** For vendors who run their own license servers, **Set up this license server** now also explains the shared upload token, shows the Cloudflare dashboard steps beside each command, links to two-step sign-in where it is needed, and lists the other settings of the server (sign-in protection, e-mail sending, the alerts address, bank transfer details and the backup key) with where each one goes.

### Upgrade notes

- Upgrade as usual from **Settings > System Updates** or with the upgrade script. One database update runs by itself during the upgrade; there is nothing to do by hand and no new setting. Connections that owners made before keep working and stay in use.
- **Administrators who use Microsoft.** To offer Outlook mail, Outlook calendar and OneDrive to your people, open your app at entra.microsoft.com under **App registrations** and:
  1. Under **API permissions**, **Microsoft Graph**, **Delegated permissions**, add `Calendars.Read`, `Contacts.Read` and `Files.Read`. The full list is then `offline_access`, `User.Read`, `Mail.Read`, `Mail.Send`, `Calendars.Read`, `Calendars.ReadWrite`, `Contacts.Read`, `Files.Read`.
  2. To let people connect personal Outlook.com, Hotmail or Live accounts, set **Authentication > Supported account types** to **Accounts in any organizational directory and personal Microsoft accounts**, and keep `MICROSOFT_TENANT=common` in `.env`.
  3. The redirect address stays as it is: your installation's address followed by `/api/connectors/oauth/callback`.

  If no Microsoft app is set up, the three connections are shown as "Not set up on this installation" and everything else works. The Admin Guide, "A person's own mailbox, calendar and files", has the steps for a new app.
- **Networks that restrict outbound traffic.** A mailbox connected by IMAP needs the api and worker containers to reach the mail servers people name on ports 993 (IMAP) and 465 or 587 (SMTP). On Kubernetes the chart's network policy now allows these ports (value `networkPolicy.mailPorts`); nothing to do unless your own policies restrict outbound traffic further. Gmail, Outlook and OneDrive use port 443 as before.
- **If you return to v4.120.0,** connections made with Outlook, OneDrive or IMAP since the upgrade are removed and are made again after the next upgrade. Google connections are kept.
- **The phone app** shows the Join button for Teams meetings after you download it again from **Settings, Mobile App** and install it over the current one.

## [v4.120.0] -- 2026-12-22

### Added

- **More documents where you can read them.** The product overview, the setup checklist, the Kubernetes guide, the release notes and the trademark notice are now on the **Docs** page beside the guides, in the `docs/` folder of the installer archive and on https://erezagent.com/docs/. A link from one document to another opens that document.
- **Your license arrives online.** Buy or renew in the customer portal at `license.erezagent.com` and enter the one-time activation code it gives you under **Settings > License and installation** (or give it to the installer: `bash install.sh --activation-code <code>`, `.\install.ps1 -ActivationCode <code>`, or the plan step of the web installer). From then on the installation checks its license once a day and installs a renewed one by itself: no file to handle and no restart. **Check now** checks at once, for example right after a payment.
- **What the daily check sends.** The installation id, the license id, the version, the time and a request counter (for a provider plan also the number of managed installations). Nothing about your business, your people or your usage. **Settings > License and installation** lists exactly these items.
- **Offline for a while.** A connected installation keeps working while the license server cannot be reached: the license it holds runs for up to 30 days after the last contact, then a calm notice counts down a further 30 days and names the day they end. When it is back online, full use returns within minutes, by itself. **Settings > License and installation** shows when the installation last reached the license server and how many days ago that was.
- **Limited mode keeps your work available.** When a license has ended past that time, or was paused, moved to another installation or disconnected, the installation goes into limited mode: everyone can still sign in, read, search, export, back up and recover, and nothing is deleted or hidden. New AI work, sends, automations, schedules and connectors wait and say why, with **Check now** and a link to the customer portal. A trial that ended is unchanged.
- **A site whose date was once wrong.** A site without internet that once ran with a much later date can be put right without support access: set the machine's date and time correctly, ask your vendor for a time correction for your installation id, and paste it under **Settings > Platform License > Enter License Key**. It works once, within seven days, on that installation only.
- **Sites without internet.** Set `LICENSE_SYNC=off` and use a license file as before. To get one, choose **Request a license file** under **Settings > License and installation**, paste the request (or upload its file) in the customer portal, and install the file you receive in the usual way. A file is made for this installation only.
- **Move a license, or disconnect an installation.** In the customer portal you can move a license to another installation (the new one is connected with the code the portal shows) or disconnect one. **Deactivate this installation** under **Settings > License and installation** frees its place in the subscription. A recovery onto a new machine keeps the license working, with no portal step.
- **An installation under another customer account.** When an installation should belong to another customer account, for example after a change of ownership, deactivate it under **Settings > License and installation** and ask your vendor to move it; then enter an activation code of the new account. The installation keeps all its data.
- **The customer portal.** Sign in with a link and a six-digit code sent by e-mail, with no password. A new account sends a short request and is approved by the vendor before it can see plans or buy; existing customers sign in directly. In the portal you choose a plan and add-ons, pay, see your orders, receipts and tax documents, manage your installations and license files, and export or delete your account. Paying by bank transfer or against an invoice is available: the vendor confirms the payment and the license reaches your installation at its next check. The portal is in English, Hebrew and Arabic.
- **The customer portal opens when the vendor is ready.** Until then every portal page says that it opens soon and gives `billing@erezagent.com` for buying and renewals; the vendor can also open it by invitation first. Installed systems are not affected: activation, the daily license check and upgrades work in every state.
- **Your own brand (white label).** When your license includes white label, the instance administrator sets the product name, the short name, the e-mail sender name, a light and a dark accent color, the logos and the icon under **Settings > Branding**, and whether customer pages show the "Powered by" line. The name and look appear on every page of the web app and the phone app, in the browser tab and the installed app, in the assistant's answers, the agents' drafts, notices, e-mails, Telegram messages, the guides and the authenticator label. A change shows at once on every open page, the Dashboard's neural view and the orb included, which take your accent color. Legal documents keep the vendor's name. Without white label in your plan, **Settings > Branding** and the partner phone app card under **Settings > Mobile App** say so and link to the customer portal, where you add it. If the license no longer includes white label, the standard name and look return and your saved brand is kept. A name holds only characters a reader can see and at least one letter or digit, and your name and look stay in force while the license cannot be read for a moment.
- **Claude Opus 5.6 and Claude Sonnet 5.6.** Both models are available, at the same prices as Opus 5.5 and Sonnet 5.5. A new installation uses them from the start: Sonnet 5.6 for everyday work and Opus 5.6 for planning and the Executive Board, and its built-in agents start on the current Claude models, so there is no proposal to approve on the first day. An installation you upgrade keeps the models it uses today and switches after the installation's administrator approves the update proposal in **Self-Improvement**; each new model is first tried once on your own Anthropic account, and the change can be undone in one step. A model you chose for an agent stays as it is.
- **Agents with their own Claude model.** An agent whose own model is Claude Sonnet 5.5, Claude Opus 5.5 or an earlier Claude model keeps it. Each workspace owner gets one proposal in **Self-Improvement**, **Move your agents to the current Claude models**, listing each such agent and the model it would get (Sonnet 5.6 or Opus 5.6). Nothing moves until you approve it, a rejection stands, and an applied proposal can be rolled back in one step. On an upgraded installation it appears after the administrator approved the new models, and only for the models that passed their check.
- **Claude Opus 5.6 and data retention.** Anthropic serves Claude Opus 5.6 only to an account that keeps request data for 30 days; an account with standard data retention already does. When your account does not, premium work is answered by Claude Opus 5.5 at the same price, and you are told why: in the **Readiness Check**, in the explanation of a model choice, and under **Newer models in the catalog** when the check of the update proposal did not pass. After you turn on standard data retention in the Claude Console, run the Readiness Check again or approve the proposal that is offered again within a day. The Admin Guide has the steps under "Current Claude models (v4.120.0)".
- **Same depth of answers on the standard model.** Claude Sonnet 5.6 by default works less on an answer than Claude Sonnet 5.5 did, so ErezAgent asks it for the level Sonnet 5.5 used. Everyday work keeps the depth you are used to.
- **Add-ons that fit your plan.** **Settings > Plan & Billing** lists only the add-ons your plan can buy and does not already have. White label is offered on Agency, Business and Business Plus, and is part of Provider and Enterprise; the partner phone app is offered once white label is part of your subscription.
- **A setup fee you see before you pay.** An add-on with a one-time setup fee, such as the partner phone app, says so on its row, and the review before payment shows the fee on its own line beside the recurring price.
- **Installers under a partner's name.** A partner package can place a `brand.env` file beside the installer, and the installers and the web installer then show the partner's product name in their messages.
- **A partner phone app.** When your license includes the partner phone app, your provider builds the app under your own name, icon and package id. The instance administrator uploads it under **Settings, Mobile App**, and the Phone app page and its QR code then offer it instead of the standard app. The app must be at least the version of the installation and not older than the one already uploaded, and later uploads keep the same package id; to change to an app with another package id, go back to the standard app first. When your license names the package id of your partner app, only an app with that package id is accepted, also on the first upload; otherwise the first upload sets it.
- **Edit an e-mail before you approve it.** On the web and on the phone, a waiting outreach e-mail, support reply, reply from your own mailbox, meeting recap or e-mail you asked for has **Edit**: change the subject and the text, then approve. The recipient and the sender cannot change. Every change is kept with the earlier text, who made it, when and from where, and the approval gets a new check code, so a Telegram card made before the change can no longer approve it. A personal e-mail can be edited only by the person it belongs to. Chat, voice and Telegram do not edit; before you approve an edited e-mail there, chat shows and voice reads the current text, and a batch approval leaves edited e-mails out. The approval shows the whole changed text, and when someone else changes an e-mail while its approval is open, **Approve** waits until the new text is on the screen.
- **Alerts on the phone that open what they are about.** Today on the phone now lists what needs your attention, the urgent items first, the same as the web app's Attention Feed. Tapping an alert opens its screen, and an alert that is settled on the web leaves the phone by itself.
- **Board reviews, Security findings and Customers on the phone.** Under **More**, owners read and decide Board reviews, see the open security findings, and open Customers: each customer's details and timeline, the leads, and **Reply**, which drafts an e-mail and opens its approval. The phone shows a Board review's reason in the language of the phone.

### Changed

- **Board reviews close by themselves.** A Board review that nobody decided closes when its cause is gone, when a newer review of the same matter replaces it, or after 14 days. The same situation no longer opens a new review every hour. Each closing is recorded as decided by the system, with the reason, and the review leaves open pages and phones at once. Reviews left open by earlier versions are closed by the same rule at the first run after the upgrade. A link to a Board review in a notice opens that review. A cause that could not be checked at that moment keeps the review open, and a review that is already closed can no longer be decided.
- **System updates read the signed release information.** **Settings > System Updates** learns about new versions from release information the vendor signs: first from `license.erezagent.com` and, when that gives no answer, from `downloads.erezagent.com`. It uses the information only when its signature checks out, and nothing needs to be set up. A version the vendor withdrew is never offered.
- **Release information only moves forward.** Once **Settings > System Updates** has read the signed information of a release, earlier release information is not shown as the newest again, and a version the vendor withdrew stays withdrawn.
- **Steady license checks.** If the license cannot be read for a moment, the page asks you to try again shortly, and a license that stays unreadable gives limited mode, so your data stays available. After an installation was disconnected in the customer portal, connect it again with a new activation code or ask your vendor for a new license.
- **Signed downloads.** Releases are downloaded from `https://downloads.erezagent.com/releases/<version>/`. The upgrade scripts and the web installer check the signed release information and the SHA-256 of the archive before they use it.
- **The images are checked against a signed list.** Every release publishes a signed list of its images and Setup programs. After the download, the install, upgrade and recover scripts and the web installer compare each image with that list and continue only when every image matches. On a computer without access to `downloads.erezagent.com`, copy `build.json` from the release folder and set `EREZAGENT_DEPLOY_BUILD_LIST` to its path.
- **A withdrawn version is not installed.** Before an installation or an upgrade changes anything, the installers read the vendor's signed list of withdrawn versions and offer only versions that are not on it. A rollback and a recovery are never held up by this check.
- **The activation code does not stay in `.env`.** Once the installation has connected to your subscription, the installer removes the used code from `.env` (and from the `.env` copies beside it); an upgrade does the same. When the installer continues with sudo, the code is handed over in a private file that is removed at once, never on a command line.
- **Vendor contact.** The trial and license screens point to the customer portal (`https://license.erezagent.com`) and to `billing@erezagent.com`. An `.env` that still holds the earlier defaults is updated by the installer and the upgrade.
- **What a license sets is enforced.** The number of workspaces a license allows is now applied: a new workspace beyond it is refused with a clear sentence, and every existing workspace keeps working. Registering a managed installation in the Provider Console needs a license with resale rights. Branding needs white label.
- **Sales drafts describe your company.** Outreach drafts, lead scoring and business pattern analysis describe your own company from your Company Foundation.
- **The web installer checks its own files.** When it starts, the Windows web installer checks the files it carries and works from a checked copy; if one is missing, for example after a security program set it aside, it says what to do.
- **American English everywhere.** The English of the web app, the phone app, the assistant, notices, e-mails and the guides now uses American spelling throughout (license, color, analyze, organization, enrollment).

### Fixed

- **Upgrades on an installation with several workspaces and no recovery key.** The upgrade now writes a copy of the database into your backup folder and continues, and prints the file and the steps to restore it. The steps, also for the copy a rollback takes, restore into a clean database, so the next upgrade starts from exactly the earlier state.
- **An edited draft is sent as approved.** The text that is sent is the text you approved, once, and a rejected or expired outreach e-mail no longer stays linked to its lead.
- **Sender names with a comma.** An e-mail sender name such as "Acme, Inc." is written correctly in the From line of the e-mails the installation sends.
- **Retrying an approved action.** An approval that is decided only in the web app is retried only in the web app too; the phone app says so.
- **An updated component for reading PDF files.** The component that reads the text of PDF files you upload is updated to its latest version. Nothing changes in how you use it.
- **Clearer security check results for the platform itself.** Labels in the platform's own code that contain the word "secret", and public signing keys, are no longer listed as possible secrets. A published notice about a part of an image library that the platform does not use is shown as reviewed, with the reason, until the library's next release.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point. The database is updated when the new version starts; a rollback undoes every step, and no business data is added.
- **Upgrading from v4.119.x or earlier.** The upgrade scripts of earlier versions look for the release in a place customers cannot reach, and **Settings > System Updates** of those versions does not announce v4.120.0. Give the script the archive address once.
  - Linux and macOS, in the install folder (by default `/opt/erezagent`): `cd /opt/erezagent` and then `sudo EREZAGENT_DEPLOY_ARCHIVE_URL=https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip bash installer/upgrade.sh 4.120.0` (leave out `sudo` when you normally run the upgrade without it).
  - Windows, in PowerShell as administrator, in the folder you installed from: `$env:EREZAGENT_DEPLOY_ARCHIVE_URL = "https://downloads.erezagent.com/releases/4.120.0/erezagent-deploy-4.120.0.zip"` and then `.\installer\upgrade.ps1 4.120.0`.
  - Or use the web installer of v4.120.0.

  The script downloads the release, keeps the installer files it replaces in `installer.backup-<time>`, and continues with the upgrade script of v4.120.0. A trial keeps its remaining days, and a license you have keeps working. From v4.120.0 on nothing needs to be set. The signature check needs OpenSSL 3 (on Windows it is found on the PATH or in Git for Windows).
- **Outbound access.** Allow outbound HTTPS (port 443) from the api and worker containers to `license.erezagent.com` and `downloads.erezagent.com` (the license check and the update check), and from the computer that runs the installation or the upgrade to `downloads.erezagent.com` (the release, the signed list of its images and the list of withdrawn versions are read from there). All of them follow `HTTPS_PROXY` and `NO_PROXY`.
- **New settings.** The upgrade adds `LICENSE_SYNC=on`, an empty `LICENSE_ACTIVATION_CODE` and an empty `LICENSE_TEST_NOW` to `.env`. For a site with no internet set `LICENSE_SYNC=off` and restart the api and the worker. `LICENSE_TEST_NOW` must stay empty. On Kubernetes the chart adds `configMap.LICENSE_SYNC` and `configMap.LICENSE_TEST_NOW`.
- **Your license.** A license file you already have keeps working to its end date, and nothing changes until you choose. To receive the license online from now on, get an activation code in the customer portal and enter it under **Settings > License and installation**.
- **Board reviews.** Open Board reviews that nobody decided are closed at the first run after the upgrade; they are listed on Executive Governance as closed by the system.
- **The phone app.** Download the app again from **Settings, Mobile App** and install it over the current one to get the new screens and editing before approval.
- **After the upgrade,** System Health shows 4.120.0 and migration head 706.
- **Kubernetes.** The chart's ingress now allows request bodies up to 260 MB (250 MB before), so a partner phone app of up to 256 MB can be uploaded. If your own values file sets `nginx.ingress.kubernetes.io/proxy-body-size`, raise it to `260m`; a reverse proxy of your own in front of the installation needs the same limit.
- **Claude models.** Nothing changes on the day of the upgrade. The proposal **Use the current models of each tier** appears in **Self-Improvement** for the installation's administrator within a day; approve it to move to Claude Sonnet 5.6 and Claude Opus 5.6, or reject it to stay on the models you use. If your Anthropic account has a zero-data-retention arrangement, read "Claude Opus 5.6 and data retention" in the Admin Guide first.

---

## [v4.119.1] -- 2026-12-19

### Added

- **Progress while a recovery point is taken and while a restore test runs.** Backup Center shows a progress bar with the step in progress (for example "Step 3 of 9" and "Now: Encrypting the database"), for points and restore tests you start, scheduled ones, and the point taken automatically before a restore. The bar moves only when a step has really finished. When a run stops, it shows the step where it stopped.
- **Every plan option on the platform owner's licensing screens.** The plan editor, the add-on editor, the managed-install form and the license dialogs now show and set every plan limit, add-on kind and plan feature: documents a month, live voice minutes, connected data sources, scheduled reports, meeting transcripts and the data engine included. The license update dialog lists what the chosen plan includes.

### Changed

- **Licenses follow every feature of their plan.** A license issued from a plan now carries each plan feature exactly as the plan states it, including Financial Administration and meeting transcripts. Licenses already issued are unchanged.
- **Clearer screen counts.** README and VISION now say "100+ screens in all, 93 of them in the side menu and 13 in its Core view", matching the UI Guide.

### Fixed

- **Removing a data-source or scheduled-report add-on.** Removing an add-on of the newer kinds (data sources, scheduled reports, documents a month, live voice minutes) now works.
- **Windows installer on a computer that already has ErezAgent's Linux environment.** Installing again with `-EnvFile` over an existing ErezAgent environment now completes: no "Unknown option" stop, no "Access denied" on the installer's own progress file, and the free-space check takes into account the space ErezAgent's disk already uses (it warns and continues instead of refusing).
- **ErezAgent starts right after installation on Windows.** The installer now starts the ErezAgent task at once, instead of waiting for the next Windows restart, so the services stay up after installation.

### Upgrade notes

- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.119.1` on Linux and macOS, `.\installer\upgrade.ps1 4.119.1` on Windows (PowerShell as administrator, from the folder of the new release), or the web installer. There is no database change, no new setting in `.env`, no new service and no new Helm value.
- **After the upgrade,** System Health shows 4.119.1 and migration head 695.

---

## [v4.119.0] -- 2026-12-18

### Added

- **Install on Windows without Docker Desktop.** On Windows the installer now turns on WSL 2, creates a dedicated Linux environment named ErezAgent with Docker inside it, and installs ErezAgent there. It checks the computer first (edition, memory, processor cores, free space, ports) and shows its plan before changing anything. When Windows needs a restart, the installer continues by itself after you sign in again. Supported: Windows 10 22H2, Windows 11, Windows Server 2022 and Windows Server 2025, on 64-bit Intel or AMD processors. Both `install.ps1` and the web installer work this way; in the web installer the first step is **Prepare this computer**.
- **ErezAgent starts with Windows.** A scheduled task starts ErezAgent when the computer starts and when you sign in, without storing a password.
- **Reachable from other devices on your network.** Ports 80 and 443 are forwarded to ErezAgent and allowed in the Windows firewall, so phones and other computers on your network can open it. Run the installer with `-NoExpose` to keep it on this computer only; you can change this later with the `expose` command of the ErezAgent host script.
- **Choose where the data is kept.** `-DataLocation` (or the Data folder field of the web installer) chooses the folder for ErezAgent's Linux disk.
- **Start from a settings file you already have.** A new installation can start from an existing `.env`, complete or partial: `-EnvFile` on Windows, a `.env` placed next to the installer, or the web installer's "Settings file to start from" field. Every value it sets is kept, and any setting it leaves out gets a fresh value. An installation that already holds data is never changed this way.
- **Local AI on the same Windows computer.** An Ollama or Voicebox server on the same Windows computer is reached at its usual address, with no change to its settings.
- **Advice for a local AI server on Linux.** When Ollama on the same Linux computer listens only on 127.0.0.1, the installer says so and shows the commands that let ErezAgent reach it.

### Changed

- **Windows installations on Docker Desktop keep working.** An installation that already runs on Docker Desktop is upgraded and rolled back as before. To move it to the new way, stop it with `docker compose down` and install again with `-EnvFile` pointing to its `.env`.
- **Upgrade and roll back from the folder of the new release on Windows.** `upgrade.ps1` and `rollback.ps1` in the release's `installer` folder recognise an installation in WSL and run the upgrade or rollback inside it.
- **Updating WSL is announced first.** When the installer needs to update WSL, it names the programs that run in WSL at that moment (for example Docker Desktop's containers), because an update briefly stops them, and asks before it continues. An unattended run does not update WSL while they run and says how to do it at a time that suits you.
- **Upgrades on Windows check the Windows drive too.** Before an upgrade, the free space of the Windows drive that holds ErezAgent's data is checked as well as the space inside ErezAgent's Linux disk.
- **Settings > System Updates says where to run the Windows command.** A line under the upgrade commands says to run the Windows one in PowerShell as administrator, from the folder of the new release you downloaded.
- **Clearer messages for an installation on Docker Desktop.** When Docker is missing or set to Windows containers, the installer now says that a new installation does not need Docker Desktop, and what an installation that already runs on Docker needs.
- **The built-in reading browser is part of source installations only.** It is not included in installer-made installations or on Kubernetes; leave its setting off there.

### Fixed

- **Shekel plan prices refresh again.** The daily US dollar / shekel exchange rate refresh failed because the rate service moved to a new address. It now uses the new address, so shekel plan prices no longer pause once a rate is stored. If prices are paused, the platform owner can still enter the day's rate under **Licensing > Plans**. The web app now shows only the rates your server stored and no longer asks the rate service from your browser.
- **Clear installer text on Windows.** While the Windows installer, upgrade or rollback runs inside WSL, lines, dashes and Hebrew or Arabic letters appear correctly instead of as groups of odd characters. The window returns to its own settings afterwards.

### Upgrade notes

- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.119.0` on Linux and macOS, `.\installer\upgrade.ps1 4.119.0` on Windows, or the web installer. There is no database change, no new setting in `.env`, no new service and no new Helm value.
- **Windows on Docker Desktop.** An installation that runs on Docker Desktop is upgraded in place from its install folder and keeps running there. To move it to WSL 2, keep a copy of its `.env`, take a recovery point if you may want its data, run `docker compose down` in its folder and install this release with that `.env`; the new installation starts with empty data unless you restore the recovery point.
- **Local AI on Linux.** If ErezAgent uses an Ollama on the same Linux computer that listens only on 127.0.0.1, the upgrade shows the commands that let ErezAgent reach it.
- **After the upgrade,** System Health shows 4.119.0 and migration head 695.

---

## [v4.118.0] -- 2026-12-16

### Added

- **Getting-started videos inside the app.** A new Videos screen in the web app (in Getting Started, in the Core view) and under More on the phone plays four short videos: What ErezAgent is, First setup, Start your business, and Chat and voice. They come with the application, so they play without reaching any other site, and on the phone without a connection. The videos are in English with English captions; in Hebrew and Arabic a note says so. In the Setup Wizard, a Watch how button beside a step opens the video that shows it. You can also say or type "open videos".
- **Write a new e-mail from chat and voice.** "Send an e-mail to dana@example.com saying ...", or to a customer by name whose address is on record, now writes the e-mail and shows it on an approval card in full: from, to, subject and the whole message. Nothing is sent before you approve it. It is sent from your own mailbox when it is connected, otherwise from the business mailbox, in English, Hebrew or Arabic. A spoken request is read back first ("I will prepare a new e-mail to Dana, saying: ...") and waits for your yes.
- **Reply to an e-mail from chat.** "Reply to Dana's e-mail saying ..." now drafts the reply in chat and voice, as it already did from the mailbox screen. Preparing a meeting brief and recording a meeting memo from chat work again too.
- **Ask about your goals and the Board.** "How is my goal doing?" and "What did the Board say?" are answered in chat and voice from the goal and the Board's review, in English, Hebrew and Arabic. "What needs my attention" also names a goal the Board reviewed that is waiting for your decision.
- **Start a new conversation.** A New conversation button above the Executive Office chat starts an empty conversation. The previous conversation stays in the history.
- **A mission shows the steps the agents ran.** A mission's Tasks panel now lists each step of its latest plan with its status, and "Show what this step produced" opens the result.
- **Give a metric your own names after approval.** An owner can name an approved metric in English, Hebrew and Arabic, so a question in any of these languages finds it, without approving a new version.
- **Findings show their figures as a chart.** The figures behind a finding are a chart with the periods named, the limit or target drawn as a dashed line and the period of the finding marked.
- **The Agent Network shows switched-off agents.** A new Disabled tile counts agents that are switched off, so Total equals Idle, Active and Disabled together.

### Changed

- **Built-in agents that receive work are switched on.** On an installation where a built-in agent that chat or the Board sends work to was still switched off, such as the market analyst, it is switched on, so a request reaches the agent it is meant for.
- **More daily room for the built-in agents.** Each built-in agent's daily token budget is four times larger where it still has the original value. A budget you set yourself is not changed, and monthly cost budgets stay as they are.
- **A month that has not ended yet is shown as "so far".** Charts draw its point hollow or its bar paler and label it "so far"; tables, the phone, chat and voice answers and the CSV, Excel and PDF exports mark it; a key-figure card compares it with the same number of days of the period before; monitors judge only periods that have ended; and the Board, Business DNA and Decision Lab use the latest period that has ended. The first days of a month no longer look like a sudden drop.
- **The result of work on a finding is measured from a period that has ended.** While the period is still running, the finding shows the figure so far and the day the result will be measured. The result names the months it compares, for example "Before: 16.67% (November 2026). Now: 33.33% (December 2026)."
- **Percentages are typed as percentages.** For a metric shown as a percentage, a monitor's limit or target and the figure to reach on a finding are typed as a percentage: 25 means 25%, with a hint under the field.
- **Names of people are protected by default.** A column that holds a person's name (full, first or last name, a customer or contact name, in English, Hebrew or Arabic) is now replaced by a stable code by default, so names never reach a page, an export or the assistant. Read the structure of an existing source again to apply it; a column you set yourself keeps your choice.
- **Months and quarters read as words.** "November 2026" instead of "2026-11" in findings, dashboard charts and tables and on the phone; a scheduled report's notice names its period in words, such as "The report for week 51 of 2026 is ready."
- **Answers about your figures read more naturally.** A comparison names the metric and says each figure once: "Inquiry conversion rate is 16.67% in November 2026; in October 2026 it was 34.38%. It fell by 17.71 percentage points." It also says where both figures come from. A spoken "why did ... drop" says the figure, the earlier figure and how it moved, then the source.
- **Asking for a way to make money gives an honest answer.** When you ask ErezAgent to find something that could earn a certain amount, the answer lists each idea with what its source says, a link to the source, how strong the evidence is and whether anyone is shown paying for it. It no longer adds prices or promises the research did not find, and the amount you named stays your target rather than an estimate for each idea. In the Executive Office you can reply with an idea's number to send it to the Executive Board for review.
- **A long chat request is given time to finish.** The Executive Office waits up to 15 minutes for an answer, and while it works it says "Still working on it. Some answers take a little longer."
- **The content practice fits any business.** "Technical content marketing" is now "Content marketing", written for customers and partners of any business.
- **Clearer Getting Started steps.** "Activate your Company Foundation: create its Constitution" and "...: choose a company priority" replace the shorter labels, and "Shape a goal first" is offered only until a goal is stated.

### Fixed

- **Installing or upgrading downloads the data gateway without signing in.** The data gateway service, added in 4.117.0, could only be downloaded with a registry sign-in, so an installation or an upgrade to 4.117.0 or 4.117.1 stopped when it tried to download it. It is now available to everyone like the other services, and a release is no longer published while any of its services cannot be downloaded this way. If an earlier upgrade stopped at this step, run the upgrade again.
- **Skills keep their safety label after going back to an earlier version.** After an installation was rolled back to a version before 4.107.0 and upgraded again, some skills added later, such as scheduling a meeting or sending through Slack, Outlook or Zoom, were labelled as only writing in ErezAgent instead of reaching outside it. The upgrade restores their labels, so they are treated as reaching outside again.
- **Spoken read-backs are read in full.** The live voice could answer a read-back ending in "Say yes to confirm." with "Yes." instead of reading it. Now the first words are checked before any sound plays, and a part that was not read as written is spoken by the standard voice.
- **A spoken request that opens a page finishes its answer first.** After a spoken "yes" that creates a dashboard, the answer is said before the page changes; before, the page changed at once and the answer was cut off.
- **A chat turn that created a dashboard no longer breaks the conversation panel.** The new dashboard shows as a "Dashboard Created" card.
- **A spoken question about your figures stays on the answer.** In the Executive Office the page no longer moves to Metrics, so you see the figures and where they came from. A dashboard made or opened by voice still opens.
- **Words said while the assistant is busy are not lost silently.** The assistant says "I could not hear you while I was preparing the answer. Please say it again.", and such words are never taken as a "yes".
- **A voice conversation keeps listening after a reply that is not spoken,** and a quick "yes" right after a reply is heard. The command bar no longer shows or stops the recording of a voice conversation.
- **A dashboard asked for by voice or chat without a chosen venture** is made in the venture its metrics belong to, with the chart you named for each figure.
- **Asking to plan something no longer turns into a request to launch a goal,** and when a step needs a business and none is selected, the answer asks you to choose it.
- **Approval cards are written in your language and name things plainly.** The approval for a build in Build My Business, its rollback preview, and the approval for an e-mail show titles and readable sentences in English, Hebrew and Arabic. A message sent through a connected mailbox says "Sent through: Gmail" with the connector's name. The approval to connect a database is labelled "Data source". An approved e-mail is no longer titled "waiting for your approval".
- **Build My Business names everything by its title.** Record types, roles, rules, fields and steps are shown by their names in the impact, the migration plan, the change set, the build progress and the rollback preview; each gap is listed once; a section that is incomplete is not regenerated into an empty rule; and a rule's task with no assignee goes to the person who built it.
- **Approving or rejecting is counted once.** It is listed once in Live Events and lowers the count of waiting approvals once.
- **A budget alert closes when it should.** An agent's token-budget alert closes when its day is over or its budget was raised, each agent has its own alert, and the alert names the agent. A used-up budget is answered with a clear sentence instead of a general error.
- **Live Events reads as sentences** for 52 more kinds of events, and skills and agents are named by their names in the chat and the orb.
- **The Command Center counts match.** "N ACTIVE / M TOTAL" counts switched-on agents, as the network does; the CEO cards read in your language and money format, show "No data yet", "No payments recorded yet" or "No deals yet" instead of a zero, and show a change in percent only when there is an earlier period to compare with.
- **Getting Started counts a goal the Board reviewed,** and the Board Room lists every goal the Board reviewed. A goal to win customers or revenue is set to "increase" instead of "reach exactly", and a goal that names an existing venture stays in it.
- **A mission's card shows its real stage** (in progress, waiting, blocked, completed) instead of "N/A", on the web and the phone.
- **The agent details panel** says the skills are loading instead of "No skills granted" while they load.
- **Business data pages show that a list is loading** when you choose another venture or status, instead of briefly showing the previous list or saying there is nothing.
- **Dashboard charts and cards.** A chart of a percentage shows percentages on its axis; the last month's label stays inside the chart; the note under a chart no longer covers "Show the figures as a table"; a large figure stays on one line; a long list of periods shows the newest ones ("Latest 12 of 18"); and on the phone a period that has not ended is drawn hollow.
- **Business data details.** "Ask for approval" appears only on a source that still needs it; Propose a metric offers only columns a metric can use and keeps what was proposed from the business model; a note made without an AI model because AI-analysis consent is off says so and where to turn it on; a request to start work on a finding that waits for approval shows on the finding; a report delivered in the app also stays in your Notices with a link to the dashboard; an open list of schedules shows the new next run after a report runs; a dashboard whose only schedule was stopped says it has no schedule; "Open metrics" under an answer opens that metric; and the first figures after a quiet period no longer wait two seconds or more.
- **Plan limits are current.** The line that shows how much of a limit is used (scheduled reports, routines, data sources, MCP servers, browser tasks) is read again each time it is shown and right after something is switched on or off.
- **Long replies are shown from their first line,** and the model-answer footer says "written by a model from what it looked up; check the details".
- **Voice Mode** shows a voice message under the LISTENING label instead of on top of it.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. One database change of this release cannot be undone by a rollback: it removes a Getting Started milestone that the readiness self-test recorded by mistake. To go back to 4.117.1, restore the recovery point taken before the upgrade.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.118.0` on Linux and macOS, `.\installer\upgrade.ps1 4.118.0` on Windows, or the web installer. There are no new settings, ports or services. The web app image is about 140 MB larger because it includes the getting-started videos, once for the web app and once inside the phone app it offers for download; the phone app itself is about 70 MB larger.
- **What changes for your agents.** Built-in agents that receive work are switched on, and each built-in agent's daily token budget is four times larger where it still has the original value. Budgets and switches you set yourself are kept. To review them, open **Agent Network**.
- **The phone app.** Update the phone app to see the Videos screen and the new labels.
- **After the upgrade,** System Health shows 4.118.0 and migration head 695.

---

## [v4.117.1] -- 2026-12-12

### Fixed

- **"Why" questions about a figure get the explanation.** Asking "Why did inquiry conversion drop in November?", "What happened to revenue last month?" or the same in Hebrew or Arabic now answers with the figure, the period before it and the change, instead of the figure alone.
- **A comparison says how much the figure moved.** "Compare revenue in November with October" and "How did conversion change since last month?" now say whether the figure went up or down and by how much, and for amounts also by what percentage.
- **A metric is found by most of its name.** Asking about "inquiry conversion" or "the conversion rate" now finds a metric called "Inquiry conversion rate".
- **An alert on a rate keeps the level you named.** "Alert me when inquiry conversion falls below 25%" now watches for the rate going below 25%, instead of for a change of 25%. For other figures, "rises by 10%" or "drops by 15%" watches for a change in that direction.
- **A scheduled report keeps the day and time you named.** "Send me the sales dashboard every Monday at 8:00" now sends it on Mondays at 8:00 in your own time zone, and the reply names the day, the time and the time zone. A day of the month, such as "on the 5th of every month", is kept too, in English, Hebrew and Arabic.

---

## [v4.117.0] -- 2026-12-11

### Added

- **Data sources: the first part of working with your own business data.** An owner can register a PostgreSQL, SQL Server, MySQL or MariaDB database, a REST connector of the workspace or an MCP server as a data source of one business, or of the whole workspace and then share it with chosen businesses. The login is saved encrypted and is never shown again. A connection check reports whether the database can be reached and whether the login can only read; a login that can change data cannot be activated, and a ready-made script for creating a read-only login is offered for each database type. Nothing is read from a source until the owner approves its activation, and the approval shows where the data is, which login reads it, what may reach an AI model and the limits. Changing any of these later asks for a new approval; a new password for the same login does not. The owner decides who may view, query, export or use each source. The pages for sources, metrics, dashboards and findings are described in the User Guide and the Administrator Guide.
- **A data source shows its tables, and nothing is open until you open it.** After a source is activated, the platform reads its structure: the tables, the columns and how they refer to each other, never the data itself. No table can be used until the owner allows it, and a table that appears later starts as not allowed too. Every column gets a treatment by its name and type, in English, Hebrew and Arabic: shown, masked, replaced by a token that still allows counting and joining, or blocked. E-mail addresses and phone numbers are masked, identity and account numbers become tokens, and passwords and keys are blocked. The owner can make a column stricter at once; showing a column more openly than the standard setting asks for a new activation approval that names the column. An operator can propose a change, and the owner decides. The structure is read again once a day; when a table or a column that is in use changes or disappears, the platform records what changed, and a source that stops answering is marked as unreachable after five unanswered requests in a row, is not asked again while it is down, and returns to use by itself within about a minute of answering again. A refused login, a replaced certificate or a changed address sets the source aside until the owner checks and approves it again.
- **Your tables in your business's own words, and figures you approve.** From the tables you opened, the platform proposes what they mean for your business: what each table holds, how the tables refer to each other and which figures are worth following. Every proposal says how it is known: stated by your database, likely from the names, or a suggestion to check. What the structure cannot tell is asked as a short question with choices, a few at a time. A metric is a definition you can read: what it counts, from which tables and under which conditions. It is tried on your data first, and only a definition the owner approved produces a figure. Every figure names the definition and the source it came from, and a figure that cannot be computed says so with the reason instead of showing zero. When a table or a column that a metric reads changes or is closed, the metric stops and says why, and the activity history shows the change, who made it and what it stopped. An owner can let a person with read-only access see the figure of one metric.
- **Ask about your figures in your own words.** Ask a question such as "What was revenue in March 2025 in shekels?" in English, Hebrew or Arabic and get the figure of the metric you approved, with where it came from: the metric and its version, the data source and when it was read. You can give a metric the words your business uses for it. A period can be a month, a quarter, a year or "last month". When two metrics fit the question, you are asked which one you mean. When no approved metric answers the question, the answer says so and no figure is made up.
- **Figures from a REST connector or an MCP server.** A metric can also read a source that has no tables: one read operation of a REST connector, or one read-only tool of an MCP server. It is the sum, average, smallest or largest value of one returned column, or the number of rows returned, calculated exactly. Like every metric it is tried first, approved by the owner, and read again each time its value is asked for. An operation that could change something is never used. The activation approval of an MCP server lists by name the tools it may use, and only those tools are called; a tool the server adds later needs a new approval. Values in the returned rows, such as e-mail addresses, phone numbers and identity numbers, are partly hidden or replaced by a code in the same way as values from a database.
- **Figures calculated from other figures.** A metric can be the difference or the ratio of metrics you already approved, for example gross margin from revenue and cost of goods. It can be approved only after its parts, and its value shows the parts it was calculated from. A value can also be asked for one value of a column, as the first so many by size, and for a named period.
- **Explore beyond the approved metrics, clearly labelled.** An owner, and an operator the owner allowed, can ask a question no metric answers or run a read-only statement on a data source. The answer is marked as exploratory and is never presented as an approved figure. Only tables and columns you opened can be read, protected columns keep their treatment, and a statement that would change anything is refused. Statements can be saved and run again.
- **A record of everything that ran.** Every question and statement that reached a data source is on record: who asked, what ran, how many rows came back, how long it took, and why a request was refused. Results are kept for a few minutes so the same question does not load your database twice; a result is never shown to another business or to someone with a different view of protected columns. These kept results are left out of backups, recovery points and the database copy a rollback takes.
- **Explanations that stay with the numbers.** "Why did revenue change?" is answered from the computed figures: the value, the earlier period and the change. When an AI model writes the explanation, every number in it is checked against the computed figures, and an explanation that does not match is not shown. When your data may be processed by a local model only and none is set up, approved figures are still answered and the answer says a local model is needed for the rest.
- **Dashboards built from your approved figures.** A dashboard belongs to one business and holds KPI cards, bar, line, area and pie charts, tables and notes. A KPI card shows its value, the change against the previous period or the same period last year, and a small trend line. A date range and filters apply to the whole dashboard, and a chart can be opened to the rows behind it by a person who may explore. A figure that cannot be computed says why; when an earlier value is shown instead, it is marked as not current. Every change is kept as a version: undo the last change, or go back to any earlier version.
- **Share a dashboard and export it.** A dashboard is shared by giving a role, a person or a staff role permission to view it or also to export it; nothing is private to one person. An export is an Excel workbook, a PDF or a CSV file in English, Hebrew or Arabic, right to left for Hebrew and Arabic. Each widget gets its own sheet with real numbers and dates, and a provenance sheet names the metric and its version, the data source and when the data was read. A value that looks like a spreadsheet formula is written as plain text. Exports are recorded in the activity history and kept for 30 days.
- **Dashboards that refresh by themselves, and reports on a schedule.** A dashboard, a saved query or a metric can be refreshed every few minutes, every hour, every day, every week or every month, in the time zone you choose. A dashboard can also be sent as a report each day, week or month to people of the workspace (in the app, by e-mail, on Telegram or on the phone) as an Excel workbook, a PDF or a CSV file in English, Hebrew or Arabic. Telegram receives the file itself. Each person receives a report once per period, and only when they may view the dashboard. A report to an address outside the workspace is an e-mail that waits for your approval first. A schedule can be paused, resumed or run now.
- **A saved query runs on a schedule only after the owner approves it.** The approval covers the statement, the tables and columns it reads and the protection of the data source. When the statement or what it reads changes, the schedule waits and asks the owner again once. When the data source only becomes stricter, the schedule carries on. When the data source is not in use, the schedule waits and continues by itself once the source is active again.
- **When a data source changes, your figures follow it with your approval.** When a connected database renames a column or changes its type, every metric that reads it stops with the reason, and the schedules that use it pause. Where the change can be followed exactly, for example a column with a new name, a new version of the metric is prepared and waits for your approval; nothing changes until you approve it. A metric that cannot be followed is named in Attention so a person can define it again. Paused schedules continue by themselves once what they read can be computed again; metrics the change did not touch keep running.
- **Schedules after a restore.** After a business is restored from a recovery point, every schedule is paused until you resume it, and every data source asks to be checked before it is read again. A report that was waiting or being sent at the moment of the recovery point is listed in the recovery review, where you decide whether to send it again; a report already sent is never sent a second time by itself.
- **Your data features in Plan & Billing.** Working with your own business data is part of every plan: Starter, Builder and Agency include one data source and five scheduled reports, Business five data sources and fifty scheduled reports, and Business Plus twenty data sources and 250 scheduled reports; Enterprise has no limit, and a trial includes the Business Plus level. Two add-ons are available on every plan: +5 data sources ($49 a month or $490 a year) and +50 scheduled reports ($19 a month or $190 a year). Plan & Billing shows how many data sources and scheduled reports you use. When a plan's places are used, a new data source or report waits and the screen says what to do; nothing you already have is stopped or deleted.
- **How long the data history is kept.** The record of what ran on a data source, and reports that were already sent or settled, are kept for 365 days unless the owner chooses between 30 and 3650 days. Older entries are removed once a day, and only when a recent backup exists. A report that is still waiting or being sent is never removed.
- **Dashboards for your business staff.** A staff member of a business can open the dashboards the owner shared with their staff role, read only, on a new Dashboards page. A staff role can be given the Dashboards page and the right to download a dashboard; a download also needs the dashboard to be shared for export. A staff member never sees a dashboard of another business.
- **Dashboards on the phone.** **More > Dashboards** lists the dashboards shared with you and opens one to read its key figures, charts and tables, with the source and age of every figure and the period it is saved with (the period is changed in the web app); a staff member sees the dashboards of their own business on a Dashboards page when their role includes it. An answer that is not an approved figure is marked exploratory, in English, Hebrew and Arabic.
- **Dashboard figures in a business workspace view,** as a KPI card or a chart.
- **Dashboard history in your language.** Each entry of a dashboard's version history (created, a widget added or moved, filters changed, restored) is shown in English, Hebrew or Arabic.
- **Your data in a personal data request.** A person's export and erasure now cover the data features: data sources, metrics, dashboards, saved queries, schedules and report recipients. Erasure removes the person from what they created, from report recipients and from past deliveries, and removes the grants given to them; kept results and exports of the workspace are cleared too.
- **Watch your figures and be told when something needs you.** A monitor watches one approved metric: a limit it should not cross, a change from one period to the next, an unusual value compared with its own history, the distance from a target, or figures that are out of date. It checks once a day, or on its own schedule, and a monitor can follow each value of a dimension separately. What it finds is shown with its evidence: the figure, the limit, the period, the metric and its version, and the data source with the time it was read. A figure that cannot be read changes nothing; it is never treated as zero. A finding appears in Attention and in Business Pulse, and closes by itself once the figures are back within their limits. Findings of the same business that move together are shown side by side.
- **From a finding to work, and to its result.** A finding proposes a next step. Starting work on it, as a task for yourself or a hand-off to a person of the workspace, or by linking it to a Decision Lab scenario, waits for the owner's approval. On the day you choose, or once the task is done, the figure is measured again and the result is recorded as improved, unchanged or worse, with the numbers.
- **Your approved figures where decisions are made.** The Executive Board sees the newest figures of a business's approved metrics, with their version, source and time, and the open findings; a data source whose setting does not allow figures to reach an AI model is left out and named. Business DNA sees the recent trend of the same figures. Decision Lab can use an approved metric as a measured input, shown as verified while its figure is current, and a watch can follow it.
- **Risk in connected data on the customer's page.** When a monitor follows the values of a customer dimension, a value that matches one of your customers links its findings to that customer, and the customer's page shows "risk in connected data".
- **A workflow can start from a finding,** filtered by its kind, its severity, its department or its business.
- **New customer findings reach Attention.** A new finding on a customer's page now also appears in Attention and in Business Pulse.
- **Your figures in chat and voice.** Ask the Executive Office, by typing or speaking, in English, Hebrew or Arabic, for the value of an approved metric, a comparison with an earlier period or how a metric is calculated, and the answer comes from the same approved figures as the Insights page, with where each figure came from. You can also ask which dashboards you have, open one, hear the open data findings or the state of your data sources. Creating or changing a dashboard, watching a metric, proposing a metric or sending yourself a report on a schedule can be asked for in words too; when the request is not clear you are asked first, and a spoken request is read back and waits for your yes. A person with read-only access can ask but not change anything, and a report requested in chat goes only to you.
- **The AI team works with your approved figures.** Agents can read the approved metrics, findings and data sources they were given access to, and propose a metric, a dashboard, a monitor or a next step on a finding. An agent quotes a figure only as the engine gives it, never calculates one itself, and cannot change anything without a person; a report to an address outside the workspace always waits for your approval. Agents see a short list of the approved figures they may use in their working context.

- **Pause automatic AI work.** The owner can pause the AI work that runs on a schedule, such as the morning briefing, activity summaries, background analysis and search, with one switch in Settings. While it is paused, scheduled work makes no AI calls and uses no AI tokens for the workspace. Work a person starts is not affected: chat, voice, Telegram, the missions and skills you run, and approved actions. The Executive Office says the morning briefing is paused and lets you write today's briefing yourself. When you turn it back on, each job runs again at its next scheduled time. The switch is off by default.
- **A daily safety limit for automatic AI work, and what it spent.** Settings and the Usage tab of the AI Resource Manager now show what automatic AI work spent this month and, separately, what work people started spent. Automatic AI work stops for the rest of the day once it reaches a daily safety limit of $0.20 for the workspace, and the owners are told once; the owner can change the limit. This is a safety limit, not an expected cost, and work a person starts is never limited. An automatic task that asks the AI the same question again and again is stopped, and the owners are told.
- **New analytics agents can read your business figures.** An agent you add to the Analytics department now receives the six skills that read metrics, findings, data-source status and answers about your data. Building dashboards, scheduling reports and proposing next steps stay skills you grant yourself, and what an agent may see is still decided by each data source's own permissions.
- **Choose how a metric's figure is written.** When you propose a metric, you choose its unit from a list: a count, a share (shown as a percentage), a percentage, an amount of money, seconds, minutes, hours or days, or a unit you type yourself. Answers, cards and findings then write the figure that way in English, Hebrew and Arabic.
- **Finding your business data.** Metrics and Dashboards are now in the short menu. The Credentials tab of the Connector Center has a Databases card that takes the owner straight to adding a data source. Until the first figures are in place, the Metrics and Dashboards pages show the three steps from your own database to a dashboard (connect a database, approve metrics, create a dashboard), which step is next and a button for it. On the phone, the owner's empty Dashboards list shows the same three steps and which one is next.
- **GPT-6.3 Astra.** OpenAI's newest Astra model is available as a choice for an agent or a kind of work: $8 input and $40 output per million tokens, cached input $0.40, with a window of about one million tokens. GPT-6.2 Astra stays available. Software engineering, frontend engineering and computer use move from GPT-6 Astra to GPT-6.3 Astra only after the instance administrator approves the proposal **Use the newest model of each model line for these capabilities** in Self-Improvement; each model is checked live on your own OpenAI account first, and the change can be undone in one step.

### Fixed

- **A recovery test with your recovery key runs.** On an installation whose credential encryption key was written in the older base64 form, a recovery test where you entered your recovery key stopped with "The handed-over recovery key could not be read." The key you enter now reaches the test as it should; nothing needs to be changed in your settings.
- **A "yes" runs in the business it was asked in.** When you confirmed a change you had asked for while a business was selected, the confirmation could run without that business for some businesses, and the change then failed. It now always runs in the business the question was asked in.
- **The Executive Board no longer meets again and again for the same unchanged situation.** A situation that calls the Board, such as open security findings or a drop in revenue, now calls it once; it meets again only when something new or clearly different appears, and not more often than a few times a day.
- **Automatic work costs less when nothing is happening.** The health summary and the activity summaries are written again only when something changed, and the paid web searches of the morning briefing and the competitor scan are left out while nobody has used the workspace for a day. Every AI call of automatic work is now labelled with what it was for, so the usage figures show it.
- **Hebrew and Arabic documents line up on the right.** Paragraphs of a generated Word document, and of the PDF made from it, in Hebrew or Arabic now start at the right margin, as they should; before, the text read right to left but sat against the left margin.
- **A connector you define yourself can belong to one business.** A workspace-defined REST connector can now be created for one business; its access key is then kept and used for that business only.
- **A spoken "yes" in a live voice conversation is answered at once.** When you spoke while the assistant was still working on something you had said before, your next answer, such as the "yes" to a meeting it read back, waited until that earlier request was finished. It is now answered straight away. The voice timing in the server log also shows each step of a live conversation, from the end of your speech to the first sound of the answer.
- **Hebrew and Arabic text on the phone is no longer cut off.** Lines of text in Hebrew or Arabic letters are taller, so marks and points show in full, and a long label in a status pill wraps instead of being cut.
- **Hebrew and Arabic lines on the phone start on the right.** On a phone set to Hebrew or Arabic, a line written by a person or read from a source, such as a name, a message or the source of a figure, starts on the right again, and a sentence that begins with an English word, such as "ErezAgent is not answering right now", reads right to left. The first and last labels under a bar chart sit under the first and last bars.
- **A message with an invisible control character is answered.** A chat or spoken message, or a skill request, that carried an invisible null character stopped with a technical problem. The character is now kept as a visible placeholder and the request is answered.
- **The readiness check confirms a working OpenAI key.** The short test question the readiness check sends was refused by OpenAI as too short, so a working OpenAI key was shown as failed and the check answered with another provider. The test question now meets OpenAI's limit.
- **The owner account shows your name and e-mail.** The owner account of a new installation kept the placeholder name "Owner" and the address owner@localhost although the installer asked for your name and e-mail. They are now filled in from the installation settings when the service starts; a name or address you already changed is kept.
- **Voicebox is offered only where it is set up.** The voice provider list showed Voicebox as available on every installation. It is now listed only when its address was changed from the default or a voice profile exists.
- **Connecting Google Calendar and other sign-in apps explains what is missing.** When sign-in with Google, Facebook, X, TikTok, LinkedIn, DocuSign, Slack, Microsoft or Zoom is not set up on an installation yet, the Connectors page now says so on the card, and pressing Connect explains in the language of the interface that an administrator adds the sign-in details and where the steps are, instead of showing a technical error. The Admin Guide describes how to set up one Google sign-in app for Gmail, Google Calendar and Google Drive.
- **Business terms in Hebrew and Arabic are kept when the data model is proposed.** When an AI model suggested several Hebrew or Arabic names for one table, preparing the proposed data model stopped with a technical problem. Every suggested name is now kept, and a name suggested twice is kept once.
- **A chart you ask for is the chart you get.** Asking in chat to add a figure "as a bar chart" or "as a table" to a dashboard added it as a key-figure card. The chart you name is now used; without one it is still added as a key figure.
- **Refreshed dashboards and the Board show the newest figures.** A scheduled refresh read a key figure's month line and comparison from a short-lived saved copy, so a refreshed card, and the figure the Executive Board and Decision Lab read, could show older data than a monitor had just measured. A refresh now reads everything from the data source, and an older reading never replaces a newer one.
- **The AI-analysis consent shows who granted it by name.** The privacy card in Settings showed an internal identifier after "granted by". It now shows the person's name.
- **Approval cards name the mail service plainly.** The approval for an e-mail sent through a connected mailbox showed an internal code after the service name. It now shows only the service, for example "Via: gmail".
- **The security scan no longer reports harmless matches in the platform's own files.** The server's copy of the Hebrew and Arabic interface sentences, the name of a sign-in method, the descriptions of how passwords are removed from logs and the checksums of the data engine's test data were reported as possible secrets. They are no longer reported, and a real secret next to them is still found. After the upgrade, the next scan closes these items on the Security page by itself.
- **Figures in chat and voice answers read naturally.** An answer now writes a share as a percentage, money with its currency sign, large numbers with separators and times in minutes, hours or days in the language of the answer, instead of a long raw number with a unit code after it. A spoken answer says the currency in words.
- **"Why did it change between the last two quarters" compares both quarters.** Asking why a metric changed between two named periods now answers with both figures and the change between them, also when your data may be processed by a local model only; before, only the total and the definition were given. A written explanation is shown only when it is in the language of the answer, and when a period has no figure the answer says so instead of asking a model.
- **A finding without a period reads as a whole sentence.** A finding on a figure that covers all time no longer ends with an empty "for".
- **Your personal Gmail, Calendar and Drive card speaks the language of the screen.** The sentences that say what the assistant can read with each connection now follow the language you chose for the interface.
- **Every button of the command bar fits on a phone-sized screen.** On a narrow window the command bar is more compact, and the send button is no longer cut off.
- **No error while a business has no data model or subscription yet.** The Metrics page and Plan & Billing now treat "nothing set up yet" as a normal answer instead of an error.
- **"Change the dashboard" means the dashboard you are talking about.** A request in any language to change a dashboard without naming it now uses the dashboard you just created or opened in the conversation; when it is not clear which one you mean, you are asked, with the titles to choose from.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. Every database change of this release can be rolled back.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.117.0` on Linux and macOS, `.\installer\upgrade.ps1 4.117.0` on Windows, or the web installer. The upgrade downloads one more service, the data gateway (about 125 MB), which is the only part that ever talks to a business database you connect. The database updates add the tables for data sources, metrics, dashboards, reports and findings, the new skills and the plan limits; they insert no sample, customer or business rows.
- **New settings are added for you.** The upgrade adds `DATA_GATEWAY_URL` and `DATA_GATEWAY_INTERNAL_TOKEN` to `.env` and creates the token. There is nothing to edit. To let the data gateway reach a database on your own network, add that network to `DATA_GATEWAY_CUSTOMER_NETWORKS`; the Admin Guide explains how.
- **Automatic AI work has a daily safety limit.** After the upgrade, automatic AI work stops for the rest of the day once it has spent $0.20 for the workspace, and the owners are told once. Work a person starts is never limited. The owner can change the limit, or pause automatic AI work, under **Settings**.
- **Plans.** A subscription you already have keeps everything it had, including unlimited data sources and reports. New subscriptions follow the new plan limits, and the two add-ons are in the catalog.
- **Kubernetes.** The data gateway is off in the Helm chart until you set `dataGateway.enabled: true`.
- **The phone app.** Update the phone app to see dashboards on the phone.
- **After the upgrade,** System Health shows 4.117.0 and migration head 691.

---

## [v4.116.1] -- 2026-12-05

This release makes a working day with the assistant go through from the morning to the evening, in English, Hebrew and Arabic: a meeting arranged by voice is booked by your own yes, approval cards read like sentences with your local time, "What needs my attention?" gives one ranked answer, notices link to their place and close when the matter is settled, Today shows your business tasks, and a mission writes the customer e-mail it planned and completes.

### Fixed

- **A meeting by voice, from the request to the booking.** The assistant understands an hour said in words ("at ten", "ten o'clock", "half past nine", "tomorrow morning at ten") in English, and an hour at the end of a Hebrew or Arabic sentence. A first name is enough when it points at one person of the business ("Dana" is Dana Levi); when several people match, you are asked which one, with one button per person. A name written in another alphabet is offered as "Did you mean ...?" with buttons. A time that is taken, outside opening hours or too soon is said before anything is read back, with up to three free times near it to tap. The booking is titled with the person's name and linked to that customer's open deal when there is exactly one.
- **A reply never shows an internal word.** When the assistant cannot do something, it says why in a sentence. A reply no longer carries a technical code or part of an identifier.
- **Approval cards read like sentences.** A card names what will happen ("Book the meeting "Kitchen quote" with Dana Levi") and lists the facts you decide on: names instead of identifiers, whole numbers without ".0", and times in your own time zone. The same card reads the same way in English, Hebrew and Arabic on the web, on the phone, in Telegram and in e-mail.
- **A booking that worked is recorded as done.** The history of Approvals shows a completed booking as completed. When an approved step could not be carried out, it is recorded as not done and the conversation tells you why in plain words.
- **"What needs my attention?"** The answer is one ranked list: approvals waiting for you, your overdue and due tasks, today's meetings and what your business needs, also when a business is selected. The next setup step is mentioned only when nothing else needs you. "Just the urgent one" answers with the single most urgent item. A "no" with nothing open is answered as such, and in the language you used.
- **Notices link to their place and close by themselves.** Every notice opens the approval, the meeting, the customer or the mission it is about. A new approval gets a notice at once. A notice closes when the approval is decided, the meeting is cancelled or its preparation is ready. A customer you e-mailed or booked a meeting with is no longer reported as not contacted, and a customer never contacted is described in words.
- **Today shows your business tasks.** Beside your personal tasks, Today lists the business tasks assigned to you, with overdue ones marked, on the web and on the phone. Your personal tasks stay private to you. The phone shows the right number of active missions, and the Today text follows your screen language.
- **The client's history in sentences.** A customer's history shows a booked meeting, a cancelled one marked as cancelled, a confirmed meeting outcome and an e-mail that was sent, each as a readable sentence in your language.
- **The Board runs on the premium model, and the explanation is accurate.** A new installation runs the Board's deliberation on the premium model. On an installation you upgrade, the instance administrator approves one proposal first (see the upgrade notes). "Why did you use that model?" answers about the previous reply, and says when no model was needed; "Which model did the Board use?" answers about the Board. The reason names the kind of work the choice was made for, and the button opens the Routing tab.
- **A goal in plain words.** "Win three new kitchen projects this quarter" is understood at once: the number, what is counted and the end of the quarter. A short answer such as "This quarter" or a date updates the brief. The business selected on the screen stays the goal's business unless you say otherwise. Goal shaping asks and answers in Arabic as well.
- **Launching a goal.** The reply to a launch says what the Board already decided, carries a button that opens the approval, and arrives sooner. A launch card no longer lists customers, e-mail or meetings as missing capabilities: they are part of the product.
- **A mission writes the customer e-mail.** A mission that plans to write to a customer prepares the e-mail to the customer of its deal. You see the whole message in one approval, and nothing is sent before you approve it. A mission whose plan is finished is shown as completed; one that still needs something says what, and a mission whose plan failed is shown as blocked.
- **A change to a meeting that waits for approval says so.** After a cancel or a reschedule that needs your approval, the web page and the phone say that the change is waiting, instead of showing the meeting unchanged.
- **When the AI provider cannot be reached,** the assistant answers with a calm sentence in your language and you can try again.
- **A mission step never closes a deal by itself.** When a qualification suggests closing a deal as lost, the deal stays as it is and you decide with an approval. Leads and deals are judged against your own business, its customers and what it sells.
- **A mission that cannot go on says so.** A step that fails stops the plan, says why and offers what to do next: resume to try the step again, or plan again. A mission whose business has no open deal says so plainly, and a mission completes once its required steps are done; a step that needs you appears in My Work.
- **Mission e-mails are sent.** A mission's e-mail to a customer is sent right after you approve it, and appears in that customer's history. A quote, renewal or expansion e-mail is sent without a payment link when no payment provider is connected, and the approval tells you why; the customer never sees a technical message.
- **Launching a goal shows the Board's verdict.** When the Board advised against a goal, the launch reply and the approval say so with the Board's reason. "Launch the goal" in a conversation launches the goal you just shaped, and asking twice points to the same approval. Approving a launch answers at once.
- **The launch card lists only real gaps.** Needs the product already covers are no longer listed as missing; one it covers but that is not set up on your installation reads "available, not set up".
- **Your language everywhere.** In Hebrew and Arabic, approval cards, the bell, notices, the feed and Business Pulse show every line in your language: the kind of request, why it waits, message headers, statuses, risk levels, channels, deal stages, action and connector names. A meeting booked in Hebrew or Arabic is titled in that language, Arabic wording is gender-neutral, and an hour said as a word in Hebrew or Arabic is understood.
- **Plain words when something fails.** Messages about something that did not work (in notices, approvals, the mail log, during recovery and upgrade, in Decision Lab and project checks) say what happened and what you can do, without naming an internal error; the technical cause stays in the system log.
- **Live voice.** A spoken yes books the meeting faster: the calendar is checked once and the approval notice goes out after the answer. "Tomorrow, ten" is understood as ten o'clock tomorrow in English, Hebrew and Arabic. A first sentence spoken right after starting is no longer lost, the first word you say is no longer dropped, a slightly misheard business name is understood, a reply that does not answer a waiting question repeats the question, and after "No" to a suggested name the assistant asks who you meant. "Just the urgent one" reads the item out whole. Answers never wait for a slow memory search, and the first answer after a start comes without a long wait.
- **Model explanations.** "Which model did the Board use?" answers correctly with a business selected, and gives the cost of the whole review, once. Models that their providers no longer serve are never chosen again.
- **Meeting reminders** arrive with their full lead time, also for a meeting booked shortly before.
- **On the screens.** New approvals appear at once in the header and in the Approvals panel on every page. The Executive Office message box shows its whole hint. A customer's history shows the real date and status of each meeting. A link to a mission opens that mission. A rejected action leaves "Awaiting approval", and action details read as labelled lines. An outdated session asks you to sign in again.
- **The Readiness Check** checks outgoing e-mail against the relay you configured, and its e-mail impact matches your setup.
- **Recovery points say why they could not be stored:** a full disk, a fenced installation, a locked copy at the destination or a key that must not be saved.
- **An older encryption key keeps working.** A `CREDENTIAL_ENCRYPTION_KEY` written with `+` or `/` (as some earlier installers wrote it) is accepted and rewritten in its URL-safe form during the upgrade. It is the same key, so every stored credential stays readable.

### Changed

- **A spoken yes books your meeting.** When you, as an owner, say yes to the meeting the assistant just read back, the meeting is booked in the same step. The approval is still recorded, with you as the person who approved it, and appears in the history of Approvals. Everything else waits in Approvals as before: a typed request, a request by an operator, an agent, a connected MCP client, and a meeting that changed after it was read back.
- **Ask for a follow-up e-mail in chat or by voice.** "Send Dana Levi a follow-up e-mail about her kitchen quote" prepares the e-mail with the deal's details and shows it to you as one approval. It works in English, Hebrew and Arabic.
- **Board reviews and plans run in the background.** Sending a goal to the Board, a Board discussion of an objective or a scenario, generating a plan and breaking down a goal now answer at once. The page shows that the work is in progress and updates when it is ready, so you can keep working.
- **The Readiness Check notes a local address.** When outgoing e-mail is set up but the installation's address is `localhost`, the Readiness Check says that links in e-mails (unsubscribe, approve) would not open for the people who receive them, and that the address is set with `DOMAIN` (or `API_BASE_URL`) in `.env`.
- **Hebrew and Arabic requests are understood in both grammatical genders** for meetings, reminders, tasks, replies, missions and routines.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. Every database change of this release can be rolled back.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.116.1` on Linux and macOS, `.\installer\upgrade.ps1 4.116.1` on Windows, or the web installer. Two database updates run on start: the assistant gains the step that prepares an e-mail to a deal's customer, and a new installation runs planning and the Board on the premium model. They change no table, and insert no sample, customer or business rows. There are no new settings in `.env`.
- **The Board's model -- one approval.** On an installation that is already in use, no model changes by itself. After the upgrade an instance administrator opens **Self-Improvement**, reviews the proposal **Run planning and the Board on the premium model** and approves it, or rejects it to keep the models in use. It appears once the services have started after the upgrade, also when you approved a proposal with this name before: this one adds the Board's discussion. If the earlier proposal is still waiting, decide it first and the remaining changes are offered afterwards; a change you rejected before is not offered again. The premium model costs more per call than the standard one, and the proposal says how many routing rows it moves. It can be undone in one step with **Propose a rollback**.
- **The phone app.** Update the phone app to see the business tasks in Today and the new approval cards.
- **After the upgrade,** System Health shows 4.116.1 and migration head 680.

---

## [v4.116.0] -- 2026-12-02

ErezAgent is now available in Arabic, beside English and Hebrew: every screen of the web app and the phone app, the assistant's replies, notices, e-mails and documents. New installations use the current OpenAI models, and an existing installation moves to them only when its administrator approves. Arranging a meeting by voice asks first and reads back once, a name that is almost right is offered as a question, and a mission step gets the record it needs or asks for it.

### Added

- **The interface in Arabic.** Every page of the web application can be shown in Arabic, laid out right to left like Hebrew. Each person chooses for themselves: open **Settings > Appearance > Interface language** and choose **العربية**, or use the small language menu in the footer of the side menu, which shows the current language (**EN**, **HE** or **AR**) and offers all three (provider staff and outside reviewers find it in the page header). The choice is applied at once, saved with your account and follows you to every device. Arabic is written in Modern Standard Arabic with one fixed set of terms, numbers use Western digits (0-9), dates are day-month-year, and counts use the correct Arabic word forms.
- **The phone app in Arabic.** On the phone, open **Settings > Languages > Phone app language** and choose **العربية**. The phone app keeps its own choice and does not change the web app; it restarts once to switch the screen direction.
- **The assistant answers in Arabic.** Under **Language the assistant answers in**, choose Arabic, or leave it on automatic to be answered in the language you write. Fixed replies, notices, reminders, approval cards, Telegram messages and e-mails the assistant sends are available in Arabic, and requests written in Arabic are understood.
- **Documents in Arabic.** Documents, presentations and usage statements created in Arabic are laid out right to left with an Arabic font.
- **Arabic speech, where your voice provider supports it.** With OpenAI, the assistant listens to and speaks Arabic. With ElevenLabs it speaks Arabic. The local Voicebox understands spoken Arabic; whether it can speak Arabic depends on the voice engine it uses, so Arabic speech is not offered with it. When Arabic speech is not available with your provider, Settings says so, and a spoken answer or notice in Arabic is given as text instead.
- **Website leads keep their language.** A request sent from the website now records the language the visitor wrote in (English, Hebrew or Arabic), so you know which language to answer in.

### Changed

- **Current OpenAI models.** For OpenAI, the fast, standard and premium models are now GPT-6 Luna, GPT-6.1 Terra and GPT-6.2 Sol. A new installation uses them from the start. On an installation you upgrade, nothing changes by itself: the instance administrator gets one proposal in **Self-Improvement** that lists each model, the model it would move to and both prices. When it is approved, each new model is first tried once on your own OpenAI account; a model that does not pass is not used and its position keeps the previous model. The change can be undone in one step with **Propose a rollback**.
- **Customer pages use the same Arabic terms** as the rest of the application.
- **The interface-language control offers three languages.** The two-way **EN | HE** switch in the side menu is now a small menu with English, עברית and العربية.

### Fixed

- **Arranging a meeting by voice or in chat.** The assistant now asks for anything missing first (who, which calendar), and only then, for a spoken request, reads the whole meeting back once -- the person's name, the calendar, the day and time, the Google Meet link and the address the invitation goes to -- and waits for one yes. It no longer reads back a meeting that is not complete yet. In typed chat and Telegram the question comes first and the approval card follows. As before, nothing is booked or sent before you approve it.
- **"Did you mean ...?" for a name that is almost right.** When a name you say or type matches nobody exactly, the assistant offers up to three close names as a question -- from your customers and their contacts, the people in your own open commitments and, for an owner who allowed finding people in their contacts, the names in their own Google Contacts. Nothing is chosen for you; answer yes, a number or the name, or no. Your contacts are read only for that one question and are not kept.
- **Mission steps have what they need.** A planned step that needs a record -- a deal, a project, a campaign or a lead -- is given the one that belongs to the mission. When there are several, the step stops and asks you which one; when there is none, the step is not planned. A step no longer fails with a technical message about a missing value.
- **OpenAI tools and images.** Requests to OpenAI that use tools or send an image now work on both ways ErezAgent calls OpenAI.
- **A model position can no longer fall behind.** A build check now makes sure every provider's fast, standard and premium models stay current.
- An approved cloud operation and the outreach e-mail rules work as in v4.115.1.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. Every database change of this release can be rolled back.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.116.0` on Linux and macOS, `.\installer\upgrade.ps1 4.116.0` on Windows, or the web installer. Three database updates run on start: the language settings accept Arabic; the installation keeps the OpenAI models it uses today until the proposal is approved; and website leads get a language. They insert no sample, customer or business rows. There are no new settings in `.env`.
- **The OpenAI models.** An instance administrator opens **Self-Improvement**, reviews the proposal **Use the current models of each tier** and approves it, or rejects it to keep the models in use. Until it is approved, nothing that answers changes.
- **Arabic.** Nobody's language changes by itself. Each person chooses Arabic in Settings on the web and on the phone. Update the phone app to see Arabic there.
- **After the upgrade,** System Health shows 4.116.0 and migration head 678.

---

## [v4.115.1] -- 2026-12-01

Live voice conversation opens again, connecting an app brings you back to Connectors with a clear result, and an approved e-mail or cloud operation now does what the approval says -- or tells you plainly why it did not.

### Fixed

- **Live voice conversation opens again.** Switching on a live voice conversation, on the phone or in the web voice panel, connects as it should. When it cannot start, the app says why once and uses recorded voice messages, as before.
- **After connecting an app you return to Connectors.** When you connect an app that asks you to sign in with its own account (for example Google or Microsoft), the browser now comes back to the Connectors page with a short notice: connected, connected with some access not granted, access not allowed, took too long, or sign in again.
- **The goal interview understands written dates.** In Start here you can answer the target date in your own words, in English or Hebrew: "March 31, 2027", "31 March 2027", "end of March 2027", "31 במרץ 2027", "סוף מרץ 2027", or 31.3.2027. A date written with a month name needs its year. In English, a date such as 4/5/2027 that could be read two ways is asked again.
- **Appointment types with a wrong value are refused clearly.** Creating or changing an appointment type, a bookable resource or an availability window with a value that is not allowed (an unknown category or audience, a negative duration, a window that ends before it starts) now answers that the value is invalid instead of failing with a server error.
- **The CEO agent has room for a whole goal.** On a new installation the CEO agent's daily budget is 200,000 tokens, enough for a goal to go through the Executive Board and launch its mission on the same day. Existing installations keep their budget; see the upgrade notes.
- **An approved outreach e-mail is sent.** An outreach e-mail you approve is sent shortly after the approval. When there is no e-mail connection, it is not reported as sent: Approvals shows it under **Not sent** with the reason and a **Send** button to use once e-mail is connected. An e-mail approved more than a week ago is not sent by itself; it is shown under **Not sent** and you can send it if it is still wanted.
- **An approved cloud operation no longer waits forever.** A cloud operation you approve within the last 7 days is now taken up within a few minutes and its result is shown on the action; when ErezAgent cannot carry out that kind of operation itself, the action says so and nothing is changed. An older approval is not run: the operation is cancelled and you get a notice to request it again if it is still needed. The same applies after a restore, unless you choose to run it during the recovery review.
- **A security update for the phone app.** The phone app includes an updated version of a component used when the app is built, following a newly published security advisory. Nothing changes in how you use the app.
- **E-mails are no longer shown as sent when nothing can send them.** When no e-mail provider is set up, alerts and notices that go by e-mail are recorded as not sent, and the owner gets one notice, **E-mail is not set up**, with a link to Connectors.

### Changed

- **Fewer test runs on the build server.** The build server no longer runs the whole test suite every night; every release still runs all of it before anything is published.
- **A steadier release process.** Every release is built and checked in one run: the images and the phone app are built while the tests run, the upgrade is tried on exactly those images, and the version names are published only after every test and check has passed. The tests run in 16 parts, so a release is ready sooner.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. The database change of this release can be rolled back.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.115.1` on Linux and macOS, `.\installer\upgrade.ps1 4.115.1` on Windows, or the web installer. One database update runs on start; it changes only the CEO agent's starting budget on an installation that has no workspace yet, and inserts no rows. There are no new settings in `.env`.
- **The CEO agent's budget on an existing installation.** Nothing changes by itself. If a goal stops because the CEO agent reached its daily budget, an owner opens **Agents**, selects the CEO agent, chooses **Edit settings** and raises its **Daily token budget** (200,000 is the new starting value).
- **E-mail.** If you see **E-mail is not set up** after the upgrade, connect an e-mail account under Connectors, or ask your administrator to set up an e-mail provider. Outreach e-mails that were waiting then appear under **Not sent** in Approvals, with a **Send** button.
- **Live voice conversation.** As before, a reverse proxy or ingress of your own must pass WebSocket upgrades for `/api/v1/voice/stream`; the shipped configuration already does. Without it, the app uses recorded voice messages.
- **After the upgrade,** System Health shows 4.115.1 and migration head 675.

---

## [v4.115.0] -- 2026-11-30

Each kind of work runs on a fitting model, and the Executive Board on the strongest one. Voice answers start at the first sentence, a live voice conversation can be switched on, and a mission you ask for by voice starts at once. You can arrange Google Meet meetings in your own words, join them from anywhere and keep a venture meeting's transcript. Financial records tell you before anything is removed.

### Added

- **Arrange a meeting in your own words.** Ask in chat, by voice, in Telegram or on the phone -- "schedule a Meet with Dana tomorrow at 3". When Dana is a customer of one of your ventures, the meeting is booked in that venture's calendar with a Google Meet link and an invitation; when it is for you, it goes on your own Google calendar. If it is not clear which, the assistant asks once. Nothing is booked or sent before you approve it, and a spoken request is read back first. The phone has a **New meeting** button on Today and Meetings.
- **Meetings on your own calendar.** To let the assistant add meetings to your own Google calendar, open Settings, under the assistant, and choose **Allow adding meetings**; Google asks you to confirm once. Existing connections stay read only until you do.
- **Join your meetings from anywhere.** Today in the web app and on the phone, the Meetings screen and each appointment show a **Join** button for a Google Meet meeting. A few minutes before each meeting you host, or added to your own calendar with the assistant, you get a reminder with the join link in the app, on your phone and in Telegram. Choose how early, or switch it off, in Settings > Assistant on the web or Settings > Notifications on the phone; the default is ten minutes. Quiet hours and focus time are respected. Join opens only real Google Meet links.
- **Meeting transcripts for your ventures.** After a venture meeting held on Google Meet, ErezAgent fetches the meeting's own transcript and keeps it with the appointment, matched to that meeting only and read with the venture's own Google connection. The appointment page and the phone show where it stands: stored, none recorded, not available on this Google plan, or that Google needs to be connected again. Transcripts exist only where your Google plan records them. They are kept for 365 days by default; an owner can change this per venture on the appointment page. The assistant reads a transcript, for example to draft a meeting's outcome, only when AI analysis is allowed in Settings. Meetings booked before this update do not get a transcript automatically. Keeping transcripts is part of every current plan.
- **Live voice conversation.** Talk without pressing a button, on the phone and in the web voice panel: the assistant hears you as you speak, answers as soon as you pause, and you can interrupt it. It is for owners and operators and is off until an owner switches it on in Settings > **Voice interaction** > **Live voice conversation**; each person can then turn it off for themselves on the phone. Your speech is sent to the voice provider configured for your installation, as recorded voice messages are today. Whenever it cannot start -- switched off, not available for your provider or privacy settings, a daily voice limit, an emergency stop -- the app says why once and uses recorded voice messages as before. A conversation lasts up to 15 minutes and ends after a minute of silence. On a phone or browser without echo cancellation, the microphone pauses while the assistant speaks.
- **Find people in your own contacts for a meeting.** When you ask for a meeting on your own calendar with someone whose address you did not say, the assistant can look the person up in your Google Contacts. It only reads, only when you ask, and keeps nothing; when several people match, or nobody does, it asks you. To allow it, open Settings, under the assistant, and choose **Allow finding people in my contacts** on the Google Calendar card (on the phone, under Meetings); Google asks you to confirm. Connections made before stay as they are until you allow it. When the person is a customer of one of your ventures, the assistant asks whether the meeting goes on the venture's calendar, so it shows in the customer's history, or on your own.
- **See how long a spoken request takes.** Owners can see the time of each step of a spoken request under System Health > **Voice**.

### Changed

- **The right model for each kind of work.** Agents whose model was set up by ErezAgent, rather than chosen by you, no longer count as your choice: each kind of work runs on a fitting standard model -- conversations, typed or spoken, on Claude Sonnet 5.5; classification and summaries on Claude Haiku 5.5; mission planning, goal breakdown and the Executive Board on Claude Opus 5.5. A model you chose for an agent always stays as it is. AI Model Routing & Cost > **Routing** shows the standard model of each kind of work. On a new installation this is in use from the start; on an installation you upgrade, nothing changes until you approve it (see the upgrade notes).
- **A mission you ask for starts at once.** A mission you ask for, by voice or in chat, is planned in the background once it is approved: you get an answer at once and a message when the plan is ready to review. The plan does not run until you approve it.
- **Voice answers start sooner.** A spoken request on the phone and in the web voice panel is now one request: the assistant starts speaking at the first sentence of its answer instead of after the whole answer. Interrupting while the assistant is still thinking stops the answer on the server too. A greeting or a thanks is answered at once on every surface. The phone gives up a voice request that does not answer, signs you out when the session has ended, and never stays "speaking" on a reply it cannot play. Older phone apps keep working as before.
- **A venture's meetings use the venture's own Google connection.** Booking, free and busy times and transcripts for a venture's appointments use that venture's Google connection. A workspace-wide Google connection is used for a venture only when an owner marks it on its connector card with **Use this connection for every venture**; until then a venture without its own connection is asked to connect one.
- **Financial records: you are told before anything is removed.** The setting for how long financial records are kept now lives in Settings > **Data**, and says plainly that it is one setting for the whole workspace, covering every owner's personal documents and every venture's records. Thirty days and seven days before your first documents reach the end of their period, and once a month while removals continue, you get a notice with how many are due; your personal documents are announced only to you. The same card lists what is due in the next 30 days, offers **Download first** (a ZIP with the original files), and lets an owner keep a document, or all records of a venture, with a hold (**Keep anyway**). Shortening the period now starts a week in which nothing is removed. A document that was removed is not brought back by mail reading, and adding the same file by hand asks before keeping it again.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. Every database change of this release can be rolled back.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.115.0` on Linux and macOS, `.\installer\upgrade.ps1 4.115.0` on Windows, or the web installer. Eight database updates run on start and insert no sample, customer or business rows. There are no new settings in `.env`. The worker runs 198 scheduled jobs. Three are new: meeting reminders, fetching the transcripts of venture meetings, and a daily job (09:40 UTC, and once when the worker starts) that offers the standard-model proposals; it only creates proposals and changes nothing by itself.
- **The standard models.** On an upgraded installation nothing changes by itself. Two proposals appear in Self-Improvement: one in each workspace for its owner (the standard model for agents whose model ErezAgent set up), and one for the installation's administrator (mission planning, goal breakdown and the Executive Board on Claude Opus 5.5). Approve them to use the standard models; each can be undone in one step with **Propose a rollback**.
- **Live voice conversation.** It stays off until an owner switches it on. Existing plans keep their terms: no plan limits the minutes of live voice conversation. A reverse proxy or ingress of your own must pass WebSocket upgrades for `/api/v1/voice/stream`; the shipped configuration already does. Without it, the app uses recorded voice messages.
- **Google.** To add meetings to your own calendar, choose **Allow adding meetings** in Settings once. If your ventures used the workspace's Google connection for their calendars, an owner marks it **Use this connection for every venture** on its connector card, or connects Google for each venture; otherwise those ventures are asked to connect.
- **After the upgrade,** System Health shows 4.115.0 and migration head 674.

---

## [v4.114.0] -- 2026-11-28

A new phone app for Android: your day on one screen, notifications you can act on, approvals with your fingerprint, chat with sharing from other apps, a hands-free voice conversation that can keep going with the screen off, the whole app in Hebrew, and screens of their own for venture staff. Two-step sign-in gains backup codes and can be required by an owner, a phone with two-step sign-in stays signed in for up to 90 days, and the phone app installs from Settings with a QR code.

### Added

- **A new phone app.** Five tabs: **Today**, **Chat**, **Voice** (the orb in the centre), **Approvals** and **More**. While the app is open, approvals and other changes arrive live ("Live" in the header); without a connection a banner says so and shows what was loaded and when. While the app is open, a new notice is a quiet line at the top instead of a sound.
- **Today and your day.** Today opens with what needs you, the next meeting or reminder with a countdown, and your day in time order: meetings from your own calendar, the workspace's appointments, your reminders, tasks and commitments, followed by Business Pulse and, for owners, the money counts. Your calendar is shown when it can be read; without it your day is still complete. Focus can be turned on from Today for 30 minutes, 1 hour or until tomorrow morning.
- **Quick capture.** Press **+** on Today (or the Capture shortcut on the app icon), type or hold the microphone, choose Reminder, Task, Commitment, Decision or Note, and see exactly what will be saved, including how a reminder's time was read, before you press **Save**. A note is private to you.
- **Close your day and review your week on the phone.** The evening close shows one card for each thing that slipped: **Done**, **Tomorrow** or **Drop** (Drop asks once; a dropped item cannot be restored). The weekly review asks "What happened?" for each decision whose check date has come. Tasks and reminders, commitments, decisions, meetings, goals and routines are under **More**: mark done, snooze for 30 minutes or until tomorrow morning, or drop. Without a connection, Done and the 30-minute snooze are kept and sent when the connection returns. Owners and operators can send a reminder about a commitment or share a brief: this creates a request for your approval, and nothing is sent until you approve.
- **Notifications you can act on.** A reminder or commitment notification has **Done**, **In 30 minutes** and **Tomorrow morning**; the phone opens ErezAgent, checks that it is you, does it and shows one line with the new time. An approval notification has **Review**, and where the request may be decided on the phone also **Approve** and **Reject**, which open the confirm sheet. The morning message, a reminder, the evening close and the weekly review open the matching page, on the phone and in the web app.
- **Notifications keep your details private.** A phone notification says only what kind of notice it is ("An approval is waiting for you", "A reminder is due", "Your day is ready"), in the language of your phone; you see the details when you open the app. To see titles too, choose **Also its title** under Settings > Notifications > **What a notification says**. Approvals decided in the web app and messages of your own always say only that a notice is waiting. Approvals, Reminders, Your day and Updates are separate kinds in Android's notification settings, so you can silence one without the others, and details are hidden on the lock screen by default.
- **Where to reach me.** Settings > Notifications lets you choose, for the phone app, Telegram and e-mail, **Off**, **Urgent only** or **On**, so one notice does not reach you twice.
- **Approvals on the phone.** The Approvals tab shows what waits for you and what was decided recently, with the risk, who asked and when. The confirm sheet shows what you approve and asks for your fingerprint or screen lock before a high or critical request is decided. Every decision is tied to what you saw: if the request changed after you opened it, the phone says "This request changed" and shows it again. Requests that are decided only in the web app (money, contracts, outside sharing, expert reviews, waivers, a model comparison, accountant packages) show only **Review** on the phone. Approvals are never decided without a connection, and a decision sent twice because the connection dropped is handled once.
- **Chat on the phone.** The chat speaks as your workspace's persona, shows what each request did (its steps, a mission it opened, an approval it waits for, which you can decide right there with the same checks as the Approvals tab), keeps up live, lists your earlier conversations, and lets you say "Not what I meant" with a long press on a reply. The microphone beside the message box puts your words into the box to check before you send.
- **Attach a document and share into ErezAgent.** Before anything is uploaded, the phone asks where a document goes: **Workspace documents** (as on the web), one venture, or **Only me**. A picture of a bill or a receipt can be added to your own financial documents when your plan includes Financial Administration (owner accounts). Text, a link, a document or a picture shared to ErezAgent from any Android app opens the chat; nothing is sent until you press a button, and a share received while you are signed out is not kept.
- **Talk hands-free.** Press **Start** on the Voice tab and talk: ErezAgent hears when you pause, answers aloud in your assistant's voice and listens again. Anything that would change something is read back first and waits for your yes (say "yes" or press **Yes**). **Interrupt** stops the answer at once and **Mute** turns the microphone off. **Brief me** speaks your day. A long press on the Voice tab opens quick capture already listening. A notice that arrives during a conversation is spoken only while ErezAgent is listening and you are not talking, and never during your quiet hours or a focus period.
- **Keep the conversation going with the screen off (Android).** Turn on Settings > Voice conversation > **Keep the conversation going when the screen is off**. The conversation then goes on after the screen turns off, with a notification "ErezAgent is listening" that shows what it is doing and has **Stop** and **Mute**. A phone call puts it on hold; it ends after two minutes without speech, when another app plays sound, when the headset is disconnected, when you sign out, and at a time limit if you choose one. It is off unless you turn it on, and has no time limit unless you choose one. Nothing of your voice is kept on the phone.
- **More and Settings.** More shows who is signed in and whether focus is on, your own pages under **My day**, and the business pages of your role: Missions, Agents, Ventures, Notices, System health (owner) and Settings. A mission shows its state, progress, steps, requirements and the approvals that wait; an agent shows its role, department, model and recent work; a venture shows its stage, its health reading and what needs you, and opens its Business Pulse. Settings has three language lines (the phone app's own language, the language the assistant answers in, and the language you speak), two-step sign-in, notifications, voice, and the list of your phones that receive notifications.
- **The phone app in Hebrew.** Choose עברית for the phone app's language in Settings: the app restarts once and every screen reads right to left, with dates, times and money written the Hebrew way. The phone app's language does not change the web app.
- **Venture staff on the phone.** A staff member signs in with the same address, username and password and gets their own tabs: **My Work**, **Records**, **Calendar** and **More** (Tasks, Documents, Incidents, Dashboard, Settings). They see only the pages and buttons their role allows on their own ventures: mark a task done, add a task, move a record to another stage, edit its fields, attach a file, book, move or cancel an appointment, prepare a meeting brief, draft and confirm a meeting outcome, accept or reject a document a customer sent, open and resolve an incident, and approve a low-risk runbook step exactly as it is shown. There is no chat, voice or approvals for staff. "A task was assigned to you" and "A task of yours is overdue" reach the staff member's phone, in the phone's language, and quiet hours apply.
- **Shortcuts and a home-screen widget (Android).** Press and hold the ErezAgent icon to go straight to Talk, Capture or Approvals; the app still asks for your fingerprint or screen lock first when it is locked. The widget shows how many approvals wait for you and how many of your items are due today, with the time they were updated: numbers only, never names or titles, and a dash after you sign out or when the app locks.
- **Install the phone app from Settings.** Settings has a **Phone app** card. Step 1 shows a code to scan with your Android phone's camera: it downloads the ErezAgent app straight from your own server, in the version that matches your installation, and explains how to allow the install on Android. Step 2 shows the server address to enter in the app. The card shows the app's version, its file size and its SHA-256, so an administrator can check the file. Every upgrade brings the matching app; install it over the previous one and the app keeps its data. If the card says the phone app is not included in this installation yet, it arrives with a later update, and there is nothing to configure. The iPhone app is not available yet.
- **A diagnostic report and a calm error screen on the phone.** If a screen of the phone app cannot be shown, you see "Something went wrong" with **Restart the app** instead of an empty screen. If something does not work as expected, Settings > **Send a diagnostic report to my server** sends a short report of what the app did in the last minutes (voice states, error types and microphone volume levels as numbers) to your own server, where an administrator finds it in the server log. It never contains your words, recordings or personal details, and nothing is sent unless you press the button.
- **Backup codes for two-step sign-in.** When you turn on two-step sign-in you get ten backup codes, shown once. Each signs you in once if you lose your phone (**Use a backup code instead** on the code screen). You are told whenever one is used, with the number left, and you can create a new set at any time in Settings with your password and a code from the app.
- **Owners can require two-step sign-in.** Settings > Two-step sign-in > **Who must use two-step sign-in**: venture staff; operators, observers and provider staff; owners; or everyone. People who have not set it up are asked to at their next sign-in, and anyone signed in is taken to the setup page first. Venture staff can set it up themselves (menu > Two-step sign-in), and everyone can set it up from the phone app too: the phone opens your authenticator app (or shows the key to type), one code confirms it, and your backup codes are shown once.
- **A password reset keeps a required two-step sign-in.** When your workspace requires two-step sign-in, resetting a password by e-mail no longer removes it, and the owners are told when someone asks. An owner can remove it in Users > **Reset password**, so the person sets it up again at the next sign-in.
- **Stay signed in on the phone for up to 90 days.** With two-step sign-in and a screen lock on the phone, the phone app keeps you signed in for up to 90 days from your sign-in and renews the session by itself. The app opens with your fingerprint or your phone's screen lock and locks again after five minutes without use. Without two-step sign-in, after a sign-in with a backup code, or on a phone without a screen lock, a session lasts 7 days as before.
- **Calendar invitations to people outside your workspace wait for an approval.** When a booking, a move or a cancellation would e-mail anyone who is not a person of your workspace (a customer, a guest), nothing is sent until it is approved, and the approval shows the exact invitation: what happens, the time and every address it goes to. Bookings that invite only your own people go straight through, and a customer booking their own appointment on the booking page is not affected. While the emergency stop is on, calendar changes that would e-mail attendees are refused.
- **Choose who can find a document you add.** In the web app and on the phone you can keep a document for the whole workspace (as before), give it to one venture, or keep it to yourself (**Only me**). Large files, including a requirements document attached to a customer solution, are read in the background without slowing anyone else down. Older Office files (.doc, .xls, .ppt) are refused with a clear message: save them in the newer format.
- **A monthly limit for added documents in the plan editor (platform owner).** The number of documents added to a workspace's knowledge each month can be set per plan version (empty means unlimited), is shown in the plan list and in Plan & Billing, and is signed into licenses issued from the plan. Every existing plan version stays unlimited.
- **One approval to move your agents to the current Claude models.** After the upgrade, and on a new installation, Self-Improvement offers one proposal that lists every agent still on an earlier version of a Claude model, with its model now and the current model of the same family it moves to. One approval moves them all; an agent whose model you chose differently is left as it is. Nothing changes until you approve it, and once it is applied, **Propose a rollback** puts every agent back in one step.
- **A daily voice limit per person.** An administrator can set how many characters of spoken replies one person may use each day (`VOICE_DAILY_CHARS_PER_USER`, off by default). When the workspace's monthly budget is set as a hard limit, spoken replies pause once it is used, with a clear message.

### Changed

- **Turning on two-step sign-in asks for your password.** The authenticator's secret stays on the server during the setup and only the 6-digit code is sent back. Turning two-step sign-in on or off signs your account out on every other device.
- **Signing out everywhere closes live connections at once.** When a person signs out everywhere, changes their password, is deactivated, changes role or changes two-step sign-in, any open live-update connection of that person (the phone app included) closes within a second, notices to that person's phones stop at once, and every open connection is checked again every minute.
- **Your phones are yours.** The phone list in Settings shows only your own phones, and a phone signed in for one person cannot be taken over by another. Signing out of the phone app, or changing its server address, switches the phone's notifications off for you and clears everything the app held. The phone app connects to `https://` addresses only, also on a local network, and blocks screenshots while you are signed in.
- **What a phone session may do is fixed at sign-in.** A session opened in the phone app is marked as a phone session when it is created, so what is decided only in the web app stays in the web app for that session, whatever the phone sends afterwards. Sign-in answers say what kind of session was opened (a full session or a venture staff session), so the phone opens the right screens. After a password reset by e-mail link, a phone sign-in is extended beyond 7 days only when the authenticator app was already set up before the reset.
- **Private text stays private.** "Prepared for you" no longer shows text from private memories: a search of someone's private memories is not kept in the shared activity list. Operators decide their own follow-ups and shared briefs themselves, like an owner; nobody else sees or decides them, and the owner sees a record of who asked and to which domain. Commitments and goals that belong to no one (for example one recorded from a meeting) can be changed only by an owner, and each change is recorded.
- **Venture staff see only what their role covers,** in customer pickers, field suggestions and a record's appointments. Staff always book with the availability check, choose a host from their own venture's staff, and invite contacts of their venture's customers or their own colleagues. A file field of a record accepts only a file uploaded to that record or submitted to its document checklist, of the same venture: upload the file after creating the record, then set the field.
- **Incident runbooks are approved as shown.** Each runbook step has a check code; approving a step that changed since it was shown asks you to open the case again. A step that sends, deletes, deploys, restarts or pays counts as high risk whatever the analysis said, so only an owner approves it. The analysis fields can no longer be edited by hand, and a case is resolved only with its resolve action (the **Mark resolved** button now needs a resolution note). Two new staff role rights: **approve runbook step** and **delete incident**; staff without a role definition need the manager level for both.
- **System health details are for owners.** Other roles see the version and the overall status.
- **Observers have a lower request rate for voice.**
- **Spoken replies start sooner.** With OpenAI voice, ErezAgent gets ready to speak while it is still writing the reply, and the parts of one reply follow each other without a new set-up each time. Nothing to configure, and the cost of each reply is unchanged.
- **Answers in chat and by voice arrive sooner, and spoken answers are shorter.** A spoken answer comes in about two short sentences and offers the details when you want them. An answer worth remembering is saved a moment after you see it.
- **Ask about tomorrow's weather.** The weather skill now also gives the forecast for one of the next four days, so a question about tomorrow is answered at once instead of by a web search that waits for your yes.
- **A search you confirm by voice is answered.** After you say yes to a web search, you hear a short answer from what it found, not only that the search ran.
- **Notices, e-mails and approval texts in Hebrew.** The titles and texts of notices on the web, Telegram, e-mail and the phone, the previews of approvals, the refusal messages of incidents and appointments, the message shown after too many failed sign-in attempts, the refusals of a controlled model comparison, a mission's next step and the limits shown in the license window now follow the reader's language, with the approved Hebrew wording.
- **The update check on an installation with several workspaces.** Only the installation's administrator can start a check by hand (at most six times an hour); the automatic check every 6 hours is unchanged. People of the other workspaces see whether an update exists and the version numbers. When the web installer cannot download a release, its message shows the status code only.
- **Faster build checks.** The build server runs the security tests on every change, the tests a change reaches, and the full test suite for every release and every night.

### Fixed

- **Skill improvements on an installation with several workspaces.** A proposed revision of a shared skill now goes to the installation's administrator, a refused revision is counted as an error instead of "proposed", and the setting of one skill's run no longer carries into the next.
- **The upgrade test finishes with the right version file.** After an install, an upgrade, a rollback or a recovery, the `VERSION` file in the install folder is exactly the file the release ships. Nothing to do; the file is read as before.
- **Workforce notices read as sentences.** The notice about an agent action that needs you no longer shows an internal address in its text.

### Upgrade notes

- **Before you start.** Let the upgrade take its recovery point and keep it. One database change cannot be undone: it clears the stored details of earlier memory searches and of notes saved to a Personal folder from the shared activity history, so they stay private. The memories and notes themselves are not touched. To go back to v4.113.1, restore the recovery point taken before the upgrade; a schema rollback alone does not bring those details back.
- **What runs.** Run the upgrade as usual: `bash installer/upgrade.sh 4.114.0` on Linux and macOS, `.\installer\upgrade.ps1 4.114.0` on Windows, or the web installer. Five database updates run on start; they add backup codes and the two-step requirement, make phone device rows personal, add the plan limit for added documents and the phone-notification setting, record when a password was reset by e-mail, and insert no sample, customer or business rows. Two new settings arrive in `.env` automatically and your values are kept: `MOBILE_SESSION_MAX_DAYS=90` and `VOICE_DAILY_CHARS_PER_USER=0` (no limit). The worker runs 195 scheduled jobs: one new daily job (09:30 UTC, and once when the worker starts) offers the proposal to move agents to the current Claude models; it only creates a proposal and changes nothing by itself.
- **Sessions and the phone app.** Sessions opened before the upgrade keep working until they end (7 days at most), and a phone signed in before the upgrade keeps its phone limits. The previous phone app keeps working until its next sign-in; after that, approving or rejecting from the phone needs the new app. To stay signed in for longer, install the new app from Settings > **Mobile App**, sign in again and use two-step sign-in.
- **Two-step sign-in.** People who already use it keep working as before; their backup codes are created when they next turn it on or ask for a new set in Settings. Nobody is asked to set it up until an owner chooses who must use it.
- **Bookings.** A booking with outside attendees made after the upgrade appears in Approvals before the invitation is sent.
- **Your own scripts.** A script that calls `POST /api/system/update/check` on an installation with several workspaces must sign in as the installation's administrator; `GET /api/system/update` has one new field, `can_check`.
- **Your own reverse proxy.** The frontend image is larger by the size of the phone app. A reverse proxy or ingress of your own must pass `/app/erezagent.apk` and `/app/erezagent.json` to the frontend; the shipped Caddy file and Helm chart already do.
- **After the upgrade,** System Health shows 4.114.0 and migration head 665, and Settings > **Mobile App** offers the app of this version.

---

## [v4.113.1] -- 2026-11-26

Upgrading works again on installations that have no recovery key yet, the phone app opens on its sign-in screen and asks for your server address there, and the update check in Settings explains plainly when it cannot read the release list.

### Fixed

- **An upgrade no longer stops at "Creating backup checkpoint" when no recovery key exists.** When protection against losing the machine is not set up yet (no recovery key, or no place to store a recovery point), `upgrade.sh`, `upgrade.ps1`, `rollback.sh` and `rollback.ps1` now take the local pre-upgrade backup instead, say so, and continue. Before, they stopped with "The pre-upgrade recovery point could not be taken" and the upgrade went ahead only with `--skip-backup`. This also works when you upgrade from v4.113.0 or an earlier version. An installation with a recovery key still gets a recovery point before the upgrade, as before. Setting up a recovery key in **Backup Center > Recovery** is still recommended.
- **The phone app opens correctly.** After installing, the app opened on a "page could not be found" screen. It now shows a short loading sign and then the sign-in screen, or your briefing when you are already signed in.
- **The phone app asks for your server address when you sign in.** The sign-in screen has a **Server address** field above the username and password, for example `https://erezagent.your-company.com`. The app checks the address before it signs in, remembers it for the next start, and you can still change it under **Settings**. Before, the address could be set only after signing in, so a first sign-in could not reach your server. Messages about the address are shown in English and Hebrew, and the address is always written left to right.
- **A clearer message when the update check cannot read the release list.** When the release list is not open to this installation, **Settings > System Updates** now says so and that ErezAgent keeps working normally and upgrading works as before, instead of "No published release was found".

### Upgrading

- **Nothing to configure.** Run the upgrade as usual: `bash installer/upgrade.sh 4.113.1` on Linux and macOS, `.\installer\upgrade.ps1 4.113.1` on Windows, or the web installer. You no longer need `--skip-backup` (Windows: `-SkipBackup`) on an installation without a recovery key.
- **Phone app.** Install the new version of the app over the previous one; your saved server address and sign-in are kept. On a first start, type the address you use for ErezAgent in the browser into **Server address**.

## [v4.113.0] -- 2026-11-25

Installing, upgrading, rolling back and recovering are safer and clearer on Windows, Linux and macOS. An existing settings file is kept and can be reviewed, a second ErezAgent on the same Docker engine is noticed before anything changes, and the update check in Settings works again.

### Added

- **Keep your settings and review them.** When a settings file (`.env`) already exists, `install.sh`, `install.ps1`, `setup.py` and the web installer ask whether to **keep my settings and review them** (the default) or **start over with a new file**. When you keep it, every question is still asked with the value from your file as the answer: press Enter to keep a value, type a new one to change it, or type a single `-` to clear one. Keys and passwords are shown only as `[set, ends in xxxx]`. Passwords and keys the installer generated (database, Redis, sign-in, API key, credential encryption key, admin password, internal tokens, Grafana) are never asked and never replaced. Only the values you changed are written, in place, with your comments, other keys, order and line endings left as they were, and the summary names the changed keys only. Addresses derived from an answer (for example `API_BASE_URL` and `ALLOWED_ORIGINS`) follow a changed answer only while they still hold the value the installer wrote; a value you edited by hand is kept. When you start over, the old file is saved as `.env.backup-<date and time>`; credentials stored under its `CREDENTIAL_ENCRYPTION_KEY` cannot be read with a new key, so keep that copy. If this computer already holds the database of the Docker project, you type the project name to confirm. `bash install.sh --non-interactive` still uses the existing file, and `.\install.ps1 -NonInteractive` now keeps it without asking.
- **A second ErezAgent installation is noticed before anything changes.** If the Docker engine already holds ErezAgent containers (even stopped ones) of another Docker project, or another project's data volumes, `install.sh`, `install.ps1`, `setup.py` and the web installer stop and say what was found, with three choices: run the installer from that folder, remove it first, or install on another computer or Docker engine. Running an installer again in an installation's own folder is never blocked.
- **The way back when the previous version cannot start.** The upgrade and rollback messages now give the steps to return to the recovery point taken before the upgrade: make sure the point is stored outside the installation (another disk or your bucket), stop and remove the installation (`docker compose down -v` in its folder), unpack the release into a new empty folder and run `bash install.sh --recover` there (Windows: `.\install.ps1 -Recover`). It needs only the location of the recovery point and your recovery key.
- **The upgrade says when a step cannot be undone.** Before the point of no return the upgrade names a change to the database that cannot be reversed and says that the safety copy is the way back. A rollback across such a change names it and says it stays.
- **Recovery checks the machine first.** `--recover` and `-Recover` check the processor, curl, ports, memory, processor cores and disk (the image sizes included) and names already used by other containers before they ask for the recovery key. On Linux `--recover` offers to install Docker (`--install-docker` or `--yes`). `--skip-hardware-check`, `--skip-port-check` and `--force` override the checks that can be overridden.
- **A real log and a session token in the web installer.** The wizard writes an installer log with secrets removed. Every request from the page carries a random per-run session token, so another program or user on the computer cannot drive the installer.
- **Prerequisite checks in the web installer.** The Docker step names the exact reason an engine cannot be used: Docker Engine older than 24, snap or rootless Docker, a podman stand-in, Windows containers mode, an unsupported processor, and Windows on ARM.
- **Separate macOS downloads.** The release carries four installer files: `ErezAgent-Setup-<version>.exe` for Windows, `ErezAgent-Setup-<version>-macos-apple-silicon`, `ErezAgent-Setup-<version>-macos-intel` and `ErezAgent-Setup-<version>-linux`, with `SHA256SUMS`. The Linux file needs glibc 2.35 or newer (Ubuntu 22.04 or newer, Debian 12 or newer, current Fedora); on RHEL, AlmaLinux and Rocky Linux 9 use `install.sh`.

### Fixed

- **`python3 setup.py` completes a fresh installation.** It writes the version and the owner name, works in mock AI mode without a key (with the same warning as `install.sh`), runs every Docker command in the install folder, pulls images with retries, checks image signatures, repairs data-volume ownership, and creates or refreshes the infrastructure files (an older copy is kept in `infrastructure.backup-<time>/`; an edited file is kept and the new copy is written beside it as `<file>.new`). A service is restarted only when its container started before the refresh.
- **Rollback on Linux and macOS goes back to the right database state.** It reverts the database schema while `.env` still names the new version (as the Windows script already did) and says plainly when the schema could not be verified or reverted, instead of ending with "Rollback complete".
- **A rollback restores the files the upgrade replaced.** `docker-compose.yml` and the `infrastructure` folder are kept before the point of no return and put back by an automatic rollback and by `rollback.sh` and `rollback.ps1`. The vault mount is aligned during a rollback too.
- **A stricter, safer upgrade.** The compatibility check also reads the minimum upgrade version from the new release and says when it could not check. Windows line endings and quoted values or values with spaces in `.env` are handled when finding blank and default passwords. A blank `APP_DATABASE_URL` is rebuilt (with the password encoded) when the password is set. Every download has a time limit. The Windows script checks that stopping and removing containers succeeded and rolls back when it did not. `upgrade.sh` checks that `.env` and the compose file exist and checks the Docker Compose version first. Replacing the installer scripts is all or nothing: every file is copied beside its target, then renamed, and a failure restores everything from `installer.backup-<time>`. Default Postgres, Redis and Grafana passwords are changed after the services stop.
- **Closing the window during an upgrade is handled.** Closing the PowerShell window, signing out or shutting down is recorded, and the next run offers to continue or roll back. Ending the window from Task Manager or a power cut leaves the same record. Only one upgrade or rollback runs at a time.
- **Recovery works on Windows PowerShell 5.1.** A message on the error channel no longer ends the script. After the web recovery starts, ownership of the data volumes and the backup folder is repaired so a new recovery point can be taken. A resumed recovery keeps the recovery key check. A new recovery uses the Docker project name `erezagent` (data found under another name stops it, with the reason). The decrypted recovery point is removed whenever recovery stops (`--keep-work`, `-KeepWork` and the web option keep it, with a warning). An external folder is checked (a network path starting with `\\` is refused). The certificate e-mail is asked for as a real address and `admin@example.com` is never written. Times are shown in UTC and progress is shown as it happens. A recovery that still has steps to do ends as **recovered, with steps still to do**, lists them with the command that finishes them and exits with code 2; the web installer shows `PARTIAL` before `DONE`.
- **Windows checks no longer fail on a message.** Every check that reads a program's error output works in Windows PowerShell 5.1, so a stopped Docker shows the helpful message instead of a raw error. Windows containers mode, Docker Engine older than 24 and Windows on ARM stop with a plain message. A permission problem names Administrator and the `docker-users` group. Memory, processor cores and disk are checked with the other checks, before the questions.
- **Linux checks run before anything is installed.** Memory, processor cores, disk, ports, `sudo` (checked without asking for a password) and the processor type come first. `openssl` is installed with Docker under the same consent, `apt` waits for its lock, and "Nothing was changed" is said only when it is true. Distributions are matched by family (Linux Mint, Pop!_OS and similar) with the minimum versions Ubuntu 22.04, Debian 12, RHEL family 9 and Fedora 40, and a clear message below the minimum. Running inside WSL is recognised: a missing `systemd` is named with the exact `/etc/wsl.conf` setting, and a Docker Desktop WSL integration is used as found.
- **Web installer fixes.** The Company Foundation step is saved with the key of your new installation (before, the page could not complete it). The success screen shows the real frontend port and, when you kept your settings, says the password is the `ADMIN_PASSWORD` line of `.env`. The preview is stable when you step back, the frontend port is a question, and values are checked and quoted safely. The `BACKUP_S3_*` settings are still written because the application reads them as the older archive target; the screen says so and points to the S3 / R2 recovery setup in the app. An older `docker-compose.yml` is replaced from the bundled copy, with the old one saved as `docker-compose.yml.backup-<time>`. The installer uses the first free port from 7373 to 7380 and says so, and on Windows it starts without a console window.
- **The update check works.** It reads the published releases, honours your proxy settings, retries every 6 hours, keeps the last good result when a check fails and no longer offers a version that is not newer than the one running. **Settings > System Updates** shows whether you are up to date, whether an update is available, or why a check could not complete, and its advice is the upgrade script, which takes the safety copy and runs the database changes.
- **Sent outreach e-mails stay in their own workspace.** When one installation holds several workspaces, an outreach e-mail that is not linked to a deal is now recorded in the workspace of the approved action it was sent for, so it appears in that workspace's engagement figures and sensors.
- **The example settings file is plain text.** `env.example` no longer contains dashes, arrows or line-drawing characters in its comments, so a new `.env` created on Windows shows clean text, and the installer files are checked for hidden or invisible characters.
- **Keeping your settings never switches AI to test mode.** When the file holds no AI key because you entered keys in the application, keeping your settings leaves the provider as it is and shows a note. Test mode is written only on a first installation or when you choose it, and starting over on top of an existing database follows the same rule.
- **An unattended install keeps your settings file.** When nobody is at a terminal (`yes | bash install.sh`, a pipe or `</dev/null`), `install.sh` and `setup.py` keep the existing file and ask nothing, and a question that gets five unusable answers keeps the current value instead of repeating forever.
- **The voice question respects what you set.** Pressing Enter no longer replaces a speech-to-text provider you set by hand, and an unknown provider is left as it is.
- **Settings files that are not UTF-8 are kept exactly.** Only the lines you change are rewritten, in the installers and in the web installer.
- **Starting over keeps the existing admin sign-in.** When you start over with a new file on top of an existing database, the admin account that database already holds is kept, and the installer and the web installer say so.
- **The installer refresh finishes with the version marker.** When the installer folder is refreshed during an upgrade, the upgrade scripts are replaced second to last and the `VERSION` file strictly last, so an interrupted refresh is always noticed and repeated on the next run.
- **An upgrade that stops early leaves the installation as it was.** If an upgrade is stopped before it touches your running services (Ctrl-C, a closed window, a refusal or an error), `EREZAGENT_VERSION` in `.env` goes back to the running version and the installer files and `docker-compose.yml` that the refresh had replaced are put back, with a message saying so. The automatic rollback now stops the new services before it reverts the database, `upgrade.ps1` ends with exit code 0 when it succeeds, and a closed window no longer leaves `.env` naming the new version.
- **A rollback that could not compare the database says so.** If `rollback.sh` or `rollback.ps1` cannot read or compare the database schema, it no longer ends with "Rollback complete": it says the schema was not verified, names the next step and exits with code 4.

### Changed

- **Windows prerequisites are described precisely.** On every Windows edition (Windows 10 22H2, Windows 11, Server 2022 and Server 2025), ErezAgent runs on Docker Desktop with the WSL 2 engine, or on Docker Engine inside WSL 2, in Linux containers mode, on x64 hardware. The installer does not install WSL or Docker on Windows yet; the Deployment Guide has the steps.
- **The success message names where the password is.** The install scripts say that the admin password is the `ADMIN_PASSWORD` line in `.env` and never print it. The old "Overwrite it? [y/N]" question of `install.ps1` is gone; the choice at the start replaces it.
- **Disk guidance is consistent.** The documents give the 60 GB of free disk the installers check, and the Docker advice names the installer's own Docker offer or Docker's official repository steps.
- **The web installer checks a downloaded release more strictly.** Upgrade mode refuses links and special files, limits the file count and size, checks that a redirect stays on HTTPS, requires the upgrade script and reads back the version it unpacked. The installer program is not signed yet, so Windows SmartScreen and macOS Gatekeeper may ask for an extra confirmation the first time you open it.
- **The upgrade command in the update status.** `GET /api/system/update` and `POST /api/system/update/check` return `update_commands` as one command for each platform (`upgrade_linux_macos` and `upgrade_windows`) and the new fields `status`, `latest_version`, `last_attempt_at`, `reason_code` and `http_status`. The older keys (`backup_first`, `pull_images`, `restart`, `verify`) are gone.

### Upgrade notes

- **Nothing to configure.** Run the upgrade as usual: `bash installer/upgrade.sh 4.113.0` on Linux and macOS, `.\installer\upgrade.ps1 4.113.0` on Windows, or the web installer, which opens on an upgrade screen when it finds an installation. Write the version as plain `x.y.z`.
- **Web installer file names.** The macOS download is now one file for each processor: `ErezAgent-Setup-4.113.0-macos-apple-silicon` for M1 and later, and `ErezAgent-Setup-4.113.0-macos-intel`. The earlier `-macos` name is not published any more. The first time you open an installer file, Windows SmartScreen or macOS Gatekeeper may ask you to confirm (in SmartScreen choose **More info**, then **Run anyway**).
- **A script of your own.** If a script reads `update_commands` from the update status, read `upgrade_linux_macos` and `upgrade_windows` instead of the earlier four keys.
- **An upgrade interrupted under 4.112.x** can still be continued or rolled back with this release's scripts.
- **Release checks.** A new automated test installs the previous release, upgrades it and rolls an upgrade back on real Docker; for this release it reports its result and does not yet hold back publishing.

---

## [v4.112.1] -- 2026-11-25

Fixes to the Windows installer found on a new Windows Server 2025 machine.

### Fixed

- **The install and upgrade scripts work from any window.** In an administrator PowerShell window the scripts could not find the `.env` file after you changed into the install folder. `install.ps1`, `upgrade.ps1`, `rollback.ps1` and `start.ps1` now work in the folder they are started from.
- **Clean text in Windows PowerShell.** Lines and symbols in the PowerShell scripts showed as garbled characters in Windows PowerShell 5.1, the default on Windows Server. The scripts now use plain characters only, and the messages in `start.ps1` read `[OK]`, `[X]` and `[!]`.
- **A new installation always uses the Docker project name `erezagent`.** Before, the name of the folder a downloaded release is unpacked into gave the installation a different name. An existing installation keeps the name it already uses.

### Upgrade notes

- **Nothing to configure.** Run the upgrade script or the web installer as usual.

---

## [v4.112.0] -- 2026-11-23

Installers and upgrades are more robust.

### Changed

- **An interrupted upgrade offers a choice.** If an upgrade is cut off (window closed, restart, Ctrl-C), the next run of the upgrade or install script explains where it stopped and offers to continue it, go back to the safety copy taken before it, or stop.
- **Clearer checks before anything starts.** The installers name a port that is in use and check memory, processor cores and free disk space first. The upgrade stops with a clear message when ErezAgent is not answering but holds data.
- **Linux:** `bash install.sh --check` prints a read-only readiness report, and `bash install.sh --install-docker` installs Docker Engine from Docker's official package repository after asking.
- **Web installer:** a **Quit installer** button, a log file whose path is shown in the wizard, and a stop when an image cannot be downloaded.
- **Windows Server 2022 and 2025** are supported alongside Windows 10 22H2 and Windows 11.

### Upgrade notes

- **Nothing to configure.** Run the upgrade script or the web installer as usual.

---

## [v4.111.0] -- 2026-11-21

ErezAgent now chooses the AI model for each stage of your work by what the work needs and by results that were checked, and it can tell you why. Your scheduled messages follow the channels you chose, the Security page focuses on what you can act on, and the Hebrew wording of the financial screens follows the approved term list.

### Added

- **The right model for each stage of the work.** For every agent turn and every step of a mission, ErezAgent works out what kind of work it is (for example architecture, writing code, testing, research, copywriting, financial analysis, a routine classification or a spoken conversation) and picks a model that suits it. It looks only at the kind of work, never at what you or a model wrote, so a message cannot steer the choice. A routine task uses a lightweight model; work with legal, security or other high-value weight keeps the stronger one. The model is chosen once per turn and is not switched in the middle of one.
- **Verified results guide the choice.** ErezAgent prefers one model over another for a kind of work only when finished work has been accepted, rejected or measured for both: at least 8 verified results from at least 5 different tasks over at least 14 days, and a clear difference between the two. A model's own opinion of its answer never counts. Until there is enough, the standard model is used and the answer says "not enough data". Each business and venture is looked at on its own: results from one are never mixed with another's.
- **Your choices and your privacy settings always come first.** A model you set for an agent, a preference you chose for a project or record type, and every privacy setting (keep data on your own machine, AI-analysis consent, private data) are never overridden by a routing setting, by results or by a retry. Calls of your personal assistant are never part of these results or figures.
- **Ask why a model was used.** In the Executive Office chat or by voice, in English or Hebrew, ask "why did you use this model?" or "what did that cost?" for the mission or task on screen, or for the latest answers. You hear the kind of work, the model, the reason, and the cost including any failed or repeated calls. When there is not enough data, it says so. The same answer is available to connected tools as the read-only skill **Explain model choice**. Chat and voice only explain: a change to a model is never made from them.
- **See the reasoning on the Routing and Effectiveness tabs.** On **AI Model Routing & Cost > Routing**, open **Why this model?** on any recent choice to see what was weighed and what the calls cost. **Resource Manager > Effectiveness** shows verified results by kind of work, model and venture, with the number of results, the range, retries and the cost per verified result; where there is nothing yet, it says so instead of estimating.
- **A stronger model for a retry, only when it makes sense.** A failed step is sorted by its cause first: a tool problem, missing information, an unclear request, a provider outage, a rate limit, an answer cut short, a policy block or an answer that did not pass checking. Only the last may ask for a stronger model, once per step, within your budgets, and never in place of a model you chose.
- **Cost per verified result, and savings shown by how well they are proven.** Costs now include retries and rework. Savings appear as **estimated** (worked out from prices), **projected** (carried forward at today's rate) and **verified** (only from comparable work whose results were confirmed, with retries and rework subtracted). A cheaper model that needs more rework is not counted as a saving. The cost screens can be filtered by venture, project and mission.
- **Changes to routing are proposals you approve.** Any change to a model, a routing setting or a quality rating is a proposal in **Self-Improvement**. Approving it records how the work was performing at that moment. After the change, ErezAgent compares the later verified results with that starting point. If they are worse, it recommends a rollback, and you can approve the rollback, or ask for one yourself with **Propose a rollback**. A change that affects the whole installation is approved by the installation's administrator, who can also ask for one with **Request a change** on the Routing tab.
- **Try a new model with a spending limit.** **Compare a new model** in Self-Improvement lets the owner write up to 12 example tasks, each with an automatic check (a model never judges another model's answer), and type a spending cap. Nothing runs until the owner approves it in the web app and types the cap again. The comparison stops before it would pass the cap and shows the result. It never changes routing by itself; a clear win only creates a proposal you can approve. A comparison needs both models to have a published price.
- **New models are found, checked and held for you.** When a provider lists a new chat model, ErezAgent records it and runs one small test call. It is not used for any work until the owner activates it.
- **Your chosen AI engine stays your choice.** The build engine of a project and the AI preference of a record type now remember the engine you picked when you save them, so adding a new provider later never changes it. A choice saved before this release keeps working as it did until you save it again. If that engine can no longer be used (removed, switched off, or not allowed by your privacy setting), the best available match is used instead and the explanation of the choice says so.
- **Marketing results show which models made the work.** An experiment's result lists the models behind its creative assets, with a note that a result also depends on offer, audience, budget and timing. It counts as evidence for a model only when one model made all of the assets.
- **Image creation uses the same selection.** The provider for an image is chosen from the providers you have connected, and each attempt is recorded with its cost. **Video and audio creation** appear as capabilities, and video shows that no provider is configured yet. Nothing is assumed about a provider that is not connected.
- **The morning message, the evening close and the weekly review go to your channels.** They are messages you schedule (the default times count), so they reach the Telegram, e-mail and phone channels you have enabled with every setting of **What may interrupt you**, including the default Urgent only. **Off**, a channel you switched off and your quiet hours still apply.

### Changed

- **Savings totals count only what was saved.** When ErezAgent reuses an earlier result, the request still reaches the model and is paid for, so reuse is now shown as a rate and not as money saved. Your savings figures can therefore be lower than before; the cache, routing and compression savings are shown as estimates, with the verified tier beside them.
- **Verified first-pass results appear beside provider success on Company Health.** A call that a provider answered is not the same as work that passed checking, so the two are shown separately, and an average or return is shown as "not enough data" until there are enough results behind it.
- **The Security page focuses on what you can act on.** The nightly scan of ErezAgent's own code lists medium and high findings, the same bar the code is held to before every release; the coding-style notes about the platform's own code are not part of that list. Items of that kind that are still open are closed by the next nightly scan. A project you build is scanned at every severity, and findings you acknowledged or set aside stay as they are.
- **Plan and add-on prices adjusted.** The current prices are in the plans table.
- **Hebrew wording of the financial screens** follows the approved list of financial terms (receipt, supplier invoice, accounting period, readiness, savings, supplier request and others).
- **More kinds of work have a routing setting.** Nine background tasks that used the lowest tier by default now have a setting of their own, and a model name is checked against the models ErezAgent can use before it is saved.

### Upgrade notes

- **Nothing to configure.** There is no new environment variable and no change to the installer. Run the upgrade script or the web installer as usual.
- **Four database updates (657 to 660) run on start.** They add a record of each model choice and a record of verified results by kind of work, a few extra fields on call records, finished-work results and proposals (including the spending cap of a comparison), nine routing settings, and the read-only skill **Explain model choice** for the CEO, COO, CTO, CFO and FinOps analyst agents. They add no sample, customer or business data, and a new installation still starts empty. Records of model choices are kept for 400 days, like the call log. They also keep, next to a project's build engine and a record type's extraction preference, the engine your choice pointed to when you saved it, and add fields that tie a measured campaign result to the models that made its creative work.
- **Two new proposal types appear in Self-Improvement:** a comparison of a new model, and a rollback of a model, routing or quality change. Existing proposals are unchanged.
- **One new background job.** The worker now runs 194 scheduled jobs. The new one checks every 30 minutes for a comparison of a new model that the owner approved with a spending cap, and does nothing otherwise. The daily search for new models and the daily calculation of verified results run as before. After a restore from a recovery point, the search and the comparison job wait until you release the installation. A comparison you approved that had not finished when the recovery point was taken is listed in the Recovery tab (26 kinds of review item, 25 before) with the amount already spent and the spending limit that is left: nothing runs it until you decide to let it continue within what is left, or to close it without spending anything more.
- **Which model answers does not change on the day you upgrade.** The standard models stay in use until enough verified results build up (the daily calculation runs at 02:36 UTC). Models you chose stay as you set them.
- **To receive e-mail notices** (the morning message, approvals and alerts), check `EMAIL_PROVIDER` in `.env`. The value `mock` keeps notices in the app and on Telegram. Set it to `gmail` after connecting Google in the Connectors page (and `EMAIL_FROM_ADDRESS` to your own address), or to `sendgrid` with its key, then restart the api and worker services.
- **After the upgrade,** System Health shows 4.111.0 and the migration head 660. The Security page shows fewer open items after the next nightly scan (03:00 UTC), and the next morning message arrives on Telegram without changing any setting.

---

## [v4.110.0] -- 2026-11-21

Your money, looked after. ErezAgent can now read the invoices, receipts, bills and renewal notices that reach your mailbox (only if you allow it), keep the originals, notice a price that went up or a charge made twice, help you ask a supplier for a better deal, and prepare a business's period for its accountant. Your own finances stay private to you; each business has its own records. Nothing is sent to a supplier and nothing changes in a business without your approval.

### Added

- **Allow ErezAgent to read financial documents from a mailbox.** Under **Executive Office > Personal Finances**, choose a mailbox and read the permission text. When you accept it, ErezAgent looks at the mail only to find financial documents and keeps just those, together with their original files. Every other message is looked at only to decide that, and nothing of it is kept or logged. Reading is read only: ErezAgent cannot send, delete or change anything in your mailbox through this permission. You choose how far back to read (12 months unless you change it), you can pause or stop it at any time, and when you stop you decide whether to keep or erase what was found. A business can have its own mailbox connection, or you can choose one connection that several businesses share.
- **Invoices, receipts and notices in English and Hebrew.** Each document is read for its supplier, number, dates, amounts and VAT, with Israeli invoice formats understood, and every field is marked as read from the document, inferred or missing. A document stays "to check" until you confirm it, so look over the ones marked for review. The same document arriving twice, by mail or by upload, is kept once. You can also upload a document, and import a bank or card statement (CSV or Excel) into your private ledger.
- **Your private finances stay yours.** Documents, recurring expenses and findings found in your own mailbox are visible only to you: not to other users, to your businesses, to the Executive Board or to any agent. Moving a document into a business is always your decision, with an approval that shows exactly what moves; an automatic suggestion, or a rule you create for a sender, never moves anything by itself.
- **Recurring expenses and what ErezAgent notices.** Subscriptions, bills, renewals and trials are collected from your documents and statements with their price history. ErezAgent points out a price increase, a possible duplicate charge, services that may overlap (shown as "possible", never as unnecessary) and a renewal or the end of a trial that is coming up. A service is called under-used only when a usage figure you or a connector supplied shows it. Every finding shows the evidence it rests on.
- **Savings, counted carefully.** For each finding you can look at researched alternatives (a price appears only with its source and the date it was read), record what you decide, and ask for the saving to be confirmed. Three figures stay apart and are never added together: the saving expected from an alternative, the saving you recorded, and the saving confirmed by a later bill. Only a later bill counts as saved. A business sees the same findings and savings in a new **Cost review** tab of the Finance Department.
- **Ask a supplier, with your approval.** For a finding you can prepare a request for a discount, a refund, a cancellation, a downgrade, a change of plan or a price question. You see the recipient and the exact text, and nothing is sent until you approve that request; approving a recommendation never sends anything. ErezAgent follows up if the supplier does not answer, and notices the supplier's reply. Where a supplier only accepts a cancellation on its website, you can have ErezAgent prepare the steps for you to review, and each submit is its own approval.
- **Accounting & CPA Readiness for each business.** In the Finance Department, a new tab shows a business's reporting periods: which payments have their original document, which matches ErezAgent proposes for you to confirm, what is missing or differs, and a readiness summary that counts what is verified and what is open (never a score). You state what your accountant asks for, issue a numbered package of the period, download it as a ZIP, and ask your accountant to review it. An accountant you invite sees one document at a time, with no download, and sees names and identifiers only after you allow it for that package. ErezAgent prepares the records; it does not say that the books meet any rule and it does not replace your accountant.
- **Ask in chat or by voice.** "What is waiting in my finances?", "Is the March period ready for the accountant?", "Confirm this invoice", "Move this document to my business" and "Ask the supplier for a refund" work in Hebrew and English. A spoken request to a supplier is read back in full and waits for your yes.
- **My Day, the weekly review, notices, Telegram and the phone.** A short money line (documents to check, open findings, renewals coming up) appears in My Day and the weekly review. New findings are announced once, with no supplier name or amount in the notice, and respect your quiet hours. Approvals of a supplier request or a document move are decided in the web app.
- **Keep records for as long as you need.** Financial originals and an accountant's sign-off are kept for 7 years unless you change it under **Personal Finances > How long financial records are kept** (a whole number of days between 365 and 36,500). Records are removed only after that period, a week after the first report-only run, and never while open work still needs them. Check the period that applies to you with your accountant.
- **A plan option.** Financial Administration is included in every plan; the plan editor and the managed-install form now carry a switch to leave it out of a plan.

### Changed

- **A finance saving is approved through an approval you decide.** Approving a savings opportunity found by the finance scanner creates an approval that shows what will happen.
- **Each saving is counted once.** The same subscription found again is recognised, and a subscription's saving is checked each time against what was actually recorded.
- **Renewal reminders appear once.** Each renewal now raises one reminder, timed to the notice period of that subscription, instead of repeating.
- **A rise in a subscription's cost becomes a task** for the finance agent, not only a message.
- **The monthly cost of a subscription is worked out by the server** from the price you pay and the billing cycle, so every screen shows the same figure.
- **The Research Center follows your AI-analysis consent.** The question is masked as you have chosen, and with local-only processing no web search is made and only a private model is used.
- **Finance tasks and savings opportunities are written in Hebrew as well as English.**
- **Expert review of a package.** An accountant's review can now cover a whole period. Packages that cannot be built show a clear message, a package that was shortened says so, and one limit of 20 artifacts applies everywhere.
- **Subscriptions can belong to a business.** A subscription may now be linked to one of your businesses.

### Upgrade notes

- **Nothing to configure.** The upgrade adds the tables for financial documents, recurring expenses, findings, accounting periods and packages, the retention setting and five assistant skills, all automatically. No rows are added, nothing is read from a mailbox until you switch it on, and existing subscriptions are linked to a business only where you have exactly one business. There are no new environment variables, Helm values or installer changes.
- **After the upgrade,** open Executive Office > Personal Finances to allow a mailbox, and the Finance Department's Accounting & CPA Readiness tab to start a period. Reading uses the Google connection you already have for the mailbox, and the AI-analysis consent in your workspace settings must be on for it to read.
- **To get started,** look over the first few documents it reads, in Hebrew and English, and confirm the ones marked for review. Each field shows whether it was read from the document, inferred or missing, so you can see at a glance what to check.
- **Recovery.** After you restore from a recovery point, mailbox reading starts again from the start of its reading window; documents already kept are recognised and nothing is stored twice, and no request is sent to a supplier again by itself.

---


## [v4.109.0] -- 2026-11-20

ErezAgent in Hebrew. Every page of the web application is now available in Hebrew with a right-to-left layout, and each person chooses English or Hebrew for themselves. This release also makes the assistant understand more Hebrew requests, shows many of the sentences the system writes itself in Hebrew, and repairs a few things in the voice panel and the chat.

### Added

- **Choose your language: English or Hebrew.** Open **Settings > Appearance**, find **Interface language** next to the theme and choose **Automatic**, **English** or **עברית**. Automatic follows your business language and then your browser. The choice is applied at once, saved with your account and follows you to every device. Everyone who signs in can also switch with the small **EN | HE** control in the footer of the side menu; provider staff and outside reviewers find it in the page header. Nothing changes on upgrade: everyone starts as before until they choose.
- **Every page in Hebrew, right to left.** Menus, buttons, forms, tables, dialogs, notices, empty states and the title in the browser tab are in Hebrew on all pages of the web application, including the sign-in pages, Settings, the Executive Office, chat and voice, Approvals, Mission Control, Agents, Skills, Connectors, Security, Recovery, Billing, Finance, Revenue, Customers, Growth, Ventures, Build My Business, Business Records, the Objective Center with the Decision Lab, and the staff, provider and outside-reviewer areas. In Hebrew the whole layout is mirrored: the menu is on the right and the side panel on the left, arrows, steps and sliding panels point and move the other way, notifications appear at the bottom left, and the arrow keys move along tabs in the direction you read. English looks exactly as before.
- **A Hebrew font.** Hebrew letters use Heebo, which is bundled with the application, so no page contacts another site to display text. Latin letters keep Inter.
- **Dates, numbers and money follow the language.** In Hebrew they appear the Israeli way (for example 19.11.2026 and 1,234.50) with Latin digits; in English they look as before. Relative times such as "5 minutes ago" read correctly in both languages, and counts use the right form ("1 requirement", "2 requirements"). The date and time fields you type into are the browser's own and follow your browser's language.
- **Charts, code and identifiers stay left to right.** Charts keep their usual direction inside a Hebrew page, and code, identifiers, web addresses, amounts and the SHA-256 fingerprint of an approval keep their own order, so they read correctly inside Hebrew text.
- **Names and descriptions of the built-in agents, skills, connectors, add-ons, approval chains, record templates and workflows appear in Hebrew** with the interface. Names and descriptions you wrote yourself, and anything you changed, are shown exactly as you typed them. Product names such as Gmail or Stripe and plan names stay in Latin letters.
- **Many sentences the system writes itself are shown in Hebrew.** In the Hebrew interface the setup steps on Start here, the next step of a mission, the weekly guidance, the connection readiness details, the license feature names, System Health and the Readiness Check, the Backup Center, the updates raised for your attention, statement and invoice notes, payment-import reasons and gateway hints, the practice and quality screens (method names, steps and the reasons behind each choice), finance, cost and growth notes, the venture setup steps, and the Business Twin, customer, contract, calendar, objective and launch messages are shown in Hebrew. Text that a person or an AI model wrote is still shown as it was written.
- **More Hebrew requests are understood in chat and voice.** Write for example "לבנות אפליקציית Android עבור הלקוח דנה", "תבנה לי אפליקציית אנדרואיד ללקוח" or "בנה אפליקציה עבור Acme" and ErezAgent opens the customer delivery flow (requirements, a technical plan and a review by the Executive Board before anything is built); say "customer" or "client" (לקוח) or write the customer's name in Latin letters so the request is recognised at once. "מה צריך אותי עכשיו" (what needs me now) and "הראה לי את הלקוח אקמה" (show me the customer) work in Hebrew as well. Hebrew requests for reminders, tasks, routines, today, open loops, decisions, meeting preparation, recall of earlier conversations and the recovery status were already understood and keep working; any other request goes to the assistant, which decides what you mean.
- **Chat, voice and approvals handle mixed Hebrew and English text.** Each message and each line of a reply reads in its own direction, so an English line inside a Hebrew approval stays left to right with its punctuation on the correct side. What you approve is never translated or reformatted: the text of an approval and its fingerprint appear exactly as the system produced them, in any language; only the labels around them change.
- **The Hebrew wording follows one fixed glossary.** The Hebrew interface and the assistant's Hebrew replies use one word per concept, for example mission (משימה מנוהלת) and task (משימה), constitution (חוקה), health (תקינות, for example "ציון תקינות"), withdraw (משיכה), invoice due date (תאריך יעד), container (מכולה), Decision Lab (מעבדת החלטות), commit (קביעה) and Intelligence Economy (כלכלת האינטליגנציה). Role names, risk levels, approval decisions and plan names have one Hebrew label each, and no two values of one list share a label. The assistant's replies in Hebrew follow the same wording as the screens: links and buttons name the action (פתיחת ...) and sentences address you in the singular.

### Changed

- **The interface language is separate from the language the assistant answers in.** Settings > Assistant keeps **Language the assistant answers in** and **Language you speak**, and each now says so. Documents, e-mails, customer pages and the assistant's replies keep following their own language settings, and the interface language never changes how chat, voice and approvals understand or answer: the same request gives the same result in either language.
- **A few screens now follow the interface language instead of the answer language.** The plan limits, routines, the autonomy dial and learned preferences, the privacy review of memory, browser tasks, the personal mail, calendar and Drive connections, the Telegram link, the tool policy of an MCP server, the Canva connector, the wording of the Appearance control, the findings list of the Security page and the connect dialogs of Slack, Outlook, Zoom, Linear, Airtable, AWS, Railway and Fly.io. The Recovery tab follows the interface language unless you picked a language for the tab itself. Venture staff and provider staff without a language of their own start in their workspace's language.
- **Customer pages, the phone app and the web installer keep their own language handling.** The support, booking, document and record pages and the staff invitation page keep their own English, Hebrew and Arabic choice and their own look, whatever language the web application is in. The phone app keeps its own language setting. Arabic is not part of the web application.
- **Long reference texts stay in English.** The practice libraries with their cited sources, the guides on the Docs page and the legal documents are shown in English, left to right. The Docs page itself is translated.
- **A few English sentences read more clearly.** Counts now read "1 requirement" or "1 open of 1 step" instead of "(s)" where a number is shown; the support cost note no longer names an internal table; the descriptions of a few built-in skills and agents no longer mention internal file or function names; a review mode shows a word ("Required") instead of the stored value; a list of three tied options reads "A, B and C".
- **The Recovery Guide says plainly where recovery has been tested** and what to try before you rely on it, and the recovery notes in the 4.106.0 entry below were reworded the same way.
- **A few lines the system produces itself are still shown as the system names them** (for example the type of an action inside an approval and the stage of a failed apply), and the goal-brief interview follows the language of the brief.

### Fixed

- **The voice panel can be clicked again.** It stays above the chat history that opens for a spoken reply, so the microphone button is no longer covered, and its first message reads as one sentence.
- **Hebrew text boxes show their hint on the correct side.** An empty box takes the direction of the page and switches to the direction of what you type.
- **A reply with several lines is shown line by line.** A list of approvals in chat no longer runs together on one line, in English as well as Hebrew.
- **The mission Delivery card asks you to review requirements that are waiting.** Requirements that had been extracted but not yet reviewed were counted as none, so the card said "All requirements reviewed"; it now asks for the review.
- **The AI Service Desk opens for every case status.** Cases in twelve of the sixteen statuses could make the page fail to open.
- **Raw values are no longer shown on screen.** Statuses, severities, memory types, connector categories, billing terms, review modes and similar values on many pages are shown as words, and a value the screen does not know is shown as it came.
- **Several smaller repairs.** The hint of a wallet field is read by screen readers, the first-run help of the Launch Center names the installer, a step marker on the Objective Center has more contrast, and the lines of the billing overview are translated. AI recommendations for a digital asset are written in Hebrew when that screen is in Hebrew.

### Upgrade notes

- **Nothing to do.** The upgrade runs two small database updates and one data-only update, all automatic. One adds each person's interface language (nobody has one chosen at first), one adds the message keys that let the updates raised for your attention appear in Hebrew, and the data update rewrites the descriptions of a few built-in skills and agents (a description you edited yourself is left as it is). No rows are added. There are no new environment variables, Helm values or installer changes.
- **After the upgrade,** open Settings > Appearance: **Interface language** is listed next to the theme. Updates and notes that were stored before the upgrade (a statement note, an attention update, a rejected cost-import line) keep their English wording.

---

## [v4.108.0] -- 2026-11-18

A light appearance. Everyone who signs in can now choose Light, Dark or System, and the choice follows them to every device. This release also makes the Security page quieter and easier to read, gives new built-in agents the skills of their field, includes the application's fonts so no page contacts Google, and reduces false monitoring alerts on a busy server.

### Added

- **Light, Dark and System appearance.** Choose **Light**, **Dark** or **System** (follow your device) from the footer of the side menu, or from Settings > Appearance for owners. System switches by itself when your device does. The choice is saved with your account, so it follows you to every device and every business you work in, and nobody else can see or change it. It is available to owners, operators, observers, venture staff, provider staff and outside reviewers (provider staff and outside reviewers find it in the page header). Dark remains the default, and nobody is switched to another appearance when they upgrade.
- **Every page, chart and diagram follows the chosen appearance.** Panels, badges, status colours, forms, dialogs, banners and toasts are readable on a light page; charts have light grids, labels and tooltips; the agent network diagram and the memory graph have a light version; indicator lights and glows are softer. The orb and the Dashboard network view keep their dark panel in both appearances. Your customers' pages (support, booking, documents and records) and the staff invitation page keep their own look whichever appearance you choose.
- **Security findings are grouped by kind.** The Security page lists real vulnerabilities first, then items to review, then one line per kind of coding-style note (for example "Errors ignored on purpose: 253 of this kind") instead of hundreds of separate rows. Each line explains in one sentence what that kind means, in English or Hebrew. Select a line to open its findings.
- **Set findings aside as "Not a problem", with a reason.** The owner can set a whole kind, a selection or a single finding aside, with a short written reason (3 to 500 characters) that is shown once more before anything is saved. Those findings stay visible under Status > Not a problem, each with its reason, and are no longer counted as open. The reason is required on every route that sets a finding aside, and the finding records who set it aside and when. Setting a selection aside never includes critical or high findings or detected secrets: they stay open, the notice says how many were left, and they are set aside one at a time. Operators and observers see everything, including the reasons, and cannot change findings.
- **Known harmless matches are set aside for you.** A "hard-coded password" note that is really a web address or an empty value, and the known harmless matches in the platform's own code (public keys, fixed hash values, placeholder values), are listed under Not a problem with the reason "Set aside automatically". Serious findings, dependency vulnerabilities and real secrets are never set aside automatically.
- **Agents added later start with the skills of their field.** A built-in agent added in a later release now receives the skills of its own department when it is created, the way the existing built-in agents did after the last update, instead of being left without skills. Skills that send something outside, pay, or run code elsewhere are never attached this way, and neither are personal-data skills. The skills of an agent you already use do not change, a skill you removed from an agent is never attached again, and agents created for a customer project from an approved proposal keep exactly the skill list that was approved. Sample agents created by the demo data also receive the skills of their department.
- **GPT-6.2 Astra and GPT-6.2 Sol are available as model options.** OpenAI's two new models, released on 2026-11-17, appear in the model lists (the What-If simulator and the cost and routing views) with their prices and their 1.05M-token context window: GPT-6.2 Astra at $8 per million input tokens and $40 per million output tokens (cached input $0.40), and GPT-6.2 Sol at $2 input and $10 output (cached input $0.10). They are options only: nothing switches to them by itself, and no routing default or agent's model changes. To use one, assign it to a task type under AI Model Routing & Cost. OpenAI bills a prompt of more than 272K tokens at a higher rate for the whole request (Astra $16 input / $60 output, Sol $4 / $15); the recorded cost of such a call now uses that rate, for these two models and for the other OpenAI models that have the same higher rate (GPT-6.1 Sol and Terra, GPT-6 Astra, Sol and Luna, and the GPT-5.4, 5.5 and 5.6 models). The What-If simulator prices totals over many calls at the standard rate. There is nothing to configure and no new environment variable.

### Changed

- **The application includes its own fonts.** Inter and JetBrains Mono are now part of the web application, so it no longer contacts Google to display text, and the fonts appear correctly on installations without internet access. The browser's content security policy now allows fonts and styles from your own server only.
- **The secret scan finishes on a normal installation.** The Security page and a project's certification no longer report it as "not run". Tests of the platform itself, installed packages, build output and similar folders are skipped; a project's own files, including its tests and fixtures, are read. A scan that cannot finish is reported as not run, never as clean.
- **The security passport history is saved after every scan again.**
- **Fewer false alerts on a busy server.** A short pause in the monitoring database no longer sends a burst of alerts to Telegram. An alert for the API or the worker being down now waits 3 minutes before it is sent, so a real outage still alerts but a short stall does not.
- **The monitoring source is watched by one alert.** If the monitoring data source itself (Prometheus) cannot be queried for 5 minutes, one "Monitoring Data Source Not Reachable" alert is sent, because no other alert can be checked then.
- **Text on coloured buttons, notification badges and side-menu shortcut codes is easier to read** in both appearances. The Security page's Approve, Block Route and Active labels are white on their solid fill, and the notification badge on the side menu is a solid red so the number reads in dark too.
- **The Security page works in both appearances and on a phone screen**, and its findings list is available in Hebrew and English.
- **Every page follows the light appearance, and the dark appearance was checked page by page.** Status chips and badges that had lost their tint now show it, and a few small labels and badges that were hard to read in the dark appearance have more contrast.
- **The light appearance is easier to read on more screens.** Small status labels, progress figures and badges on Agents, Company Health, Connectors, Missions, AI Resources and Strategic Lessons are darker, the selected-filter buttons and red labels have more contrast, and switches that are off are clearly visible.
- **Boxes inside cards are readable in the light appearance.** Recessed boxes, inputs and code areas (for example on the Goal brief page) are now a soft tint instead of a grey block.
- **The staff area has a menu button on a phone.** The side menu opens as a drawer on a narrow screen, so the page has the full width, and the AI Service Desk and Business Records pages fit a phone screen.
- **Several screens now fit narrow phone screens.** Customers, CRM Workspace, Contracts, Document Review, Executive Chronicle, Capability Engine, Goal Planner, Governance, Decision Intelligence and Operating Doctrine show one pane at a time, scroll their tab rows and wrap their buttons instead of cutting them off.
- **Some borders and glows that were not drawn now appear.** A few colours were written in a form the browser could not read, so their borders and glows were missing; they now render as designed.

### Upgrade notes

- **Nothing to configure.** The upgrade adds a setting for each person's appearance automatically, and everyone starts on Dark. There are no new environment variables.
- **Security findings.** Existing coding-style notes of the usual kinds (errors ignored on purpose, `assert`, the subprocess module and calls to it, a program started by its short name) are grouped at once. Other existing findings get their kind on the next scan, which also sets aside the harmless "password" look-alikes. A very large project can exceed the 10 minute limit of a project's secret scan; the scan is then reported as not run.
- **If you edited the Caddyfile by hand,** the upgrade keeps your file and writes this release's copy next to it as `Caddyfile.new`. To adopt the font change, remove `https://fonts.googleapis.com` from `style-src` and `https://fonts.gstatic.com` from `font-src` in each `Content-Security-Policy` line, then restart Caddy (`docker compose restart caddy`). Leaving them in does no harm. An unedited Caddyfile is updated for you, and nothing needs to change on Kubernetes.
- **If you edited `infrastructure/grafana/provisioning/alerting/rules.yml` or `docker-compose.yml`,** the installer keeps your files as before. To get the quieter alerts, set `execErrState: OK` in the rules you want to stop alerting on an evaluation error (the API-down and worker-down rules keep `Alerting` and `for: 3m`; the new "Monitoring Data Source Not Reachable" rule, `ea-alert-metrics-source-down`, also keeps `Alerting`), and add `GF_DATABASE_WAL: "true"` to the grafana service.

---

## [v4.107.2] -- 2026-11-17

Every card on the Connectors page now connects: Slack, Outlook, Zoom, Linear, Airtable, AWS, Railway and Fly.io. This release also adds filters and bulk actions to the Security page, editing of backup schedules, a "Grant all" button for an agent's skills, a way to add a connection for one venture, and several fixes to alerts, chat follow-ups and upgrades.

### Added

- **Linear works.** Connect Linear on the Connectors page with a personal API key; the key is checked with Linear before it is saved, for the whole workspace or for one venture. Your agents can then read your teams, projects and issues, and propose a new issue or a change to one. Every new or changed issue waits for your approval and shows exactly what will be written, and an issue is created once even if the request has to be sent again.
- **Airtable works.** Connect Airtable with a personal access token limited to the bases you choose. Your agents can read bases, tables and records, and propose a new record or a change to one. Every new or changed record waits for your approval. You can name a reference field in your tables so a record is never added twice, or ask for a record to be matched on up to three of its fields.
- **AWS works.** Connect the access key of a dedicated IAM user to see the state of your account: EC2 instances, S3 buckets and object lists (names and sizes, never file contents), CloudWatch alarms and metrics, in the regions you allow. A Lambda function can be run only if you listed it when you connected, and every run waits for the owner's approval with the exact function, region and input shown. The key of the root user is not accepted. The Administrator Guide has a sample read-only policy and a separate policy for the functions you choose.
- **Railway and Fly.io on the Connectors page.** Their cards now connect the same deployment provider you find on the Launch Infrastructure page: connect, check or disconnect it in either place, for the whole workspace. Every deployment still waits for your approval.
- **Slack works.** Connect your Slack workspace on the Connectors page, for the whole workspace or for one venture. Your agents can list channels and people, read the channels the app was invited to, and propose a message to a channel, a reply in a thread or a direct message. Every message waits for your approval, and the approval shows exactly what will be posted and where. Disconnecting also removes the app's access in Slack. Your administrator registers a Slack app once for the installation; the connect dialog lists the steps.
- **Outlook works.** Connect a business mailbox in Microsoft 365 or Outlook.com by signing in with Microsoft. Your agents can read the inbox and one message in full, see the calendar and its free and busy times, and propose a mail, a reply, a new event (with a Teams link if you ask) or a change to an event. Every mail and every calendar change waits for your approval; a reply is sent only to the address you approved. Features that send or read business mail use Outlook when Gmail is not connected. A person's own private mailbox is not part of this connection. Your administrator registers a Microsoft app once for the installation.
- **Zoom works.** Connect a Zoom account by signing in with Zoom. Your agents can list upcoming meetings and cloud recordings, read the transcript of a recorded meeting, and propose a new meeting, a change or a cancellation. Every one of these waits for your approval, and new meetings start with the waiting room on. Disconnecting also removes the app's access in Zoom. Your administrator registers a Zoom app once for the installation.
- **Filter and select findings on the Security page.** The findings list can be filtered by severity, status, kind and a text search, shows how many match, and loads more on request. Select several findings and acknowledge them, or send up to 25 for verification, in one step. The most serious findings are listed first.
- **Edit an existing backup schedule.** Each schedule in the Backup Center has an Edit button for its name, timing and how many days backups are kept. Recovery-point timing is still set in the Recovery tab.
- **Grant all fitting skills to an agent.** An agent's Skills panel offers every skill that fits its department in one step ("Grant all"), and both skill lists are sorted A to Z. Personal-data skills are never offered.
- **Add a connection for one venture, or for the workspace.** A connector that is already connected now has an "Add for a venture" button, so one venture can use its own account next to the workspace-wide one.
- **Open and dismiss from Focus.** Items in Executive Office > Focus now have **Open** (a security alert opens the Security page) and **Dismiss**. The invented "5 min" estimate on each item is gone.
- **Agents start with the skills of their field.** Each built-in agent now has the skills that fit its department: for example the Investment Manager and Business Records agents, which had none, and agents that were missing skills of their own field. Skills that send or post outside, and personal-data skills, are never added this way. An owner can still revoke any of them on the agent's Skills panel.

### Changed

- **Fewer false "slow API" alerts.** The latency alert now ignores the AI chat, voice, streaming and repair requests, which are slow by design, and stays quiet when there is almost no traffic. It also waits 10 minutes before alerting.
- **An optional search tool you never set up no longer raises an alert.** A built-in capability whose key was never entered (for example Exa AI Search) now shows as "not connected" instead of "not responding".
- **A short "yes" continues the conversation.** After the assistant offers to do something ("Want me to do that now?"), "please do it" or "yes" goes back to the same assistant with the conversation, instead of asking who should take it.
- **The message box stays usable** while a reply is being prepared, so you can type your next message.
- **Turning on recovery keeps your regular backup schedule.** Setting up recovery points no longer replaces the daily local backup; both run. Changing how often recovery points are taken also updates the next run time shown in the Backup Center.
- **The security scan reports each finding once.** Each scheduled scan now keeps one entry per finding, closes findings it no longer sees, and leaves test code out. A long list of repeated low-priority notes no longer hides what matters.
- **The pre-upgrade backup is waited for.** The upgrade scripts now wait while the Backup Center prepares the backup, instead of stopping when it is still queued.
- **Backup and Recovery buttons are easier to read.** Button and label contrast on both pages is higher.
- **Every connector card can be connected.** The Connectors page no longer marks any card "Not available yet": Slack, Outlook and Zoom now have a Connect button like the others.
- **What other people wrote stays information.** Text that comes back from Slack, Outlook or Zoom (messages, mail, event titles, transcripts) reaches your agents with phone numbers, addresses and similar details masked, and marked as other people's words, so it informs an answer and is never followed as an instruction. This covers names, addresses and links as well as the text itself. After an agent has read from one of these apps, it answers you from what it read and asks before doing anything else in that turn.

### Upgrade notes

- **Slack, Outlook and Zoom: optional settings.** The upgrade adds five optional settings to `.env`, all blank except the last default: `MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET`, `MICROSOFT_TENANT` (`common`), `ZOOM_CLIENT_ID` and `ZOOM_CLIENT_SECRET`. Slack keeps using `SLACK_CLIENT_ID` and `SLACK_CLIENT_SECRET`. Fill in the pair of an app only if you want to use that connector, then restart the API and the worker; the Admin Guide has the steps for each app. On Kubernetes, add the same keys to `erezagent-secrets`.
- **A Slack connection made before this version** keeps posting. To let your agents read channel messages as well, add the `channels:history` scope to your Slack app and connect Slack again.
- **A database step (641)** adds the assistant's skills for Slack, Outlook and Zoom. It inserts nothing else and changes no existing data.
- **A second database step (643)** gives each built-in agent the default skills of its department. It changes only which skills agents hold; no other data is touched.

---

## [v4.107.1] -- 2026-11-14

Shekel prices with Israeli VAT at checkout. If you buy from Israel you now see and pay your plan in shekels, with VAT shown as its own line before you pay. Everyone else keeps paying in US dollars, exactly as before. Plan and add-on prices in the catalog stay in US dollars.

### Added

- **Your country at checkout.** When you buy a plan, change to a larger plan or buy an add-on, Plan & Billing asks for your country. Choose Israel and the price is shown and charged in shekels with Israeli VAT; choose any other country and it is shown and charged in US dollars, without Israeli VAT. If your workspace is in Hebrew or your computer is set to Israel time, Israel is suggested and you can change it. The country is always shown and never chosen for you silently, also when a purchase is made through the API. The country you choose is your own statement of where you buy from; it decides the currency and whether Israeli VAT applies.
- **The full price before you pay.** Before you are sent to the payment page you see the price, the VAT line and the total, for example "₪359 + VAT 18% = ₪423.62", together with the exchange rate that was used and its date. The shekel price before VAT is a whole number of shekels. If the price changes between the moment you saw it and the moment you confirm (for example because the exchange rate was refreshed), you are shown the new total and asked to confirm again; you are never charged a total you did not see.
- **One currency per subscription.** A subscription keeps the currency of its first payment. Renewals, plan changes and add-ons of a shekel subscription are in shekels with VAT; those of a dollar subscription are in dollars. A renewal that your payment provider collects on its own (Stripe, PayPal) keeps the shekel price and the VAT rate of the purchase. A renewal ErezAgent charges or invoices itself (Pelecard, billing by invoice) uses the exchange rate of the purchase and the VAT rate in force on the day of the renewal. Starting a plan change and not paying for it leaves your current price and exchange rate exactly as they were.
- **Billing history in the currency you paid.** Each line of your billing history shows the amount in the currency that was charged, and "incl. VAT" with the rate when VAT was part of it (another tax keeps its own name). Every shekel payment, renewals included, shows its VAT line. An invoice keeps the VAT rate it was issued with, also when the rate changes later. The purchase messages, the subscription status and the billing history are shown in Hebrew for a Hebrew workspace.
- **Refunds in the currency you paid.** A refund of a shekel payment is made in shekels, up to the shekel amount that was collected. For integrations: a refund request now takes `amount`, stated in the currency of the payment; the earlier field `amount_usd` still works and means the same figure.
- **For the platform owner: the Israeli VAT rate.** Licensing > Plans has a new setting, "Israeli VAT for plan purchases". It starts at 18% and you can set any rate from 0 to 100. A change applies to purchases from then on for every buyer in Israel, whichever workspace they buy from; every change is kept in a list with its date, and documents already issued keep their rate. The same screen shows, next to each dollar price, what a buyer in Israel sees in shekels at today's rate. The dollar price stays the one you edit.
- **For the platform owner: today's exchange rate by hand.** If the daily exchange rate cannot be refreshed for several days, shekel prices pause and you see an item in Attention. Under Licensing > Plans you can then enter today's rate (shekels per dollar, close to the last known rate); shekel prices continue at once, the entry is recorded, and the next published rate replaces it.

### Changed

- **Payment providers and shekels.** Stripe, PayPal and Rapyd take shekel payments for plans. A provider that cannot take a shekel payment for a plan is not used for one: you get a short message and can choose another provider.
- **Pelecard recurring charge.** The recurring card charge of a subscription that already runs on Pelecard is now sent with its amount and its currency stated together, so a dollar subscription is charged in dollars and a shekel subscription in shekels. Buying a plan through Pelecard is still not offered.
- **A payment in a different currency is not accepted for a purchase.** If a payment arrives in another currency than the purchase was quoted in, the plan does not change and you see one notice in Attention so you can review it with the payment provider. When you change your country before paying, the earlier payment page is closed where the provider allows it (Stripe), and an add-on waiting for payment in the other currency is withdrawn so you can buy it again in the new one. A payment that is lower than the price of an add-on leaves the add-on waiting, as already happens for plans.
- **A declined renewal is reported.** When the payment provider reports that a renewal payment did not go through, the subscription is marked past due and you see an item in Attention, for shekel and dollar subscriptions alike.
- **A security update of a library.** The library that checks a venture's domain ownership (dnspython) is updated to 2.9.2, which fixes a published weakness. Nothing changes in how the feature works.
- **Installers.** The plan list in the installers stays in US dollars and now says that customers in Israel see the price in shekels with VAT at checkout.

### Good to know

- Billing documents remain usage statements and invoice drafts. They are not tax invoices; if you need an Israeli tax invoice, issue it from your invoicing system.
- Discounts and promotion codes are taken off the dollar price first; the result is then converted to shekels.
- Reports that add up revenue (for example monthly recurring revenue) stay in US dollars: a shekel payment is counted at the exchange rate of its purchase.

### Upgrade notes

- **One database step (640).** The upgrade adds it by itself. It adds the currency fields and the VAT setting, marks every existing subscription as a dollar subscription and inserts nothing else. Existing subscriptions, prices and invoices do not change.
- **Nothing to configure.** There is no new environment variable and no new Helm value. The VAT rate is 18% until the platform owner changes it under Licensing > Plans.
- **Exchange rate.** Shekel prices use the exchange rate the installation already refreshes every day. If no current rate is available, a buyer in Israel is told that shekel prices are paused for a short while and to try again later, the platform owner sees an item in Attention and can enter today's rate under Licensing > Plans; nobody is charged at an outdated rate.
- **Going back.** Rolling back to v4.107.0 removes the new fields and the VAT setting. Do this only before a shekel purchase was made: the shekel amounts of purchases are kept in those fields, while their dollar equivalents stay on the invoices.
- **Before the first shekel sale, check with your payment provider** that your account can accept shekels, and make one small test purchase.

---

## [v4.107.0] -- 2026-11-13

Personal Assistant. ErezAgent now looks after your own day as well as your business: reminders, your day at a glance, commitments, your own mail, calendar and Drive, Telegram, the phone app and voice, all on the same approvals you already use. The release also brings routines that run on a schedule, optional browser tasks, a Canva connector, refreshed customer pages and plan limits for the assistant. An installation upgrades from v4.106.2 (or an earlier v4.106.x) straight to v4.107.0. Please read the Upgrade notes at the end before you upgrade: some behaviour changes, and one step of the upgrade cannot be rolled back.

### Added

#### Personal assistant

- **Reminders, repeats and snooze.** Say or type "remind me tomorrow at 9 to call Dana", "every Sunday at 8", "in 2 hours" or "passport expires on 15 March 2027", in English or Hebrew, or set a reminder in Personal Tasks with the time picker. Reminders use your own time zone and keep their clock time when the clocks change. Repeats can be daily, on weekdays, on chosen days, on a day of the month or on its last day. You can snooze for an hour or until tomorrow. When a time is not clear ("at 6", a time that has passed), the assistant asks instead of guessing, and every reply repeats the exact time. Each reminder reaches you once, and after a pause of the system one message lists what came due.
- **My Day.** A Today card in the Executive Office, in the phone app and by asking "what is on my plate today?" shows your reminders, tasks and commitments that are due, your appointments and the customer commitments of the business. One morning message brings it to you at your own morning time (08:00 unless you choose another).
- **Evening close and weekly review.** In the evening you get a short close only when something slipped, with a choice per item: done, tomorrow or drop. Once a week (Friday at 12:00 unless you change it) a review lists the week's counts, what is overdue, the decisions whose check date has come, what each venture needs from you, your meeting hours, how committed decisions turned out against what was expected, and an estimate of AI cost and savings. You set or clear each time in Settings > Assistant.
- **Commitments and Waiting-for.** "Dana owes me the contract by Thursday" or "I owe Dana the proposal" creates one entry, with where it was said. Work for a person who has an account is handed to them. For a person without an account, the **Message** button on the entry drafts an e-mail or WhatsApp message that you read and approve before it is sent, once.
- **Follow-ups for overdue commitments.** Once a day the assistant drafts a follow-up for commitments owed to you that are past their date. Nothing is sent until you approve it. It waits at least three days between follow-ups, never writes to an address that asked not to receive mail, and stops for a commitment once you turn its follow-up down.
- **Decision journal.** "I decided to hire Dana because she can start next week" is written to your private decision journal. The assistant asks what you expect and when to check; the weekly review brings the decision back on that date and you record how it turned out. The journal is yours alone.
- **Shareable brief.** Your Today, evening or weekly brief can be prepared as a copy for someone else: business items only, with personal items and the decision journal left out and identifying details masked. You see the exact text first, and sending it waits for your approval.
- **Recall with sources.** "What did Dana say about the lease?" answers from your own conversations, your private notes, the business memory and confirmed meeting outcomes. Each source is quoted with its date and a link, and when nothing is found the assistant says so instead of guessing.
- **Private memory.** A note you type in chat, an answer the assistant gives you and a note you send from Telegram are saved private to you. Each conversation that has gone quiet gets a short private summary, so recall can find it later; deleting the conversation deletes its summary. The Memory page marks what is "Private to you" and which venture a memory belongs to.
- **Notifications that respect your time.** Settings > Assistant holds your languages, time zone, quiet hours, focus periods, how proactive the assistant should be, and which channels it may use: the app, browser notifications, the phone app, your linked Telegram chat and e-mail. A notice during quiet hours is held, not dropped, and arrives when they end, several at once as one message. Critical notices (security, recovery, an approval about to expire) always reach you. Getting Started has an optional step "Set up your assistant".
- **Telegram as a full way to talk to your assistant.** Link your own chat in Settings > Assistant > Connect Telegram: send the code to the bot, then type the six-digit number it answers into the web app. After that you write to the assistant as you do in the app, in English or Hebrew, and the conversation carries on from message to message. Questions come with Yes and No buttons. `/remember` followed by a note, or a forwarded message, is saved to your private memory. A voice message is repeated back ("I heard: ...") before anything is done. An audio file, such as a recording, is saved to your private notes and never acted on. Pictures and files are not read in Telegram yet, and the assistant says so. Results of work you asked for arrive in the same chat, once.
- **Telegram approvals show what you approve.** An approval message shows the recipient, subject, text and amount, and carries a short check code. If the request changed after the message was sent, the buttons do nothing and point you to the Approvals page. Approvals that belong in the web app say so instead of offering buttons, and buttons disappear once the approval is decided anywhere.
- **Chat and voice in the phone app.** A new Chat tab lets you type or hold the microphone button; the words appear for you to check before you send. Yes and No buttons answer for you, results of finished work appear in the conversation, an offline phone keeps your message for later, and replies can be read aloud. The app follows your phone's language or your own choice, and Hebrew screens read right to left. Accounts with an authenticator app can now sign in on the phone.
- **Results come back to the conversation that asked.** When a mission finishes, an approved action runs, a background task ends or a new venture is ready, one short message appears in the conversation that started it, in your language. If you are not in that conversation, you also get a notice on your phone, Telegram or e-mail according to your settings.
- **Routines: work on a schedule, approved on every run.** Say "create a routine every Monday at 9 to prepare the weekly report", or pick a schedule in Workflows and see the next three run times before you save. A new routine stays off until an owner switches it on in the web app. Every run then asks for your approval first, and the approval lists each step with the exact values it will use. An owner can turn the per-run approval off for a routine that only does internal, low-risk steps; a step that sends something outside always shows you the exact content first. You can pause a routine, run it once now and see its recent runs. Runs that fall while the system is off are not made up later: you get a short note and the routine continues at its next time. A routine that fails three times in a row, or reaches its token limit for one run, pauses and tells you. Changing what a routine does switches it off until an owner switches it on again.
- **A routine's token limit counts everything it starts**, including work an agent does later on a task the routine created. At the limit the run's AI work stops and you get a notice; tasks that belong to a person are never cancelled. Each run in the history shows the tokens it used.
- **Smarter plans.** A plan can draft from what an earlier step found ("research, then write the e-mail"), uses a similar plan that worked before as an example, and a plan that makes no progress for two hours is noticed and picked up again. A step that would fill in an address or a key from an earlier result waits for you first.
- **See and undo what the assistant learned from your edits.** Settings lists the writing preferences proposed from your own edits (for example "you shortened 5 of your last 6 drafts"), shows whether each is waiting for approval or in use, and lets you revoke one at once.
- **An autonomy dial for internal work.** On the Autonomy page an owner can let drafting, lead scoring and meeting briefs run without an approval card once they have been approved and completed ten times without a reversal. The change is proposed with its evidence and takes effect only after you approve it; reversing one run, or the Reset button, puts the action back behind an approval at once. Anything that reaches outside the system always asks.
- **Connect your own mailbox, calendar and Drive.** In Settings an owner can connect their own Google mailbox, calendar and Drive. These connections are yours alone: only your own requests use them. Google is asked only for what the assistant uses (reading your mail and sending the replies you approve, reading your calendars, reading your Drive), and if you do not allow sending the card shows "reading only". Disconnecting also asks Google to remove the access.
- **Ask about your inbox and your week.** "What needs a reply?" sorts your recent mail into what needs a reply, what you are waiting on and the rest. "When am I free for an hour this week?" looks across your calendars in your own time zone. You can ask for the text of one Drive document. What is read is shown to you in the conversation and is not stored.
- **Reply in the same thread, after you approve.** "Reply to Dana that Sunday works" drafts a reply in the same Gmail conversation. The approval card shows the whole text, the message being answered and the address it goes from. The reply is shown to you only, decided by you only and sent once.
- **Meeting briefs and recaps.** "Prepare me for my meeting with Dana" gives who attends, your open commitments with them, the recent mail and what the meeting should decide, with each part marked as taken from your records or written by the assistant. After the meeting, a memo becomes proposed decisions and action items, and "send the recap to the attendees" drafts it to the people on the invitation, sent once after you approve.
- **Follow-ups, shared briefs and recaps go from your own mailbox** when it is connected with permission to send; otherwise from the business mailbox, and the approval card always names the address.
- **Move a meeting or book one by asking.** "Move my meeting with Dana to Thursday at 3" checks availability, shows the new time and waits for your approval.
- **"That's not what I meant".** One tap on the latest reply tells the assistant it misunderstood, and your own scorecard shows how often requests went wrong over the last 30 days.
- **Where an answer comes from.** Answers built from your records end with a source line such as "Source: the customer records, as of 10:42", and an answer written by a model after using tools says so.

#### Marketing

- **Canva for your marketing designs.** Connect your own Canva account to a venture and the marketing and design agents can create designs (blank, from an image, or filled in from a brand template), upload Design Studio assets, list your designs and brand templates, and bring a finished design back into the Design Studio as a draft (PNG, JPG, PDF, GIF, PowerPoint or MP4). Every change in Canva waits for the owner's approval and shows exactly what will be sent. Canva never publishes anything: publishing stays with your social channels and their approvals. The Canva card on the Connectors page walks you through the setup in English or Hebrew and shows what your Canva plan allows.
- **Create a design and export it with one approval.** In the Design Studio, **Create in Canva** has the option **Also export it as a file**. You approve once and the approval lists both steps. If the export does not work, the design stays in Canva and a retry exports it without creating another one.
- **Connections made for one venture are shown on the Connectors page**, and an owner can check or disconnect one venture's connection without touching the others.
- **Gemini 4 Carbon is available as a model.** Google's strongest reasoning model can be chosen in an agent's model setting and in the AI resources list. It is priced like Gemini 4 Argon: $2 / $10 per million tokens until 30 November 2026 and $4 / $20 from 1 December, applied automatically in cost reports. Nothing is switched to it for you.

#### Customer pages

- **A new, cleaner look for the support, booking, document and record pages**, with your logo and colour, clear forms, friendly messages and a three-step booking.
- **Hebrew, Arabic and English.** The pages open in your venture's language, right to left where it applies, and a selector in the header lets a visitor switch. Dates and times follow the language.
- **A reference for every support request.** A request carries a short reference such as ER-7K4M2Q, shown to the customer when they send it and on their request page. In the AI Service Desk you can search by reference or by words of the title.
- **Booking shows the real free times**: your opening hours minus meetings already booked and busy times in your calendar, in the customer's own time zone. A full day says so and offers the next day with room.
- **Your own privacy and terms links** can be added in Customer pages and appear at the bottom of every customer page.

#### Browser tasks and connected tools

- **Browser tasks, off until you turn them on.** For a site that has no connection to ErezAgent, the assistant can run a short list of browser steps for you: open a page, fill a field, choose an option, click a button, read some text or take a screenshot. You choose which sites each browser profile may open, you keep passwords as saved secrets that are never shown again, and every task waits for your own approval in the web app with each step listed. You can stop a running task with one click and see its steps, text and screenshots in Settings > Browser tasks. An administrator first allows browser tasks for the installation, then an owner switches them on.
- **An optional built-in browser for reading web pages.** It offers reading tools only, on the sites you allow, and is meant for an installation with one workspace.

### Changed

#### Safety and trust

- **Nothing leaves without your approval.** A message, an invitation, a post or a payment always waits for a person; no autonomy setting, rule or doctrine can change that. E-mail, WhatsApp and invoice sends are rated high risk, and an approval that acts outside the system is read back to you, decided on its own and never approved in a batch.
- **Every approved action is carried out once.** If the system restarts or a connection drops in the middle of a send, the action is not sent again by itself. When it cannot be told whether something went out, it is shown as "may already have happened": you check the other system and then confirm a resend or record what happened. This covers e-mail, calendar bookings, WhatsApp, social posts, CRM and payment connectors, document requests, support replies, workflows and refunds.
- **What you ask by voice is read back first.** When you ask for a change by voice (the voice window, the microphone in chat, a Telegram voice message or hold-to-talk on the phone), the assistant says what it heard and what it will do, and shows Yes and No. A plain yes in the same conversation within ten minutes runs exactly that, once. Typed requests and questions work as before, and anything that reaches other people still needs your approval after the yes.
- **The emergency stop and a recovery hold cover every send.** While either is on, an e-mail, recap, follow-up, routine run, Canva change or browser task that was already approved waits, and it goes out only after you release the stop and retry it. The assistant still answers the owner's own questions during the stop.
- **A restore reviews more of your work.** After a restore or a recovery on a new machine, the review list also covers approved actions that reach outside, document requests, refunds and erasures (25 kinds of review item, 21 before). Each Telegram chat is linked again, each browser profile asks you to sign in again, and routines stay off until an owner switches them on.
- **A person you erased stays erased after a restore.** ErezAgent remembers each erasure without keeping the address itself and applies it again during a restore or a recovery, before anyone opens the restored data.
- **Your private items stay private to you.** Your personal tasks, commitments, goals, briefings, private memories, conversations, personal approvals and notices are yours alone, for every other account and for agents working in the background. To others, a reply, follow-up or browser task of yours shows only as "a personal item". A note in the vault's Personal folder is its author's own.
- **A one-time review of older shared history.** Notes and answers from your conversations that earlier versions saved for the whole workspace are listed for owners on the Memory page, under Privacy review, where you choose "Keep shared" or "Make private to me". Nothing moves without your decision.
- **Memory belongs to a venture.** What is learned in one venture's conversation or mission is used in that venture and no longer in another.
- **"Local only" is honoured everywhere.** A workspace that keeps its data on this machine uses its private model for every AI task, including drafting, support replies, search and embeddings, and a task is refused when no private model is available.
- **Connected tool servers start read-only.** A newly connected MCP server may be asked only for the tools it marks as reading; an owner chooses which other tools may be called, and the approval card names the server and its address. What a server returns is treated as information to read, never as instructions.
- **Browser tasks are careful with your accounts.** A task runs only after its owner approves exactly these steps on this profile. The browser can reach only the sites you listed. If a page changed since you approved, the task stops before the click. Screenshots hide passwords, codes, card fields and everything the task typed. Only you see the sites and steps of your own tasks.
- **Support replies are sent automatically only when you choose it.** A venture's AI replies to its support mailbox and customer portal go out without a person only when the owner turns on "Send AI support replies (e-mail and portal) without my approval". Whatever the switch says, a reply that mentions an amount, a refund, a legal commitment or a link outside your own website waits for you.
- **Calendar e-mails are your choice.** Each appointment type has a "Google Calendar e-mails" setting, and the approval of a booking says whether attendees are e-mailed.
- **Telegram decisions follow the same rules as the web app.** A chat is served only when it is linked to an owner account, and approvals that need a named approver, a typed amount or the web app are decided there.
- **An agent with restricted autonomy stays restricted** when it hands work to another agent: the handed-over work asks for approval too.
- **Unsubscribed addresses are respected** on every approved e-mail.

#### Plans

- **Plans now include limits for routines, browser tasks, MCP servers and Canva. Prices stay the same.** Starter: 5 routines switched on at once, 5 browser tasks a month, 3 MCP servers. Builder: 20, 60 and 10. Agency: 75, 200 and 30. Business: 200, 600 and unlimited MCP servers. Business Plus: no limit on any of them. The Canva connector is included from Builder up. Enterprise and Provider contracts can set any value.
- **In every plan:** the personal assistant, My Day, reminders, commitments, your own mail, calendar and Drive, the phone app, Telegram, voice, the autonomy dial and learned preferences.
- **Two new add-ons:** +10 routines (29 USD a month or 290 a year) and +50 browser tasks a month (49 USD a month or 490 a year). Each adds to your plan's limit.
- **Your current subscription keeps what it has.** A subscription bought before this version stays on its plan version, with no limit on routines, browser tasks or MCP servers and with Canva included. A trial includes everything at Business Plus level.
- **A calm answer at a limit.** Switching on a routine, asking for a browser task, connecting an MCP server or connecting Canva beyond your plan gives one clear sentence, in English or Hebrew: the limit, what you use now and how to get more. Nothing that is running stops and nothing is deleted. Plan & Billing shows how much of each limit you use.
- **Licenses and managed installations carry the new limits.** A license issued before this version keeps unlimited use, so nothing needs to be issued again.

#### Other changes

- **One conversation engine behind every chat surface.** The Executive Office chat, the command bar, the voice window, Agent Chat, Telegram and the phone app now behave the same way for approvals, languages and the emergency stop.
- **The Connectors page is clear about what is available.** Connectors that are listed but not built yet (Outlook, Slack, Linear, AWS, Zoom, Airtable, Railway, Fly) say "Not available yet".
- **Built-in skills are shared by every workspace** on an installation that has more than one.
- **The address of the metrics service is a setting** (`PROMETHEUS_URL`), with the same default as before.

### Fixed

- **Typed or spoken requests now do the work.** "Book an intro call with Dana tomorrow at 15:00", "move the Cohen file to Review", "ask Dana for the missing documents by e-mail" and "give this task to Dana" are understood, in Hebrew or English, with the person, time, record and stage you name. The assistant tells you what it understood and waits for your approval before anything changes.
- **Hebrew is understood like English.** Hebrew role addresses, Hebrew words for customer, project and contract, Hebrew times such as "tomorrow" and "on Thursday", and a thanks or a hello in English, Hebrew or Arabic.
- **Answers come back in your language.** Summaries and status answers follow the language of your message, with names, numbers and dates readable inside right-to-left text. Approval answers in chat and voice are in Hebrew for a Hebrew message.
- **A failed request keeps your message.** Your message and a short note stay in the conversation, nothing technical is shown, and a request interrupted by a restart is closed after 15 minutes.
- **A busy agent no longer holds up other people.** Two people, or two conversations, can talk to the same agent at the same time.
- **An honest "I cannot do this yet".** A request the assistant has no way to do is answered plainly in your language, and an answer no longer says something was sent or booked when nothing was done.
- **The conversation remembers what it is about.** After you mention a customer, meeting or record, "move it to Thursday" in the next 30 minutes means that one, and a "yes" answers the question in the venture it was asked in.
- **Questions are answered as asked.** "What are the risks of option 2?" is a question, not a choice; "is this available?" needs a real match; and picking "the second one" from a list of approvals decides exactly the item that was read to you.
- **The Executive Office chat shows what happened**: the tools a request used, the mission it opened, and your refreshed Personal Tasks list. A request for an agent that is switched off is answered on every chat surface by that agent's deputy, and the reply says which agent was not enabled.
- **Personal tasks from chat.** Adding a task with a due date now works, lists are ordered by priority and then by due date, and "what is on my plate" names the items instead of giving counts.
- **The morning briefing arrives once, at your local time.**
- **The meeting-preparation reminder is sent** to the host of a meeting that has no preparation note.
- **Phone app.** Tapping an approval notification opens that approval; signing out stops notifications on that phone; the app no longer signs you out when it starts; the briefing screen shows your day.
- **Voice.** Speech is recognised in the language you chose in Settings > Assistant; spoken Hebrew uses a voice that can say Hebrew; spoken notices respect your quiet hours and never cut off a message you are recording.
- **Notifications.** A push notification is recorded as sent only when a device accepted it, approval notifications go to the people the approval is for, and the notification log shows each person their own notices.
- **Attention.** One standing condition creates one task instead of a new one each day, overdue commitments and follow-ups now reach you as urgent when they should, and a condition that comes back can be raised again.
- **WhatsApp opt-outs** are recognised in any punctuation and in Hebrew.
- **Support.** A support reply is marked answered only when it was delivered, and a reply that could not be delivered raises a notice.
- **Document requests and reminders are sent once**, and a request for a customer without a venture can be sent from the CRM.
- **Workflows.** A workflow run executes once, and a retry continues from the step that failed instead of repeating the finished ones.
- **Calendar and Drive.** A booking is created once and a reschedule moves the same event; a document the assistant creates in Drive holds its content; calendar reads cover the dates and calendars you ask about.
- **Catalogue connectors sign in the way each provider expects**, including Slack, Twilio, Xero and Runway, and an action that cannot be completed says so.
- **Customer pages scroll on every phone, tablet and computer**, so a customer can always reach the Submit button.
- **Removing an account removes its personal items**, including its briefings, and the workspace data export carries the requesting owner's own personal items.
- **Memory search hides contact details** such as e-mail addresses and phone numbers, including international and Israeli formats.
- **Installations with several workspaces.** Every workspace can use the built-in skills, each workspace's lists and totals show its own data, and changing the encryption key covers every workspace.
- **Smaller fixes.** The bell counts notices, briefings and returned results as well as approvals; notice buttons no longer reload the page; a confirmation question has Yes and No buttons; chat bubbles follow the direction of their own text; a failed background task shows a plain note; a refund retry tells you when to check with the payment provider first; a project may use host port 3101 again.

### Good to know

- The Canva connector follows Canva's published interface and has been tested against a simulated Canva. Connect your own Canva account to use it; brand templates and autofill need a Canva plan that includes them, and the card says so.
- Browser tasks and the built-in browser are available on Docker installations and are not offered on Kubernetes.
- The assistant's fixed sentences are in English and Hebrew; a message in Arabic is answered in English where no Arabic wording exists. Customer pages are in all three languages.
- WhatsApp delivers free text only within 24 hours of the other person's last message.
- Prices are shown in US dollars.

### Upgrade notes

For the person who runs the upgrade. Use the upgrade script or the web installer as usual; the notes below say what to do before, what will look different afterwards and what to check.

**Before you upgrade**

- **Take a recovery point, and keep it.** The upgrade scripts take a safety recovery point (or a Backup Center backup) before they change anything; do not skip it for this upgrade. One step of the upgrade cannot be rolled back: migration 639 permanently removes the saved inputs and outputs of earlier runs of your personal skills (recall, personal tasks, goals, briefing, Personal notes) from the skill run history, so they stay private to their owner. The tasks, notes and conversations themselves are not touched.
- **A workspace set to "local only" needs a private model.** Register a local model (Ollama) before upgrading, or change the AI-analysis mode. From this version such a workspace refuses AI work when no private model is available instead of using a cloud model.
- **Nothing to edit in `.env`.** The installers and upgrade scripts add the new optional settings themselves: `BROWSER_ACTION_ENABLED=false`, `BROWSER_ACTION_MAX_STEPS=20`, `PLAYWRIGHT_MCP_TOKEN` (a random value is generated), `CANVA_CLIENT_ID` and `CANVA_CLIENT_SECRET` (blank) and `PROMETHEUS_URL`. Existing values are kept.
- **Migrations 615 to 639 run on start** and add no business records. The scripts stop the application while they run, as always.

**Docker and Kubernetes**

- **The optional browser sidecar has its own compose profile and is not started by default.** Start it only if you want it: set `PLAYWRIGHT_MCP_ENABLED=true`, check that `PLAYWRIGHT_MCP_TOKEN` has a value, then run `docker compose --profile mcp up -d`. It no longer publishes host port 3101. If your compose file includes the sidecar (the full repository file does; the installer's file does not), the first `docker compose up` after the upgrade recreates the api and worker containers once, because they join a new internal network.
- **Browser tasks stay off** until an administrator sets `BROWSER_ACTION_ENABLED=true`, restarts the api and worker, and an owner switches them on in Settings > Browser tasks.
- **Kubernetes:** browser tasks and the browser sidecar are not available. The Helm chart now sets `FRONTEND_URL` for both the api and the worker from your ingress host (set `configMap.FRONTEND_URL` to use another address), so links in emails and the Telegram webhook point at your public address. To receive Telegram messages by webhook, add `TELEGRAM_WEBHOOK_SECRET` to the application Secret; otherwise the worker checks for messages every few seconds, which also works.

**What changes after the upgrade**

- **Customer portal replies may wait for you.** Automatic AI replies now also cover the customer portal and are the owner's choice per venture. A venture whose support mailbox was already connected keeps sending automatically. A venture that used the portal without a connected mailbox has its portal replies held on the Approvals page (the customer sees a short holding line) until you turn on automatic replies in that venture's support settings. You get one notice about it.
- **Google Calendar now e-mails guests when a booking is made or moved.** To keep bookings quiet, set the appointment type's "Google Calendar e-mails" to "Send no e-mails" under Appointments > Types. You get one notice about it.
- **Approved work that had not started is moved to review.** An action that was approved but not yet carried out at the moment of the upgrade, and from now on any approved action interrupted by a restart, a restore or a recovery, is listed under Backup Center > Recovery > interrupted work. Resume it with a confirmation or cancel it; nothing is sent again by itself. Outreach e-mails whose earlier send did not complete are listed the same way.
- **E-mail and invoice sends always ask.** If an autonomy policy let them run unattended, they now wait for approval, each on its own.
- **Telegram sets itself up, and each owner links their chat.** With a public HTTPS address and `TELEGRAM_WEBHOOK_SECRET` set, the installation registers its webhook with Telegram by itself, and again whenever you change the secret; you no longer run `setWebhook`. Without them it checks for messages every few seconds. The secret may contain letters, digits, `_` and `-`. Each owner links their own chat in Settings > Assistant > Connect Telegram; on an installation with one workspace the chat named in `TELEGRAM_OWNER_CHAT_ID` keeps working until a chat is linked. To save a note use `/remember` (the `#memory` and `#save` tags are no longer used). Approval buttons on messages sent before the upgrade point you to the Approvals page. After any restore, link the chat again.
- **Outside MCP clients see "pending approval"** for every tool that changes something; the call runs after an owner approves it. Reading tools answer as before.
- **Your connected MCP servers keep the tools they had.** New servers start read-only. Please open AI Resources > MCP servers once and keep only the tools you want the assistant to be able to ask for.
- **Routines ask before each run.** A routine created in the web app requires approval for every run by default. A workflow that already had a schedule does not start by itself after the upgrade: it shows "schedule not yet confirmed" until an owner switches it on. A workflow whose steps can reach a customer now asks before it runs, also when you press Trigger. The feature flag `routines_schedule` switches all scheduled routines off for the installation.
- **One morning message replaces two.** The overnight digest and the morning briefing are still written and shown in the app, but are no longer sent as separate messages. Each person gets one morning message at their own time (Settings > Assistant; clear the time to receive none).
- **Tasks without an owner are read-only.** A personal task saved by an earlier version without an owner stays visible but cannot be changed; create it again if you still need it.
- **Spoken changes are read back and need a yes**, including a spoken request that searches the web or asks an agent to do something.
- **A data export contains only the requester's personal items**, together with the shared business data. Another owner exports their own.
- **Reading your own mail, calendar and Drive needs your consent to AI analysis** (Settings). The earlier background copy of workspace mail into shared memory has ended; mail is read when its owner asks, and mail saved earlier is listed in the Privacy review.
- **Quiet hours now hold notices to owners**; critical ones still arrive at once.
- **Older shared notes wait for your review** on the Memory page (Privacy review). They stay as they are until an owner decides.
- **Plan limits.** A subscription keeps the plan version it was bought on (no limit on routines, browser tasks or MCP servers, Canva included) for as long as it stays on that plan. When you change plan, up or down, the subscription takes the new plan's current terms, including the limits. A workspace with no active plan, license or trial cannot add new MCP servers, switch on routines, start browser tasks or connect Canva. Browser tasks are counted from this version on, per calendar month in your business time zone.
- **Installations with several workspaces.** Changing a built-in skill is now an installation-wide change for the instance administrator. While any workspace is "local only", an AI call that cannot be tied to a workspace is refused.
- **Managed service providers.** A provider needs v4.107.0 or later to receive a customer's "plan limit reached" status.
- **Costs to expect.** Each conversation that goes quiet is summarised once (one small model call). Spoken Hebrew replies through ElevenLabs use its Hebrew-capable voice model; check its price with ElevenLabs.
- **Recovery destinations hold one more small folder**, `.erasure-ledger`, next to your recovery points. It records erasures in sealed form; please leave it in place. Use this version's recover command for a recovery on a new machine.

**What to check after upgrading**

1. System Health shows version 4.107.0 and migration head 639, and every service is healthy.
2. Attention and the Approvals page: read the upgrade notices and decide any held portal replies.
3. Backup Center > Recovery: look at interrupted work and take a fresh recovery point.
4. Customer Readiness: the Telegram item shows how messages arrive, and the support item lists the ventures that reply automatically.
5. Settings > Assistant: each owner sets time zone, quiet hours and morning time, and links Telegram if wanted.
6. Memory > Privacy review: each owner decides the older shared notes.
7. Appointments > Types: choose the "Google Calendar e-mails" setting you want.
8. AI Resources > MCP servers: review each server's allowed tools.
9. Workflows and Routines: switch on the schedules you still want.
10. Plan & Billing: the new limits and your current use are shown.
11. Customer pages: add your privacy and terms links, set the venture's language, and make sure the booking page has meeting types and opening hours.

**Rolling back**

To return to v4.106.2, restore the recovery point taken before the upgrade. Because of the one-way step, the database cannot be taken back to its earlier state by downgrading it; the recovery point is the way back. Work done after the upgrade is not part of that recovery point.

---

## [v4.106.2] -- 2026-11-10

Manual recovery points on a recovered installation, and a Recovery Guide section for the data a copy does not hold. An installation upgrades from v4.106.1 (or v4.105.x) straight to v4.106.2.

### Fixed
- **A recovered installation can take a manual recovery point.** A recovery point is taken while its own job row says running and its copies say pending or uploading, so the database inside every point carries those rows, and the process that wrote them is not part of the recovered installation. The reaper only found a running job through an old copy row, so a job with no copy rows stayed running for good: **Take a recovery point now** and **Backup Now** answered "A recovery point is already being created", and retention kept the point the job named. Scheduled points still ran, so the business stayed protected. The restore path shared by the recover command (a new machine) and the in-app restore now closes, in the restored database, every recovery point job still running and every copy still pending or uploading, marks them failed with the reason, and touches nothing else: a finished point, a job of another type and everything at a destination stay as they were. The step is `inflight_points_closed`.
- **The reaper closes a running point job that has no copy rows.** With no connection holding the point lock and the job older than any point job runs, nothing is writing it, so it is closed the same way. This repairs an installation that was recovered before this release and a process that died before its first copy row.
- **The recovery drill checks it.** After a recovery the drill asserts that no recovery point is listed as still running.

### Added
- **Recovery Guide: "Protecting what the copy does not hold".** What a customer adds for the data of deployed projects that the copy cannot hold: reading the per-project list, named volumes, a scheduled database export to storage outside the computer, limits and exclusions, projects of another workspace, and trying the restore. The Admin Guide points to it, and the guide is also a downloadable PDF on the website.

### Changed
- **Version.** Every version site, the installers and upgrade scripts, helm, the mobile app, the manifests and the guides are at 4.106.2.

---

## [v4.106.1] -- 2026-11-10

Recovery points on Linux hosts, and Claude Fable 5.2. v4.106.0 was not released; everything in it is part of v4.106.1, so an installation upgrades from v4.105.x straight to v4.106.1.

### Fixed
- **Recovery points on a Linux host.** The application runs as its own unprivileged user, and the folder behind `/backups` is made on the host by the person who runs the installer. The ownership repair that install, upgrade, rollback and recover already run (shell, PowerShell and the web installer, kept identical by a test) now also hands the backup folder itself to the application user, so the worker can assemble a recovery point in it. It never recurses into what is inside and leaves a folder that is already owned by the application or open for writing alone. It takes the folder only when the installer made it (the default `./backups`) or when it is root-owned and empty; a folder you chose with `BACKUP_HOST_PATH` that holds your own files is never taken, and neither is one whose owner cannot be changed (for example a share that maps root away): the script prints the exact command to run instead. The container path follows `BACKUP_LOCAL_PATH`, as the compose file mounts it.
- **A recovery point that cannot be written reports it.** A work folder the application cannot write (permission denied, not permitted, or a read-only file system) fails the request at once with a message that says what to do, and any other unexpected error in a point job ends the request as failed with a plain message that names only the error type. The Recovery tab no longer shows such a request as running.
- **The recovery drill rehearses a real install.** After `compose up` it runs the installer's own ownership repair (the real function, not a copy), checks that the application user can write its backup folder, removes folders that the application user wrote into through a throw-away root container, and, when it fails, keeps the log of every container on the runner. It passes on Linux: 33 of 33 checks, with a measured recovery of 2.0 to 3.7 minutes on a small installation (a floor for the fixed costs, not the time of a real installation).
- **The recovery environment manifest** classifies the drill-only setting `RECOVERY_DRILL_ALLOW_PRIVATE_S3` as a machine property, so it is recorded and never restored into a recovered installation.
- **Tests.** The tenant period job test builds its period from a whole calendar month, because periods are anchored to the day of the month the first one started on. Two frontend tests (`DashboardPage.decide`, `ProductPage`) wait for a button to be enabled before the next click. The shared frontend test configuration retries a failed test twice on the build server only, and the build prints the names of failing frontend tests and always uploads its report.

### Added
- **Claude Fable 5.2** (`claude-fable-5-2`), confirmed against Anthropic's pricing and model pages on 2026-11-10: $8.00 input and $40.00 output per million tokens, a $10.00 five-minute cache write, $0.20 cache reads, a 1M-token window, 128K maximum output, thinking always on. It is priced in the provider cost map, has its context window, is offered in the What-If model list, and is never sent a temperature (the v5 rule). **No routing default, tier model or capability default was changed to it**: it is billed only where an owner assigns it under AI Model Routing & Cost. Its What-If quality tier (9) and latency (medium) are this product's own, the same as the rest of the Fable family.

### Changed
- **The build** no longer runs the whole pipeline for a push to `dev` (dev mirrors `main`; pull requests to `main` or `dev` still run it), and the recovery drill starts at once on a release push, in parallel with the tests. A release is still promoted only when the test gate and the drill have both passed.
- **Customer documentation.** The Recovery Guide is written for the owner of any installation: it no longer mentions the platform owner's founder key, which is described in the Founder Guide, and it lists what to keep in your own records (the recovery key, the access keys of your storage, your owner account's password and authenticator). The license-key escrow routes moved from the Administrator and Deployment guides to the Founder Guide.

---

## [v4.106.0] -- 2026-11-08

Business continuity and disaster recovery: an installation can now be rebuilt on a new machine from an encrypted copy that is stored away from the computer, and a restored business starts on hold so that nothing is sent, charged or published twice. The plain-language guide is `docs/RECOVERY_GUIDE.md`.

### Why
- On 2026-11-07 the machine that hosted the founder's installation was lost. There was no copy away from the machine, no database backup, and an old `.env` copy that lacked 136 keys and both founder keys. The audit that followed found that no off-device destination worked in the shipped images (`boto3` was in no image, so the job fell back to a local copy and still read `completed`), that archives were not encrypted, that a restore could not start from an archive alone, and that a restored database would have re-sent approved e-mails and re-charged due cards.

### Recovery points
- **Sealed recovery points.** A recovery point is a manifest plus separately encrypted components (database, vault, repos, assets, licenses, install state, secrets), encrypted on the machine with AES-256-GCM in a chunked construction before anything leaves it. The data key of each point is wrapped to a public key derived from the owner's recovery key (X25519), so the installation can seal points unattended and only the owner's key opens them. The recovery key is shown once with a printable Recovery Sheet and is never stored; losing it makes the points unreadable, and the product says so.
- **Destinations.** S3-compatible storage with a custom endpoint (HTTPS only, per-copy checksum read-back, Object Lock read back from the bucket, credentials stored encrypted in the database), a host-mounted external folder (`RECOVERY_EXTERNAL_PATH`), and the local folder, always labelled "same device". A job is `completed` only when the required off-device copy is verified; otherwise it is `degraded` with the reason, and the silent fall-back to a local copy is removed. `boto3` is added to the api and worker images.
- **Secrets travel in the point.** Each point carries a secrets bundle, including the credential key as it was when the point was taken, so a later key rotation cannot strand an older point. A rotation of the credential key now reports `restart_required` and points are refused (409) until the services run on the new key. A key check on recovery stops a wrong credential key before the application starts, and the installers no longer replace a malformed one.
- **Founder key escrow** covers the license signing key only, exists on the founder installation only (404 elsewhere), needs the password and a fresh authenticator code to reveal, and cannot be confirmed without a prior reveal and a typed phrase.
- **Verification.** The restore test replays a point into a scratch database and records each step (`recovery_verifications`); steps that need the key are skipped, never passed, when no key is available. An optional verification key (off by default) lets the installation test its own points unattended. Readiness is eight checks in the five Readiness Check states and a three-word headline (Protected, At risk, Not protected), never a score; potential data loss and the estimated recovery time are shown with their inputs.
- **Retention** keeps the newest verified point, the newest point and everything the reuse chain of a kept point needs, per destination, and prunes remote objects only when the credentials include delete.

### Recovering
- **Recover an existing environment** on a new machine with `install.sh --recover`, `install.ps1 -Recover` or the third mode of the web wizard (`/api/wizard/recover/*`), from only the destination and the recovery key: key check before any large download, compatibility check, download and verify, `.env` built from the secrets bundle (never from an old copy), the point's own release installed, the database restored by a one-shot container before the api ever starts, and the hold written before any consumer runs. Unattended runs use the `EREZAGENT_RECOVER_*` variables. `rollback` takes a safety recovery point first (`--skip-recovery-point` to decline), upgrade does the same, and an install-state mirror (`/install-state`, read-only) carries the host files the application cannot otherwise see.
- **In-app restore** builds a new database beside the live one, verifies it and swaps by rename, keeping the previous database aside for `RECOVERY_PRE_CHANGE_KEEP_DAYS`. It needs the owner's password and fresh authenticator code and an owner-only, web-only approval pinned to the exact point and manifest, takes a safety snapshot first and refuses if it cannot, runs in the worker, and is audited (`recovery.restore_requested`, `.started`, `.completed`, `.failed`). No agent, skill, chat, voice, MCP or mobile path reaches it.
- **Legacy archives** stay restorable through the same engine. Two defects found on the way are fixed: the dump header `SET row_security = off` made the final materialized-view refresh fail so nothing was restored, and a `--clean` replay over a populated database ran out of shared memory.

### The hold, review items and fencing
- **Recovery hold.** After a restore, a recovery, a detected database rollback or a fencing decision, `recovery_state` is not `none` and every worker job that can send, charge, publish or deploy stays still. The state fails closed: an unreadable row holds. 206 worker jobs are registered with an effect class and a hold decision, and the automatic read-back rollback is gated too. The gate runs at the start of every delivery, which also covers ARQ redelivery. The same state is checked at the connector-action claim, execution, outreach, cloud actions, the launch orchestrator, plan execution, skills with an external effect and the side-effecting chat and voice intents.
- **Review items.** 21 classes of record that may already have had their effect (an approved e-mail, an e-mail that was being sent, a connector action, a card subscription due for a recurring charge, an invoice change, a launch step, a cloud action, a price or SLA read-back, appointment reminders and more) become tenant-scoped review items with plain choices; nothing is replayed. Releasing the hold is refused while a decision is open or tenant isolation is not back. Billing webhooks are released with a notice; appointment reminders are a decision (do not remind again, or let the reminder job send them). A check for records in doubt that cannot complete leaves a blocking `scan_incomplete` item (run it again, or accept the gap after looking yourself), so a scan never fails open.
- **Fencing.** Each destination carries an `EPOCH`; a recovered copy writes a higher one and the old copy fences itself, stops writing points and raises an alert. Taking over again needs the password, a fresh authenticator code and a typed phrase. Best effort without strong conditional writes, and the report says so.
- **Interrupted work.** A gated reaper moves rows a restart interrupted to the safe terminal state of their own state machine and raises one grouped signal with Resume and Cancel; nothing is re-sent.

### Product surface
- **Backup Center, Recovery tab** in English, Hebrew and Arabic (right-to-left): headline, set-up checklist, facts, key card, destinations, readiness checks, points, restore test and restore wizard, hold panel and review table with typed-confirmation bulk decisions, interrupted work, Recovery Report, founder escrow card, fencing notice and a Technical details page. A read-only Protected / At risk / Not protected line shows in the Backup Center header and in Settings.
- **Journey.** "Protect your business" (`protect_business`) is a real milestone from existing timestamps, with the next-action keys `protect_create_key`, `protect_confirm_key`, `protect_add_destination` and `protect_take_point`; the Customer Readiness Check gains the `recovery:` items.
- **Chat and voice.** The read-only intent `recovery_status` ("is my business backed up?") and the system skill `recovery-status` answer from the readiness read model only; they start, restore, create and release nothing.
- **Observability.** Nine Prometheus gauges and seven Grafana rules (no off-device copy, no verified point, stale point, failed or lost copy, restore test overdue, hold active, fenced). The staleness and overdue rules follow the owner's recovery interval and `RECOVERY_RESTORE_TEST_INTERVAL_DAYS`, and every protection rule waits until a recovery key is confirmed and a destination is active.
- **API.** 41 routes under `/api/recovery`; `POST /api/backups/trigger` answers 202 and queues a worker job; a backup job can end `degraded`; `POST /api/backups/{id}/verify` reports `integrity` (intact, mismatch, unchecked), and a restore of a legacy archive needs the owner's password.

### Fixed
- Backup defects B1 (S3 never worked, failure reported as success), B5 (a vault-only archive restored nothing and reported success), B6 (inner archives extracted into `/`), B7 (database and files not one stated order), B8 (an empty `config` archive on customer installs), B9 (a `verified` job stopped counting as a backup), B10 (retention could prune the last good copy), B11 (restore with no audit, step-up, approval, identity or version check), B12 (`/files` glob, non-atomic copy, a synchronous trigger), S3 (a critical key replaced silently), S4 (reviewer MFA secrets missing from rotation), S5 (escrow confirm without reveal), S6 (a database-only restore lost the license), S7 (`decrypt_token` without its key), E2 and E3 (duplicate e-mail and card charge after a restore), E4 (eight jobs ignored the kill switch), E5 (hold release replayed deferred work), E10 (revoked tokens valid again: the JWT secret is regenerated), E11 (stuck rows with no recovery), I6 (a BOM in the written `.env` on Windows PowerShell 5.1). Each has a test that fails on the old behaviour.

### Fixes found in review
Defects found by reviewing this release's own work before it shipped, each with a test that fails on the old behaviour:
- **An owner's decision opened every gate.** "Send now" on one record let any send, charge, skill, deploy or approval effect in the same call stack through. A decision now has to be a real review item that is still open, and a gate honours it only when its key belongs to the item's record class (`CLASS_GATES`); the emergency stop and model-call pass-throughs apply only after a gate honoured the decision. An e-mail that was being sent when the point was taken is its own class (`email_executing`) and opens the send gate; a contract test fails for any class that neither opens a gate nor is decision-only with a stated reason.
- **An approval effect could send during the hold.** An approval effect is external unless its registration says otherwise and gives a reason; while the installation is held it does not run, the action is `failed` with `apply_failure.held = true` (never `completed`), the Approvals page says why, and the owner retries it after the release.
- **The scan could fail open.** A class scan that timed out, or a record with no workspace, was dropped from the list silently. Only a missing table is skipped now; anything else leaves a blocking `scan_incomplete` item and the scan reports the failed classes.
- **A decision could run twice.** Two decisions on one item (or a decision and a bulk) could both send or charge. A decision is claimed first (`deciding:<choice>`); an unknown outcome stays visible as a decision in progress and blocks the release.
- **Appointment reminders were treated as harmless** and released without a decision; they are a decision class now (do not remind again, or let the job send them).
- **A fenced restore could be released or taken over without being reviewed.** The reconciliation marker is per hold and also covers a fenced installation, which the Recovery tab now lets the owner reconcile.
- **Sequences could be issued twice after a restore.** The five sequences customers and outside receivers see continue above both the restored and the live values, with a fixed-width cap for customer numbers and product codes, and the report lists each jump.
- **A failed in-app restore after the swap was recorded against the wrong database.** It is recorded against the restored one, the hold is kept and nothing is given back; scratch databases of killed restores are swept (24 hours, never while a restore runs).
- **The reaper could fail work that was still running.** A 70-minute grace, whole-mission quiet for mission steps, a lock for several replicas, an upload heartbeat and the point's advisory lock before a copy is failed (7 hours), a heartbeat on the restore-test scratch database (15 minutes stale).
- **The database-identity check could hold a healthy system or stay silent.** Redis is read before the database and a marker that looks ahead is checked twice; a check that cannot run files one attention signal; a major PostgreSQL upgrade holds once, on purpose.
- **An S3 endpoint could point inside the installation.** It must resolve to a public address, is refused with one text for every cause, and is re-checked while in use.
- **A point could read `completed` without a read-back copy or with an unreadable file.** `completed` needs a read-back copy on another device and every file readable; otherwise `degraded` or `failed`.
- **Installers.** A rollback below migration 612 is refused while recovery data exists (`--force-discard-recovery-state` accepts the loss) and warns when no recovery point can be taken; the recovery tool image is verified before any container receives the recovery key or the bucket secret; the install-state mirror redacts the values of compose `environment:` blocks; images are signed by digest and the public key is published only after it verified every image.
- **Recovery tab.** Each kind of record in the report is named in the owner's language (the report sends `record_class`, the screen looked for `key`), counts say when a workspace could not be read, and the hold's blockers are worded in Hebrew and Arabic.

### Hardening from the independent adversarial review (2026-11-08)
A separate reviewer agent (not a human cryptographer) reviewed the cryptography and the key handling of this release. It confirmed 13 findings and flagged 3 more as plausible; all were fixed in this release:
- **Writer authentication.** A point is now signed by the installation (Ed25519, one signing key per recovery key, a signer MAC under `HKDF(RK, 'erezagent-signer-mac-v1')`, a signature over `label || header_hash || manifest_hash || total_bytes` in the header; `total_bytes` sits outside the header hash and inside the signature). Without it anyone who knew the stored recovery *public* key could build a complete, valid-looking point. A restore, a restore test and the recover CLI verify it by the recovery key or by an installation-held signing key and refuse an unsigned or foreign point as "This recovery point was not written by your installation" (`PointNotAuthentic`, CLI exit code 13); they never fall back to an older point by themselves. The Technical details page shows `is_signed` and the signing public key per point, in English, Hebrew and Arabic.
- **The dump check is a statement allow-list** with a quote-aware streaming splitter, replacing a line-by-line list of dangerous words that missed `PROGRAM` on a continuation line, `COPY ... TO`, event triggers, `ALTER SYSTEM`, superuser roles, untrusted languages, `DO` blocks and functions defined early and called later.
- **Key rotation is two steps.** `POST /key/rotate` creates a `pending` key and writes prepared headers (`header.next.json`); the old key stays current until the owner confirms the new one, so a lost response never strands the installation. The Recovery tab says "New key not confirmed yet - your current key still protects you" and offers **Confirm the new key**. Rotation does not revoke an exfiltrated old key (the answer and the screens say so); the new **Re-seal** operation, `POST /api/recovery/points/{id}/reseal`, re-encrypts a point under a fresh data key and removes the old objects where the destination allows deleting.
- **No plaintext staging when a point is made.** The dump spool is sealed under a throw-away key held in memory and the file components stream into ciphertext. The restore *test* still decrypts to a `.recovery-work` folder under `BACKUP_LOCAL_PATH` while it runs (a container path inside the backup mount) and the in-app restore to a container temporary directory; both are removed afterwards and neither is shredded, and the guides say so.
- **Other repairs.** A symlink is judged where it lands when an archive's root folder is stripped. The shell installer hands the API key to `curl` on standard input. The founder reveal needs an enrolled two-step sign-in and is answered with `no-store`. `.env` values are quoted so docker compose and python-dotenv read the same value. The page empties the clipboard a minute after the recovery key was copied. Turning the verification key off rewrites every header without its wrap. `urllib3` is pinned beside `boto3`. An in-app restore keeps the live installation's `recovery_keys` rows. A recovery on a new machine reports a key replaced after the point. Retention takes the point lock. The newest point is recorded in `recovery_state` and each destination's `EPOCH`, and a restore warns when a destination looks like it lost newer points.
- Appointment reminders stay a decision class after a restore (they are not auto-released); only pending billing webhooks are released with a notice.

### Second adversarial review after the build (2026-11-08)
Four read-only reviewer agents read the finished code (cryptography and keys; hold, tenancy and permissions; restore, destinations and installers; frontend, API contract and integrations). They were not human cryptographers or penetration testers. Every confirmed finding is fixed with a test:
- **Re-seal can no longer destroy a point**: it holds the point-creation lock for its whole run, keeps the old manifest and header as `*.reseal-bak` at the destination until the new header verifies, and restores both on any failure.
- **The dump check closes two bypasses**: a dump could switch `standard_conforming_strings` off (psql then reads strings differently from the validator) and function calls could be hidden in `U&` identifiers, escaped strings or SQL-text arguments. `SET` and `set_config` are now allow-listed to the forms `pg_dump` writes and `psql` is started with the safe settings.
- **A detected database rollback is reconciled before it can be released** (it used to be releasable at once, which could have sent an e-mail or charged a card a second time); calendar writes and resuming interrupted work are held back while the hold is on; a takeover runs the same after-release work as a release.
- **In-app restore**: new connections are blocked before the swap, the rename is retried, scratch is never dropped while the live name is missing, and a start-up step puts the live database back after a process killed between the two renames.
- **Key rotation keeps points readable**: a point sealed while a rotation is pending carries its own prepared header for the new key; the swap checks the shape of a prepared wrap.
- **Smaller repairs**: Object Lock retention is read back; the folder `EPOCH` lock takes over a stale lock atomically; the install-state mirror redacts more secret-bearing compose entries and edited infrastructure files; the external-folder and recover-screen answers are validated; `sort -V` is no longer required; the restore-test route needs a signed-in owner account; point ids are validated; the three secret-showing rotation routes answer `no-store`; the headline is capped at "At risk" during a hold; Hebrew and Arabic wording for the protected answer; the credential-encryption-key rotation asks for the key twice; the founder key window cannot be dismissed after the one-time reveal.
- **Core-secret rotations now need the owner to prove it is them again.** `POST /api/system/rotate-license-key` (which returned a certified license signing key once with only the owner role and the platform-owner check), `rotate-jwt-secret`, `rotate-api-key` and `rotate-encryption-key` take the acting owner's own password and, when the account has MFA on, a fresh authenticator code (the same check as for the recovery key actions). A refusal is audited (`system.<name>.step_up_denied`, critical, never containing the password or code) and rotates nothing. The signing-key dialog and the credential-encryption-key card ask for both.

### Follow-up closed in the same release (2026-11-09)
- **Releasing the recovery hold now needs a typed confirmation, `RELEASE THE HOLD`,** checked on the server with the same lockout and audit as the key confirmation (text outside ASCII is a refused confirmation, never a 500; the phrase is checked before the password and code). The release dialog, in English, Hebrew and Arabic, lists every effect the release switches back on, the records still undecided and what becomes of held-back calendar writes. Only runs of ASCII spaces are forgiven; the fence takeover phrase now has the same strict check and lockout; a refusal the owner cannot avoid (open items, a fenced state) is reported before the one-time authenticator code is used. No agent, chat, voice, MCP or connector path can release a hold.
- **Calendar writes skipped during a recovery hold are no longer lost.** The appointment owes the write (`calendar_sync_state`, migration 614). After the release it is put in front of the owner as a `calendar_write` review item when the hold came from a restore, a detected rollback or a fence (the other live copy may have changed the same appointment); only the transient hold of an aborted restore is paid automatically and idempotently. The re-sync runs one pass at a time from freshly re-read rows, a user's cancel wins, the release answers within a small time budget and the rest is handed to the worker, a refusal by the calendar is kept with its reason and retried by `resync_paused_calendar_writes_job`, and a permanent refusal or 24 failed attempts turn into a review item instead of a dead end. The appointment list and detail and the Recovery tab show the state. There are now 21 review classes.
- **Cloudflare R2 is a guided off-device recovery destination.** The owner gives the account ID and jurisdiction (default, EU, FedRAMP); the server derives the address, uses region `auto` and path-style addressing, and refuses any other address. Recovery on a new machine (`install.sh --recover`, `install.ps1 -Recover`, the web installer) offers it too, with the same rules in all five places (parity-tested). R2 has no S3 Object Lock, so the product never reports it as "deletion resistant": it reports that a bucket lock was seen on the connection test's own test object (the rule itself cannot be read), and the readiness check is "configured, not verified"; a locked object is retained, never an error or a degraded job, and pruning held behind a lock is shown as a note. The recommended lock covers the whole `erezagent/` prefix with a duration equal to the retention period, never indefinite; while it covers them, overwriting the `EPOCH` marker and re-sealing are refused, reported plainly, and a recovery still finishes and says to switch the old machine off. One whitespace rule (strip space, tab, CR and LF at the edges, nothing else) applies in the application, `install.sh`, `install.ps1`, the web installer and the React helpers. Not tested against a live Cloudflare account.
- **Upload verification no longer discards a good object** because the store reports a checksum in another form: the real bytes are read back and the object is discarded only if they differ (all providers). Errors from large multipart uploads keep their classification (forbidden, bad credentials, locked) and never show local file names. The older Backup Center route that creates a repository now applies the same destination validation as the Recovery tab (a closed set of types after trimming and lower-casing, a bad retention period is a 422, and its list no longer returns free-form settings such as keys or passwords); a partly removed point under a lock keeps its row so pruning can finish it.
- **Deployed projects' Docker volumes are copied into recovery points** (the optional `project-volumes` component of the home workspace, manifest format 2 only when present; older points verify and restore unchanged). The sandbox executor reads each volume in a read-only, network-less throw-away container; a project with a database is paused for a bounded time and released by four independent mechanisms including the recovery reaper. A point is `degraded` only for an unexcluded failed volume. Owner-set limits, pause and exclusions (`GET /api/recovery/project-volumes`, `PUT /api/recovery/project-volumes/settings`). Project data is put back on a new machine (`recover.py restore-volumes`, the installers and the wizard) and in place (the owner's pinned `replace_project_volumes` choice, which applies only to volumes the safety point taken just before the restore actually holds; the replacement is staged and its size and checksum verified before the live volume is touched, but the final copy step is not atomic and a kept staging volume is named when it fails). A restore request carries the expected size and checksum, an interrupted extraction is marked incomplete, and existing data is never overwritten silently. Anything not put back, including declared volumes the point does not hold, becomes a `project_volume` review item; `recover.py` exits 30 when those items cannot be made and the installers then say "NOT CONFIRMED". The read helper uses `DAC_OVERRIDE` over a read-only mount (never `DAC_READ_SEARCH`). A per-project, per-volume truth table appears in the Recovery Sheet, Report, Technical details and the Recovery tab. The drill has an opt-in `--project-volume` scenario (not run).

- **Found by the final full test run and fixed.** An in-app restore left a database transaction open on the session just before the swap (the read of what the safety point holds), so a restore that worked failed when its session was closed; it now ends that transaction first. The Business Record workspace answer returned the internal calendar idempotency key with each appointment; it now carries the five public `calendar_sync_*` fields only, and the contract test lists them. Three user-facing sentences read as a creation of a project to the capacity-guard test and were reworded; the new project-volume exclusion route is on the reviewed list of nested project ids (its service checks every newly excluded project against the home workspace).

- **The recovery drill could not take a recovery point after the S3 endpoint hardening.** The check that an S3 recovery destination is on a public internet address (added in the R2 follow-up) also refused the drill's own test store on a private Docker address, and the drill had not been run since. `RECOVERY_DRILL_ALLOW_PRIVATE_S3` is set only by the drill's compose file, read from the process only (never a stored configuration or a request), and switches off that one check inside the drill's stack; a test proves a stored configuration cannot.
- **A healthy recovery could be fenced by a check that ran at the wrong moment.** A recovery starts a new incarnation before it writes its own `EPOCH`; a fence check in between saw the old machine's `EPOCH` at the same epoch and treated it as another live copy. The incarnation replaced is now remembered (`previous_incarnation_id`) and its `EPOCH` is read as this installation's ancestor; any other incarnation still fences, and two tests pin both. Found by the first real run of the recovery drill, which also needed the unattended recover to pass its own explicit private-store opt-in (`EREZAGENT_RECOVER_ALLOW_INSECURE_S3`) and now keeps the container logs of a failed run.
- **A test depended on today's date, and two repairs were still missing from the first push.** `test_the_tenant_period_job_closes_ended_manual_periods` started its period 40 days ago and ended it 10 days ago; billing periods are anchored to the day of the month the first one started, so on a date where that day fell early in the month the next period had also already ended and the job (correctly) closed two periods, not one. The test now uses a whole calendar month that ended ten days ago. The recovery environment manifest classifies `RECOVERY_DRILL_ALLOW_PRIVATE_S3` as a machine property (recorded, never restored into a recovered installation), which its own completeness test requires for every `Settings` field.

### Changed
- `BACKUP_ENCRYPTION_PASSPHRASE` is removed (nothing ever read it). `BACKUP_NFS_*` is deprecated: the application cannot mount a share, so mount it on the host and use the external folder. New settings `RECOVERY_DEFAULT_INTERVAL_HOURS`, `RECOVERY_MIN_INTERVAL_HOURS`, `RECOVERY_RESTORE_TEST_INTERVAL_DAYS`, `RECOVERY_REQUIRE_OFFDEVICE`, `RECOVERY_PRE_CHANGE_KEEP_DAYS`, `RECOVERY_QUIESCE_TIMEOUT_SECONDS` and the compose variable `RECOVERY_EXTERNAL_PATH`; the Helm chart carries them.
- Three database steps run on start (612 to 614): they add the recovery tables and columns and the `recovery-status` skill, and add no business records. System Health then shows migration head 614.

### What to know about recovery
- **Try a recovery before you rely on it.** Recovery has been tested end to end on Linux: an automated weekly drill installs a stack, fills it, takes a recovery point to an S3-compatible store, removes the stack and recovers it from only the store and the recovery key. On a small test installation it recovered in about two minutes, and nothing was sent or charged while the installation was held. The time on your installation depends on how much data you have, so ErezAgent shows an estimate built from your own last restore test. We recommend running a restore test after you set up recovery and again after any large change.
- **Where recovery has been tested so far.** Linux with an S3-compatible store (including Cloudflare R2) and the external folder. On Windows 10/11, Windows Server and macOS, and with other S3 providers, recovery follows the same steps and tells you at which step it stopped; if you use one of those, do a recovery on a spare computer first and send us what you see.
- **Review of the encryption.** The way recovery points are sealed and the key is handled was reviewed in detail by a separate automated reviewer, and every finding was fixed. A review by a person who specialises in cryptography is still planned, and we will say so here when it is done.
- **Hebrew and Arabic wording.** The Recovery tab, the Recovery Sheet and the Recovery Guide are available in Hebrew and Arabic; a review by a native speaker of each language is planned, so some sentences may read less naturally than the English.
- **Image signatures.** Release images are signed when the signing keys are configured; until then the installers tell you that signatures were not checked.
- **Not protected:** data inside the Docker volumes of deployed projects that belong to another workspace than the installation owner's (the home workspace's projects are copied by the `project-volumes` component; the Recovery Sheet, the Recovery Report and the Technical details list every project with its per-volume outcome); host-side Ollama models; Caddy certificates (re-issued); observability data; Redis contents. Recovery is for the whole installation; there is no per-tenant, per-venture or per-project restore, no point-in-time recovery and no standby node.
- **Lost recovery key.** `POST /api/recovery/key/replace-lost` and the Recovery tab's "I lost my recovery key" action retire a lost key and issue a new one (owner, home tenant, step-up, a fresh authenticator code and the typed phrase `I HAVE LOST MY RECOVERY KEY`). Points sealed under the lost key stay listed as sealed under a retired key and are never counted as protection, and a new point never reuses a component of one.
- ARQ (0.26.1) redelivers a started job from its beginning if the worker dies and Redis survives, after the in-progress key (the longest registered timeout plus ten seconds) expires; the recovery jobs' 6 and 8 hour timeouts lengthen that window for every job. The hold gate runs at the start of every delivery. Pelecard recurring charges are manual decisions after a restore because no transaction lookup was verified.

---

## [v4.105.6] -- 2026-11-06

Repair to chat routing.

### Fixed
- **A plain statement of wanting a website always starts a launch.** "I want a website where parents can book a trial lesson" was sometimes filed by the classifier model under another intent. A short statement of that kind ("I want / need / would like a website, web page or landing page", also in Hebrew) is now a fixed phrase (method `rule`) that goes straight to `launch_venture`. A question, a mobile or app request, documents to upload, a pointer at existing work and a long message are still left to the model.

---

## [v4.105.5] -- 2026-11-05

Repair to the Launch Center's Orchestrator tab.

### Fixed
- **The Orchestrator tab follows a running launch.** The list of launch runs was read once when the tab opened, so a launch showed as running with no steps done until the page was reloaded. It now refreshes every few seconds while a run is pending, running or waiting for approval, and an open run shows its steps as they complete.

---

## [v4.105.4] -- 2026-11-05

Repair to the link in the launch answer.

### Fixed
- **View Launch Sequence opens the sequence.** The button in the chat answer to a launch opened the Launch Center on the wizard; it now opens the Orchestrator tab, and `/launch?tab=orchestrator` (also `marketplace`) can be used as a link.

---

## [v4.105.3] -- 2026-11-05

Repairs to customer document collection, voice, command routing and the Business Twin Build tab, found by running those flows end to end on a test installation.

### Customer documents
- **An approved document request is sent.** Approving a request or reminder sends it once; a failed delivery is shown in words, and the CRM panel has Send request, Send reminder, the state of each request and Send now. A request held for quiet hours is sent automatically after they end (every 15 minutes), unless the contact opted out; opt-out and quiet hours can be set per contact and channel, and a WhatsApp STOP opts the sender out. Identical requests within 24 hours return the existing one.
- **A rejected document can be uploaded again,** a refused upload leaves nothing behind, and the reason given on Reject or Waive is shown to the customer. The unsupported-file message names the file and the accepted types.
- **The owner is told about a customer's upload** (audit entry, live event and a notice) and can open the file from the CRM checklist panel. A review decision applies to the file it is about: accept, reject, or dismiss a file with no requirement, and an unreadable file explains why.
- **Customers and contacts keep what is entered.** A customer created under a selected venture belongs to it, a contact keeps its phone and preferred channel, a checklist is addressed to a contact, a failed save shows the error instead of a local copy, and the CRM Workspace has a New customer button. A customer stored under an email address is shown by its contact's name.
- **The customer portal is honest and reachable.** It says when the sign-in email could not be sent, the emailed link opens the document portal, and a request message carries the portal link and how to reply.
- **Document paths answer 422 for a malformed id** (404 when well-formed but unknown), blank names are refused, the approval card greets by first name, shows the hash once and marks optional documents, and an agent's name is shown once when it equals its role.

### Voice and commands
- **Spoken approvals are short.** On the voice channel the list of pending approvals is a count and up to three titles; ids, hashes, dictionaries and message bodies are not read aloud.
- **'What needs my attention' answers the same way each time,** from live data without a model call, in English and Hebrew; 'show me customer X' resolves the named customer; a low-confidence guess at a summary that needs a named record is answered as a briefing instead of 'Which mission?'; the pending-approval count in a briefing comes from the database.
- **A request to launch a website launches a venture,** not a mobile app (the same sentence was classified as a mobile app in some runs); a request to create a mission no longer launches a venture.
- **Speech input and output are checked before a provider is called.** Blank text is refused before billing, an empty, tiny or non-audio upload and an invalid language get a clear message, replies over 5,000 characters are spoken up to a sentence end, and a voice profile id that is not valid answers 422 instead of 500.
- **Voice is easier to set up and use.** Messages say what to do (Settings > Voice Interaction) without naming environment variables, Settings lists which providers are available and has a Test voice button, OpenAI is used by default when it is configured and nothing else was chosen, the microphone no longer stays stuck after a quick click, a stuck transcription can be cancelled or times out, and the Tokens page shows voice usage and the workspace's own budget limit.

### Business Twin and approvals
- **The Build tab shows a running build when the page opens** and no longer says a version that has been built is waiting for something.
- **A default approval shows its name and simple values** instead of a Python dictionary.

---

## [v4.105.2] -- 2026-11-05

Repairs to appointment booking, the Executive Board's review of a change, and the wording of three approval and launch messages, found while recording a customer demonstration.

### Fixed
- **The Board's review of a Business Twin change is no longer cut off.** A longer review stopped at the length limit and showed 'Automated review unavailable; manual review required'. The five single-shot Board reviews now have room for a full answer, accept a reply with text around the JSON, and say so when an answer was cut off.
- **Availability hours are read in their own timezone.** A window set for Tuesday 16:00 to 20:00 in a timezone is matched against the booking in that timezone; before, the hours were compared as UTC.
- **One person is not booked twice.** A venture with no named host or resource has one schedule: a time that overlaps an existing live appointment is reported as taken on the booking page and in New Appointment, and moving an appointment over its own old time is allowed.
- **Support Analytics shows no 'undefined'.** While the summary loads, the CSAT and reopen-rate line shows an ellipsis, and a measure with no value says 'not tracked yet' or 'no data yet'.
- **Approvals and launches say what they do.** The approval for a Business Twin change names the business instead of its id, the approval to start a project's build and test session names the project and the rounds, and the chat answer to a launch lists the steps that run (and that nothing goes live until a provider is chosen and approved) instead of announcing nine steps.

---

## [v4.105.1] -- 2026-11-05
Repairs to Build My Business, appointments, the public customer pages and the drafting actions, found while preparing a customer demonstration.

### Fixed
- **Build My Business accepts a value target of 0.** A goal such as "zero missed messages" can be submitted; only a blank target counts as missing.
- **The Twin states where an appointment happens.** An appointment type proposed from your material carries a location (in person, phone or online) chosen from the text, and only an online type lists a connected calendar as required. The booking page and the Appointments page say "In person", "Video meeting" or "Phone call".
- **Public pages show your business name.** The support and booking pages use the venture name until a brand name is set, and the booking page's tab labels are readable on the coloured header.
- **Scheduling from the Appointments page.** The Upcoming tab has a New Appointment button (the page already pointed to it): choose a type, a start time, an optional title and attendee email and, for an owner or operator, a customer. The time is checked against your availability hours and existing appointments, and the reason is shown when it cannot be booked.
- **Availability windows.** A new window starts in the owner's own timezone, the same window is stored once, and an unknown timezone is refused.
- **Drafting actions write the text.** `content.draft`, `content.review`, `email.draft`, `social.reply.draft`, `linkedin.message.draft`, `meeting.brief.generate` and `code.review` return the drafted text in the run result instead of completing with none, a plan step reads the drafts of the steps it depends on, and a run that produces no text fails with the reason. An approved step takes its run's real outcome: a failed run fails the step and the plan, and a completed run hands its text to the steps that depend on it. A rollback of a sent email or reply writes no draft. Nothing is sent or published by these actions.
- **A mission shows what it has spent.** A mission's cost so far is the cost of the model calls recorded for it, instead of staying at 0.
- **The launch sequence shows each step's progress.** A launched venture's steps (brand, scaffold, revenue, outcome) are saved as they run, so the Launch Center no longer shows every step as pending after the run has completed.
- **A change set's approval shows its outcome.** When a Business Twin change set is applied, the owner approval it ran under is marked completed (failed when nothing could be applied), instead of staying at approved.
- **The Twin review screen counts consistently.** The list of gaps is titled "Not covered by your material" with its count, next to the per-item evidence counts.

---

## [v4.105.0] -- 2026-11-04

Product and Operations Professional Practice: Product and Operations work now follows a stated practice, a conclusion needs a measurement or a recorded source, and an unknown value stays unknown.

### Practice libraries
- **Product.** Problem validation, hypothesis validation, the delivery decision and post-release validation, selected by the task text and shown on the opportunity, in the Product page and in mission and task views. They are practitioner methods named and never quoted; the product makes no certification or compliance claim.
- **Operations.** PDCA, DMAIC, Theory of Constraints and root cause analysis (5 whys), on the Operational Dashboard and in task views. Theory of Constraints is offered only when a constraint is demonstrated.
- **Other departments keep their practice.** An agent seeded under Operations or Product keeps the practice of the department that owns its task, and a task with no Product or Operations class of its own gets no Product or Operations practice.
- **Ten evidence kinds** read existing records: a problem evidenced by identified reporters, an outcome target, a planned and a concluded validation, the Board's decision, an observed outcome, a baseline, a measured effect, an evidenced cause and a demonstrated constraint. Readiness is shown and blocks nothing.

### Product
- **Validations.** A person plans a validation with the expected result and the smallest test, and concludes it as supported, refuted or inconclusive on a measured value, a recorded source or their own judgement, with a decision (proceed, revise, another experiment, defer, reject). An agent can only suggest one; a suggestion is labelled "AI suggestion, not evidence" and counts for nothing.
- **Delivery-decision advice.** Each opportunity shows what the recorded facts support (investigate, more reporters, define the outcome, run a validation, ready for the Board, defer, reject recommended, awaiting the Board, in flight, measure the outcome) with the inputs it used and the ones unknown. The priority score and its formula are unchanged.
- **Work items.** The 30-minute lifecycle job raises one task for a problem to validate, a validated opportunity awaiting a delivery decision and a delivered change awaiting its outcome check, once per situation.
- **Outcomes.** A product outcome is recorded only from a measured result: the target met, or the observation window ended with the target partly reached or not reached. A Board decision, a validation conclusion and a release are history, not outcomes.
- **Release and validation.** The owner can record a delivery made outside a platform project so post-release measurement starts. A new opportunity can be validated when the evidence gate passes, without the model assessment. When a window ends without the target, the opportunity records one event (`product.outcome.not_achieved` or `product.outcome.partially_achieved`).

### Operations
- **Measurements.** A baseline and an after value are recorded for a task, entered by a person or collected from the platform's own records (approval wait, record cycle time, case SLA misses, a department protocol metric, execution failure share). A value that cannot be collected stays "not measured". Two values are compared only when the metric, unit, direction, definition, window and sample allow it, and no improvement is claimed without a baseline.
- **Constraints.** A constraint is named only from completed waits (at least 10 per step on at least 2 steps, over 90 days, one step at least twice the next and at least 60% of the total); otherwise the answer is "No constraint demonstrated". The dashboard's former "Bottleneck Groups" is now "Open Record Groups", a snapshot of open records.
- **Causes.** A suspected cause is concluded by a person on a measured value or a recorded source row, and a chain of whys counts only when every link is. A cause cannot rest on judgement alone.
- **Work items.** A daily job (03:53 UTC) raises a root cause analysis for an action that fails repeatedly with the same error, DMAIC for a missed department-protocol target, and a constraint analysis when waits demonstrate one. Activating a pricing, SLA-credit or operational policy raises a PDCA task. Handing a performance problem on to a constraint analysis is a person's action.
- **Outcomes.** A final after value compared with its baseline records an outcome: target met, moved toward the target, or worsened. No target, no change or no comparison records nothing.

### Chat, voice and skills
- **Chat and voice.** "Where does the Operations practice work stand?" is answered in English, Hebrew and Arabic with counts only. The product status answer also gives the validations awaiting a result and the delivery decisions open.
- **Skills.** `assess-product-practice` and `assess-operations-practice` read the practice state; `propose-practice-hypothesis` stores a suggestion as proposed and nothing else.

### Expert review
- **Policy activations.** The expert-review rule used to skip every business-policy action; it now skips only the review policy itself, so an operational or pricing policy activation can require a review when the owner enables a review policy. The product commitment carries its cost estimate, so the high-cost trigger can apply.

### Behaviour changes
- A task with no Product or Operations class of its own gets no Product or Operations practice.
- The Operational Dashboard card "Bottleneck Groups" is "Open Record Groups".
- A pricing or operational policy activation can wait for an expert review when a review policy is active.
- A partly reached or missed target is recorded when its observation window ends.
- The data export and erase cover hypotheses: the e-mail and phone of a data subject are replaced in their text.

### Migrations
- 611 the measurement and hypothesis records, the opportunity and process link on tasks, ten evidence kinds, two outcome sources, three lifecycle causes and the three practice skills. No business rows are inserted.

---

## [v4.104.0] -- 2026-11-03

Product and Operations foundation repair: the Product loop and the Business Operations Runtime now report only what a recorded fact supports, a number that is not recorded stays unknown, and every state change has a named cause.

### Product
- **Who reported a signal.** A product signal records who reported it (a customer, contact, lead or social contact, set by the system) and what kind it is (feature request, change request, defect, incident, objection, social feedback, growth finding, manual or other). A source is captured once, a dismissed signal is not recreated, and five replies on one support case are one signal. Support signals for feature requests, change requests and defects are captured without a model call.
- **Reach is distinct identified reporters.** An opportunity's reach counts the distinct identified reporters of its clustered, non-dismissed, non-incident signals; signals that name nobody are shown separately as "without an identified reporter". Clustering stays inside one venture, dismissing or unlinking a signal lowers the counts, and a cited support, objection or social source must belong to the signal's venture.
- **One ranked list.** The Opportunities and Roadmap views use the same list, and the roadmap shows the true top of it with the number still open. The priority formula is unchanged; the breakdown now says which inputs were recorded, floored, defaulted or unknown (churn is "not recorded" until it is), and the confidence is labelled an estimate.
- **Lifecycle with causes.** An opportunity moves between new, investigating, validated, prioritized, committed, delivering, released, measuring, realized, rejected and archived only through one writer that records the cause, the person or job and the time in a history. Validating is a person's action and is available only when the evidence gate passes; a model's confidence never validates an opportunity.
- **Evidence gate before the Board.** An opportunity can be sent to the Executive Board only with a problem statement, at least a minimum number of distinct identified reporters (2 unless the owner sets another number) and an owner-confirmed outcome target. Otherwise the answer is "Do not build yet: the problem is not sufficiently evidenced", with the checks that failed, and no approval is created. Approving the commitment creates one delivery mission and one proposed requirement; an approval that expires returns the opportunity to validated.
- **Delivery and release follow recorded facts.** A worker job (every 30 minutes) moves a committed opportunity to delivering when its mission reaches delivery, to released when its project is deployed, verified healthy or accepted (with the recorded release time), to measuring when an outcome target is active, and to realized when a reading meets the target.
- **Outcome targets and readings.** The owner states the outcome for an opportunity (metric, unit, direction, target, window) and people enter readings of it. The post-release evaluation says "measurement unavailable", with the reason, until a target and a reading exist; support-signal counts and escaped defects are shown as context and never decide the result. Lessons are written only from a measured result.
- **Product skills.** Assess no longer validates an opportunity or raises its confidence and stores its hypothesis as an AI draft. Every product skill reports a failure as failed. Text sent to a model is masked and reporter names are replaced, the web research uses the masked title only, and a workspace set to local models only without a private model gets a refusal instead of a cloud call. New read-only skill Assess Product Status.
- **Value Hunter.** Approving, rejecting, delivering or converting a product opportunity there is directed to the Product page; the product feature-gap scanner no longer invents a value per customer, a cost or a duration, and its rows link their source signals.
- **Chat and voice.** "Where do the product opportunities stand?" is answered in English, Hebrew and Arabic: counts per state, items waiting for the Board, items the gate holds back, released items without a measurable target and outcomes not yet measurable. Titles and counts only.
- **Product page.** Source badges for every source type, the gate checks, the score inputs, the Board's advice, the lifecycle history, the outcome target (owner) and reading forms, validate, archive, reopen and unlink actions, and a control for the minimum number of reporters (owner). Recompute Priority was removed.

### Operations
- **Verified writes.** A pricing or SLA write now reads back with the same venture's credentials and compares numbers as decimals. A read-back that cannot be completed leaves the row in "verification pending", is tried again every 10 minutes up to three times, and then asks a person; it is no longer treated as a rollback. A rollback with no recorded earlier price is refused before anything is sent, and the earlier price is the one observed before the publish, not the figure the requester typed.
- **Failure states.** Pricing and SLA records have states for a write that was not sent (publish failed, issue failed), a read-back still pending and a verification a person has to look at. Each status change is one checked update with its history row, and a lost race answers 409.
- **Limits come from history.** Rate limit, cooldown and deviation guardrails on a business policy are measured against the recorded decisions; a policy that declares one and has no history source blocks with `history_unavailable`. A freshness timestamp without a time zone is blocked, and a circuit breaker trip raises one event.
- **SLA credit needs a basis.** The credit is the policy's rate per unit of breach times the breach, or an amount a person types for the case; with neither, the case stays evaluated without a credit. Recording an outcome needs the measured value.
- **Separate approver.** On a workspace with two owners, the person who requested a pricing publish, an SLA credit, or a business policy activation or retirement cannot approve it. A single owner decides alone and the audit entry says so.
- **Policies.** A policy is activated only through its approval, versions of one scope are numbered under a lock and are unique, and rejecting a policy cancels its pending approvals.
- **Workspaces and provisioning.** Saving a workspace layout updates the existing one instead of adding another. Provisioned items that cannot work yet are marked "inert" with the reason, and default components point to real lists (`/api/pricing/recommendations`, `/api/sla-remediation/cases`).
- **Dashboard and workload.** A record is stalled by the days in its current stage (an edit does not reset it), with the median per stage and the sample size; failed tasks are counted separately and no longer count as open work; an objective without a measured value shows no progress instead of 0.
- **Data contracts.** A rejected read no longer marks an interface fresh, five failures in a row open the breaker, and heartbeats are kept per venture.
- **Department Evolution.** Metric misses are counted on readings at least 24 hours apart, protocol edits are audited, a new workspace gets nine department templates with empty targets, and a recommendation opens with "Cause not established". Readings are entered by people.
- **Entity matches and sensors.** Approving or rejecting an entity match is limited to your workspace. The approval sensor counts only approvals that can be decided, the customer sensor counts recurring issues per venture and includes resolved cases, and the product stalled sensor uses the time in the current state and covers prioritized items.
- **Run safety.** Idempotency keys of execution runs are unique per workspace, a venture or project from another workspace in run parameters is refused, and an owner's manual verification never overrides a read-back.

### Behaviour changes
- A product opportunity backed by one customer can no longer reach the Board; it needs the evidence gate.
- Reach numbers show distinct identified reporters and leave out dismissed and incident signals.
- Scanner opportunities appear without an invented value, and the scanner's minimum value is reset to 0.
- Post-release evaluation says "measurement unavailable" until an outcome target and a reading exist.
- A model's assessment no longer validates an opportunity.
- On a workspace with two owners, the requester cannot approve their own pricing, SLA credit or business policy approval.
- A pricing publish whose earlier price cannot be read sends nothing.
- A read-back that cannot be completed shows "verification pending" instead of a rollback.
- Recurring-issue counts include resolved cases.
- A workspace set to local models only without a private model sees product skills and the Board product review refuse instead of using a cloud model.
- SLA credit needs a rate on the policy or an amount typed for the case.
- Two seeded workflow success rates (0.99 and 0.92) of workflows that never ran are cleared.
- The data export and erase cover product signals: a signal the person reported is erased and their e-mail and phone are replaced in other signals.

### Migrations
- 607 product signal identity and one live signal per source, 608 lifecycle history, outcome targets and readings (and the Assess Product Status skill), 609 pricing and SLA states and per-workspace run idempotency, 610 unique workspace layouts and policy versions, per-venture heartbeats and the cleared workflow success rates. No business rows are inserted; older duplicate product signals of one source are dismissed, not deleted.

---

## [v4.103.0] -- 2026-11-01

Revenue and Customer Success Professional Practice: Sales and Customer Success work now follows a stated practice, a claim about a deal or a customer needs a recorded statement or fact that supports it, and unknown values stay unknown.

### Added
- **Sales practice.** Lead qualification (on the existing fit, urgency, budget and authority scores), SPIN discovery (situation, problem, implication, need-payoff) and MEDDPICC for complex deals, aligned by name to those practitioner methods. A required step closes only when the code finds a record that supports it: a lead scored by the model with stored reasoning, discovery answers and buying-process elements backed by recorded evidence.
- **Customer Success practice.** Onboarding and time to value, adoption recovery, churn risk and service recovery, renewal readiness and expansion. Operational onboarding complete and customer value demonstrated are shown as two separate states, the cause of a churn risk is a separate evidenced record, not read from the score, and a healthy customer is not an expansion candidate until a need is recorded.
- **Account evidence.** Record a statement about a deal or customer with a label (recorded fact, customer statement, system-derived fact, inference, assumption, AI analysis, human judgement). Only the first three count, and only when the source record exists in your workspace and the quote is found in it; otherwise the statement is kept as an assumption. A contact's title or role never counts as evidence. A statement can be withdrawn with a reason and is never deleted.
- **Readiness on the deal and customer screens.** Each deal and customer shows the practices that apply, why, the inputs used and the inputs missing, and for each element whether it is evidenced, present but not evidence, or missing. Readiness is a display: it does not block a deal stage or a customer action.
- **Owner thresholds.** Four values the owner sets on the Sales page (a complex-deal amount, a long sales cycle in days, a strategic ARR and an onboarding stall in days). A value that is not set is listed as a missing input and nothing is assumed. A deal is complex when its amount reaches the threshold, its GTM motion is enterprise, partner, MSP channel or reseller, or its open sales cycle reaches the threshold.
- **Situations become governed tasks.** A deal with gaps in discovery, a complex deal and an unscored lead raise a Sales work item; a churn-risk, renewal, expansion, inactivity or stalled-onboarding finding (a lapsed contract counts as a renewal finding) raises a Customer Success work item. One task per situation, with an open-task check and a 7-day cooldown.
- **Customer lifecycle.** A customer is active or churned. Mark a customer churned (with a reason) or reactivate it instead of deleting it; renewals, expansions, lapses, churn and reactivations are kept as lifecycle events, and health and churn-risk changes are kept as history with the reason. A daily job records a lapsed contract.
- **Expert review for Sales and Customer Success.** Experts can hold the domains Sales and Customer Success, and a review can be about one deal or one customer. A review policy can use four new triggers: complex deal, critical customer recovery, strategic renewal and material expansion. The review package holds the facts, the selected practice and the evidence statements with their labels, with customer and contact names replaced by roles. Nothing is required until the owner approves a policy.
- **Learning from outcomes.** A deal closed won or lost, a renewal, an expansion, a lapse, a churn and a health change after an intervention are recorded as outcomes of the practice task for that deal or customer, from the real event. A change to a practice is proposed only after enough verified results and applied only if the owner approves.
- **Chat and voice.** "Is this deal ready?" and "Is this customer ready?" answer from stored data in English, Hebrew and Arabic, for the deal or customer named in the message or on screen. New skills Record Account Evidence and Assess Account Readiness.
- **Customer contracts.** A contract can belong to a customer; the customer workspace lists its contracts.
- **Findings can be dismissed.** A customer finding can be dismissed through the API with an optional reason; the same kind of finding is not raised again for that customer for 30 days.

### Changed
- Deleting a customer or a lead is owner only, and deleting a customer is recorded in the audit log. A customer who left is marked churned, not deleted; deleting no longer writes a churn lesson.
- The deal stages are one list of fourteen (lead, prospecting, idea, target customer, offer, lead list, outreach, conversation, follow-up, qualified, proposal, negotiation, closed won, closed lost); the first Kanban column is now `prospecting`, and deals stored as `prospect` are moved to it.
- SDR outreach is a governed email action with the recipient, subject, a body with an unsubscribe footer and your suppression list applied. A drafted message is logged as a note, not as an e-mail sent.
- A failed AI qualification no longer disqualifies a deal: the answer is "unavailable" and the deal is unchanged. A failed lead scoring stores no score and answers 503.
- Promoting a lead links the known customer and contact, is one step, and a promoted lead is final. A deal closed won by hand runs the same onboarding as one closed by a payment.
- Unknown ad spend stays unknown: cost per lead and return are not calculated from missing figures. A launch deal carries no invented value.
- One definition of an open support case, one `last_contact_at` writer and one health writer (recompute, manual edit and appointment) feed customer health. The weekly health refresh now works per workspace, covers every active customer and keeps history.
- Sales and Customer Success model prompts that carry customer text (BANT scoring, outreach, company summary, qualify, quote, renewal, upsell, churn risk, health and briefings) are masked according to the AI-analysis consent, and local-models-only mode is honoured.
- Merging two customers moves their contracts, tasks, appointments, checklists, health history, evidence statements and lifecycle events to the kept customer.
- Evidence for another contract, deal, customer or budget no longer completes a task's practice step: the task is bound to its subject, and a venture-scoped record must match the venture exactly. Selection reads the task text only, and its risk level is the level of the action the work ends in, from the risk matrix.
- Sales and Customer Success statistics, company lists, workspace views, timeline, briefs, next actions and the Customer Success dashboard accept a validated `venture_id`; renewals-due, upsell candidates and Customer Success summaries leave out churned customers.
- Deal create and update accept `customer_id` and `contact_id`; contracts accept `customer_id`.
- The expert domain list is now engineering, security, qa, marketing, finance, legal, sales, customer_success and other; a review policy can list up to 14 triggers. The department Revenue maps to the Sales domain.
- Existing deals, leads, customers and stage history without a workspace are assigned to their venture's workspace (or the single workspace).
- The mobile app's lockfile takes node-forge 1.4.2, the release that fixes the advisories the scheduled scan reported; its allowlist entry is removed.

### Fixed
- Tasks of a customer-success plan can be set to done, and reopening a task clears its completion time.
- Customer health, churn risk and task status values are validated on every path.
- Objection signals keep their venture, and the revenue skills respect the venture they are bound to.
- Lead scoring, lead qualification, lead ranking and proposal generation run for real instead of returning a placeholder.
- The data export and erase cover deals, lead interactions, CRM activities, evidence statements, health history and lifecycle events.

### Migrations
- 604 revenue and customer scope and subject, 605 account evidence and history, 606 framework (evidence kinds, outcome sources, expert domains and subjects, two skills). No business rows are inserted.

---

## [v4.102.0] -- 2026-10-30

Finance and Legal Professional Practice: finance and contract work now follows a stated practice, the evidence behind a finance or legal claim has to support it, and unknown figures stay unknown.

### Added
- **Finance practice.** Four practices for finance work: cost reduction (inform, optimize, operate), budget variance, internal control and capital allocation. Each step needs recorded evidence: actuals recorded for the period, a before and after cost comparison, a measured outcome. A venture spend, committing a Decision Lab option and sending a contract for signature are linked to their review task (and, for a spend or a commit, a mission) when the request is made, and are held while a required step of it has no evidence, until you waive the step with a reason (audited). Voiding or crediting an invoice and changing the billing method are created without a task, mission or project and run as before; they are held only while a task, mission or project they were linked to has an open required step. The capital approval step is met by a linked decision record: the approval of the spend itself is never its own evidence.
- **Recorded costs by import.** Cloud and tool costs can be imported from a CSV or JSON file with the source, the original amount and currency, and a row fingerprint so a second import of the same rows adds nothing. Rejected rows are listed with the reason.
- **Budget variance report.** Per period and venture: budget, recorded actual, variance and status. Projected and realized savings are shown separately, and a saving counts as realized only when the recorded costs before and after show it.
- **Owner-set tax rate.** The profit and loss statement uses a tax rate the owner sets and shows the figure as pre-tax until it is set.
- **Lean internal control.** The person who requested an action cannot approve it when another approver exists; spend limits can be set as business policies and a refused write says why; finance writes are audited.
- **Contract review.** A contract has a stated jurisdiction (owner-stated, never inferred), a version and content fingerprint, recorded facts with a label (recorded fact, legal source, company policy, assumption, AI analysis, human legal opinion), missing facts (not assessed, confirmed none, or listed), counsel flags the owner confirms or dismisses, and obligations with owner and due date. Law sources are supplied by the owner and linked per contract; none are bundled.
- **Counsel review.** When the owner has approved an expert-review policy that lists the triggers (legal exposure, jurisdiction unknown), a contract with a confirmed counsel flag or no stated jurisdiction asks for review by a qualified expert, and sending it for signature is held until the review is covered or the owner waives it; without such a policy (mode disabled) nothing is held. The reviewer sees that contract's text for that review only, with identifiers always masked, whatever the AI-consent setting.
- **Expert credentials and jurisdictions.** Experts can carry credentials (CFO, accountant, tax, counsel) and jurisdictions, set by the owner and shown as owner-attested. A review policy can require credentials.
- **Legal analysis practice.** A short issue, rule, application, conclusion structure for legal questions, with every answer marked as an AI-prepared draft for qualified counsel, not legal advice.
- **Learning from outcomes.** A verified financial outcome and a counsel decision are recorded as outcomes; they can lead to a proposed change to a practice, applied only if the owner approves, after enough evidence.
- **Chat and voice.** "How are my budgets doing?" and "Where do my contracts stand?" answer from stored data in English, Hebrew and Arabic; new skill Summarize Contract Reviews.
- **Situations become governed tasks.** A cost increase, a budget overrun in the current period, a capital commitment, a contract that needs review, a missing jurisdiction and an obligation falling due each raise one task, with a cooldown so it is not repeated.
- **Subscriptions.** The cost of a subscription is its monthly equivalent for every billing cycle. On upgrade, existing annual-cycle subscriptions are divided by twelve so each keeps its true monthly equivalent; a cancellation and a cost change are dated by the database and other edits do not move the date. Open stale-subscription savings opportunities of an annual plan are corrected the same way: their monthly cost, projected saving and description follow the monthly equivalent.
- **Savings are measured more strictly.** A subscription saving counts only a cancelled subscription (a pause or a trial is not one) or a lower cost, for each full month since the recorded date. A cost comparison for a FinOps resource needs a row for the resource in the later period (a zero counts) or an import that declared its periods complete (`period_complete`).
- **Add and edit subscriptions.** The Procurement tab has an Add subscription form and an Edit button on each row for an owner or operator. The price is typed for the billing period and stored as the monthly equivalent; an edit sends only the fields that changed, and a spend-limit refusal is shown with where the limits are set.
- **Latest recorded results.** The Practice tab lists the latest recorded results one by one, with who or what recorded each (a person, a system event, a verified financial result or a counsel decision) and the verified difference from the expected value for a financial result.
- **Payment confirmed, awaiting exchange rate.** When a payment provider confirms a payment in a currency with no current rate, the invoice shows that state, is not marked overdue or chased, and is recorded by the daily rate refresh as soon as a rate exists.
- **Requester is not approver also for the installation key.** The installation API key can no longer decide a finance request that a person made while another owner exists, and the recorded requester is cleared only when that person's account is deleted.

### Changed
- Budget actuals are computed from recorded transactions only; a monthly budget requires a month and a quarterly one a quarter. Duplicate budgets from earlier versions are merged.
- A reversal of a payment is no longer counted as spend.
- Cash, runway, return and tax figures that cannot be computed are shown as unknown instead of 0 or 9999 days.
- Value Intelligence counts a saving as realized only when recorded costs show it; every other figure is named an estimate.
- Finance and FinOps skills respect the venture of the caller, including through the MCP gateway.
- Contract analysis never lowers a contract's status or overwrites what a person entered; it proposes, and a person accepts.
- Existing obligations are labelled AI analysis, because before this release only the analysis wrote them.
- Subscription writes accept the categories ai, cloud, domain, saas, contractor and other, the billing cycles monthly, annual and one-time, and the statuses active, cancelled, trial and paused; anything else is refused with a clear message.
- pypdf 6.21.4 (advisories reported by the scheduled scan).
- Store readiness now requires a labelled privacy policy, so privacy policies drafted earlier need to be drafted again before a store release.
- Counsel review triggers apply only when the owner has approved an expert-review policy that lists them; the review mode is otherwise disabled.

### Fixed
- AI review of a contract now runs on the server with the same masking and local-models-only handling as Analyze, and shows an error instead of failing without a message.
- Every legal answer, including the privacy policy draft, carries the counsel statement; the store readiness check refuses an unlabelled privacy policy.
- The MCP gateway can run skills that call a model.
- The expert-review gate, domain and trigger lists, and the pack evidence comparison use the same lists as the rest of the system.

### Migrations
- 601 finance evidence and control, 602 legal contract review, 603 framework (evidence kinds, expert credentials, outcome sources). No business rows are inserted.

---

## [v4.101.0] -- 2026-10-30

Quality Assurance Intelligence: before a project is accepted or published, ErezAgent checks that the right quality risks were tested and that the evidence is for the code being released, not only that some evidence exists.

### Added
- **A quality assessment per project.** Product Assurance has a Readiness tab. From the files that changed (paths only) it works out which checks the change needs: documentation needs none, a change to sign-in, access, data, screens or integrations needs tests of the right kind, a browser scan, a security scan, a threat model and a release certification. Each check shows Passed, Failed, Not tested, Evidence stale or Not applicable with the reason, rolled up per quality dimension (names from ISO/IEC 25010:2023, cited by name only). There is no score or percentage.
- **Evidence has to support the claim.** A test run counts only when it ran at least one test of the requested kind, passed and ran on the current code; a scan counts only when every scanner ran and no blocking finding remains; a browser scan counts only when every required route responded; a certification counts only for the code it was issued for. A required step that was satisfied is checked again when a release, publish or acceptance is attempted.
- **Code fingerprints follow file content.** Test runs, requirement results, scans, browser scans and certifications record the fingerprint of the code they cover. Browser scans are now recorded (routes required, tried and responding, failures).
- **Release gates with the owner's waiver.** Publishing and accepting a project recompute the assessment. An open check can be passed only by the owner waiving it in the web app with a written reason (10 to 1,000 characters, audited, valid for the current code only). The typed `security_override_reason` of a publish request is removed.
- **Independent QA through expert review.** Experts can have the QA domain, a review policy can use the new Quality assessment trigger, and the review package shows the assessment. A QA expert can take a review brought in by that trigger and a security expert one brought in by open security findings.
- **Defect learning.** A person can classify a defect (when it was found, quality dimension, the kind of test that would have caught it, component); rejecting a project's acceptance records why. After at least 3 verified defects found after release, from 2 releases over 14 days, ErezAgent proposes one more required check for that business; it is applied only if the owner approves.
- **Approved extra checks can be retired** by the owner from the Readiness tab.
- **Pages every browser scan must cover.** The owner or an operator can list a project's pages (for example the checkout); the assessment asks for them on every look, in addition to the pages of changed files.
- **Several experts for one piece of work.** A review policy can list up to three expert domains (for example Quality assurance) that must each sign off, besides the review of the department's own domain. Each is its own review, decided by an expert of that domain; the action stays blocked until all are covered, and the owner's waiver covers all of them. A policy cannot require a domain that has no active expert.
- **Reliability.** A test run tagged Reliability is the evidence for the new check "Run the tests of the failure paths", required when a change touches data or an integration. Maintainability, flexibility and safety are shown as not evaluated: no honest evidence source exists for them.
- **A test run must come from a test runner.** The Run Tests skill records the command; a run that was not started by a known test runner (for example one that only prints a summary line) does not count as evidence.
- **File types.** A file type the rules do not know counts as code; images, fonts, audio, video, archives and PDFs add no check.
- **More practices per work item.** A work item can select up to five practices (was four), so Risk-based testing is no longer dropped for an authentication change.
- **Chat and voice.** "Why is this project ready?" answers from the stored assessment in English, Hebrew and Arabic with counts and open check titles; new skill Assess Quality Readiness.
- **New practice content.** Task classes for documentation, screens, tests and integrations (documentation and tests count as low risk), the Risk-based testing practice and two new step kinds (a browser scan of the required routes, a release certification for the current code); sources ISO/IEC 25010:2023 and ISO/IEC/IEEE 29119.

### Changed
- Existing project certifications and test runs carry no content fingerprint, so a project is certified again once before its next publish or acceptance.
- A platform release certification is conditionally certified, not certified, when routes failed, the HTTP scan tested nothing or the browser scan did not run.
- A certification with no recorded code state is out of date; it used to count as current.
- Deleting a business removes its practice selections, steps and results with it.
- Defect status, severity and type are checked on entry (422 for a value outside the list).
- A publish approval that was created before this release and carries a typed `security_override_reason` is held back like any other until the owner waives the open check.
- A project whose files cannot be read (or has more than 50,000 files) cannot be ready, and its checks cannot be waived: the waiver would not be tied to any code.

### Fixed
- Platform and customer-project evidence are told apart by a stored kind, so deleting a customer project no longer turns its defects, certification or scans into platform data.
- Assurance rows written without a workspace get the workspace of a single-workspace installation.
- **The morning briefing is tried again when the models cannot be reached.** If the briefing cannot be written at 06:00 UTC (for example both AI providers are unreachable for a few minutes), it is tried twice more, 20 minutes apart, and the "could not be written" message is sent only after the last attempt. A workspace that already has its briefing is not written again.


---

## [v4.100.1] -- 2026-10-29

Repairs to Finance, Contract Intelligence and the legal skills.

### Fixed
- **FinOps budget alerts and the hourly budget check use the recorded costs.** A budget alert compares the month's recorded costs for the budget's provider (a budget on "all" counts every provider) with the limit; the alert no longer shows zero spend.
- **The FinOps waste report and the CFO report are built from recorded costs.** A resource whose latest cost record carries an `idle_days` tag at or above the threshold is listed with that record's cost as the monthly waste, and the savings scan (one opportunity per resource) and cost forecast use the same list. A cost recorded through the API keeps its tags. The CFO report shows each provider's change from the prior month and lists only recorded waste as actions.
- **An approved overdue-receivable follow-up creates a task.** Approving a follow-up on a large overdue invoice creates a high-priority task for the agent that raised it, with the client, invoice and amount. A follow-up that was decided in the last seven days, or whose task is still open, is not requested again.
- **Contracts belong to a business.** A contract can be linked to a business and the Contract Intelligence page can filter by it. A failed analysis leaves the contract unchanged and says so, instead of storing a risk score; a risk score outside 0 to 100 is left empty; text beyond 60,000 characters is analysed up to that limit and the summary says how much was read. Contract text is included in a person's data export and erase.
- **Analyze Budget Variance returns the department budgets** with live spend, percent used and variance, next to the spend reconciliation it already returned.
- **A cost-saving opportunity becomes a cost-reduction objective.** The objective's value strategy follows the opportunity's category instead of always being revenue generation.
- **Savings outcomes use measured amounts.** A cancelled or cheaper subscription is credited with the monthly cost removed over twelve months, a reduced venture budget with the amount removed, and a venture budget that was only spent down is recorded as not achieved, without a saving.
- **Legal skills answer in full and say what they are.** Legal skills have room for a complete document, any skill whose answer reached its length limit says so, and every legal answer ends with the statement that it is an AI-prepared draft for qualified counsel and not legal advice.
- **Practice lessons use the department's lesson domain** for every department, not only Marketing.

### Migrations
- 596 a nullable venture on contracts, and the budget-variance skill's description and output contract. No business rows are inserted.

---

## [v4.100.0] -- 2026-10-28

Professional Intelligence and Human Expert Assurance: ErezAgent now picks a documented professional practice for Engineering, Security and Marketing work, holds back a release until the required evidence exists, measures how each practice works, and lets named experts review work, always decided in the web app. The release also repairs approvals, notifications, departments, learning, privacy and the Engineering and Growth checks, and every API route now follows one response standard.

### Added
- **A practice library with sources.** Engineering (including secure development) has six practices (architecture review with a decision record, threat modeling, secure development, staged rollout, vulnerability handling, incident response) and Marketing has six (founder-led account-based outreach, partner outreach, technical content marketing, positioning and messaging, customer discovery interviews, campaign launch checklist). Each lists the public sources it rests on and how each source may be used.
- **Selection by fixed rules.** When a mission or a task is created, ErezAgent picks the practices that fit by stated rules, and shows the reason, the inputs it used and the inputs it did not have. Agents working on the mission or task receive a short block of the chosen practice; planners receive it as reference data. A model never chooses.
- **Required steps and the owner's waiver.** A practice adds required steps (a decision record, a threat model, a passing test run, a security scan, a rollout plan, an outreach plan, a claims list) as work items of the mission. A step closes only when ErezAgent finds a matching record itself in your workspace (it checks that the record exists, not its quality). Publishing, sending, committing, deploying, a project's acceptance and publishing a project wait while a required step has no evidence, and the message names the step. The owner can waive a step in the web app with a written reason of at least 10 characters; the waiver is recorded and shown on the step.
- **Measured results.** When a finished task is accepted or rejected by an owner or operator, the result is recorded against the practice that guided it. The Practice figures show first-pass acceptance with the number of results behind it, and say "not enough data" below five verified results. A model's own report never counts.
- **Practice packs and learning.** An owner or operator can write a pack for a department, or ask for an AI-generated draft (up to 5 per workspace per day; it needs AI-analysis consent and, in local-only mode, a private model). A draft is labelled, checked on a second provider where one is set up, and changes nothing until the owner approves it. After repeated verified results (at least 8 results from 5 tasks over 2 weeks) the owner may find one proposal in Self-Improvement to prefer or deprioritize a practice; nothing changes until the owner approves it.
- **Experts and expert review.** Settings > Experts and review (owner) registers the people who may review: team members with an account, or named outside people. A review policy per department, venture or project decides when a review is optional, recommended or required; it takes effect only when the owner approves it. ErezAgent prepares a package from its own records, a named person records one of four decisions (approve, approve with conditions, changes required, reject), and conditions become tasks. Decisions are labelled "reviewed by <name>", "self-review", "recorded by the owner on behalf of <name>" or "waived by the owner". A review is a person's judgement, not a certificate, and there is no confidence percentage.
- **A restricted reviewer login.** An outside expert registered with sign-in access gets a one-time invitation link, a password and a required authenticator app. The reviewer sees only the reviews the owner shared, for the access window the owner chose, and only the documents the owner listed, read-only with no download button (what is shown can still be copied); every view is recorded. Sharing needs the owner's approval in the web app, which shows exactly what will be visible. Revoking the login or withdrawing the share ends access at once.
- **Owner-recorded decisions.** When an outside expert answers by e-mail or in person, the owner can record the decision on their behalf, with how and when it was received. It is labelled as recorded by the owner.
- **Practice and review across the product.** Mission cards show the chosen practice, open required steps and the state of any review; Department Evolution has a Practice tab; Growth and Engineering show the practice in force and open reviews; a mission's Tasks button lets the owner run an open agent task and read its result; the mobile app shows the same status without any way to decide a review.
- **Ask in chat or voice.** Executive Office (also in Hebrew and Arabic) answers "what method are we using for this mission", "how well does the practice work" and questions about expert reviews, in at most three sentences with counts and titles only. A request to approve, reject, share or waive is refused with the web-app message. The same three questions work in Telegram, answered for the installation's one workspace as its owner; Telegram has no way to decide a review.
- **GPT-6.1 Terra.** OpenAI's GPT-6.1 Terra (`gpt-6.1-terra`) is available in the model lists with its price ($1 input, $0.05 cached input, $5 output per million tokens, standard tier), its 1.05M context window and the Responses API route it needs for tool calls. Prompts above 272K input tokens are billed by OpenAI at a higher rate, which the cost view does not model.

### Changed
- **An agent with no policy now needs approval for high-risk skills.** For an agent with no saved row in Agent Policies, a skill rated high or critical waits for approval, as with "high risk only"; low and medium skills run as before. Only a saved policy with approval mode "never" lifts this, and Agent Policies says so for an agent with no policy.
- **Targets and prompts are not pre-filled.** New installations start with no protocol targets, no growth budget or health number and no demo trigger counts; Department Evolution shows "Target: not set" with a Set target field for the owner, and a target of 0 is kept as 0. The target value of a new strategic mission starts empty. Built-in agent texts no longer name a person or a fixed revenue target (only where unedited). On upgrade, seeded targets, the growth budget and health number and the demo counts are cleared where unchanged.
- **Approvals and notifications.** Operators and observers see owner-only and web-only approvals only when they are addressed to them. Chat, voice and the mobile app name a web-only approval by its short title and point to the web app, and a client cannot label its own decision as chat, voice or Telegram. On a shared installation, approvals and notices go to the workspace they belong to. A Telegram approval message has buttons only when a button press can decide it, a lapsed medium, high or critical approval raises an attention signal, a gated run whose approval record disappeared closes after an hour, and approval cards show real test results and the most severe findings first.
- **Engineering checks say what they are.** An engineering review is an automated check with the inputs it used, and a project with no evidence is "incomplete", never "approved". Security, tests, performance and release readiness are read from recorded scans, test runs and the certification; the share of test files is labelled "Test Files", not coverage. A check that crashes or never finishes shows as failed with a reason. Skipping a blocked or failed check needs the owner, a per-project switch (off by default) and a reason, and is shown as "Skipped by owner".
- **Scans and certification.** Bandit, pip-audit and the secret scan run in the worker; a scan that did not run is "not tested" with a reason and blocks a project certification. The Security Passport shows each scan's date and a warning when evidence is older than 3 days. A certification records the scanners, the last test run and the code it was issued for, and the version and release milestone move only for a releasable result on changed code. Publishing a project with no, blocked or outdated certification needs a stated reason, and security gates look at the project's own findings only. Product Assurance run buttons are owner-only.
- **Growth publishing.** Publishing a creative task needs it Approved first; the request shows the whole text, channel, campaign and a SHA-256, expires like any approval and is decided only by the owner in the web app. A task is Published only when the post went out, or when the owner confirms a manual release. Campaigns carry optional audience size and claim class. Outreach, quote, renewal and upsell e-mails end with the sender and a signed unsubscribe link, with one-click unsubscribe headers, and the link opens a confirmation button. Growth lessons appear as guidance after two agreeing experiments of the same venture and channel.
- **Learning and trust.** An agent is rated after five verified decisions (was three) and decisions older than 180 days stop counting; dismissed notifications can make an agent "cautious" but never "unreliable". A prompt change is judged on verified decisions before and after, and rolled back by restoring the previous prompt. A generated proposal must list the records it rests on. Lessons are offered only to their own venture and project, and the agent performance snapshot reports the real average quality score and the cost of failed or rejected skill runs. Meta Ads spend read from the ad account is added to a Growth campaign's spend once a day.
- **Privacy and local-only mode.** Local-only mode now covers reasoning: Business Twin analysis, Decision Lab proposals and governance reviews use the local text model, or say that nothing was sent. Revoking AI-analysis consent keeps a saved local-only mode. A venture's memories no longer appear in another venture's prompts, and the semantic cache is keyed by project and off in local-only mode. The second-agent check is an automated check by a different provider where one is set up, named "automated check by <model>" and never called an expert review; when it cannot run, the approval and chat say it has not been independently checked.
- **Voice.** Cloning a voice (with the speaker's agreement) and activating the workspace voice are owner-only, every voice profile change is audited, and a venture's voice no longer replaces the workspace voice. The wake word is off in local-only mode and shows a notice that the browser may send the audio to its speech service. Speech routes allow 60 requests a minute per caller.
- **Departments, doctrine and planning.** Department names match whatever spelling is used, so a department rule applies to all its agents. Delegated, project and mission follow-up turns receive the mission's venture rules, Venture Foundation and Business Twin. A venture rule cannot exceed a company ceiling. Creating a mission needs a measurable value, a malformed AI plan is refused with a reason, and an agent task plan with no usable steps fails with a clear message. Observers see department, doctrine and engineering controls disabled with a reason, and department fields are validated with a reason instead of an error.
- **Missions, tasks and notices.** Agents can close their own tasks with a result and time, the owner can run an agent task from the task, and model-call cost is attributable per task, mission, venture and project. On a shared installation, briefings, digests and connector notices go to their own workspace, and lessons from every department carry their venture and project.
- **One response standard for the API (internal).** Every API handler declares a typed response, request handling stays short, and database access lives in services and repositories; a repository-wide check in CI keeps it that way. Responses keep their fields.
- **Smaller changes.** Ten feature flags that did nothing are gone from the flag list; skill runs left "running" for hours are closed as failed; the Engineering performance check is labelled "Recorded performance test"; the SEO scan's text says it checks the home page only; erasing a data subject also removes research sessions and skill runs about them; the Approvals page can show older decisions; Agent Policy connector boxes keep separate text; voice navigation can open Business Policies and Fleet; the DNS library (dnspython) is updated to 2.9.0 for a published fix.
- **Delete an Autonomous Rule.** The Autonomous Rules page has an owner-only Delete button with a confirmation, and a deleted rule is written to the Audit Log.
- **Emergency stop reaches model calls.** While the kill switch is on, the model gateway refuses every model call except those inside the owner's own chat, command (including voice) or Telegram turn, so agents, scheduled jobs and background analysis cannot spend on models; the owner can still talk to the system.

### Fixed
- **Restoring a database backup.** A backup written by a newer PostgreSQL client tool (the API image ships version 17) restores into the PostgreSQL 16 database: the one header setting that server does not know is left out of the restore.
- Recording an ROI event, creating a security repair proposal and recording a pricing recommendation work for a signed-in user, and a pricing or SLA transition that the state machine refuses answers 409 with its message.
- A second Growth health scan for a department and the SEO history page work, and incident analyze and resolve answer the stored status.
- Outreach drafts from the Sales page create the draft, the approval and the interaction; a malformed lead or company id answers 404; a billing-term conversion with an unknown term answers 422; Customer Success dates are read as dates and an unreadable one answers 422.
- The cross-department snapshot is kept per workspace, and the strategy "AI effectiveness" success rate is the measured share of model calls that succeeded (or "Not available").
- A signed webhook with an unreadable body (SendGrid, DocuSign, Telegram, WhatsApp, Meta) answers 400, and a governance outcome for an unknown event answers 404.
- The Executive Office date fields answer with a message for a malformed date, and an empty date clears it.
- Workflow runs after a wait step use the shared job-queue connection pool.
- Department thresholds, budgets, names and parents are validated with a reason, the Engineering page shows load errors instead of trying to create a department, and a failed Decompose shows an error.
- The autonomy score counts completed actions, agent performance tiers treat Security and Legal agents as support roles, and a support escalation finds its department head inside its own workspace.
- A venture locale change for a venture outside the caller's workspace answers 404 and writes no audit row, a launch-infra key rotation reports "rotated", connector actions carry their venture, and an OAuth callback shows the specific "not configured" text.
- The mobile Missions screen counts every status correctly and shows a failed load.
- Value-opportunity and decision rows no longer carry their internal embedding vectors.

---

## [v4.99.0] -- 2026-10-25

Capability Fulfillment Engine: every capability gap now lists the real ways to close it, and when work genuinely needs an outside person, ErezAgent helps you source it safely, with your approval at every step. The release also tightens approvals, spending, missions, tasks, decisions and the interface.

### Added
- **Ways to close this gap.** Each gap card has a "Ways to close this gap" list: an existing skill or agent, an existing connector, a generated skill or connector, a person on your team, AI with human review, and an outside specialist. The options are ranked by stated rules, the chosen one is shown with the reason, a cost or lead time appears only when it was recorded (otherwise "unknown"), and "Assess again" recomputes the list. A gap shows its venture and project.
- **Compare in Decision Lab.** A gap offers "Compare in Decision Lab", which creates a scenario of its best options (at most four). Quotes and estimates are labelled by how well they are known, and a gap with fewer than two usable options says there is nothing to compare.
- **External sourcing, off by default.** Settings > External sourcing (owner only) holds the switch, a cap per engagement, a monthly cap, a Decision Lab threshold and the number of engagements needed before provider history is shown, with a checklist of what is still missing. An outside specialist is offered as an option only when the switch is on and you marked the gap as needing an outside person (or no internal option can serve it); the gap card has an owner-only "Mark if an outside person is needed" control.
- **External work.** A third tab on Capability Engine holds Engagements, Providers and History. "Source outside help" on a gap (or "New engagement") starts a draft engagement and a brief; you contact the seller yourself, record the seller, quote, due date and order reference (marked owner-reported), and record each delivery. Nothing is sent, ordered or paid for automatically.
- **A brief checked before it can leave.** A brief has typed fields only. "Check the brief" blocks names known to your workspace, e-mail addresses, phone numbers, payment details, secrets and internal addresses and names the field and kind, never the text. An AI suggestion is part of the brief only after you accept it field by field, and files are attached by the owner, shown by name and SHA-256; customer documents and Business Twin sources can never be attached.
- **Three owner-only approvals, on the web app only.** Releasing a brief for sharing (the full text and its SHA-256 are shown and checked again when the text is handed out; ErezAgent itself sends nothing), engaging a provider (provider, price, due date) and releasing a payment (you retype the amount). None can be decided from Telegram, chat or voice. Engaging reserves the money against your caps, each approved payment is recorded in the spend ledger and against the venture, and cancelling returns the unspent reservation.
- **Deliveries and acceptance.** Delivered files are stored apart from customer documents and checked by simple rules; an AI review, if you ask for one, is advisory. Only the owner accepts work or asks for a revision, and accepting releases no payment. A delivery may be a source-code archive, video, audio or design file up to 100 MB; it is stored quarantined, never opened or read by a model, and you download it deliberately.
- **Provider history as counts.** A provider's history shows quoted against final price, due against delivered date, revisions and whether the work was accepted, as plain counts. Below the minimum number of engagements (five by default) it shows "Insufficient data", and it never shows a score or a ranking.
- **Business Policies screen.** A new screen in Strategy & Governance lists every business policy with its versions in plain sentences. The owner edits a policy as a new version, submits it for approval, discards a draft, resets a tripped circuit breaker or asks to retire an active policy; a change applies only when the owner approves it on Approvals. The External sourcing checklist creates the two outside-spending policies as drafts and puts them to you.
- **Outside work across the product.** Mission Control cards have an "Outside work" button and a cancelled mission keeps a live order for your decision instead of cancelling it; the Waiting For entry of an outside order opens its engagement and appears in My Work, and any entry can link to a venture, a project, a team member or an agent. Executive Office and voice answer "what outside work do we have" and "how can we close this gap" for every role and can start a draft brief for an owner or operator after a confirmation. Three new skills (`get-fulfillment-options`, `draft-external-work-brief`, `summarize-external-engagements`) return counts and titles only.
- **Attention items for outside work.** An overdue delivery, an approval or a delivery waiting too long, a cancellation waiting for the owner and an approval that could not be applied each raise their own item, one per engagement. Closing accepted work records one lesson with the revisions, the final price against the quote and the delivery against the due date; an approval that lapses raises its own item.
- **Retry for a failed apply.** An approval that was granted but could not be applied appears under "Approved, not applied" with the reason and an owner-only Retry; the owner also gets an Attention item.
- **Retention for decision data.** Resolved decision records, measured decision outcomes, closed capability gaps and ended engagements without money history are removed three years after their last change, a trust score that was not recomputed for 400 days is removed, and stored files of outside work that no delivery or brief refers to are removed after a day. The first run only reports what it would remove.
- **A workspace directory.** `GET /api/users/directory` lists the active people of your workspace (name and role only) for pickers; it is readable by every workspace role.

### Changed
- **The Capability Gaps tab shows the real statuses.** All eight statuses (Detected, Recommendation pending, Board review, Approved, Acquiring, Monitoring, Resolved, Dismissed) have a label, count as open until resolved or dismissed, and can be resolved or dismissed from the screen. Dismissing asks for a reason and resolving a department gap asks for a note; a refused change is shown in words.
- **Gap changes follow the owner.** Approving, dismissing and resolving a gap, and editing a department protocol, are owner actions that record the owner as approver; operators add notes. Department Evolution has an Approve dialog that ties the gap to a capability, and approving a gap whose capability is still moving through its stages leaves it Acquiring until the capability is approved. A recurring need (a customer message, a re-planned mission, the Board's review) is one gap, and a skill created for a gap is linked back to it.
- **Approvals show the whole message.** An outbound message, connector write or document request is shown in full from the start with its SHA-256, and the sender checks the hash again just before sending. Cards are labelled OWNER ONLY or WEB APP ONLY. Money and contract approvals (invoice void and credit note, billing method change, value-share activation, refunds, spend approvals) can only be decided on the web app.
- **Spending is checked before it happens.** A venture's reserve, daily and monthly caps and the workspace-wide `VENTURE_GLOBAL_MONTHLY_CAP_USD` now stop a spend that would pass them, and an expense can no longer take a wallet below zero. `VENTURE_NEW_SERVER_APPROVAL_REQUIRED` now applies, and a one-time cost above `VENTURE_RECURRING_APPROVAL_THRESHOLD_USD` (10 USD by default) needs approval, like a recurring cost. External spending fails closed: with no cap, or without an active outside-spending business policy, nothing can be reserved.
- **Launch Infra forms.** Owners can add a DNS record or provision a server from Launch Infra. A request that needs approval answers "approval required", shows "Waiting for your approval" with a link, and Continue repeats the request once after you approve.
- **Approval chains run after the last step.** A multi-step chain is decided step by step and its action runs after the final approval. An auto-approve rule no longer decides a chain step, an owner-only approval or an approval pinned to one object, and an auto-approved approval now runs its action. Changes to approval chain templates are recorded in the audit log.
- **Connector writes.** A queued connector action runs once it is approved; a repeat carries one idempotency key; a write whose outcome is unknown is not sent again unless the owner confirms, and one stuck while executing is marked and reported. Operations that move money are shown as critical risk, and verification reads the created item back where the connector supports it (Stripe and Gmail), otherwise it says "dispatch confirmed, not verified".
- **Business policies and autonomous rules.** A policy's allowed actions, blocked actions and "escalate on block" now apply, and the stored fields that had no effect are gone. Autonomous Rules limit unattended runs per day and by cost; beyond the limit a run waits for approval. Registry seeding and outcome verification of execution runs need the owner.
- **Missions and tasks follow clear status rules.** A cancelled mission cannot be resumed or advanced, a completed mission cannot be cancelled, resumed or paused, and a task takes only the statuses todo, in progress, blocked, done, completed and cancelled. A refused change answers with the reason (HTTP 409), an invalid "waiting on" combination answers with a message (HTTP 422), and naming a record of another workspace is refused.
- **Blocked missions in the briefing.** Blocked missions appear in the morning briefing and raise stalled and overdue signals. Creating a mission records an audit row and updates open screens, Business Pulse decisions become tasks owned by the workspace owner (visible in My Work), and finishing one hand-off task closes only its own delegation.
- **Overdue Waiting For items escalate.** An overdue entry is raised on days 1 to 3, then weekly, with a higher urgency from day 7. Several overdue entries, stalled missions or blocked tasks stay visible as separate items, and "what are we waiting on" counts Waiting For entries and waiting tasks.
- **Calibration and trust.** Board calibration shows "Insufficient data (n of 5)" for a role with fewer than five resolved predictions, instead of a rating. A decision outcome within 15% of the expectation counts as a hit and beyond 30% as a miss. Decision Intelligence shows "N verified of M decisions" per agent and lists agents whose decisions are all unverified as unrated, and approval-gated actions that state no benefit also get a decision record.
- **Rolling back returns the capital.** Rolling back a Decision Lab conversion, or abandoning a failed one, returns the capital its commit drew, and converting the same option again reserves it again. Capital amounts are exact to the cent.
- **Voice respects local-only mode.** When AI-analysis consent is granted in local-only mode, voice input and output work only through a local Voicebox service and otherwise answer with a clear message instead of reaching a cloud provider.
- **Inbound files are checked by their content.** Uploads and attachments are validated by their real type: a ZIP is no longer accepted as a Word document, and Office files with macros, executable parts or remote templates, PDFs with scripts, launch actions or embedded files, encrypted PDFs, truncated or corrupt images and images with appended data are refused with a plain message. Logo, avatar and billing-report uploads use the same check. ErezAgent has no malware scanner.
- **Erasing a person covers more.** Erasing a person now also rewrites their social conversations and messages, their notification recipient, the recipient list of sent e-mails, their e-mail or phone inside chat and agent-discussion text, the devices activated under their licenses and the push-alert phones of a removed account. The data export carries the same tables.
- **Readability and navigation.** Dim text across the interface, including inactive tab labels and zero counts, was brightened to meet WCAG AA contrast and a permanent test checks it (placeholders, disabled controls, icons and colours held in shared status tables are not measured), the Capability Registry and Value Intelligence use the interface colours, the sidebar highlights the right item where two entries share a path, and a standalone task in My Work is a plain row. Owner-only buttons are shown disabled with "Owner role required" instead of failing after the click.
- **Model routing.** Reviews and generators that named a fixed model now use the model your routing policy selects, falling back to the previous model where no policy exists.
- **Approval records and the execution audit log are protected at the database level.** A decided approval cannot be changed, and the application cannot empty either table.

### Fixed
- Capability reviews always end, and runs a stopped worker left open are closed after three hours. An unrecognised improvement-proposal type goes to a person instead of being marked applied, and "Reconnect" proposals are raised once per connected provider.
- A deployed capability that nobody has checked is health-checked when the worker starts. Activating a connector closes the gaps waiting for it, and recommended tools no longer list features the product already ships.
- The Capability Registry tab and Value Intelligence charts now render their intended colours; empty filters are no longer sent as the word "undefined".
- The objective capability-gap confirmation is recognised by a code, so a change of wording cannot hide it.
- Support hand-offs without a mission now close, and the "blocked by overdue work" item names the task and the person.
- Trust rows count all decisions of a category, not only the verified ones.
- A brief or an engagement form keeps what you are typing when the record is refreshed and says which fields changed elsewhere; attaching or removing a brief file waits until your unsaved changes are saved. Clearing a budget, deadline or choice now clears it, and the deliverable quantity can be emptied and retyped.
- The progress line of a cancelled or rejected engagement shows only the steps its record proves. A link to a decided approval highlights it, a retirement waiting for the owner is found on any page of the policy overview, and My Work shows "Loading" from the first moment.
- The capability gap list refreshes when a gap is raised or changes status. The External work views are navigation buttons with a current marker, focus moves into an opened engagement and back, and the approval details use a proper description list.
- Settings hints for the spending caps and the Decision Lab threshold say exactly what an empty value means.
- A payment request can be taken back while it waits for the owner or after it could not be applied; repeating a request returns the first one, two payments approved at the same moment cannot spend more than was reserved, and a payment the budget refuses is closed with the reason while the order keeps its status. Only the owner enters the USD value of a price in another currency, and changing the price or the currency clears it. The engagement approval also covers the provider's name, platform and contact details, so changing them before the decision stops it. When an attachment is a PDF or Office file that names an author, company or manager, the owner ticks a box to share it with the file; pictures are re-saved without camera, time and place.
- A chat or voice turn cannot decide an approval that is decided only on the web (money, contract and sharing a brief), whatever the request says; a message, e-mail or push about such an approval points to the Approvals screen instead of repeating its text.
- When a brief changed after it was approved, copying its text or downloading a file says so and asks you to edit the brief and ask for approval again. The brief check also catches spelled-out or bracketed e-mail addresses, disguised phone numbers, birth dates and street addresses, and the text inside attached documents is checked each time.
- A mission with an unfinished outside order cannot be deleted (finish or cancel the order, or cancel the mission), and the review task of a live order cannot be cancelled or deleted by a plain task edit. The review task has no due date until the work is delivered, so a late provider does not turn the mission blocked, and an overdue order raises one item.
- You are told about a brief or engagement approval about four hours before it lapses. A cancelled or rejected order returns its gap to Approved, declining a cancellation returns the order to where it was, and assessing a gap again keeps what was already started for it.
- Erasing a seller also clears the name from the order's Waiting For entry, review task, delivery step and the delivery's file name, and the order reference is stored as a hash that cannot be found again by guessing.

### Upgrade
- **Automatic.** Migrations 575 to 581 run on start and are additive. They add scope columns to capability gaps, approval and spending safeguards, links between Waiting For entries and ventures, a capital ledger, six tables for outside work (providers, engagements, briefs, deliverables, the spend ledger and settings), the three new skills with their grants and a final tidy-up of the outside-work tables (581). Nothing is inserted on a new installation, and no environment variable or installer step is new.
- **Outside sourcing starts off.** To use it, an owner switches it on in Settings > External sourcing, sets a spending cap and a Decision Lab threshold, and approves two business policies (`engage_external_provider` and `release_external_payment`) from the checklist; until then no engagement can be approved or paid. Without a threshold every engagement needs a committed Decision Lab comparison first.
- **New owner-only controls.** Gap status changes and approval, external-justification marking, department gap approve, dismiss and resolve, protocol edits, retry of a failed apply, execution registry seeding and outcome verification, accepting outside work and every outside-work approval.
- **Gap dismissal and retention.** Dismissing a gap asks for a reason. The new retention rules only report for the first seven days and delete nothing during that time.
- **Voice.** An installation in local-only mode needs a local Voicebox service (`VOICEBOX_API_URL` inside your own network) for voice; otherwise voice answers with a message asking for a local provider.
- **File validation limits.** Documents up to 25 MB are checked by content; a delivered archive, video, audio or design file may be up to 100 MB and is stored quarantined. An archive may hold at most 10,000 entries, 250 MB per entry and 500 MB in total, with no unsafe paths and a bounded compression ratio.
- **Spending fails closed.** Without a per-engagement or monthly cap, or without an active outside-spending policy, no outside spending is possible. A connector write left in the executing state is marked as an unknown outcome and shown as an Attention item, and review runs left open by earlier releases are closed on the first hourly run.
- **Worker.** Three new background jobs run: the engagement sensor (minutes 26 and 56), the stuck connector-action recovery (every 10 minutes) and the review-run reaper (hourly); the worker has 164 cron jobs.

---

## [v4.98.0] -- 2026-10-23

Notes come in by upload, not through a connection to a desktop notes application, and the vault carries neutral names.

### Added
- **Import a notes folder.** Memory > Document Ingestion > Notes folder (.zip): zip a folder of Markdown notes, for example your Obsidian vault, and upload it. Every note becomes a note in your part of the vault (folder structure kept) and a searchable memory; notes in a folder named Personal (at any depth) stay private; images and other attachments are ignored; uploading the same folder again adds new notes, updates changed ones and leaves unchanged ones alone. The archive is checked before anything is written (size limits, no paths outside the folder, no symbolic links), and the text agents read is masked like every other owner document.
- **Download your notes.** The same card downloads the notes in your part of the vault as one zip (customer documents and Business Twin sources are never included).

### Changed
- **The vault has neutral names.** It is the application's own file store; the container path is `/vault` (volume `vaultdata` and the Helm volume claim keep their names), the setting is `VAULT_PATH`, the routes are `/api/vault/*`, the notes table is `vault_notes`, and the Memory page labels say Vault. The three note skills are `create-vault-note`, `read-vault-notes` and `write-vault-note`; they work on the vault itself, so agents and the Executive Office can save and find notes on any install. Knowledge Center's button is Save to vault.
- **Deleting a vault file also removes its entry in the notes list.**
- **The installer wizard has eight steps.** The Obsidian step is gone from the web installer, `install.ps1`, `install.sh` and `setup.py`; the connector count is 38 and the cron job count 161.

### Removed
- The Obsidian connector, its sync job, Sync Now, Save to Obsidian, the `OBSIDIAN_*` settings and `POST /api/obsidian/sync`.

### Upgrade
- Automatic. Notes, memories and files are kept, and agent grants move to the renamed skills. Old `.env` lines for the removed settings are ignored and can be deleted. A development setup that bind-mounts the old vault folder renames that folder to `vault/`.

---

## [v4.97.1] -- 2026-10-23

Decision Lab figures read in one style, and the tracing libraries are updated after a security advisory. No migration.

### Fixed
- **Small readability fixes across the screens.** Light-blue button text (such as Evaluate and Run sensitivity) and the empty-state messages in the right-hand panel and the Workforce page were too faint and are now clearly readable. The Decision Lab drivers table shows the collector's name instead of its internal key, splits the role into a name and a smaller "higher is better" line, and keeps the "Stress tags" heading on one line. The "All screens" button in the sidebar no longer wraps.
- **Decision Lab amounts are written in one style.** A negative amount showed its minus sign after the dollar sign ("$-2400"), a range could mix whole and abbreviated figures ("$6000 to $27.0K"), and rounding noise could print as "$5700.00". Amounts of a thousand or more are now whole numbers with separators ("$6,000 to $27,000 (mid $19,200)"), a negative amount reads "-$2,400", and only millions are abbreviated. The screen, the option cards, the baseline, the drivers table, the sensitivity and watch tables and the chat and voice answers use the same rules, and a range with cents shows two decimals on every figure (`$35.00 / $40.00 / $50.50`), never `$82` next to `$37.50`.
- **The Evaluation reads cleanly.** The main result is no longer printed a second time in the list of the option's other results, which now has its own heading ("Other results (not ranked)"); a result that cannot be estimated no longer carries an evidence label and says what it needs in plain words (`needs a value for "Months to replace"`); the evidence labels no longer start with a stray letter; and the flip points of the sensitivity list share one decimal style.
- **Sensitivity and stress read as plain statements.** A flip point now reads "Below $82.00, Take another retainer client becomes the preferred option" (it used to say that the preferred option "changes below $82.00", which sat awkwardly under a different preferred option); a stress result names its shock once instead of on every line; the drivers table shows the unit after a range ("50 / 60 / 70 hours"); and the time an evaluation was computed or a baseline captured includes its time zone, because the header clock is UTC.
- **The Evaluation lists the best option first.** Options were listed in the order they were entered, so "Rank 2" could appear above "Rank 1"; an option that cannot be ranked follows the ranked ones.
- **The coverage line and the note under the options say what they count.** "100% of inputs have a value" read as contradicting a result that could not be estimated. It now says "of the main result's inputs", and the note under the options says that the main result has every input it needs when another result still needs one.

### Security
- **Tracing libraries updated.** The API's OpenTelemetry packages move from 1.29.0 to 1.45.1 (the instrumentation packages from 0.50b0 to 0.66b1) and the worker's API package to 1.45.1, after the dependency scan reported CVE-2026-114603 in `opentelemetry-api`. Tracing works as before and needs no setting changes.

### Documentation
- The Decision Lab figure style is described in the UI guide.
- Upgrading: no migration and no installer change. The API and worker images are rebuilt with the updated libraries.

## [v4.97.0] -- 2026-10-22

Decision Lab: test an important decision before committing to it. Alternatives are modelled from the same frozen baseline of your own data, with every input labelled by how well it is known; the Executive Board challenges them, you approve one, and ErezAgent turns it into an objective, mission and tasks and then compares what happened with what was expected.

### Added
- **Decision Lab** (Objective Center, the Scenarios tab, reached at `/objectives?tab=decision-lab`). For a scenario of 2 to 4 options you capture a **baseline** (a frozen, hashed copy of the observed state: revenue, pipeline, customers, AI spend, capital headroom and objective metrics, for the venture or the whole workspace) and build a **driver model**: inputs with a low, mid and high value, and formulas over them. Every driver shows its evidence class (observed, verified, external evidence, assumption, inferred or unknown) and its source. A value nobody has stays unknown, and anything computed from it says "cannot be estimated" and names what is missing.
- **Evaluation, sensitivity and stress tests.** Outputs per option as ranges with a confidence label, a ranking, the inputs that would flip the decision and the value at which they flip, and stress tests (revenue drop, cost increase, demand spike, churn, resource loss, loss of the largest customer). Nothing is written to production data. A model may propose the structure of the drivers (names, units, formulas, which measurement could supply each); it never supplies a value, and it is used only when AI analysis is allowed. Sensitivity runs on large models are limited (40 ranged inputs, 1500 evaluations, 8 seconds) and answer with a clear message instead of slowing the server. When a result uses the same input with a range more than once, the Evaluation view says its range may be wider than necessary.
- **Board and commit.** The Executive Board reasons over the computed figures only and its result now shows degraded runs, evidence requests and abstentions. The commit review is owner-only and pinned to the state it was requested for; a change afterwards makes it stale, and an option whose main output cannot be estimated needs an explicit acknowledgement. A Board run that finishes after the scenario was edited is refused instead of overwriting the edit.
- **Conversion into work.** An approved option can be turned into an objective with measurable success metrics, a mission and tasks with human or AI owners, through one more owner approval, with each step recorded so it can be rolled back by a second approval. The plan can still be corrected after the commit until a conversion is waiting or applied, and repeating the request after a failure replaces the failed conversion.
- **Expected versus actual.** Each converted option creates watches (a metric, an expected value and a date). A daily job measures them the same way they were measured at the start, records the outcome, supports or refutes the linked assumptions and updates executive calibration; a metric that cannot be measured is reported as such. A metric drifting the wrong way raises one attention signal.
- **Chat and voice.** "What is the status of my decision?", "what if revenue drops 30%?" (computed in memory, nothing stored) and "start a decision about ..." (a draft only). Committing and converting stay approval cards.
- Two skills (`propose-scenario-drivers`, `stress-test-scenario`), migrations 572 and 573, one more scheduled job (162 in total).

### Changed
- **One assumption table.** Assumptions of a scenario now live in the Assumption Ledger (`decision_assumptions`) with their evidence class; `scenario_assumptions` is gone and its rows were copied across with the same ids. Only the chosen option's assumptions move when an outcome is recorded.
- **The scenario routes are stricter.** Writing needs the owner or operator role, `created_by` is the signed-in user, a committed or pending scenario can no longer be edited, an edit to a reviewed scenario returns it to draft, foreign objective, desired-outcome and capital-plan ids are refused, and the Compare view no longer re-evaluates (it used to change data on every load).
- **The commit approval** is owner-only and pinned, so it is decided in the web app (not from Telegram); the commit, the status changes and the capital draw happen in one transaction and a failure is reported instead of swallowed.
- Mission cancellation also cancels the mission's open tasks, steps and plans and writes an audit entry.
- pypdf 6.21.2 (advisory reported by the scheduled scan).

### Fixed
- The skill invoke route now returns the reason a run failed, so the commit review can say why it was refused.
- The revenue snapshot matched a deal to a venture only through its campaign; a deal with its own venture and no campaign was left out.
- Calibration no longer keeps stale scores for roles without predictions, and reading the health metrics no longer writes.
- A model's confidence for a grounded assumption is kept between 0 and 1; a missing one is no longer stored as 0.
- A non-UUID id on the scenario and assumption routes answers 404 instead of 500.
- A decision plan whose default target date falls in December can be read, saved and requested like any other.
- The approval for converting a decision into work now shows the mission's budget and target value, each task's owner and each watch's expected value, date, tolerance and direction.
- An expected-versus-actual check that could not be written to the Assumption Ledger is retried by the next daily pass, and a watch that falls due while its conversion is still being applied waits for the Board decision to be attached.
- The scenario's conversion data shows only the fields the interface uses.
- A commit review that goes through a multi-step approval chain now commits only when the last step is approved.
- Editing a driver's label or note no longer confirms a collector a model chose for it; confirming is its own action. Renaming a driver a model proposed no longer turns it into one you typed.
- A decision converted again after an earlier rollback shows its own status and a Roll back button, without the old rollback.
- The Decision Lab view returns assumptions and watches with the same fields as their own endpoints (no workspace id), and its conversion is the latest conversion into work, never a rollback request.
- An early warning on a watch is raised only for a conversion that has been fully applied; the watches of a rolled-back or replaced conversion are cancelled.
- An expected-versus-actual result that keeps failing no longer holds up the others on later days, a watch whose Board decision was deleted is released, lessons for assumptions changed by an interrupted attempt are still recorded, and one decision that cannot be settled no longer stops the rest.
- The approval text for a conversion lists at most 10 metrics and always says when it was shortened.
- The data-policy notes for the Decision Lab tables now say that names, questions and notes are free text and quote the real retention limits.
- A link to a decision opens it even when the list refreshes while it loads.
- Stress-test parameters are validated (only `pct`, a finite number within the shock's bounds) and only the checked value is stored.
- A scenario keeps its latest 25 evaluation and 25 sensitivity runs, 10 stress runs per shock and 10 baselines; older ones are removed when a new one is stored.
- A new Board review of a scenario replaces the assumptions the previous review wrote (not evidence you gathered or assumptions you stated), and a review of a scenario edited at any point while it ran stores nothing and leaves the previous review in place.
- The scenario skills reached through the MCP gateway need the user who issued the credential to still be an active owner or operator to store anything.
- A scenario with no workspace answers 404 instead of failing.
- Downgrading migration 572 leaves each scenario assumption in one table, and upgrading again restores it.
- A request that fails validation and carries NaN or Infinity as a number now answers 422 instead of 500.
- The Strategic Lessons of assumptions settled by a finished decision are written by the next daily pass if the first attempt failed after the settlement.
- After a conversion is rejected, expires or is rolled back, the Decision Lab shows the plan and a **Request conversion again** button.
- A model-suggested collector is confirmed with its own **Confirm mapping** button, which shows what the collector measures and how well it is known.
- Switching between scenarios in the Decision Lab no longer lets a slow answer for the previous one replace the one on screen; names and notes in Hebrew or mixed text display in the right direction.

### Documentation
- Updates to the guides.
- Upgrading: migrations 572 and 573 run with the API on start. 572 moves scenario assumptions into the ledger and adds the Decision Lab tables; nothing else is changed.

---

## [v4.96.0] -- 2026-10-21

Approval Rules (the auto-approve rules) get a screen and a chat and voice answer, Agent Policies' approval mode now does what it says, a budget cap proposed for an underperforming agent carries a real number, model-routing savings are measured, security warnings appear on the approval they concern, capabilities follow their stage rules with a weekly health review, blocked missions are visible, and the documentation was checked against the code.

### Added
- **Approval Rules screen.** Settings for the owner: list, create, edit, switch on or off and delete the rules that approve a gated action automatically up to a chosen risk level (never Critical), for one action type or one agent. A rule only applies to actions that are already gated. Open it from the sidebar (Strategy & Governance) or from the Approvals page.
- **Ask the Executive Office which approvals happen automatically.** A new read intent, `approval_rules_summary` ("what do I auto-approve?", also in Hebrew; chat or voice), lists the rules in plain language. Only the owner sees the rules; there is no way to create one by chat.
- **Routing savings.** When a task-type routing policy sends a call to a cheaper model than the one asked for, the saving (estimated from token usage and list prices) is stored with the call and counted in Value Intelligence: totals, daily series, projection, agent ranking and the Model Routing card with its "Calls Rerouted" rate.
- **Capability stage rules and a weekly review.** A capability moves from stage to stage only when the stage's condition holds (a score of 60 or more, a recorded Board recommendation, the owner's approval, a configured integration, a healthy check, written ROI notes); a refused step answers 409 with the reasons. The owner can return a capability to discovery with a reason. A weekly job (Sundays 05:30 UTC) re-checks capabilities in validation or review and raises one attention signal when one turns unhealthy.
- **Generated API route index.** `docs/API_ROUTE_INDEX.md` lists every route with its method, path, module and required access, and a documentation check fails when it falls out of date.

### Changed
- **Agent Policies' approval mode now has an effect.** `high_risk_only` (the default) holds every skill rated high or critical for approval; `always` also holds the skills the policy governs; `never` adds no approval of its own. It only adds approvals and never removes one a skill, an agent restriction or the cost threshold already requires. An unknown value is refused when saved.
- **Security warnings reach the approval.** For a gated run, the stale-high-CVE, low-security-score and open-Bandit-finding warnings appear as a "Security advisory" block on the approval, a stale-CVE warning raises its risk one step, and a low score creates a CISO review task. Blocking gates are unchanged.
- **Approval Rules are stricter.** Saving a rule checks the risk level and the agent belongs to the workspace, clearing the action type or agent now works, and matching a rule is limited to the approval's own workspace.
- **Mission Control lists blocked missions** in their own group with Resume and Cancel, and the overdue-task scan returns a mission it blocked to active once the task is resolved.
- **Cost Intelligence and the department views count routing savings.** The Intelligence Economy page has a Model Routing line, the savings totals, trends and rates add routing to cache savings, and each agent profile carries its routing savings.
- **`GITHUB_TOKEN` is a permitted capability key.** A capability such as the GitHub MCP server can name it; it must be set before the capability moves past the acquisition stage.
- **The daily and monthly AI budget settings are gone.** `DAILY_AI_BUDGET_USD` and `MONTHLY_AI_BUDGET_USD` were written by the installers but not read by anything; budgets are set in Settings -> Budget and per agent. An older `.env` that still carries them is unaffected.

### Fixed
- **The morning briefing and the overnight digest arrived cut off on Telegram.** The briefing was shortened to 800 characters and the digest to 600 before sending. Telegram takes up to 4096 characters, so a long message is now sent whole, as several parts in order when needed; e-mail was never shortened.
- **The overnight digest counted the platform's own plumbing as agent work.** "35 agent executions ran" was embeddings, the semantic cache, web search for the briefing, and the briefing and digest calls themselves. The digest and the dashboard's "agent actions" now count only calls an agent made, so a quiet night reads as quiet.
- **The scheduled security-scan alert said little and linked to a page that opened as "not found".** The repository is private, so the run link needs a GitHub sign-in. The alert now lists the failed checks and what was found (for example the packages pip-audit flagged) and says to sign in first. The finding that triggered it, Pillow 12.3.0, is fixed by moving to Pillow 13.0.0.
- **A proposed budget cap could not be applied.** The cap for an underperforming agent now carries the new daily token budget (half of the current one) and is skipped for an agent with no budget; rows already waiting are applied from their percentage.
- **Capability stage could be changed without its rules.** Editing a capability can no longer change its stage, and approving is only possible at the approval stage.
- **The list of a capability's evaluations** is no longer returned for a capability the caller cannot see.

### Documentation
- The frontend tests in CI run as three parallel shards whose coverage is merged and checked against the same floor. The backend tests run as eight parallel shards (was four), with the pip cache on, a test database that skips disk flushes and a lighter coverage tracer, to shorten the run.
- The design documents, guides and READMEs were checked against the code: agent, skill, connector and cron counts, approval wording (what gates an action), autonomy tiers, schedules in the solution guides, the image list in NOTICE, the license key-rotation notes and section references. Markdown is plain ASCII, and two new checks keep the cron count and the character set from drifting.
- Upgrading: migration 571 adds one column to `model_calls` and runs with the API on start.

---

## [v4.95.4] -- 2026-10-20

The morning briefing no longer comes back as "generation failed" on some days and says which venture is new and what to do next, the Executive Office can tell you what is left to set up for a venture, failed connector reads are no longer mistaken for empty ones, new workspaces start with the Investment Manager Agent on, records that had lost their workspace are given back to it, approvals' notification rows keep their workspace, and the audit log no longer fills with the web server's routine certificate-check refusals.

### Fixed
- **The morning briefing sometimes read "Morning briefing generation failed."** The briefing is written by Claude Haiku 5.5, which thinks before it answers, and that thinking counts against the call's output limit. On some days the thinking used the whole limit and no text came back, and that sentence was stored, e-mailed and sent to Telegram. Thinking is now switched off for Haiku 5.5 (no part of ErezAgent asks for it, and earlier Haiku models did not do it), the briefing's own limit is doubled to 2,048 tokens, and a cut-off or empty answer is written to the log.

- **A briefing that could not be written is announced, not sent as a briefing.** If the model returns nothing, the briefing is asked for once more. If that also fails, an earlier briefing from the same day is kept instead of being replaced by the failure sentence, and a short message ("could not be written, open Executive Office and press Regenerate") goes to your e-mail and Telegram. The same message is sent if the job itself stops with an error.
- **A model that spends its whole limit thinking no longer returns nothing.** Sonnet 5.5, Opus 5.5 and Fable 5.1 also think before they answer, and their reasoning is kept. If a call's whole output limit goes on thinking and no text comes back, it is made once more with a larger limit.
- **A failed read from a connector is no longer reported as an empty result.** The generic connectors in the catalog, Leon, Weather and the connectors that cannot be read (HubSpot, Pipedrive, Rapyd, Salesforce, Pelecard) used to return an empty list when the read failed, was rejected or does not exist, which looks the same as "read it and found nothing". They now return the same error item the social connectors use, so read-back checks after an action treat a failed read as inconclusive instead of as "the action did not take effect". The morning briefing leaves a failed weather or crypto read out instead of narrating it.
- **The audit entry for a created venture carries its workspace.** When a venture was created without the request's tenant setting (for example with the static API key), its audit entry was stored with no tenant. The route now passes the tenant it already knows.

### Added
- **The briefing says which venture is new and how far its setup is.** A venture launched in the last week, or whose required setup is not finished, is listed in the briefing with its progress ("2 of 6 required steps done") and the single next step, using the same checklist as the venture card. The Executive Office shows it as a "Finish setting up ..." recommendation that opens Ventures. Stopped and archived ventures are left out, and a finished venture drops off a week after it launched.
- **Ask the Executive Office what is left to set up.** A new read intent, `venture_next_steps_summary` ("what is left to set up", "what should I do next for this venture", and the same in Hebrew; by chat or voice; any role), answers with the venture's progress ("2 of 6 required steps done"), the next step and a button to where it is done. It reads the same checklist as the venture card and the briefing.
- **The Investment Manager Agent is on for new workspaces**. It shipped switched off, so a new install had 40 of its 41 specialised agents on. Existing workspaces keep the switch they have.
- **Records that lost their workspace are given back to it**. Some records written by background jobs, the static API key or a connection with a stale setting were stored without a workspace, and a workspace is shown only its own rows, so a few approvals, executions, notifications, audit entries and snapshots were stored but not visible in the app. On an installation with exactly one workspace they now belong to it. Shared catalogs (agents, skills, AI resources, record-type templates) are not touched, a denied request with no identity stays unattributed, and nothing changes on an installation with more than one workspace. The change is not reversed on downgrade.
- **The audit log no longer fills with certificate-check refusals.** The web server asks `/api/domains/tls-ask` whether it may get a certificate for each hostname that reaches it, and "no" is the normal answer for a name nobody has claimed; about 175 such answers a day were written to the audit log with no actor and no workspace. The refusal is unchanged, it is just not recorded as an access denial. Every other denied request is still audited.
- **An approval's notification history shows in its workspace.** The notification rows for an approval created while no workspace was set on the session (the readiness check at start-up) were stored without a workspace and did not show in the notification history. They now take the workspace of the approval they announce.

---

## [v4.95.3] -- 2026-10-19

A new venture now tells its owner what to do next and where to do it, its spending limits can be edited from the Ventures page, a venture's customer pages (support, booking, documents, name, logo, own address) are set up in one guided panel with readable links, and the venture card and dropdown lists are easier to read.

### Added
- **"What to do next" on every venture card.** A draft, active or paused venture shows a short checklist with a progress bar ("2 of 6 done"): start the venture, describe what it is (its foundation), say where it lives (its address), connect how it gets paid, set a monthly spending limit, and give it a goal. The first open step is shown with the reason it matters and one button that goes where it can be done (Activate, Open Foundation, Edit venture, Open Connector Center, Set limits, State a goal); **Show all steps** lists the rest, and inviting your team is offered as an optional seventh. Each step is a real check on this venture's data (`GET /api/ventures/{id}/next-steps`, any signed-in user of the workspace, read-only), so a step turns done as soon as the thing exists (the payment step counts only a connected Stripe, PayPal, Rapyd or Pelecard account, not a disconnected one). Buttons that change things are owner-only, as they already were. A shut-down or archived venture shows none.
- **Edit spending limits.** The **Limits** button on the card and **Edit limits** on the Wallets tab (owner) open an editor for the monthly and daily limit, the reserve, advertising spend, automatic shut-down and shared infrastructure. An empty limit means no limit, the daily limit cannot be higher than the monthly one, only what changed is sent, and each change is audited with the old and new values. The Wallets tab now also shows the daily limit, the reserve and the automatic shut-down setting.

- **Customer pages: one guided panel.** The **Customer pages** button on a venture card (it was **Support**) replaces the old Support form. It lists the venture's support page, booking page, document collection page and customer records, each with its readable address, Copy and Open buttons and what is missing (for example "add a meeting type customers can book", "set the days and hours you are free"), with buttons to the Appointments page and Business Records with the venture selected and to the CRM. Below it: the name, logo and colour customers see, **Your own web address** (three plain steps, with `support.<your website>` and `book.<your website>` suggested), and the optional website widget. `GET /api/ventures/{id}/customer-pages` reads the real state of all of it (any signed-in user; nothing is written). The Appointments page links to it and shows the readable booking address, and the next-steps checklist gains an optional "Set up your customer pages" step.
- **Readable links.** Customer pages use the venture's slug (`/support/aquasync`, `/book/aquasync`, `/document-portal/aquasync`, `/record/aquasync/<id>`) instead of its internal id. The pages resolve the name through the new public `GET /api/public/venture-ref/{ref}` and then use the same customer-page APIs as before. A slug shaped like an id is refused.
- **Upload a logo.** The owner can upload a PNG, JPEG or WebP (up to 1 MB; transparency is kept, including in indexed images); it is checked, shrunk to at most 512 px, re-encoded to PNG and kept with the venture (migration 568, `venture_brand_logos`, row-level security), then served to the customer pages at `/api/support/{venture_id}/logo`. A pasted https address still works (and replaces an uploaded logo), and an empty branding field now clears it (before, a cleared field was ignored). The customer-pages overview counts a workspace-wide availability window for the booking page, as the booking check itself does, and the name lookup is reachable on a venture's own domain.
- **Ask the Executive Office.** A new read intent, `customer_pages_summary` ("what is my booking link", "how do customers contact us", "where do I set up appointments", and the same in Hebrew; by chat or voice; any role), answers with the venture's addresses, what is not live yet and buttons to the setup panel and the Appointments page. `/ventures?pages=<id>` opens a venture's panel directly.

### Changed
- **The header shows today's date.** Next to the clock in the top bar, the day of the week and date (for example "Mon, Oct 19") are shown in your own timezone, so a long-running session shows the right day across midnight; the tooltip has the full date and the timezone name.
- **The customer pages look professional.** The support page (and the booking, document and record pages that share its design) has a new look: a coloured header band in the venture's own colour with its logo (or the first letter of its name), name and "Customer support", a larger card overlapping it, three short points under the heading ("Describe what happened", "Follow your request and our replies on this page", "Your request is visible only to you and our team"), taller fields with a clear focus ring, a button in the venture's colour, refined message bubbles in the case view, and a layout that works on a phone, in dark mode and with reduced motion. The text on the venture's colour is chosen to stay readable (white on a dark colour, dark on a light one), and links keep enough contrast on a light colour. The page uses the system font: nothing is loaded from a third party when a customer opens it.
- **A stopped venture switches off all its customer pages.** The document page and the customer-record page of a shut-down or archived venture now answer 404 (the support and booking pages already did), so a customer holding an older checklist or record link can no longer upload to or read from a stopped venture until it is reopened. A customer who opens any customer-page address that leads nowhere (an out-of-date link, or a closed venture) now sees a neutral "This page isn't available" page that does not say whether the venture exists or why; the Customer pages panel tells the owner that a stopped venture's pages are off and how to switch them back on (reopen it).
- **Branding and its e-mail address are checked, and owner-only.** `PATCH /api/ventures/{id}/support-settings` now needs the owner role (it was open to operators), refuses fields it does not know, a colour that is not a hex value, a name over 80 characters or with control characters and an e-mail address that does not look like one, and answers 404 without an audit entry for a venture of another workspace. The settings read states the workspace in its query.
- **The manual "Level 3" custom domain is removed.** `POST /api/ventures/{id}/support-settings/custom-domain` needed someone to edit the server's Caddyfile by hand and replaced the venture's website domain, which is why the Support screen showed the website address as the portal's custom domain. The way to give a venture's pages their own address is **Your own web address** (claim the name, add two DNS records, press Verify now), which needs no hand edit and does not touch the website domain.
- **A readable venture card.** The card is laid out in rows that wrap (name and Edit, status actions, lifecycle and tags, next steps, shortcuts, address, figures), so nothing sits outside it on a narrow screen, and the buttons and labels use brighter text on a clearer background.
- **Dropdown lists are readable.** The list of every drop-down in the app (for example Market in the venture editor) now follows the dark theme; before, the opened list was white and its text showed only under the pointer.
- **Payment provider is labelled as a name.** In the venture editor the field now says it is a label shown on the card and does not connect anything; the payment account itself is added in the Connector Center, for this venture or for the whole company. The editor's text is larger and each field with a hint explains itself.
- **The database enforces daily <= monthly.** Migration 567 adds a check to `venture_wallets`, so a daily limit above the monthly one is refused even if two edits arrive at the same moment (either limit may still be empty). A wallet that already broke the rule has its daily limit lowered to the monthly one, which already stopped spending first, so the effective limit does not change. Creating a venture applies the same rule, and its budget and limits must be zero or more.
- **Wallet limits answer clearly.** `PATCH /api/ventures/{id}/wallet` changes only the fields sent, clears a limit sent as `null`, refuses a negative amount, an amount above 9,999,999,999.99 or a daily limit above the monthly one (checked only when a limit is changed) with 422, makes no audit entry for a request that changes nothing, locks the wallet while it checks and writes, answers 404 for a venture outside the workspace, and audits the old and new values.

---

## [v4.95.2] -- 2026-10-18

A venture can be edited, paused, shut down, archived, reopened and deleted from its card, and the website-lead alerts and reminder are tightened. No migration.

### Added
- **Edit a venture.** Each venture card has an **Edit** button (owner) for the name, slug, business language, description, domain, public URL, hosting, DNS, payment, e-mail and analytics providers and the market, through the new `PATCH /api/ventures/{id}`. A domain is a bare host name (a non-ASCII name is stored in its punycode form), a public URL is an `https://` address with a domain name, a slug uses letters, digits, `.`, `_` and `-`, a language is a tag such as `en`, `he` or `es-MX`, two ventures of one workspace cannot share a domain, an emptied field is cleared, an edit that changes nothing is not audited, and every real change is audited with the old and new values. Saving a domain sets up no DNS or hosting. A slug that another venture uses is refused (without saying whose). A venture that has deployments keeps its name, because a deployment's folder, container and default domain are made from it. When the venture the website uses gets a new slug, the `public_site.venture_slug` setting follows, so new website leads are still tagged to it. Each change is audited as `venture.updated`, `venture.activated`, `venture.paused`, `venture.resumed`, `venture.shutdown`, `venture.archived`, `venture.reopened` or `venture.deleted`.
- **Pause, Resume, Shut down, Archive, Reopen and Delete on the card.** An active venture has **Pause** (owner or operator), a paused one **Resume**, and a draft, active or paused one **Shut down** (owner, after a confirmation). A draft or shut-down venture can be **archived** (hidden from the lists, nothing deleted; **Show archived** brings it back into view), a shut-down or archived one can be **reopened** as a draft (it takes a plan slot again, so the plan limit is checked), and a draft, shut-down or archived venture that owns no data can be **deleted**. A venture that has data (leads, customers, missions, money, documents, or rules written for it) is refused with the list of what it holds; archive it instead. Deleting also removes the venture's links in the organisation graph and keeps the audit trail. **Show archived** is local to the Ventures tab, so the sidebar and every picker never list archived ventures. Buttons are named after their venture, so screen readers can tell cards apart.

### Changed
- **A stopped venture stops everywhere.** A shut-down or archived venture no longer counts toward the plan's venture limit (or the client-workspace limit) or the usage display, is no longer tagged to new website leads, takes no new support cases or bookings, has its support mailbox left unpolled, is left out of the periodic venture health and synthesis jobs, and is ignored when chat or voice picks "the only venture" or switches to one (archived ones). Its venture staff cannot sign in to it until it is reopened; their seats still count until you revoke them.
- **One set of rules for a venture's domain.** The same checks apply when a venture is created, when it is edited and when the Support custom domain is set, so the hostname the Support screen puts into its Caddyfile block is always a plain host name. Two ventures of one workspace cannot share a domain, however it is set, and creating a venture with a slug that is taken answers 409. A logo address in Support settings must be `https://`. The venture edit, support-settings and locale updates state the workspace in the query as well as relying on row-level security. Status changes are checked against the status the venture is in (activate only a draft, resume only a paused one, pause only an active one), and a refused change answers 409.
- **Website-lead alerts.** Backslashes in a visitor's message are shown as slashes in the Telegram text (Telegram's Markdown cannot escape them), so a message can no longer make Telegram refuse the alert. When the hourly limit of 20 alerts is used up, one notice says so (with no visitor data) instead of going quiet. The 24-hour reminder is recorded only after a channel delivered it; if neither Telegram nor e-mail did, it is tried again on the next run.

---

## [v4.95.1] -- 2026-10-18

A draft venture can be started from its card, and a venture's status changes follow the status it is in. No migration.

### Fixed
- **A new venture could not be started from the screen.** Every venture is created as a draft ("created, not started"), but its card showed only a coloured dot and had no way to start it. The card now names the status (Draft, Active, Paused, Shut down) and a draft has an **Activate** button (owner). A paused venture has a **Resume** button (owner or operator, the same roles as Pause).
- **Status changes are checked.** `POST /api/ventures/{id}/activate` (new, owner) works only on a draft; `resume` only on a paused venture and no longer for an observer; `pause` only on an active one; `shutdown` not on one that is already shut down. A refused change answers 409 with the reason, and a venture that is not in your workspace answers 404 and is left untouched. Each change is written to the audit log (`venture.activated`, `venture.resumed`, `venture.paused`, `venture.shutdown`).

---


## [v4.95.0] -- 2026-10-18

You are told about a website lead on Telegram and by e-mail, and a lead nobody answers is reminded once. No migration.

### Added
- **An alert for every website lead.** When a demo, early-access or partnership form arrives, ErezAgent sends a Telegram message (form, name, company, role, segment, venture and the first 200 characters of the message, but not the e-mail address) and an e-mail to `OWNER_EMAIL` with everything the visitor wrote and a Reply link. It uses the channels already set up for approval alerts, skips a channel that is not configured, records each attempt in the notification log, and never makes the visitor wait. At most 20 alerts an hour are sent; every lead still lands on the Revenue Dept board.
- **A reminder after 24 hours.** A website lead that is still in the Prospect column with nothing logged on it is announced once more by Telegram and e-mail (an hourly job; at most five per run). Log a note or a call, or move the lead, and no reminder is sent.

### Changed
- The website's privacy notice and the data policy (section 8.5) name the two alert channels and what each carries.
- Website lead intake: the form's security policy now also allows the site's own `www` and bare addresses, so a visitor on either one reaches the thank-you page (published with the website).

---


## [v4.94.5] -- 2026-10-18

Leads belong to a venture, the website lead intake is hardened, and the installer's refresh is stricter about where and how it writes.

### Added
- **A lead can belong to a venture.** `sales_leads` gains `venture_id`. The Revenue Dept board has a venture filter, a venture picker on **Add Lead**, and a venture label on each lead; **AI Prospect** assigns the leads it finds to the venture chosen in the filter. `GET /api/sales/leads?venture_id=` filters; creating, updating or prospecting with a venture that is not in your workspace answers 404. Promoting a lead to a deal carries the venture over, and a venture's health report counts that venture's own leads (a venture with more than five leads in the proposal or qualified stages now earns the pipeline point in its revenue score, so some venture health scores change). A lead's card has a venture picker, and the board's venture filter is applied by the server. Website leads are assigned to the home workspace's venture whose slug is `erezagent` (the `public_site.venture_slug` setting changes it); with no such venture the lead is stored without one.

### Changed
- **Website lead intake.** A visitor whose form body does not arrive within 5 seconds gets a plain 408 and holds no database connection. Rate limits count an IPv6 visitor by its /64 network, and one e-mail address is stored at most 3 times an hour. Names made only of invisible characters or fillers are refused (joiners stay inside real names, so Persian and Indic spellings are kept), and two posts of the same address at the same moment make one lead.
- **The installer refreshes only an install folder.** `upgrade.sh` and `upgrade.ps1` refresh their files only when run from the folder that holds `.env`, `docker-compose.yml` and their own `installer/` folder. The backup is complete before anything is replaced, a file that cannot be written stops the refresh with the original files kept, a mirror address (`EREZAGENT_DEPLOY_ARCHIVE_URL`) must be `https://`, a release is limited to 200 MB, and `upgrade.sh` also accepts a `.zip` release. Downloads are refused if they are redirected to plain http, an archive that contains a symbolic link is refused, and a folder reached through a symbolic link is recognised. The GitHub token reaches `curl` through a private file, not its arguments, and the file is removed once the download ends.
- **The web installer's upgrade runs on its own.** Closing or reloading the page no longer interrupts an upgrade; opening the screen again shows the run in progress, and only one upgrade runs at a time. A script in the folder that is older than the release is replaced by the release's script before it runs, with `installer/VERSION` written last so an interrupted refresh is repeated next time. An upgrade that has not finished after two hours is stopped, and a download is limited to 200 MB packed and 1 GB unpacked. A connection that ends without the upgrade reporting that it finished is shown as an error, and terminal colour codes are removed from the output.

---
## [v4.94.4] -- 2026-10-18

The upgrade scripts and the web installer can fetch a release from a repository that is not public. No migration and no application change.

### Changed
- **A release of the installer files can be fetched with a token.** The self-refreshing upgrade scripts (v4.94.3) and the web installer's upgrade download the release from the vendor's release repository. When that repository is not open to you, set `EREZAGENT_DEPLOY_TOKEN` to a read-only GitHub token and the release is fetched through the GitHub API; the token is sent only to `api.github.com` and is never printed. A download that fails now says so, and names the two other ways: download the release yourself and set `EREZAGENT_DEPLOY_ARCHIVE` to its path, or set `EREZAGENT_DEPLOY_ARCHIVE_URL` to an address you host.
- The one-time refresh for an installer folder older than v4.94.3 (Deployment Guide, "Updating ErezAgent") starts from a release zip you downloaded, which works whether or not the repository is public.

---

## [v4.94.3] -- 2026-10-18

The upgrade scripts keep themselves current and check what really runs, and the web installer can upgrade an installation. No migration and no application change.

### Changed
- **The upgrade scripts refresh themselves.** When `upgrade.sh` or `upgrade.ps1` is older than the version you ask for, it downloads that release, refreshes the `installer/` and `lib/` folders, `docker-compose.yml`, `install.sh` and `install.ps1`, and continues with the new script. What it replaces is kept in `installer.backup-<time>/`; `.env`, `docker-compose.override.yml`, backups, licenses and data are never touched. `--skip-self-update` / `-SkipSelfUpdate` turns it off; on a machine without internet access, set `EREZAGENT_DEPLOY_ARCHIVE` to a release archive you downloaded. A script older than v4.94.3 cannot refresh itself: see "Updating ErezAgent" in the Deployment Guide for the one-time steps.
- **The version that runs is read from the running API, not from the `VERSION` file.** An installation whose `VERSION` file is ahead of its services (an earlier script wrote the new version while the old images kept running) is recognised, and the upgrade completes instead of answering "already running".
- **The web installer can upgrade.** Start it with the install folder of an existing installation and its first screen shows the version that really runs there (the running API, then `.env`, then the `VERSION` file) next to the version the installer carries, with an **Upgrade** button. The installer fetches the release's upgrade script when the folder has none (an installation made with the web installer holds only `.env`, `docker-compose.yml` and `infrastructure/`), runs it, and shows its output: the same backup, migrations, rollback and version check as the scripts. A folder with no installation goes straight to the normal installation steps. Nothing about an installation is changed until you press the button.
- **An upgrade checks that it started the new version.** Once the services are healthy, the API and every core service must run the version that was downloaded; otherwise the upgrade is rolled back instead of reported as successful.

---

## [v4.94.2] -- 2026-10-17

The Starter plan's annual price is 990.

### Changed
- **Starter annual price.** A year of Starter costs 990 USD (ten months of 99), in line with every other plan. The catalog is versioned: migration 565 supersedes each workspace's active Starter version (99 a month, 999 a year) and adds a new active version at 990. A subscription keeps the version it bought, so a customer already on Starter keeps the price they agreed to, and a Starter version whose prices were edited by the owner is left alone. Prices in the installers show monthly figures only, so no installer changes.
- **Agent count.** The README, the UI guide and the web app manifest said 46 agents. A standard install holds 46 agent records: 41 specialised agents you can address, plus 5 internal system entries used only for cost attribution. They now say 41.

---

## [v4.94.1] -- 2026-10-17

Website forms can land in the owner's CRM. No migration and no new setting.

### Added
- **Website lead intake.** The Demo, Early access and Partnership forms on the vendor's public website post to `POST /api/public/site-leads` on the platform owner's own installation. Each submission arrives as a lead in the Revenue Dept with an Attention Feed item ("New website lead") and an audit entry; a repeat submission from the same e-mail within 24 hours is added to the existing lead. The form is a plain browser post that always answers with a redirect back to the site; the site address comes from the `public_site.base_url` setting (default `https://erezagent.com`) and nothing from the request is placed in the redirect. The endpoint answers 404 on any installation that is not the platform owner's, requires consent, ignores bots through a hidden field, and is limited to 5 submissions a minute and 30 an hour per address and 300 an hour overall.

### Changed
- A new lead from the website or from social media no longer replaces an unread Attention Feed item of the same kind, and dismissing one no longer hides the next hour's.

---

## [v4.94.0] -- 2026-10-16

The Provider Control Plane lets an installation report operational status to the provider that enrolled it, only after the owner consents. The release also adds provider staff roles, contract overrides on a named workspace, per-workspace events and security scans, and a set of hardening fixes. Ten migrations (555-564; the head moves to 564). Licensing is unchanged.

### Added
- **Provider Control Plane (optional).** A provider (the platform-owner installation) enrols an installation from the new Fleet page and gives the customer a one-time enrolment string.
  - In Settings > Provider / Managed Service the customer owner pastes it, ticks the consent box beside the lists of what is and is not shared, and connects. Nothing is sent before that.
  - The installation then sends a signed status report about every 15 minutes: ErezAgent version and migration head, workspace count, core-service status, a count-level security summary, AI and voice provider status, connector counts, readiness state, resource flags, and license and subscription state. It never sends prompts, model responses, business data, documents, e-mail, CRM data, names, credentials or keys.
  - The page shows the exact last report and can pause, resume or disconnect at any time.
  - The page shows the provider's address before you agree, and consent is given for that address. A disconnected installation tells its provider, which then refuses its reports; a link is tied to the installation it was created on, so a restored backup or a copy does not report. If a later version changes the list of shared items, reporting pauses until the owner confirms the updated list.
  - The provider can reply with the latest version and plain-text notices; nothing in the reply changes the installation. The customer answers a notice with "I will update myself", "Remind me later", "Request assistance" or "Request Professional Services".
  - The feature is off until the owner connects and needs no environment variable. The worker gains the `provider_heartbeat_job` cron (159 cron jobs).
- **Fleet.** The platform owner sees every enrolled installation next to its own billing records.
  - Each shows version, update and unsupported-version state (three minor versions behind), health, security, AI and voice provider status, license and subscription facts, last contact, support cases and package.
  - Filters cover offline, unhealthy, update available, unsupported version, security attention, AI provider issue, license expiring, subscription attention and support required.
  - The page also covers notices (plain text, with recipients), informational service packages, support cases linked to the existing Support system, and a deterministic service report in English, Hebrew or Arabic that states only stored facts. Sending a report is proposed through the existing approval path.
  - There is no remote update, backup, shell or log collection.
- **Provider staff roles.** The owner invites NOC / Operations, Support engineer, Security operator, Billing operator and Auditor accounts, chooses the customers each may see, and can change or end access at any time. Staff sign in with a separate session scope that reaches only the Fleet page.
- **Contract overrides on a named workspace.** The platform owner can create, attach, detach and end a contract override for another workspace from Plan & Billing; the change is recorded in that workspace's billing audit log and in the platform owner's own.
- **Pelecard status codes.** Billing Setup has a card where the instance administrator edits which Pelecard codes count as a card refusal and which are never retried. Changes are audited; adding a refusal code asks for confirmation.
- **Open license option.** The Issue License form in the Licensing Department has an "Open license (unlimited, free)" option.
- **Agent Policies.** Agents with all five of Read CRM, Create Deals, Send WhatsApp, Spawn Sub-Agents and Modify Agents switched off are listed with "Allow all five" per agent and a confirmed "Allow all".
- **Data retention for log tables.** Model calls, skill invocations, workflow, task, execution, orchestration and verification runs, error and notification logs, auth, security and execution audit rows, governance and chronicle events now follow the event or audit window or a fixed window; unfinished work and rows a kept record still points at are not deleted. Fleet snapshots are removed after 90 days, keeping the latest per installation.
- **Log-table retention starts with a 7-day report-only period:** the daily job counts what it would delete, records it in the job result and deletes nothing; after that week the purge is enforced. Migration 564 indexes the columns the purge checks before deleting a row.
- **Data contracts** are enforced on the operations of configurable (Generic HTTP) connectors; rejected payloads are dead-lettered.
- **Connection tests** for OpenAI Text-to-Speech and Voicebox in AI Resources, and System Health lists which AI providers are configured.
- **Readiness and Diagnostics.** The security item reads "not applicable" for a workspace that has not scanned a project, instance administrators see the platform's own security gate in Diagnostics, and an alert is raised in the platform's workspace when that gate is blocked.
- **Log labels and health checks.** Container logs in Loki carry each container's name from the `tag` log option and promtail keeps its read positions across upgrades. Caddy, Grafana, Loki, Promtail, Tempo, node_exporter and cAdvisor have health checks; Caddy, the connector, the security service, Grafana and Prometheus have memory limits.
- **Mobile advisory gate.** The mobile app's `npm audit` runs in the scheduled security scan against a reviewed allowlist with expiry dates.
- **Staff invitations** report whether the e-mail was sent.
- Documentation counts (files, routers, services, pages) are generated and checked by the release gate.

### Changed
- **Provider link hardening.** The report signature covers the request path and method. Heartbeats are accepted at most once per 270 seconds, and stored snapshots, open cases and notice answers per installation are capped. Notice answers carry no typed text and revoking an installation takes a reason code. The Settings preview makes no outbound call, and AI and voice checks run together within a time limit using only the installation's own keys. Provider staff invitations name their invitation, existing accounts accept through the sign-in lockout, and accounts with two-step sign-in are invited under another address. The provider's fleet tables apply row-level security strictly, and staff reads and notice answers are audited.
- **Privacy and EULA.** The statements about outbound data now describe the optional provider connection and list the calls the software makes on its own (the GitHub release check, a daily exchange-rate request, and status checks to the AI providers you configure).
- **Events and security.** Event records can be read across workspaces only by background maintenance jobs, not by a request without a workspace; appointment reminders run per workspace. Each workspace's security gate, summary and readiness item count only its own findings, and older platform scan results are attributed to the platform's workspace. Erasing a contact removes events by the contact's id; an organisation with the same name is no longer affected.
- **Upgrade effects to know.** On an installation with several workspaces only the home workspace keeps using the provider accounts set in `.env`; other workspaces connect their own HubSpot, Stripe, Rapyd, Pelecard, PayPal, Pipedrive, Salesforce, Hetzner, Vercel, Cloudflare, PostHog and LEON accounts (the installation's own subscription billing gateway is unchanged). Data contracts are now applied to every read and write of an interface that has one: contracts created earlier were stored but not enforced, so payloads that do not match them are rejected and listed in the dead-letter view. The monthly model-call summary keeps no history older than 400 days once log-table retention is enforced.
- **Workspaces and credentials.** A workspace uses the installation's own provider accounts (connectors, payments, CRM, hosting, DNS) only when it is the only workspace or the home workspace. Writes, skill runs and MCP tool calls that name another workspace's venture or project answer 404, and chat and command requests store only a venture of the caller's workspace. A data contract is unique per venture, so two ventures can hold the same field contract. Unsubscribes apply to the sending workspace; earlier ones stay global.
- **Docker socket proxy** answers only four read requests (container details, daemon info, version, ping); promtail reads the container log files instead of the Docker API. Grafana, Loki and Promtail move to 10.4.19 / 2.9.17 and every monitoring image is pinned by digest. The installer compose file requires `EREZAGENT_VERSION` instead of falling back to `latest`. The Container Crash Loop alert also counts restarts by container ID when cAdvisor reports no names.
- **Voice.** `/speak` answers 503, 429 or 502 with a clear message when voice output is not configured or the provider fails, and the voice player shows it. A rejected provider key is a configuration error (503), not an outage (502). AI provider connection tests use the workspace's own key. Webhook endpoints accept smaller bodies (1 MB; 4 MB for SendGrid; 25 MB for DocuSign). With no voice provider configured, spoken replies show one hint (Settings > Voice) per session instead of an error on every reply.
- **MSP.** Customer health records can be created, edited and deleted by the owner role only. The overview shows an empty state instead of 100% when there are no records, and a record created without an SLA figure reports none. Reports and briefings state only recorded data.
- The workspace route no longer accepts `plan`; `settings` is limited to a small flat map, and updates are audited. On an installation with several workspaces only the platform owner detaches a contract override. Creating, changing or deleting subscriptions, FinOps budgets, capital plans and contracts is recorded in the audit log.
- **Web app.** The app no longer includes sample or demo data and the `VITE_USE_MOCK` setting is removed (installers no longer write it); screens with nothing to show display an empty state. All form fields on about 60 screens have an accessible name.
- Daily and weekly jobs that shared a start minute were spread out. The license gate stays closed when settings cannot be read. Evernote import uses a hardened XML parser.

### Fixed
- Editing an MSP customer record that has no SLA figure saves, and the SLA field can be cleared. The venture and project check on writes uses the request's own database connection. Logging a parsed URL or another named tuple no longer fails the request. Path and body templates of configurable connectors that name an underscore-prefixed field resolve again.
- Unusual digits in request headers answer 401 instead of an error, and a disconnect, pause or connect attempt that overlaps a report no longer leaves stale state.
- Erasing a platform customer also clears the recipient of service-report e-mails, and the customer export includes service reports.
- Rolling an installation back past a skill pack keeps any skill that still has invocation history instead of stopping.
- ElevenLabs key and quota errors no longer surface as HTTP 500, Voicebox failures no longer return silent audio, and System Health no longer counts AI keys as connectors. The performance benchmark no longer blocks the server while sampling CPU.
- Telegram bot tokens and other credentials no longer appear in logs. A payment webhook with an unreadable amount is rejected and logged instead of recorded as zero. Unsubscribe links with `+` in the address work.
- Agent Policies waits for the policy list to load before an agent can be selected or a policy saved. Form labels on the Licensing Department page are associated with their fields.
- Lessons in Company DNA are recorded against a project you choose, and the AI Service Desk and Engineering screens report failed actions instead of showing them as done.
- Saved screen preferences can no longer prevent the app from starting when browser storage is blocked.
- The outreach "email not opened" check no longer fails on its duplicate lookup.
- The test-suite clean-up retries after a database lock conflict.

### Removed
- Unused sales-cycle helper and unused front-end modules.

### Upgrade notes
- The upgrade recreates every container once because the log tag option changes; container names appear in Loki after that. If your Docker data root is not `/var/lib/docker`, promtail needs the same path as cAdvisor.
- On Docker 29 with the containerd image store, cAdvisor may report no per-container series; the restart alert then relies on container ids where available. Names need the classic overlay2 storage driver.
- If you replace `docker-compose.yml` by hand, replace the `infrastructure/` folder with it (the proxy template and promtail configuration changed).
- `EREZAGENT_VERSION` must be set for the installer compose file; the install and upgrade scripts set it.
- Connecting to a provider is optional and off by default. Outbound HTTPS from the API and worker to the provider's address is needed; corporate proxies are not supported for this connection.

---

## [v4.93.0] -- 2026-10-15

Five agent policy flags are enforced, unpaid subscriptions lapse on their own, events belong to a workspace, and cAdvisor and promtail no longer mount the Docker socket. Two migrations (553 and 554; the head moves to 554), applied automatically on upgrade.

### Added
- **Agent policies enforced.** Read CRM, Create Deals, Send WhatsApp, Spawn Sub-Agents and Modify Agents now apply. Spawn Sub-Agents stops an agent from handing work to other agents (delegating, or invoking another agent's skill); Send WhatsApp covers document requests and reminders over WhatsApp, including those sent by business record rules. The flags start ticked on a new policy and every saved policy was set to ticked, so nothing changes for an agent until an owner unticks one. An agent with no policy is unaffected. Modify Budgets is retired and no longer shown: no skill changes a budget, and budget changes go through approved change proposals.
- **Subscription lapse.** A subscription billed through a payment gateway whose paid period has ended and whose last payment failed enters a 14-day grace period (Plan & Billing shows the end date), then is suspended and the plan's limits stop applying. Data is never deleted or changed, and a confirmed payment restores the subscription. Metering-billed and lifetime subscriptions are not affected. Each step is audited and raises an attention signal for the owner; a daily job (02:45 UTC) runs it.
- **Contract overrides.** The owner can attach a contract override to the subscription (Settings > Plan & Billing > Advanced: Contract Overrides, Attach / Detach). Its custom limits then apply to the entitlement snapshot and a provider's volume tiers are used for volume pricing. Owner only; each change is audited.
- **Docker socket proxy.** cAdvisor and promtail read container information through a filtered `docker-socket-proxy` service on an internal network shared with those two services alone; it publishes no port and its image is pinned by tag and digest. It blocks writes and every API group except containers, networks, info, version and ping; a client of the proxy can still read container configuration, environment, logs and files, so only cAdvisor and promtail are on it. cAdvisor and promtail start after the proxy without waiting for it to be healthy, so a host where the proxy cannot use the Docker socket (strict SELinux, rootless Docker, a non-standard socket path) still installs and upgrades; container metrics and logs resume once it works, and `docker compose restart docker-socket-proxy` restarts both with it. Besides the proxy, only the sandbox executor mounts the Docker socket. Docker Compose 2.17 or newer is required. The Prometheus scrape configuration, alert rules and Loki labels are unchanged.
- **Tenant-session gate.** A test fails the build when an API route uses the plain (tenant-less) database session without a reviewed reason, and when a router opens its own background session without a workspace scope.
- **Pelecard retries.** A declined Pelecard charge on a past-due or grace-period subscription is charged again by the daily job about 3 and 6 days after the decline (three charges at most per period, each its own invoice, never twice for one attempt). Only a recent lapse is retried; a subscription set to cancel at period end or renewing manually is never charged; a period that would still be over after one charge is left to the owner with an attention signal. Declines are recognised by the credit-company refusal codes only: timeouts, communication errors and unlisted codes are an unknown outcome and are never charged again automatically, and a refusal only a new card can fix (wrong CVV, bad or expired card) is not retried. A confirmed charge, or a payment the owner records, restores the subscription.
- **Infrastructure files follow the release, and your edits are kept.** The install and upgrade scripts and the web installer bring the `infrastructure/` configuration files (Caddy, Prometheus, Loki, Promtail, Tempo, Grafana provisioning) in step with the release, so a new `docker-compose.yml` never runs with an older Promtail configuration. A file is replaced only when it is a copy an earlier release shipped (sha256 list in `installer/lib/infrastructure-known-hashes.txt`); the previous copy is kept under `infrastructure.backup-<UTC timestamp>/`, the changed services are restarted, and a missing file is created. A file you changed (for example an extra site block in the Caddyfile) is kept, this release's copy is written next to it as `<file>.new`, one warning lists such files, and its service is not restarted. New files in the installer `lib/` folder: `infrastructure-files.sh`, `infrastructure-files.ps1` and the hash list.

### Changed
- **Events belong to a workspace.** The `events` table (the signal table behind the Attention Feed, Business Pulse and the sensors) has a workspace column with strict row-level isolation: a workspace never reads or writes another workspace's events. Existing events are attributed from what they point at (payload workspace, agent, venture, mission, action, deal, customer, invoice, opportunity); on a one-workspace installation all remaining events go to it. On a shared installation, events nothing can attribute are kept but no longer visible to workspaces; the upgrade logs how many. Every service and job that records an event names its workspace, sensor and synthesis de-duplication windows are per workspace, and attention routing reads the workspace from the event itself.
- **YouTube.** Reading and replying to comments needs the `youtube.force-ssl` permission; the connection now requests it. A connection granted without a required permission is marked "Missing permission scope" and background reading of it pauses; Connector Center and Social Inbox show a Reconnect button, and reconnecting with the permission granted resumes reading.
- An agent that has used its daily token budget answers with a plain message naming the agent, the tokens used against the budget and where an owner raises it (Agents > Edit settings), in chat, the Executive Office and agent tasks.
- Creating a user, or inviting venture staff, with a username or e-mail that is already used on the installation (same workspace or another) answers HTTP 409 "That username or e-mail is not available" instead of a server error. The text is the same for every case and never reveals which workspace holds the account. Usernames remain unique across the installation.
- The SEO and health scan for a venture, the first-run insight after a connector is activated and the full security scan run their own database sessions scoped to the caller's workspace.
- Contract overrides: on an installation with more than one active workspace only the platform owner can create, attach or end them (on a one-workspace installation the owner does). The form has inputs for the five capacity limits (empty keeps the plan's limit, a whole number replaces it, "unlimited" removes it), limits and volume tiers are validated, provider-only terms are refused on enterprise overrides, an override can be ended (audited) from Plan & Billing, and provider volume pricing uses only the workspace's own active override.
- A confirmed payment closes the open "payment overdue" and "subscription suspended" attention signals; a subscription whose period was renewed is never suspended. A suspended subscription explains why the plan's limits no longer apply, and capacity errors for a workspace without a plan point to Plan & Billing instead of offering an upgrade.
- A connection that needs a new permission grant can be reconnected for the right venture: Connector Center and Social Inbox list every unreadable connection with its venture name, and Reconnect renews that one (owners only). Reconnecting any connector clears its old "missing permission" and read-failure notes (previously only Google connectors did); disconnecting clears them too. "Check social engagement" answers "needs reconnect: <reason>" instead of contacting the provider. Connecting a connector for a venture is refused unless the venture belongs to your workspace.
- The daily security scan files its findings under the workspace that owns the platform asset (the platform owner's home workspace when there is none) instead of storing them without one, and a blocked security gate raises its Attention Feed item per workspace from that workspace's own findings. The open-loop, CRM next-action and repository-health sensors run once per workspace, so their items are filed under the workspace they are about on shared installations.
- Data export and erase cover event payloads: a person's e-mail or phone, their contacts' names and their user id are removed from the workspace's event signals; ids and counts stay.
- Agent policy flags cover every skill that fits them: Read CRM also governs onboarding, MSP health/SLA/QBR/renewal, experiment metrics, product-opportunity assessment and customer-grounded drafts; Send WhatsApp also governs campaign variants and proposed WhatsApp connector actions; proposed e-mail connector actions follow Send Emails. The delivery and support orchestrators and a person delegating through the API are not agents handing work over and are exempt from Spawn Sub-Agents. An action the policy engine does not know is denied instead of falling back to the approval mode. Saving a policy with only some fields (for example `notes`) changes only those fields; a new policy starts with the documented defaults.
- `POST /api/policies/check` answers 404 for an agent outside the caller's workspace; it stays open to every role, like the policy read routes.
- The repository and finance sensors recover from a database error on one item and continue with the rest of the workspace.
- A subscription set to cancel at period end is cancelled by the nightly job even when it is past due or in grace. A payment the owner records on a subscription's invoice restores a past-due, grace or suspended subscription, and a workspace suspended for non-payment no longer receives the installation's trial limits. The nightly overdue check skips a subscription paid in the last 24 hours and raises an attention signal for a row it cannot process. Marking an older failed Pelecard attempt as paid is refused when a later attempt of the same period was already paid or the period has moved on.
- The events migration is faster on large installations (a one-workspace installation is migrated without rewriting the events table; on a shared installation the foreign key and index are added after the rows are attributed), and a rollback of it on a shared installation keeps each event's workspace so the next upgrade restores it. Applying the agent policy flags migration again after a rollback no longer resets flags an owner unticked.
- The Model Context Protocol library (Inbound MCP Gateway) is updated from 1.28.1 to 1.30.0, which fixes a published advisory about sessions that were never released.
- Outbound URL guard: the service names of the installed stack (`db`, `connector_service`, `security_service`) are denied as targets, and a test keeps the list equal to the service names of both compose files.

### Fixed
- Rolling an installation back (`rollback.sh` / `rollback.ps1`) no longer stops on data the older schema cannot hold: a seeded agent is kept when any table references it (events, task runs, trust scores, prompt versions, personas, policies and so on) and a seeded skill is kept, with its versions and permissions, when it has invocations; license-edition, executive-seat, evaluation-rating and workflow-status checks return as `NOT VALID` (new and changed rows follow them, existing rows stay); and the installation-wide unique keys of the daily health snapshots, calibration scores and response cache return with the newest row of each key kept.
- Connecting a Google connector for a specific venture saves the connection under that venture (it previously updated the account-wide connection).
- Audit entries for feature-flag changes, resolving a dead job and rotating the JWT, API or encryption key record the acting owner's workspace, so they appear in that owner's audit view.
- Command execution in project folders resolves the repos base path before comparing it with the working directory, so a symlinked or relative repos path no longer rejects valid project folders.
- On Windows (Git Bash) the installer keeps CRLF line endings when it updates an existing .env.
- Test-suite reliability: agent-run tests remove the events they create, test processes no longer share login-throttle keys in Redis, and several timing-sensitive tests are deterministic.
- `upgrade.sh` has LF line endings like every other shell script, and a test keeps all of them LF. Editing a value in a CRLF `.env` (version, repaired secrets, license mode) keeps CRLF on the edited line.
- Social Inbox and Connector Center open the provider sign-in window on the click itself, so popup blockers no longer swallow it; when a browser still blocks it, a visible link is shown. Each Reconnect button names its connector and venture.

### Upgrade notes
- Existing YouTube connections granted before this release need one reconnect to grant the new permission.
- The install and upgrade scripts bring the `infrastructure/` files in step with the release (a changed file is replaced after its previous copy is kept under `infrastructure.backup-<UTC timestamp>/`; a file you edited is kept and this release's copy is written next to it as `<file>.new`). If you replace `docker-compose.yml` by hand instead, replace the `infrastructure/` folder with it: promtail's configuration now points at the proxy.
- Docker Compose 2.17 or newer is required.
- Gateway-billed subscriptions that are already past due and past their period end enter the grace period on the first run of the daily job.

## [v4.92.3] -- 2026-10-15

The Open License in Platform Licenses issues a signed license that a customer installs, forever or for a number of days. No migration (the head stays 552).

### Fixed
- The Open License card of Platform Licenses creates a license file a customer installation accepts. The former Provider Open License card created a key string for a provider's own product, which an installation cannot install, and had no duration.
- A license request with 0 or a negative number of days is refused. Zero used to mean forever and a negative number produced a license that had already ended.
- The issued-license screen says where the customer installs the file: Settings, Platform License, Enter License Key.

### Added
- **Open license** (`plan_code: open`, reserved): every capacity limit unlimited, every feature and add-on on (including local models and metering export), resale, white-label and multi-workspace rights. Choose Forever or a fixed term (default 90 days). It is linked to a platform customer like any manual issue and revoked the same way. It is not tied to one machine, so a fixed term suits evaluators.
- The Commercial Catalog editor refuses the plan code `open`.

## [v4.92.2] -- 2026-10-14

Launching a plan the Board recommended reaches the CEO agent, agent tasks wait for their result and show their cost, and the documentation search skill works in container installations. No migration (the head stays 552).

### Fixed
- Asking to launch an initiative that was already discussed ("launch this initiative", "start the plan", "go ahead and launch it") goes to the CEO agent. It was sometimes filed as a request for a new, separate venture, which created an empty venture instead. Asking for something new ("launch a new venture for ...") works as before, in English and Hebrew.
- The documentation search skill (`search_docs`) answers in container installations. It looked for a documentation folder that only exists in a source checkout, so the skill failed on every call and agents retried it until their daily token budget was used. It now says when no documentation is available.
- Executing an agent task waits for its result for up to 20 minutes (it gave up after 150 seconds). A task plans and carries out its safe steps before it answers, which takes a few minutes, so the screen reported a timeout while the run went on.
- A task run shows the tokens and estimated cost of its model calls. It showed zero.
- The first mission of a launched initiative no longer repeats the initiative's name in its description.
- Attention routing skips an event stamped with a workspace that has since been removed. It was retried every two minutes and held back the events behind it.

## [v4.92.1] -- 2026-10-14

Gemini 4 Argon joins the model catalog, and every workspace keeps its own agent policies. Three migrations (550, 551 and 552; the head moves to 552), applied automatically on upgrade.

### Added
- **Gemini 4 Argon (`gemini-4-argon`).** Google's flagship reasoning model (stable, 1,048,576-token window, text, image,
  video, audio and PDF input) is available as a model, is the Google premium tier, and is the model behind the reasoning,
  vision and long-context capabilities of the built-in Google resource. Its price is $2 / $10 per million tokens until
  30 November 2026 and $4 / $20 from 1 December, as Google announced; the gateway and the catalog apply the new price on
  that day without a restart (the Gemini 3.6, 3.7 and 3.8 Flash step on 1 January follows the same rule). Rows an owner
  edited are never changed, and the Google AI Pro plan entry keeps its model because Google does not offer Argon on that plan.
- Rollback with a backup job id restores the backup; `--allow-unverified` / `-AllowUnverified` allows restoring a backup that
  has no stored checksum. The rollback plan lists the data removed when leaving this version.
- A refund that the payment provider did not answer can be retried safely with the same request key
  (`POST /api/commercial/admin/refunds/{id}/retry`, `POST /api/venture-commerce/refunds/{id}/retry`).
- `GET /api/webhooks/google-leads/{tenant_id}/key` (instance administrator) shows the key a workspace's Google Ads lead form
  uses on an installation with several workspaces. Installers are published with a `SHA256SUMS` file.

### Changed
- **Agent policies are saved per workspace.** On an installation with several workspaces, a second workspace could not save
  its own policy for a built-in agent. Each workspace now has its own policy per agent; reading, listing and deleting follow
  the same rule, an agent with approval mode "always" sends the skills it governs through approval, and a shared agent with
  no workspace in scope is refused.
- Launching an initiative needs the Executive Board to approve it, and says so clearly when the Board is unavailable or
  declines. Approving or rejecting from chat needs the approval named, or picked from the list just shown, and a high-risk
  approval needs its own confirmation.
- Cached AI answers are limited to the workspace, system prompt, model and venture they came from, and only for
  classification, extraction and summary tasks. Retrieved memory added as context is limited to trusted, non-private memory
  with personal data and secrets removed, and never replaces the model's own answer.
- Google Gemini requests honour the configured timeout, do not retry errors that cannot succeed, give thinking models room
  for their reasoning, and refuse calls that need tools with a clear message. Dated and preview Gemini versions are billed at
  their base model's price, including announced price changes.
- Android builds and design scans run with restricted network access; the design scan runs as an unprivileged user on
  Playwright 1.62. The first sandbox use after the upgrade rebuilds the utility image (internet access needed).
- Chat and Executive Office chat allow 60 messages per minute per user (was 10), so a hands-free voice conversation is not
  throttled. Chat and Executive Office replies are stored once per turn instead of twice; Executive Office, Agent Chat and
  the command bar no longer repeat a reply after the conversation refreshes. Chat history can be paged with `before_id`
  without dropping or repeating messages saved at the same moment.
- The Helm chart stops with a clear message when it cannot read the application Secret for the sandbox-executor and
  doc-renderer tokens (`helm template`, dry run, Argo CD); set `sandboxExecutor.internalToken` and `docRenderer.internalToken`.
- Sandbox network guards allow name lookups through the host's own resolver, so builds and scans resolve public names on hosts
  whose DNS server has a private address; a kernel without IPv6 filtering gets a message saying how to disable IPv6 or use
  isolated mode.
- A checkout whose discounts cover the whole price returns a clear message instead of reaching the payment provider.

### Fixed
- Gemini usage counts the model's thinking tokens as output, so cost reports match what Google bills, and a Gemini model that
  is not in the price table is no longer priced and ranked as a "mini" model. The Google defaults use `gemini-3.8-flash`
  instead of `gemini-3.7-flash`, which Google no longer lists.
- Renewals and failed renewals from Stripe and PayPal are matched to the right subscription, so renewal invoices are recorded
  and a failed renewal marks the plan past due. A plan or upgrade takes effect only when the payment covers the amount quoted
  at checkout (a smaller payment is recorded and flagged for review), and a renewal never completes a pending upgrade.
- Refunds are made in the currency of the original charge (a request naming a different currency is declined), Pelecard
  partial refunds are sent in the currency charged, and a refund left unanswered by the provider is flagged and can be retried.
- Discounts applied to a subscription reduce the amount charged at checkout and appear on plan invoices. Venture subscription
  payments keep their real currency and are counted once. Delayed Stripe payment confirmations are checked against the deal's
  owner. Export pages no longer skip records committed slightly later than newer ones. Backup downloads are audited.
- The scheduled subscription jobs recover from a database error on one subscription and touch only each workspace's own
  subscriptions.
- Upgrading an installation with more than one workspace no longer rolls back because platform diagnostics cannot be read
  with the install key; the upgrade continues with a notice. The installers' backup, restore and rollback paths work as
  documented.
- The hourly governance check evaluates each workspace separately; outreach emails are checked against the sending
  workspace's agent policy; delegated agent tasks run in the workspace that created them, run once, run with the requester's
  role and do not run if cancelled; attention signals are filed under their workspace; plan and goal execution runs inside
  the plan's workspace; a failing workspace no longer stops the scheduled checks for the others.
- Venture-health and security-gate events are emitted again, weekly rule learning runs per workspace, trust levels are
  computed per workspace, and support emails that were already answered are not answered again.
- Create and edit windows on Growth, Resource Manager and Revenue Center open again; error messages show a readable reason;
  Command Center and Approvals tell you when a decision was refused and keep a rejection reason; Growth, CRM and Customer
  Intelligence write controls are disabled for read-only roles; Hebrew text shows in the right direction on approvals, agent
  tasks and objectives.
- Long project builds, deploys and Android builds cannot be started a second time for the same project while the first is
  still running. A customer email whose AI reply failed is answered on the next mailbox check. Scheduled per-tenant jobs no
  longer log "no such savepoint" errors and keep work written after their own commit. A memory whose embedding failed part-way
  is retried. A delegated task that is still running keeps its conversation open. The document renderer keeps its render slot
  when a request is cancelled or a render cannot start.
- The readiness page and the customer record portal recognise a refused request by its status code. Dashboard counts of AI
  calls and agent actions no longer include failed calls. Cached AI answers are refreshed after they expire and long-expired
  entries are cleaned up. Announced price changes for decimal prices such as 0.30 are applied to the catalog.
- A refund whose provider call timed out or failed with a server error is kept as unresolved and retried with the same key. A
  webhook retry for a payment below the quoted plan price adds no second audit entry or alert, and a payment without our
  checkout reference from a provider that does not label renewals no longer applies a pending plan or upgrade.
- The billing export uses a short fixed delay, and logs a warning, when the database role cannot see other roles' open
  transactions. The audit-log retention job works on installs that enable the application database role after the update, and
  a failure in that step no longer stops the other retention steps.
- Gemini models can read conversations that contain tool calls, timeouts are retried once, output limits stay within the
  model's cap, and tool-using calls are never retried on a provider without tool support; a failed call with a failed fallback
  reports the original error.
- Connector operations such as `list_posts` or `get_payments` are no longer marked high risk because their name contains a
  risky word. The approval preview for a connector action shows text exactly as it will be sent and says how many characters
  were cut. Approval emails escape the action and preview text. The customer support verification link can be redeemed when
  the portal is served from a different site than the API. Push subscriptions can be re-registered between accounts that have
  no tenant. Skills that use connectors or policy-controlled actions check the policy of the workspace they belong to when run
  from background jobs.

### Hardened
- Generated projects cannot overwrite files inside the sandbox service or take over the platform's own tool image names;
  commands that time out or are cancelled remove their container; leftover sandbox containers are cleaned up; sandbox
  containers cannot reach the sandbox service's port; oversized or deeply nested compose files are refused, and services
  added through `include:` get the same limits; pushing to GitHub no longer runs hooks or settings stored in the project.
- The sandbox executor and the document renderer receive only their own internal token on Kubernetes. The document renderer
  stays responsive while rendering, limits concurrent renders and request size, and ends timed-out conversions completely.
- Installer binaries are built without write access and are published with a checksum file; downloads of gitleaks and
  axe-core are checked against fixed checksums; the WhatsApp and Meta webhook handshakes reject an unconfigured verify token.
- Telegram approve and reject buttons work only on single-workspace installations. Emergency route blocks apply to the
  workspace that set them unless the installation's administrator sets them. Security pentest targets, verification runs and
  containment rules are stored under the workspace that created them.
- Sign-in lockouts apply to the address that made the failed attempts instead of the whole account; authenticator codes can
  be used once; password-reset requests are limited per account; a push device registered to one workspace cannot be
  re-registered by another.
- Google Ads lead forms and n8n completion callbacks use a key specific to the workspace or run when an installation hosts
  several workspaces. Connector actions awaiting approval describe what they will do, and their risk level cannot be lowered
  by the request. The support portal has a daily message limit per venture, validates the project a case refers to, and
  escapes text in owner notifications.
- Workspace-owned records in the Chief of Staff tables are no longer visible to other workspaces, and a department name can be
  reused across workspaces. Policy and execution-environment settings require an agent that belongs to your workspace or is
  shared. Policy, department, strategy, doctrine, approval-policy and deploy-provider changes leave an audit entry, and the
  audit log can no longer be edited or deleted by the application. Migration 552 (on a single-workspace installation, an
  unowned daily briefing that repeats a day the workspace already has is dropped when the rest are assigned to it).
- Provider connections for workspace-specific keys are reused and closed, and replacing or revoking a key takes effect right
  away. Embeddings and image generation use a workspace's own OpenAI key when one is set. Failed AI provider calls appear in
  the usage ledger.
- Sign-in attempts are limited per account across many addresses, an IPv6 address counts as its /64, and no request is held
  open while it is checked. A password-reset limit counts from the first request in the hour. Containment rules created before
  rules carried a workspace can be lifted by the installation's administrator.

## [v4.92.0] -- 2026-10-13

Objectives have their own page, approvals say who asked and why, and agent tasks do real work. No migration (the head stays 549).

### Added
- **An objective page.** **Open** on an objective card now opens that objective: its target, success metrics with progress,
  health and last AI review, the Board's decisions, its metric history, and a link to the Board review. **AI Review** and
  **Activate** are available there too. Before, **Open** led back to the Command Center.
- **Approvals show who asked, why, and what the action serves.** Each approval lists the requesting agent and its role, the
  reason, and the mission and goal the action belongs to. A gated skill, for example launching an initiative, now reads as a
  short list of its inputs instead of a raw record.

### Changed
- **Agent tasks do real work.** The safe steps of a task run through the agent, one after another, and each keeps its real
  output, such as the drafted email. A step that sends or changes something needs approval, and the plan's own "safe" label
  does not skip that. When a connector is authorised for it, the step becomes an approval (an email shows its recipient,
  subject and text); otherwise the step is shown as blocked, with the reason, and nothing is asked of you. An email goes to
  an address you wrote in the task. The run then follows the approval: done, failed or rejected.
- **Launching a goal you shaped uses that goal.** Launching an initiative in the conversation where you shaped the goal now
  activates that goal's objective and starts its mission, instead of creating a second objective and running the Board again.

### Fixed
- The Board's assumptions no longer carry a check date that is already past: the model is told today's date, and a past or
  invalid date is replaced by today plus the assumption's own timeframe, or left empty.
- The weekly health advisor counts an active objective as a goal. Before, it asked you to set a first goal even when one existed.
- The morning briefing mentions the items Business Pulse marks as needing you (up to five).
- "Launch this initiative" is no longer read as "launch a new venture".
- Executive Office chat answers through the specialist's deputy, or the CEO agent, with a short note, when the routed
  specialist is not enabled in the workspace.
- The capability-gap dialog lists the unmet needs in plain words.
- An empty second opinion adds nothing to a reply.
- Attention signals that are filtered out now belong to their workspace, like the others.
- A database password written with an encoded character (such as `%21`) no longer stops migrations.
- The provider console's volume-tier message no longer shows an internal workspace id.
- The readiness banner's dismiss button is easier to hit.

### Hardened
- Requests with a session token in the Authorization header without the `Bearer` prefix, or a stale cookie next to a valid
  token, run in the right workspace; a signed-in user's request that cannot be matched to a workspace is declined. Owners
  can change or reset only the passwords of accounts in their own workspace.
- A venture-staff account whose last access was removed cannot sign in until an owner gives it a role. Staff invitations
  are accepted once, set the password only the first time, and never change an owner or operator password.
- Approving a gated action from the Approvals page runs it. Void and credit-note approvals stay valid when an invoice
  becomes overdue. Approval context and enrichment follow the same visibility rules as approvals.
- Medium, high and critical runbook steps are approved by the workspace owner. Changes to agent environment policies are
  owner-only and audited. Billing meters are visible to owners and operators.
- Approvals for evolution proposals, goals and brand assets record the real approver. Large uploads need a valid
  sign-in before the higher size limit applies.
- Telegram commands must come from the owner and are not available on installations with several workspaces.
- Venture staff can link appointments and tasks only to projects, missions, leads, cases and objectives of their own
  ventures, and see only the documents, tasks and approval details their role covers.
- Public support and booking forms have length limits and return only the fields the portal needs.
- Secret and key detection covers more key formats (Anthropic, OpenAI project, Stripe, GitHub, Google, Bearer-style), and
  masking covers more phone and ID formats. Documents attached in chat are handled as reference material, not as
  instructions.
- Project compose files that use variables are checked after the variables are resolved, and the build, review and Android
  output folders of a project must be real folders inside it. Uploaded Word, Excel and PowerPoint files are checked
  against tighter size and entry limits.
- Access logs no longer include token values from request URLs. The worker validates the credential encryption key at
  startup, like the API.

### Fixed (billing, data and operations)
- A repeated payment notification from the payment provider completes a plan activation or upgrade that an earlier attempt did
  not finish, without counting the payment twice.
- Refunds go to the payment provider in the charge's own currency with a unique request key, and cannot exceed the amount
  collected for an invoice or a venture charge.
- Data export and erasure requests are audited, the erase result reports what changed, exports name any table cut at its
  row limit, and CSV cells are safe to open in spreadsheets.
- Generated images count in AI usage and cost reporting and respect the monthly AI budget limit.
- Internal void and credit-note reasons are not printed on invoices, and operators see webhook targets by host only.
- Database restores run as one transaction that stops at the first error, replace what is in the database, check the
  archive checksum and report `restored: false` when anything fails. To replace a database that already has data, restore
  a new backup.
- Upgrades take a pre-upgrade backup through the Backup Center and stop if it cannot be created (`--skip-backup` /
  `-SkipBackup` continues without one). Upgrade scripts require a plain MAJOR.MINOR.PATCH version and read the final
  diagnostics on hosts without Python.
- The installers keep a timestamped copy of an existing `.env` before replacing it, create the new file owner-only from the
  start and hide typed API keys. The monitoring container no longer mounts all of `/var/run` read-write.
- Readiness links open the right pages, and My Work links a task to My Work.

### Fixed (screens)
- The create and edit windows on Growth, Resource Manager and Revenue Center open again (New deal, Edit deal, Create
  campaign, Create asset and the others).
- Mission Control no longer offers a New or Edit form that was not saved. **New** opens the Executive Office and **Launch
  First Mission** opens Start here; a mission's lifecycle buttons are unchanged.
- Error messages show readable text instead of a status code and raw response. Failed saves on the Executive Office lists,
  Self-Improvement, Projects, Contracts, Attribution and Resource discovery show a message and restore the item.
- Connector sync and disconnect are owner-only, ask before disconnecting, and a failed sync restores the connector's status.
  The Users page is shown to owners only.
- Cards and table rows that open a record can be opened with the keyboard; chat boxes handle Hebrew text direction; public
  portals show a calm message if a page fails.
- A dialog's close action runs only when the user closes it.

## [v4.91.6] -- 2026-10-13

Executive Office chat and agent replies stay reliable in long conversations. No migration (the head stays 549).

### Fixed
- **Long conversations that use tools complete normally.** When a conversation is shortened to fit the model's input limit, a tool
  call now stays together with its result.
- **Answers an agent saves to memory are saved under the right workspace.** Every save now takes the workspace of the session it
  runs in, and a save that does not succeed no longer affects the rest of the reply.

## [v4.91.5] -- 2026-10-13

Upgrades start the version they download. No migration (the head stays 549).

### Fixed
- **An upgrade now starts the new version even when `.env` has no `EREZAGENT_VERSION` line.** The upgrade and rollback scripts
  only rewrote that line when it already existed. Without it, Docker Compose uses the `latest` tag, so the new images were
  downloaded and the previous ones kept running. The scripts now add the line when it is missing, and before they stop anything
  they check that Compose resolves the new version: if a shell variable named `EREZAGENT_VERSION`, or an image tag written into
  `docker-compose.yml` or an override file, would still start another version, they stop with a message that says so.
- The install scripts (shell, PowerShell, Python) and the web installer add the line to a kept `.env` that has none, set to the
  version being installed.

If an upgrade ended without changing the version shown in the app, add `EREZAGENT_VERSION=<version>` to `.env` and run
`docker compose up -d --force-recreate`.

## [v4.91.4] -- 2026-10-13

New installations start with an empty workspace, and Executive Board answers are complete.

### Fixed
- **Executive Board answers on Claude Sonnet 5.5 are complete.** In the first round some roles reached the output limit and showed
  as "unavailable". The limit is raised, and an answer that is shortened is retried once with a larger budget.

### Changed
- **A new installation starts empty.** Earlier releases included example business records (deals and a payment, a quarterly capital
  plan, a "First $50,000" revenue goal, company assets, two contracts, competitor items, patterns and predictions, attribution
  chains and calibration scores) so the product could be shown with data. Migration 549 removes them, so the Board, the dashboards
  and the intelligence views reflect only your own data. A row you edited, or linked to your own data (an invoice, an appointment,
  a venture, a scenario, a charge), is kept, and an installation that already removed them is unaffected. A new workspace shows
  empty states until you add your own records. The explicit `/seed` demo endpoint is unchanged.

## [v4.91.3] -- 2026-10-11

Installing or upgrading over a configuration file kept from an older install no longer ends with an API that will not start.
No migration (the head stays 548), and the application behaves as in 4.91.2: only the installer scripts differ (the images carry the new version number).

### Fixed
- An `.env` kept from an older install could stop the API from starting, with the installer reporting only "dependency failed to
  start". Older templates set `LICENSE_MODE=dev`, which the API has refused outside development since 4.91.0. The install and
  upgrade scripts (including `install.sh --non-interactive`), the Python installer and the web installer now correct the values the API refuses (in a production `.env`): `LICENSE_MODE=dev` becomes `evaluation` (or `local`
  when a license file is configured), `DISABLE_AUTH=true` becomes `false`, and a `JWT_SECRET_KEY` or `EREZAGENT_API_KEY` shorter
  than 32 characters or a placeholder is replaced. When a key appears twice, the last one counts, as it does for Docker, and an upgrade that replaces `EREZAGENT_API_KEY` uses the new key for its final checks.
- When the API still cannot start, the install and upgrade scripts print the API's own reason, and the web installer shows it in
  the launch and health steps and no longer reports the launch as finished.
- Installing with the Android build image on a disk that fits everything else but not the Android image now continues without it
  (it downloads the first time an Android app is built) instead of stopping.

## [v4.91.2] -- 2026-10-10

Smaller upgrades and a tidier server: unchanged images are no longer downloaded again, upgrades check free disk space first and
clean up older images afterwards, the Android build image is downloaded only when needed, and old backups and deleted projects no
longer pile up. No migration (the head stays 548).

### Added
- **Upgrades download only what changed.** Each image is built with its own registry cache, an image whose inputs did not change
  keeps exactly the same identity across releases (so a server that already has it downloads nothing), and the Chromium layer in
  the api and worker images no longer changes when only an unrelated dependency changes. Version tags (`<version>`, `latest`) are
  published only for release builds and a published version is never overwritten.
- **Disk check before installing or upgrading.** The shell, PowerShell and Python installers, the upgrade and rollback scripts and
  the web installer check that Docker has enough free disk space for what is about to be downloaded (the manifest lists the
  download and disk size of every image) and stop before changing anything when it is not enough. `--force` / `-Force` continues
  anyway; if the space cannot be measured, the check warns and continues.
- **Older images are removed after a successful upgrade.** Only ErezAgent's own service images of versions other than the new and
  the previous one are removed (the previous version stays for rollback); nothing else on the host is touched. The first cleanup
  also removes the images earlier upgrades left behind. `--no-prune` / `-NoPrune` skips it.
- **Backup retention for manual backups.** Completed backups with no schedule (a manual **Back up now**, or one whose schedule was
  deleted) are kept while they are among the newest 10 or younger than 30 days (`BACKUP_MANUAL_KEEP_MIN`,
  `BACKUP_MANUAL_KEEP_DAYS`; `0` for both keeps everything, as before) and the daily 03:30 UTC job deletes the rest together with
  their archive file; the newest completed backup is never deleted automatically. **Nothing is deleted during the first 7 days:**
  the first run only reports what it would delete, Backup Center shows the date deletion starts, and backups the server cannot
  reach are never deleted. Backup Center also shows the rule and how many backups the next run will delete, and the owner can
  delete a completed backup (its archive file is deleted with it). Verified backups are now covered by retention as well.
- A backup archive file used by two backup records is never deleted while either record exists, and a backup record whose
  file is gone can be removed with a typed confirmation. `EVENT_RETENTION_DAYS` and `AUDIT_LOG_RETENTION_DAYS` below 1 fall back
  to their defaults (90 / 730). Scheduled backups with a `verified` status wait out the same 7-day grace period.
- Backup archives found on disk after a database restore that no longer have a row are registered again in Backup Center
  ("recovered after restore"), and a backup job stuck in "running" for more than 6 hours is marked failed and can be deleted.

### Changed
- **The Android build image is downloaded only when needed.** Install and upgrade no longer download it on every run (about 4 GB
  download, 10 GB on disk): it is downloaded on request (`--with-android` / `-WithAndroid`, or the install prompt), when it is
  already in use, or automatically the first time an Android app is built, and it is not downloaded again while its toolchain
  (`expo-sdk-57`) is unchanged. A superseded image is removed afterwards.
- **A failed download during an upgrade leaves the running system untouched.** The upgrade stops, says that nothing was changed
  and can simply be run again (before, it recreated the running services). `EREZAGENT_VERSION` in `.env` is rewritten only once the
  upgrade is past that point. Rollback uses the images already on the server when the registry cannot be reached.
- **Deleting a project removes its containers (even if its compose file was changed), images and source folder** (when no other
  project uses the same folder; the folder is kept if anything could not be removed); the confirmation says what will be kept. A rolled-back venture launch removes its generated project folder too. Stopping a project with "remove
  volumes" also removes the images built for it, and old sandbox build cache is cleaned up after builds.
- **Release flow.** A release is created only for the release build and only when every image build succeeded. It stays a
  pre-release until all installers are attached, so a failed installer build never exposes a half-finished release; if a
  release run does not complete, the next successful run on the same commit completes it (a run from a different commit stops
  and says what to do). Images whose files did not change are rebuilt on the first release of each month to pick up base-image
  security updates. A push that does not
  raise `installer/VERSION` builds the images to check them but publishes nothing (the run says so), and the public deploy
  repository receives the compose file and installer scripts only with a version raise (documentation still updates on every
  push). The coverage job, which never ran before, now runs.
- Upgrades check free disk space against what will actually be downloaded: images the release did not change are not counted, and
  the cleanup afterwards also keeps the version your server was running before the upgrade. The disk requirements in the guides
  now reflect measured image sizes (the Android build image is about 4 GB to download and 11 GB on disk).
- A build requested while the Android build tools are still downloading is reported as "still being prepared", not as a failure.
  The sandbox's old-build-cache cleanup removes build cache older than 24 hours on the Docker host.
- Deleting a project is recorded in the audit log (including whether its environment and folder were removed or kept) and always
  removes the project's real source folder; the Project Builder now names a new project after its folder. Setting the Helm
  manual-backup retention values to `0` now turns pruning off, as documented. A failed project scaffold (venture launch,
  Solution Blueprint, Project Builder, `git-clone`) no longer leaves its folder behind.

### Fixed
- **Deploying a project from the platform finds the project's files.** The deploy job, the 5-minute health check and auto-restart,
  the Docker and Kubernetes export, publishing and the project health check used the project's internal id as the folder name,
  so they could not find the files of a normal project; they now use the project's folder (including projects whose name
  differs from their folder). A deploy publishes the project's declared ports on this server only (127.0.0.1) unless public access
  is requested on the deploy and approved; database ports always stay local, and ports below 1024 or already used by ErezAgent
  or another container are given a free port instead. The deploy approval lists exactly which ports will be published and
  which folder will be built. A project that hard-codes a platform port now gets a different host port, and an existing public
  deployment needs a redeploy with public access approved. The Docker export reads the sandbox's port format correctly.
- An upgrade that has to roll back restores the version that was actually running (checked from the running services first),
  and `rollback` reports it as the version it is leaving.
- If an upgrade must roll back and no previous version is known, it no longer restarts anything and prints the manual steps;
  the stop-before-changes message now says that settings already added to `.env` remain.
- A successful `install.sh` run could report an error at the very end when `.env` had no `FRONTEND_PORT`.
- The web installer showed "complete" after an installation step had failed.
- A scheduled backup was deleted by retention even when its archive file could not be removed, and verified backups were never
  covered by retention.

### Upgrade notes
- Nothing manual. Re-download the installer folder first (`installer/lib/` has new files: `disk-preflight`, `android-image`,
  `prune-images`).
- The first upgrade with the new scripts removes older ErezAgent images (often tens of GB on a long-lived server) and may delete
  old manual backups that are beyond the retention rule; set `BACKUP_MANUAL_KEEP_MIN=0` and `BACKUP_MANUAL_KEEP_DAYS=0` first to keep
  them all, or run the upgrade with `--no-prune` to keep old images.
- The first release published with the new build pipeline downloads every image once; later releases download only what changed.
- Images: api, worker, security, sandbox-executor and frontend are rebuilt.

## [v4.91.1] -- 2026-10-10

Trial and license renewal: a working vendor contact and renewal link, reminders from 14 days out, optional email delivery
setup in the installers, a single activations request for the Licensing Department, the customer-app generator on Expo SDK 57,
and removal of 14 settings nothing read. No migration (the head stays 548).

### Added
- **Renewal contact and link.** Trial and license screens, banners and reminders now name a vendor contact and a renewal page
  instead of the installation owner's own address. Two optional settings, `VENDOR_CONTACT_EMAIL` and `VENDOR_RENEWAL_URL`
  (also in the Helm values), default to the vendor contact and `https://www.erezagent.com`, a placeholder until the site is
  live. A blank value uses the built-in default.
- **Earlier, clearer reminders.** The trial banner starts 14 days before the end (it was 3), is amber and turns red from 3 days,
  can be dismissed for the day and returns the next day, and cannot be dismissed on the last day. It offers **Renew / Buy
  license**, **Request license by email** (addressed to the vendor, with the machine fingerprint, the end date and the
  installation owner filled in) and **Enter license**, which opens Settings > Platform License. An installed license close to
  its end can now be replaced from Settings.
- **Reminders at 14, 7, 3 and 1 days** by email and Telegram, each sent once; an install already inside a window gets one catch-up
  reminder. The email goes to the address given at activation, or to the owner address when none was given. The text says what
  happens at expiry (the app is locked until a license is entered; data is kept untouched) and how to renew.
- **Email delivery setup.** The shell, PowerShell and Python installers and the web installer offer an optional SendGrid step
  (key and sender address, never echoed); without it, reminders appear in the app and on Telegram only. System Health >
  Readiness has an **Email delivery** item that checks the provider without sending mail, the worker logs one warning per run
  when a reminder cannot be emailed, and **Platform Mgmt > Mail Log > Send Test Email** now says when nothing was sent because
  no provider is set up.
- **One request for all activations.** `GET /api/licensing-dept/activations` returns every device activation of the workspace
  in one paginated query (with customer and product names); the Activations tab uses it and loads 100 at a time.
- **Customer-app generator on Expo SDK 57.** Mobile apps generated for customers use the same Expo SDK 57 / React Native 0.86 /
  React 19 / TypeScript 6 stack as the ErezAgent app (New Architecture only; iOS 16.4 or newer, Android 7.0 or newer; building
  locally needs Node 20.19.4 or newer), and a generated scaffold is checked for a wrong SDK, React Native or React version.
  The sandbox's Android build image targets API 36 (platform and build-tools 36, NDK 27.1.12297006); an older local image is
  detected and rebuilt on the next Android build (10 to 20 minutes). Projects generated earlier are not migrated.

### Changed
- `/api/config/public` stays reachable while the app is locked, so the sign-in and license screens can show the vendor contact.
- Installer text, guides and reminders point to **Settings > Platform License** (the old "Settings > License" did not exist).
- 14 settings that no service read were removed from `env.example`, the installers and the docs: `AUTO_BLOCK_CRITICAL_CVE`,
  `AUTO_BLOCK_SECRET_LEAK`, `SECURITY_SCAN_ENABLED`, `SECURITY_MIN_SCORE`, `BUDGET_WARNING_PERCENT`, `BUDGET_CRITICAL_PERCENT`,
  `WORKER_MAX_JOBS`, `WORKER_JOB_TIMEOUT`, `WORKER_KEEP_RESULT`, `SLACK_ENABLED`, `SLACK_CHANNEL_ID`,
  `SLACK_COMMAND_CHANNEL_ID`, `METRICS_ENABLED` and `AWS_SES_REGION`. The controls that do exist are the Settings > Security
  block toggles, the per-workspace budget thresholds and the Slack connector. A leftover line in an existing `.env` is ignored.
- The per-license activation list is filtered by workspace explicitly, in addition to row-level security.
- **Security signals in Focus Mode.** A critical finding that is not a CVE (for example a secret-scan hit) is now titled by
  the finding itself instead of "Critical CVE -- component"; the security score no longer drops below 0; and a security
  signal is closed automatically once its cause is gone (the findings are resolved or the score is back to 60 or more).

### Upgrade notes
- Nothing manual. The two new settings are optional. To have reminders emailed, set `EMAIL_PROVIDER=sendgrid` with
  `SENDGRID_API_KEY` and `EMAIL_FROM_ADDRESS`, or connect Gmail.
- Images: api, worker, security, sandbox-executor and frontend are rebuilt; the Android sandbox image is larger than before.

## [v4.91.0] -- 2026-10-09

Security hardening, streaming spoken replies, a working secret scan, dependable installers and upgrades, Tailwind CSS 4, a refreshed mobile toolchain, approval for install-wide routing and shared-skill changes, and DNS proof of custom-domain ownership.
Migration 548 (additive: domain ownership proof columns, a per-name ownership index and two small database functions; it replaces the unique constraint on a domain's hostname). Read "Upgrade notes" below before upgrading a Kubernetes or multi-tenant install.

### Added
- **Spoken replies stream.** OpenAI spoken replies start playing after about 1.6 seconds instead of after the whole reply
  has been generated (4-5 seconds). If the voice provider cannot start, the request returns a clear error instead of an
  empty reply, and the previous model is tried once only before any audio exists. The voice window uses the same streaming
  playback and follows the voice setting in Settings.
- **Secret scan that completes.** The scheduled scan checks a copy of the source files (it skips backups, installed
  dependencies, build output, test fixtures, symbolic links and files over 2 MB), finishes in a few minutes, and a scan
  that cannot finish is recorded as failed, never as clean. Findings now appear in Security, including credentials found
  in notes inside the document vault; rotate any such credential and remove it from the note. Scan events reach only the
  platform owner's live stream, and dismissing one finding no longer hides other findings of the same kind in that file.
- **Tailwind CSS 4.** The styling toolchain of the app and of the web installer interface is upgraded, and the scheduled
  dependency scan now reports no advisories for either, including build tooling. Screens look the same; Tailwind 4 needs a current browser (Chrome and Edge 111+, Safari 16.4+,
  Firefox 128+). The scan also covers the web installer's own frontend and backend.
- **Custom-domain ownership proof.** A venture's custom domain now needs a DNS TXT record
  (`_erezagent-challenge.<hostname>` = `erezagent-verify=<token>`) in addition to the A record. The Self-Service Domains card
  shows the exact record with copy buttons, **Verify now** and **Regenerate token**; the token is valid for seven days and
  unfinished claims are removed a day later. The first organization to prove a domain owns it: several can claim the same
  name, each with its own record, a claim by someone who does not control the DNS can never be proven or block the real
  owner, and when one claim is proven the others are removed. A name another organization owns cannot be claimed.
  Certificates are issued only for a proven domain, and the certificate check never waits on DNS: once the record is
  verified (Verify now, or the automatic check about every 30 minutes) the certificate is issued on the first visit. Domains that were active before this release keep working unchanged, show as "Verified before
  ownership proof existed" and can be proven with one click. Updating a Support workspace's custom-domain DNS requires a
  proven domain. Hostnames must be public DNS names (IP addresses, single labels and internal-style suffixes are refused).
  Domain changes appear on an open page without a refresh.
- **Upgrade scripts verify more.** After `up -d` the Linux/macOS and Windows scripts wait until every core service is healthy
  (database, Redis, API, worker, connector, security, frontend, sandbox, document renderer, Caddy), take the API address from
  `API_PORT`, and roll back to the previous version if a core service, the API, diagnostics or an image-signature check
  fails. Monitoring containers are reported but never trigger a rollback.

### Changed
- **Approvals and agents.**
  - A change to a shared agent's system prompt applies to your workspace only, and each approved prompt change can be used
    once, for exactly the text that was approved.
  - An approval request takes its risk, action type and agent from the action itself; an unknown risk label is treated as the
    highest risk.
  - During a chat, an agent decides an approval only when the person talking to it has named that approval; tool results and
    customer-authored text never count.
  - Publishing a campaign post through a connector needs an active, human-approved campaign session or its own approval.
  - Approvals are decided once and not after they expire; approve, reject and batch approve follow one path that records the
    approver and writes the audit entry; resumed approved skills and connector sends run at most once.
  - Capital-bucket draws cannot exceed the allocation, and a project deploy waits for an owner's approval in Approvals before
    the build starts. The engineering review bypass is owner-only and records the signed-in owner.
  - A workflow run approval is tied to the definition as it was when the run was requested; editing the workflow afterwards
    needs a new approval. n8n completion callbacks must now include the run id in the signed body.
  - Install-wide model routing overrides are limited to the instance administrator and to known models; switching off the
    shared action catalog and revising shared platform skills are also reserved to the instance administrator.
  - A delegation can only reference a mission of your own workspace.
- **Workspace isolation.**
  - Background jobs and background tasks keep their workspace scope across their own commits, and the worker's database
    connections use the same handling as the API. Research, graph evaluation and graph hooks stay inside the requesting
    workspace.
  - The live event stream validates the signed-in user when it connects and every five minutes; signed-out, deactivated or
    role-changed users stop receiving events. A request carrying both a session cookie and a Bearer token uses the workspace
    of whichever one authenticates it.
  - Chat conversations are private to the user who started them (older conversations without an owner stay with the owner role).
  - Twilio, Meta Lead Ads and LinkedIn lead webhooks accept a workspace-specific URL (`/api/webhooks/<provider>/<tenant-id>`);
    on an install with more than one workspace the bare URL no longer accepts leads. A WhatsApp number or a Facebook/Instagram
    page can be connected by one workspace only. The Google Ads webhook no longer stores its shared secret with the lead.
  - The licensing product and edition catalogue and the Value Hunter scanner settings are changed only by the instance
    administrator, and the daily Value Hunter scan runs once per workspace.
  - Project folders are separate per workspace. A new project whose name another workspace already uses gets a distinct
    folder name, and file, shell, sandbox, scan, download and deployment actions refuse another workspace's folder. Project
    names are plain names (no slashes or `..`).
- **Connectors, sandbox and files.**
  - Connector settings that name a host are checked when saved and when used: provider addresses must belong to the
    provider, and customer sites, SSH targets and n8n webhook targets must be public addresses (WordPress sites need https).
    Catalog actions cannot have their account or host values replaced by request parameters. Connector status and sync
    messages show a status code or a short message, not the provider's response.
  - Each sandbox project runs under its own `sandbox-<project>` compose name, compose files that set explicit names are
    rejected, the shared tool images cannot be overwritten by a project build, and in the scoped network mode the
    network-administration capability is removed once the egress rules are installed.
  - The platform GitHub token is used only for pushes to github.com, only for the push command. Security checks on generated
    requirements no longer build or run project code in the API process and run without its secrets.
  - Vault backups restore into the vault directory (older vault backups restore too). Uploaded Word, Excel and PowerPoint files
    are checked for decompression bombs. Upload size limits are lower for requests with no credentials (1 MB) and for
    ordinary upload routes (64 MB). Push subscriptions are accepted only for the browsers' own push services, and AI resource
    endpoints are checked when registered and when probed.
  - Updating a support domain's DNS requires an activated, verified domain claim for that venture, and keeps the domain's
    other records.
- **Security headers.** Every API response now carries `Content-Security-Policy`, `X-Frame-Options`, `X-Content-Type-Options`
  and `Referrer-Policy` (and `Strict-Transport-Security` on https requests); Caddy's own values replace the API's on the
  public domain, so each header appears once. The weekly pentest no longer reports missing headers, and a pentest run that
  reaches its target now resolves earlier open findings it no longer reports (as the secret scan already did).
- **Install-wide changes need approval.** A model routing override and a revision of a shared platform skill are sent to
  Self-Improvement as a proposal. The instance administrator, signed in as a person (the static key cannot), requests it and
  approves it; it is applied once, for exactly the approved change, and not if the policy or skill changed in the meantime.
  Self-Improvement shows when an approved change could not be applied, and why. Routing changes take effect after approval,
  usually within seconds and at most 30 minutes (the gateway's policy cache can add up to 5 minutes more).
- **Mobile app toolchain.** The mobile app moves from Expo SDK 52 to SDK 57 (React Native 0.86, React 19). npm advisories fall
  from 58 to 21 with none critical; the rest come from build tooling without a patched release and one deep-link parser
  fixed only in a pre-release SDK. Minimum iOS is now 16.4, builds need Node 20.19.4 or newer, the app is New Architecture
  only, Android draws edge-to-edge, and Expo Go no longer supports push notifications on Android (use a development or EAS
  build). Test a device or EAS build before releasing it to users.
- **Billing and payments.** Delayed payments (bank debits) count as received only once they settle, and failed delayed
  payments are recorded as failed. Stripe amounts are converted with the currency's own decimal places (for example JPY and
  KWD). PayPal deals close on the completed capture only. Pelecard confirmations are checked for an approved result and the
  full price. License seat counts stay exact under concurrent activation and deactivating a device that was never active no
  longer changes them; license keys are fully visible to owners only.
- **Accounts and secrets.**
  - Creating a user asks the owner to confirm their own password, and repeated wrong confirmations count toward the sign-in
    lockout. The static API key can no longer create users. A workspace always keeps at least one active owner, and an enrolled
    authenticator cannot be replaced without disabling it first.
  - Key rotation re-encrypts every stored secret (signing keys, webhook secrets, keystores, AI-resource and test-target
    credentials) in one step and reports what it covered.
  - Request URLs and database parameters are no longer written to logs, and metrics no longer create a series per URL.
  - Diagnostics, preflight and the support bundle are limited to the instance administrator.
  - In production the API and worker require secrets of at least 32 characters and refuse `LICENSE_MODE=dev`; development,
    staging and CI are unaffected.
  - The public support portal attaches a typed email address to an existing customer record only for a verified customer
    session; otherwise it opens a new case.
- **Installers, web installer and Helm.**
  - Re-download the installer folder before the next upgrade: `lib/compose-health.sh` and `lib/compose-health.ps1` are new.
  - The upgrade and rollback scripts work when `.env` lists the API key twice, use the configured `API_PORT`, no longer fail
    on macOS `sed`, and a license problem no longer causes a healthy upgrade to roll back. Windows upgrades generate internal
    tokens and passwords with a cryptographic generator.
  - The web installer answers only its own browser tab, refuses system folders as the install folder, asks for a certificate
    email when a domain is entered (Windows installer and wizard), notes when a kept installation is older than the installer,
    and creates `.env` owner-only from the first byte. Fresh installs use a 240-second model timeout and no longer write
    unused backup and connector keys. A rebuilt web installer is needed to ship these changes.
  - Helm chart defaults now match the other install paths: email, text-to-speech and speech-to-text providers start as `mock`,
    the sender name is ErezAgent and sessions last 7 days. The chart now writes `ALLOWED_ORIGINS` (the name the application
    reads; the older `CORS_ORIGINS` key in a values file is still accepted).
  - Compose services without log rotation now rotate at 10 MB x 5 files; the installer's compose is unchanged otherwise.
  - Public deploy-repository syncing now waits for CI to pass.

### Fixed
- A delegation that times out is always marked failed, including when the run was cancelled in the middle of a database query.
- Approved cloud delete and power-off actions are no longer reported as completed when nothing was executed; they end failed
  with a clear reason. Outreach email sending retries at most three times, then reports failure.
- LinkedIn token refresh, campaign-session limits and the resource-health check read their settings correctly in the worker.
- Rescheduling a requested appointment keeps it requested. Metrics labels follow the route, not the raw URL.
- Exchange rates are not replaced by built-in values when the provider is unreachable; invoices and statements refuse a
  missing, stale or placeholder rate.
- Telegram memory capture accepts messages only from the configured owner chat. Workflow triggers on busy installs no longer
  skip events beyond the first 50 per minute.
- A fallback to the previous model for speech-to-text is tried once, and only when the model is unavailable to your key.
- **Voice.**
  - Turning the wake word off, or closing the voice window, stops listening completely; closing the window also releases the
    microphone and stops any spoken reply.
  - A reply no longer disappears when a new one starts while another is playing, and playback that the browser blocks ends with
    a hint instead of staying in the speaking state.
  - The Space shortcut no longer triggers push-to-talk while a button or field has focus, and the microphone button works from the
    keyboard. Recording works on browsers that cannot record webm (for example older Safari).
- **Screens and sessions.**
  - Switching venture quickly no longer shows the previous venture's data in Projects, Customers, Dashboard, Revenue, Incidents,
    Appointments, Customer Success, Support analytics, Infrastructure and Venture Foundation. A refresh on the Dashboard or
    Customer Success after an approval keeps the selected venture.
  - Signing out opens a clean page and the venture selection does not carry over to the next user. A server restart shows
    "Reconnecting..." and retries instead of returning to the sign-in page.
  - With an expired license or a trial that has not started, password recovery and the invitation page stay reachable, and
    customer-facing pages (support, booking, document portal) show a neutral "temporarily unavailable" page.
  - Push notification enrollment and the Licensing Activations tab call the correct routes.
    A project deploy requested again while its approval is open reuses that approval and shows "Awaiting approval"; Stop on a
    project reports errors.
- **Accessibility and presentation.** Higher contrast on the sign-in page, a tab title and a main heading on every page,
  focus handling and labels for nine dialogs, names for 81 icon-only buttons, the reduced-motion setting honored by the
  dashboard visual, pages print as flowing documents, the 3D dashboard visual loads only when shown, the web manifest is served
  with its correct type, and push notifications without a tag no longer replace each other.

### Upgrade notes
- **Kubernetes (Helm):** if you relied on the old chart defaults (SendGrid email, ElevenLabs or OpenAI voice, 24-hour sessions,
  the vendor's sender name), set them explicitly in your values before `helm upgrade`. Set `configMap.ALLOWED_ORIGINS` for CORS.
- **Installs with more than one workspace:** reconfigure Twilio, Meta Lead Ads and LinkedIn lead webhooks to the
  workspace-specific URL, and make sure custom n8n workflows echo the run id (`run_id`) in the completion callback body.
- **Production environments:** the API and worker refuse to start when `JWT_SECRET_KEY` or `EREZAGENT_API_KEY` is shorter than
  32 characters or is a placeholder, or when `LICENSE_MODE=dev`; correct `.env` before upgrading.
- **Behavior you may notice:** project deploys wait in Approvals; operators and observers cannot open diagnostics, preflight or
  the support bundle; Value Hunter scanners and the licensing catalogue are changed by the instance administrator only; users
  are created with the owner's password confirmation.
- **Custom domains:** existing active domains keep working; open each venture's Self-Service Domains card to prove ownership with the TXT record (needed for DNS updates of a Support workspace's domain).
- Images: api, worker, connector, security, sandbox-executor and frontend are rebuilt; the sandbox's shared tool image rebuilds
  itself on first use.

## [v4.90.0] -- 2026-10-08

Claude Haiku 5.5 as the fast tier, a new logo, a dependency-scan update and the OpenAI voice models. Migration 547 (routing defaults and built-in catalog entries).

- **Claude Haiku 5.5** (`claude-haiku-5-5`, released 7 Oct 2026) is now the fast tier, replacing Claude Haiku 4.5. It is the
  fastest and lowest-priced Claude model: $0.10 per million input tokens and $0.50 per million output tokens for prompts up to
  100,000 tokens (Anthropic charges more above that; cost estimates for such prompts use the lower rate), with a 1M-token
  context window. Migration 547 moves the routing rows and the built-in catalog entry that still hold the previous default;
  anything you changed yourself is left as it is, and agent model assignments are not changed. The built-in OpenAI speech-to-text catalog entry follows the voice change below. Claude Haiku 4.5 remains
  available to select. `HEALTH_NARRATIVE_MODEL` now defaults to Haiku 5.5 for new installs; an existing `.env` keeps its value.
- **New logo** on the sign-in and password-reset pages, in the header, the browser tab, the installed-app (home screen) icons and
  push notifications, and in the mobile app (icon, adaptive icon, splash screen and notification icon) and the web installer.
- **Dependency scan.** The scheduled scan now fails on high or critical advisories in the dependencies that ship with the
  frontend, and reports advisories in build and test tooling separately without failing. Two frontend build
  dependencies were updated.
- **OpenAI voice models.** OpenAI retires `whisper-1` on 26 Feb 2027 and `tts-1` on 6 Jan 2027. Speech-to-text now uses
  `gpt-transcribe` (same endpoint, lower price, no confidence score) and text-to-speech uses `gpt-realtime-2.1-mini`, which OpenAI
  serves over its Realtime connection. Spoken replies from this option cost somewhat more than before. If a model is not
  available to your OpenAI key, ErezAgent tries the previous one once. The models can be set with `OPENAI_STT_MODEL` and
  `OPENAI_TTS_MODEL`, and the fallbacks with `OPENAI_STT_FALLBACK_MODEL` and `OPENAI_TTS_FALLBACK_MODEL` (all optional; leave a
  fallback empty to disable it). ElevenLabs and the local voice option are not affected.
- **OpenAI retirement dates.** OpenAI retires `o3-mini`, `o4-mini` and `gpt-4.1-nano` on 23 Oct 2026. ErezAgent's routing
  defaults and capability defaults do not use them, and they are no longer offered in the what-if model list. Agents or
  routing rows you pinned to them yourself will fail once OpenAI removes them; switch those before then.

## [v4.89.3] -- 2026-10-06

Security and tenancy follow-up to v4.89.x.

- Failed sign-ins for usernames that do not exist are recorded in a small install-wide table (a short digest of the name,
  the source address and the time, kept 90 days) and counted by the security detection check, so a burst from one address
  or against one name raises the same alert as for real accounts.
- On an install with more than one tenant, the API key is also refused on the event stream's `?token=` option and on
  Company Foundation seeding with the key alone. The weekly route coverage scan checks only the health and system routes
  there and shows the rest as untested instead of passing.
- Kubernetes: the chart can provision the non-superuser database role the application connects as. Set
  `appDatabase.host` and the chart creates the `<release>-app-db` Secret (the password is generated once and kept across
  upgrades). In production the API and worker no longer start without `APP_DATABASE_URL`, on Kubernetes too, so
  row-level security is enforced. Before `helm upgrade`, set `appDatabase.host`, or make sure `erezagent-secrets` already
  holds `APP_DATABASE_URL`.
- A license update or revoke applies only to the caller's own tenant; another tenant's license returns 404 and is left
  unchanged.
- The daily token report counts each tenant's usage separately and sends each tenant only its own numbers.
- Custom connector, n8n webhook and MCP server calls connect to the address validated at send time and do not follow
  redirects.
- New instance-admin tool `POST /api/obsidian/relocate` moves older vault notes of non-home tenants into their own
  `tenants/<id>/` area. It does a dry run by default, never overwrites, updates stored paths in the same step, and is
  audited.
- Goal shaping accepts a metric name or a target on its own when the other half is already known, no longer records a
  symbol such as "%" as a metric name, shows the draft checklist, reasons and assumptions of a Hebrew brief in Hebrew, and
  marks a brief as sent (with no open question) once it has gone to the Board.
- Rate-limited responses include a `Retry-After` header.
- Prometheus has a healthcheck, so a Prometheus that is running but not answering shows as unhealthy in `docker ps`.

## [v4.89.2] -- 2026-10-05

Installer and upgrade follow-up to v4.89.1.

- The upgrade scripts (`upgrade.sh`, `upgrade.ps1`) and the web installer's upgrade path set `CREDENTIAL_ENCRYPTION_KEY` to
  the required format when an earlier Windows or web installer wrote it in another format. A key already in the right
  format is never changed and a blank one is left alone.
- The web installer works when it runs from a different Windows account than the one that installed it.
- When no image-signing key is published for a release, the installers print one informational line instead of a
  `cosign` warning.
- The backend test suite runs as four parallel shards in CI, with coverage combined and the 55% threshold enforced in one
  step, and a failing shard is easier to read.
- Two payment notifications for the same subscription that arrive at the same moment are both recorded without an error; the
  second one no longer tries to activate a subscription the first one has already activated.

## [v4.89.1] -- 2026-10-05

New-installation update for Windows and the web installer. The credential encryption key these installers generated was
not in the format the API requires, so a new installation could stop at the database-migration step. They now generate
the required format (`install.sh`'s fallback too). The API checks the key at startup and, if it is not in the right
format, shows how to fix it, and migration 381 no longer needs the key on an empty database.

If a new installation stopped at that step, set `CREDENTIAL_ENCRYPTION_KEY` in `.env` to a key made with
`python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"` and run
`docker compose up -d --force-recreate api worker`. On an existing installation keep the key it was installed with.

## [v4.89.0] -- 2026-10-04

Usage and billing foundation, goal shaping ("Start here"), and license-install improvements. A signed license now takes
effect the moment it is pasted, with every feature area and the limits it contains. Billing is a setting: meter usage
and record payments yourself, or connect a payment gateway, and change it later. Usage statements, invoice drafts,
payments and billing documents are built on a usage ledger, and your own systems can read billing data through signed
webhooks, scoped tokens and exports.

### Added
- **License installs** -- a license pasted in Settings > License (owner only) is verified before anything is saved,
  takes effect immediately and is recorded in the audit log. Licenses issued from Platform Licenses now include every
  feature area and all five capacity limits (ventures, active projects, users, client workspaces, staff seats), and
  licenses issued earlier keep working without being re-issued. Optional add-ons (white label, OEM, multi-tenancy, local
  LLM, metering export, API access) still come from the license file.
- **License file location** -- a license pasted in Settings is stored on a persistent volume (`license_data`, or the
  assets volume in Helm) and is recognized on a default install where `LICENSE_FILE_PATH` is blank. An install whose
  trial is marked upgraded but holds no valid license now shows the license screen instead of "licensed", and the
  Platform Management license, usage, diagnostics and health views show the installed license. The upgrade script
  carries a license pasted into v4.88 over to the new volume; if the license screen shows expired after upgrading, paste
  your license again.
- **One entitlement decision** -- the platform-owner instance, a verified license, an active subscription and an active
  trial are checked in that order. `GET /api/commercial/entitlements/snapshot` reports the source, plan, limits and
  usage, and venture, project, user, blueprint and staff-invite creation all use the same check.
- **Platform-owner instance** -- the platform owner's own workspace has every limit unlimited and every feature on,
  shown as "Platform owner instance - everything enabled".
- **Billing method** -- choose metering (no payment gateway; you record payments) or Stripe, PayPal, Rapyd or Pelecard
  for the workspace, or metering, Stripe or PayPal for a venture. Changing the method is an owner approval and is kept in a
  history. Pelecard cannot collect plan payments, so it cannot be selected as the workspace method; it still confirms
  Revenue Center deal payments.
- **Billing Setup** (Platform Management) -- gateway credentials are entered and tested in the app, stored encrypted
  and never shown again. Each workspace gets its own webhook addresses; credentials from `.env` keep working as a
  fallback.
- **Usage ledger** -- an append-only record of AI usage and cost, actions, agent runs, missions, capacity snapshots and
  venture-defined units, attributed to venture and project where known. Owners can add dated adjustments, and
  `/api/usage/*` reads it.
- **Usage statements and invoice drafts** -- generate a period statement from the ledger, finalize it, then draft an
  invoice with plan, usage, discount, tax, adjustment and credit-note lines. Prices come only from the unit prices you
  set, and unpriced lines are flagged. Invoice numbers are sequential per workspace and assigned at finalize; voiding
  and credit notes need an owner approval. Recurring drafts are created for you and are never finalized automatically.
  These are usage statements and invoice drafts, not tax invoices.
- **Payments** -- record a payment with amount, method, date, reference and an optional evidence note, or import a bank
  CSV with a preview first. Each payment is marked processor-confirmed, owner-attested or imported, and partial payments
  and reversals are supported. A fully paid invoice activates its subscription or pending add-on.
- **Billing documents** -- statements and invoice drafts render as PDF or DOCX (English, Hebrew and Arabic, with
  right-to-left layout) with a content hash and a "not a tax invoice" notice. Sending by email is a governed action;
  Gmail attaches the file, and other connectors say plainly that it was not attached.
- **External billing contract** -- signed webhooks (`X-ErezAgent-Signature`, retries with backoff, delivery log, test and
  retry), scoped API tokens (`billing:read`, `usage:ingest`), a read API under `/api/billing/v2`, and JSON or CSV
  exports. Private-network webhook targets need an owner approval. The contract document is available from your vendor.
- **Add-ons** -- on subscription installs an add-on starts as pending payment and counts once payment is recorded; on
  licensed installs add-ons are provided by your vendor through an updated license.
- **Revenue Center Billing tab** -- Overview, Usage, Statements & invoices, Payments and Integrations in one place.
  Finance Department invoices share the same numbering and payment recording.
- **Vendor-side customer billing** (platform owner) -- Platform Licenses has a Customers tab with contracts, invoices,
  payments, renewals and license updates (preview, then confirm; the new license replaces the old one). A license is
  valid for its billing term (monthly 31 days, annual 366 days, lifetime no expiry) plus a 30-day offline grace period,
  and a renewal extends the active license. Usage reports from self-hosted installs are files: the customer exports one
  from Usage and the vendor imports it.
- **Signing-key rotation** -- a platform owner can rotate the license signing key. The new key carries a certificate
  from the key installs already trust, so customers need no action. Rotate only after customers have upgraded to this
  release.
- **Goal shaping** -- describe a goal in chat or on the new Start page and a short interview (at most five questions)
  fills an Intake Brief: goal, metric, target, timeframe and scope, in English or Hebrew. Review the slots, create the
  drafts you want (a company priority if none exists, a venture proposal, an objective) and send the objective to the
  Executive Board. Nothing is saved until you confirm.
- **Start here** -- a panel on Dashboard and Executive Office shows the next step on your journey, and the Setup Wizard
  uses the same steps. The sidebar opens in Core view (10 items) for new accounts, with an All toggle for the full list.
- **Documents** -- Executive Office has one "Add document" action; the mission, constitution and venture extraction
  buttons sit under Advanced. A constitution can be drafted from a document (owner, draft only), and extraction reports
  when a long document was truncated.
- **Objective Center** -- the Executive Board's questions, abstentions and evidence requests are shown.
- **Installers** -- the license verification key setting is pre-filled with the vendor key, and install and upgrade fill
  it in when it is blank.

### Changed
- **Billing access** -- billing changes are owner only and need a signed-in owner account. Operators can read billing
  data; observers can read the usage ledger and capacity but nothing else in billing; venture staff have no access.
  The static API key cannot make billing changes.
- **Mark as paid** -- marking an invoice paid now requires an amount, a reference and the date received.
- **Payment gateways** -- a gateway that is not configured returns a clear error; simulated responses exist only in
  development.
- **Billing webhooks** -- the earlier push is replaced by a versioned envelope signed as
  `X-ErezAgent-Signature: t=<unix>,v1=<hex>` (HMAC-SHA256 over the timestamp, a dot and the raw body); update receivers
  built for the previous format. `POST .../send` queues the delivery, creation returns `201` and invalid input returns
  `422`. The earlier meter export and push endpoints are deprecated.
- **Revenue Center** -- revenue figures count paid events only, and the headline shows progress toward the Company
  priority target when one is set. Recurring revenue (MRR/ARR) appears only for contracted recurring subscriptions.
  Sample data and "0% of goal" placeholders are removed.
- **Foreign-currency payments** -- converted to USD with a stored exchange rate; without one, the USD figure is left
  empty and the original amount is kept. There is no built-in rate table.
- **Venture Commerce** -- a venture on metering creates subscriptions without a checkout, closes each billing period and
  creates the recurring draft; renew manually. Pelecard and Rapyd are not available there.
- **Capacity** -- user capacity counts active users only, so staff-only observer accounts do not use a full-user seat,
  and pending-payment subscriptions grant nothing. Revoking a staff member's last access when no full-user seat is free
  deactivates the account (its data is kept) and says so.
- **Company priority** -- the Company Foundation mission is now labeled "Company priority".
- **Launching an initiative** -- now creates an objective with a measurable metric and warns about a similar existing
  initiative.
- **Installers and rollback** -- rolling back to an earlier version now also reverts the database schema, lists what
  will be removed, asks for confirmation and writes a database backup first. The new images are pulled and the
  services stopped before the schema changes, and a schema revert that fails leaves the current version running with the
  backup restore command shown. Setup and health checks allow for a cold start of about two minutes.

- **Kubernetes chart** -- PostgreSQL and Redis are no longer installed by default: point `DATABASE_URL`, `APP_DATABASE_URL`
  and `REDIS_URL` at a PostgreSQL 16 with pgvector and a Redis 7 (see KUBERNETES.md). Image tags default to the chart's
  app version, migrations run as a post-install and pre-upgrade hook, pods use the runtime-default seccomp profile and
  drop all capabilities (the frontend keeps the four nginx needs; the sandbox executor keeps its default capabilities), and the ingress accepts uploads up to 250 MB.
  `helm dependency build ./helm` is now a documented first step and is checked in CI together with `helm lint` and
  `helm template`.
- **Frontend headers and caching** -- the frontend container sends Content-Security-Policy, X-Frame-Options,
  X-Content-Type-Options and Referrer-Policy itself, hides the nginx version, and marks only the hashed files under
  `/assets/` as immutable (the widget loader, service worker and icons revalidate on every load). Text-to-speech audio is
  allowed by the Content-Security-Policy.
- **Venture custom domains** -- a custom domain now serves only the customer portals (support, booking, business record
  and document collection), the support widget, the portal API routes they call and the files they load; every other path returns 404. Only the support
  portal can be embedded in another site.
- **Installers** -- the web installer now writes the current Caddy, Prometheus, Loki, Promtail, Tempo and Grafana
  configuration (it previously wrote an older embedded copy), and the deploy repository now carries `infrastructure/`.
  The command-line installers stop with a clear message when it is missing.
- **Observability** -- `LOKI_RETENTION_HOURS` now sets Loki's retention. The optional Playwright MCP sidecar listens on
  `127.0.0.1:3101` and its version is pinned.
- **Supply chain** -- release workflows pin third-party actions by commit, verify the gitleaks and Syft downloads by
  checksum, and use a read-only default token; flyctl in the api and worker images and Node.js in the sandbox utility image are pinned,
  checksum-verified releases. The nightly scan now fails on high or critical findings in shipped npm dependencies and also audits the sandbox executor and document
  renderer. Install and upgrade scripts print an informational line when no signing key is published.
### Fixed
- **Sign-in and request limits** -- rate limits count a request against a user only when its credential verifies, and
  otherwise against the client address. Repeated failed sign-ins lock the account for a short, growing time (the
  response is the same for unknown usernames), and authenticator codes are limited per user. The API trusts
  `X-Forwarded-For` only from private-range proxies (`127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`)
  and uses the right-most untrusted address. JSON and webhook requests over 10 MB return `413`.
- **Connector authorization** -- the OAuth `state` is now a single-use server-side value that must be completed by the
  same user and tenant that started it; the PKCE verifier stays on the server.
- **Startup checks** -- outside development the API and worker refuse to start with `DISABLE_AUTH=true`, and in
  production without `APP_DATABASE_URL` (add it to the `erezagent-secrets` Secret on Kubernetes; on Kubernetes this applies from 4.89.3: set
  `appDatabase.host` or add it to the Secret). On an install with more than one tenant the static API key is accepted only on health and
  system-status routes.
- **Hardening** -- the Twilio webhook rejects requests when no auth token is configured; unsubscribe links use a derived
  key (links already sent keep working); internal service tokens are compared in constant time;
  failed sign-ins for unknown usernames are no longer written to any tenant's audit trail; `GET /api/system/license`
  records a verification at most once an hour unless it changed; `/api/config/public` no longer returns `app_env`.
- **Install-wide administration on shared installs** -- on an install that hosts several client tenants, Backup
  Center, feature flags and the kill switch, secret rotation, installing the install-wide license, the background-job
  list, the exchange-rate refresh and the Obsidian sync are now limited to the install's home
  tenant (the owner role is required for Backup Center, feature flags and the kill switch, secret rotation, the install-wide
  license and the background-job list); a client tenant is refused. Single-tenant installs are unchanged. The shared document vault
  is separated per client (`tenants/<tenant-id>/`); files written before this release are treated as shared content of
  the home tenant.
- **Disaster-recovery secrets escrow** -- revealing the secrets now needs the owner's own password, is recorded in the
  audit log and works once; re-arm it with the password again, or automatically when an escrowed secret is rotated.
  `GET /api/backups/dr-secrets-escrow` now returns state only; use `POST .../reveal`. The static API key can no longer
  reveal the secrets, restore a backup or rotate secrets.
- Installing a license applies its limits and features, including under `LICENSE_MODE=evaluation`. A lapsed license shows
  the license-expired screen, and licensed installs no longer see the trial gate.
- Token usage and cost totals are attributed to the correct workspace and day.
- Revenue Center customers created from paid deals are attached to the right workspace.
- A repeated purchase webhook returns the original result instead of issuing a second license.
- Documents attached in Executive Office reach the command that uses them, and approval cards appear in the right
  session.
- Billing exports follow finalization time, so an invoice or statement finalized later is never skipped by a saved cursor.
  Payments and voids on the same invoice are applied one at a time, payments accept only the amounts a currency has, and
  a reversed payment frees its reference and undoes the subscription or add-on it activated.
- Statements: a finalized-period check, no overlapping periods for one scope, usage that arrives after finalization is
  shown on the statement, revisions keep your prices, and unpriced lines must be acknowledged before an invoice is
  finalized. Usage reports from license customers no longer count in your own totals.
- Issued invoices and recorded payments are protected in the database as well, an approved void or credit note whose
  apply failed is retried automatically, and only the owner can write billable usage events.
- **Migrations and indexes** -- each migration now commits on its own, so a fresh install no longer depends on the
  database's lock-table size, and the bundled PostgreSQL starts with `max_locks_per_transaction=256` (use at least 256 on
  an external PostgreSQL). Existing model-call rows are attributed by a background job after start-up instead of during
  the upgrade, so a large database starts quickly. Migration 545 adds indexes on the busiest tables' foreign keys and on
  the tenant column of 17 tables.
- **Health checks and shutdown** -- the API has a liveness endpoint (`/health/live`) separate from `/health`; Kubernetes
  uses the first for liveness and the second for readiness. The worker, connector and security health checks confirm the
  service is running, not only that Redis answers, and API and worker containers get a shutdown window so running work can
  finish (API 30 s, worker 2 minutes in Compose and 5 minutes in Kubernetes).
- **Backups** -- backing up a large database no longer fails at 5 minutes: the dump streams straight into a compressed file
  with a one-hour limit, and the database password is no longer passed on the command line. Scheduled backups start on
  time, a failed backup is retried after 30 minutes, and two runs of one policy cannot overlap. New alerts: worker down,
  worker heartbeat stale, last backup failed, and no backup in 36 hours.
- **Worker scheduling** -- scheduled jobs are spread across the hour (no minute starts more than ten) and the worker runs
  20 jobs at once instead of 10. Some jobs now run a few minutes after their former time; the schedule table is in Admin Guide
  section 16.

### Notes
- Usage statements and invoice drafts are not tax invoices. Check your local invoicing rules before sending them to
  customers.
- Stripe, PayPal, Rapyd and Pelecard: signature verification and event handling are covered by automated tests; none
  has been verified against a live account in this release. Billing Setup marks each gateway "Not yet verified with a
  live account"; use is not blocked, so run Test connection and a small real payment first.
- Hebrew documents and goal shaping were tested on small samples; try your own material before relying on them.
- Installs older than this release verify only licenses signed directly by the original vendor key.
- Usage reports are exported by the customer, hold aggregate figures only (no names) and are never sent automatically.

### Upgrade notes
- No manual steps for Docker Compose installs. Migrations 529-545 run automatically, and the upgrade scripts fill a blank `LICENSE_PUBLIC_KEY` with
  the vendor key without changing a value you set.
- A billing webhook that was allowed to reach a private network before this release shows "Re-approval required" and
  sends nothing private until you use "Request approval again" and approve it.
- Check any integration that used the earlier billing webhook push or the meter endpoints, and any script that marked
  invoices paid without details.
- Rolling back to an earlier version now removes the billing records created in this release (usage ledger, statements,
  invoices, payments and rendered documents). The script lists the changes, asks you to type `confirm` and writes a
  database dump first.
- The API container can take about two minutes to become healthy on a cold start; its health-check grace period is
  180 seconds.
- An external PostgreSQL needs `max_locks_per_transaction` of at least 256 (restart required); the bundled one is
  configured by the compose files and the Helm chart.
- Kubernetes: a release that runs the bundled PostgreSQL or Redis must add `--set postgresql.enabled=true` (and
  `--set redis.enabled=true`) with its image overrides to every `helm upgrade`, or move to an external database (see
  KUBERNETES.md); the new defaults would otherwise remove those StatefulSets.

## [v4.88.0] -- 2026-10-02

Business Twin Builder ("Build My Business"). Give ErezAgent your business material -- documents or a description -- and it
proposes an evidence-backed model of how the business operates. You review and approve it, ErezAgent configures the
platform from it, and later you change it by talking. Includes the staff roles, automation, customer portal and per-tenant
workforce changes it relies on.

### Added
- **Build My Business** -- a new page (Executive group; owners edit, operators and observers read) with Sources,
  Understanding, Preview, Decisions, Build, Operate and explain, History and Templates tabs. Upload a bundle of files (PDF,
  Word, Excel, PowerPoint, CSV, Markdown, text, email and images; scanned PDFs are read with a vision model) or describe the
  business in text. A local cost estimate is shown before analysis, and the owner confirms above a threshold.
- **Evidence-backed understanding** -- each proposed item (process, record type, role, stage, document requirement, form,
  signature, task template, approval, SLA, rule, workflow, communication, appointment type, KPI, risk and more) is tagged
  Verified (the source quote is found in the document text), Inferred, Assumption or Missing. Items that do not validate
  against the platform stay as gaps and cannot be approved. A value hypothesis with checkable assumptions is required.
- **Preview and decisions** -- per-section previews label what is AI-assisted, deterministic or needs human approval, check
  dependencies, show capability readiness (operational, configured, disabled, unavailable), classify each item as an existing
  capability, reusable template, configuration plus small extension, or custom software, and show the staff and customer
  experience per role. Approve, reject, edit, request clarification or regenerate per item or section.
- **Change sets** -- approved items become one change set, approved by an owner and pinned to a version. An impact analysis
  (counts only, never record content) covers affected record types, active records per stage, rules, portal
  configurations, workflows, role changes, customer exposure and reversibility. When records are affected you choose new
  records only, migrate existing, or cancel. Significant changes get an advisory Executive Board review.
- **Governed apply and rollback** -- each step runs as a governed execution run with read-back verification, is resumable and
  honors the kill switch; connectors are never activated automatically. Rollback is itself a change set through the same
  approval, and irreversible steps are labeled before approval.
- **Drift detection** -- a periodic check compares applied items with the live configuration; changes made outside the Twin
  are flagged and raise an attention signal. Nothing is fixed automatically.
- **Record migration** -- preview, resumable batch migration of existing records between record-type versions, and revert
  with conflict detection. It never fires rules, workflows or notifications and runs only from an approved change set.
- **Solution templates** -- promote selected items to a reusable template through an allow-list sanitizer (no identifiers,
  contact details, documents, credentials, customers or staff). The owner acknowledges the sanitization report; installing a
  template creates a draft that still goes through preview and approval. Platform templates are read-only to tenants.
- **Customer Solution Delivery** -- `POST /api/missions/{id}/twin/propose` builds a Twin proposal from approved requirements.
  Configuration-only requirements no longer generate a standalone application.
- **Executive Office** -- chat and voice can summarize the business, explain a process (read-only) and draft a change request
  (owner only; never applied from chat). Two new skills, `explain-business-process` and `propose-business-change`, are also
  available through the Inbound MCP gateway. The active, approved Twin is added to agent prompts, Board deliberation and the
  governance reviews for that venture.
- **Venture staff roles** -- named role definitions per venture control visible, creatable and editable record types, allowed
  target stages, record scope (all or assigned), pages and actions, and field visibility. Owners manage them under
  `/api/ventures/{id}/staff-roles`; staff without a role definition behave as before. Staff can read workspace views.
- **Automation** -- rules can create tasks, send governed messages, add document requirements, invoke skills and request
  signatures, and time-based conditions (days in stage, since update, since creation) are evaluated every 30 minutes. The
  internal workflow engine has the same step types, validates workflows, keeps versions with restore, and enforces
  approval-required steps.
- **Conditional document requirements** -- checklist items can carry a condition and are reconciled when the record changes.
- **Customer portal** -- new components: stage progress, required documents, an editable customer form, messages, and
  record-linked requests.
- **Per-tenant AI workforce** -- core agents are shared templates; enabled state, status, budgets, default model, prompt
  override and department are per tenant (`PATCH /api/agents/{id}/config`, owner). `GET /api/agents` returns the merged values.
- **AI-analysis consent** -- Settings > Data & Privacy has an owner-controlled consent (off by default; redacted or local-only
  mode). Redaction now also covers Israeli ID numbers, IBANs, card numbers and international phone numbers on every
  document-to-model path.
- **Local vision model option** -- `qwen2.5vl` through Ollama is registered when Ollama is healthy.
- **Capability readiness API** -- `GET /api/capability-engine/requirements-readiness`.
- **Staff workspace views** -- the Twin can propose workspace views for staff roles; staff see only the components their role
  allows.
- **Environment keys** -- `TWIN_MAX_FILES_PER_BUNDLE`, `TWIN_MAX_BUNDLE_MB`, `TWIN_ANALYSIS_COST_CONFIRM_USD` and
  `TWIN_SOURCE_RETENTION_DAYS`; the installer known-keys list now holds 192 keys.
- **Background jobs** -- `analyze_business_bundle`, `purge_expired_twin_sources` (daily), `execute_twin_change_set`,
  `resume_twin_change_sets` (10 minutes), `detect_business_twin_drift_job` (6 hours) and `evaluate_time_based_rules_job`
  (30 minutes).
- **Events** -- `business_twin.analysis_completed`, `analysis_failed`, `approval_pending`, `apply_failed`, `applied` and
  `drift_detected`.

### Changed
- **Execution** -- actions with no registered handler report a clear error, and a test covers the whole action registry.
- **Approvals** -- rejection or expiry of a business policy now updates the policy, with a generic per-object expiry registry.
- **Record types** -- a new version copies rules and portal configurations forward (rules that no longer validate are copied as
  drafts), rules are validated against field and stage keys, and blueprint versions are unique per mission.
- **Requirements intake** -- long documents are chunked, truncation and parse problems are reported as warnings, and scanned
  PDFs are flagged; a failed intake marks the mission `intake_failed` and can be recovered by uploading again.
- **Business and company context** -- Business DNA is scoped to a venture, Company DNA is sanitized when written and labeled
  company-wide, and strategic lessons are venture-scoped in outward context.
- **Masking before AI analysis** -- identifiers (IDs, IBANs, cards, phones, emails, secrets) are now masked before owner
  documents reach AI providers on requirements intake and coverage, feasibility, blueprint generation, contract analysis,
  knowledge generation, document ingest, company and venture foundation extraction, writing style and meeting notes. These
  actions keep working without consent. In local-only mode they use a private local model, or return `409
  ai_analysis_private_resource_unavailable` when none is available; they never fall back to a cloud model. Masking
  recognizes Israeli ID numbers, IBANs, payment cards, phone numbers, email addresses and secrets; other countries' ID
  formats, bank account numbers that are not IBANs, personal names and free-text addresses are not detected.
- **Chat attachments** -- a document attached in Executive Office chat, the command bar or Agent Chat is masked on the
  server before the AI sees it (the text you type is never changed), and the response reports how many identifiers
  were masked. In local-only mode attachments are refused with a clear message (`409`), because chat can reach
  cloud-based skills.
- **Document ingest** -- masking is applied when a document is ingested, so the text stored and embedded for new memories
  holds masked identifiers; the original stays in the vault file. In local-only mode the embedding is generated locally
  and is not semantic.
- **Customer documents** -- classifying or extracting fields from images of customer-facing documents requires the owner's
  AI-analysis consent; text PDFs are classified with identifiers masked. Scanned PDFs with no text layer go to the
  Review Queue as unreadable.
- **Redaction** -- masking of very long inputs, such as base64 or minified text, runs quickly, and more forms are
  caught: unpadded and grouped Israeli ID numbers, IBANs in any case, and card numbers separated by spaces, dashes or dots.
- **Local-only mode** -- if a private (local) model fails, the request now fails instead of being retried on a cloud
  model. Business Twin analysis prompts are not cached.
- **Workflows** -- only an owner can change whether a workflow requires approval (`PATCH /api/workflows/{id}`, 403
  otherwise).
- **Executive Office** -- `propose-business-change` is owner-only for signed-in users (403 through the skill API), and the
  Board review snapshot attached to a change set is visible to owners and operators only.
- **Data export and erase** -- GDPR export and erase now use a registry of 24 tables with a guard test, and erase accepts a phone number.
  Erase replaces exactly what matched (case-insensitive, without touching neighbouring addresses), also covers the
  record-migration snapshot, and marks erased records as modified.
- **Organization graph** -- Twin entities are stored as a link layer, excluded from Board retrieval and freshness aging; the
  neighbour query and per-tenant freshness job were corrected.
- **Executive Office** -- action parameters from the UI are now delivered, so stage-change and task-assignment requests no
  longer re-ask; action buttons are restored on reload; voice replies use speakable text and navigate only to allowed routes.
- **Skill grants** -- grants for shared agents are visible to every tenant, and new tenants receive them.
- **Review queue** -- images skipped because AI-analysis consent is off appear under the reason `ai_analysis_consent_required`.
- **Images** -- `pypdfium2` was added to the API and worker images, and the worker image now includes the document
  parsers and the web framework package the new background jobs need; CI checks that the worker starts with only its own
  requirements.
- **Agent settings** -- an owner can clear an agent's daily token budget back to no limit and remove a prompt override
  (both still go through an approved change), and removing an agent from a department now takes effect. Background jobs
  that run a shared agent use the owner's workspace, so the owner's disable, budget and model choices apply to them.
- **Skill grants** -- an owner can revoke a seeded skill grant for their workspace only and grant it again later.
- **Staff access** -- document review, the review queue, downloads and checklists respect a staff role's record scope;
  changing who a task belongs to needs the assign-task action; staff dashboard record sections need the business-records
  page.
- **Workflows** -- steps triggered by a record event act on that record's own workspace only, and a failed step fails the
  run. An automatic rollback workflow runs without waiting for approval (started only by the engine, within the same
  workspace and venture).
- **Approvals** -- bulk approve skips approvals that are part of a chain or pinned to a change and reports why.
- **Business Twin** -- two change sets approved on the same base cannot both apply; an item is marked Verified only when a
  matching quote mentions it; workspace views it proposes use fixed data sources.

### Fixed
- Contract analysis uses the configured AI model.
- The Ollama health check reports provider status.
- Workflows marked as requiring approval pause for approval.
- Local-only refusals return `409` consistently (`403` stays for missing consent).

### Notes
- The Twin was run against a real model (Claude Sonnet 5.5) on three sample businesses, including a short Hebrew procedure, and the proposals were applied end to end. Large documents, scanned PDFs and local vision models have not been measured: try your own material before relying on it.
- The API container needs about two minutes to start on a 2-CPU host, so its health-check grace period is now 180 seconds in the compose files.
- Business-process explanations are written in English, including for Hebrew questions.
- In local-only mode, images are skipped unless a local vision model is available.
- Masking does not detect other countries' ID formats, bank account numbers that are not IBANs, names or free-text
  addresses. Knowledge stored from now on holds masked identifiers; memories written before this release are not
  re-masked, notes synced from an Obsidian vault are embedded by the external provider as written, and in local-only
  mode embeddings of ingested documents are generated locally and are not semantic.
- Photographed pages need the owner's consent to be read; until it is granted they appear in the Review Queue as
  "AI analysis needs owner consent".
- Legacy `.xls`, `.doc`, `.ppt` and `.msg` files are not supported; save them in the current format first.

### Upgrade notes
- No manual steps. New environment keys are appended to your `.env` with safe defaults and existing values are not changed.
- AI-analysis consent is off by default: until an owner grants it, image extraction and classification of customer documents
  go to the human review queue, and document text sent to AI providers is redacted.
- If you use local-only mode, run `ollama pull qwen2.5vl`.
- Agent status changes and shared-agent skill grants are owner-only; budgets, status and enabled state of core agents are now per tenant.
- Only owners can approve Twin change sets; operators and observers can read.
- Workflows that require approval pause for it, and unknown workflow step types are rejected.
- The API and worker images add `pypdfium2`; rebuild or pull the new images as usual.

## [v4.87.0] -- 2026-10-01

Production-readiness close-out following a second full review of releases v4.60.0 through v4.86.0. Users can now open
submitted documents, the owner/operator permission model is applied consistently, the data-retention job runs safely, and
the model catalog was re-verified against each provider's published pricing.

### Added
- **Open submitted files** -- the Document Review queue has a "View file" button and Business Records has a Download button
  on file fields. Downloads are limited to the caller's own tenant and ventures, and each one is recorded in the audit log.
- **Staff lookups** -- venture staff pick customers and ventures for incidents and appointments from the ones they are
  assigned to; the Incidents and Appointments pages now work end to end in a staff session.
- **Role-aware controls** -- actions only an owner may perform are shown disabled with "Owner role required", and a failed
  action is rolled back with the reason shown.
- **Revenue pipeline venture filter** -- the Revenue Center pipeline follows the selected venture.
- **Customer portal status views** -- a record's customer portal can now show a read-only task checklist, signature status
  and approval status. Tasks appear only when staff tick "Visible to customer"; the unused Messages component was removed
  (existing configurations that include it keep working).
- **Browser smoke tests** -- an opt-in end-to-end suite (and a non-blocking CI job) walks the owner, staff and observer flows.
- **Quality gates** -- SQL statements are validated against the real database in tests, environment keys must stay in sync
  across `env.example`, installers and upgrade scripts, tests may no longer leave data behind, and version and
  documentation consistency are checked automatically.

### Changed
- **Permissions** -- deleting, cancelling, disabling, revoking or rotating these records is now owner-only: missions,
  projects, contracts, revenue deals, sales companies, finance subscriptions, finops budgets, resources, strategy plans and
  autonomous rules, security pentest targets, agent policies, attribution chains, workflows, licensing API keys, custom
  domains, voice profiles, delegations, connector actions, business-policy breakers, capability-engine and configurable
  connectors, and secret rotation. Operators keep customers, customer-success customers, departments, MSP health records,
  growth campaigns and assets, sales leads, goal and AI-plan cancel, strategic-lesson archive and their own work items.
- **Data retention** -- the daily job deletes in batches (`RETENTION_DELETE_BATCH_SIZE`, default 5000) and runs only after a
  completed backup within `RETENTION_REQUIRE_BACKUP_WITHIN_HOURS` (default 48) unless backups are marked external; otherwise it
  skips and raises an attention signal. Audit logs are kept 730 days on the worker as on the API, push subscriptions are no
  longer purged by age, and jobs that depended on old events no longer re-run.
- **Google Calendar push** -- channels are registered automatically on installs with a public HTTPS address, every
  notification must carry the per-channel token, older channels are renewed once at worker start, and the 15-minute sync
  keeps appointments current if a renewal fails.
- **YouTube** -- a 403 response is classified (quota exceeded, API not enabled, insufficient scope) and shown in connector status.
- **Model catalog** -- prices, context windows and defaults were re-verified on 2026-10-01.
  Claude Fable 5.1 is now priced at its published rate, Gemini 2.0 defaults moved to current models, and Google Pro-tier
  defaults use Gemini 3.1 Pro. Migration 502 refreshes seeded defaults on installed systems and leaves values you customized.
- **Installers and upgrades** -- the known-keys list grew from 123 to 188 keys across the shell, PowerShell and web
  installers; upgrade, rollback and install scripts repair ownership of the data volumes; the Helm chart gains shared storage
  for documents and generated assets (`vaultStorage`, `assetsStorage`).
- **Accessibility** -- the strict accessibility lint now covers 20+ additional pages and components, and the CRM merge uses a
  customer search picker, staff revoke asks for confirmation, and dashboard bottlenecks show record-type names.
- **Mobile** -- the mobile app version now follows the product version.
- **Code quality** -- return types are parameterised (`dict[str, Any]`) across the backend, and older migrations recreate
  row-level-security policies safely if re-run.

### Fixed
- System Health component counts are computed and cached per tenant.
- Revenue Center, Doctrine and Venture Commerce pages show load errors and no longer show stale data after switching ventures.
- A staff session no longer loops back to the login page, and the staff incident form sends its venture.
- Appointment outcome extraction returns its result to the Appointments page (it is now run through `POST /api/appointments/{id}/outcome/extract`) and the saved outcome is stored correctly in the skill invocation record.
- Worker jobs that loop over tenants skip a tenant deleted mid-run instead of failing the whole run.
- Improvement-audit events are now recorded.
- Voice and Obsidian error responses no longer include internal exception text; file-path checks were tightened.
- Domain claiming is owner-only, matching its documentation.
- Documentation: the data-policy description now matches what the retention job actually enforces, and role descriptions
  no longer say operators approve actions or execute agents.

### Notes
- AI appointment-outcome extraction is available in a staff session for appointments in the staff member's own ventures; it saves a draft that a person still confirms.
- Some vendor values are not published; the model catalog marks them as unverified.

### Upgrade notes
- **Environment** -- new keys are appended to your `.env` with safe defaults and existing values are never changed. If you
  take backups outside ErezAgent, mark them as external or set `RETENTION_REQUIRE_BACKUP_WITHIN_HOURS`, because the retention
  job now waits for a completed backup. `LICENSE_MODE` is added as `evaluation` when missing, never `dev`.
- **Kubernetes (Helm)** -- the chart now mounts two shared `ReadWriteMany` volumes, `<release>-vault` and `<release>-assets`.
  Check that your storage class supports `ReadWriteMany` before `helm upgrade`. With `enabled: false`, set `existingClaim`
  to your own volume; leaving it empty uses a per-pod `emptyDir` that is not shared between `api` and `worker`.
- **Telegram approvals** -- the Approve/Reject buttons now need `TELEGRAM_WEBHOOK_SECRET` (register the webhook with the same
  `secret_token`) and `TELEGRAM_OWNER_CHAT_ID`. Without them the buttons stay inactive and the readiness check names what is
  missing. A button press must come from the owner's own Telegram user, and approvals that need a named approver
  (chain or role-gated steps), and refunds, are decided in the web app. Readiness also reports Telegram approvals and
  embeddings (an embedding failure clears after 15 minutes; mock installs show not applicable).
- **Approval expiry** -- a request that does not set its own expiry now follows its risk level: critical 12 hours (was 24),
  high 24 hours, medium 48 hours (was 24), low 72 hours. Adjust with `APPROVAL_TIMEOUT_CRITICAL_HOURS`, `_HIGH_`, `_MEDIUM_`
  and `_LOW_`.
- **Model defaults** -- migration 502 refreshes seeded model prices, context windows and defaults on installed systems;
  values you customized are left as they are.
- **Migrations 503-505** -- 503 scopes System Health snapshots to your account (on an install with several accounts,
  older snapshots that cannot be attributed are hidden from account sessions; a single-account install keeps them all) and
  assigns previously unattributed Gmail and Telegram sync memories on a single-account install. 504 limits writes to the
  shared AI resource and capability catalog to platform-level processes. 505 sets aside such unattributed memories on an
  install with several accounts (flagged and hidden from account sessions, never deleted). All three have a working downgrade.
- **Tracing** -- `OTEL_TRACES_SAMPLER_RATIO` (default `1.0`, every trace) sets the fraction of traces recorded.
- **Rollback** -- `installer/rollback.ps1` is new and matches `rollback.sh` (both accept only a `MAJOR.MINOR.PATCH` version). A
  failed upgrade now reverts the database schema only to the revision recorded before its migrations ran.
- **Google Ads lead forms** -- on an install with several accounts, point the webhook at
  `POST /api/webhooks/google-leads/{tenant_id}`; the bare URL is accepted only on a single-account install and otherwise
  returns 503.
- **Users and approvals** -- an owner assigns approver roles with `PATCH /api/users/{id}/approver-roles` (password
  confirmation required; `GET /api/users/approver-roles/known` lists the valid roles). Trial activation accepts only the
  documented trial types and a mismatched machine fingerprint returns 409. Shared model-catalog entries cannot be edited on an
  install with several accounts (409, "create your own entry").
- **Observers** -- chat and command requests that change data are refused for the read-only Observer role (launching a venture
  or app build, approving or rejecting, changing a stage, assigning a task, requesting a signature or documents, sending a
  reminder, scheduling an appointment). Questions and read-only lookups keep working.
- **Owner-only actions added in this release** -- besides the deletes and cancellations above: running an agent
  (`POST /api/agents/{id}/execute`), workforce action approve and reject, decision verification, self-improvement approve,
  reject and review trigger, prompt create and activate, agent permission policies and capability changes, autonomous-rule
  create, edit and learn, cost-routing, cache and budget changes, connector and deploy-provider connect and rotate,
  capability-engine deactivate, resource and capability changes, creating, shutting down, funding and advancing a venture,
  governance triggers, decisions and capital plans, AI-plan approval, licensing issue, revoke, provider-open and edit (plus products, editions, customers and API keys), the platform-license
  lists, the Ollama connection test, and reading the Obsidian vault over the API.
- **Behavior changes** -- autonomous rules cover at most medium risk and auto-approve rules need a trust level of at least
  0.55; the Ollama connection test only reaches the configured Ollama host or public hostnames; agent capability changes go
  through an approved proposal; the Company Foundation seed endpoint needs a configured API key; `/api/conversations` is no
  longer open to observers; list endpoints have bounded page sizes; error responses no longer include internal exception text.
- **Integrations and billing** -- Pelecard recurring charges record a draft invoice first and are not retried when the outcome
  is unknown; Stripe invoices use idempotency keys, a pinned API version and decimal rounding. Gmail, notification, trial,
  support-mailbox and document-intake jobs use each account's own credentials. The retention "paused" signal is raised per
  account, and "backups are external" is honored only when every account has declared it. Calendar channel tokens are stored
  hashed (existing channels keep working). Sandbox commands are validated and quoted.
- **Interface** -- the strict accessibility lint now applies to every page without an exceptions list; in-app dialogs replace
  browser confirm and prompt boxes; controls are role-aware, with an approver-roles editor on the Users page; a staff session
  with an expired cookie returns to the login page. The mobile approval screen sends the reason, respects roles and handles
  expired sessions. Dead "Add Rule" and "New Chain" buttons were removed, and trust percentages, due dates, currency values and
  Agent Network controls display correctly.
- **Documentation** -- the in-app Docs page serves the same ten guides.

## [v4.86.0] -- 2026-10-01

Production-readiness improvements: a new Venture Commerce page, a Provider Spend/Balance card, and
reliability and data-scoping refinements.

### Added
- **Venture Commerce** page -- manage a venture's own products, subscriptions, and refunds for
  its own customers directly from the UI, instead of needing the API.
- **Provider Spend/Balance** card on the AI Resources page's Usage & Cost tab, showing each
  configured provider's real reported spend or balance.
- A real pre-submit conflict preview on Operating Doctrine's rule form.
- **Customer document portal** page, so a customer can check their document checklist and
  upload files from the link in their business-record portal.
- Venture staff accounts now get their own focused workspace after sign-in (My Work, Business
  Records, Document Review, Incidents, Appointments), with a dedicated sign-out.
- Grok 4.7 is selectable in the AI resource catalog alongside the other xAI models.
- Uploads are size-limited consistently across the system and rejected before the file is read
  in full (documents and Evernote imports are now capped at 50 MB).

### Fixed
- Executive Office chat lookups for "what's currently on screen" are now scoped to your
  account.
- Record-type definitions shown to venture staff are now scoped to their own venture, like
  every other staff-facing read.
- Each business-record automation rule runs and is logged independently.
- Google Calendar notifications are now verified per channel, consistent with the other
  inbound webhooks.
- A business record type's Customer Portal configuration is now versioned per venture, rather
  than sharing one version counter across every venture using that type.
- A few small fixes: a deep link to a record that is no longer available now clears itself
  from the URL instead of lingering; company and venture health lookups are scoped to your own
  account.
- The read-only Observer role is now enforced centrally on every authenticated route, in
  addition to the per-route checks. Chat, voice, search, previews, and account self-service
  stay available to observers.
- Venture staff now see their own venture's customers, record types, templates, and
  appointment types when creating checklists, appointments, tasks, records, and incidents;
  document uploads must reference a requirement from the same checklist.
- Several background jobs and checks were refined.
- Payment amounts from Stripe, Pelecard, and Facebook are rounded rather than truncated;
  refund dispatch, document-request sends, and CRM import apply are now idempotent.
- Sandbox environment values are safely quoted; WhatsApp credential lookup runs under its
  own tenant; Perplexity calls are recorded in model-call logging.
- Business Records, My Work, Operational Dashboard, Venture Commerce, CRM Workspace, and
  Document Review pages now show real load errors, keep their filters after a save, and no
  longer show stale data after switching ventures.

## [v4.85.0] -- 2026-09-30

Operational App Runtime (release 2 of 2): a new My Work view, a sectioned view for each business
record, an Operational Dashboard, and a real customer-facing portal for sharing a business record
with your customer -- built on top of the venture staff accounts release 1 shipped.

### Added
- **My Work**: a single place to see everything you personally own across tasks, waiting-on items,
  and pending approvals.
- **Business Record workspace**: opening a record now also shows its linked tasks, appointments,
  approvals, and full stage history in one place.
- **Operational Dashboard**: which records have gone quiet, where records are piling up by stage,
  and which team members are carrying the most open work.
- **Customer Portal for business records**: share a secure, branded link so a customer can view
  their own record's details -- verified the same way our support and booking portals already are.
- Six governed actions -- changing a record's stage, requesting a signature, requesting or
  reminding for documents, scheduling an appointment, and reassigning a task -- are now reachable
  from Executive Office chat and voice, and from any connected MCP client, all through the same
  approval-gated path.
- GPT-6.1 Sol joins the AI Resource Manager's selectable model catalog and becomes the new default for OpenAI's premium-reasoning tier, succeeding GPT-6 Sol at the same price.

## [v4.84.0] -- 2026-09-30

Venture-Scoped Staff Identity (release 1 of 2, Operational App Runtime program): invite
operational staff scoped to one venture, so a customer's employees can log in and do their daily
work without needing a full ErezAgent admin account.

### Added
- **Venture staff invites**: from each venture's own Staff panel, invite someone by email as a
  Staff Member or Staff Manager. They set their own password from the invite link and log in
  through the normal sign-in page from then on.
- **Real venture-only access**: a staff account can read and write that one venture's business
  records, review and act on customer-submitted documents, manage support cases, and view/manage
  appointments and tasks -- and nothing from any other venture, even one you also own.
- **Staff seat limits**: a tenant-wide total plus an optional per-venture cap, so different
  ventures can be given different staff headcounts.
- Revoking a staff member's access takes effect on their very next request.

### Fixed
- Additional access-control and input-validation hardening for venture staff accounts, and refreshed version numbers in the Helm chart and guides.

## [v4.83.0] -- 2026-09-29

Configuration Intelligence & Packaging Layer (Release 4 of 4, final): ask AI to draft a business
record type for you, install a ready-made template instead of building one from scratch, and pin
a stronger AI capability to a specific type's document extraction.

### Added
- **AI Configuration Assistant**: describe what you want to track in plain language and AI drafts
  a complete record type (fields and stage workflow) for you to review and approve before it's
  created -- nothing is added to your account until you say yes.
- **Templates**: install a ready-made record type -- Vendor Onboarding, Client/Matter Intake, or
  Contract Review -- instead of building one from scratch. More can be added over time.
- **Preferred extraction capability**: optionally pin a specific AI capability to a record type's
  document-extraction calls, for when the default doesn't give you the quality you need.

### Fixed
- Additional tenant-scoping checks for record-type templates.

## [v4.82.0] -- 2026-09-29

Data Capture & Documents Layer (Release 3 of 4): attach files and collect e-signatures directly on
a business record, with AI-suggested field values from an uploaded document, cross-document
consistency checks, and expiry reminders.

### Added
- **File and signature fields**: two new field types for a business record type -- `file` (upload
  a document, stored the same secure way as every other document in the system) and `signature`
  (send it out for e-signature and track real status: sent, delivered, signed, declined).
- **E-signature**: request a signature on any uploaded document directly from a business record.
  Every request goes through the normal approval flow before it's actually sent, and status
  updates (delivered, signed, declined) come back automatically once the signer acts.
- **AI-suggested field values**: after uploading a document, ask AI to suggest values for the
  record's other fields based on what's in it. Suggestions are never applied automatically -- you
  review and accept or reject each one.
- **Document findings**: if two uploaded documents on the same record disagree on a value (for
  example, two different spellings of a name), or a document is approaching or past its expiry
  date, it's flagged for review.
- Executive Office chat/voice can now report a record's signature status and pending document
  findings, and answer "what documents need attention" across every business record.
- A customer's expiring document now shows up alongside their other "needs attention" items in
  Customer Operating Intelligence.
- EULA, Privacy Policy, and Data Policy updated with e-signature terms.

### Fixed
- Additional validation of signature status updates and of suggestion and finding actions.

## [v4.81.0] -- 2026-09-29

Business Process Automation Layer (Release 2 of 4): a deterministic rules engine over Business
Records, a real pause/resume `wait` step for workflows, and field-level permissions. Executive
Office chat/voice can now answer questions about your business records and recent automation.

### Added
- **Rules**: define automation rules on a business record type -- if its fields or stage match
  conditions you set (with AND/OR), automatically move it to another stage or hand it off to a
  teammate. Every match is kept in a history you can review from the new Rules panel.
- **Wait step for workflows**: a workflow can now genuinely pause for a set duration and resume
  exactly where it left off, not just run start-to-finish in one go.
- **Field-level permissions**: restrict a specific field on a record type to certain roles (for
  example, owner-only) -- restricted fields are hidden from other roles and can't be edited by them.
- Executive Office chat/voice can now answer "how many open records of type X", summarize a
  specific business record, and report what automation rules have done recently.

### Fixed
- The token-usage summary workflow step (`aggregate_tokens`) was updated to match the database.
- Workflow triggers are matched to the event's own account; editing an unrelated field on a record with role-restricted
  fields works as expected; chained rules are limited to a fixed depth.

## [v4.80.0] -- 2026-09-29

Business Records Engine (Release 1 of 4): a new, tenant-configurable business object -- define a
record type with custom fields and your own stage workflow, then create and track real records
against it. The foundation a planned series of releases (rules engine, workflow automation, forms,
e-signature) will build on.

### Added
- **Business Records**: a new "Business Records" page where you define your own record types --
  a name, a set of custom fields (text, number, date, checkbox, single-select, multi-select), and
  your own stage workflow (which stages exist, which one is first, which transitions are allowed,
  which are final). Create records against a type, fill in its fields, and move them through your
  declared stages -- every move is validated against the workflow you defined and kept in a full
  history.
- Editing a record type creates a new version rather than changing existing records' behavior --
  a record always keeps validating against the exact type version it was created under.

## [v4.79.0] -- 2026-09-29

Customer Operating Intelligence: turns the CRM Workspace into a Customer Operating Workspace --
what needs attention with each customer, backed by real evidence, plus an AI-generated brief and
Executive Office chat/voice support for customer questions. Also adds Claude Sonnet 5.5.

### Added
- **Needs Attention**: each customer now surfaces open findings (churn risk, renewal approaching,
  stalled deal, overdue document, SLA breach, payment issue, overdue follow-up), each with a
  confidence label (verified, inferred, or assumption) and, where applicable, a one-click action.
  A new portfolio-wide view lists every customer needing attention, filterable by venture, finding
  type, and severity.
- **AI Customer Brief**: generate a governed, versioned brief for any customer -- risk assessment
  and recommended focus, grounded only in real account data, with every section labeled verified,
  inferred, or missing. Available from the customer workspace and from Executive Office chat/voice.
- **Executive Office**: ask about a specific customer's findings, next actions, or commercial
  status by name (typed or spoken) even without having it open on screen; ask what's waiting on you
  vs. waiting on the customer; ask which customers need attention or which renewals are coming up.
- **Unified customer timeline**: one real activity timeline per customer spanning deals, support
  cases, documents, commerce, and appointments.
- **Claude Sonnet 5.5**: added to the model catalog and now the default for everyday planning
  tasks -- same price, faster per task.

### Changed
- The customer workspace now also shows commerce (subscriptions, disputes), document checklist
  status, and appointments alongside existing deals/projects/support data.

### Fixed
- Sending a document reminder reports its status (queued for your approval).
- Commerce activity (subscriptions, payments, disputes, refunds) now correctly links back to the
  customer it belongs to, so it actually appears in that customer's workspace and timeline.

## [v4.78.0] -- 2026-09-28

CRM Workspace + Customer Document Collection: unifies your existing customer data (deals,
projects, support cases, appointments, and any venture-commerce subscriptions) into one workspace,
plus a full document-request-and-collection workflow with real email and WhatsApp intake.

### Added
- **CRM Workspace**: search across customers and contacts, one unified view per customer (contacts,
  deals, projects, support cases, subscriptions, activity timeline, next actions), duplicate-
  contact/customer detection with a human-approved merge (never automatic), and CSV import with a
  dedup preview before anything is written. Scoped by venture the same way Customer Intelligence
  already is.
- **Document Collection**: create a reusable checklist of documents to request from a customer,
  track each one through a real status (missing, requested, received, needs review, accepted,
  rejected, waived) with a full audit trail -- a received file is never automatically marked
  accepted. AI proposes which requirement a received file matches, with a confidence score you can
  see; anything uncertain lands in a real review queue rather than being filed automatically.
- **Email and WhatsApp intake**: a customer can reply to a document request by email or WhatsApp,
  and the attachment is automatically picked up, matched, and classified. WhatsApp is a new
  connector -- connect it from the Connectors page.
- **Governed requests and reminders**: sending a document request or reminder always requires your
  approval first. Reminders respect quiet hours and per-contact opt-out, and the same reminder is
  never sent twice in a short window.
- **Customer portal**: your customers can now check their own document checklist status and upload
  files directly, from the same portal used for support and booking.

### Fixed
- The CRM Workspace includes an additional account check in the application layer.
- `tenant_subscriptions.customer_id` now has a proper database-level link to the customer record.
- Uploaded documents (email, WhatsApp, or portal) are now verified by their actual file content,
  not just the filename or claimed type.

## [v4.77.1] -- 2026-09-28

Patch release: two correctness fixes found in pre-release testing of v4.77.0, before it reached general availability.

### Fixed
- A fresh install's first-time database setup could fail partway through.
- The Gemini usage estimate on the AI Resources page could fail to load.

## [v4.77.0] -- 2026-09-28

LLM usage transparency, plus a full commerce release: platform billing gains cancellation, refunds, tax, and dispute handling; a new venture commerce system lets any venture sell its own subscriptions to its own customers.

### Added
- **LLM provider usage visibility**: the AI Resources page now shows real spend or remaining balance for each configured provider (Anthropic, OpenAI, xAI) alongside an honest confidence label, so you can see if you're about to run out of provider credit. Requires a separate Admin/Management key per provider (see `env.example`); Gemini has no such API, so it shows ErezAgent's own internal cost estimate instead.
- **Platform billing: cancellation, refunds, tax, disputes**. Subscriptions can now be cancelled immediately or at the end of the current billing period. Refunds go through a governed approval before any money moves, on Stripe, PayPal, Rapyd, and Pelecard. Tax is calculated by buyer country using your own configured rates by default, or a connected Avalara/Stripe Tax account if you prefer. Chargebacks and disputes are tracked automatically from Stripe/PayPal/Rapyd webhooks, or recorded manually for providers with no dispute API.
- **Venture Commerce**: any venture can now define its own products and prices and sell real subscriptions to its own customers, using that venture's own Stripe or PayPal account. Fully separate from platform billing -- a venture's data, customers, and payments never mix with another venture's or with your own ErezAgent subscription.
- **Metering-only billing mode**: a venture that already has its own external billing system can have ErezAgent meter usage only, without processing any payments itself.

### Fixed
- Pelecard subscriptions on the platform renew on schedule.
- Venture Commerce refunds and tax calculations use that venture's own connected credentials; platform-level refund
  approval is limited to the platform owner's instance; webhook error responses are uniform.

## [v4.76.0] -- 2026-09-27

Security hardening release. The admin error log is now scoped per tenant on shared installs, a web-installer dependency was
updated, and connectors that need re-authorization or a transient retry now recover more reliably. No new migrations.

## [v4.75.0] -- 2026-09-27

Commercial / Go-to-Market Department: a real, reusable orchestration and intelligence layer over the platform's existing Growth/Revenue/Product/Customer Success capabilities -- never a second Sales/Revenue/Marketing system. Backend and Growth-page frontend.

### Added
- A real GTM Motion registry (`gtm_motions`): founder-led, product-led, outbound, inbound, enterprise direct, implementation-led, partner, MSP/channel, reseller, referral, managed service, marketplace, or other -- each with a real evidence-confidence state (unknown/assumption/inference/evidenced) and an optional link into the existing decision-assumption tracking.
- Real Segment/ICP (`gtm_segments`) and Offer/Positioning (`gtm_offers`) entities, closing two genuine gaps (no relational Segment concept existed anywhere; Offer/Positioning was one unversioned free-text field).
- Motion/offer/segment attribution and `project_id` scoping added to `growth_experiments`, `campaigns`, `revenue_campaigns`, and `deals`.
- A real per-customer activation ledger (`customers.activated_at`), with which milestone counts as "activated" governed per business via Operating Doctrine (`gtm.activation_milestone`) -- never hardcoded.
- Real objection-pattern detection: recurring sales objections are captured as product signals and clustered with the existing similarity engine, surfacing a real "repeated objection" finding without a new pipeline.
- Real per-stage deal history (`deal_stage_history`) and a real sales-cycle-duration metric, computed from actual stage transitions instead of a coarse proxy.
- Honest actual-vs-planned spend labeling on growth experiments (`actual_spend_usd`/`spend_source`) -- economics figures are now explicitly marked as verified spend or a planned budget, never presented as the same thing.
- A unified commercial intelligence layer: active motions/offers/segments, funnel, channel economics, motion comparison, channel/offer mismatches, ICP behavior shifts, real expansion candidates, and missing-evidence gaps -- all computed from existing data, reusing the existing CAC/ROI engine as-is.
- This commercial intelligence now reaches Executive Board deliberation as real evidence, and a new `gtm_summary` chat/voice intent answers "how's our go-to-market doing" from real data.
- `partnership-bd-agent` and the CRO agent can now run real growth experiments (previously only the CMO agent could); one new skill, `analyze-gtm-performance`, synthesizes bottlenecks, motion comparisons, and recommended next experiments from the real summary above.
- Real venture/project scoping added to `strategic_lessons` for every department (Revenue, Finance, Customers, and now Commercial), plus a real "renewed"/"expanded" learning outcome for customer lessons -- previously only churn had a real outcome-learning path.
- A real "meeting-to-close" link (`appointments.deal_id`), resolved from the appointment's own customer or lead, never guessed.
- A new "Go-to-Market" section on the Growth page's Intelligence tab showing active motions and open commercial risks.

### Fixed
- Negative-sentiment social messages are now captured as product signals.
- A connector that needs re-authorization during the twice-daily background sync now sends a real owner notification instead of failing without notice.

## [v4.74.0] -- 2026-09-26

Support Department 2.0: a general-purpose, tenant/venture/project-scoped AI support operating system, retrofitted onto Customer Support Operations. Backend and service layer only -- no frontend changes.

### Added
- A real support case lifecycle: `incidents.status` now covers 16 states (open, analyzing, classified, diagnosing, proposed_resolution, action_waiting, verification, waiting_customer, waiting_human, waiting_engineering, known_incident, duplicate, reopened, resolved, closed, false_positive), enforced by a database CHECK constraint. Every status change goes through one `case_repo.transition_status()` path, with a new `case_status_history` table recording the full audit trail.
- Case resolution now requires real evidence verification (the `support-resolution-verification` skill) before a case can be marked resolved; an unverified resolution lands in `proposed_resolution` instead.
- Real triage severity and SLA: urgency now maps to `incidents.severity`, and `sla_deadline_at` is set from a governed doctrine-based SLA policy (`support.sla.p1_hours` / `p2_hours` / `p3_hours`).
- Real evidence-gathering diagnosis for defect/incident cases -- connector health, recent platform errors, and similar past cases -- grounds AI-drafted replies instead of a blind free-form draft.
- Three new governed remediation actions: `support.connector.reconnect` (human-approved force-refresh of a connector credential), `support.diagnostic.rerun` (a bounded read-only health check), and `support.runbook.execute_step` (a real audit trail for an approved incident runbook step).
- A real escalation package: a new `support_escalations` table capturing evidence, attempted resolutions, and suspected cause; a human-fallback path (via the existing `hand_off_to_human` primitive) when no AI specialist agent exists for a category; sensitive-content scanning before any reply drafts; and identity-verification gating before billing-specific responses.
- A new support knowledge base (`support_knowledge` table): a verified case resolution can produce a candidate FAQ entry, always unverified until a human approves it, ranked by pgvector similarity project- then venture- then tenant-wide.
- A new `support_summary` chat/voice intent for founder Q&A over real support data.
- Three new specialist skills (product how-to, installation/deployment, onboarding guidance), and four previously-registered-but-unused skills now wired into real call sites.

### Fixed
- Support metrics now filter by venture correctly; escalation rate and reopen rate are now computed from real data instead of a placeholder.
- The support email sync job now uses an overlap-guard lock and bounded per-message dead-lettering, with per-venture rate limiting, to hold up under scale.

### Changed

## [v4.73.0] -- 2026-09-26

A full production-readiness hardening pass across background jobs, connectors, and several routers.

### Added
- A subscription downgrade now completes automatically at renewal instead of staying pending indefinitely.
- Competitive intelligence findings now reach Executive Board reviews.
- A one-time professional-services charge (onboarding, migration, training, etc.) can now be billed against a subscription, and a competitor price observation can be recorded manually.
- Several background jobs gained overlap-guard locks and per-tenant scoping for more consistent, isolated results.

### Fixed
- Social connectors now report a real failure clearly instead of returning no results when a credential expires or a request is rejected.
- Mobile push notifications are now targeted to the right device instead of broadcasting to every registered device on the install.
- Several routers now correctly scope reads and writes to the selected venture/tenant.
- A handful of owner-only actions (webhook test sends, a vault-file delete, a security-finding status change) now correctly require the owner role.
- A support case's chat, a mobile build, and a project scaffold now narrate a real failure into the conversation and register it for retry, instead of the run reporting success.
- The daily executive briefing now generates and stores a real, separate briefing per company/venture instead of the day's most recently generated one overwriting every other one.

### Changed
- Routine dependency version updates across backend services and the frontend test toolchain, plus a base-image `pip` upgrade in every backend Docker image.
- Several long-unused internal functions were removed; a couple of genuinely useful ones were connected instead of deleted.
- Reworded several recent release-note entries (v4.53.0-v4.62.0) to describe fixes plainly -- what's true now -- without narrating how long an issue existed or exactly how it failed.

## [v4.72.0] -- 2026-09-25

Customer Success venture isolation, Marketing/Social Media department reviews, dependency updates, and an opt-in WebMCP flag for generated sites.

### Added
- Customer Success now records whether each churn-risk prediction turned out to be right when a customer actually leaves, so the assessment improves over time.
- Social Media gained a new on-demand "check for new engagement now" capability, instead of only ever checking automatically every 10 minutes.
- Site scaffolding gained an optional, off-by-default flag that annotates a generated site's interactive elements for the emerging WebMCP standard.

### Fixed
- Customer Intelligence and Customer Success now respect the selected venture consistently -- customer and support-case data now scope correctly when a venture is selected.
- A connected LinkedIn account now refreshes its own access automatically instead of needing to be manually reconnected.
- LinkedIn comment checking now reads from your account's own recent posts instead of a call shape that never returned results.

### Changed
- Routine dependency version updates, including test-tooling upgrades.

## [v4.71.0] -- 2026-09-25

Security cleanup, opportunity diversity, and a licensing hardening fix.

### Added
- Opportunity discovery now takes your company's real mission and identity into account when researching, and recognizes when two ideas from the same request are really the same opportunity restated -- keeping the stronger one instead of listing both.
- Value Hunter now shows a proper category label for market-discovered opportunities instead of a blank one, and routes them through the same Board-review step every other AI-discovered opportunity already goes through before approval.

### Fixed
- An internal developer guide is no longer reachable from the public docs viewer.
- A self-hosted license with a missing or invalid signature is now blocked instead of allowed through.
- A wrong environment variable name meant a documented embedding-model setting had no effect; renamed to the one the system actually reads.
- A caching bug meant opportunity discovery could reuse a completely unrelated earlier result instead of researching each request fresh; fixed so it always researches fresh now.

## [v4.70.0] -- 2026-09-25

Project & Customer Ambient Context: ask Executive Office to summarize a project or customer while you're looking at it, without naming it.

### Added
- Executive Office can now summarize a project or customer directly from chat, using whichever one you currently have open -- real requirements, deployment status, and file activity for a project; real health, open cases, and open success tasks for a customer.
- Projects and Customer Intelligence can now be linked to directly from a specific item, the same way Mission Control and Approval Center already could.

## [v4.69.0] -- 2026-09-25

Full Skill Confirmation-Gate Audit: every AI skill was reviewed for whether it correctly asks for your approval before running.

### Changed
- Creating a project scaffold or generating project code from chat now requires your approval first, the same as every other consequential action.
- Two support skills that only ever draft a reply -- never commit to a refund or charge -- no longer ask for approval unnecessarily.
- A few skills had their risk label corrected to match what they actually do; this tightens when a local development session auto-approves a real code commit.

## [v4.68.0] -- 2026-09-24

Executive Office as the Primary Operating Interface: chat now shares the command bar's real deterministic actions, explains a blocker before sending you elsewhere, and requires your confirmation before creating a mission or starting a Board deliberation.

### Added
- Executive Office chat can now directly run a readiness check, explain what's blocking a venture or the company, or summarize your company, a venture, or a mission -- real answers built from existing data, never guessed.
- Executive Office chat gained the same real actions the command bar already had: switch venture, approve or reject an approval, launch a venture, and build a mobile app -- previously only the command bar could do these without falling back to a generic reply.
- A real "Explain" action on Business Pulse items and the Getting to First Value indicator, so you can ask what's blocking something with one click.
- Approval Center and Capability Engine can now be linked to directly from a specific item, the same way Mission Control already could.
- Company Foundation is now included in every Executive Office conversation, not only Board deliberations.

### Changed
- Creating a mission or starting a Board deliberation from chat now requires your approval first, the same as every other consequential action in the system.

### Fixed
- The background job that records agent decisions no longer logs a repeating warning for the system's internal readiness-check probe, which has no agent attached to it.

## [v4.67.0] -- 2026-09-24

Guided First-Value Journey: Executive Office now shows exactly where you are on the path to your first real business outcome, and the one next step that matters most.

### Added
- A small, persistent indicator in Executive Office shows the single most important next step -- activate your Company Foundation, create your first venture or objective, connect a capability, convene the Executive Board, or review a pending approval -- with a direct link. It disappears once your first real, measurable outcome is recorded.
- A new "Time to First Value" measurement tracks nine real milestones from install through your first measurable outcome, each backfilled from your account's own real history rather than starting fresh.

### Fixed
- Five backend regression tests that could fail under certain test-runner configurations now pass reliably, matching the loop-scope convention already used by the rest of the suite.

## [v4.66.0] -- 2026-09-24

"What Needs Me Now": Business Pulse now explains the real reason behind what needs your attention, and collapses related symptoms into one clear item instead of several.

### Added
- Business Pulse items now show which venture/mission they belong to and, when the real cause is known, exactly what to fix and a direct link to fix it -- for example, "Mission 'Q4 Outbound' is blocked because Gmail is not operational" instead of three separate, unexplained alerts for the same underlying issue.
- "Already Handled" now shows a real, specific description of what ErezAgent did autonomously (which action ran, which task or mission it created) instead of always being empty.
- Two new signals now reach Business Pulse: a meaningful venture health score drop, and a blocked security posture gate.
- A dismiss control on each Business Pulse item, correctly clearing every related signal when several were combined into one item.

### Fixed
- A security-critical event (a critical CVE, a tripped circuit breaker) is now correctly classified at the highest urgency level -- the matching rule was comparing against event names the system doesn't actually use, so this never triggered as intended.

## [v4.65.0] -- 2026-09-24

Customer Readiness Check: a real answer to "is this installation actually ready to operate," not just a checklist of what's configured.

### Added
- A new Readiness tab in System Health reports READY, READY WITH ACTIONS REQUIRED, or NOT READY, backed by real checks across core platform, AI providers, the Executive Board, execution/approvals, capabilities, notifications, security, and backup -- each item states VERIFIED, CONFIGURED BUT NOT VERIFIED, NOT CONFIGURED, FAILED, or NOT APPLICABLE, never a bare pass/fail. A feature is never reported ready just because its database row exists.
- A real AI provider connectivity check: a minimal real call to each provider you've configured, confirming it's actually reachable right now -- previously nothing in the system ever verified a key beyond its format.
- "Run Check Now" (owner-only) triggers a fresh check on demand; it also runs automatically after a fresh install and after a real upgrade.


## [v4.64.0] -- 2026-09-23

Venture Foundation: give each of your businesses its own identity, alongside your general Company Foundation.

### Added
- Each venture can now have its own Foundation -- its own mission, target market, and business model -- separate from your general Company Foundation. Open it from a "Foundation" button on that venture's card in Ventures.
- A venture's Foundation can be created automatically: when the Executive Board researches and recommends a path that becomes a real venture, a draft Foundation is created from that same recommendation for you to review -- it never activates automatically.
- A "Set as Venture Foundation" button in Executive Office chat, next to "Set as Company Mission," when a venture is currently in focus -- extracts a structured Foundation from an attached document for that venture.
- Board deliberations, individual agent actions, and customer-facing documents for a specific venture now reflect that venture's own Foundation, alongside your general Company Foundation, not instead of it.


## [v4.63.0] -- 2026-09-23

Chat-to-Company-Mission Bridge: turn an uploaded strategy document into a real Company Mission you can review and activate.

### Added
- A "Set as Company Mission" button next to a document attached in Executive Office chat, alongside the existing "Start Customer Solution" button. It extracts a structured mission (headline, primary metric, target, deadline, key results, constraints) from the document and creates a draft in Company Foundation for review -- it never activates automatically.
- An Edit button on draft strategic priorities in Company Foundation, so you can correct an extracted (or hand-entered) draft's fields before activating it, instead of only being able to accept it as-is or start over.
- Draft strategic priorities are now visible and activatable in Company Foundation even before any strategic priority has ever been active -- previously they were only reachable once one already was.

### Fixed
- Every Company Foundation write action (creating, editing, activating, or pivoting a Constitution or Strategic Priority) is now restricted to the account owner. Previously any authenticated role could change these.


## [v4.62.0] -- 2026-09-23

Model Gateway Consolidation: one real system decides which AI model handles which job, replacing six overlapping mechanisms that had grown up independently over time.

### Fixed
- A customer who connects only one AI provider (any of them -- Anthropic, OpenAI, Google, or another) now gets correct behavior everywhere: every kind of task resolves to that provider's own model, both normally and when falling back after an error. Previously this worked by accident for some setups and could quietly fail for others, including a customer whose only connected provider was added through Settings rather than the server's own configuration.
- If your primary AI provider has an outage, ErezAgent now retries against another connected provider for every kind of task. Before this release, automatic retry only worked for a handful of built-in task categories; most real requests had no retry at all and simply failed.
- Fixed a broken internal call that was preventing competitive intelligence scanning and pattern mining from past decisions from completing -- both background analyses now run correctly and produce real results.
- A launched venture's "brand identity" step, and several board-level review and analysis steps, now clearly state which AI model handled them, instead of quietly being overridden by an unrelated setting in some cases.
- Real usage cost for two current Google Gemini models was under-reported (they were missing their own pricing entry and fell back to a generic rate roughly a fifth of the real cost) -- affects budget enforcement and cost dashboards, not what you were actually billed by Google. Fixed before this release shipped, found by its own pre-ship review.

### Changed
- Every agent's configured AI model (set per-agent, visible and editable in Agent Network) continues to take priority exactly as before -- this release changes how the system falls back and adapts when that's not possible, never what an agent is deliberately configured to use.
- Two environment variables (`DEFAULT_MODEL`, `LLM_MODEL_DELIBERATION`) are retired -- both are superseded by the same governed, admin-editable Model Routing Policies table (Cost Intelligence) that already existed for other task categories.
- Adding a new AI model to the system now only requires updating its provider's own pricing entry -- cost and context-window data used to be hand-copied in up to four separate places.


## [v4.61.0] -- 2026-09-23

AI Model Gateway additions plus a tenant-isolation/RLS backlog closeout.

### Added
- Claude Opus 5.5, GPT-6 Sol, and GPT-6 Luna join the AI Resource Manager's selectable model catalog. No agent's default model assignment changes -- these are new options, not a new default.

### Changed
- The RLS diagnostic endpoint (`/api/tenants/rls-status`) now also reports any table with a real tenant column but no Row-Level Security policy enabled, queried live against the database instead of approximated from migration files. Run against production as part of this release: zero tables found missing RLS, closing out a backlog item tracked across several prior releases.
- The Company Foundation installer's `/seed` endpoint now uses the same tenant-scoped database session every other endpoint in that router already uses, for defense-in-depth.
- A launched venture's email and analytics setup steps now report an honest, provider-specific status -- "not connected yet" vs. "connected, one step remains" -- instead of the same generic note regardless of whether Resend or PostHog is actually connected.

## [v4.60.0] -- 2026-09-22

Business Pulse + Operating Doctrine Framework: a proactive operating-awareness layer that tells you what changed and whether it needs you, plus a new way to define how each part of your business should operate without touching code.

### Added
- A new Business Pulse section on the Executive Office page continuously answers "what changed, why does it matter, and does anything need to happen" -- company-wide or for a single venture, via a new venture selector. Every item is bucketed into one of 7 levels, from purely informational up through requiring your immediate review, and shown across three tiles: Needs You, Already Handled, and Watch.
- Business Pulse now actually acts on what it classifies, not just displays it: an item safe enough to handle autonomously is dispatched automatically, one that needs a decision or your approval becomes a real task, and anything serious enough for executive review becomes a real mission -- each signal is only ever acted on once.
- A new per-venture Health snapshot extends the existing company-wide health score down to the venture level (revenue, missions, and customers), refreshed daily.
- Cross-venture signal correlation: when several related revenue-risk signals land on the same venture in a short window, they're now collapsed into a single correlated situation instead of surfacing as separate noise -- the venture-level counterpart to the existing cross-department pattern detection.
- A new Operating Doctrine page lets you define operating rules for a business, venture, department, agent, or mission -- communication tone, minimum evidence requirements, research requirements, publishing restrictions, spending boundaries -- without any code change. Rules resolve most-specific-first (mission beats agent beats department beats venture beats company), every resolved rule shows exactly which level it came from, and a rule can be reviewed, versioned, and rolled back to any earlier version.
- A fixed set of security- and approval-critical rules (minimum security floor, approval-gate requirements, autonomy tier floors, and similar) can never be set through Operating Doctrine, at any level -- these stay governed exactly as they are today.
- Setting a spending-related doctrine rule that would conflict with a stricter limit already set higher up is rejected outright rather than silently applied; other kinds of conflicts are recorded as a warning instead of blocking.

### Changed
- Agents now factor in any relevant Operating Doctrine rules for their venture, department, and mission when responding, and the Executive Board factors in company-wide doctrine during a deliberation -- both add nothing to a request when no doctrine is configured.
- Proposing a new skill or agent identity now also surfaces any relevant deployment-restriction doctrine as supporting evidence -- still never blocking, always your call.

### Fixed
- Autonomy policies on a shared install are now correctly scoped to the account that set them, closing a cross-tenant isolation gap.
- Exceeding a per-action daily spending ceiling on an autonomy policy now correctly forces the action to require approval instead of running unchecked.

## [v4.59.0] -- 2026-09-22

Capability Readiness Integration Pass: before a mission, skill, or agent proposal moves forward, the system now checks -- with real evidence, never a guess -- whether the capability it needs already exists.

### Added
- A new evidence-based capability readiness check (Capability Engine -> Capability Registry -> Readiness tab) reports the real state of any capability you name -- OPERATIONAL, CONFIGURED, DISABLED, UNAVAILABLE, and more -- backed by the actual connector, skill, agent, and capability records, never a documentation claim.
- Mission planning now blocks on the same real evidence: a mission step that needs something not actually available is flagged with what's missing and what to do next, instead of a generic "capability not found."
- Proposing a new skill or agent now surfaces any existing skill, agent, or connector that already covers the same need, so you can reuse instead of duplicate -- still always your call, never automatic.
- A mission's capability dependencies are now recorded as real, traceable links you can inspect (same Readiness tab), and they age out and flag themselves as stale if not re-verified.

### Changed
- Department capability gaps and mission/objective capability gaps are now tracked in one unified table instead of two separate ones -- no change to how gaps appear in the Department Evolution or Capability Engine screens.

### Fixed
- Capability-gap detection no longer proposes acquiring something the system already has configured -- it now checks first.

## [v4.58.0] -- 2026-09-22

Railway + Fly.io Deployment Providers: choose exactly where a launched venture deploys.

### Added
- Railway and Fly.io join Vercel, Hetzner, and Local as deployment provider choices when launching a venture. Every launch now makes an explicit provider choice, defaulting to Local, never a silent default.
- Optional custom domain for Railway/Fly deployments, with a choice between automated DNS setup or manual DNS you configure and confirm yourself.
- Launch Infra's Providers tab gets a "Connect" flow for your own Railway/Fly API token; the Deployments table now shows region and estimated monthly cost per deployment.

### Fixed
- A launch's deploy step now schedules correctly for any deployment provider choice, not only when the legacy Hetzner option was set.
- An unrecognized deployment method is now recorded accurately instead of being mislabeled as Hetzner.
- If Railway or Fly.io is chosen but not yet connected, the launch used to fall back to a different provider instead of telling you -- it now fails clearly and tells you to connect a provider first. A related stale-status edge case (switching a venture's deployment provider could leave an old domain-verification flag in place) is also fixed.

## [v4.57.0] -- 2026-09-22

Provider Key Management: add or rotate your own AI provider API keys without touching `.env`.

### Added
- A new "Enter API Key" button in AI Resources lets you add or rotate your own key for Anthropic, OpenAI, Google Gemini, xAI (Grok), DeepSeek, Mistral, and ElevenLabs -- stored encrypted, never shown again after entry, and effective within a couple of minutes (or immediately for your next chat or voice request), no restart needed. Previously this required editing `.env` on the server and restarting every container.
- A new "STT Provider" dropdown in Settings, next to the existing "TTS Provider" one, lets you choose which speech-to-text engine transcribes your voice input.

### Fixed
- Corrected an invalid Grok (xAI) model ID so Grok now routes correctly; verified against a real xAI account before shipping.
- Every remaining modal dialog in the app (22 pages, 31 dialogs, plus the license/trial/boot screens) now traps keyboard focus and closes on Escape, completing the accessibility initiative started in earlier releases.
- Saving a provider API key keeps each workspace's key separate on a shared install, covered by a new test.

## [v4.56.0] -- 2026-09-21

Inbound MCP Gateway: ErezAgent can now also be reached AS a Model Context Protocol server.

### Added
- A new MCP Gateway tab in AI Resources lets you issue a credential bound to one of your existing agents. An external MCP client (Claude Desktop, another agent) can connect with that credential, discover the bound agent's granted skills, and call them -- exactly as if that agent had called them itself. A credential can never do more than its bound agent already could: every call runs through the same permission grants, risk-based approval gating, and budget/token logging as any other invocation, and a high-risk call still stops for your approval instead of running unattended.
- Credentials can optionally be scoped to a single venture, given an expiry, and revoked at any time; every issue/revoke is audit-logged, and only a real signed-in owner can manage them.

### Fixed
- Two guide pages (the in-app Developer Guide and UI Guide) had their version header left showing the previous release even though their content had already been updated -- a documentation sync gap carried over from v4.55.0. Fixed, and verified live against the running app rather than just the source file this time.
- This release's own independent pre-ship review found and closed two gaps in the new MCP Gateway credential list before it ever shipped: the listing endpoint was missing the same tenant scoping and real-owner check its sibling create/revoke endpoints already had, and a separate, unrelated bug meant the listing endpoint would have failed outright for everyone regardless. Both fixed and covered by new tests.

## [v4.55.0] -- 2026-09-21

Accessibility Phase 2, plus a permanent guard against this codebase's most-repeated bug class.
Phase 2 covers the Right Context Panel (visible on almost every screen), the shared chat history
panel, the Executive Office chat, the Governance page, every data table, every chart, and 16 more
modal dialogs -- 21 of the app's 53 total, up from 5 in Phase 1.

### Added
- A shared, ready-to-use `Modal` dialog component -- new dialogs across the app get real focus-trap/Escape/focus-restore behavior automatically instead of every screen hand-rolling its own overlay.
- 16 more dialogs now trap keyboard focus and close on Escape: Licensing's 6 product/customer/license dialogs, Users' password-reset and step-up-authentication dialogs, Backup's restore and disaster-recovery-secrets dialogs, the Connector "Connect" dialog, the Voice Profile creation dialog, the Capability Engine's activation/configuration dialogs, the Mission Solution panel, the Protected Asset Passport panel, and the Voice Assistant panel.
- The Right Context Panel, the shared chat history panel, and the Executive Office chat now announce new activity to screen readers as it arrives, instead of updating.
- The Governance page's trigger on/off switches, and the Right Context Panel's CEO Snapshot health status, are now real accessible controls with a spoken state -- not just a colored dot.
- Every data table in the app now has properly marked-up column headers; every chart now carries a real, specific spoken description of what it shows.
- A permanent automated test now runs on every change, checking the entire database for the exact tenant-isolation crash pattern that has recurred three times in this codebase's history -- catching a 4th recurrence before it ever reaches a real installation.
- In development, a live accessibility checker now runs in the browser console as you work, catching issues immediately instead of only at test or release time.

### Fixed
- The automated accessibility scan now signs in and inspects real, rendered application screens end-to-end, instead of only unauthenticated routes -- fixed the browser engine's install location, pointed the scan at real screens instead of API addresses, and gave it more working memory to render a fully-loaded page reliably. Already surfacing real findings as a result. The same fix was applied to the equivalent scan customer projects use.
- The scheduled release-certification job (runs every 30 minutes) shares this same accessibility scan; its background worker now has the browser engine installed too, so the automated path produces real findings, not just the manually-triggered one.
- Hardened the new sign-in step above with an extra safety check so it only ever proceeds when it can confirm which account it's running for. Caught and closed during this release's own testing, before shipping.
- Gave every step of the accessibility scan a sensible time limit (only the page-load step had one before) so a slow-to-analyze page moves on to the next one instead of stalling the whole scan. Caught and closed during this release's own testing, before shipping.

Accessibility Phase 1: the Command Center, Approval Center, and global navigation are now
real, tested keyboard/screen-reader surfaces -- not a full WCAG 2.2 AA pass on the whole
product yet, but the foundation and the highest-traffic screens are done.

### Added
- Every dialog, drawer, and popover in the app (the Discuss-Approval popover, the agent inspector drawer, the connector-action panel, the mobile navigation drawer, and the notification flyout) now traps keyboard focus, closes on Escape, and returns focus to whatever you were on before you opened it.
- A "Skip to main content" link, real page landmarks (navigation, main content, distinct panel regions), and visible keyboard-focus outlines -- none of which existed anywhere in the app before this.
- New Accessibility preferences in Settings: larger text, high contrast, reduced motion (applies to every animation in the app, not just some), and a more visible focus outline.
- The Command Center's pending-approval count is now announced to screen readers as it changes, and each approval's risk level is shown as text, not just a color.
- A real, automated accessibility check now runs as part of this app's own release-readiness scan (previously this same check only ever ran against customer-built projects, never ErezAgent's own screens) -- findings are tracked the same way any other release-blocking defect is.

### Fixed
- The Playwright-based accessibility scan now has the browser engine it needs in the production image, so it actually runs there.
- A background job that processes release-readiness certifications now correctly records which tenant a finding belongs to on a multi-tenant install.
- A startup check could throw a caught, non-fatal error under a specific, common connection state tied to the tenant-isolation change shipped in v4.53.0 -- never caused visible downtime, but the check itself wasn't running correctly. Fixed.

## [v4.53.1] -- 2026-09-20

### Fixed
- The Commercial License and Third-Party Notices tabs in the Docs page 404'd in production -- they were wired into the in-app Docs page in v4.52.0, but nginx's public-docs allowlist (a deliberate security control limiting which `.md` files under `/docs/` are reachable at all) was never updated to include them. Both now serve correctly; every other internal-only doc remains correctly blocked.

## [v4.53.0] -- 2026-09-20

Outbound MCP tool execution + tenant hardening: ErezAgent can now actually call tools on an
external MCP (Model Context Protocol) server it's registered, governed by the same approval
system as every other skill -- and a tenant's own registered MCP server, including its
credential, is now properly isolated from every other tenant.

### Added
- ErezAgent can now call a real tool on a registered external MCP server, through a new governed skill that requires approval before it runs, the same way any other sensitive skill does.
- Registering a custom MCP server now accepts a real authentication token, stored encrypted, and actually sent on every call to that server -- not just accepted and discarded.
- A registered MCP server's own tool list is now cached, so a tool call can be validated before it's dispatched.

### Fixed
- A tenant's own registered MCP server (and its credential) is now correctly isolated from every other tenant, matching the isolation the platform's own shared provider catalog already had.
- "Test Connection" for a registered MCP server now performs a real reachability check.
- A handful of background-job paths (mission execution, delegated agent runs, the build/fix pipeline) could resolve a tenant-owned resource with no tenant context set at all; closed as defense-in-depth alongside the isolation fix above.
- Platform Management's Supported Languages field only accepted a comma between languages, but the reference guide right below it visually separated its own examples with a different character -- typing what the guide showed produced one garbled entry instead of two real languages. The field now accepts a comma, period, semicolon, or that same separator interchangeably.

## [v4.52.0] -- 2026-09-20

Executive Board Hardening + Voice Operating Layer: the Executive Board can now recognize when
it doesn't have enough information instead of guessing, and voice is now a real way to operate
ErezAgent, not just a chat window you can talk to.

### Added
- The Executive Board can now abstain on a position instead of manufacturing a confidence score it doesn't have, and states what's missing and whether it's realistically acquirable.
- When the Board's executives all land on the same recommendation, ErezAgent now checks whether their reasoning actually looks independent or whether they may have anchored on the same input -- and flags it for you if so.
- Every Board position now records the exact evidence it was given, and flags a cited number that doesn't trace back to that evidence, so you can see why a decision was made, not just what it was.
- The Board can now go acquire a specific piece of missing evidence itself (real research, not a guess) when asked, instead of only ever flagging that it's missing.
- Speech-to-text no longer forces every voice command to be interpreted as English -- it now auto-detects the spoken language, or uses a hint from your browser.
- "Approve the second one" and similar ordinal references now work correctly when more than one approval is pending, not just when there's exactly one.
- A new skill lets an agent explain why a past decision or approval happened, from the real record -- not from memory.
- During an active voice conversation, ErezAgent can now speak an urgent alert to you unprompted (a critical CVE, a budget alert, etc.) -- off by default, turn it on in Settings under Voice Interaction.
- Voice profiles can now be scoped to a specific venture, so different ventures can have different voices, alongside your account's default.
- A voice-originated command that results in "here's the page for that" now navigates you there automatically, instead of requiring a click you can't make with your hands off the keyboard.
- A venture's own business/content language can now actually be set (and is used by document/email generation) -- this existed in the database already but had no way to be changed.

### Fixed
- Switching your active venture mid-conversation now actually takes effect on the very next message. Previously, the prior venture's business data could still be replayed into the AI's context alongside the new venture's, in the same chat or command-bar session.
- An approval decided by voice or the command bar is now distinguishable from a UI-button approval in the audit trail.
- A brand new install's Localization settings tab no longer renders permanently empty; it now shows a real error with a retry option if a load genuinely fails.
- The first-run trial screen no longer offers a 14-day trial option that the installer stopped actually setting up.
- An executive's calibration score (used to weight its future positions) is no longer skewed by defaulting an abstained position to a fabricated 70% confidence.
- On a shared multi-tenant install, some system alerts (budget, customer health, security) could previously be seen by every tenant, not just the one they were about; this is now scoped correctly for these alerts.
- Found and fixed during this release's own live testing: a database connection reused mid-request could lose track of which tenant it belonged to, and any write that happened after that point would land un-scoped. This is now closed with a regression test that reproduces it. Found in several more places by this release's own independent audit (a handful of background jobs with the identical pattern) -- all closed the same way.
- Found and fixed at the same time: a Board decision's write-up to your Obsidian vault did not record which tenant it belonged to, so on a multi-tenant install it could fail to save (in the background). Now saves correctly -- for both a Board decision and a completed mission's retrospective.
- A background metrics job could fail to start on the worker; fixed a missing dependency.
- Prompted by a real customer report of Executive Office briefings, backup status, and the Localization page all failing on a fresh install: hardened the very first owner account's setup so it's always assigned a real tenant record, closing one way this class of failure could happen. An already-affected install repairs itself automatically the next time it restarts -- no reinstall or manual database work needed.
- The setup wizard (`install.ps1`/`install.sh`) now offers OpenAI, DeepSeek, xAI (Grok), and Mistral as primary AI provider choices, not just Anthropic, Google, and Ollama -- and now asks about Perplexity (real-time web research) and voice (ElevenLabs, OpenAI, or a self-hosted Voicebox instance) during setup, instead of leaving all of these unconfigured. An existing install (fresh-install "keep my .env" or `upgrade.ps1`/`upgrade.sh`) now also picks up these settings' keys automatically, with safe defaults, even without re-running the wizard.

## [v4.51.0] -- 2026-09-19

Commercial Subscription, Entitlement & Billing Engine: a new "Plan & Billing" tab in
Settings shows your usage against your plan's limits, lets you upgrade, downgrade, switch
between monthly/annual/lifetime billing, add add-ons, and redeem promo codes -- backed by
real plan and add-on catalogs with independent monthly/annual/lifetime pricing.

### Added
- New "Plan & Billing" section on the Settings page: usage bars, plan upgrade/downgrade with live proration, billing-term switching, add-ons, promo codes, billing history, and an advanced panel for negotiated contract terms and value-share billing.
- New Licensing Department "Provider Console" tab, for installs that manage and meter downstream self-hosted installs: register a managed install, rotate this tenant's own signing key, and configure a purchase webhook.
- New plan, add-on, and discount catalog editor on the Platform Licenses page (owner-only), including an Edit action to change an existing plan's price without retyping the whole plan.
- License keys issued through the Licensing Department can now be cryptographically signed for offline verification, independent of the platform's own signing key.
- PayPal and Pelecard are now available as full payment providers, alongside the existing Stripe and Rapyd support. A metering-only billing mode is available for installs that don't want to wire up a payment gateway.
- Value-share billing (when configured) is computed only from real, verifiable evidence -- a payment record, a verified outcome, or a human's explicit sign-off -- never an automated estimate.

### Fixed
- The Windows installer was missing the trial-type setting from its generated configuration file; it's now included like the other installers.
- Closed a gap where any logged-in user of a Licensing Department -- not just its owner -- could rotate that tenant's license-signing key.
- All three installers (and the upgrade scripts) now offer the real plan catalog at setup instead of an old placeholder tier list that did not do anything. Your trial always gets full access either way, and the choice is just a starting preference you can change anytime.
- Real-time updates (missions, ventures, connectors, delegations) are now scoped to the connecting user's own tenant on a shared multi-tenant install, instead of every connected browser seeing every tenant's activity.
- Only the account owner can now grant or revoke an agent's skills, and every change is recorded as a reviewable, approved decision instead of a silent update.
- A Licensing Department's purchase webhook can now be pointed at a specific tenant's own URL, so it works correctly on a shared multi-tenant install rather than only ever verifying the oldest tenant's purchases.
- Unsubscribing a push notification device now only removes your own subscription, not any subscription whose endpoint you happen to know.
- The Platform Licenses "Issue License" tool now offers the real, currently published plan catalog with real pricing and limits, instead of a fixed tier list that had drifted out of sync with what's actually being sold.

## [v4.50.1] -- 2026-09-19

### Fixed
- The install and upgrade scripts could, in a narrow edge case, write a new database, cache, or monitoring password to the configuration file without updating the running service to match. They now detect that case and refuse instead of leaving the two out of sync.
- A gap where an automation-authenticated caller (not a real logged-in user) could approve more than one step of a two-level approval chain under the same identity is now closed.
- A guardrail evaluation on a business policy now handles unexpected input safely instead of failing with an error.

## [v4.50.0] -- 2026-09-19

Business Operations Runtime: ErezAgent can now take on rule-driven operational missions that
keep running and being managed after delivery, not just build-and-deploy projects.

### Added
- New Business Policy Engine: define floors, ceilings, and guardrails (a pricing floor, an SLA credit threshold, a rate limit, a cooldown) for a recurring operational decision. An AI agent can draft a policy proposal; only a policy you've approved ever governs a live decision.
- Two-level approval is now available on any approval chain: a step can require a specific approver role, and the same person can't approve two steps of the same chain.
- Governed actions now get outcome verification: a published price or issued credit is checked against the target system afterward, with automatic rollback on a mismatch.
- New Operational Workspace page (left sidebar): shows every operational capability's live queue, decision history, and anything that needs your review.
- Approval Chain Templates now have a management screen, and require the owner role to create or change.
- New Connector Builder: define a connection to any REST-based third-party system yourself, directly from the UI -- base URL, authentication, and the specific actions it supports -- no engineering request needed.
- Two example operational workflows ship in this release: pricing/repricing and SLA credit remediation.
- A Solution Blueprint can now declare that a requirement needs an ongoing operational capability, not just a one-time build -- delivery provisions the governance for it automatically.

### Fixed
- Approval chain templates now require the owner role to create or change.
- Approval records now reliably track who approved each step.
- Cleaned up a few duplicated entries in the environment configuration template.
- Fixed a fresh-install crash in the monitoring dashboard when no Telegram bot token is configured.
- Fixed an installer/upgrade issue that could leave the API refusing to start on an existing deployment; the install and upgrade scripts now repair this automatically.
- The Connector Builder now validates a connector's address before saving or using it, the same safeguard already used elsewhere in the platform for any address you configure.

## [v4.49.0] -- 2026-09-17

A hardening release across authentication, tenant isolation, approval governance, AI agent
safety, and deployment security.

### Added
- Password hashing is upgraded to Argon2id. Existing accounts upgrade automatically the next time they log in -- no action needed, no forced reset.
- New minimum password requirements: 12+ characters, not purely numeric, and not one of the most common weak passwords.
- Password reset links are now single-use, and requesting a new one invalidates any earlier link you hadn't used yet.
- Logging out, changing your own password, or having an owner reset your password now immediately invalidates your existing sessions everywhere, instead of a copied session token staying valid until it naturally expired.
- An owner changing another user's role or resetting their password now has to re-confirm their own password first.
- New owner-only credential rotation tools (Settings > System): rotate the JWT signing secret, the internal API key, the credential encryption key (with an automatic safety backup and re-encryption of every stored connector credential), and -- on the platform owner's own instance -- the license signing key, using a versioned-key scheme so licenses already issued keep verifying after rotation.
- Every 403 (access denied) now writes a durable, queryable log entry with who was denied, what they tried, and when.
- Admin actions and user management (role changes, password resets, account creation) are now fully logged.
- A failed login attempt now feeds the automated brute-force detector, which runs on a regular schedule.
- New alerts for a spike in failed logins or access-denied responses.
- Docker container logs are now capped and rotated automatically instead of growing without limit.
- Requirements extracted from a customer document are now automatically flagged when they touch something security-sensitive (authentication, admin surfaces, credentials, debug endpoints, encryption, PII, payment data), visible in the requirements review screen.
- New sandboxed-execution network mode (`SANDBOX_NETWORK_MODE=scoped`, now the default for new installs): agent- and skill-triggered shell/git/build commands can reach git hosting and package registries but nothing else, enforced at the network level -- existing deployments keep their current setting unless changed.
- The morning briefing now surfaces two new categories -- new business opportunities and new AI tools worth adopting -- alongside the existing investment-opportunity search, and its GitHub-trending section is retargeted from generic AI repos to agent-orchestration/tooling repos actually relevant to this platform's own capabilities.

### Fixed
- `GET`/`PATCH /api/tenants/current` now resolves to the caller's own tenant instead of always the oldest tenant in the database.
- GDPR erase/export, agent execution, prompt versions, customer records, and backup file listing now correctly scope to the caller's own tenant and role.
- Running an agent now independently re-verifies the mission it's attached to belongs to the caller's own company, as a second, defense-in-depth check alongside the existing tenant scoping.
- A rejected or expired approval can no longer be executed through a second endpoint.
- Batch-approving from the dashboard now requires the owner role (previously any signed-in user could batch-approve critical actions) and reliably drives the linked execution run to completion instead of leaving it stuck.
- Auto-approve policies now correctly respect multi-step approval chain ordering.
- The emergency kill switch and mission pause now also cover the Launch Orchestrator (deploy/DNS/payment steps), the customer-support auto-reply email channel, and appointment reminders -- previously these three could still fire while paused.
- Shell and git commands triggered by agents or skills now always run inside the isolated sandbox container, never in-process in the main API.
- The Agent Policy capability toggles (Send Emails / Use Internet / Touch Customers, on the Agent Policy page) are now actually enforced at execution time -- previously configuring them had no effect.
- External content reaching agent prompts (customer messages, research results, uploaded documents) is now consistently marked as untrusted across every path that handles it, and cross-agent delegation now has a total fan-out cap.
- The security scanner for AI-generated customer projects (Bandit/pip-audit/npm-audit) now reports honestly when it failed to run instead of reporting "no findings," and a project with open high-severity findings now requires explicit owner review before it can be accepted.
- Grafana now requires your existing ErezAgent login once a public domain is configured, instead of allowing anonymous access.
- The container-metrics collector no longer runs in privileged mode.
- Docker images are now pinned to exact, signature-verified versions.
- Default database/cache passwords are now refused outside development mode instead of falling back to known defaults.
- Several internal ports (API, frontend) are now loopback-only, matching the existing pattern already used for the observability stack.
- Connector connect/disconnect and feature-flag changes now record the real person who made the change instead of a blank or hardcoded entry.
- A temporary database hiccup during an execution-policy check no longer silently allows a riskier action than intended -- it now blocks and asks for approval instead.
- A failed AI plan execution is now correctly recorded as a failure instead of appearing to succeed.
- Syncing a deal to a connected CRM (HubSpot/Salesforce/Pipedrive) now goes through the same owner-approval flow as every other connector action, instead of sending directly.
- An agent invoking another agent's skill directly (rather than delegating a task) is now subject to the same safety limits as delegation: a bounded call depth, cycle detection, and a real audit-trail record of what ran.
- Restoring a database backup now shows what live data (created since the backup was taken) would be overwritten, and always asks for explicit confirmation before proceeding, since restoring is disruptive on its own even when nothing would be lost.

## [v4.48.0] -- 2026-09-16

### Added
- The Skills Registry, Strategic Lessons, and Persona Management screens each gained a real action for what they surface: an underperforming skill links straight to its pending review in Self-Improve; a lesson can be marked reviewed, which clears it from the active list; and a single agent's identity can be drafted on its own, alongside the existing "configure my whole team" option.

### Fixed
- The emergency kill switch and mission pause now also cover the two scheduled dispatch paths (approved outreach email, approved cloud actions) that run on their own five-minute schedule, alongside the choke points they already covered.
- A cross-tenant isolation policy on department-evolution and AI-capability tables no longer crashes when no tenant context is set -- a planner-time type cast the database evaluates before the request-scoped safety check could run.
- The scheduled full-backup job completes reliably instead of failing on every run; a manually triggered backup was never affected.
- A Perplexity connector key survives a restart, matching every other connector type, and its health check now sends a request Perplexity's API actually accepts.
- Command Center's Live Operations feed and CEO Snapshot live in the persistent right sidebar now, visible on every page without scrolling, rather than a column squeezed beside the hero that shrank it.
- A "Recent Collaboration" entry older than 3 days no longer displays as if it were current activity.
- A duplicate skill-revision proposal could appear for the same underperforming skill on every scheduled review past the first week; it now recognizes an existing pending review and doesn't propose a second one.
- The Agent Network graph no longer truncates past 200 agents, which was also reporting an incorrect total count.

## [v4.47.0] -- 2026-09-15

### Added
- A new emergency kill switch (Settings > Feature Flags, owner-only) instantly pauses every mission and pending action platform-wide, for the rare moment you need everything to stop right now.
- Every action estimated to cost more than $5 now requires your explicit approval regardless of its risk category, and a newly created tenant starts with a real spend ceiling on by default.
- Real CPU/memory limits on every core container, plus new disk-space, stuck-mission, and repeated-restart alerts in Grafana.
- New system-requirements guidance in the README and Deployment Guide -- minimum, recommended, and large sizing for CPU, RAM, and storage, including what running local voice adds on top.
- The Command Center's Live Operations feed and a condensed CEO snapshot are now visible the moment the page loads, in a persistent side panel, instead of requiring a scroll to find them.
- The Disaster-Recovery secrets page now tracks whether you've confirmed actually saving them somewhere safe, and shows it on the readiness page until you do.

### Fixed
- Pausing a mission now actually stops it -- both new step dispatch and an already-approved action tied to that mission.
- A broad tenant-isolation sweep closed real cross-tenant read/write gaps across 15+ routers (tasks, billing, security scans, approval policies, and more), each backed by a new adversarial test proving the isolation holds.
- `/health` now genuinely reflects database and Redis status instead of always reporting healthy, matching what the Docker healthcheck relies on.
- Worker job failures are now tracked in metrics and the dead-letter queue across the full job registry, not just the handful of jobs that already had retry logic.
- A database backup can now actually be restored end-to-end. S3-stored and configuration backups restore directly as well, instead of requiring a manual download first.
- Internal design docs and schema references are no longer reachable at their public URL -- only the 9 guides shown in-product are.
- MFA/TOTP secrets are always stored encrypted now; any secret enrolled before encryption was introduced has been re-encrypted automatically.
- Unhandled API errors are now recorded to a real, queryable log (`GET /api/admin/api-errors`, owner-only) instead of only reaching container logs -- the same durability the worker's dead-letter queue already had.
- The web installer's bundled `docker-compose.yml` was missing the `persona-assets` volume mount entirely (a real gap: uploaded Persona avatars had nowhere to persist for anyone who installed via the web wizard specifically) -- the CLI installer's copy already had it since v4.44.0, but the web installer's own bundled copy was never kept in sync. Both are now identical apart from cosmetic ordering.
- Resuming one specific paused mission now respects the system-wide kill switch -- its deferred actions now correctly stay deferred while the kill switch is on, instead of running anyway.
- The Command Center's hero header and CEO snapshot now fetch real pending-approvals and revenue data on load instead of only updating from live events -- a cold session could previously show stale zeros until you happened to visit Approval Center or Revenue Center first.
- The two scheduled jobs that send approved outreach emails and execute approved cloud actions now also respect the emergency kill switch and mission pause, closing the last two dispatch paths that ran on their own five-minute schedule regardless.
- Restoring an unrecognized or corrupted backup type is now refused outright instead of being reported as a successful restore that did nothing.
- A multi-part backup restore that fails partway through now reports exactly which parts already applied, so you know what state things are actually in.

## [v4.46.5] -- 2026-09-15

### Fixed
- `install.ps1` now prints its own hardcoded script version in the startup banner, matching `upgrade.ps1`'s existing pattern -- separate from the product version it also reads from the `VERSION` file next to it, so a stale `install.ps1` file is immediately visible even when the rest of the release looks current.

## [v4.46.4] -- 2026-09-15

### Fixed
- `install.ps1` now also self-heals a broken/obsolete `docker-compose.override.yml` left over from an earlier install attempt -- previously only `upgrade.ps1` did this. Re-running the installer over an existing install directory while keeping the existing `.env` was still hitting the same "undefined volume" failure the fresh-install path already fixed in v4.46.3, because nothing ever cleaned up the leftover file from the earlier attempt.

## [v4.46.3] -- 2026-09-15

### Fixed
- Windows install/upgrade, follow-up to v4.46.2: removed the `docker-compose.override.yml` backup-volume mechanism entirely instead of just re-escaping its path. It was not needed -- the real backup mount has only ever come from `BACKUP_HOST_PATH` in `docker-compose.yml` directly -- and its `driver_opts.device` bind trick doesn't translate the way an ordinary bind mount does on Docker Desktop for Windows, a second, deeper source of the same "undefined volume" install/upgrade failure even once the raw path was escaped correctly. `upgrade.ps1` now automatically removes an obsolete or broken override file left over from an earlier install.

## [v4.46.2] -- 2026-09-15

### Fixed
- Windows install: choosing a local Windows path for backups during install wrote it into `docker-compose.override.yml` with raw backslashes -- invalid YAML that broke every later `docker compose` command (`pull`, `up`, etc.) with a confusing "undefined volume" error, blocking both the initial install and every subsequent upgrade. Fixed at the source; `upgrade.ps1` now also automatically repairs an already-broken override file left behind by a prior install.

## [v4.46.1] -- 2026-09-15

### Fixed
- Agent Network, Command Center's Brain, and every agent picker/dropdown no longer show internal system bookkeeping agents (used only for cost/token attribution on internal LLM calls, never real activatable agents) -- one of these was surfacing as a permanently-disabled "Creative Asset Critique" agent with no way to activate it.
- Upgrading or installing over an existing deployment no longer risks corrupting an observability service's data when migrating a legacy-named data volume to its current name -- the volume's owning service (Grafana in particular) is now stopped first, instead of being copied while still running and actively writing to it.

## [v4.46.0] -- 2026-09-14

### Added
- Persona Management: a dedicated, self-service page (`/personas`) to configure every AI identity end-to-end -- name, avatar, tone, voice, language, communication style -- for ErezAgent itself, every internal agent, and every customer-facing External Representative. A "Configure My Whole Team" button proposes an identity for every agent that doesn't have one yet, in one batch. Every change is a real, governed proposal shown inline with Approve/Reject, same governance as everywhere else.
- Persona changes now propagate live: a new `persona.updated` SSE event fires when a proposed change is approved, and Command Center's 3D/2D Brain and its "Executing Now"/"Recent Collaboration" widgets now render the same real Persona avatar/name Agent Network already did, refreshing automatically on approval.
- A real Setup Wizard onboarding page (`/onboarding`) -- a live checklist covering connect a provider, set your identity, create your first venture, configure an agent, and launch your first mission, each step reflecting real backend state.
- Sidebar navigation reorganized from 8 into 13 focused groups (Getting Started, Executive, Command, Strategy & Governance, Research & Signals, Knowledge & Learning, Decisions & History, Cost & Finance, Revenue & CRM, Cloud Ops, Governance, Workspace, Platform). Six screens renamed for clarity: Value Hunter -> Opportunity Radar, Value Intelligence -> AI Spend Intelligence, Intelligence Economy -> AI Model Routing & Cost, Execution Hub -> Autonomy Policy Console, Agent Tasks -> Live Task Runs, Departments -> Custom Departments.
- Real action controls added to six screens that previously only displayed data: Action Center's edit now persists to the server (new `PATCH /api/actions/{id}`); Mission Control gained real Pause/Resume/Cancel/Replan buttons; Ventures' Scale/Pause/Shutdown recommendations gained a real Apply button; Customer Intelligence gained a real delete control; Custom Departments gained full edit/delete/agent-assignment/department-head controls; Skills Registry gained real Evaluate/Regression-Check/Invoke controls and a Propose New Skill flow.
- `install.ps1`/`install.sh`/`upgrade.ps1`/`upgrade.sh` now print their own embedded script version at startup and report Android sandbox image readiness explicitly in their final success banner, so a stale local installer copy or a skipped pre-pull is never silently indistinguishable from success.
- `docs/DEPLOYMENT_GUIDE.md`'s upgrade instructions now tell you to refresh your local installer folder before upgrading.
- All 7 customer-facing guides (User, Admin, Developer, Deployment, MSP, UI, Solution) restructured as topic-organized references instead of chronological changelogs, with missing feature coverage added and incident-narration language replaced by confident, present-tense guarantees throughout -- most notably in `MSP_GUIDE.md`, which previously told MSPs their clients' tenant isolation "had not been enforced."

### Fixed
- A governed persona creation now checks that the venture, customer or project it names belongs to your own workspace.
- Guidance items show their icons.
- Customer Intelligence shows an error and keeps the customer in the list when a delete does not go through.
- Duplicate `/cost-intelligence` route now aliases to `/intelligence-economy` instead of rendering as a second, separate route to the same page.
- The installer's `docker-compose.yml` now mounts the `persona-assets` volume, so uploaded Persona avatars are kept across restarts.
- Routine housekeeping: removed a small number of stale test records (2 `actions` rows, 10 `memories` rows) from earlier manual testing.

No schema changes.

---

## [v4.45.1] -- 2026-09-14

### Fixed
- Waiting-For commitments linked to a real known person or agent (added in v4.45.0) now actually show that link -- it was accepted when creating a commitment but never returned or displayed until now.
- Approval push notifications for a task reassignment, an interactively-triggered gated skill, a connector action, an incident runbook approval, and a project deploy request now correctly target the specific person they're for, instead of notifying every registered device.

---

## [v4.45.0] -- 2026-09-13

### Added
- Tasks and mission steps can now be owned by a real person or a real AI agent -- humans and AI are interchangeable owners of the same work for the first time.
- Either side can now be marked as genuinely "waiting on" the other, with a stated reason, instead of that only being possible between two AI agents.
- An AI agent can hand a piece of work off to a real person when it genuinely needs human judgment or action it can't take itself -- this creates a real task assigned to that person and sends them exactly one correctly-targeted notification, never a broadcast. The agent automatically picks the thread back up once the person marks it done.
- Moving a task's owner between a human and an AI agent is always a governed proposal that a human must approve -- AI can never silently reassign human work.
- Ask in plain language: "what's waiting on me," "what's blocked by \<person\>," or "who's overloaded" -- five new skills answer with real, disclosed counts, never a fabricated score.
- A new "Blocked across the workforce" list on the Executive Office page shows overdue human-owned work and the AI work stalled behind it, tenant-wide -- separate from, and never merged into, your existing private Waiting-For list.
- Waiting-For commitments can now optionally link to a real known person or agent instead of only free text.

---

## [v4.44.0] -- 2026-09-13

### Added
- ErezAgent itself, every internal AI agent, and your customer-facing AI representatives can now have a persistent identity -- name, avatar, tone, voice, and language -- shown in Agent Network, the Executive Board, global chat, and your Support/Booking Portals.
- Ask in plain language ("give my Security Agent a professional identity," "create a Hebrew support representative for Venture X") and ErezAgent proposes a real identity for your approval -- it never applies one without you confirming it.
- A one-click "Create Workforce Identities" proposal can identity your whole existing team at once. It never overwrites a Persona you've already customized, and never auto-applies -- every individual identity still needs your separate approval to go live.
- Global chat now shows who you're really talking to (and, when it happens, who else was consulted this turn) instead of a generic bot icon and a raw agent id.
- Your Support and Booking Portals can now show a configured representative's name and avatar instead of the generic "Support" label.
- New Hebrew/RTL text rendering in chat, portals, and system notifications, automatic based on a Persona's own configured language.
- Upload your own avatar image or have one generated -- either way it's reviewed by you before it ever appears anywhere.
- Agent Network's live delegation lines now show which real identities are talking to each other, not just anonymous connections.
- A persona's tone, formality, and preferred/avoided terminology now actually shape how that agent phrases its responses -- identity only, still never affecting what it's allowed to do.

### Fixed
- A dynamically created agent (via the governed "create a new agent" proposal) was never given a `tenant_id`, which could make it invisible to its own tenant once row-level security is enforced under a real multi-tenant deployment.
- The Voicebox voice-synthesis path always used your tenant's single default voice profile, with no way to request a specific one -- now any persona can be assigned its own distinct voice from your existing voice profiles.
- Two backup coverage gaps found and fixed: the `creative-assets` and `generated-documents` volumes had no backup coverage despite holding real, non-regeneratable business data; this release's own new `persona-assets` volume ships with coverage from day one.
- A persona's own configured voice now actually gets used when that agent speaks -- previously it was configurable but had no effect.
- A shared company-wide avatar style guide is now actually settable (`GET`/`PUT /api/personas/workforce-style`) -- previously there was no way to set it at all.

---

## [v4.43.0] -- 2026-09-13

### Added
- Meetings can now link to your real business context -- venture, project, customer, lead, mission, or support case. ErezAgent proposes a link with its confidence when it can, but never applies one without you confirming it.
- Set a meeting objective when you book, and ErezAgent tells you afterward whether it was actually achieved.
- Pre-meeting briefs now include "Decisions Needed" and "Recommended Meeting Outcome," grounded only in your real data.
- A confirmed meeting's real decisions, risks, and opportunities now update your actual project timeline, customer health, and pipeline -- not just a summary nobody reads again.
- Overdue commitments from past meetings, and customer relationships that have gone quiet, now surface as real attention items.
- ErezAgent can propose a next meeting based on how the last one ended -- you still book it yourself.
- Follow-up email drafts now include real risks, opportunities, open questions, and commitment due dates, not just decisions and a summary.
- A new report shows which meeting types actually convert to real pipeline value, broken down by venture.

### Fixed
- A meeting's confirmed opportunity used to be described with the generic meeting summary instead of the actual opportunity text raised in the meeting.
- A real risk raised in a sales or technical meeting used to have no effect on customer health/churn tracking -- only a dedicated "customer success review" meeting did.
- Review notes on an opportunity status change were discarded and never saved.

---

## [v4.42.0] -- 2026-09-13

### Added
- The Appointments screen now has a venture picker -- filter everything by venture, and scope a new meeting type, resource, or availability window to one venture instead of it always being tenant-wide.
- A real public Booking Page: customers can now browse your bookable meeting types, check real availability, and request a booking directly -- no admin screen required, just a link.
- Every venture can now claim its own custom domain for its booking or support page -- point one DNS record at your server yourself, on any registrar, and it goes live automatically with a real, valid certificate. No developer, no manual setup on our end, ever.

### Fixed
- Fixed a real bug where the "verify your email" link sent to a customer booking a meeting or opening a support case did not complete verification -- clicking it landed back on the same form instead of confirming the customer's identity.

---

## [v4.41.0] -- 2026-09-13

### Added
- Appointment & Engagement Engine: book meetings -- your own internal reviews, or a real public booking page for each of your ventures -- and have ErezAgent treat them as part of running your business, not just entries on a calendar.
- Real Google Calendar and Google Meet integration: live availability checking, a real meeting link on every booked event, and automatic rescheduling/cancellation sync. Zoom and Microsoft Teams are ready to connect as soon as you provide credentials for them.
- Before an important meeting, ErezAgent prepares a real briefing from your own data -- why it matters, what's outstanding, what to bring -- and is upfront about what it doesn't actually know yet.
- After a meeting, ErezAgent turns real notes (or a real meeting transcript, when your Google account supports it) into a summary, decisions, and action items -- with a governed, human-approved follow-up email drafted for you, never sent automatically.
- Ask in plain language -- "we need someone to review our infrastructure migration" -- and ErezAgent figures out who that should go to, asking you to confirm when it isn't sure rather than guessing.
- A customer can now see their own upcoming and past appointments with you, book, reschedule, or cancel -- all through the same secure customer portal already used for support.

---

## [v4.40.0] -- 2026-09-12

### Added
- Cyber Defense & Secure Delivery: every protected asset -- ErezAgent itself, and every customer or venture product -- now gets a real Security Passport: one honest status covering threat modeling, code/dependency/secret/container scanning, software bill of materials, release signing, adversarial tenant-isolation testing, open findings, and runtime monitoring. "Never scanned" and "clean" are never shown as the same thing.
- New governed containment actions for a real security incident -- revoke a credential, disable a user, rotate a secret, disable a route, or roll back a deployment -- all requiring your approval before anything executes.
- Security exceptions are now a real, governed, time-limited grant (with a reason, an approver, and an expiry) instead of a finding simply being marked away with no record.
- A new "Portfolio" view in Security Assurance shows every protected asset's passport at a glance, with drill-down detail and a trend history.

### Fixed
- Fixed a bug where a completed adversarial security scan could cause static-analysis, dependency, and secret-scan results to show as "passing" even though none of those scans had actually run.
- Detected secret leaks now block commits and publishes (the check used the wrong internal label before).
- Fixed a gap where a project or venture product could be missing from the security portfolio view entirely, instead of showing up with an honest "not yet tested" status.
- Fixed a possible credential fragment leaking into internal logs during certain sandboxed operations.
- Fixed a security-exception approval record not reflecting who actually approved it.

---

## [v4.39.0] -- 2026-09-12

### Added
- Android Customer Delivery: ask ErezAgent in chat to build a native Android app for a customer -- "build an Android app for Acme Corp that lets staff photograph receipts" -- and it runs through the same governed requirements-to-blueprint-to-Board-approval pipeline as any other customer solution, then produces a real, signed, emulator-verified Android build.
- Every build is real evidence, not a claim: a real compiled APK/AAB with a real checksum, a real headless emulator that actually installs and launches it and checks for a crash, and real requirement-derived functional-flow testing (login, navigation, data entry, and similar) driven against the running emulator.
- Owner-only signing credential management, a real store-readiness checklist, and a governed store-submission handoff -- Google Play submission itself stays a manual, recorded step this version.
- Installers now pull the new Android build image automatically and print an honest hardware-acceleration status for your host -- no manual setup either way.

### Fixed
- Fixed a bug where every project's real security scan (code analysis, dependency audit, secret scanning) was scanning the wrong, nonexistent directory for any project whose name differs from its internal ID -- affected projects showed zero security findings regardless of what was actually in their code.
- Fixed `upgrade.ps1`/`upgrade.sh` treating "you're already up to date" the same as a rejected downgrade, producing an alarming failure for what should be a harmless no-op.
- Fixed a caching bug where two different AI-drafted content types for the same item (for example, a privacy policy and a store listing) could occasionally receive each other's cached draft instead of their own.

---

## [v4.38.0] -- 2026-09-11

### Added
- You can now ask for a pure business goal instead of already having an idea -- "find me something that can make $5K/month" -- and get back a short, ranked list of real, researched opportunities with the evidence behind each one, right in chat. Ask a follow-up like "go with #2" to move your pick forward for review.
- Each discovered opportunity is graded by how strong its real evidence actually is, and can be paired with a cheap, real validation experiment before you commit any capital to it.

### Fixed
- Fixed a bug where several research features (company research, market research, competitor research, news aggregation) did not look anything up -- they produced a plausible-sounding report without ever calling a real search. They now ground every report in real, current research first.

---

## [v4.37.0] -- 2026-09-10

### Added
- Documents and presentations generated for you in chat can now actually be downloaded once they're ready -- a link appears right in the conversation, instead of the file being created with no way to reach you.
- Agent Chat now supports voice input, file attachments, and shows pending approvals inline -- the same capabilities the command bar and Executive Office chat already had.
- The command bar's chat history now shows pending approvals inline, instead of just a text hint to type "approve" or "reject".

### Fixed
- Fixed a bug where an automated support-case reply could, under a specific configuration, be sent to a customer without going through the same approval safeguards every other AI-driven action follows. It now always leaves a real, reviewable record.
- Fixed a bug where a social-media reply feature could, under a specific account configuration, post without the approval step that always gates it.
- Fixed a bug where a couple of connected accounts (Google, YouTube) could stop working depending on account setup, similar to the account-visibility fix in the previous release.

---

## [v4.36.0] -- 2026-09-10

### Added
- A customer you're delivering software for can now have its own real brand identity (logo, colors, marketing graphics) -- not just your own ventures. Ask for it directly in chat from that customer's page, or through the existing chat assistant.
- Building a project for a customer with an existing brand identity now uses that customer's real, approved colors and assets automatically, instead of starting from nothing every time.
- A venture's AI-generated brand identity (name, slogan, colors) is now actually saved and reusable, instead of being generated once and forgotten.

### Fixed
- Several built-in AI capabilities shared across every account (like checking system health or a department's capabilities directly from chat) are now always available as expected, regardless of account setup.
- Two creative-generation features (used when producing marketing graphics) now work correctly when called directly.
- Approving a creative asset for publishing to a connected social channel (LinkedIn, Twitter, Facebook, Instagram, TikTok) now works correctly.

---

## [v4.35.0] -- 2026-09-10

### Added
- Executive Office chat, the command bar, voice, and Agent Chat now all run through the same conversational engine -- memory-aware, cross-department-aware, and aware of what's connected and what isn't.
- Conversations now resume automatically across a page reload, in both the command bar and Executive Office, without needing a link with a session id in it.
- A background task's result now appears back in the conversation once it finishes, instead of vanishing.
- New things you can ask about directly in chat: connector and system health, the shipped documentation, what a department can do, and how two specific records relate to each other.

### Fixed
- Fixed a bug where talking to certain departments (Finance, Revenue) by name in chat -- e.g. "CFO, ..." -- always failed with an error, because of how a small number of skill names were internally formatted.
- A request that needs your approval, made through chat, now correctly shows up as a real approvable request instead of being dropped without an error.
- Personal tasks, open loops, and goals created or read through chat are now correctly private to the person who asked for them -- previously they could become visible to every user on the same account.
- A goal-oriented request handled through chat (e.g. "grow revenue to $50K") now posts a real kickoff message from the newly assigned owner into the same conversation, matching how every other automated action already worked.
- Fixed a long-standing bug where a connected Telegram account's typed commands always failed without notice.

---

## [v4.34.0] -- 2026-09-09

### Fixed

- Fixed an issue where a fresh install's very first upgrade could fail with a version-detection
  error, blocking the upgrade before it started. Upgrade compatibility checks are now more
  resilient when the currently installed version can't be determined.
- Fixed an issue that could prevent a fresh install from completing on some systems.
- Fixed Windows and web installs recording the wrong version number in your configuration file --
  installers now record the actual version being installed.

No new database tables, environment variables, or breaking API changes in this release. No action
needed beyond a normal upgrade.

---

## [v4.33.0] -- 2026-09-09

### Legal, MSP, Product, Knowledge, and Marketing AI Actions

- **New:** the Legal department now includes 7 jurisdiction-general contract skills usable no
  matter where you operate -- drafting a mutual NDA, drafting a SaaS Master Services Agreement,
  drafting SaaS Terms of Service, reviewing a vendor/reseller agreement, reviewing a contractor
  IP-assignment clause, checking trademark/business-name clearance, and reviewing open-source
  license compliance for a generated codebase. These sit alongside the existing 9 Israel-specific
  legal skills, which are unchanged.
- **New:** the Contract Intelligence page now has a working **Add Contract** action, plus an
  **AI Review** control on each contract -- pick a review (vendor agreement, IP assignment, OSS
  license compliance, trademark clearance) and run it directly from the page.
- **New:** MSP Operations' QBR briefings, renewal-risk outreach, and SLA reports are now written
  by a real AI pass over the customer's actual account data (health score, ARR, SLA compliance,
  open tickets) instead of a fixed template. A new **Draft Renewal Outreach** action sits next to
  SLA reporting, producing a ready-to-send outreach message for an at-risk renewal.
- **New:** three previously-missing actions are now available on the Product page: recomputing
  opportunity priority ranking, evaluating adoption after a release, and generating a written
  lesson from a completed opportunity.
- **New:** notes in the Memory Center vault can now be summarized or translated directly from the
  preview panel. The Knowledge Center's Generate tab has a new **Write Content** option, and
  generated runbooks and onboarding docs can now be saved straight to Obsidian with one click.
- **New:** campaigns on the Growth page can now get an **AI Draft** -- a real AI-generated piece
  of Hebrew marketing content (social post, SEO/GEO content, or an email sequence) drafted
  directly from the campaign's own goal and audience.

### Fixed

- Hardened account-level data isolation for MSP Operations -- customer health, SLA, and renewal
  data is now correctly scoped to each customer's own account.

No new database tables, environment variables, or breaking API changes in this release. No action
needed beyond a normal upgrade.

---

## [v4.32.1] -- 2026-09-09

### Fixed

- Fixed an issue in the upgrade and rollback scripts (Windows and Linux/macOS) that could fail the
  final health check and trigger an unnecessary rollback even when the new version had installed
  correctly.
- The install scripts now still pick up any new configuration settings a release adds when you
  choose to keep your existing configuration file, rather than only adding them to a brand-new one.
- The web installer now asks before replacing an existing installation's configuration file,
  instead of overwriting it automatically. Choosing to keep it preserves your existing settings and
  adds anything new the release introduces.

---

## [v4.32.0] -- 2026-09-08

### Professional Communication Intelligence

- **New:** you can now ask any agent to draft a real business email, document (DOCX/PDF), or
  presentation (PPTX/PDF) -- correctly written and laid out in either Hebrew or English, including
  proper right-to-left layout for Hebrew, matched to your venture's writing style and your own
  personal voice.
- **New:** a per-venture Communication Profile (tone, formality, vocabulary, and separate style for
  customers, executives, technical readers, and investors) that every generated email, document, and
  presentation now follows -- inferred automatically from your venture's Company Constitution/Mission
  as a starting point, always editable, and can be overridden per project.
- **New:** a personal Writing Style Profile per user, built from writing samples you provide, so
  generated content sounds like you, not a generic AI voice.
- **New:** three new skills -- Generate Email, Generate Document, Generate Presentation -- available
  to the Executive agent. Generated emails always go through your existing approval process before
  sending; nothing is ever sent automatically.
- **New:** a dedicated, isolated document-rendering service with no access to your database or
  application secrets, producing real Hebrew/English files with automated layout verification (not
  a visual guess) before they're saved.
- **New:** submit the final edited version of a generated document, and the system learns from
  real, repeated edit patterns over time -- proposing an update to your writing style profile
  through the same approval process as any other change, never applied automatically.
- **New:** generated content now draws on real context about your venture -- your Company
  Constitution/Mission, known operational patterns, past lessons, approved requirements, and (when
  relevant) the specific customer it's for -- so an infrastructure proposal reads like one and an
  investor deck reads like one, without you having to spell that out every time.
- **New:** every generated email, document, and presentation is now automatically reviewed for
  real quality before it's saved -- factual grounding, professional tone, and (for Hebrew and
  English alike) whether it reads as genuinely natural writing, not a translation. A weak first
  draft is automatically improved before you ever see it.
- **New:** documents and presentations can now include real charts for numeric or comparative
  information (pricing, growth, before/after) instead of walls of bullet points.
- **New:** a document generated for a specific customer stays linked to that customer, so future
  work referencing it has the right context.

Additive schema changes only, no data loss.

### Fixed

- Backfilled real parameter definitions for the ~96 remaining AI-driven skills that were missing
  them, so an agent can now reliably tell what inputs every skill in the catalog accepts.
- The Sandbox Executor's internal connection secret is now correctly carried forward on every
  upgrade, for both it and the new document-rendering service.
- The upgrade process now allows more time for containers to finish starting up, avoiding an
  unnecessary rollback on a slower machine.
- The deployment configuration bundled inside the web installer is now kept in sync automatically
  on every release.
- Fixed an issue where generating a strategy proposal from a written idea could return an error.
- **Kubernetes/Helm deployments only:** fixed an internal authentication configuration issue
  affecting the Sandbox Executor and the new document-rendering service. Docker Compose
  deployments were not affected.
- Improved reliability of the automated layout check for generated documents and presentations.
- Improved error reporting for email, document, and presentation generation.
- Fixed the built-in Grafana monitoring dashboards, which could show blank panels instead of live
  container/API metrics, and could keep the optional Telegram alert integration from starting up
  when a chat ID was configured. Both now provision correctly in local development, the installer,
  and Kubernetes/Helm deployments alike.
- The Intelligence Graph and Workflow Center (AI Planner tab) pages now render consistently with
  the rest of the app's visual theme.
- The Launch Infrastructure page's hosting, DNS, and email actions (server provisioning, DNS
  record creation, sending email) now report a clear "provider not configured" message when a
  provider's credentials aren't set up yet, rather than recording a placeholder result. The
  Analytics tab now shows no data instead of placeholder numbers under the same condition.

---

## [v4.31.2] -- 2026-09-07

### Production Readiness Hardening

A routine hardening pass ahead of real production use, including a follow-up independent review
of the pass itself. No customer action needed.

### Fixed

- Tightened data isolation on 8 internal tables (manual task tracking, board-review notes, launch
  chronicles, revenue outcome tracking, and 3 usage/activity summaries) so each tenant's records
  are always kept separate from every other tenant's, matching how every other table in the system
  already works. Additive schema changes only -- no data loss.
- Connector-backed skills (Calendar/Email and related business-operation reviews) now correctly
  detect whether a connector is actually connected, in both directions -- a bug meant some real
  connections weren't being used, and unconnected ones could be reported as available. Fixed at
  the source; covered by new tests.
- Actions proposed from a project-specific context (e.g. a project risk review) now keep their
  project association through approval and execution, instead of losing it.
- A rejected connector action now clearly shows as failed with a reason, instead of appearing
  stuck pending forever. The n8n workflow-completion callback can no longer be replayed against an
  already-finished run.
- A handful of internal-only actions could report success without actually doing anything when
  triggered outside their normal flow; they now report an honest error instead.
- Fixed a rare case where a failed skill or tool call could leave its own execution record
  missing, and a related case where a background worker's async skill runs weren't always saved.
- 38 skills across the catalog were missing their parameter definitions, meaning an agent could
  not reliably tell what inputs they accept. All 38 now have complete definitions.
- 6 API routes were tightened to consistently scope their reads to the requesting tenant.

Full backend test suite: 818 passed, 0 failed, verified against both supported database drivers.
`pip-audit` flagged pre-existing dependency advisories unrelated to this release; tracked
separately for a dedicated upgrade pass.

---

## [v4.31.1] -- 2026-09-07

### Fixed

- The hourly token/cost usage summary has not been refreshing since the non-superuser
  database role was introduced (v3.106.0) -- a real ownership permission gap, not a data problem.
  Fixed; no data was lost, the summary will simply catch up on the next scheduled refresh.

---

## [v4.31.0] -- 2026-09-06

### Connected Business Operations

- **New:** the Executive Board and departments can now securely use live data from your connected
  business apps (Calendar, Email, and 50 other supported connector providers) instead of only acting on
  isolated commands. Each connector is only used where you've actually authorized it for a given venture
  -- nothing is ever fabricated when a connector isn't connected.
- **New:** 6 ready-to-use business-operation skills: weekly business review, meeting follow-up,
  project-risk review, customer-risk review, overdue-payment review, and vendor-renewal review. Each one
  reads real live and internal data and proposes recommendations through your existing approval process
  -- nothing executes without your approval.
- **New:** a real "Review all my active ventures and tell me what needs attention this week" review,
  combining each venture's real P&L, open attention signals, and live connector data into one Board-level
  assessment (`POST /api/governance/review-attention`).
- **New:** every connector credential (50 providers -- QuickBooks, HubSpot, Salesforce, Jira, Slack, and
  more) is now scoped to the correct tenant/venture/project, instead of one shared environment-variable
  credential for your whole installation.
- **New:** an optional `N8N_WEBHOOK_SECRET` signs outbound n8n workflow triggers and verifies inbound
  completion callbacks, for anyone using n8n for workflow automation.

Additive schema changes only, no data loss.

### Fixed

- Several connector actions (QuickBooks, Linear, Contractbook, HubSpot, Pipedrive) were missing a real
  read/list action despite advertising one; a Pipedrive action was missing authentication entirely and
  could never have succeeded.
- Board deliberation's response length limit was too low for a real portfolio review -- a review
  covering more than a venture or two would fall back to a generic placeholder
  recommendation instead of a real, tailored one. Increased so real reviews come back real.

---

## [v4.30.0] -- 2026-09-06

### Added

- You can now optionally choose which AI builds a customer's project -- including GPT-6 Astra -- when
  scaffolding a project from an approved blueprint, or when launching a new venture. Leave it on Auto
  (the default) and nothing changes.
- That choice now also carries through when ErezAgent finds and repairs a real build, test, or design
  issue -- the same AI keeps working the project through verification and repair, not just the initial
  build.

### Fixed

- The upgrade script could fail partway through on a slower machine, reporting the API service as
  unhealthy even though it just needed more time to start after a fresh image pull.

---

## [v4.29.0] -- 2026-09-06

### Living AI Resource Layer

- **New:** GPT-6 Astra is now a selectable AI resource for software-engineering, frontend-engineering,
  and computer-use-style work, alongside the existing Claude, GPT, and Gemini models.
- **New:** the AI Resource Manager page now shows each model's lifecycle state (discovered, unverified,
  active, etc.), a Discovery tab for newly detected models awaiting your review before they can be used,
  an Effectiveness tab showing real usage/cost/pass-rate outcomes per model, and an explainability panel
  that shows exactly why a given model was chosen for a task.
- **New:** added Anthropic Claude Fable 5.1 and Google Gemini 3.7/3.8 Flash as available AI providers.
  DeepSeek, xAI Grok, and Mistral are also available as providers, ready to activate once you add a real
  API key for one.
- **New:** an optional hard spending-limit guard can stop AI calls once a monthly budget is exceeded --
  off by default until you turn it on in Settings.
- **New:** a governed AI review can now inspect a running project for real issues (console errors,
  broken pages) and report back. It always works from real recorded evidence -- it never operates a live
  browser session on its own, and it never bypasses your existing review/approval process.

Additive schema changes only, no data loss.

### Fixed

- The automated system-review process (cost/prompt/budget recommendations) was not saving
  a real recommendation on any scheduled run -- every review is now actually recorded and shown for
  your approval.
- Google Gemini 2.5 Flash was quietly scheduled to stop working on 2026-10-16; default routing has moved
  to the current model ahead of that date.
- GPT-6 Astra calls were failing outright due to an unsupported request parameter -- fixed.
- The optional hard spending-limit guard could fail to stop an over-budget background job in some
  scheduled-task scenarios -- it now reliably applies everywhere it's turned on.

---

## [v4.28.0] -- 2026-09-05

### Social Inbox & Direct Messages

- **New:** a Social Inbox page lets you browse every inbound social conversation in one place --
  the full thread, what it was routed to, and a Close/Reopen action for each conversation.
- **New:** Facebook, Instagram, and Twitter/X direct messages are now read and can be replied to,
  alongside public comments and mentions. Existing connections keep reading comments exactly as
  before; reconnect once to also start receiving direct messages (LinkedIn, TikTok, and YouTube
  do not offer a direct-message option, so this applies to Facebook, Instagram, and Twitter/X
  only).

### Digital Creative Studio

- **New:** campaigns can now include AI-generated graphics that automatically follow your saved
  brand -- logo, colors, and style -- instead of plain text only.
- **New:** every generated graphic is automatically checked for size and format correctness and
  reviewed for quality before you approve it; a "Regenerate" action on the Creative board lets
  you request another version at any time.
- **New:** approved graphics can be published straight to Instagram and TikTok as part of a
  campaign, not just posted as text.

Additive schema changes only, no data loss.

### Fixed

- A few behind-the-scenes reliability issues in Growth experiment measurement and campaign
  attribution that could occasionally cause a scheduled result or a link-up between Growth and
  Revenue to fail without saving anything.
- A Product Department scoring skill that could fail without a clear reason.
- Cost tracking for the new AI-generated-graphics quality review now correctly attributes every
  real quality check, and image generation now uses OpenAI's current image model directly.
- After an update, the interface now always loads the exact version you just installed, instead
  of possibly holding on to a cached older screen until you clear your browser cache.

---

## [v4.27.0] -- 2026-09-05

### Social Intelligence & Community Operations

- **New:** ErezAgent now reads inbound comments, mentions, and replies on Facebook,
  Instagram, Twitter/X, TikTok, YouTube, and LinkedIn (LinkedIn is a new connection
  in this release), not just what it posts.
- **New:** every inbound message is automatically classified -- what it's about, how urgent it
  is, and whether it's a real sales opportunity, a support question, product feedback, or just
  noise -- and routed accordingly: a real lead, a real support case, or a real product signal,
  without you having to notice it yourself.
- **New:** ErezAgent can draft a reply and, when appropriate, prepare it for you to review and
  approve before anything is ever posted publicly. Sensitive, legal, or hostile messages are
  always flagged for your attention first -- never auto-answered.
- **New:** a recurring theme across several messages (the same complaint or question coming up
  again and again) becomes a written lesson the system remembers for next time.
- **Fixed:** the Connector Center page previously described a few connectors as able to read
  comments or insights they could not -- corrected to describe what each connection
  genuinely does today.

Additive schema changes only, no data loss. No action needed on existing
connections -- new capabilities activate automatically for any already-connected account.

### Fixed

- Perplexity search (used for competitive scans, research, and lead prospecting) now reads
  whichever API key you've connected in Connector Center, so it keeps working across restarts
  without re-entering anything.
- Platform Management's System Health now shows the correct build version at a glance.
- Fixed a false alarm in the daily security scan that could misreport a normal page as a risk.

---

## [v4.26.0] -- 2026-09-04

### Objectives learn from their own results

- **New:** an objective's own assumptions are now checked automatically against its real
  progress. When an assumption is confirmed or disproven, ErezAgent writes down what it
  learned and carries that lesson into future related decisions -- even when the new
  discussion doesn't mention the same words.
- **New:** any objective can opt into automatic progress tracking; revenue objectives can opt
  in out of the box, using real closed-deal totals.
- **Fixed:** an objective's progress bars could go stale after a snapshot was recorded, because
  the underlying value wasn't always kept in sync.
- **Fixed:** an assumption whose target was exactly zero (for example, "zero open critical
  findings") could never be automatically evaluated.

No new configuration, no migration.

---

## [v4.25.1] -- 2026-09-04

### Fixed

- **Fixed:** System Health's active-connector count read the wrong table and always showed "0
  active connectors," even on deployments with real, working connections. Now accurate.
- **Fixed:** the in-app What's New tab was showing a blank release date for every version. Now
  shows the real date.

No new configuration, no migration.

---

## [v4.25.0] -- 2026-09-03

### Operational Readiness

- **New:** a readiness checklist appears after login showing exactly what's left to configure
  -- company profile, timezone, access, backup, and a way for ErezAgent to reach you -- with a
  one-click link to fix each. It disappears once everything's set.
- **New:** ErezAgent now checks that your configured domain is actually reachable over HTTPS,
  as part of System Health.
- **New:** if a mission needs a capability you haven't connected yet, you'll see it in Focus
  Mode within minutes instead of days.
- **Fixed:** connector setup (Gmail, Slack, and others) could fail on a custom domain due to a
  configuration mismatch. Existing deployments correct this automatically on upgrade.
- **Fixed:** approval and digest emails now always link to your own instance.
- **Fixed:** scheduled backups now run, and old backups are cleaned up, on the schedule you
  configure.
- **Fixed:** Settings' Budget and Security controls now actually save.
- **Improved:** Executive Office's Chat & Launch and Personal Tasks got a visual refresh, and
  Personal Tasks now supports the same natural-language chat as business missions.
- Orphaned onboarding wizard removed.

Migrations: 308-309.

## [v4.24.0] -- 2026-09-03

### Organizational Intelligence

- **New:** the Executive Board now tracks the assumptions behind its own decisions, checks them
  against what actually happened, and automatically flags the ones that turn out wrong.
- **New:** the board checks relevant past decisions and lessons before every major
  recommendation, not just some of them.
- **New:** conflicting recommendations are now flagged automatically instead of only on request.
- **New:** a strategy can now be formally retired with a documented reason when direction
  changes, instead of accumulating alongside the old one.
- **New:** a company-wide alert fires when the same risk shows up across three or more
  departments.
- **New:** the board now checks whether ErezAgent can actually execute something before
  recommending it, and says so when it can't.
- **New:** decision explanations can now trace a deeper chain of what led to them.
- **New:** a new health-metrics view shows how these signals are trending over time.
- **Fixed:** weekly strategic-lesson extraction was not saving -- lessons now save
  correctly.
- **Fixed:** a signal tied to a deleted customer could get stuck permanently in "Needs You Now" --
  it's now cleaned up automatically.
- **Improved:** local license validation, department-data isolation, and prompt-injection
  defenses hardened; editing a decision's evidence trail is now owner-only.

Migrations: 304-307.

---

## [v4.23.0] -- 2026-09-02

### Total System Closure

- **Fixed:** the most significant fix in this release -- chat could not actually reach most
  departments' real capabilities, so many requests that should have worked got a generic "I can't
  do that" reply. Chat can now reach the full set of department skills directly.
- **New:** if a mission needs something ErezAgent can't do yet, that gap now surfaces
  automatically instead of only on request.
- **Improved:** a broad tenant-isolation hardening pass across roughly 90 additional tables,
  including the core users table, strengthens data separation between accounts platform-wide. A
  permanent automated check now runs on every future change to keep it that way.
- **Fixed:** 11 skills that were fully configured but unreachable (MSP health checks,
  cloud capacity/cost reporting, VM power control, revenue capture/onboarding) now actually run.
  A permanent automated check now guards against this recurring class of gap.
- **Fixed:** calendar invite cancellation now actually cancels the event (it was creating a
  duplicate instead). Git commit actions now actually commit (they were filing an issue instead).
  CRM deal and contact sync now works correctly across HubSpot, Salesforce, and Pipedrive.
  Connector actions no longer fail to record as complete.
- **Fixed:** mission, action, venture, and incident status now update correctly through their
  full lifecycle (pause/resume/cancel/close) instead of getting stuck partway.
- **Improved:** strengthened ownership checks on Growth Department edits (campaigns, creative
  tasks, SEO items) and brand-asset edits so they're always correctly scoped to the venture being
  viewed. A systematic sweep confirmed this is applied consistently across the product.
- **Fixed:** several bugs found and corrected during this release's own verification: a customer
  record could end up without its deal linked, company usage/cost reporting could mix figures
  across tenants, System Health could show a false "database out of date" warning, deployed
  builds didn't record their own version commit, and a handful of newly-added database columns
  weren't fully wired through the application layer -- all now correct.

Migrations: 291-302.

---

## [v4.22.0] -- 2026-09-02

### Finance Department 2.0

- **Improved:** strengthened tenant isolation on capital allocation plans, venture wallets and
  expenses, and 14 other finance-related tables.
- **Fixed:** some financial figures (Budgets, and occasionally Accounts/Transactions/Invoices/
  Subscriptions) could render as text instead of numbers. Now consistently numeric everywhere.
- **Fixed:** leftover demo financial data removed from production; reseeding demo data now
  requires explicit owner + platform-owner confirmation.
- **Fixed:** budget "actual spend" now reflects real transactions instead of a manually-entered
  figure.
- **New:** invoices now automatically move to "overdue" on their due date, link to their real
  CRM deal and customer, and mark themselves paid directly from Stripe.
- **Fixed:** two places in the product could disagree on a venture's own profitability by a wide
  margin. Both now compute it the same, correct way.
- **Fixed:** venture revenue from Stripe, PayPal, and Pelecard payments wasn't being counted
  toward that venture's financial totals (only one payment provider was). All four now count.
- **Fixed:** the CEO Dashboard's revenue figure could get stuck at "$0 / No revenue
  data" -- now reflects real revenue.
- **Fixed:** several figures labeled "MRR"/"ARR" in different places actually measured different
  things. Relabeled honestly rather than merged into one inaccurate number.
- **Fixed:** the cost forecast on the FinOps page was showing invented, non-representative
  numbers. It now projects from real historical spend, or says there isn't enough history yet.
- **New:** a Procurement tab on the Finance Department page, surfacing subscription and
  reconciliation data that already existed but had no way to be viewed.
- **Fixed:** approving a capital-spending decision now actually deducts from the relevant budget
  bucket, as intended.
- **Fixed:** sending a payment link could create an invoice instead.
- **Fixed:** five FinOps skills (cost aggregation, waste detection, budget alerts, cost
  forecasting, CFO reporting) were fully configured but did not run. They work now.
- **New:** automatic alerts for budget overruns, overdue receivables, and unusual subscription
  cost increases; a consolidated savings-opportunity view pulling from all three signals.
- **Improved:** the CFO's briefing to the Executive Board now includes real cash runway, capital
  headroom, overdue receivables, and open savings opportunities.
- **New:** a significant overdue receivable now goes through the normal approval process rather
  than only appearing as a passive alert; the system now tracks whether acted-on savings
  opportunities actually reduced cost.

Migrations: 284-290.

---

## [v4.21.0] -- 2026-09-01

### Revenue Department 2.0

- **Fixed:** tenant isolation gaps across 11 sales/revenue-related tables.
- **Fixed:** a lead captured through a Growth marketing campaign could lose its link back to that
  campaign, breaking attribution reporting.
- **Fixed:** an agent-driven email send didn't check the unsubscribe list -- it now does, matching
  every other send path.
- **New:** quote, renewal, and upsell actions are now visible in the Execution Hub's approval
  catalog.
- **Fixed:** renewal and upsell skills were fully configured but did not run. They work
  now.
- **Fixed:** a customer's second (renewal or upsell) payment wasn't updating their contract value
  or end date -- only the first payment ever was.
- **Fixed:** syncing a deal to a connected CRM (HubSpot/Salesforce/Pipedrive) could create a
  duplicate record instead of updating the existing one.
- **New:** a qualified outbound sales lead can now be promoted directly into a real deal instead
  of the two pipelines staying disconnected.
- **New:** deal-won and deal-lost events now fire immediately; a new check flags CRM customers
  whose renewal is coming up.
- **New:** win/loss reasons are now captured on every deal, and a recurring reason is
  automatically surfaced as a lesson for the team.
- **Fixed:** creating or editing a deal in the Revenue Center's Deals tab wasn't actually saving
  -- changes vanished on refresh. Now saves correctly.
- **Improved:** Customer Intelligence and Customer Success pages are now cross-linked; a new
  "Needs Action / At Risk" panel on the Revenue Center surfaces stalled deals, at-risk customers,
  and overdue renewals in one place.

Migrations: 280-283.

---

## [v4.20.1] -- 2026-09-01

### Fixed

- A newly created Skill could be discarded if an unrelated background step failed right
  after it -- it's now saved reliably regardless.
- Grafana (used for internal monitoring) could crash-loop on startup in some deployments; fixed.

---

## [v4.20.0] -- 2026-08-31

### Security Department Enhancement

- **New:** code ErezAgent generates for a customer's own project is now automatically security-
  scanned (dependency, secret, and static-analysis checks) before that project can be formally
  accepted or published externally -- a blocked scan must be explicitly waived with a recorded
  reason, not skipped.
- **New:** every code-generation path now injects secure-coding guidance (no hardcoded secrets,
  parameterized queries, input validation, safe auth defaults) into what it produces.
- **New:** newly created or revised Skills now go through an automated safety review before they
  can be approved, matching the review connectors already had.
- **Fixed:** tenant isolation gaps on the tables backing Skills and improvement proposals.
- **Improved:** consolidated two overlapping internal security scanners into one, removing
  duplicate findings.
- **Fixed:** re-verifying a resolved secret-leak finding could check with the wrong tool
  and report "resolved" whether or not it actually was. Fixed to report honestly.
- **Fixed:** the automated dependency-vulnerability scan (pip-audit) in CI was pointed at a path
  that doesn't exist and had not run. Fixed.
- **Fixed:** penetration-test coverage was pointed at an internal placeholder instead of the real
  deployed domain. Fixed, with self-healing target detection going forward.
- **New:** the owner is now notified by email/Telegram whenever the daily security scan finds a
  blocking issue.

### Backup & Disaster Recovery

- **Fixed:** a real gap -- generated customer project code and issued license records weren't
  included in backups at all. Both are now covered.
- **New:** a one-time, owner-only way to retrieve the two encryption keys needed to restore a
  server from backup and keep issuing licenses, for safekeeping in a password manager.
- Full restore verified end-to-end against a real backup on a separate, freshly-provisioned
  database.

### Fixed

- Credential-shaped content is now scrubbed before memory ingestion, and an old ingested
  email containing credentials was removed from memory search.
- Revenue Center could display a nonsensical win-probability percentage and an inflated pipeline
  total on real deals. Fixed.
- System Health could intermittently show a stale "database out of date" status. Fixed.
- The Outcome Engine page could get stuck on "Loading..." when there was nothing to show yet.
  Fixed.
- Some pages rendered with poor text contrast depending on the visitor's OS theme setting. Fixed
  to render consistently.
- Engineering Department showed a blank page instead of an empty state when no projects exist
  yet. Fixed.
- Leftover test data removed from production.

---

## [v4.19.0] -- 2026-08-31

### Strategic Simulation

- **New:** a Scenarios tab lets you frame a real strategic question with 2-4 competing options.
  Each option is scored deterministically against real budget headroom, the linked objective's
  health, and whether ErezAgent can actually execute it -- confidence is shown honestly, and rises
  only as real evidence accumulates.
- **New:** every assumption behind an option must cite real internal data or a real research
  lookup -- never an ungrounded guess.
- **New:** the Executive Board now deliberates on the actual competing options side by side and
  produces a real ranking, instead of reviewing one free-text proposal.
- **New:** committing to an option goes through the normal approval process; the option you choose
  is marked chosen and the alternatives are marked rejected, visibly, rather than left in limbo.

Migrations: 272-277.

### Fixed

- Executive track-record scoring (how often each exec's predictions turn out right) wasn't
  computing results. Fixed -- it now works correctly across all executive roles.
- Company Health was showing placeholder default scores instead of real measurements due to a
  query error. Fixed, and hardened so one failed measurement can no longer affect the rest.
- Two different "revenue" figures on Company Health and the CEO Dashboard measured different
  things and could disagree. Relabeled honestly rather than merged.
- Strategy-alignment scoring only recognized 3 of 9 real strategy types -- the rest were scored as neutral. Now covers all 9.
- The system's synthesized understanding of "what ErezAgent has learned" was reading the wrong
  data and could include still-pending decisions as if they were resolved. Fixed.
- Annual-billed subscription costs could be calculated 12x too high. Fixed.
- Growth Health could present made-up placeholder scores as if they were real measurements when
  no scan had run yet. It now shows only what's actually been measured.
- The COO's board deliberation could occasionally fail on large discussions. Fixed by raising its
  budget.
- The public installer's version tag was stuck on an old release. Fixed.
- Several further transaction-handling and data-type bugs found during this release's own
  end-to-end verification -- including one in the Executive Board's core deliberation path that
  could drop parts of a decision under specific conditions -- were fixed the same day
  they were found.

---

## [v4.18.0] -- 2026-08-31

### Product Department

- **New:** a full product-management loop -- signals from support cases, growth findings, and
  scanned opportunities are captured, deduplicated, and scored against a real, explainable
  priority formula. Committing to one goes through Executive Board approval, then traces through
  requirements and delivery to an honest post-release outcome (never a fabricated adoption
  number).
- **Fixed:** the Chief Product Officer now holds a real seat on the Executive Board -- previously
  excluded from deliberations entirely despite having a configured identity.
- **New:** an objective can no longer go active without at least one measurable success metric
  defined, closing a long-standing gap in how objectives were required to state their value.
- **Fixed:** a tenant-isolation gap on the opportunity-tracking table used since its creation.

Migrations: 262-271.

### Fixed

- Two background jobs (project auto-restart failure handling, subscription renewal reminders)
  could crash without notice instead of recording their signal. Fixed.
- System Health's summary count didn't match the number of tiles actually shown. Fixed.
- Running the backend test suite directly on Windows (outside Docker) could fail every
  database-backed test. Fixed.

---

## [v4.17.0] -- 2026-08-31

### Growth Department 2.0

- **New:** Growth can now act on demand generation, not just report on it -- test a hypothesis
  with a real campaign, measure the real outcome, and scale what works, handed off into Revenue.
- **Fixed:** a tenant-isolation gap across 12 Growth/Revenue tables, including the core deals
  table.
- **Fixed:** the CRO agent's lead qualification and quoting skills were fully configured but
  did not run. They work now.
- **New:** Growth campaigns are now linked to the deals they produce, so revenue can be traced
  back to the campaign that generated it.
- **New:** a real experiment system -- hypotheses are tracked with their variants, measured daily,
  and automatically classified as validated, invalidated, or inconclusive; validated/invalidated
  results now feed back as lessons the next experiment actually reads before it's proposed.
- **New:** real growth economics (spend, cost per lead, CAC, pipeline, ROI, payback period) shown
  on the Growth page's Intelligence tab.
- **New:** a Meta Ads connector for running real ad campaigns, gated behind approval and a
  spending-threshold check. Ad-account live verification is pending Meta's own app-review process.
- **New:** outbound email sequences that check for a reply before sending the next touch.
- **Fixed:** three Marketing agents (social, content, SEO) were fully configured but switched off.
  Enabled.
- **Fixed:** LinkedIn's "send message" action was posting publicly instead of sending a
  private message -- it now fails clearly instead of misbehaving without notice. A publish-approval bug
  that prevented some creative tasks from ever actually posting is fixed.

Migrations: 253-261.

---

## [v4.16.0] -- 2026-08-30

### Design Engineering Department

- **New:** every project now keeps a durable, versioned design language across missions, instead
  of each new mission risking a generic-looking replacement of an existing, coherent UI.
- **New:** components can now be installed from any compatible registry, not just a fixed
  catalog, with source/license tracking recorded on every install.
- **New:** real accessibility, responsive-layout, and visual-regression checks, all running fully
  locally -- no external service required.
- **New:** a design review's findings are no longer just reported -- the design agent
  automatically attempts to fix open critical issues and re-checks its own work, within a bounded
  number of attempts.
- **Improved:** a requirement's design sign-off is now backed by these real, automated checks
  rather than a free-text opinion.
- **New:** optional, non-blocking Storybook and Figma support; a local fallback for UI-component
  generation when the external generation service is unavailable.
- Several real bugs found during this release's own verification were fixed the same day,
  including a stale System Health migration indicator that had been showing a false warning for
  two prior releases.

Migrations: 248-252.

### Fixed -- reported by Erez

- Delegation conversations between agents never marked themselves finished, so the Conversations
  page showed every past handoff as permanently "in progress," even days later. Fixed, and
  stale records cleaned up.
- "Set as Department Head" failed every time due to a comparison bug. Fixed.
- Agent Network and Command Center could show a delegation link as actively live long after it
  had actually finished. Fixed to only animate genuinely open handoffs.

---

## [v4.15.0] -- 2026-08-30

### Design Engineering Foundation

- **New:** the Design agent now detects a project's real framework, styling system, and existing
  components before editing it, instead of editing blind.
- **New:** it now checks for a reusable existing or catalog component before generating a new one
  from scratch.
- **New:** a short design brief (typography, color, spacing) is produced before new UI is
  generated, giving each generation real direction instead of an unguided default look.
- **New:** generated UI now carries real project and brand context, closing a gap where
  generation calls had none.
- **New:** the Design agent can now actually view what it built -- real screenshots and console
  errors from the running project -- instead of only generating code.
- **Improved:** a design review's outcome now counts as real evidence toward accepting a
  requirement, not just a note in the project log.

Migrations: 246-247.

---

## [v4.14.0] -- 2026-08-30

### Customer Operations

- **New:** a full, self-hosted customer support platform -- a public support portal per venture,
  case tracking and conversation history, and a support workforce of AI agents built on
  ErezAgent's existing agent, approval, and skill infrastructure.
- **New:** an email support channel -- per-venture Gmail, or one shared mailbox routed to the
  right venture automatically.
- **New:** escalation to the right specialist (technical, security, billing, product) reuses the
  same delegation ErezAgent already uses internally; a severe case can pull in multiple agents
  with one clear spokesperson to the customer.
- **New:** when support surfaces a real capability gap, it's now routed automatically to the
  right place to close it -- research, a new skill, a new connector, or a staffing decision.
- **New:** a Support Analytics dashboard (case volume, backlog, SLA, escalation rate,
  cost-per-resolution); customer health scoring now factors in recurring defects.
- **New:** per-venture support branding, a custom support domain, and an embeddable support
  widget any external site can add with one script tag.
- **New:** the owner is now notified by Telegram on every new support case.
- **Fixed:** emailed links could point at `localhost` in a real deployment. Now always point at
  the real domain.

Migrations: 241-245.

---

## [v4.13.0] -- 2026-08-28

### Fixed

A platform-wide review, done before starting the Customer Operations build above, found and fixed
six pre-existing issues:

- Agent trust scoring wasn't actually affecting anything -- an unreliable agent's rating had no
  real effect on execution decisions. Fixed.
- A capability gap marked "approved" was never picked up by its own follow-up review. Fixed.
- Two separate implementations of the same research lookup were consolidated into one.
- Customer Success data was split across two disconnected tables, so the AI-driven health/churn
  features never saw a large part of the real customer data. Merged into one, and Customer
  Success's AI features are now active.
- A tenant-isolation gap on the customer, contact, and support-case tables was closed.
- A newly created Skill from an approved proposal wasn't actually usable by any agent until a
  human manually granted it. Now grants automatically to the right team.

Migrations: 239-240.

---

## [v4.12.0] -- 2026-08-25

### Customer Solution Delivery, Release 4

- **New:** an approved blueprint now generates real, trackable work items instead of stopping
  at planning -- engineering execution consumes the approved requirements directly.
  Requirements now carry real, persistent pass/fail verification evidence, and a work item only
  shows complete once its requirements have current passing evidence.
- **New:** formal customer acceptance now requires that real evidence, unless the owner
  explicitly records a waiver with a reason.
- **New:** a customer change request now properly invalidates the specific requirements it
  affects and resets their work back to in-progress, rather than just leaving a note.
- **New:** real automated deployment to a customer-supplied server via SSH/Docker (Kubernetes
  export remains manual this release).
- **New:** the maintained-customer view now shows real verification coverage, recent change
  history, and whether automated deployment is actually available.

Migrations: 230-238.

### Fixed

- A tenant-isolation gap on the tables backing mission work items and tasks.
- Several reliability issues in the blueprint-generation pipeline (timeouts, response-size
  limits, a stale cached response replaying after a fix, and a model-configuration mismatch)
  that could cause a blueprint or board deliberation to fail or return stale, broken output.
- Google Calendar and Google Drive connectors could not refresh their own access token and kept
  needing manual reconnection. Fixed.
- Some numeric values in the API could render as text on the frontend, breaking calculations in
  a few places (Agent Tasks, Autonomous Rules, and others). Fixed broadly.
- **A significant fix:** a core part of how an agent calls tools with parameters wasn't working
  correctly, which could prevent a multi-step customer-project build from completing. Fixed.
- A tenant-isolation gap on Approvals and Actions meant some worker-originated approvals (for
  example, a background project build step) could not be approved by a real user.
  Fixed, along with several related cases of the same root cause elsewhere in the backend.
- The backend's configuration for delegated/background work had drifted from its
  primary configuration, degrading some agent calls to have no memory context. Synced.
  Agent-execution responses were being incorrectly served from a cache meant for
  repeatable answers, making some background agents appear to make no progress across
  repeated runs. Fixed -- agent turns are never cached now.
- A hard cap on how many tool-call rounds an agent could take per turn was cutting off
  multi-step builds before any files got written. Raised substantially.
- A project's on-disk directory could fail to resolve correctly during a Docker build/deploy
  step. Fixed.
- An agent that failed once could stay stuck showing "error" status long after the underlying
  issue was resolved. It now clears automatically.
- Command Center's dashboard could undercount active missions. Fixed.
- The Executive Office's right-side panel could let approval alerts and delivery progress
  scroll out of view, and gave no visible signal for a failed tool run or a detected security
  issue. Restructured so these are always visible.
- Two different concepts were both labeled "mission" in different parts of the product, causing
  real confusion. The strategic one is now labeled "Strategic Priority."

### Also in this release

- **New:** a mission can now progress through its full real lifecycle (verification, deployment,
  acceptance, operating) instead of getting stuck partway regardless of how much work
  completed; the delivery checklist now reports progress accurately.
- **Fixed:** a bug that broke every file-editing tool call made during a delegated
  (cross-department) task.
- **New:** every department now has a real, assigned owner.
- **New:** the UI now warns when an agent is approaching its daily budget limit mid-mission,
  with an owner-only way to raise it.
- **New:** a downloadable Mission Template Guide (PDF) showing a customer with no requirements
  document yet the structure to follow, linked from Executive Office's empty chat state.
- **Fixed:** a bug in the AI Chief of Staff's core "turn a goal into a real initiative" flow
  that could crash on certain model responses.
- Test-hygiene cleanup: two automated tests were leaving permanent fake activity rows in
  whatever database they ran against; both now clean up after themselves.

`EXPECTED_MIGRATION_HEAD` = 238.

## [v4.11.0] -- 2026-08-24

### Customer Solution Delivery, Release 3

- **New:** a project can now be exported as a self-contained Docker bundle or a Kubernetes
  manifest for deployment elsewhere.
- **New:** formal customer acceptance -- criteria are proposed only from the mission's real
  approved requirements, and only an explicit human decision (accept/reject) can move it
  forward.
- **New:** a persistent "maintained customer asset" record on each delivered project (SLA,
  support responsibility, known limitations, operating cost), with its own tab on the Projects
  page.
- **Fixed:** attaching a customer's requirements document in Executive Office chat wasn't
  clearly discoverable. Added a real hint before the first message.

---

## [v4.10.0] -- 2026-08-24

### Customer Solution Delivery, Release 2

- **New:** a Solution Blueprint -- one governed step turns a mission's approved requirements
  into a structured technical plan (architecture, data model, APIs, security, deployment, test
  strategy, delivery waves).
- **New:** the Executive Board now formally reviews and approves a blueprint before delivery
  begins; approval advances the mission, rejection sends it back for revision.
- **New:** dynamic delivery-team assembly -- a project can propose a new project-scoped agent
  or a new connector, both requiring human review before ever going live, and both blocked
  automatically if they'd request access beyond what's allowed or fail a security check.
- **New:** a single requirement-to-audit traceability view for any mission.
- **New:** test evidence can now be tagged by type (unit/integration/e2e/security/etc.), not
  just pass/fail.

Migrations: 227-228.

---

## [v4.9.0] -- 2026-08-24

### Customer Solution Delivery, Release 1

The first release of a program letting ErezAgent take a customer's own requirements document and
turn it into a governed, trackable engineering delivery.

- **New:** attach a requirements document (PDF, DOCX, XLSX, PPTX, MD, TXT, CSV) in Executive
  Office chat and start a governed solution-delivery mission from it.
- **New:** requirements are extracted with a source reference back to the original document and
  classified (explicit, inferred, recommendation, assumption, open question, conflict, out of
  scope) -- nothing is ever auto-approved; a human must approve, reject, or amend each one.
- **New:** each requirement is automatically checked against what ErezAgent can already do,
  what needs configuration or extension, and what requires new development or a human
  specialist.
- **New:** a coverage analysis surfaces gaps, contradictions, duplicates, and the clarification
  questions that matter most before work begins.
- **New:** a Requirements panel on Mission Control for any customer-linked mission.

Migrations: 222, 225-226.

### Fixed

- A tenant-isolation gap on stored connector credentials (OAuth/API tokens) -- previously
  visible across tenants in a multi-tenant install. Closed, along with a related background
  token-refresh bug that could target the wrong tenant's credential.
- A mission created through the new customer-intake flow could become unreachable from Mission
  Control right after creation. Fixed.
- Starting a customer solution before sending a chat message could leave the conversation
  unlinked, breaking "Continue Conversation." Fixed.
- Live currency exchange rates were not being fetched in production due to a
  misconfigured mock-mode check -- the header showed static fallback rates. Fixed.

---

## [v4.8.0] -- 2026-08-23

### Voicebox Local Voice Provider & Voice Profiles

- **New:** a fourth voice provider option, Voicebox -- a self-hosted, local-first voice server,
  for anyone who wants voice fully off external services.
- **New:** Settings > Voice Profiles -- clone your own voice from a recording, or pick a preset
  voice. One profile is active at a time.
- **Fixed:** a tenant-scoping gap on the new voice endpoints, closed before it could affect
  real data.

Migrations: 221.

---

## [v4.7.0] -- 2026-08-22

### Executive Conversation Mode & Neural Core

- **New:** hands-free Executive Conversation Mode -- press once for a continuous
  listen-transcribe-respond-speak loop (Push-to-Talk still available).
- **New:** streaming voice playback -- responses start speaking as audio arrives instead of
  waiting for the full response.
- **New:** optional barge-in -- interrupt the assistant mid-response by speaking.
- **New:** a live "Neural Core" visualization reacting to real conversation and voice activity,
  replacing the static orb on the Executive Office chat page.
- **New:** pending approvals for the active conversation now surface inline, without leaving
  the page.

---

## [v4.6.0] -- 2026-08-22

### Company Asset Intelligence

- **New:** the real projects and ventures ErezAgent builds and operates are now visible and
  measured as company assets tied to business outcomes -- rolled into an Assets summary panel
  on Command Center and a new weighted "Assets" component of the overall Company Health score.
- **New:** each venture shows a real AI cost-to-build/operate figure, kept separate from its
  existing P&L/ROI numbers.
- **New:** projects now show their real linked deal value directly on the Overview tab.
- **New:** a "Request Change" action reopens an existing delivered project for further work
  through the same governed build/test/fix pipeline used to build it.
- **Fixed:** a tenant-isolation gap on Digital Experience assets and their recommendations,
  previously shared across every tenant.
- **Fixed:** several data-type mismatches were breaking venture P&L display and
  approval customer-context enrichment. Fixed -- venture P&L now loads correctly for every
  venture.

Migrations: 220.

---

## [v4.5.0] -- 2026-08-21

### Engineering Execution Continuity

Completes the path a mission-created project follows all the way to a real, externally reachable
published application (previously it stopped at a container on the operator's own machine).

- **New:** a mission's venture now automatically moves through branding and scaffolding instead
  of requiring a manual step.
- **New:** a real build/test/fix pipeline -- the project is built, tested, and run inside its own
  sandbox, with failures fixed and retried automatically within an approval-gated window.
- **New:** security and product-quality scans now cover the customer's own generated project, not
  only ErezAgent's own codebase.
- **New:** three ways to publish a finished project externally -- a fully automated tunnel
  (solves networking and TLS for you), automated DNS pointing at your own server, or manual
  instructions to connect your own domain/hosting. Publishing always requires explicit approval.
- **New:** the Projects page now shows real version, public URL, originating mission, and cost
  to build for every project.
- **Fixed:** a tenant-isolation gap on the projects table and its related history/decision
  tables.
- **Fixed:** a significant bug -- approving a governed execution action (creating a venture,
  starting a build, publishing a project) through the Approvals dashboard could do
  nothing at all, with the approval still showing as approved. If you approved any of these
  through the dashboard before this fix, verify the action actually happened.
- Several other bugs found and fixed during this release's own end-to-end verification, including
  one that crashed every project creation and one that crashed every real deployment job.

Migrations: 214-219.

### Fixed -- Platform Licensing

- **A significant fix:** every license issued before this release used a mismatched signing key
  and would fail verification on a real customer installation. **If you have distributed any
  license issued before this fix, it will not validate -- re-issue it.**
- **Fixed:** license resource limits (users, ventures, missions) were not enforced on
  any license. Now enforced with generous, real per-edition limits that shouldn't affect normal
  use.

---

## [v4.4.0] -- 2026-08-21

### Sandbox Executor

- **New:** a dedicated, minimally-privileged service now handles all real project build/run/test
  execution, isolated from the rest of the platform and from customer secrets. Generated project
  containers run on their own isolated network with resource limits.
- **New:** a human can now approve one bounded build/fix/test session for a project instead of
  approving each individual step separately.
- **New:** a Sandbox Executor health check on the System Health page.

Migrations: 213.

---

## [v4.3.1] -- 2026-08-20

### Fixed

- Demo data seed/reset was reachable by any authenticated user on a demo-enabled instance; now
  owner-only, and hidden from the UI for everyone else.
- The Token & ROI page's usage charts and breakdowns were permanently empty, and its "Today"
  figures were actually showing month-to-date totals. Fixed -- the page now shows real data.
- Most real AI usage wasn't being attributed to the agent that generated it, so the "By Agent"
  cost breakdown stayed empty even after the above fix. Fixed.

---

## [v4.3.0] -- 2026-08-20

### Added

- A daily job now proposes Skill improvements for skills whose quality has degraded, and proposes
  new skills for capability gaps with no good existing tool. Off by default; every proposal still
  requires the same human approval as one created manually.
- **Fixed:** the skill-quality alert could fire from a single unlucky low score on a rarely-used
  skill. Now requires a minimum sample size.

Migrations: 211-212.

---

## [v4.2.0] -- 2026-08-20

### Added -- Skill Creator

- A governed way to evaluate an existing Skill's quality and propose a new candidate Skill,
  which is then scored and refined before being submitted for the same human approval every
  other platform change requires.
- **Fixed:** skill invocations hardcoded an Anthropic model, breaking every skill on a
  deployment configured with only an OpenAI key. Now resolves whichever provider is actually
  configured.
- **Fixed:** several type mismatches in the self-improvement tables were breaking
  inserts through that path.
- **Fixed:** a tenant-isolation gap on skill invocation and permission tables.

Migrations: 210.

---

## [v4.1.0] -- 2026-08-19

### Fixed

- Enabled Row-Level Security on 17 tables that had tenant scoping defined but not enforced.
  Existing data is backfilled to the correct tenant first, so nothing is hidden or lost.
- A new initiative could get stuck in a permanently unrecoverable state if the AI board
  deliberation step failed. It's now marked failed cleanly instead of hanging.

Migrations: 209.

---

## [v4.0.1] -- 2026-08-19

### Fixed -- Critical: some deployments could fail to start after upgrading

A real customer's deployment failed to start after upgrading to v4.0.0, traced to two issues in
how the restricted, non-superuser database role introduced in an earlier release gets connected
to and provisioned on a real installation:

- The database connection string for that role had no safe fallback the way the main one does,
  so a stale or malformed value in a customer's own `.env` could crash every startup. Fixed with
  the same safe reconstruction the main connection already used.
- The restricted role was only ever created once, at first install -- an operator who enabled it
  *later* (exactly what the setup guide walks them through) ended up pointing at a role that was
  not created. Fixed: the role is now created (or re-synced) automatically on every
  container startup, so this can no longer drift regardless of when it's enabled.
- Along the way, found that the Windows installer had never had this feature added to it at all,
  and that an internal sync process had been shipping a stale, outdated copy of the Linux/macOS
  installer to customers for several releases. Both fixed.

No new configuration required; verified against a real reproduction of the reported failure.

## [v4.0.0] -- 2026-08-19

### The Living AI Organization Experience

All three real-time organizational views -- Command Center 3D, Command Center 2D, and Agent
Network -- were redesigned to reflect the real system underneath, using only real data throughout.

- **Command Center 3D:** a clearer hub design, a legible live agent count, and a real animated
  signal when one agent delegates to another.
- **Command Center 2D:** rebuilt to render real agents and departments instead of a fixed,
  outdated layout that didn't match the real org chart.
- **Agent Network:** rebuilt from a hardcoded position table into a real organizational tree --
  executives at top, one column per real department. Department heads are shown when explicitly
  assigned; each agent card now shows its real granted skills and trust level.
- **New:** a live clock and greeting in the header in your own timezone, with a way to set it in
  Settings.

### Fixed -- Critical: tenant data could go invisible after upgrading

A real customer reported their company setup had disappeared after an upgrade. Root cause: a
backfill gap in an earlier migration, plus roughly 35 backend routes that weren't scoping their
database queries to the current tenant -- invisible while the app connected as a privileged
database role, and only surfacing once a prior release correctly moved it to a restricted one.
Fixed across all affected routes, with a migration to repair any tenant data left unscoped by the
earlier gap.

### Fixed -- Critical: creating a mission, venture, action, approval, or automation rule could fail

A related but separate bug: even on correctly-scoped routes, several dozen places in the backend
that create new records weren't stamping them with the right tenant -- causing a real, visible
error for some actions (most seriously, launching a new initiative from chat, and creating a
venture) under the restricted database role. Fixed across every affected creation path.

### Fixed

- Some departments were missing from the org-chart visualizations and could visually collide with
  each other. Fixed with a layout that scales to any number of departments.
- Agents with no usage history yet were being incorrectly flagged as underperforming. Fixed.
- An agent disabled at creation couldn't be re-enabled from its own profile page. Fixed.
- Grafana's embedded monitoring panels on the Infrastructure page never loaded over HTTPS. Fixed.
- Platform Management's Backup health indicator was stuck at a misleading flat score. Fixed.

### Changed

- A sitewide legibility pass -- font sizes, weights, and contrast brought up to a consistent
  standard across the app, following a direct report that text was hard to read in places.

Migrations: 206.

---

## [v3.106.0] -- 2026-08-15

### AI Personal Chief of Staff, Release 2: Multi-User Privacy & Isolation

- **New:** personal data (memories, commitments, goals, and attention signals) now carries real
  per-user and per-tenant scoping enforced at the database level, closing the enforcement gap
  the previous release deliberately deferred.
- **Fixed -- significant:** the database role every deployment has ever connected as turned out
  to be a superuser, and Postgres superuser roles are not subject to tenant-isolation policies
  regardless of how they're configured -- meaning those policies had not been enforced
  on any deployment, for the system's entire history. Fixed by introducing a real, restricted,
  non-superuser application role that the app now connects as; installers and upgrade scripts
  updated to provision it automatically on both fresh installs and upgrades, no manual action
  needed.
- **New:** Personal Goals now has a real page on Executive Office (backend existed since the
  prior release; this adds the UI).
- Verified with a dedicated adversarial two-user isolation test suite and a full backend
  regression run through the new restricted role, confirming nothing in the application was
  relying on superuser-only permissions.

Migrations: 204-205. `EXPECTED_MIGRATION_HEAD` = 205.

---

## [v3.105.0] -- 2026-08-15

### AI Personal Chief of Staff, Release 1

- **New:** Executive Office's Morning Briefing now leads with a real digest -- what needs you
  now, what was prepared for you, what was handled automatically, what you're waiting on, and
  what to watch.
- **New:** commitment tracking ("Waiting For") -- what you owe others, what others owe you, and
  what the system has pending -- surfaced automatically as items come due.
- **New:** every new approval now includes a real "why now, recommended action, precedent, and
  cost of doing nothing" brief, built from the requesting agent's own recent decision history.
- **New:** a feed of what was handled autonomously in the last 24 hours.
- Two unrelated bugs found and fixed during this release's own verification: a crash on certain
  administrative login paths, and a database-driver bug that could crash every
  background sensor's duplicate-event check.

Migrations: 203.

---

## [v3.104.0] -- 2026-08-14

### Added / Fixed

- **Fixed -- security:** payment webhooks (Rapyd, Stripe) could accept an unsigned, forged
  payment-completed event when the corresponding webhook secret wasn't configured. Both now
  reject unsigned payloads outright.
- **New:** skill approval gating is now actually enforced -- a skill marked as requiring approval
  now genuinely pauses for one before executing.
- **New:** seven previously-defined but disabled agents (IT Manager, Customer Support, Docs
  Writer, GitHub Expert, Data Analyst, Finance & Bookkeeping, Partnership/BD) are now live, with
  nine new supporting skills.
- **Fixed:** company constitution and mission data are now scoped to their workspace; the
  constitution and mission also reach every board deliberation, and gained a full
  draft/activate/amend/archive lifecycle.
- **Fixed:** a privacy gap where a request marked private data could be routed to a
  cloud AI provider instead of staying local. Fixed.
- **Fixed:** several agents' AI-efficiency rating was mathematically stuck at the worst possible
  value regardless of real performance. Fixed.
- **New:** working Telegram alert delivery for system monitoring, and optional distributed
  tracing for troubleshooting.
- **Fixed:** the local voice-transcription fallback could return a fabricated transcript that
  looked real, when no real speech-to-text provider was configured -- risking an unintended
  action executing from junk input. It now reports clearly that transcription isn't configured.
- **New:** documents (Word, Excel, PDF, PowerPoint, CSV) can now be uploaded directly in
  Executive Office chat instead of only pasting raw text.
- **Fixed:** a tenant-data backfill gap meant a real customer's constitution and missions could
  disappear from their view after upgrading. Repaired for every affected deployment with exactly
  one tenant; a genuinely multi-tenant deployment is left untouched rather than guessed at.

Migrations: 201-202.

---

## [v3.103.0] -- 2026-08-14

### Added / Fixed

- **Fixed -- security:** a critical vulnerability finding or an exposed secret now correctly
  blocks a risky action (deploy, commit, publish, send), wired into the real dispatch path, with
  automatic security-team escalation added.
- **Fixed -- governance:** an API endpoint could change and activate an agent's own instructions
  with no approval record at all. Closed -- these changes now require a real, approved record
  before taking effect.
- **New:** an agent flagged unreliable now gets a second agent's review before its work reaches
  you.
- **Fixed:** an approved change to an agent's model or budget was being marked done without
  actually applying. Fixed.
- **Fixed:** background jobs now genuinely retry on a network hiccup instead of failing outright,
  with a way to see jobs that exhausted their retries. A background cleanup job that had been
  failing every day for weeks without reporting errors is fixed. Connected accounts now sync automatically twice
  daily instead of only on manual refresh.
- **Fixed:** approval requests, connection status changes, and revenue notifications weren't
  appearing in real time -- a page reload was required to see them. Fixed broadly across the app.

Migrations: 199-200.

---

## [v3.102.0] -- 2026-08-13

### Added -- Auth & Sessions Improvements

Global API rate limiting (300 requests/minute, 5000/hour by default) was configured but was not enforced -- now it's real, applied to every route that doesn't already carry a tighter limit of its own. `/health` and the live-events stream are exempt.

Connected services (Gmail, YouTube, Twitter, TikTok, DocuSign, Google Analytics) now automatically refresh their access token before it expires, checked every 15 minutes, instead of breaking when a token lapses.

### Fixed

The sign-in documentation now describes the real system: JWT login with MFA, role-based access, and multi-tenant isolation.

New optional setting: `OAUTH_REFRESH_LEAD_MINUTES` (default 15). No database migration required this release.

---

## [v3.101.0] -- 2026-08-13

### Added -- Intent & Routing Improvements

Saving a decision, searching memory, and creating a note no longer waste a full AI agent turn -- they now hit the memory system directly and respond immediately. A command the classifier isn't confident about now asks you to clarify (with its real second-best guess when it has one) instead of guessing and executing anyway. A command that genuinely contains two separate requests -- "post on LinkedIn and also run a security scan" -- now runs both and returns a combined result, instead of only acting on one (capped at 3 per command). If the agent a command would route to is temporarily disabled, routing now falls back to a configured deputy agent instead of failing without notice.

Every command now records its real token cost and which user sent it -- both existed as database columns before but were never populated. New environment variables: `INTENT_AMBIGUITY_THRESHOLD` (default 0.70), `INTENT_FALLBACK_THRESHOLD` (default 0.40).

---

## [v3.100.0] -- 2026-08-13

### Added -- Multi-Agent Coordination Improvements

Agents can now genuinely delegate work to each other through a real tool call -- previously this only worked if a model happened to produce an undocumented free-text convention on its own, so it rarely triggered in practice. A blocking delegation (the default) now actually waits for the delegated agent's real result and returns it in the same turn, with a 5-minute safety timeout. Delegations can now be cancelled, and cancelling one cancels everything it spawned. Each delegation now tracks its own real token cost instead of only the mission as a whole.

"Advance Stage" on a mission now creates a real task for the next stage and assigns it to the mission's agents, then returns a progress summary, instead of just changing a label.

### Fixed

Fixed a SQL bug affecting several background jobs and services (including the AI response cache and customer health scoring) where certain database queries could fail without notice. New environment variable: `DELEGATION_TIMEOUT_SECONDS` (default 300).

---

## [v3.99.0] -- 2026-08-12

### Added -- Agent Execution Model Improvements

Agents can now decide to call a skill themselves mid-response -- approval-gated for high-risk skills and bounded to 5 rounds per turn. Previously a skill only ever ran because a human or the UI explicitly invoked it; an agent's own reasoning could never cause an action to happen. An agent executing under a mission now sees that mission's real name, stage, progress, and owner in its own context, instead of no mission awareness at all.

Agent status (`executing`/`idle`/`error`) is now a real, durably-logged value with a full audit trail, not just a live UI event that vanished the moment it was shown. An agent execution failure now always writes an audit log entry and, for genuinely unexpected failures, sends a Telegram notification. Long-running conversations now proactively compress instead of hard-failing once they get close to a model's context limit. Conversation history now auto-prunes to the last 50 turns per session.

No new required configuration, no new migration.

---

## [v3.98.0] -- 2026-08-12

### Added -- Agent Definitions Improvements

Two agents (Design Manager, COO) previously had no meaningful skills assigned despite matching skills existing in the registry -- they now have real grants matching their documented responsibilities. Every documented agent's purpose, primary responsibilities, and default output format are now stored and actually shape that agent's live behavior, not just sitting in documentation nobody reads at runtime.

Monthly AI cost budgets -- previously stored and shown in the UI but not enforced -- now block execution the same way daily token budgets already do, at 110% of the configured monthly limit. A new lightweight quality check flags empty, truncated, or unexpected agent responses instead of treating them as normal, giving early warning of a stuck or misbehaving agent.

No new configuration required to upgrade.

---

## [v3.97.0] -- 2026-08-11

### Added -- Memory Quality, Session Continuity, and Enforced Approval Chains

Agent responses now only draw on genuinely relevant past context: a new relevance floor filters out low-similarity matches that were previously injected regardless of how weak the match was, and long memories are chunked instead of compressed into a single embedding, improving retrieval accuracy. Agents also recall recent conversation turns within a session instead of starting fresh on every command. Approved board decisions and completed missions now write a readable note into the connected Obsidian vault automatically, with a manual "Sync Now" button and a 6-hour background sync as backup. Memories nobody retrieves are automatically archived (not deleted) after 180 days.

Multi-step approval chains are now enforced: create an approval chain template (e.g. "Engineering review, then Owner sign-off") and any matching action automatically routes through each step in order -- a later step cannot be approved before the one before it, and rejecting a step cancels the rest of the chain. Agent-to-agent delegations now leave a visible trace in the Conversations page.

Also fixed 3 pre-existing bugs found while implementing the above: the save-insight skill crashed on every real use (missing required parameter); the search-memory and search-knowledge skills raised an error on every use (referenced a class that no longer exists); Obsidian vault sync created a duplicate memory on every re-sync of an unchanged note instead of updating it in place.

New optional settings, all with sensible defaults -- no configuration changes required to upgrade: `MEMORY_MIN_SIMILARITY` (0.70), `MEMORY_STALE_AFTER_DAYS` (180), `OBSIDIAN_SYNC_INTERVAL_HOURS` (6).

---

## [v3.96.0] -- 2026-08-10

### Added -- Connector Completeness: 8 new integrations, multi-connector categories, venture-scoped execution

Missions can now use 8 more services end-to-end: WordPress, Twitter/X, Facebook, Instagram (connects automatically once Facebook is connected), TikTok, Mailchimp, DocuSign, and Google Analytics. CRM and payment actions now automatically use whichever connected provider matches (HubSpot/Salesforce/Pipedrive for CRM; PayPal/Pelecard/Rapyd for billing) instead of failing for lack of one hardcoded choice. Web research actions now dispatch through Perplexity for real.

Fixed a related gap: a mission tied to a specific venture (e.g. a second brand) now uses that venture's own connected service instead of always falling back to the shared owner-level connection -- two ventures can each have their own Gmail, CRM, etc.

Facebook, Instagram, and TikTok posting are subject to real platform approval requirements (Meta App Review, TikTok content audit) independent of this system -- until an app is approved, posting is limited to the connecting account's own admins/testers, or to private/draft visibility on TikTok. DocuSign defaults to its sandbox environment until explicitly switched to production.

No new migration, no breaking changes.

---

## [v3.95.1] -- 2026-08-09

### Fixed -- Execution actions now report accurate status, connector reliability audit

Actions that call an external service (send email, update a CRM record, publish content, etc.) could previously report success without a connector actually configured for them. They now run through the connected service when one is available, or report a clear failure when one isn't -- status always reflects what actually happened. Drafting and analysis actions, which have no external effect by design, are unchanged. The AI planner is also now aware of which connectors are actually connected, so it favors actions that will work.

While auditing every connector against this fix, three more delivery bugs were found and fixed: Discord, Google Calendar, and Obsidian connectors now send successfully. YouTube support was upgraded from read-only to full video upload via a new Google OAuth connection (reconnect YouTube to enable it). Board deliberation summaries also no longer truncate on longer responses.

No new migration, no breaking changes.

---

## [v3.95.0] -- 2026-08-09

### Added -- Mission -> Venture Promotion

A mission can now propose creating a new tracked venture (budget wallet, P&L, market) as part of its own execution, instead of only through the manual New Venture form. Every proposal requires your explicit approval before anything is created -- exactly like any other consequential action. An approved venture is linked back to the mission that created it, and appears live on the Command Center's new Ventures panel. Board deliberation can suggest a market for the venture, but a mission stays global unless its own content clearly calls for a specific one.

No breaking changes.

---

## [v3.94.1] -- 2026-08-09

### Fixed

- A venture in a specific market (e.g. Israel) couldn't use its own market-specific skills (tax,
  legal, etc.) unless the whole deployment was scoped to that market. Fixed -- a venture's own
  market now takes priority. Added a Market selector to the New Venture form so this is actually
  usable.

---

## [v3.94.0] -- 2026-08-09

### Added -- Israel Market Skill Pack

- **New:** a Legal agent, and 42 new Israel-specific skills across Finance, Legal, Marketing,
  Sales, Operations, and Engineering -- VAT/tax/payroll, employment and e-commerce law, Hebrew
  marketing and RTL engineering, and personal career skills (CV, job search, salary negotiation).
- **New:** a market-gating mechanism so jurisdiction-specific skills only ever activate for a
  deployment actually scoped to that market -- a non-Israeli deployment carries the same skills
  inertly.
- **Fixed:** the seeded Israeli VAT rate was out of date. Corrected to the current rate.

Migrations: 193.

---

## [v3.93.0] -- 2026-08-08

### Added -- Voice & Command Bar

- **New:** you can now address a specific executive directly by role ("CFO, what's our cash
  position") from the command bar or voice, and it routes straight to them.
- **New:** command-bar and voice conversations now show up in the same conversation history as
  Agent Chat, instead of being separate and untitled.
- **New:** you can now switch which venture you're working in by voice or command, and approve
  or reject a pending approval the same way.

---

## [v3.92.0] -- 2026-08-08

### Fixed -- Production Readiness Pass

A UX and code audit of Executive Office, Command Center, and the Organizational Brain found and
fixed a broad set of issues in one pass:

- **Fixed:** a configuration flag no longer lets demo data appear in a production deployment.
- **Fixed:** popup panels across roughly 23 pages could render misaligned from the screen under
  certain animation conditions. Fixed consistently everywhere.
- **Fixed:** Executive Office's Decision Queue approve/reject buttons weren't actually connected
  to the backend -- clicking them did nothing to the real record. Fixed to use the same real
  approval mechanism as the rest of the app.
- **Fixed:** a naming collision between two different things both labeled "Command Center."
  Renamed one to "Chat & Launch."
- **New:** the 2D organizational view gained a department legend and click-to-inspect, matching
  the 3D view.
- **Fixed:** the Ventures page could skip refreshing a venture's financial data after an
  update. Fixed.
- **Fixed:** Grafana (internal monitoring) wasn't reachable through the same secure domain as the
  rest of the app. Fixed.
- **Fixed:** third-party base software versions used by this platform are now pinned to specific
  tested versions for reliable installs, after an untested upstream version change caused a real
  crash during this release's own verification.
- **Fixed:** the installer now gives a clear error if run from the wrong folder, instead of
  failing partway through with a confusing message.
- Removed unused legacy code left over from earlier development.

---

## [v3.91.0] -- 2026-08-08

### Added -- Complete the Living AI Company Experience

- **New:** the Morning Brief now leads with real organizational state -- stalled or overdue
  missions, top waiting approvals, and what changed since the last brief -- not just market news.
- **New:** clicking an agent in Command Center now opens an inspect panel in place (profile,
  current mission, delegation history) instead of navigating away.
- **New:** a live panel showing who's currently executing and recent agent-to-agent handoffs.
- **New:** pending approvals in Command Center are now directly actionable -- approve, reject, or
  discuss inline.
- **New:** Chronicle gained a Replay mode to step through a mission or venture's recorded history
  event by event.

### Fixed

- **Significant:** Product Assurance's route health check had been reporting nearly every route
  as failing, due to a missing configuration value in this environment plus a real design flaw
  in how the scanner tested routes that require specific inputs. Both fixed -- the real pass rate
  is near 100% on every testable route.
- Release certification could get permanently stuck showing "running" after a certain kind of
  failure. Fixed to report the real failure instead of hanging indefinitely.
- A background-tasks API endpoint was unreachable due to a routing order bug. Fixed.
- Several places in the backend referenced database columns that didn't actually exist, breaking
  Strategic Objectives and a few other areas. Fixed.
- A real rendering bug, reported directly: content in the new inspect panel could render cut off
  and unreadable. Fixed.

---

## [v3.90.0] -- 2026-08-07

### Living Command Center Phase 2

- **New:** a real department hierarchy now backs every department-aware feature, replacing a
  disconnected duplicate. A new Department Center page manages departments and their budgets.
- **New:** a single "current scope" (which venture/objective/department you're viewing) now
  persists as you navigate, instead of resetting on every page.
- **New:** the 3D Organizational Brain now genuinely reflects live activity -- real delegation
  connections between agents, a visible pulse on agents currently working, department-based
  coloring (previously almost every agent looked the same dull color), wider spacing so agents
  in the same department are distinguishable, a closer default camera view with zoom, and a
  hover tooltip identifying each agent.
- **New:** a Twitch connector for ventures running a streaming/community channel.
- **Fixed:** System Health was incorrectly flagging fresh installs as out of date. The header's
  live agent count could show a stale zero on some pages. An analytics endpoint's agent count
  was always zero. All fixed.

Migrations: 192.

---

## [v3.89.0] -- 2026-08-07

### Living Command Center Phase 1

- **New:** a mission created from a chat conversation now actually runs -- a real plan is
  generated, executed step by step, and progress is tracked all the way to genuine completion,
  instead of the mission just sitting frozen after creation.
- **New:** agent-to-agent delegation now genuinely works -- when an agent's response indicates
  it wants to hand off part of the work, that handoff is now created and executed for real.
- **New:** missions are now linked to the venture and objective they belong to, so a venture's
  missions can be viewed as a group.
- **New:** a "Send Test Telegram" button, matching the existing test-email button, to verify
  notifications work.
- Several real bugs found and fixed during this release's own end-to-end verification, including
  one that had been degrading every Executive Board deliberation down to a CEO-only
  decision instead of a full 5-executive discussion. Board deliberation confidence roughly
  tripled after the fix.

Migrations: 191.

---

## [v3.88.2] -- 2026-08-07

### Fixed

A direct customer question surfaced that a newly launched mission had no real owner and did not progress after creation. Fixed:

- **New:** a launched mission now gets a real, currently-active agent assigned as its owner, who
  posts a real kickoff message with next steps back into the originating conversation.
- A correctness pass on Executive Board deliberation fixed roughly a dozen defects: a board
  deliberation now uses the full board's opinions rather than a single executive's, and several
  background monitoring jobs that referenced columns that do not exist were corrected. All were
  checked against the live system as well as the test suite.
- A CI configuration bug that had been masking a real test-reliability issue for some time was
  also found and fixed.

---

## [v3.88.1] -- 2026-08-07

### Fixed

A release-process mistake caused v3.88.0's Obsidian vault import feature to be reverted by an
automated sync immediately after shipping. Re-applied correctly; no other part of v3.88.0 was
affected.

---

## [v3.88.0] -- 2026-08-06

### Fixed -- real customer feedback

A customer's first real session surfaced four issues, all fixed in this release:

- **New:** a mission created from an Executive Office conversation can now be reopened later,
  continuing right where the conversation left off, instead of losing that context the moment
  you navigate away.
- **Fixed:** fresh installs no longer ship with hardcoded demo missions.
- **New:** connecting a service (Gmail, Slack, etc.) now lets you choose which venture it
  belongs to, for anyone managing multiple brands.
- **New:** the installer can now detect and import an existing local Obsidian vault, rather than
  always starting with an empty one.

Migrations: 190.

---

## [v3.87.0] -- 2026-08-06

### Revenue Operating System, Phase 3

- **New:** automated upsell/expansion outreach for healthy, high-fit customers.
- **New:** renewal outreach is now drafted automatically as a customer's renewal window
  approaches -- always as a draft, never sent without approval.
- **New:** connector credentials (payment, CRM) can now be scoped per venture instead of only
  one shared global credential per provider -- important for anyone running multiple brands.
- **New:** four more inbound lead channels -- Google Ads, Meta Lead Ads, WhatsApp, and SMS (via
  Twilio). LinkedIn Lead Gen Forms can receive notifications but full lead detail requires
  partner approval not available in this environment, stated honestly rather than implied.
- **New:** push-sync to three CRM providers (HubSpot, Pipedrive, Salesforce) for newly captured
  leads.

Migrations: 189.

---

## [v3.86.0] -- 2026-08-06

### Revenue Operating System, Phase 2

- **New:** renewal outreach -- a list of customers whose contract is renewing soon, and an
  AI-drafted renewal email (with a live payment link) for any of them, sensitive to their real
  churn risk.
- **New:** two more payment providers, Rapyd and Pelecard, can now generate a payable link for
  an ad-hoc amount, alongside the existing Stripe/PayPal support.
- **Fixed:** a data-type mismatch affecting several core tables (including every AI call log and
  every mission) was found to be far more widespread than first understood and fully corrected.
  A related bug had left customer lookups broken. Both fixed.

Migrations: 188.

---

## [v3.85.0] -- 2026-08-06

### Revenue Operating System, Phase 1

The first release of a complete revenue-closing loop: a lead captured through any channel is
AI-qualified, AI-quoted with a real payment link, closed, and attributed back to its source.

- **New:** a generic inbound lead capture endpoint for any acquisition channel (website form,
  automation bridge, chat widget, ad platform).
- **New:** AI-driven lead qualification and quoting, with quotes sent through the same
  approval-gated outreach flow as existing manual outreach.
- **New:** campaign attribution -- see revenue roll up from campaign to deal.
- **New:** Stripe and PayPal payment links are now generated automatically for a quote (Rapyd
  and Pelecard follow in the next release).
- **New:** revenue data can now be scoped per venture, for anyone running more than one brand.
- **Fixed -- significant:** a data-type mismatch on several revenue-related tables is corrected,
  and basic deal creation and outreach sending are now verified working end-to-end.
- **Fixed:** the EULA and Privacy Policy were missing from the in-app documentation viewer.
  Added.

Migrations: 187.

---

## [v3.84.0] -- 2026-08-05

### Fixed

- **New:** added a Windows upgrade script with the same safety checks (compatibility validation,
  backup checkpoint, automatic rollback on failure) the Linux/macOS upgrade script already had --
  previously the documented Windows upgrade steps had none of these.
- **Fixed -- significant:** the Linux/macOS installer had been pinning new installs to a version
  16+ releases out of date due to a stale hardcoded value, meaning every fresh install through
  that path was missing well over a dozen releases' worth of fixes, including a full security
  hardening release. Fixed to always install the current version.

---

## [v3.83.0] -- 2026-08-05

### Fixed -- `.env` file permission hardening

A real customer security concern: an internet-facing server was storing the `.env` file (30+
plaintext secrets, including the key that encrypts stored credentials) with no file-permission
restriction at all.

- **Fixed:** every install and upgrade path, on both Windows and Linux/macOS, now restricts the
  `.env` file to only the accounts that need it, immediately after writing it.
- **New:** a standalone tool to apply this same restriction to an already-deployed `.env` file at
  any time, with zero downtime.

---

## [v3.82.1] -- 2026-08-04

### Fixed

Two issues found within hours of the v3.82.0 release, from a real customer upgrade:

- System Health was incorrectly showing a "database out of date" warning on a fully up-to-date
  v3.82.0 install. Fixed.
- Several background monitoring metrics (security findings, revenue pipeline) had not
  been updating due to a query error. Fixed.

---

## [v3.82.0] -- 2026-08-04

### Fixed -- Security Hardening Release

A deep code-review pass found and fixed 16 issues across authentication, multi-tenant isolation,
and execution approval, and added the platform's EULA and Privacy Policy.

- **Fixed -- significant:** approving, rejecting, or rolling back a critical governed action had
  no owner-only restriction -- any authenticated user could do it. Fixed.
- **Fixed -- significant:** multi-tenant data isolation had not been wired up end to
  end, and could in some cases throw a hard database error instead of working correctly.
  Fixed.
- **Fixed:** two-factor authentication secrets are now encrypted at rest (previously stored in
  plain text).
- **New:** protection against a duplicate governed-action submission creating two runs of the
  same action.
- **Fixed:** an AI plan could get permanently stuck mid-execution after a background worker
  crash. It now resumes correctly.
- **Fixed:** several AI calls across the platform weren't being logged for cost tracking. Fixed.
- **Fixed:** password reset now sends a security notification email after a successful reset,
  and the reset endpoint can no longer be used to check which emails are registered.
- **Fixed:** the login rate limiter was incorrectly treating every visitor as the same client
  behind the reverse proxy, making the real per-person limit far too strict in practice. Fixed.
- **Fixed:** the quickstart installer wasn't generating a Redis password or a real Grafana admin
  password, both real gaps versus the recommended installer. Fixed.
- **New:** added the EULA and Privacy Policy, both describing the platform's actual behavior (no
  telemetry, fully offline license validation).
- Several smaller frontend reliability fixes: some pages were calling the backend directly
  instead of through the app's standard service layer (also fixing a real authentication bug
  this caused for Obsidian vault access); a few data stores weren't surfacing fetch failures to
  the UI; live-update reconnection now gives up gracefully instead of retrying forever.
- Upgraded a core security library to clear three disclosed vulnerabilities.

Migrations: 185-186.

---

## [v3.81.4] -- 2026-08-03

### Fixed

Found during real customer deployment testing on Windows Server:

- **Fixed -- significant:** on a fresh install or upgrade, some background services could start
  querying the database before migrations finished running, causing startup failures. Fixed by
  correcting the startup order.
- **Fixed:** two dashboard cost figures referenced the wrong database column and had not
  been updating.
- **New:** self-service account recovery -- a "Forgot password?" flow (when email is
  configured), including resetting a lost two-factor authenticator, plus a documented
  command-line recovery option that always works even without email configured.
- **Fixed:** the Web Installer's system-detection step could fail without notice with no way to
  retry or see what went wrong. Now shows a clear error and a retry button.

---

## [v3.81.3] -- 2026-08-03

### Fixed

- **Fixed -- significant:** published container images were missing the plain version-number
  tag that every upgrade script and guide actually references, blocking the documented
  pinned-version upgrade path for every release since this began. Fixed.
- Cleaned up encoding corruption (broken arrows and tree-diagram characters, and a few dropped
  words) found in several customer-facing guides.

---

## [v3.81.2] -- 2026-08-03

### Fixed

The previous release's automated sync to the public installer repository overwrote some
installer files there with older, worse versions than what customers already had -- a real
regression. Recovered the correct content and fixed the underlying version-detection bug in the
sync process that let it happen without notice.

---

## [v3.81.1] -- 2026-08-03

### Fixed

- Re-applied installer work from the previous release that had been made in the wrong
  repository and was at risk of being overwritten; corrected two version numbers that
  had drifted out of sync in the public installer repository.
- **New:** a one-time safety check now runs before every install/upgrade to migrate any
  data sitting under an old storage-volume name to the currently expected name, so a future
  naming change can never silently orphan a customer's existing data. Verified against real
  Docker volumes.

---

## [v3.81.0] -- 2026-08-02

### Changed -- UI Consolidation & Platform Hardening

- Eight pairs of overlapping screens were merged into single tabbed pages (Chronicle, Connectors,
  System Health, Capability Engine, Workflows, Conversations, Audit Log, Security Assurance),
  with old links redirecting automatically. Two unused pages were removed.
- License management is now exclusively under Licensing Department (owner-only); Platform
  Management no longer duplicates it.
- **Fixed:** the System Health dashboard was incorrectly reporting several healthy services as
  failed, due to a background monitoring initialization gap in the worker process. Fixed.
- **Fixed:** the local AI routing feature could crash a background job on some older deployments
  if a setting was missing. Fixed to use a safe default.
- **Fixed:** the Web Installer could leave supporting services (monitoring, reverse proxy)
  crash-looping on a fresh Windows Server deployment due to missing configuration files. Fixed
  to generate them automatically.
- **Fixed -- significant:** the background worker was missing most of its configuration,
  including the key needed to decrypt stored credentials -- meaning morning briefings, overnight
  digests, and approval alert emails were never being sent. Fixed.
- **New:** a comprehensive UI Guide added to the in-app documentation, explaining every screen.
- **Fixed:** a page-refresh bug that could show an error instead of the app on directly
  navigating to the in-app docs. A container health-check false-negative. Some stale
  documentation duplicates removed.
- **New:** the same legacy-storage-volume migration safety net described in the following
  release notes was first introduced here, for the public installer repository specifically.

---

## [v3.80.0] -- 2026-08-02

### Added -- Multi-Provider AI Gateway

- **Fixed -- significant:** several AI features (board deliberation, AI planner, goal planning,
  outcome evaluation, context compression, defect classification, connector insights) were
  hardcoded to Anthropic and simply didn't work for anyone who had only configured an OpenAI or
  Google key. Fixed -- all AI calls now route through a real multi-provider gateway that works
  with whichever provider is actually configured.

---

## [v3.79.0] -- 2026-08-01

### Fixed -- Production Security & Personalization Hardening

- **Fixed -- security:** 13 API endpoints for connector setup were missing authentication
  entirely. Fixed.
- **Fixed -- security:** a database query timeout protection was resetting after every commit,
  leaving later queries unprotected. Fixed.
- **New:** all backend services now have proper container health checks.
- **Fixed -- significant:** the platform's own developer's name, location, and email were
  hardcoded as defaults in several places a real customer would see (the AI's own system
  identity, outreach emails, support links). All replaced with each deployment's own configured
  owner information.
- **Fixed:** the System Health dashboard was showing a false "database out of date" warning.
  Fixed.
- **Fixed:** connectors already configured through the older Connectors page were being
  incorrectly flagged as missing in the newer Connector Setup page. Fixed, with a clear
  indicator when a connector is already configured.
- **New:** a search bar for the in-app documentation viewer.
- **New:** a Discord connector (webhook-based).
- **Improved:** the Executive Board's default model upgraded to a more capable one; network
  requests from the browser now time out gracefully instead of potentially hanging forever.

---

## [v3.78.0] -- 2026-08-01

### Execution & Approval Reliability

Nine issues found and fixed ahead of the first production mission:

- **Fixed:** AI plan generation could block other work for up to 30 seconds per call. Now runs asynchronously without blocking.
- **Fixed:** Parallel plan steps could corrupt each other's progress under concurrent load. Steps now execute in isolated sequence.
- **Fixed -- significant:** Steps requiring human approval could be marked complete and let dependent steps run before approval was actually given. Approval is now strictly required before execution continues.
- **Fixed:** Actions awaiting approval sometimes did not appear on the Approvals dashboard. They now always appear there, with Telegram and email notification.
- **Fixed:** Clicking Approve twice quickly could trigger the same action twice. Approval is now a single atomic operation.
- **Fixed:** A multi-step goal that partially failed could be reported as fully completed. Partial outcomes are now reported correctly.
- **Fixed:** A malformed AI response during goal planning could leave behind an orphaned, unapprovable record. Such failures are now recorded cleanly with no leftover record.
- **Fixed:** Email sending and background orchestration jobs could leak database connections over time. Both now reuse a shared connection pool.
- **Fixed:** AI planning cost was not always tracked on the cost dashboard. Now every planning call is tracked.
- **Fixed:** Some plan-triggered actions lost their link back to the originating mission. That link is now preserved end-to-end.

Migrations: 184.

---

## [v3.77.0] -- 2026-08-01

### Connector Setup Wizard

- **New:** a guided Connector Setup wizard (`/connector-setup`) walks you from a business goal (send email, post to Slack, track payments, and 7 others) to the specific connectors that unlock it, then through activation -- no manual environment configuration required.
- **New:** connectors can now be activated separately per venture, so, for example, Company A and Company B can each connect their own Gmail account independently.
- **New:** after activating a connector, you get a short AI-generated summary of what it now enables.
- **New:** an Activation Status view shows overall setup progress and highlights the highest-value connectors you haven't activated yet.
- **New:** added Discord as a connector (notifications via webhook).

Migrations: 182-183.

---

## [v3.76.0] -- 2026-07-31

### Fixed -- significant

AI-planned actions (from the Goal Planner and Workflow Planner) now run through the same execution path as every other action in the system: autonomy-tier checks (auto-run, human approval required, or blocked), a full audit trail, and real dispatch through connectors (email, Slack, calendar, etc.) when applicable.

---

## [v3.75.0] -- 2026-07-31

### Goal Planner

- **New:** a Goal Planner page (`/goal-planner`) lets you submit a high-level business goal in plain language. Claude breaks it down into an ordered sequence of concrete plans, which you can review and approve as a group.
- **New:** approved goals execute their plans in order automatically. If an earlier stage fails, later stages that depend on it are skipped rather than run against a broken prerequisite.
- **New:** goal progress, per-stage status, and the reasoning behind the breakdown are all visible in the UI.

Migrations: 180-181.

---

## [v3.74.0] -- 2026-07-31

### Workflow Planner

- **New:** a Workflow Planner page (`/workflow-planner`) turns a business objective into a validated, multi-step execution plan generated by Claude, with steps run in parallel where possible and automatic retry/skip/escalate handling on failure.
- **New:** every completed plan is automatically evaluated for whether it met its objective, and successful plans are saved as reusable templates that speed up future planning on similar objectives.
- **New:** plan progress, step-by-step status, and failure details are visible in real time in the UI.

Migrations: 176-179.

---

## [v3.73.0] -- 2026-07-31

### System Health Dashboard

- **New:** a System Health page (`/system-health`) continuously monitors 15 core components (API, frontend, worker, database, cache, connectors, security, licensing, and more), refreshing automatically every 5 minutes with a 48-hour history view and a live status indicator in the sidebar.
- **New:** connectors can now declare dependencies on each other, so the system can validate that everything an action needs is actually in place before running it, and tell you what's missing if not.

Migrations: 174-175.

---

## [v3.72.0] -- 2026-07-31

### Capability Engine

- **New:** a Capability Engine page (`/capability-engine`) with a marketplace of 41 pre-built connectors across 27 categories (video/image generation, e-commerce, CRM, accounting, HR, social media, payments, and more), each activated with your own API key and a live health check.
- **New:** when the system identifies a mission or objective that needs a capability it doesn't yet have, it now automatically suggests the closest matching connector and tracks the gap until it's resolved.
- **New:** default autonomy rules were added for 10 departments, so newly activated actions come with sensible approval requirements out of the box (for example, payment actions require approval by default; read-only research actions run automatically).

Migrations: 169-173.

---

## [v3.71.0] -- 2026-07-28

### Execution Hub

- **New:** an Execution Hub page (`/execution`) is the new home for autonomous actions -- a registry of 33 built-in actions across 11 categories (email, CRM, sales, finance, engineering, and more), each with a defined risk level and default approval requirement.
- **New:** a 4-level autonomy system governs every action: run immediately, approve within 24 hours, approve before running, or never run autonomously. High-risk actions like contracts, payments, and code deployment require approval by default.
- **New:** every action run now has a full, permanent audit trail (submitted, approved, executed, failed, rolled back, etc.), and actions that support it can be rolled back after the fact.
- **New:** Execution Hub shows live runs awaiting approval, the full action registry, autonomy policies by department, and analytics on run volume and spend.

Migrations: 165-168.

---

## [v3.70.0] -- 2026-07-30

### Fixed

- **Fixed:** the Finance Budgets tab could crash instead of loading. Fixed, and leftover sample budget data was removed so the tab now starts empty until you add real budgets.
- **Fixed:** Security Assurance action buttons (acknowledge, create/approve repair proposal, run pentest, create verification) gave no feedback while working and could be clicked repeatedly. They now show a loading state and disable until complete; failures now show a clear error message. Failed or errored verifications can now be re-run in place.
- **Fixed:** the Product Assurance certification status now always shows the current app version instead of a stale one.
- **Fixed:** the Issue License button gave no visual feedback when required fields were missing. It's now visibly disabled until the form is complete.

### New

- **New:** a Run Scan button on the Security Center page triggers an on-demand security scan.
- **New:** the Localization settings form now includes a quick-reference panel for timezone, language, locale, and currency codes.
- **New:** a Send Test Email button in Platform Management lets you verify email delivery is working.
- **New:** an Open license edition (unlimited users, resale/white-label rights, full API, SLA support) is now available alongside Personal, Professional, and Enterprise.

---

## [v3.69.1] -- 2026-07-30

### New

- **New:** a Mail Log tab in Platform Management shows every email and Telegram notification the system has sent, with status and error details.
- **New:** Domain & SSL settings can now be configured directly in the UI, with a generated setup snippet and step-by-step activation guide.
- **New:** local/self-hosted AI models are now supported via Ollama, with a curated model catalog, connection test, and setup guide in Settings.
- **New:** an owner-only unlimited/perpetual license type is available for internal issuance from Platform Management.

### Fixed

- **Fixed:** a recurring background job could fail every couple of minutes due to a data-type mismatch. Fixed.
- **Fixed:** the Migrations view in Platform Management could show already-applied database migrations as still pending. It now reflects the true applied state.

---

## [v3.69.0] -- 2026-07-29

### Fixed

- **Fixed:** installer backup configuration could fail on some host setups (especially Windows); backups now use a simple, configurable folder path.
- **Fixed:** installers could leave old containers running instead of replacing them on re-install.
- **Fixed:** installer credential fields (admin/database/cache passwords) are now editable during setup instead of forced to auto-generated values.
- **Fixed:** display corruption in the Windows installer text and the web installer's step checkmarks.
- **Fixed:** the owner's name is now configurable and used consistently in briefings and emails, instead of being hardcoded.
- **Fixed -- significant:** the Infrastructure page could show mock data in production instead of real data.
- **Fixed:** chat messages had no length limit, allowing runaway AI cost from oversized input. A reasonable limit is now enforced.
- **Fixed:** the Executive Office chat used a separate, less secure authentication path than the rest of the app. It now uses the same secure session handling as everywhere else.
- **Fixed:** a background guidance job could fail without notice and leave a lock stuck. It now recovers cleanly on failure.
- **Fixed:** an internal-only API endpoint had a development authentication shortcut that should not have shipped. Removed.
- **Fixed:** 7 pages (Approvals, Audit Log, Mission Control, Revenue, Security Center, Agent Policy, Intelligence Economy) could show a stale or blank screen when data failed to load. They now show a clear error message instead.
- **Fixed:** a couple of list endpoints could return unbounded or misleading results. Both now behave correctly.

### New

- **New:** Domain & SSL configuration is now visible in Settings, with current status and a setup guide.
- **New:** notification history can now be filtered per organization in multi-tenant deployments.

Migrations: 163-164.

---

## [v3.68.0] -- 2026-07-29

### New

- **New:** a Notification Log records every email and Telegram delivery attempt (recipient, status, error if any), viewable via the API. If emails aren't arriving, check that an email provider is actually configured -- the default setting does not send real email.

### Fixed

- **Fixed -- significant:** the web installer's bundled setup was missing 7 of 14 required services (monitoring and reverse-proxy containers), leaving some deployments incomplete. All services are now included.
- **Fixed:** backup folder configuration in the installer is now a simple, portable path that works reliably across platforms.
- **Fixed:** the Linux/macOS installer now generates a complete configuration file (previously only a handful of settings were included) and waits for the database and API to be genuinely ready before finishing, instead of a fixed delay.
- **Fixed:** license tiers are now named and defined consistently everywhere (Personal, Professional, Business, Enterprise), with a real feature-comparison table in Platform Management replacing placeholder text.

Migrations: 162.

---

## [v3.67.0] -- 2026-07-28

### Owner Email Notifications + License Identity Fix (Phase 190)

---

## [v3.66.0] -- 2026-07-28

### Production Fixes + Venture Connectors (Phase 189)

---

## [v3.65.0] -- 2026-07-27

### Fixed

- **Fixed:** the Docs page could render blank; removed 3 stale, non-functional translated guide tabs and restored the User Guide content.
- **Fixed:** the Department Evolution page could show an error on load in some deployments. Fixed.
- **Fixed:** Platform Management's "What's New" refresh button gave no feedback while loading.

### New

- **New:** failed or pending backup jobs can now be deleted from Backup Center.
- **New:** Company Localization settings can now be edited directly in Platform Management instead of only being viewable.

---

## [v3.64.0] -- 2026-07-27

### Fixed

Nine web installer reliability fixes for cross-platform deployment: crash avoided on Docker Desktop/WSL2 path handling, local backup destination support (Docker volume, local folder, NFS, or S3), fallback support for older Docker Compose versions on Linux, a fixed download URL, an expanded set of configurable secrets, and a full observability stack (monitoring, logging, dashboards) now included in the standard installer bundle.

---

## [v3.63.0] -- 2026-07-26

### Fixed

- **Fixed:** the owner's display name was baked in at build time and could not be changed at deployment without rebuilding. It's now read from configuration at startup and can be set per-deployment.

---

## [v3.62.0] -- 2026-07-26

### Product & Security Assurance

- **New:** release certifications now capture richer evidence -- commit, app version, test coverage percentage, test duration, and screenshots -- visible on the Certifications tab.
- **New:** a browser-based scan can now visit each page of the app, capture a screenshot, and record any console errors, as part of release certification.
- **New:** UI routes can now be auto-discovered from the API definition, so new pages are tracked for test coverage automatically.
- **New:** an independent verification agent can automatically re-test a resolved security finding and confirm the fix actually holds, closing it automatically if it does.
- **New:** security scanning now also covers frontend dependency vulnerabilities, leaked secrets, and risky Dockerfile patterns.
- **New:** containment (the emergency "block this route" mechanism) now supports scoping to a specific HTTP method, an automatic expiry time, and an incident reference, with a full audit trail of every activation.

Migrations: 159-161.

---

## [v3.61.0] -- 2026-07-26

### Security Assurance Division

- **New:** a Security Assurance page (`/security-assurance`) is now the home for ongoing security oversight, with 4 areas: Findings, Repair Proposals, Penetration Testing, and Emergency Containment.
- **New:** daily automated code and dependency scans surface security findings, deduplicated and severity-ranked.
- **New:** a weekly automated penetration test runs read-only OWASP Top 10 checks against explicitly authorized targets only.
- **New:** for a given finding, an AI-generated repair proposal (analysis, affected files, suggested fix) can now be created, reviewed, and approved before being applied.
- **New:** an emergency containment switch can instantly block a specific route platform-wide if needed, without a redeploy.
- **New:** releases are now gated on open security findings -- a release is blocked if there are open critical findings, or 3+ open high-severity findings.

Migrations: 156-158.

---

## [v3.60.0] -- 2026-07-26

### Product Assurance Division

- **New:** a Product Assurance page (`/product-assurance`) tracks route-level test coverage, defects (functional, visual, performance, accessibility, security, data), and release certifications in one place.
- **New:** a weekly automated scan checks all tracked routes and records pass/fail status.
- **New:** each release can now be certified, blocked, or conditionally certified based on open defect severity, with an AI-generated summary of the release's readiness.
- **Fixed:** brand-specific connector credentials (e.g. a venture's own Gmail account) now resolve correctly everywhere a connector is used, instead of only in some code paths.

Migrations: 154-155.

---

## [v3.59.0] -- 2026-07-25

### Fixed / New

- **Fixed -- significant:** demo data seeding and reset could previously be triggered accidentally on a production instance, wiping real data. Both now require demo mode to be explicitly enabled, and a reset is always recorded in the audit trail first.
- **New:** the 3D organization graph on the dashboard now shows your actual live agents (status, department, active missions) instead of placeholder nodes.
- **New:** ventures/brands can now have their own connector credentials (for example, a dedicated Gmail account per brand), falling back to the owner's personal credential when none is set.

Migrations: 153.

---

## [v3.58.0] -- 2026-07-25

### Agent Chat, Briefing History & Task Execution

- **New:** a persistent Agent Chat page keeps full conversation history across sessions, with a session list you can create, rename, and delete.
- **New:** a Briefing History page shows every past daily briefing, with a button to generate today's on demand.
- **New:** an Agent Tasks page lets you assign a task to an agent in plain language; the agent breaks it into steps, runs the safe ones automatically, and routes anything risky to you for approval.
- **New:** Claude Opus 5 is now available as a model option.

### Fixed

- **Fixed:** fresh installs could fail to start due to a missing cache password. Fixed, along with several other installer reliability issues (health-check accuracy, internal networking).

Migrations: 151-152.

---

## [v3.57.0] -- 2026-07-25

### AI Research Center

- **New:** a Research Center page (`/research`) runs a research query across your own memory, live web search, and a neural search engine, then synthesizes the results into a single AI summary you can inject into board decisions.
- **Fixed:** backup schedules could not be deleted or toggled on/off from the UI. Both are now supported.

Migrations: 149-150.

---

## [v3.56.2] -- 2026-07-25

### Fixed

- **Fixed:** Google Gemini models are now selectable as an AI provider in Settings.
- **Fixed:** unreadable dropdown text and unlabeled fields on the Backup schedule form.

## [v3.56.1] -- 2026-07-25

### Fixed

- Minor code-quality fixes with no user-facing behavior change.

## [v3.56.0] -- 2026-07-25

### New

- **New:** the dashboard's neural network visualization was rebuilt as a fully 3D, animated view, with a toggle to switch back to the classic 2D view. Your preference is remembered.
- **New:** a guided demo environment (a fictional company with 20 agents, 7 missions, and 3 walkthrough scenarios covering revenue growth, product launch, and incident response) can now be loaded or reset from Settings, with no technical setup required.
- **New:** completed backups can now be restored directly from the Backup Center, with an optional dry-run to validate first. Backup schedules can be created with common presets (daily, every 6 hours, weekly, monthly) or a custom schedule.
- **Fixed:** the Settings page's backup section was not showing real backup history. It now does, with inline restore actions.

---

## [v3.55.0] -- 2026-07-25

### Google Gemini Provider & Capability Portfolio Optimizer

- **New:** Google Gemini is now supported as an AI model provider, with the full current model lineup available.
- **New:** a capability portfolio analysis identifies capabilities that could be shared across departments instead of duplicated, ones that are paid for but unused, overlapping tools that could be consolidated, and unclear ownership -- with an estimate of potential annual savings.

---

## [v3.54.0] -- 2026-07-25

### Security Hardening

A round of security review turned up and fixed 15 issues:

- **Fixed -- significant:** capability health checks could be tricked into making requests to internal/private network addresses. Blocked.
- **Fixed -- significant:** a health-check lookup could potentially be used to enumerate unrelated stored credentials. Restricted to a fixed, safe allowlist.
- **Fixed -- significant:** capability creation/approval/editing actions were not properly restricted to owner-level accounts. Now enforced.
- **Fixed:** an internal authentication mismatch could incorrectly reject valid owner-level API key requests.
- **Fixed -- significant:** hardened how tenant context is tracked across pooled database connections, closing an edge case that could carry the wrong context into a later request.
- **Fixed:** the development-only authentication shortcut is now restricted to localhost.
- **Fixed:** an internal endpoint accepted unvalidated request data. Now validated.
- **Fixed:** row-level tenant isolation is now enforced on 4 additional tables (department capability tracking) and on the core AI capability catalog.
- **Fixed:** the local development network ports for the database and cache are no longer exposed by default; the internal analytics dashboard no longer allows anonymous access.
- **Fixed:** a licensing safety default was changed from a permissive development default to a safer evaluation default.
- **Fixed:** a rare frontend error when a license restriction message was shown.
- **Fixed:** capability creation errors are now shown inline instead of failing without notice.

Migrations: 146-147.

---

## [v3.53.0] -- 2026-07-24

### Capability Intelligence

- **New:** before recommending that a department acquire a new tool, the system now checks whether the company already owns something that covers the need, and recommends that instead of a new purchase where possible.
- **New:** a "Find by Need" search on the Capabilities page lets you search the full capability catalog in plain language and see what's already owned versus what would need to be acquired.
- **Fixed:** capability creation and updates could fail due to an internal database query error. Fixed.

Migrations: 145.

---

## [v3.52.0] -- 2026-07-24

### Department Evolution

- **New:** a Department Evolution page (`/department-evolution`) closes the loop on underperforming departments: when a department consistently misses a performance target, the system detects it, generates capability recommendations for the board to review, and -- once a tool is approved and acquired -- automatically checks 90 days later whether it actually improved the metric.
- **New:** weekly automated scans check every department's metrics for repeated misses and evaluate ROI on tools acquired 90 days prior.
- **New:** 7 departments (marketing, sales, development, security, finance, customer success, operations) come with default performance targets out of the box.

Migrations: 144.

---

## [v3.51.0] -- 2026-07-24

### Capability Acquisition Framework & Design Team

- **New:** the system can now govern how it acquires new tools (integrations, API services, CLI utilities) through a formal lifecycle: discovery, evaluation, recommendation, approval, acquisition, validation, and ongoing review. A Capabilities page (`/capabilities`) tracks the catalog, with cost, health status, and use cases per tool. Ships with 6 initial capabilities pre-registered.
- **New:** a Design Intelligence panel can generate UI components, research proven design patterns, and run an automated design review (visual capture, accessibility/performance scoring) against real pages.

### Fixed

- **Fixed:** dropdown menus were hard to read in dark mode on some browsers; long agent names and analytics labels could overflow their containers instead of truncating cleanly. Both fixed.

---

## [v3.50.0] -- 2026-07-24

### Fixed

- **Fixed:** the owner's local production environment could show licensing errors on the FinOps page due to a missing license file. It now always runs with full features enabled locally.
- **Fixed:** the AI Effectiveness view could return a server error instead of loading. Fixed.
- **Fixed:** email sending via Gmail could fail in a couple of code paths. Fixed.

### New -- AI FinOps: Departments & Chargeback

- **New:** agents can now be organized into departments with their own budget and cost-center code, and AI spend automatically rolls up per department.
- **New:** a department-level chargeback report on the Value Intelligence page shows gross cost, savings, and net cost per department, so AI spend can be allocated internally like any other cost center.
- **New:** each department shows a budget status (on track, approaching limit, over budget).

Migrations: 140-141.

---

## [v3.49.0] -- 2026-07-24

### AI FinOps: What-If Simulator & Spend Forecasting

- **New:** a What-If Simulator on the Value Intelligence page lets you compare switching your AI spend from one model to another, showing the projected monthly/annual cost change and the quality/speed tradeoff, with a recommendation.
- **New:** a spend forecast projects AI cost 30/90/365 days forward based on recent trends, broken down by model.
- **Fixed:** requesting a license used to require manually looking up your machine's identifier. It's now a one-click "Request License" email that's pre-filled automatically.

---

## [v3.48.0] -- 2026-07-24

### Value Intelligence

- **New:** a Value Intelligence page (`/value-intelligence`) shows exactly how much AI spend has been saved through caching, smart model routing, compression, and deduplication -- with an overall efficiency score, an annual savings projection, per-agent ROI ranking, per-model spend breakdown, and concrete savings opportunities.
- Savings figures are computed from real usage data already tracked on every AI call, at no added cost, and refreshed nightly.

Migrations: 139.

---

## [v3.47.0] -- 2026-07-23

### Fixed

- **Fixed:** three scheduled background jobs (token reporting, SLA monitoring, workflow triggers) were crashing on every run due to a missing dependency. Fixed.
- **Fixed:** the Windows installer could crash on launch in some environments. Fixed.
- **Fixed:** the deployment guide was rewritten with complete, accurate setup instructions (API keys, integrations, environment variables, troubleshooting) suitable for a non-technical operator.
- **Fixed:** removed unmaintained translated guides that had gone stale.
- **New:** installer binaries (Windows/macOS/Linux) are now built and published automatically on every relevant release.

---

## [v3.46.0] -- 2026-07-23

### Security

A security review found and fixed 25 issues. The most significant:

- **Fixed -- significant:** a session token issued mid-way through multi-factor authentication (before MFA was completed) could be used to access the system as if fully logged in. This is now blocked.
- **Fixed -- significant:** 14 internal API endpoints related to organizational context were missing an authentication requirement. All now require authentication, closing a potential data-isolation gap.
- **Fixed:** a development-only authentication shortcut could activate outside development environments under certain configurations. Now strictly scoped to development.
- **Fixed:** auto-approved actions were not being recorded in the audit log. They now are.
- **Fixed:** session tokens could appear in server logs via URL parameters during real-time updates. Now handled via secure cookies instead.
- **Fixed:** a routing bug meant certain auto-approval policies were not being matched correctly.

The remaining fixes were lower-severity: query timeout protection, a token-encoding edge case, a duplicate configuration value, improved error logging and audit trails around approvals and email sending, a timezone edge case in daily usage cleanup, and several error-handling and race-condition hardening fixes across approvals and authentication.

---

## [v3.45.0] -- 2026-07-23

### Fixed -- significant

- The public installer repository incorrectly included an open-source (MIT) license file alongside proprietary product files. Replaced with the correct commercial license and trademark terms.
- The public repository's example environment file was rewritten as a clean, accurate production template.
- Cleaned up stray corrupted characters in several public-facing documents.

---

## [v3.44.0] -- 2026-07-22

### Fixed

- **Fixed:** installer binaries (Windows/macOS/Linux) are now published to the public download page; previously they were only reachable internally.
- **Fixed:** a missing build file was blocking installer builds in CI. Fixed.
- **Fixed:** the README download link now points to the correct public release page.

---

## [v3.43.0] -- 2026-07-22

### Fixed -- significant

Seven deployment pipeline issues that could prevent a customer deployment from working at all were found and fixed: the production API image was accidentally being built from a test configuration; the public installer repository was being overwritten with a development-only configuration file; a missing build target and several hardcoded version numbers were corrected; and the deployment guide (previously missing entirely from the public repository) was created.

Installer scripts were also hardened: silent failures on Docker image pulls are no longer swallowed, and unnecessary authentication prompts for public images were removed.

---

## [v3.42.3] -- 2026-07-22

### Fixed

- **Fixed -- significant:** saving the Company Constitution or Mission (Company Foundation) could fail due to a database query error. Fixed.
- **Fixed:** save failures on these forms were previously silent. They now show a clear error message and keep the form open so nothing is lost.

---

## [v3.42.2] -- 2026-07-22

### Fixed

- **Fixed -- significant:** a bad internal import was causing the background worker to crash-loop on startup, and could cause errors on 3 API endpoints (attribution, contracts, objectives) when called. Fixed across all affected files.

---

## [v3.42.1] -- 2026-07-21

### New

- Expanded the available AI model list: added the latest Anthropic Fable model, the full OpenAI GPT-5 family, OpenAI's reasoning models (o3, o4-mini, o3-mini), and OpenAI's legacy long-context models. The model picker in Settings is now organized into clear groups.

### Fixed

- Fixed a startup crash in the Company Foundation router.
- Fixed two static-analysis security warnings in third-party integrations.
- Documentation (developer guide, solution guides, admin guide, installer step count, architecture, and schema docs) brought back in sync with the current build.

---

## [v3.42.0] -- 2026-07-21

### Company Foundation

- **New:** a Company Foundation page (`/company-foundation`) lets you define your company's Constitution (identity, core values, non-negotiables, market, business model, vision) and its current Active Mission (goal, target metric, deadline, key results). Both are now injected into every Executive Board decision, so recommendations stay aligned with who the company is and what it's currently trying to achieve.
- **New:** each business/tenant gets its own independent Constitution and Mission. The installer now includes a step to set this up for the first business; additional businesses can set their own from the page.

Migrations: 137-138.

---

## [v3.41.1] -- 2026-07-21

### Fixed

- **Fixed:** a release build could be tagged with the wrong version number. Fixed.
- **Fixed:** the Quick Start instructions now consistently point new users to the web installer as the recommended first step.

---

## [v3.41.0] -- 2026-07-21

### Fixed

A round of hardening on the Organizational Context Graph evaluation system found and fixed 16 issues:

- **Fixed:** a date-comparison bug that would have broken correctly in future years. Fixed permanently.
- **Fixed:** evaluation runs that failed partway through could get stuck showing as "running" forever. They now correctly report as failed.
- **Fixed:** triggering an evaluation could block the request for a long time. It now returns immediately and runs in the background.
- **Fixed -- significant:** relationship review actions (confirm/reject/supersede) were not properly authenticated, and could record an untrustworthy reviewer identity. Now require authentication with the real reviewer identity.
- **Fixed:** several tenant-isolation gaps were tightened, including missing safeguards on two evaluation tables.
- Additional smaller reliability and data-validation fixes throughout the evaluation pipeline.

Migrations: 136.

---

## [v3.40.0] -- 2026-07-21

### Organizational Context Graph, Part 2

- **New:** the Organizational Context Graph (which links related decisions, objectives, and outcomes together) is now automatically quality-scored on a weekly basis, comparing decisions made with the graph's context against decisions made without it, across 7 quality dimensions. Results are visible on the Objective Center's Board Room tab.
- **New:** graph connections can now be confirmed, rejected, or marked as superseded by a reviewer, giving a human review layer over automatically discovered relationships.
- **New:** background jobs that discover graph relationships (backfills) can now be paused, resumed, cancelled, and retried instead of only running to completion or failure.
- **New:** creating an objective, outcome, contract, or executive decision now automatically feeds the graph in the background, without slowing down the action itself.

Migrations: 134-135.

---

## [v3.39.0] -- 2026-07-20

### Organizational Context Graph

- **New:** the system now automatically builds a graph of relationships between missions, objectives, agents, contracts, outcomes, and decisions -- 15 relationship types across the whole company. When the Executive Board deliberates, it now pulls in relevant related context from this graph automatically, with confidence and freshness indicators, visible on the Objective Center's Board Room tab.
- **New:** the graph is kept current with weekly automated jobs that discover new relationships and refresh freshness status.
- **New:** an API lets you explore the graph directly -- list relationships, find neighboring entities, and ask why two things are connected.

Migrations: 131-133.

---

## [v3.38.0] -- 2026-07-20

### Demo Mode, Autonomous Rule Learning & Multi-Tenancy

- **New:** a read-only demo mode is now available for trial/sales instances -- all changes are blocked, with a clear banner explaining why.
- **New:** autonomous execution rules now self-evaluate weekly: each rule's real success rate is tracked, and rules with low confidence get an AI-generated adjustment suggestion. Confidence and success/failure counts are visible on the Autonomous Rules page.
- **New -- foundational:** the system now supports multiple isolated businesses (tenants) on one installation, with database-level data isolation enforced across 12 core tables (missions, agents, objectives, ventures, actions, approvals, contracts, and more).

Migrations: 128-130.

---

## [v3.37.0] -- 2026-07-20

### Strategic Lessons

- **New:** a Strategic Lessons page (`/strategic-lessons`) automatically extracts institutional knowledge from completed outcomes and executive decisions -- what worked, what didn't, and the value impact -- classified by domain and impact level. Lessons are extracted weekly, or on demand.

Migrations: 127.

---

## [v3.36.0] -- 2026-07-20

### Autonomous Rules, Contract Intelligence & Attribution Chains

- **New:** an Autonomous Rules page (`/autonomous-rules`) lets you define exactly when an agent may act without human approval, based on action type, trust score, and risk level. The system can also suggest new rules based on your recent approval history.
- **New:** a Contract Intelligence page (`/contracts`) uses AI to extract parties, key dates, obligations, risks, and a risk score from a contract's text.
- **New:** an Attribution page (`/attribution`) tracks the causal chain from an AI recommendation through to its real business outcome, including the dollar value attributed to each chain.
- **New:** strategic objectives can now generate a structured product specification (features, tech approach, milestones, team size, monetization, go-to-market, risks) with one click.
- **New:** the Intelligence Graph page gained a domain filter and a way to manually confirm a prediction's accuracy.

Migrations: 124-126.

---

## [v3.35.1] -- 2026-07-20

### Fixed

- **Fixed:** several backend files from the previous release had not been fully committed, including part of the Intelligence Graph's board deliberation integration. Now properly included.

---

## [v3.35.0] -- 2026-07-20

### Intelligence Graph

- **New:** an Intelligence Graph page (`/intelligence-graph`) mines your decision history for recurring causal patterns (strategic, financial, technical, market, operational), generates forward-looking predictions from those patterns, and tracks competitive intelligence on similar products in the market.
- **New:** relevant patterns and predictions are now automatically surfaced as supporting evidence during Executive Board deliberations.
- Patterns, predictions, and competitor scans refresh automatically on a daily/weekly schedule.

Migrations: 121-123.

---

## [v3.34.0] -- 2026-07-20

### Trial Licensing

- **New:** trial activations are now bound to a specific machine, preventing accidental reactivation on a different host.
- **New:** you'll now get automatic Telegram and email warnings at 7, 3, and 1 days before your trial expires.
- **New:** the installer now includes a trial-length selection step (14 or 30 days), and Settings shows your machine ID with a one-click copy for licensing support.
- **New:** installer binaries for Windows, macOS, and Linux are now built and attached automatically to each release.

Migrations: 120.

---

## [v3.33.1] -- 2026-07-20

### Fixed

- **Fixed:** scheduled backups were failing on every run due to a configuration mismatch in the background worker. Fixed, along with a missing storage mount needed to actually write backup files.

---

## [v3.33.0] -- 2026-07-20

### Web Installer Wizard

- **New:** a graphical, cross-platform installer wizard now walks you through the entire setup: checking Docker is installed, connecting Obsidian, entering API keys, generating secrets automatically, previewing the configuration, launching the app, and confirming everything is healthy.
- **Fixed:** the Platform Management tab bar could wrap awkwardly with many tabs. It now scrolls horizontally instead.

---

## [v3.32.0] -- 2026-07-20

### Trial Licensing

- **New:** a free trial system is now built in. On first login you choose a 14- or 30-day trial; the system enforces the expiry automatically and prompts you to enter a license key once the trial ends, with a warning banner shown as expiry approaches. Upgrading to a full license unlocks the system immediately, no restart required.

Migrations: 119.

---

## [v3.31.0] -- 2026-07-19

### Fixed

- **Fixed:** the API container was running with unnecessary elevated privileges. Now runs as a restricted, non-root user, consistent with the rest of the deployment.
- **Fixed:** installer version numbers had drifted out of sync across different install methods. All now report the same, correct version.
- **Fixed:** the Connector and Security services were missing from the Kubernetes (Helm) deployment option. Both are now included.
- Removed leftover unused starter-template files from the frontend codebase.

---

## [v3.30.1] -- 2026-07-12

### Fixed

- The deployment guide was restructured with a clear "Before You Start" checklist (deployment type, API keys, Obsidian setup, server provisioning, domain setup), and several stale references (ports, outdated install instructions, version numbers) were corrected across all setup guides.

---

## [v3.30.0] -- 2026-07-12

### Command Center

- **New:** describing a goal in plain language in the Command Center (e.g. "I want to grow revenue" or "find the fastest path to $60K") now triggers a single guided flow: the system captures the outcome you want, runs it through a full Executive Board deliberation, and creates a tracked objective and mission from the board's decision -- shown as a card right in the chat.
- **New:** the empty-state quick-action prompts were rewritten to be goal-oriented ("I want to grow revenue", "We need our first customer", "What's blocking us?") instead of naming internal system concepts.

---

## [v3.29.0] -- 2026-07-12

### Command Center

- **New:** the Executive Office AI Chat is now a full command interface -- describe what you want in plain language (or by voice, in supported browsers), and the system creates the corresponding mission, outcome, or objective directly, showing a card in the chat with a link to open the new record.

---

## [v3.28.0] -- 2026-07-12

### New

- System emails can now be sent through your already-connected Gmail account, with no separate email provider needed.
- The mobile app's server URL is now editable directly in Settings, and the QR code and copy button use that saved URL.

---

## [v3.27.0] -- 2026-07-12

### Fixed

- **Fixed:** the mobile app's Server URL setting was saved but not used -- the app kept using its original build-time URL. It now takes effect immediately, no rebuild or restart needed.
- **Fixed:** the API URL shown to mobile users in web Settings could display the wrong address when accessed through a public HTTPS domain. It now shows the correct address and connectivity notes for both local and public access.
- **Fixed:** a couple of internal security-scanner false positives were resolved.

---

## [v3.26.1] -- 2026-07-11

### Fixed

- **Fixed:** the System Updates section in Settings could display an outdated installed version and incorrectly claim the system was up to date. The version number is now tracked from a single accurate source, and a working "check now" refresh button was added.

---

## [v3.26.0] -- 2026-07-11

### Two-Factor Authentication & HTTPS

- **New:** optional two-factor authentication (TOTP) can now be enabled in Settings, compatible with Google Authenticator, Authy, 1Password, Bitwarden, and any standard authenticator app. Disabling it requires both a current code and your password for safety.
- **New:** automatic HTTPS is now supported out of the box via a built-in reverse proxy. Set your domain and contact email during installation (or in `.env`) to get a free, auto-renewing SSL certificate with no manual setup.

Migrations: 118.

---

## [v3.25.0] -- 2026-07-11

### Licensing Model Redesign

- **New:** all license editions (Personal, Professional, Enterprise) now include the same full feature set -- all agents, the full executive board, all backup destinations, mobile app, voice, connectors, and security scanning. Editions now differ only in scope: number of users, number of isolated client instances, resale/white-label rights, API access level, and support tier.
- **New:** the license issuance screen now shows a clear side-by-side comparison of what each edition includes and what upgrading unlocks.
- **New:** full Hebrew-language admin and user guides were added.

Migrations: 117.

---

## [v3.24.0] -- 2026-07-11

### New

- **New:** the Licensing Department now has working forms to add products, pricing editions, customers, issue licenses, and create API keys, instead of read-only views.
- **New:** a Backup & Restore section in Settings lists available backups with size and timestamp, with a download button and a step-by-step restore guide.
- **New:** the mobile app gained a Missions tab, showing status, priority, progress, cost, and due date for every mission, with filtering and pull-to-refresh.

Migrations: 116.

---

## [v3.23.0] -- 2026-07-11

### Mobile App

- **New:** a native mobile app for Android and iOS. You can approve or reject pending actions with one tap, get push notifications for new approvals, view a live executive briefing (pending approvals, active missions, agent status, critical alerts), and see the status of every agent at a glance -- all with secure sign-in.

Migrations: 115.

---

## [v3.22.0] -- 2026-07-10

### Licensing Department

- **New:** a Licensing Department page (`/licensing-dept`) provides a complete system for licensing your own software products to customers, separate from ErezAgent's own platform license: manage products and pricing editions, issue and revoke license keys, track customers and per-device activations, generate SDK API keys, and a full audit log of licensing activity.

Migrations: 112-114.

---

## [v3.21.2] -- 2026-07-10

### Fixed

- **Fixed:** local backups could fail to write on Windows/Docker Desktop setups. Fixed, with clearer configuration guidance for choosing a backup location.

---

## [v3.21.1] -- 2026-07-10

### Fixed

- **Fixed -- significant:** the license key could fail to load in certain configurations, blocking Backup Center and other licensed features from working at all. Fixed.
- **Fixed:** the web interface could show a stale, previous-version UI after an update due to a missed rebuild step. The release process now always rebuilds the frontend.

---

## [v3.21.0] -- 2026-07-10

### Production Adoption Layer

- **New:** platform licensing is now cryptographically verified, with an edition badge, feature list, and days-remaining shown in Settings.
- **New:** an interactive command-line installer performs pre-flight checks, walks you through configuration, and verifies the deployment is healthy after launch.
- **New:** a full deployment guide covers system requirements, cloud VM sizing, install procedures, and troubleshooting.
- **New:** usage metering tracks API requests, AI token usage, cost, and active agents per customer, exportable as CSV/JSON, with optional webhook delivery to external billing systems.
- **New:** the system now checks for available updates automatically and shows an update indicator in the header and Settings.
- **New:** database performance improvements for cost/token reporting queries at scale.
- **New:** added PayPal as a payment connector, and a Pelecard connector (activates automatically once credentials are provided).

Migrations: 107-111.

---

## [v3.20.0] -- 2026-07-10

### Intelligence Economy

- **New:** before making an AI model call, the system now first checks whether the answer already exists in memory, recent activity, or a proven playbook -- avoiding the cost of a fresh AI call whenever a reliable answer is already known.
- **New:** each strategic objective can now be given an AI spend budget, with an alert raised to the Executive Governance page if actual spend exceeds it.
- **New:** executives are now also rated on cost efficiency (return on AI spend), from "elite" to "wasteful," alongside their existing decision-quality ratings.
- **New:** the Cost Intelligence page was renamed to Intelligence Economy and gained an "Intelligence Market" view showing total savings versus what spend would have been without these optimizations, plus a Budgets tab for managing per-objective spend limits.

Migrations: 104-106.

---

## [v3.19.1] -- 2026-07-10

### Fixed

- **Fixed:** the Cost Intelligence page could crash with a generic error instead of displaying data, due to a number-formatting bug affecting spend, savings, and ROI figures throughout the page. Fixed.

---

## [v3.19.0] -- 2026-07-10

### AI Cost Intelligence & Token Optimization

- **New:** a Cost Intelligence page (`/cost-intelligence`) gives full visibility into AI spend: portfolio-wide cost trends, per-agent cost and ROI ranking (with a way to flag agents whose output goes unused), routing decisions, and cache performance.
- **New:** the system now automatically tracks and reports savings from Anthropic's prompt caching.
- **New:** routine tasks (classification, summarization, scanning) are now automatically routed to smaller, cheaper models, while high-value decisions and legal/security matters are routed to the most capable models -- with an option for board-level override.
- **New:** when a conversation grows too large for a task's budget, older context is now automatically and safely compressed instead of the call failing or costing more than necessary.
- **New:** a semantic cache now recognizes when a new AI request is materially the same as a recent one and reuses the cached answer instead of paying for a new call, for eligible task types.

Migrations: 101-103.

---

## [v3.18.0] -- 2026-07-10

### Company Timeline

- **New:** a Company Timeline page (`/timeline`) shows your organization's history as a vertical timeline, grouped by month -- venture launches, first customers, revenue milestones, strategy pivots, board decisions, product launches, and more.
- **New:** a Company Identity view uses AI to synthesize a narrative of what kind of company you're becoming, based on your accumulated milestones.
- **New:** milestones are automatically extracted from Chronicle events, or can be added manually.

Migrations: 100.

---

## [v3.17.0] -- 2026-07-10

### Fixed / New

- **New:** every venture launch now automatically generates a Chronicle record on completion or failure -- no manual step required.
- **New:** venture cards now show a Chronicle badge linking directly to that venture's most recent chronicle, and the Launch Center shows a "View Chronicle" link for any completed or failed run.

---

## [v3.16.0] -- 2026-07-10

### Executive Chronicle & Telegram Commands

- **New:** an Executive Chronicle page (`/chronicle`) preserves a permanent record of every venture launch and mission -- a timeline of what happened, with an AI-written executive summary and an export option for audits or demos.
- **Fixed:** the Telegram bot could previously only handle approve/reject button presses. It can now understand and act on plain-language text commands as well.

Migrations: 98-99.

---

## [v3.15.0] -- 2026-07-10

### Venture Launch Engine Completion

- **New:** Vercel is now supported as a deployment target for launched ventures, alongside the existing options.
- **New:** ventures can now also be deployed directly to your own local machine.
- **Fixed -- significant:** several steps of the automated venture launch pipeline (code scaffolding, DNS setup, payment webhook registration, deployment) were previously stubs that didn't do real work in some paths. All now perform the real action against the configured provider, falling back to a manual step only when no provider is configured.
- **Fixed:** a misconfigured environment variable for speech-to-text was corrected.

---

## [v3.14.0] -- 2026-07-09

### Security

A round of security and reliability review fixed 22 issues, including:

- **Fixed -- significant:** a development-mode authentication shortcut could be enabled unintentionally by an environment setting. It now requires an explicit, deliberate opt-in and is restricted to local access only.
- **Fixed -- significant:** the system could start up with a missing signing secret and fall back to a less secure default. It now refuses to start without one.
- **Fixed:** the Value Hunter opportunity scanner could crash on certain database conflicts instead of handling them gracefully.
- **Fixed:** per-user rate limiting was not actually distinguishing between different users in some cases. Fixed.
- **Fixed:** the login endpoint now has brute-force protection (rate limiting).
- **Fixed:** all backend services now run as a non-root user in their containers, and health checks were added to 3 services that lacked them.
- **Fixed:** a login-page redirect loop that could occur under certain conditions.

The remaining fixes were smaller reliability and data-validation improvements across the Value Hunter, Governance, and Digital Experience pages.

---

## [v3.13.0] -- 2026-07-09

### Growth Intelligence

- **New:** Digital Experience assets (website, landing pages, apps, docs) now track real business-impact metrics -- revenue influenced, SEO score, conversion rate, bounce rate, visitors, page speed -- shown on each asset's card.
- **New:** the Executive Board now receives a live summary of digital portfolio health and revenue impact before it deliberates.
- **New:** 3 new Value Hunter scanners identify growth opportunities: SEO gaps, pricing/conversion signals on underperforming landing pages, and content gaps in documentation.
- **Fixed:** a scanner failure could previously cascade and zero out results from other scanners in the same run. Each scanner's failures are now isolated.
- **Fixed:** several opportunity scanners had incorrect data queries that could return wrong results. Corrected.

Migrations: 96-97.

---

## [v3.12.0] -- 2026-07-09

### Digital Experience Division

- **New:** a Digital Experience page (`/digital-experience`) tracks the health of your digital properties -- website, landing pages, mobile app, docs, social profiles -- and uses AI to generate specific UX and conversion improvement recommendations for each, with priority and estimated impact.
- **New:** if any digital asset's health score drops critically low, the Executive Board is automatically convened to review it.

Migrations: 94-95.

---

## [v3.11.0] -- 2026-07-09

### Value Hunter

- **New:** a Value Hunter page (`/value-hunter`) proactively scans your existing business data every day and surfaces opportunities you didn't ask for -- stale deals worth reviving, customers ready for expansion, cost overruns, unhealthy objectives, underused budget, and recoverable failed missions -- each scored by expected value, confidence, cost, and time to realize.
- **New:** approving an opportunity automatically convenes the Executive Board to deliberate on it, and approved opportunities can be promoted directly into a strategic objective with one click.

Migrations: 92-93.

---

## [3.10.0] -- 2026-07-09

### Executive Calibration & Capital Allocation

- **New:** each executive's track record is now scored for how well their confidence matches their actual accuracy over time (calibration), and the Executive Board's deliberations now weight each executive's input according to that demonstrated track record rather than title alone.
- **New:** recommendations are now also weighted by how well they align with your active organizational strategy.
- **New:** a Capital Allocation Plans feature lets you set up quarterly budget pools split across departments, with usage tracked against each pool and low-budget warnings.
- **New:** a Governance page Budget tab and Calibration tab show these in the UI.

Migrations: 90-91.

---

## [3.09.0] -- 2026-07-08

### Governance Recommendation Tracking

- **New:** every governance board recommendation now includes a confidence level, expected time to value, cost estimate, and a defined way to measure success.
- **New:** a Portfolio tab on the Governance page tracks every accepted recommendation through to delivery or abandonment, ranked by return on investment, with a way to mark outcomes.
- **New:** the system now automatically flags recommendations that are overdue relative to their expected timeline, and flags when two accepted recommendations conflict with each other.
- **New:** backups can now also be sent to an NFS network share, in addition to local and S3 storage.
- **Fixed:** Settings page changes are now saved automatically and survive a page refresh without needing to click Save.

Migrations: 89.

---

## [3.08.0] -- 2026-07-08

### Continuous Executive Governance

- **New:** the Executive Board now convenes automatically whenever business value is threatened -- a revenue drop, a churn spike, a security incident, a rise in mission failures, or a negative-value objective -- rather than only on a fixed schedule. A manual convene option is also available.
- **New:** a Governance page (`/governance`) shows pending board convening events with recommendations you can accept, defer, or dismiss, plus a history and trigger configuration.
- Every board recommendation is now required to state its expected measurable value -- recommendations without this are rejected.

Migrations: 88.

---

## [3.07.0] -- 2026-07-08

### Executive Board Intelligence

- **New:** each executive now deliberates with real, live company data relevant to their role -- the CFO sees actual cash position and budgets, the CTO sees open security findings, the CMO sees pipeline and customer counts, and the COO sees mission load and pending approvals.
- **New:** the board now learns from its own history -- patterns from past deliberations (common risks, success patterns, failure modes) are extracted per objective type and used to inform future board framing. A Playbooks tab on the Objective Center shows these patterns.
- **New:** objectives now capture not just the goal but the strategic approach to achieve it (e.g. product-led growth, geographic expansion, cost optimization), with the board recommending an approach as part of its deliberation. A new Strategy step was added to the objective creation wizard.

Migrations: 86-87.

---

## [3.06.0] -- 2026-07-07

### Executive Board Deliberation

- **New:** every desired outcome now goes through a structured, 3-round Executive Board deliberation before becoming a committed objective: the CEO frames the question, the CMO/CFO/COO/CTO each reason independently, then challenge and respond to each other's positions, and finally the CEO synthesizes a decision -- with explicit override authority over the group.
- **New:** every executive position now records specific, checkable predictions (a metric, a target, and a date to check it), not just general opinions.
- **New:** a Board Room tab in the Objective Center shows the full deliberation history for any objective, with a re-deliberate option.

Migrations: 85.

---

## [3.05.0] -- 2026-07-07

### Objective Center

- **New:** an Objective Center page (`/objectives`) extends the platform beyond commercial ventures to support any kind of goal -- internal tools, personal goals, research, automation, knowledge management, investments -- each classified by objective type and value strategy, tracked through 7 evolution stages from idea to retirement.
- **New:** a guided wizard walks you from a raw desired outcome through board assessment, classification, confirmation, success metrics, and timeline.
- **New:** a Value Intelligence tab gives a portfolio-wide AI health report across all objectives, and a Metric History tab tracks decision confidence and outcomes over time.
- **New:** commercial ventures can now be linked to a parent strategic objective.

Migrations: 80-84.

---

## [3.04.0] -- 2026-07-07

### Financial Department & Voice Interface

- **New:** a Financial Department page (`/finance`) provides CFO-grade profit & loss, cash flow, chart of accounts, department budgets, and client invoicing (with Stripe integration), including AI-powered transaction categorization.
- **New:** a full voice interface -- speak to the system via push-to-talk or a wake word ("hey Erez"), with live transcription and spoken responses. Accessible from the microphone button in the header.

Migrations: 76-79.

---

## [3.03.0] -- 2026-07-07

### Strategic Planning & Autonomous Rules

- **New:** a Strategic Plans page (`/strategy`) lets you build a plan hierarchy from quarterly down to daily, with AI able to auto-generate the next level of detail from any plan.
- **New:** you can now pre-authorize specific agent-and-action combinations to run autonomously within daily limits and cost caps, without requiring approval each time, managed from the Autonomy page.
- **New:** every agent now receives a live, company-wide snapshot (missions, revenue, customers, security, AI spend, blockers) as part of its working context, so its decisions reflect current reality across departments.
- **New:** an AI Effectiveness tab on the Company Health page shows real evidence of AI impact -- execution success rates, token ROI, trust scores, and approval-queue health.

Migrations: 74-75.

---

## [3.02.0] -- 2026-07-06

### Fixed

- **Fixed:** the Windows installer now has full feature parity with the Linux/Mac installer (interactive setup, secure secret generation, health checks).
- **Fixed:** the Linux installer now also supports macOS.
- **Fixed:** cleaned up stray corrupted characters introduced by a Windows text-encoding issue.
- The public installer repository's README was rewritten into a complete operator guide.

---

## [3.01.0] -- 2026-07-06

### New

- **New:** you can now choose your payment provider (Rapyd or Stripe) via configuration; the system falls back to safe mock behavior if no keys are configured.
- **New:** a Billing Setup tab in Platform Management shows which payment provider is active, its configuration status, and fee rates, with step-by-step setup instructions.
- **New:** deployment files (Docker Compose, Helm charts, installer, environment template) now live in a separate, source-free repository for operators.

---

## [3.00.0] -- 2026-07-06

### Platform Intelligence Suite

- **New:** an Update Planner shows what an upgrade will involve before you run it -- estimated downtime, backup readiness, rollback availability, whether a database migration is required, and a risk rating.
- **New:** a one-click Support Bundle download packages diagnostics, configuration (with all secrets redacted), and recommendations into a ZIP for troubleshooting with support.
- **New:** a live Benchmark tab measures CPU, memory, database latency, cache latency, disk speed, and external API latency, each with a clear status.
- **New:** a Recommendations tab proactively surfaces issues worth attention -- stale backups, missing security keys, unreachable services, low disk space, pending migrations, and more -- ranked by priority.
- **New:** an Installer Report summarizes the post-installation state: version, license, service health, configured credentials, and container images.

---

## [2.99.0] -- 2026-07-06

### New

- **New:** dates, times, numbers, and percentages throughout the app now format according to your configured locale instead of a fixed format.
- **New:** a What's New tab in Platform Management shows structured release notes right in the app.
- **New:** a Migrations tab shows database migration history with applied/pending status.
- **New:** an 8-dimension platform self-score (deployment, security, backup, monitoring, updates, license, database, storage) is now shown on the Platform Management overview.
- **New:** a pre-flight check validates database, cache, disk space, required configuration, and network reachability before a deployment.

### Fixed

- Cleaned up widespread stray corrupted characters in internal documentation.

---

## [2.98.0] -- 2026-07-06

### Fixed

- **Fixed:** Kubernetes deployments now have proper network isolation between components, startup/health probes tuned to avoid premature restarts during slow startups, and GitOps deployment configuration for automated, self-healing production and staging environments.
- **Fixed:** upgrades are now validated for compatibility before they run, and blocked with a clear message if the upgrade path isn't supported.
- **Fixed:** the health check endpoint was reporting a stale, incorrect version number. Fixed.

---

## [2.97.0] -- 2026-07-05

### New

- **New:** currency amounts across Finance, Ventures, Revenue Center, and the Dashboard now display in your configured base currency and locale format, instead of always showing US dollars.
- **New:** AI agents now receive your company's locale context (currency, timezone, market, language) so their output uses the correct formatting.
- **New:** generated content now displays correctly right-to-left for right-to-left languages (Hebrew, Arabic).

---

## [2.96.0] -- 2026-07-05

### New

- **New:** company-wide locale settings (base currency, language, timezone, date/number format, primary market) can now be configured, along with 5 built-in market profiles (global, US, Israel, EU, UK) covering currency, tax rate, and formatting conventions. Individual ventures can override these defaults.
- **New:** a Deployment tab in Platform Management shows deployment model information and a release channel selector.
- Laid the groundwork for a production installer package and automated release pipeline (used internally to build and publish releases).

Migrations: 73.

---

## [2.95.0] -- 2026-07-05

### New

- **New:** a Diagnostics tab in Platform Management shows live platform health -- database latency, cache connectivity, license validity, and required configuration -- with an overall status indicator.
- **New:** completed backups can now be restored, with a checksum verification step and a dry-run option to validate without writing changes.
- **New:** MSP Operations and FinOps pages now show a clear, locked placeholder with an upgrade link when your license doesn't include those features, instead of just being inaccessible.

### Fixed

- **Fixed:** a database write error affecting license state persistence. Fixed.

---

## [2.94.0] -- 2026-07-04

### New

- **New:** license enforcement is now active -- 9 feature areas (Knowledge Intelligence, Backup Center, Engineering, Customer Success, Revenue Pipeline, AI Resource Manager, MSP Operations, FinOps, Growth Intelligence) and 2 creation limits (ventures, missions) are now gated by your license, with a clear locked message and upgrade link when a limit is reached.

---

## [2.93.0] -- 2026-07-04

### Commercial Licensing Foundation

- **New:** a Platform Management page (`/platform`) is the new home for license status, feature availability, usage against limits, and a license audit trail.
- **New:** licenses are cryptographically signed and verified, with a clear active/warning/grace/expired status based on expiry and an offline grace period.

Migrations: 72.

---

## [2.92.0] -- 2026-07-04

### Backup Center

- **New:** a Backup Center page (`/backups`) provides full company backup and disaster recovery: full, database-only, vault-only, or config-only backups, stored locally or on S3, each checksum-verified, with configurable retention and a daily automated schedule.

Migrations: 71.

---

## [2.91.0] -- 2026-07-04

### Knowledge Intelligence

- **New:** a Knowledge Intelligence page (`/knowledge`) analyzes your entire knowledge base for gaps (agents with no recorded memory, missions with no recorded outcome, stale company knowledge), near-duplicate records, and contradictions -- with a weekly automated scan.
- **New:** AI can now generate a runbook for any topic, or an onboarding guide based on your active missions, agents, and key processes.

Migrations: 70.

---

## [2.90.0] -- 2026-07-04

### Fixed

A code review found and fixed 30 issues. The most significant:

- **Fixed -- significant:** the Company Health narrative generator was broken and would fail on every call.
- **Fixed -- significant:** a background job referenced the wrong database table for connector credentials, causing it to fail.
- **Fixed -- significant:** high-risk agent actions could execute without confirming they were actually approved first. Fixed.
- **Fixed:** two API endpoints (voice, company health) were missing required authentication checks.
- **Fixed:** strategic plan generation now uses a real AI call instead of a keyword-matching stub, with a safe fallback if the call fails.
- **Fixed:** a performance benchmarking feature was returning fake-looking placeholder data instead of clearly indicating it wasn't implemented.
- **Fixed:** venture launch steps that require manual follow-up (DNS, payment setup, email, analytics) now clearly report that instead of appearing complete.
- **Fixed:** frontend dependency vulnerability scanning was added to the security service.
- **Fixed:** a background job could drop events during gaps in its polling window; it now tracks its position reliably.

Several additional smaller reliability and consistency fixes were also made across background jobs and API endpoints.

---

## [2.89.0] -- 2026-07-04

### New

- **New:** a Vault Browser tab in the Memory Center lets you browse, preview, and delete notes directly from your connected Obsidian vault.
- **New:** the in-app Docs page now includes 6 guides: User, Admin, Founder, Developer, MSP, and Solution Guides.
- **New:** "Getting Started" now has its own dedicated sidebar section instead of being buried in Platform settings.
- **Fixed:** personal vault notes could trigger false-positive secret-leak security alerts. Excluded from scanning.

---

## [2.88.0] -- 2026-07-04

### New

- **New:** a Company Health page (`/company-health`) shows an overall 0-100 health score with per-domain breakdown (Revenue, Operations, AI Workforce, Security, Customers, Knowledge, Integrations) and an AI-written executive narrative with prioritized recommendations, refreshed daily.
- **New:** an interactive command-line installer with 4 deployment profiles (Personal, Business, MSP, Enterprise) and secure auto-generated secrets.
- **New:** generated venture landing pages got a visual refresh with a more polished, modern design.
- **New:** dedicated documentation was added for founders, developers, MSPs, and industry-specific solution playbooks.
- **Fixed:** the onboarding checklist was blocking the main dashboard view for existing users. Setup is now a dedicated page instead.

Migrations: 69.

---

## [2.87.0] -- 2026-07-04

### New

- **New:** a guided onboarding wizard now walks first-time users through choosing a goal type, naming their goal, and connecting tools, replacing a confusing multi-screen first-run experience.
- **New:** a weekly health advisor computes a platform health score based on connected tools, active goals, mission activity, and agent activity, and surfaces the top 3 recommended next actions right on the dashboard.
- **New:** 3 more business goal templates were added (e-commerce, agency, social/content), bringing the total to 10.

Migrations: 68.

---

## [2.86.0] -- 2026-07-04

### Fixed

- **Fixed -- significant:** delete, execute, approve, and reject actions were not properly restricted to owner-level accounts. Now enforced.
- **Fixed -- significant:** the approval requirement for cloud actions was not applied in certain worker code paths. It is now enforced everywhere.
- **Fixed:** concurrent duplicate agent executions could run at the same time. Now prevented with a lock.
- **Fixed:** revenue tracking for individual goals could be overwritten by a background job. That job no longer interferes with per-goal tracking.
- **Fixed:** missions, actions, and approvals are now soft-deleted (recoverable) instead of permanently removed.
- **Fixed:** startup could fail if the database wasn't ready yet. The system now waits for the database before proceeding.

Migrations: 67.

---

## [2.85.0] -- 2026-07-04

### Fixed -- significant

- Concurrent workers could send the same outreach email twice under load. Sending is now atomic and safe under concurrency.
- The Telegram integration's incoming webhook was not verifying its signature, allowing spoofed requests. Signature verification is now enforced.
- Several API areas (FinOps, MSP Operations, Growth and others) were missing authentication entirely. All now require it.
- Several scheduled background jobs could double-run under certain timing conditions. All now use a locking mechanism to guarantee a single run.
- The internal monitoring dashboard no longer allows anonymous access.
- AI usage cost was being recorded as zero in one code path instead of the real cost. Fixed.
- The Settings page's system status check was reporting cache connectivity as always healthy regardless of actual state. It now performs a real check.

---

## [2.84.0] -- 2026-07-03

### New

- **New:** the Memory Graph now merges in relationships from decisions, goals, and business patterns -- not just raw memory records -- into one unified, explorable graph, with an initial pass that automatically infers likely connections from existing data.
- **New:** Slack can now be connected via a proper one-click OAuth flow instead of manual token entry, matching Gmail, Google Calendar, and Google Drive. Connector cards now clearly indicate their connection method (OAuth, setup required, API key, etc).
- **Fixed:** a database error in the memory graph could cascade and break subsequent queries in the same request. Fixed.

Migrations: 66.

---

## [2.83.0] -- 2026-07-03

### Fixed

- **Fixed:** the Knowledge Graph view could not be panned/dragged to explore. Fixed.
- **Fixed:** token usage and cost for the current month could display as zero on the system status view. Fixed.
- **Fixed:** the autonomy score showed a misleading 50% when no actions had actually been taken, instead of 0%. Fixed.

### New -- Business DNA

- **New:** a Business DNA tab in the Memory Center surfaces AI-synthesized patterns about how your company actually operates -- revenue, operations, marketing, technical, and leadership patterns -- each with a confidence score that grows as the pattern is validated over time. Patterns can also be added manually.

Migrations: 65.

---

## [2.82.0] -- 2026-07-03

### Finance & Mobile

- **New:** a Finance page (`/finance`) tracks subscriptions and vendor costs, general transactions, and monthly reconciliation comparing expected versus actual spend, with alerts for subscriptions renewing within 7 days.
- **New:** the Approval Center is now confirmed fully usable as an installable mobile app (PWA), with push notifications and touch-friendly controls.

Migrations: 64.

---

## [2.81.0] -- 2026-07-03

### Fixed

- **Fixed -- significant:** importing notes from Evernote was completely broken due to a database type mismatch -- every note failed to import, and one failure could cascade and break the rest of the batch. Fixed; imports are now isolated so one bad note doesn't block the others.
- **Fixed:** importing many notes in quick succession could cause filename collisions and overwrite earlier notes. Fixed.
- **Fixed:** saving a memory could fail due to a data-format mismatch. Fixed -- this also resolved related chat and voice errors that depended on memory saving.
- **Fixed:** the Memory Center page was not actually loading real memory data. Fixed.
- **Fixed:** dismissing an item in the Attention Feed could return an error. Fixed.
- **Fixed:** the version number shown in the app had gotten stuck on an old release. Fixed.
- Removed leftover test data from the production database.
- Added support for Claude Sonnet 5.

---

## [2.80.0] -- 2026-07-03

### New

- **New:** connector actions that write data (send Stripe invoices/payment links/charges, post to LinkedIn) can now be queued, routed through approval, and executed automatically once approved -- all from a single panel.
- **New:** a CEO Dashboard view (toggle in the header) shows 6 key business domains at a glance -- revenue, customers, pipeline, security, team, and operations -- alongside the existing operations view.

Migrations: 63.

---

## [2.79.0] -- 2026-07-03

### New

- **New:** the neural network visualization on the dashboard was rebuilt as a richer, more detailed animated "digital brain" with distinct cognitive regions and flowing activity.

### Fixed

- **Fixed:** importing large Evernote export files could fail with a size-limit error. Removed the limit.
- **Fixed:** Evernote exports from Mac (`.emex` files) were not accepted for import. Now supported alongside `.enex`.
- **Fixed:** a minor rendering glitch in the background animation.

---

## [2.78.1] -- 2026-07-02

### Fixed

- **Fixed:** the Approvals page could crash when an approval's linked action data was incomplete. Fixed.
- **Fixed:** the logo could disappear if one image format was unavailable. Now falls back gracefully.
- **Fixed:** footer copyright text was too faint to read against the dark background. Fixed.

---

## [2.78.0] -- 2026-07-02

### Fixed

- **Fixed:** the Approvals history list could crash when an approval's action data was missing. Fixed.
- **Fixed:** some Evernote export files failed to import due to a stricter-than-necessary file-format check. Fixed.

### New

- **New:** the Command Center dashboard was redesigned with the AI Core view as the primary hero element, and onboarding/setup content moved below it and collapsed by default so it doesn't get in the way of daily use.
- **New:** custom logo support, with a graceful fallback if none is set, and a footer added to every page.
- Updated legal and licensing documentation (proprietary license, license tiers, third-party notices, trademark notice).

---

## [2.77.0] -- 2026-07-02

### Company DNA & Customer Success

- **New:** a Company DNA panel on each company in the Sales pipeline shows lead pipeline breakdown, qualification score, interaction history, and an AI-generated strategic summary, refreshable on demand.
- **New:** a Customer Success page (`/customer-success`) tracks accounts by ARR, health score, churn risk, and NPS, with onboarding status and a task list per customer, filterable by risk level.

Migrations: 61-62.

---

## [2.76.0] -- 2026-07-02

### New

- **New:** lead qualification scores now come with an AI-written explanation for each dimension, visible on hover.
- **New:** leads are now grouped under company records (auto-created or matched from the company name), with a filter to view all of one company's leads at once.
- **New:** every interaction with a lead (calls, meetings, emails, proposals, objections) can now be logged and is shown as a timeline on the lead's card.

Migrations: 60.

---

## [2.75.0] -- 2026-07-02

### Revenue Intelligence

- **New:** leads can now be scored by AI across Fit, Urgency, Budget, and Authority, producing an overall weighted qualification score.
- **New:** a personalized first-touch outreach email can be AI-drafted for any lead and sent for your approval before going out.
- The Sales Department was renamed to Revenue Dept.

Migrations: 59.

---

## [2.74.0] -- 2026-07-02

### New

- **New:** an Autonomy Score page (`/autonomy`) shows what percentage of AI actions are running without manual approval, broken down by department (Engineering, Marketing, Finance, Sales, Operations), with guidance on how to increase it.
- **New:** a getting-started checklist on the dashboard walks new users through the first 6 setup steps, with direct links and progress tracking.
- **New:** a Sales Department page (`/sales`) provides a 5-stage lead pipeline (prospect, contacted, qualified, proposal, won) with AI-assisted prospecting.

Migrations: 58.

---

## [2.73.0] -- 2026-07-02

### New

- **New:** the dashboard's agent ring and header agent count now reflect real, live agent data instead of placeholder values.
- **New:** the notification bell now opens a live flyout panel showing your most recent attention items, with per-item dismiss, instead of just linking to Approvals.
- **New:** a System Info card in Settings shows your version, owner name, environment, and live API connectivity status.

---

## [2.72.0] -- 2026-07-01

### Executive Office Reliability

- **New:** the Executive Office's Focus and Decision Queue sections, personal task list, and morning briefing are now all backed by live data.
- **New:** the morning briefing is generated daily by AI, pulling in live news, weather, crypto, and trending developer activity alongside your company context, and can be manually regenerated.
- **New:** the Executive Office AI Chat can manage your personal tasks, search your notes, and check the web, weather, and other live sources -- all in one conversation.
- **Fixed:** the briefing could get stuck showing a permanent loading spinner if it failed to generate. It now shows a clear retry option instead.
- **Fixed:** the Dashboard's default revenue target could show a misleading placeholder value before real data loaded. Fixed.

---

## [2.71.0] -- 2026-07-01

### New

- **New:** agents can now be enabled/disabled and have their status changed directly from the Agent Workspace page.
- **New:** a Pipeline tab on the Revenue Center shows a Kanban view of deals moving through each stage, with totals per stage.
- **New:** rejecting an approval now lets you pick a quick reason or write your own, and approvals can be filtered by risk level.

---

## [2.70.0] -- 2026-07-01

### New

- **New:** ventures can now be created directly from the Ventures page via a guided form.
- **New:** first-time users with no ventures yet see a clear "Getting Started" panel on the dashboard with the first 3 setup steps.
- **New:** empty states were added to the Ventures and Mission Control pages, guiding new users to create their first venture or mission.

---

## [2.69.0] -- 2026-07-01

### New

- **New:** a Growth Intelligence tab shows campaign spend, revenue, ROAS, and customer acquisition cost, with a trend chart and alerts for underperforming campaigns.
- **New:** Revenue pipeline data can now be grouped by stage, and the Revenue Center shows a helpful empty state when there's nothing tracked yet.
- **New:** Workforce Analytics can now be manually refreshed on demand instead of waiting for the next scheduled update.

---

## [2.68.0] -- 2026-07-01

### Creative Pipeline & AI Generation

- **New:** AI can now generate full drafts for 7 types of creative content -- blog posts, whitepapers, PR outreach, social posts, emails, ad creative, and landing pages -- directly from a creative task, with research-backed writing where relevant.
- **New:** publishing a piece of creative content now routes through the Approval Center instead of publishing immediately.

Migrations: 57.

---

## [2.67.1] -- 2026-06-30

### Fixed

- **Fixed:** the Growth Department page could show empty or crash in production when the underlying venture data had an issue. Fixed with proper validation and a clear "No Ventures Found" state when appropriate.

---

## [2.67.0] -- 2026-06-30

### Design Studio & Brand Assets

- **New:** a Design Studio tab tracks your brand assets (logos, color palettes, typography, templates, images, icons) with version history, approval workflow, tagging, and usage tracking across campaigns and tasks.

Migrations: 56.

---

## [2.66.0] -- 2026-06-30

### SEO Intelligence & Growth Health Score

- **New:** an SEO tab automatically scans your venture's pages daily for performance and SEO issues (missing titles/meta tags, broken links, slow page speed), tracks them as a prioritized debt list, and shows a fix proposal for each.
- **New:** each venture now has a composite Growth Health Score (0-100) combining SEO, brand, traffic, content, social, ads, email, and web performance, tracked over time with a trend chart, and alerts when it drops.

Migrations: 55.

---

## [2.65.0] -- 2026-06-29

### Growth Department

- **New:** a Growth Department page (`/growth`) introduces a full marketing team of 18 AI roles per venture, with a composite health score dashboard, campaign management (budget, spend, channels, ROI metrics), and a Kanban board for creative tasks (backlog through published).

Migrations: 54.

---

## [2.64.1] -- 2026-06-29

### Fixed

- **Fixed:** the background worker was crashing on startup due to a missing dependency. Fixed.

---

## [2.64.0] -- 2026-06-29

### Manual AI Resource Handoff

- **New:** for AI subscriptions that can't be automated directly (Claude Max, ChatGPT Plus, Gemini Advanced), you can now create a handoff task -- a packaged prompt you copy into that tool, then paste the result back in to complete the task.

Migrations: 53.

---

## [2.63.0] -- 2026-06-29

### Workflow Engine Improvements

- **New:** workflows can now be triggered automatically by events (an approval being approved, a new mission, a security finding, etc.), not just run manually.
- **New:** failed workflows now retry automatically with configurable backoff, instead of staying failed. A designated rollback workflow can run after final failure.
- **New:** workflows can now be linked to the business goal (mission or venture) they serve, and workflows can enforce a time limit (SLA) with an alert when breached.

Migrations: 52.

---

## [2.62.1] -- 2026-06-29

### Fixed

- Cleared leftover seed/test data from the production database.
- **Fixed:** the dashboard's revenue gauge showed a phantom $50,000 target on fresh installs with no real target set. It now correctly shows "no target set."

---

## [2.62.0] -- 2026-06-29

### Command Center Evolution

- **New:** the Dashboard now shows an AI-generated activity digest -- a narrative summary of recent operational activity, refreshed every 6 hours or on demand -- alongside a Pending Approvals panel that supports selecting and approving multiple items at once.
- **New:** auto-approve policies can now be defined (by action type, risk ceiling, or specific agent) so routine low-risk approvals can be resolved automatically instead of always requiring a manual click.

### Fixed

- **Fixed:** Agent Network graph nodes were rendering as nearly invisible. Fixed.

Migrations: 51.

---

## [2.61.0] -- 2026-06-28

### Workflow Automation Engine

- **New:** a Workflow Center page manages automated workflows -- run them manually, view their execution history, and create new ones -- supporting both internal step-based workflows and n8n-powered automations.

Migrations: 50.

---

## [2.60.0] -- 2026-06-28

### Resource Manager Integration

- **New:** agent tasks that require a specific capability now automatically route to the best available AI resource for that capability, instead of always using the agent's default model, with a safe fallback if none is available.
- **New:** all registered AI resources are now health-checked every 5 minutes, with a live status indicator (healthy/degraded/stale) and an alert when a resource goes down or recovers.

---

## [2.59.0] -- 2026-06-27

### New

- **New:** MCP (Model Context Protocol) servers can now be registered as a connectable AI resource.
- **New:** subscription-based AI tools you already pay for (Claude Max/Pro, ChatGPT Plus, Gemini Advanced) can now be registered so the system is aware of them, even though they're used interactively rather than automated.
- **New:** a Discover button scans your environment for locally available AI tools (Claude CLI, Ollama, Node.js, Python) and reports what's installed.

Migrations: 49.

---

## [2.58.0] -- 2026-06-27

### AI Resource Manager

- **New:** an AI Resources page (`/resources`) introduces capability-based routing -- agents can request a capability (reasoning, coding, vision, research, speech, embeddings, and more) and the system automatically picks the best available resource for it, factoring in privacy requirements, cost limits, and quality. Supports 9 built-in resource types out of the box, including local execution via Ollama for privacy-sensitive work at zero cost.
- **New:** a Capability Map shows which providers cover each of the 12 supported capabilities, and a Usage & Cost view tracks 30-day spend and fallback rate per resource.

Migrations: 48.

---

## [2.57.0] -- 2026-06-27

### Executive Intelligence Engine

- **New:** the morning briefing is now generated by AI, pulling in real news, weather, crypto market movers, and trending developer activity, synthesized into a narrative with metrics and sources -- delivered daily at 8am.
- **New:** a new AI Chat tab in the Executive Office lets you converse directly with Claude, with access to web search, weather, crypto, GitHub trends, your personal tasks, today's briefing, and your notes.
- **New:** personal tasks now persist properly across sessions instead of being lost on refresh.

Migrations: 47.

---

## [2.56.0] -- 2026-06-27

### Executive Office

- **New:** an Executive Office page (`/executive`) is a personal daily operating layer with 4 views: a morning briefing (approvals, revenue, alerts, and more at a glance), a Focus Mode showing your top 5 highest-impact items for the day, a Decision Queue for pending approvals, and a personal task list with categories and priorities.

---

## [2.55.0] -- 2026-06-27

### Company DNA

- **New:** a Company DNA page (`/company-dna`) captures institutional knowledge across all your ventures -- retrospectives with financials and outcomes, atomic lessons learned by category, and cross-venture patterns with a confidence score, so past experience actively informs future decisions.
- Fixed widespread stray corrupted characters across core documentation.

Migrations: 46.

---

## [2.54.0] -- 2026-06-27

### New

- **New:** an Evolution tab in the Engineering Department analyzes work patterns, repository health, and review outcomes to generate prioritized improvement proposals, which can be approved, rejected, or scheduled into a sprint.

Migrations: 45.

---

## [2.53.0] -- 2026-06-26

### Parallel Engineering

- **New:** a large engineering task can now be automatically broken down into parallel work streams (backend, frontend, database, auth, tests, docs, monitoring, deployment), sequenced into dependency-ordered waves, with progress tracked per stream on the Engineering Department's Sprint tab.

Migrations: 44.

---

## [2.52.1] -- 2026-06-26

### Fixed

- **Fixed:** the version number displayed across the app and documentation had fallen out of sync with the actual release. Corrected everywhere.

---

## [2.52.0] -- 2026-06-26

### Engineering Review Loop

- **New:** a 5-role AI review chain (Architect, Security, QA, Performance, Release Manager) now automatically reviews engineering work before it proceeds, blocking on serious issues (low code health, vulnerable dependencies, insufficient test coverage) unless explicitly bypassed with a reason. A Reviews tab on the Engineering Department page shows the full review history with per-reviewer verdicts.

Migrations: 43.

---

## [2.51.0] -- 2026-06-26

### Repository Intelligence

- **New:** each venture's codebase is now automatically scanned every 6 hours for size, language breakdown, dependency vulnerabilities, test coverage, code complexity, and outstanding TODOs, producing a repository health score with an alert when it drops significantly. Visible on the Engineering Department page with a manual rescan option.

Migrations: 42.

---

## [2.50.0] -- 2026-06-26

### Engineering Department

- **New:** an Engineering Department page (`/engineering`) gives every venture a virtual team of 12 engineering roles (manager, architect, backend, frontend, DevOps, database, security, QA, performance, docs, release, technical writer), with sprint planning (Kanban board), a backlog, a technical debt register, and quality metrics tracked over time.

Migrations: 41.

---

## [2.49.0] -- 2026-06-26

### Fixed -- significant

Venture launches now roll back cleanly on failure. Previously, if a launch failed partway through, resources that had already been created (servers, DNS records, payment setup) could be left behind, incurring cost or requiring manual cleanup. Each launch step now automatically retries transient failures and, if the overall launch fails, undoes every completed step in reverse order. Any resource that still can't be cleaned up automatically is now flagged for manual cleanup in the Attention Feed instead of being lost.

Migrations: 40.

---

## [2.48.0] -- 2026-06-26

### Venture Lifecycle Tracking

- **New:** every venture now has a tracked lifecycle stage (idea, building, internal testing, beta, public, growing, revenue positive, scaling, maintenance, sunset), shown as a badge on the venture card, with a dropdown to advance it through valid next stages and a full history of past transitions.
- **New:** ventures automatically advance to "internal testing" once their deployment completes, and are flagged as at risk of sunset if ROI has been negative for 90+ days with little budget remaining.

Migrations: 39.

---

## [2.47.2] -- 2026-06-25

### Fixed

- **Fixed:** deleting a mission or action could fail to actually persist. Both now delete reliably; actions gained a proper delete option.
- **Fixed:** expired approvals could still show up as "pending" in counts and badges. Now correctly excluded.
- **Fixed -- significant:** the Ventures page could crash due to a number-formatting issue in financial data. Fixed.
- **Fixed:** a repeated attention signal ("pipeline below threshold") could pile up duplicates instead of being deduplicated. Fixed, and existing duplicates were cleared.
- **Fixed:** the Approvals and Audit Log pages could show empty/stale data instead of loading on open. Fixed.
- **Fixed:** the Skills Registry was missing 9 skill categories, which could cause errors on some entries. Fixed.
- **Fixed:** "Mock Mode" banners could incorrectly appear on production instances for MSP Operations pages. Fixed.
- Cleaned up leftover test data from the database.

---

## [2.47.1] -- 2026-06-25

### Fixed -- significant

A known vulnerability (CVE-2026-44405) in the SSH library used for venture deployment was fixed by replacing it with a maintained, unaffected alternative.

---

## [2.47.0] -- 2026-06-25

### New

- **New:** approved ventures can now be automatically deployed to a live server, with a real public URL and health check, instead of just a mock response.

---

## [2.46.0] -- 2026-06-25

### New

- **New:** you can now launch a venture directly through chat, just by describing it in plain language ("launch a SaaS for..."). The system extracts the details, starts the launch sequence, and gives you a button to track its progress.

---

## [2.45.0] -- 2026-06-24

### Launch Orchestrator

- **New:** an Orchestrator tab on the Launch Center automates the full venture launch sequence -- brand generation, project scaffolding, deployment, DNS, payment setup, email, analytics, and revenue tracking -- with approval gates at each risky step, and progress visible per step. Runs that are waiting on approval automatically resume once approved.

Migrations: 38.

---

## [2.44.2] -- 2026-06-24

### Fixed

- Code formatting cleanup across the backend; no behavior changes.

---

## [2.44.1] -- 2026-06-24

### Fixed

- **Fixed:** a crash on one page could sometimes persist when navigating to another page. Now resets cleanly on navigation.
- **Fixed:** several pages could crash when a numeric value was temporarily missing (Ventures, Outcome Engine, Agent Network, Attention Feed, AI Service Desk). All now handle missing values gracefully.
- **Fixed:** sessions could expire unexpectedly mid-use. Session length extended from 24 hours to 7 days.
- **Fixed:** real-time updates could occasionally fail to authenticate. Fixed.
- **Fixed:** an expired session now redirects cleanly to the login page instead of failing without notice.

---

## [2.44.0] -- 2026-06-24

### Infrastructure Providers

- **New:** a Launch Infra page (`/launch/infrastructure`) adds real infrastructure providers for venture deployment: Hetzner Cloud for hosting, Cloudflare and Namecheap for DNS, Resend for transactional email, and PostHog for analytics -- with server, deployment, DNS, and email records all tracked and visible in one place.

Migrations: 37.

---

## [2.43.0] -- 2026-06-23

### Venture Financial Governance

- **New:** a Ventures page (`/ventures`) gives each venture its own wallet with a starting budget, daily/monthly spend caps, and a spend gate that blocks or requires approval for over-budget or ad-spend actions before they happen.
- **New:** each venture tracks expenses and revenue, with a nightly profit & loss snapshot (MRR, ARR, ROI, burn rate, runway) and a portfolio-wide view across all ventures.
- **New:** the system now generates a scale/continue/pause/shutdown recommendation for each venture nightly, with confidence and rationale.
- **New:** Rapyd is now supported as a payment provider (alongside Stripe), with incoming payments automatically recorded as revenue and topping up the venture's wallet.

Migrations: 33-36.

---

## [2.42.0] -- 2026-06-23

### New

- **New:** automated nightly database backups, with old backups purged after 30 days.
- **New:** old events, audit logs, and dismissed notifications are now automatically cleaned up on a retention schedule instead of accumulating indefinitely.
- **New:** approved self-improvement proposals can now actually be applied automatically (prompt updates, budget adjustments), with automatic weekly evaluation -- if a change doesn't hold up, it's rolled back automatically.
- **New:** connector sync requests are now rate-limited to prevent abuse or accidental overuse.
- **New:** the security (CISO) agent's analysis protocol was significantly upgraded with formal severity classification and response-time targets.

---

## [2.41.1] -- 2026-06-23

### Fixed

- **Fixed:** after submitting a cloud resource deletion for approval, the Approval Center could show stale data until you navigated away and back. It now updates immediately.

---

## [2.41.0] -- 2026-06-22

### New

- **New:** the system now proactively monitors MSP customer health (renewals due, SLA breaches, critical health scores) and FinOps spend (budget overruns, month-over-month cost spikes), surfacing alerts in the Attention Feed.

---

## [2.40.0] -- 2026-06-22

### Fixed

- **Fixed:** the sidebar's flat list of 35 items was reorganized into 7 collapsible groups for easier navigation.
- **Fixed -- significant:** delete operations across FinOps and MSP pages were not completing due to a response-handling bug. Fixed.
- **Fixed:** FinOps pages were showing fabricated placeholder numbers when cloud credentials weren't configured. They now correctly show an empty, "not connected" state instead.

---

## [2.39.0] -- 2026-06-22

### New

- **New:** MSP customers and FinOps budgets can now be created, edited, and deleted directly from their respective pages, instead of being read-only.
- **New:** a PostgreSQL monitoring tab in MSP Operations shows per-instance databases, slow queries, replication, and table bloat.
- **Fixed:** links within the in-app documentation table of contents could return a 404 instead of jumping to the right section. Fixed.

---

## [2.38.0] -- 2026-06-21

### Cloud Provider Packs

- **New:** two new operational areas were added -- MSP Operations (`/msp`, customer health, renewal risk, SLA reports) and FinOps (`/finops`, cost tracking, waste detection, budget alerts, spend forecasting) -- each with a dedicated AI agent and page. All run safely in mock mode until real credentials are configured.

Migrations: 31.

---

## [2.37.0] -- 2026-06-20

### Project Builder Marketplace

- **New:** a Marketplace tab on the Launch Center offers 8 ready-made project templates (SaaS CRM, customer portal, helpdesk, agency site, course platform, newsletter, marketing site, internal tool). Picking one triggers an AI agent to generate the full file structure and scaffold the project automatically, with a live build log.
- **Fixed:** a CI code-quality check failure was resolved.

Migrations: 30.

---

## [2.36.0] -- 2026-06-20

### Trust Domains

- **New:** agents now have explicit, per-environment permission policies (local, development, staging, production, customer), controlling whether an action auto-approves, requires standard approval, requires dual approval, or is blocked outright -- configurable per agent in Settings.

Migrations: 29.

---

## [2.35.0] -- 2026-06-20

### Approval Context Enrichment

- **New:** approvals for risky actions now come with rich context automatically attached -- affected files, a code-change summary, relevant security findings, test results, a rollback plan, customer/revenue impact, and an overall risk score -- shown directly on the approval card.
- **Fixed -- significant:** a data-type mismatch was preventing some approvals from being created at all. Fixed.

Migrations: 28.

---

## [2.34.0] -- 2026-06-20

### Project Brain

- **New:** each project now keeps a running record of its own architecture, key decisions (with alternatives considered and why they were rejected), and a chronological timeline of events -- visible in 4 tabs on the project detail view, and used to give agents working on that project real context about its history.

Migrations: 27.

---

## [2.33.0] -- 2026-06-20

### Docker Build Pipeline

- **New:** projects can now be deployed, stopped, and restarted directly from the Projects page, with live build logs and automatic health monitoring that retries a failed deployment up to 3 times before alerting you.

Migrations: 26.

---

## [2.32.0] -- 2026-06-20

### Execution Substrate

- **New:** a Projects page (`/projects`) tracks code projects with status, health, git repository, stack, and a live build log. Agents can now safely run shell commands and read/write files within a sandboxed project directory, with a blocklist against destructive commands.

---

## [2.31.8] -- 2026-06-20

### Fixed

- Documentation and roadmap brought up to date with the current state of the product.

---

## [2.31.7] -- 2026-06-19

### New

- **New:** Google Calendar and Google Drive can now be connected via one-click OAuth, matching Gmail, instead of manual token entry.

---

## [2.31.6] -- 2026-06-19

### Fixed

- Personal Obsidian vault files and plugin configuration are now correctly excluded from version control.

---

## [2.31.5] -- 2026-06-19

### New

- **New:** the in-app Docs page now renders the live User Guide and Admin Guide directly from their source files, so documentation updates show up automatically instead of being hardcoded into the page.
- Both guides were substantially expanded with complete setup, connector, screen, and API coverage.
- **Fixed -- significant:** every connector's Connect button was returning a server error due to a data-formatting bug in the real-time notification system. Fixed -- this also resolved a related issue with the Obsidian connector specifically.
- Fixed a CI build configuration issue.

---

## [2.31.3] -- 2026-06-19

### Fixed

- **Fixed -- significant:** a data-formatting bug in the real-time notification system was causing errors across multiple parts of the app. Fixed.

---

## [2.31.2] -- 2026-06-19

### Fixed

- **Fixed:** the Connectors page could crash when a connector reported an unrecognized status. Fixed, along with the underlying cause of the invalid status being recorded in the first place.

---

## [2.31.1] -- 2026-06-19

### Fixed

- Minor code formatting fixes for CI compliance.

---

## [2.31.0] -- 2026-06-19

### Fixed

- **Fixed:** real-time connections could leak and accumulate over time instead of being cleaned up properly. Fixed.
- **Fixed -- significant:** if certain security-related settings were left unconfigured, the system would fall back to an insecure default instead of refusing to start. It now refuses to start until configured correctly.
- **Fixed:** a failure while saving conversation history or an audit entry could previously cause the entire action to fail. Both now fail gracefully without blocking the underlying action.
- **Fixed -- significant:** the weekly self-improvement review was previously a stub that didn't do real analysis. It now performs real data-driven analysis and generates genuine improvement proposals -- flagging agents with high AI costs for a cheaper model, agents with low decision accuracy for prompt updates, agents hitting budget ceilings, unresolved security findings, and stale connectors.
- **Fixed:** outreach emails were being sent without checking whether the sending agent was actually permitted to send email. Now checked first.
- Several internal consistency fixes to reduce duplicate code paths for authentication and system status checks.

### New

- **New:** a Tasks backend and a delegation tracking system were added, with full CRUD support.
- **New:** agents can now call tools mid-conversation and incorporate the results into their response.
- **New:** local AI models can now be used via Ollama as an alternative to Anthropic's API, at zero cost.
- Test coverage expanded significantly across both backend and frontend.

---

## [2.30.3] -- 2026-06-19

### New

- **New:** 8 more connectors added (Instagram, Facebook, TikTok, YouTube, LinkedIn, Stripe, HubSpot, WordPress, Outlook/Teams), bringing the total to 25, each with a clear field label and a link to where to find your credentials.
- **New:** a Knowledge Graph visualization in the Memory Center shows how your stored memories relate to each other, based on semantic similarity.
- **New:** documents can now also be imported from PowerPoint and CSV files, converted to notes automatically.

### Fixed

- **Fixed -- significant:** all 25 connectors can now save credentials reliably -- several were previously failing with errors.
- **Fixed:** the Telegram connector now has a field for your chat ID.
- **Fixed:** dismissing a security finding now persists correctly across page refreshes and won't be recreated by the next scan.
- **Fixed:** the Obsidian connector now works correctly in Docker environments.

---

## [2.30.2] -- 2026-06-19

### New

- **New:** the Launch Center now supports 18 business goal types (up from 7), including mobile app, e-commerce, marketplace, content creator, education, newsletter, creative agency, open source, web3, game studio, and research -- each with a tailored agent team and starter missions.

---

## [2.30.1] -- 2026-06-19

### Fixed

- **Fixed:** a database migration naming conflict that could block deployment. Fixed.
- **Fixed:** security findings can now be acknowledged with a dedicated button, moving them out of the main open-alerts list.

---

## [2.30.0] -- 2026-06-19

### Agent Governance & Coordination

- **New:** an Agent Policies page (`/policies`) lets you configure exactly what each agent is allowed to do -- 12 capability toggles (read CRM, send email, modify other agents, etc.), connector allow/deny lists, and how often approval is required.
- **New:** approvals can now be chained into multi-step sequences using reusable templates.
- **New:** an Actions Journal page (`/journal`) merges every action, audit event, and skill invocation into one unified, filterable timeline.
- **New:** a Conversations page (`/conversations`) shows structured multi-agent discussions -- statements, questions, proposals, decisions, and handoffs -- as threaded conversations.
- **New:** 10 more connectors added (WhatsApp, Google Calendar, Google Drive, Slack, Linear, Twitter/X, AWS, Perplexity, Zoom, Airtable).

Migrations: 24.

---

## [2.29.0] -- 2026-06-19

### New

- **New:** connecting a service now uses a proper token entry dialog (or OAuth redirect for Gmail), and connected services show Disconnect and Sync buttons.
- **Fixed:** local `.env` secret files were incorrectly triggering critical security alerts. Fixed.

---

## [2.28.0] -- 2026-06-19

### New

- **New:** a Cost vs Value table on Workforce Analytics shows each agent's cost, revenue generated, ROI, and a recommendation (expand authority, consider suspending, etc.), switchable between 7-day and 30-day windows.
- **New:** approved workforce actions (suspend, reinstate, change budget, change model) are now actually applied to the agent automatically.
- **New:** the Agent Network graph now overlays performance tier, ROI, and cost on each agent node.
- **Fixed:** a Windows-specific line-ending issue could prevent the API container from starting. Fixed.

---

## [2.27.0] -- 2026-06-18

### New

- **New:** Decision Intelligence and Workforce Analytics now show real agent and mission names throughout, plus a most/least accurate agents breakdown and a 30-day accuracy trend.
- **New:** the 7-day/30-day analytics window toggle now properly reloads all workforce data.

---

## [2.26.1] -- 2026-06-18

### New

- **New:** resolving a support incident now lets you add resolution notes.
- **New:** contacts can now be added directly from a customer's 360 view.

### Fixed

- **Fixed:** resolving an incident or updating a customer's health score could fail to actually save to the database. Both now persist correctly.

---

## [2.26.0] -- 2026-06-18

### New

- **New:** approving a runbook step for a support incident now creates a real, audited approval record instead of just updating the screen -- it shows up in the Audit Log and Action Center like any other approval.
- **New:** customer health scores are now automatically recalculated weekly from real incident history.

---

## [2.25.0] -- 2026-06-18

### New

- **New:** the system now proactively monitors customer health, churn risk, extended no-contact periods, and P1 incident SLA breaches, surfacing alerts in the Attention Feed as they happen.

---

## [2.24.0] -- 2026-06-18

### New

- **New:** an Analyze button on the Customer 360 view triggers AI-generated health scoring, churn risk assessment, and a briefing.
- **New:** an Analyze button on an incident triggers AI root-cause analysis and a suggested runbook with a confidence score.

Migrations: 23.

---

## [2.23.0] -- 2026-06-18

### Customer Intelligence & Service Desk

- **New:** a Customer Intelligence Center (`/customers`) shows every customer with health score, churn risk, ARR, and last contact, with a full 360-degree detail view including contacts, open incidents, and contract dates.
- **New:** an AI Service Desk (`/incidents`) tracks incidents by severity (P1-P4) with SLA countdown, AI root-cause analysis, and a suggested runbook with per-step approval.

Migrations: 22.

---

## [2.22.6] -- 2026-06-18

### Fixed

- **Fixed:** dismissing an item in the Attention Feed could do nothing in production. Fixed.
- Expanded automated test coverage across 7 more areas of the app.

---

## [2.22.5] -- 2026-06-18

### Fixed

- **Fixed:** deleting a mission or deal could fail with a server error. Fixed.
- **Fixed:** the AI budget shown on Token/ROI now reflects your real configured budget instead of a placeholder.
- **Fixed:** the Audit Log now shows real system events instead of being empty in production.
- Cleared leftover seed data so new installs start genuinely empty.
- Launch Center moved higher in the sidebar for easier access.

---

## [2.22.4] -- 2026-06-18

### Fixed

- **Fixed:** several remaining pages (Missions, Workflows, Revenue, Actions, Audit Log, Memory) could still show placeholder data in production instead of starting empty. Fixed across the board.
- **Fixed:** deleting a mission or revenue deal could fail to persist, and reappear after a page refresh. Fixed.
- **Fixed:** Revenue Center pipeline totals could be calculated incorrectly due to a number-formatting bug. Fixed.

---

## [2.22.3] -- 2026-06-17

### Fixed

- **Fixed:** several more pages (Approvals, Agents, Token/ROI, Security, Events) could show placeholder data in production instead of starting empty. Fixed.
- **Fixed:** the Revenue Center could crash on deal stages not in its expected list. Fixed with a safe fallback.

---

## [2.22.2] -- 2026-06-17

### Fixed

- **Fixed:** the header's pending-approvals and security-alert counters could show fixed placeholder numbers instead of real counts. Fixed to reflect actual live data.

---

## [2.22.1] -- 2026-06-17

### Fixed

- **Fixed:** two scheduled background jobs (Gmail sync, Telegram polling) were crashing on every run due to a missing dependency in the worker container. Fixed.

---

## [2.22.0] -- 2026-06-16

### New

- **New:** memory search now favors more recent memories over older ones of similar relevance, so agents and search results reflect what's current.
- **New:** memories can now be captured automatically from Gmail (recent inbox messages) and from Telegram (via a `/remember` command, a `#memory` hashtag, or any forwarded message).

---

## [2.21.0] -- 2026-06-16

### New

- **New:** a semantic search bar was added to the Memory Center -- search your memories by meaning, not just keywords, with a relevance score shown for each result.
- **New:** duplicate memories and duplicate document/note imports are now automatically detected and skipped instead of creating redundant records.

---

## [2.20.0] -- 2026-06-16

### Launch Center

- **New:** the Setup page was replaced with a Launch Center (`/launch`) -- a 3-step wizard that configures a working AI company in under a minute. Choose a goal blueprint (SaaS product, consulting business, AI startup, personal OS, investment office, cloud engineering, or custom), configure a name/revenue target/timeline, and the system provisions the right agents, missions, and suggested connectors automatically.

---

## [2.19.0] -- 2026-06-16

### Document Ingestion

- **New:** you can now upload PDFs, Word documents, Excel files, or Markdown directly into the Memory Center -- they're automatically converted to clean notes, saved to your knowledge vault, and made searchable.
- **New:** an entire Evernote export can be imported in one step, with every note converted and organized into the vault automatically.
- **New:** AI response costs are now reduced automatically via prompt caching on repeated system context, cutting input costs by roughly 85-90% on cache hits.

---

## [2.18.0] -- 2026-06-16

### New

- **New:** a guided setup wizard (`setup.py`) walks you through first-time configuration, auto-generating secure secrets and asking only for the API keys you actually need.
- **New:** a Setup & Health page (`/setup`) shows a live system health checklist and a quick-start guide.
- **Fixed:** the revenue goal target was hardcoded to $50,000 in several places. It now reflects your actual configured target everywhere.
- **Fixed -- significant:** two dependencies with known security vulnerabilities were updated.

---

## [2.17.0] -- 2026-06-15

### Kubernetes Deployment Hardening

- **New:** the Kubernetes deployment now supports externalized configuration, automatic HTTPS certificates, autoscaling, pod disruption budgets, non-root containers, and private image registry support -- plus a full step-by-step Kubernetes deployment guide.

---

## [2.16.1] -- 2026-06-15

### New

- **New:** the Action Center and Revenue Center now load real data from the backend instead of only showing mock data.

---

## [2.16.0] -- 2026-06-15

### New

- **New:** Workforce Analytics, Decision Intelligence, Skills Registry, Self-Improvement, and Mission Control now all load real data from the backend instead of only mock data.

---

## [2.15.0] -- 2026-06-15

### New

- **New:** urgent Attention Feed items now arrive instantly via real-time push instead of waiting for the next polling cycle, with a toast notification when a new urgent item comes in.

---

## [2.14.0] -- 2026-06-15

### New

- **New:** the system now proactively monitors AI token budgets (warning and critical thresholds), decisions overdue for verification, agents with declining decision accuracy, and cold outreach that's gone unanswered -- all surfaced automatically in the Attention Feed.

---

## [2.13.0] -- 2026-06-15

### Fixed -- significant

An agent's overall trust level is now correctly calculated on an hourly schedule, powering the trust-based safeguards on the Attention Feed. Agent trust is also now informed by how often that agent's alerts get dismissed as unhelpful, not just decision accuracy.

Migrations: 21.

---

## [2.12.0] -- 2026-06-15

### New

- **New:** the system now proactively monitors revenue (deals closing soon, stalled deals, low pipeline), approvals (aging or backed-up queues), security (new critical vulnerabilities, degraded security score), and missions (stalled or overdue) -- all surfaced automatically in the Attention Feed.
- **Fixed:** a CI configuration issue was blocking backend image builds. Fixed.

---

## [2.11.0] -- 2026-06-15

### New

- **New:** every Attention Feed alert now has a tracked lifecycle, including a new Rejected state for alerts that don't pass validity checks (for example, an alert type you just dismissed won't immediately fire again). A Rejected tab shows these for transparency.

Migrations: 20.

---
- `AttentionSignal` TypeScript interface: `lifecycle_state: AttentionLifecycle`, `rejection_reason: string | null`
- `AttentionFeed` TypeScript interface: `rejected: number`; `AttentionLifecycle` type added
- Mock data: all 20 existing signals get `lifecycle_state: 'scored'`; 3 new REJECTED mock signals (att-021..023)
- Migration 020 backfills existing `dismissed_at IS NOT NULL` rows ? `lifecycle_state = 'dismissed'`
- Docker build context for `api` and `worker` widened to `./backend`; `shared/` copied into each image
- API version bumped to `2.11.0`; Sidebar version label `2.11.0`

---

## [2.10.0] -- 2026-06-14

### Governance & Attention Feed

- **New:** agents whose trust score has dropped now get a caution flag injected into their reasoning, and unreliable agents get flagged for a second review automatically.
- **New:** an Attention Feed page (`/attention`) surfaces everything happening across the system, scored by urgency and impact and sorted into Immediate, Batch, and Digest tiers -- with alerts from unreliable agents automatically capped to a lower tier so they don't dominate your attention.

Migrations: 19.

---

## [2.9.0] -- 2026-06-14

### Web Push Notifications

- **New:** you can now enable browser push notifications in Settings to get notified immediately when a new approval is created, even when the app isn't open.

Migrations: 18.

---

## [2.8.0] -- 2026-06-14

### New

- **New:** the app can now be installed on your phone's home screen like a native app, with a fully responsive layout on mobile and tablet screens.

---

## [2.7.0] -- 2026-06-13

### New

- **New:** a "New Strategic Mission" flow lets you describe an idea in plain language; the CEO Agent breaks it down into a goal, missions, initial actions, agent assignments, success metrics, and risks to watch, for you to review and approve.
- **New:** missions, actions, and revenue opportunities can now all be edited and deleted directly from their cards.
- **New:** target values are now shown in both USD and ILS throughout Mission Control, the Outcome Engine, and Revenue Center.

Migrations: 17.

---

## [2.6.0] -- 2026-06-13

### New

- **New:** a "What Moved the Needle" section on the Outcome Engine page shows exactly which events (closed deals, revenue received, completed actions/missions) contributed to progress on a goal, with a running timeline and progress chart.

Migrations: 16.

---

## [2.5.1] -- 2026-06-13

### Fixed

- **Fixed:** low-contrast text across the sidebar, connectors page, and general UI made some content hard to read. Brightened throughout for better readability.

---

## [2.5.0] -- 2026-06-13

### Outcome Engine

- **New:** an Outcome Engine page (`/outcomes`) tracks top-level business goals and automatically detects what's blocking them -- stalled deals, blocked missions, missing pipeline, or critical security findings -- with a progress bar and contributing activity.

Migrations: 15.

---

## [2.4.2] -- 2026-06-13

### Fixed

- **Fixed:** the Connectors page could load empty instead of showing your connectors. Fixed.

---

## [2.4.1] -- 2026-06-13

### Fixed

- **Fixed:** infrastructure monitoring dashboards were not showing data on Docker Desktop setups. Rebuilt using metrics sources that work reliably in that environment.
- Further UI contrast improvements for readability.

---

## [2.4.0] -- 2026-06-13

### New

- **New:** an Infrastructure page now shows live system health dashboards (container and host CPU/memory, network) embedded directly in the app.
- Visual polish improvements to the interface's glow and contrast effects.

---

## [2.3.1] -- 2026-06-13

### Fixed

- **Fixed:** creating a user with an email that already existed returned a confusing server error instead of a clear message. Fixed.
- **Fixed:** the sidebar logout button could scroll out of view with many nav items. Now always visible.

---

## [2.3.0] -- 2026-06-13

### User Management & Secure Sessions

- **New:** login sessions are now stored in a secure, browser-inaccessible cookie instead of local storage, closing off a class of token-theft attack.
- **New:** a Users page (`/users`) lets owners manage accounts -- add users, assign roles, activate/deactivate, and reset passwords.
---

## [2.2.1] -- 2026-06-13

### Fixed

- **Fixed -- significant:** login was failing because required database columns for user accounts hadn't been created. The startup process now applies pending database migrations automatically. Also fixed a broken application build.

---

## [2.2.0] -- 2026-06-13

### Login & Role-Based Access

- **New:** a login page with secure authentication and three user roles (owner, operator, observer).
- **New:** an Infrastructure monitoring page (`/infrastructure`) shows service status, request rate, error rate, latency, and other live system metrics, with a direct link to the full monitoring dashboard.
- **New:** a built-in Docs page (`/docs`) with the User Guide and Admin Guide available in-app.

---

## [2.1.2] -- 2026-06-13

### Fixed

- **Fixed:** real-time updates were always using simulated data instead of connecting to the live event stream, regardless of environment. Fixed.
- **Fixed:** the version and mode label in the sidebar was hardcoded and didn't reflect the actual running version or mode.
- Safer default configuration for production deployments; a handful of related test and documentation fixes.

---

## [2.1.1] -- 2026-06-13

### Fixed

- **Fixed -- significant:** local Docker development builds were always using mock data regardless of configuration, due to a build-time setting not being passed through. Fixed.
- **Fixed -- significant:** every API call was being rejected in local development because of a missing authentication setup step. Development mode now works out of the box.

---

## [2.1.0] -- 2026-06-13

### Voice & Chat

- **New:** a microphone button in the chat bar now supports real push-to-talk voice input (speech-to-text) and spoken responses (text-to-speech), with a slide-up conversation history panel.

Migrations: 13.

---

## [2.0.1] -- 2026-06-13

### Fixed

- **Fixed -- significant:** the background worker was crash-looping due to an incompatibility in how scheduled jobs were configured. Fixed.
- **Fixed:** two observability stack components (log storage, alert routing) had configuration issues preventing them from starting cleanly. Fixed.

---

## [2.0.0] -- 2026-06-13

### Observability Stack

- **New:** a full monitoring stack was added -- metrics, dashboards, log aggregation, and alerting -- covering API performance, agent execution, AI cost, revenue pipeline, security findings, and more, with 6 alert rules for conditions that need attention (critical security finding, API down, budget near limit, overdue approval, worker errors, overdue decision verification).

---

## [1.9.0] -- 2026-06-12

### Self-Improvement Loop

- **New:** a Self-Improvement page (`/self-improvement`) shows a weekly review schedule (prompt optimization, cost optimization, architecture, security, agent performance), with proposals you can approve or reject before they take effect.

Migrations: 12.

---

## [1.8.1] -- 2026-06-12

### Multi-Currency Display

- **New:** revenue figures now show ILS (and other currency) equivalents alongside USD throughout Revenue Center and Workforce Analytics, using live daily exchange rates.

Migrations: 11.

---

## [1.8.0] -- 2026-06-12

### Intelligence Layer

- **New:** agent performance is now tracked with daily snapshots and tiered ranking (elite through probation/suspended), with automatic workforce actions (rebalance, promote, demote) proposed when performance shifts.
- **New:** every significant decision an agent makes is now recorded and, after a category-appropriate waiting period, checked against its actual outcome -- building a real accuracy track record per agent that feeds into trust scoring.
- **New:** a formal Skills system was introduced -- 32 reusable capabilities (research, writing, analysis, code, financial, memory, planning) that agents can be individually granted or denied, each with full invocation logging.

Migrations: 10.

---

## [1.7.0] -- 2026-06-12

### Revenue Engine

- **New:** Revenue Center now tracks real deals, revenue events, and email outreach, with Stripe integration for automatic revenue recording when a payment or subscription event occurs.
- **New:** outreach emails now go through an approval step before sending, with a Telegram notification when one needs your review.

Migrations: 9.

---

## [1.6.0] -- 2026-06-12

### Connector Layer

- **New:** the foundation for connecting external tools was introduced -- Telegram (with inline approve/reject buttons), Gmail, GitHub, n8n, and Obsidian -- with encrypted credential storage and health checks.
- **New:** approval requests are now also sent to Telegram with clickable approve/reject buttons when configured.

Migrations: 8.

---

## [1.5.0] -- 2026-06-12

### Security Layer

- **New:** a Security Center tracks vulnerability scans and findings, with a 5-gate policy engine that can hard-block a deploy or commit if a critical vulnerability or leaked secret is found, and requires review when the overall security score drops too low.
- **New:** a dedicated scanner service runs static analysis, dependency vulnerability checks, and secret-leak detection automatically every 24 hours, or on demand.

Migrations: 7.

---

## [1.4.2] -- 2026-06-12

### Fixed -- significant

A CI configuration bug was preventing every backend test, security scan, and Docker image build from ever actually running. Fixed.

### New

- **New:** notes from your connected Obsidian vault can now be synced into the system's memory, making them searchable and available as context for agents.

---

## [1.4.1] -- 2026-06-12

### New

- **New:** agent responses are now automatically saved as searchable memory after a successful task, categorized by department, so institutional knowledge builds up over time without manual effort.

---

## [1.4.0] -- 2026-06-12

### Semantic Memory

- **New:** the system now has a real long-term memory store with semantic search -- before an agent acts, it automatically looks up related past context and uses it to inform its response.

Migrations: 6.

---

## [1.3.6] -- 2026-06-12

### New

- **New:** the system now sends a live alert when an agent's daily AI budget crosses 70% (warning) or 90% (critical), instead of only blocking at the hard limit.

---

## [1.3.5] -- 2026-06-12

### New

- **New:** agent system prompts are now versioned -- you can create a new version, and roll back to a previous one if a change doesn't work out.

Migrations: 5.

---

## [1.3.4] -- 2026-06-12

### Fixed -- significant

The background worker was crash-looping on every shutdown due to a logging bug. Fixed.

---

## [1.3.3] -- 2026-06-12

### Multi-Agent Coordination Foundation

- **New:** commands are now automatically classified and routed to the most appropriate agent, and agents can delegate work to each other with cycle protection and a depth limit.

Migrations: 4.

---

## [1.3.2] -- 2026-06-12

### New

- **New:** the live event stream now delivers real system events (agent status, token usage) in real time instead of simulated data.

---

## [1.3.1] -- 2026-06-12

### New

- **New:** the frontend can now run against the real backend instead of only mock data, controlled by a simple configuration switch.
- **New:** the dashboard's assistant indicator was replaced with a more refined animated neural orb visualization.

---

## [1.3.0] -- 2026-06-12

### Real AI Execution Layer

- **New:** agents can now actually execute using a real AI model gateway (with Anthropic Claude support, automatic retry on transient errors, and full cost tracking per call) instead of only simulated responses.
- **New:** all 28 agents were seeded with real system prompts, budgets, and model assignments, along with initial tools, connectors, and starter missions.
- Added a Kubernetes deployment option (Helm chart) as an alternative to Docker Compose.
- Backend automated test suite introduced.

---

## [1.2.0] -- 2026-06-11

### New

- **New:** background jobs now do real work -- daily token usage aggregation and automatic expiry of approvals that time out.
- **New:** API rate limiting and a feature flags system were introduced, giving control over rollout of new capabilities.

---

## [1.1.1] -- 2026-06-11

### Fixed -- significant

Backend dependencies were updated to close several known security vulnerabilities. A security scan now reports zero known issues.

---

## [1.1.0] -- 2026-06-11

### Backend Foundation

- **New:** the core backend API and database were established -- agents, missions, approvals, audit log, and a live event stream, with the initial 21-table schema.

Migrations: 1.

---

## [1.0.0] -- 2026-06-11

### Frontend Command Center Complete

The full 17-screen command center is now operational end-to-end on mock data, with the approval flow fully wired (approve/reject updates status, notifications, and counters in real time) and an operator guide written.

---

## [0.10.7] -- 2026-06-11

### New

- Expanded automated test coverage to 39 tests across the app's core state management.

---

## [0.10.6] -- 2026-06-10

### New

- **New:** the live event stream now automatically reconnects with backoff if the connection drops, with a visible connection status indicator in the header.
- Self-improvement loop data types and mock data added, laying groundwork for the feature.

---

## [0.10.5] -- 2026-06-10

### Fixed

- Fixed a CI pipeline issue that could skip building the app images even after tests passed.

---

## [0.10.4] -- 2026-06-09

### Fixed

- Further CI pipeline reliability fixes for the build pipeline.

---

## [0.10.3] -- 2026-06-09

### Fixed

- Fixed a CI configuration issue that could skip build jobs.

---

## [0.10.2] -- 2026-06-09

### Fixed

- **Fixed -- significant:** a CI configuration issue meant no GitHub release was ever actually being created. Fixed.
- Fixed a daily security scan job that was failing before backend code existed in the repo.

---

## [0.10.1] -- 2026-06-09

### Fixed

- Simplified local development startup to a single command.
- **Fixed -- significant:** a CI configuration issue meant build jobs -- and therefore releases -- were being skipped. Fixed.

---

## [0.10.0] -- 2026-06-09

### New

- **New:** a Workforce Analytics screen (`/workforce`) ranks agents by ROI and performance tier, with a pending-action approval queue and revenue attribution log.
- **New:** a Decision Intelligence screen (`/decisions`) tracks decision accuracy and agent trust scores by category, with alerts for overdue verifications.
- **New:** a Skills Registry screen (`/skills`) catalogs all 32 agent skills with usage stats, cost per call, and underperforming-skill alerts.
- **Fixed:** Agent Network graph nodes were rendering invisibly. Fixed.

---

## [0.9.1] -- 2026-06-08

### New

- The full command center interface was redesigned across all remaining pages into a consistent, cohesive visual style, replacing an earlier, more generic design.

---

## [0.9.0] -- 2026-06-07

### React Command Center Frontend

- **New:** the full 14-screen command center frontend was built: Dashboard, Agent Network, Agent Workspace, Mission Control, Action Center, Approval Center, Revenue Center, Token/ROI, Security Center, Memory, Workflow Center, Connectors, Audit Log, and Settings -- with a live animated assistant indicator, a simulated live event stream for development, and a full mock dataset for offline development and testing.

---

## [0.8.1] -- 2026-06-06

### Fixed

Documentation updated to reflect the current state ahead of frontend development: full 28-agent roster, tech stack, repository layout, and build status.

---

## [0.8.0] -- 2026-06-06

### Fixed

Pre-development design review: closed gaps in the UI, state management, and type design documents ahead of frontend build (agent counts, routing map, store architecture, boot sequence, error handling).

---

## [0.7.0] -- 2026-06-06

### Design

Voice and chat interface designed: push-to-talk voice input, natural-sounding spoken responses, a persistent chat bar available on every screen, and conversational response style guidelines. Voice input/output ships disabled in the first release; the chat UI itself is included.

---

## [0.6.0] -- 2026-06-06

### Design

Production operations designed ahead of development: automated CI pipeline (linting, security scanning, tests, gated merges), automated Docker image builds and daily vulnerability scanning, a git branching strategy, rate limiting and feature flags, an automated backup schedule with incident response playbooks, revenue operations (Stripe, CRM, email), and a data retention and privacy policy.

---

## [0.5.0] -- 2026-06-06

### Design

Workforce expanded from 21 to 28 planned agents (IT, customer support, documentation, GitHub, data analysis, finance/bookkeeping, partnerships), and the full observability stack (Prometheus, Grafana, log aggregation, alerting) was designed ahead of development. Pre-commit quality checks (lint, security scan, tests) were also set up.

---

## [0.4.0] -- 2026-06-06

### Design

The intelligence and self-improvement layer was designed ahead of development: AI workforce analytics with performance tiers and administrative actions, a decision-tracking and trust-scoring system with automatic outcome verification, a self-improvement loop with 7 scheduled review types and mandatory safety gates before any change reaches the owner, and a 32-skill registry with explicit per-agent permissions.

---

## [0.3.0] -- 2026-06-05

### Design

Infrastructure design gaps filled ahead of development: authentication, background job processing, connector technical design, memory/retrieval pipeline, approval notifications, frontend state management, TypeScript types, the security policy engine, testing strategy, and full environment configuration reference.

---

## [0.2.0] -- 2026-06-04

### Design

The core system was designed: overall architecture, UI concept and wireframes for 13 screens, all 21 initial agent definitions, agent execution model, multi-agent coordination, intent routing, the risk and evaluation engine, the model gateway, database schema, and API specification.

---

## [0.1.0] -- 2026-06-03

### Project Scaffold

Initial project setup: vision document, README, roadmap, contributor instructions, and a starter Docker Compose configuration (frontend, API, worker, database, cache).

---

## Version Summary

```text
v0.5.0  2026-06-06   Workforce expansion (28 agents), observability stack, pre-commit hooks
v0.4.0  2026-06-06   Intelligence layer design (docs 22-25, 4,225 lines)
v0.3.0  2026-06-05   Infrastructure gaps filled (docs 12-21, 7 new DB tables)
v0.2.0  2026-06-04   Core design documents (docs 01-11, 27 DB tables)
v0.1.0  2026-06-03   Project scaffold
```
