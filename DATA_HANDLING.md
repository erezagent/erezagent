# ErezAgent -- Data Handling in Your Deployment

**Last updated: 2026-12-27**

This document describes how the software handles data inside an installation you run.
It is product information, not part of the license agreement and not Licensor's privacy
notice. For data Licensor itself collects, see [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md).

## 1. What the software does and does not send

This section describes the behavior of the software as shipped in this version:

- **No business data is sent to Licensor.** ErezAgent does not collect
  analytics and does not transmit usage data, error reports, or operational
  data from your deployment to Licensor. The only contact with Licensor is the
  license check and the update check described below. A deployment can
  optionally be connected to a provider you choose (Section 2); that
  connection does not exist until your owner enters the provider's enrollment
  string and gives consent in Settings -> Provider / Managed Service.
- **The daily license check.** An installation that your
  administrator connected to the license server with an activation code from
  the customer portal asks `license.erezagent.com` once a day, and when the
  administrator chooses Check now, for its current license. Each request
  carries only: the installation id, the license id, the ErezAgent version,
  the time of the request, a request counter, a random value used once, the
  kind of request, the installation's public key when it is first connected
  and, for a provider plan, the number of managed installations. It carries
  nothing about your business, your people or your usage. Settings -> License
  and installation lists these items. Licensor keeps, per installation, the
  time of its latest check-in and these values. An installation that is not
  connected, or that runs with `LICENSE_SYNC=off`, makes no such request.
- **License verification is local.** Every license, whether it arrives
  online or as a file, is verified inside your deployment using an embedded
  public key (Ed25519 signature verification), directly or through the
  certificate chain carried inside the license.
- **Outbound calls the backend makes on its own** are limited to: the daily
  license check above (only for a connected installation); a request every six
  hours to `license.erezagent.com` for the release information the vendor signs,
  to check whether a newer version is available (it carries no installation id
  and no business data; if that information cannot be read, the same check is
  made as an anonymous request to GitHub's releases API instead); a daily request to a public
  exchange-rate service for currency rates; for the AI providers you
  configure, status checks sent to those providers with your own keys, a daily
  request for the list of models they offer and, for a model that is new to your
  installation, one small test request with a fixed sentence; the
  daily security scan, whose dependency audits send package names and
  versions to the public package and vulnerability services; and the morning
  briefing's public lookups (market index quotes from a public finance
  service, weather for the city you configured, crypto price movers, and news
  and trending-repository searches that run only when you have entered their
  keys or token). The briefing's searches are general queries. None of these
  carries your business data, and none goes to Licensor. They are in addition
  to the connectors and processors you configure yourself.
- **Machine fingerprint and trial data stay local.** When you activate a
  trial, that fingerprint is stored in your own database, not sent anywhere
  automatically. It only reaches Licensor if you choose to email it when
  requesting a license (see `PRIVACY_POLICY.md`). A license file request you make for a
  site without internet carries the installation id and its public key, and
  reaches Licensor only when you paste or upload it in the customer portal.
- **Billing is opt-in and processor-of-your-choice.** If you enable Plan &
  Billing and connect Stripe, Rapyd, PayPal, or Pelecard, payment data goes
  directly to that processor -- the same pattern as any other connector you
  choose to activate. Licensor never receives or stores your payment details.
  The same is true if you enable a venture's own Venture Commerce subscription
  product -- that venture's own connected Stripe or PayPal account
  processes its own customers' payments directly; Licensor never sees them.
  Gateway credentials you enter in Billing Setup are stored encrypted in your
  own database and are never shown again or sent to Licensor.
- **Billing documents and usage reports stay with you.** Usage
  statements, invoice drafts and the PDF or DOCX billing documents made from
  them are generated and stored inside your own deployment and contain the
  customer names or references you enter; an email you choose to send goes
  through the connector you configure. A data export or erase request for a
  person covers these documents; the underlying financial records are kept as
  financial records. If your vendor bills you by usage, you can export a usage
  report for one month: it holds aggregate figures only (no names or other
  personal data), a checksum and your attestation, and it is never sent
  automatically -- you decide whether to send it. Webhooks and exports for your
  own systems go only to endpoints you configure.
