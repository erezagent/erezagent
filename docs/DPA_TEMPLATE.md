# ErezAgent -- Data Processing Agreement Template for Providers

**Last updated: 2026-12-28**

A template a provider may adapt and sign with its own customer. Licensor
(Erez Rozenbaum, the developer of ErezAgent) is not a party and receives no personal data from a
managed installation. This template is a starting point, not legal advice.

Between: the customer named below ("Controller") and the provider named below ("Processor").

## 1. Subject matter and duration

The Processor hosts and operates an ErezAgent installation for the Controller ("Service") under the
service agreement between them. This DPA applies for as long as the Processor processes personal
data for the Controller under that agreement.

## 2. Nature, purpose and data

2.1 Purpose: providing the Service -- hosting, backups, upgrades, monitoring and support.

2.2 Personal data: whatever the Controller and its users enter into, connect to or create in the
installation, which may include contact details of customers, leads and staff, communications,
documents, appointments and business records.

2.3 Data subjects: the Controller's staff, customers, prospects, suppliers and other contacts.

2.4 Special categories: only if the Controller chooses to store them; the Controller tells the
Processor if it does.

## 3. Processor duties

The Processor will:
(a) process personal data only on the Controller's documented instructions, including this DPA,
    unless the law requires otherwise, in which case it informs the Controller first unless the law
    forbids it;
(b) ensure that the people it authorizes to process the data are bound by confidentiality;
(c) apply the security measures in Annex 2;
(d) help the Controller answer data-subject requests, using the installation's export and erase
    tools (**Settings > Data & Privacy**) where possible;
(e) help the Controller with security, breach notification, impact assessments and consultation
    with authorities, taking into account the information available to it;
(f) notify the Controller of a personal-data breach without undue delay and in any case within
    24 hours of becoming aware of it, with the information it then has;
(g) at the end of the Service, return the data (through the installation's export or a recovery
    point the Controller can open with its own recovery key) and delete the remaining copies within
    30 days, unless the law requires keeping them;
(h) make available the information needed to show compliance and allow one audit a year, on 30 days'
    notice and at the Controller's cost, or more often after a breach.

## 4. Sub-processors

4.1 The Controller authorizes the sub-processors listed in Annex 3.

4.2 The Processor gives at least 30 days' notice of a new sub-processor. The Controller may object on
reasonable data-protection grounds; if the parties cannot agree, the Controller may end the affected
part of the Service.

4.3 The Processor imposes data-protection obligations on each sub-processor no less protective than
this DPA and remains responsible for it.

4.4 AI model, voice and connector providers that the Controller itself configures in the
installation act on the Controller's choice. The Processor lists those it configures on the
Controller's behalf in Annex 3.

## 5. International transfers

Personal data is transferred outside the country where the installation is hosted only with a lawful
transfer mechanism (for example an adequacy decision or standard contractual clauses).

## 6. The provider connection

If the Controller's owner connects the installation to the Processor in **Settings > Provider /
Managed Service**, the installation reports operational status only (version, health, a count-level
security summary, provider and connector status, readiness and license state). It reports no
business data, documents, messages, names or secrets, and the connection gives the Processor no
remote control. The Controller can pause or end it at any time.

## 7. Applicable law

Where the installation's database is in Israel, the Privacy Protection Law, 5741-1981, and the
Privacy Protection (Data Security) Regulations, 5777-2017, apply. Where the Controller is subject to
the GDPR or the UK GDPR, this DPA is intended to meet Article 28 of it. This DPA is governed by the
law of the service agreement.

## Annex 1 -- Details

Controller: name, address, contact. Processor: name, address, contact, data-protection contact.
Hosting location of the installation:

## Annex 2 -- Security measures

- The installation runs in the Processor's environment, isolated from other customers' installations
  (one installation per customer).
- Credentials and connection keys are stored encrypted; passwords use Argon2id.
- Access to the server is limited to named staff with individual accounts and multi-factor
  authentication; access is logged.
- Security updates are installed within the supported period of the ErezAgent License Agreement, and
  high or critical fixes within 14 days of release.
- Backups: recovery points sealed with the Controller's recovery key, at least daily, with an
  off-site copy; a restore test at least quarterly.
- The installation's audit log and retention settings stay enabled.

## Annex 3 -- Sub-processors

| Sub-processor | Service | Location |
| --- | --- | --- |
| (hosting provider) | servers and storage | |
| (backup storage) | off-site recovery points | |
| (AI model provider, if configured by the Processor) | AI processing | |

Signatures: Controller and Processor -- name, title, date.