- **LLM provider spend/balance lookups are opt-in.** If you enter a
  separate Admin/Management API key for Anthropic, OpenAI, or xAI (never your
  ordinary inference key) to see real spend or balance on the AI Resources
  page, the backend calls that provider's own API directly, using your key --
  the same opt-in, processor-of-your-choice pattern as billing above. Nothing
  is routed through, or visible to, Licensor.
- **Document Collection and WhatsApp are opt-in.** If you connect
  the WhatsApp channel, inbound messages and media are fetched directly from
  Meta's API using your own connected account -- Licensor never sees them. A
  document your customer submits (by email, WhatsApp, or your own customer
  portal) is stored as-is inside your own deployment (on the same local vault
  storage the application uses for its other documents), never sent to Licensor,
  and never indexed into semantic search or AI memory, since it may contain
  personal or identifying information about your customer.
- **E-signature is opt-in and DocuSign-of-your-choice.** If you use
  a Business Record's signature field to request a signature, the document
  and recipient details you send go directly to DocuSign using your own
  connected DocuSign account -- Licensor never receives or stores them.
  DocuSign's own privacy policy governs how it handles that data and the
  signer's consent; the status DocuSign reports back (sent, delivered,
  signed, declined) is stored inside your own deployment, same as any other
  Business Record data.
- **Outside sourcing is opt-in and owner-controlled.** External sourcing
  (Settings -> External sourcing) is off until the account owner turns it on.
  When it is used, the software helps prepare a brief from typed fields,
  checks it for personal details, secrets and internal addresses, and shows the
  owner exactly what would be shared, with a checksum, before the owner approves
  it in the web app. Nothing is sent, ordered or paid for automatically: the
  owner contacts the provider or marketplace personally. Names, contact
  details, prices and order references the owner records stay in your own
  deployment and are covered by a data export or erase request. If you ask the
  AI to help write a brief, the description of the need goes to the AI provider
  you configured, or stays on a local model in local-only mode. Delivered files
  stay in your deployment and are reviewed by a model only if you ask. What you
  share with an outside provider is covered by your agreement with them and
  their privacy policy; Licensor receives none of it.
- **Finance and contract work stays in your deployment.** Cost files you
  import (vendor, service, amount, currency and tags per row), budgets, the tax rate
  you set, law sources you add and the facts, flags and obligations recorded on a
  contract are stored in your deployment and are covered by a data export or erase
  request where they can name a person. Nothing in them is sent to Licensor. When you
  ask an outside expert to review a contract or a budget, the review package carries
  that record's text and figures for that review only; e-mail addresses, phone
  numbers, payment card and bank account numbers and secrets are always masked first,
  whatever the AI consent setting, and nothing is shown until you approve exactly what
  will be visible. The names of the parties to a contract are not masked because the
  reviewer needs them. An expert's credentials (for example accountant or counsel) and
  jurisdictions are entered by the owner, shown as owner-attested and included in a data
  export of that person; the software does not verify them. Legal output is an AI-prepared draft for qualified counsel, not legal
  advice.
- **Sales and customer-success records stay in your deployment.** Evidence
  statements about a deal or customer (what a buyer or customer said, with the record
  it came from and a label), the history of a customer's health and churn risk and
  its lifecycle events (renewed, expanded, lapsed, churned) are stored per workspace
  in your deployment and nothing in them is sent to Licensor. A data export includes
  them with the customer, and an erase request replaces a matched e-mail address or
  phone number in them and removes the words of a contact who asked to be erased.
  The model prompts that carry customer text (scoring, outreach, summaries,
  qualification, quotes, renewal and upsell drafts, churn-risk, health and briefings)
  are masked according to your AI-analysis setting, and in local-models-only mode they
  go to a local model or are refused. When an outside expert reviews a deal or a
  customer, the review package names the customer and its contacts only by role, and
  e-mail addresses, phone numbers, payment card and bank account numbers and secrets
  are always masked, whatever the AI consent setting, and nothing is shown to an outside
  reviewer until you approve sharing it. Practice guidance is AI-assisted and a decision stays
  with you.
- **Product records stay in your deployment.** A product signal
  keeps the problem text and a reference to who reported it (a customer, contact,
  lead or social contact); the outcome targets you state and the readings people
  in your company enter are stored per workspace, and nothing in them is sent to
  Licensor. A data export includes the signals the person reported, and an erase
  request removes the text and the reference of those signals and replaces a
  matched e-mail address or phone number inside other signals. The model prompts of
  the product skills and of the Executive Board's product review are masked according
  to your AI-analysis setting and replace reporter names; the web research of the
  assessment uses only the masked title of the opportunity, and in local-models-only
  mode the model call goes to a private model or is refused.
- **Product and operations practice records stay in your deployment.**
  A validation plan or a suspected cause (the statement, the expected result, the
  smallest test and the conclusion), and the baseline and after values people
  record for an improvement task, are stored per workspace in your deployment and
  nothing in them is sent to Licensor. The free text of a validation or cause is
  covered by a data export, and an erase request replaces a matched e-mail address
  or phone number inside it; a measurement holds numbers, units and a short
  label, and its label and any withdrawal reason are covered the same way. These
  practices send no customer text to an AI model, and a suggestion made by an agent
  is stored as a suggestion and counts for nothing until a person adopts it.
- **Experts, reviewers and practice records stay in your deployment
 .** The account owner can register people who review work (team
  members, or named outside people) and records an outside person's name, the
  areas they cover and, if wanted, an e-mail address, phone number and a note.
  Only the owner sees those contact details, and they are covered by a data
  export or erase request. A review package is built by the software from your
  own records and, before anything is shown to a person outside your company,
  is checked for personal details, secrets and internal addresses; nothing is
  shared until the owner approves exactly what will be visible. An outside
  expert who is given a reviewer login has an e-mail address, a name, a
  password hash and an authenticator secret held in your deployment, one
  session cookie limited to the reviewer pages (Section 3), and a record of each
  page they open; the invitation link is stored only as a hash. A review
  decision (the decision, the reviewer's name as it was then, the comment and
  any conditions) is part of your record of the work. Erasing a person
  replaces their name and contact details and ends their login, and keeps the
  decision and its date. If the owner asks the AI to draft a practice pack, a
  short description of the department and venture goes, with identifiers
  masked, to the AI provider you configured under the same AI-analysis consent
  as other AI analysis (or stays on a local model in local-only mode).
  Licensor receives none of it.
- **Your own mailbox, calendar and Drive are yours alone.** An
  owner can connect their own Google mailbox, calendar and Drive in Settings
  so the assistant can read them for that owner. The connection is separate
  from the business connectors: its tokens are stored encrypted in your own
  database, no business feature, other account or outside client can use
  them, and disconnecting deletes them. Reading needs the owner's consent to
  AI analysis (and, when you chose local-only, a model on your own
  machine). What is read is shown to the owner in chat and is not stored: no
  message, event or document text is saved, and a conversation that read it
  is not summarized into memory. The one exception is the financial document
  reading that an owner switches on separately, described next. A reply or a meeting recap is sent from the
  owner's own mailbox only after that owner approves it; the approval is shown
  to that owner only. Disconnecting also asks Google to revoke the access.
  Earlier versions saved the messages of a workspace mail connection as
  shared memory; that is removed, and what was saved is listed to the owner
  to keep shared or make private.
- **Financial documents from a mailbox are kept only if you switch it on
 .** An owner can allow ErezAgent to read one mailbox to find
  financial documents (invoices, receipts, bills, payment notices, renewals
  and credit notes). It is off until the owner accepts a permission text,
  which is versioned and can be withdrawn at any time. The reading is read
  only: it cannot send, delete or change anything. A message is looked at to
  decide whether it is a financial document; only a financial document is
  kept, together with its original file, in your own database and file
  storage. Every other message is not kept, not logged beyond a count and
  not sent to an AI provider. The read log holds the provider's message
  identifiers, counts and reasons, never message text. A person's own
  documents are visible to that person only; other accounts of the
  workspace, your businesses, the Executive Board, the agents and an
  outside reviewer cannot read them. A document moves into a business only
  when the owner approves it. To read a document that a model has to
  interpret, its text is sent, under your AI-analysis setting, to the AI
  provider you configured (or stays on a local model in local-only mode). Stopping the reading removes the stored
  access at once, and the owner chooses whether to keep or erase what was
  found. Originals and an accountant's sign-off are kept for 7 years unless
  the owner changes that period, and are erased with the person's data on
  request; a business's own accounting documents are kept for their period.
  A supplier's request is sent from the owner's own mailbox only after the
  owner approves its exact text. Licensor receives none of it.
- **Browser tasks keep their data on your own installation.** When
  an owner turns browser tasks on, a browser profile stores the sites it may
  open, the passwords or codes the owner saved for it and, after a sign-in,
  the browser's sign-in state. Secrets and sign-in state are stored encrypted
  in your own database, are never shown again, never exported and never sent
  to an AI provider; they are used only inside the short-lived browser of a
  task the owner approved. The text a task read from a page and its
  screenshots (with password and card fields blanked) are visible to that
  owner only and deleted after 30 days. A task opens only the websites the
  owner listed for that profile, and what it types or reads there is exchanged
  with those websites under their own terms. After a restore the saved sign-in
  state is cleared. Licensor receives none of it.
- **What the assistant reads from your own Google account, and where it goes
 .** The personal connection asks Google only for reading your
  mail and sending the messages you approve, reading your calendar, and
  reading your Drive files. Mail, events and documents are read live from
  Google when the owner asks and are not saved in your deployment (the
  financial document reading above keeps financial documents only, and only
  when switched on). To answer,
  the text that was read is sent, with identifiers masked under your
  AI-analysis setting, to the AI provider you configured (or stays on a local
  model in local-only mode); that provider handles it under your own account
  and its own terms. Google remains the provider of the mailbox, calendar and
  Drive under your own agreement with Google. Licensor receives none of it.
- **Personal assistant records stay in your deployment.** A
  person's reminders and personal tasks, commitments, decision journal,
  drafts of messages to other people and notification settings are stored in
  your own database and are visible to that person only; other accounts of the same workspace, including other owners,
  do not see them. They are deleted with the account. A brief that a person
  chooses to share with someone else is sent only after that person approves
  it, leaves out personal, family and health items, private commitments and
  the decision journal, and masks e-mail addresses, phone numbers and card,
  identity and bank numbers in what remains. Nothing in these records is sent
  to Licensor.
- **Private memory, conversation summaries and the Privacy review
 .** Notes a person asks the assistant to keep and the assistant's
  answers in that person's own conversations are stored as that person's
  private memory. A conversation that has gone quiet is summarized once into
  a private memory of the same person; the summary is produced by the AI
  provider you configured, with identifiers masked (or by a local model in
  local-only mode), and is deleted when the conversation is deleted.
  Conversations that read the person's mailbox, calendar or Drive are not
  summarized. Earlier versions saved such answers and notes for the whole
  workspace; those items are not moved automatically. The owner is shown them
  in a Privacy review and decides, item by item, to keep each shared or make
  it private, and each decision is recorded in the audit log. Where the
  workspace was not in local-only mode, the search index (embedding) of those
  older items was computed by the embedding provider you configured at the
  time they were saved; making an item private changes who can see it from
  then on.
- **Telegram is an optional channel you choose.** If you configure
  a Telegram bot, an owner can link one private Telegram chat to their own
  account. Messages the owner writes in that chat are handled as that owner,
  and the reminders, approval requests and updates the owner chose are sent
  to the chat through Telegram's servers, under Telegram's own terms and
  privacy policy. Your deployment stores the link, the Telegram handle for
  display, a keyed fingerprint of the chat identifier and the identifier
  itself in encrypted form; they are deleted when the chat is unlinked or the
  account is deleted. A voice message is downloaded only for the time it
  takes to turn it into text with the speech provider you configured and is
  not kept. Text the owner forwards or asks the bot to remember is stored as
  that owner's private memory. Pictures and files sent to the bot are not
  read. Chat identifiers and message text are not written to logs. A chat
  that is not linked is not acted on. After a restore every link is ended and
  each owner links again. Licensor receives none of it.
- **WhatsApp for the owner is an optional channel you choose.** It is off
  until the owner sets it up on the workspace's own connected WhatsApp business
  number. The owner links their own phone number with a one-time code; the link
  is checked again on every message. Approval requests, notices and replies go
  through Meta's WhatsApp service under Meta's own terms and privacy policy.
  Your deployment stores the link, the number in encrypted form, a keyed
  fingerprint of it, the message ids for seven days so a repeated delivery is
  not acted on twice, and the delivery record of each notice. A voice note is
  downloaded only for the time it takes to turn it into text with the speech
  provider you configured and is not kept. Message text is not written to logs.
  After a restore every link is ended and the owner links again. Licensor
  receives none of it.
- **Avatar videos are made by HeyGen only if you connect it.** The feature is
  off until an owner enters your own HeyGen key. For each video the script, the
  chosen avatar and voice are sent to HeyGen after the owner approves that
  video; only the owner's own avatar can be used, after the owner gives
  consent in the web application, which is stored with the version of its
  text and can be withdrawn. HeyGen processes them under its own terms. The
  finished video is downloaded to your deployment, labeled as AI-generated in
  every frame, and only the labeled copy is kept; an unapproved draft is
  removed after 90 days. Licensor receives none of it.
- **Your own databases are read only, and only if you connect them.** When you
  connect a database or data service as a data source, a separate gateway
  service in your deployment connects to it with a login that can only read; a
  login that can write is refused. The login is stored encrypted and never
  reaches an AI model, a log, an export or an error message. What an AI model
  may see of a source is set per source and is the column names only unless
  you choose more; figures are computed in your deployment, not by a model.
  Query results are kept in your deployment for the dashboards, schedules and
  monitors you create. Licensor receives none of it.
- **Google Search Console is read only, and only per venture.** If an owner
  connects a venture's Search Console property, your deployment reads that
  property's search performance, sitemaps and page index state once a day,
  through the Google connection of your installation, with read-only
  permission. The figures are stored in your deployment for that venture only.
  The connection can be removed at any time. Licensor receives none of it.
- **Notifications.** A notice is delivered on the channels each
  person chose: inside the application, the push service of the person's own
  browser, the phone application (through the Expo push service and the
  phone platform's own push service), the linked Telegram chat, or e-mail
  through the mail connector you configured. A notice carries a short title
  and, for an approval request sent to a linked Telegram chat, the details
  the owner needs in order to decide; content that may be shown only in the
  web application (for example anything sent from a person's own mailbox) is
  not sent by message. Your deployment keeps a delivery record per notice, person
  and channel (kind, status and any failure reason, without the recipient's
  address); the text of a notice held for quiet hours is kept only until it
  is delivered.
- **Canva is an additional processor only if you connect it.** The
  Canva connector is off until an owner connects a venture's own Canva
  account. When it is used, the design titles, the text you ask to be placed
  in a design and the Design Studio files you ask ErezAgent to upload are
  sent to that Canva account, after the owner approves each change; the
  lists of your designs and brand templates are read from it, and designs
  you ask to export come back and are stored in your own deployment as
  drafts. Nothing else is shared with Canva. Canva handles that content under
  your own agreement with Canva and its privacy policy. Disconnecting removes
  the stored access and asks Canva to revoke it, and a workspace in
  local-only mode sends nothing to Canva. Licensor receives none of it.
- **MCP tool servers are ones you register.** If an owner
  registers an outside MCP tool server, the inputs of each tool call the
  owner approved are sent to that server, at the address the owner entered,
  under that server operator's own terms. Tools that may change something run
  only if the owner allowed them and approved the call.
- **Public customer pages.** The support, booking and document
  pages of a venture are part of your own deployment. What a visitor enters
  there (for example a name, an e-mail address, a request or an uploaded
  document) is stored in your deployment and is not sent to Licensor; you are
  the controller of that data. You can show links to your own privacy policy
  and terms of use in the footer of those pages. This policy does not replace
  the privacy notice you owe your own customers.
- **AI providers and voice are ones you configure.** When agents or chat run,
  the prompt content (which can include data from your deployment) is sent
  directly from your deployment to the AI provider(s) whose API keys you
  configure -- the catalog covers Anthropic, OpenAI, Google, DeepSeek, Mistral,
  and xAI -- under your own account and that provider's own terms and privacy
  policy. Voice features likewise call the speech provider you enable (OpenAI
  or a self-hosted Voicebox for speech-to-text; ElevenLabs, OpenAI, or a
  self-hosted Voicebox for text-to-speech). Recordings made with the voice
  button of the web or phone application, and voice messages sent to a linked
  Telegram chat, go to the speech-to-text provider you enabled, and a reply
  that is read aloud goes to the text-to-speech provider you enabled. The
  phone application uses the microphone only during a conversation the
  person starts or while they hold the talk button, and keeps no recording:
  each one is deleted from the phone right after it was turned into text,
  and each spoken reply right after it played. On Android a person may
  choose to keep a conversation going while the screen is off; it is off
  unless they turn it on, and a notification with a Stop button stays
  visible for the whole conversation. Browser
  push notifications are delivered through the push service of the user's own
  browser. Licensor receives none of this.
- **Venture staff accounts** and **Business Record customer
  portals** are additional ways *inside your own deployment* for
  people to reach data you already store there -- neither sends anything to
  Licensor. A venture staff account you invite can read and write only the
  one venture it's scoped to. A customer reaching their own record's portal
  link can see and act on only that one record, limited to the fields and
  actions you explicitly configure for that record type. Both are governed
  the same way as every other role -- data stays inside your
  deployment; who inside or outside your organization can reach which slice
  of it is something you control.
- **AI analysis of your business documents is opt-in.** The Build
  My Business feature and the document-reading features of Document
  Collection and Business Records can send the text (or, for scanned pages
  and images, the page image) of documents you upload to an AI provider so it
  can be read. This stays off until the account owner turns on AI-analysis
  consent in Settings -> Data & Privacy, and the owner can withdraw it at any
  time. In the default mode, identifiers such as Israeli ID numbers, IBANs,
  payment card numbers, phone numbers, email addresses and secrets (API keys,
  tokens, private keys) are masked in the text before it leaves your
  deployment (a page image itself cannot be masked). In the optional local-only mode, only locally hosted or
  privacy-safe models are used, images are read only by a local vision model,
  and nothing is sent to an external provider. Features you start yourself on
  your own documents (for example customer requirements intake, contract
  analysis, knowledge generation and document ingest) do not depend on that
  consent: they always mask identifiers in the text first, and in the
  local-only mode they use a local model or stop. Documents you attach to a
  chat message are masked the same way before they reach an AI model (the text
  you type yourself is not changed), and in local-only mode attachments are
  refused. Other countries' ID formats, bank account numbers that are not
  IBANs, personal names and free-text addresses are not detected. The provider you configured receives that
  content under your own account and its own terms; Licensor receives none of
  it. Uploaded files and their extracted text are kept in your own
  deployment's storage and are deleted automatically once the retention
  period you set has passed (90 days by default; 0 keeps them), or sooner if
  you delete the bundle.

Because of this, unless Licensor is also your provider (Section 2), Licensor is
not a GDPR Data Processor or Data Controller, and does not receive CCPA
"personal information," with respect to whatever data you choose to store
inside your own ErezAgent deployment. That data's
privacy and security is governed entirely by you -- see `EULA.md` Section 10.

## 2. Hosted operation and provider connection

ErezAgent is software that you run on your own infrastructure; Licensor does
not host your data. If a provider or MSP operates an ErezAgent install for you
under the Provider plan, that provider hosts and is responsible for that
deployment and for the data in it under a separate arrangement between you and that provider.
In that case, review the provider's own privacy terms. As of this version,
Licensor itself offers no hosted service.

**Optional provider connection.** If your provider enrolls your
installation, your owner can connect it to the provider in Settings -> Provider /
Managed Service. The connection is off by default, needs the owner's explicit
consent, and can be paused or disconnected at any time. While connected, the
installation reports to that provider: the ErezAgent version and migration
head, the number of workspaces, core-service status, a count-level security
summary, the status of AI and voice providers, connector counts, readiness
state, resource flags, and license and subscription state. It does not send
prompts, model responses, business data, documents, e-mail, CRM data, names,
credentials, API keys or secrets. The page shows the exact last report. The
provider can reply with version information and notices; nothing in the reply
changes your installation. Your provider is responsible for the data it
receives; Licensor does not receive it unless Licensor is that provider.

**An installation under a partner's name.** A partner may offer
ErezAgent under its own product name and look (white label). The software and
this policy are the same: the installation sends Licensor only the license and
update checks of Section 1. What the partner itself collects from you is
governed by the partner's own privacy terms. The name, logo and colors of
an installation under a partner's name are stored in that installation. A
partner phone app is built for the partner with the partner's name, icon and
colors, which the partner supplies for that purpose. Like the standard phone
app, it talks only to the installation a person signs in to, and Licensor
receives no data from it.

**Acceptance of the license agreement.** When the License Agreement is
accepted in the installer or in the application, your deployment records the
agreement version, the time, the name or account of the person who accepted
and how it was accepted. The record stays in your deployment. When a license
is bought or renewed in the customer portal, the acceptance is recorded by
Licensor as described in `PRIVACY_POLICY.md`.

## 3. Cookies in your deployment

The ErezAgent web interface uses a single `httpOnly` session cookie for
authentication, scoped to your own deployment's domain. It is not a
third-party or tracking cookie. The product itself sets no cookies on, and shares none with,
Licensor's infrastructure, because the frontend and backend both run inside
your own deployment.

An outside expert who signs in to the reviewer pages receives a separate `httpOnly`, `SameSite=Strict` session cookie, limited to the reviewer pages, that ends after two hours or when the person signs out or the owner revokes the login.

The customer portal at `license.erezagent.com` is operated by Licensor and is covered
by `PRIVACY_POLICY.md`, not by this section.

## 4. Data-subject requests and retention in your deployment

Because your operational data lives entirely in your own deployment,
requests to access, correct, or delete that data (e.g., a GDPR Subject
Access Request from one of your own end users) are yours to fulfill as the
data controller. Settings -> Data & Privacy (owner-only)
gives you a real self-service tool for this: enter a contact's email (and
optionally a phone number) to anonymize it across the tables that hold
personal data -- contacts, leads, support cases, appointments, documents,
business records, invoices and similar -- or download a structured export of
those tables as a ZIP -- alongside the direct database and admin access you
already have. The export carries the business data and the
personal items (conversations, private memory, reminders, commitments and
similar) of the owner who requests it; another person's personal items are
exported when that person requests their own export. Tokens of a personal
Google connection, saved browser secrets and saved sign-in state are never
exported. To make sure an erased contact stays erased after a restore from an
older recovery point, each erase is remembered as a keyed one-way fingerprint
of the e-mail address or phone number (never the address or number itself),
kept in your deployment and, sealed with your recovery key, beside your
recovery points; it is used only to erase that contact again in restored data. The list of covered tables is maintained in one
place and checked automatically, so a new table that holds personal data is
included.
Inside your deployment, a daily retention job removes system events after
90 days, audit logs after 730 days, operational log tables (error and notification
logs after 90 days; sign-in, security and governance audit rows after 730 days;
model-call, model-choice, token and skill-invocation records after 400 days; workflow, task and
conversation records after 1 year; chronicle events after 3 years; the first
week after an upgrade only reports what it would remove), email send/delivery records after 1 year,
dismissed or rejected attention signals and failed sign-in records for unknown usernames after 30 and 90 days, and anonymizes the
contact email on closed deals after 6 months (closed lost) or 1 year (closed
won); it runs only after a recent completed backup. Other records are kept until
you remove them. The text a browser task read from a page and its screenshots are removed after 30 days. Expert review records are removed three years after their last change, and spent or lapsed reviewer invitation links 90 days after they expire. Resolved decision records and their measured outcomes, closed capability gaps and ended outside-work engagements without money history are removed three years after their last change, and agent trust scores that were not recomputed for 400 days are removed; for the first seven days these rules only report what they would remove.
The audit log records governed actions, including each time
a staff member or owner downloads a customer-submitted document file. The
windows for events and audit logs are configurable by you.
