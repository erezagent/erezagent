# ErezAgent -- Security and Vulnerability Reporting

**Last updated: 2026-12-27**

This page explains how to report a security problem in ErezAgent, what happens next, and
which versions receive security updates.

## 1. How to report

Write to **security@erezagent.com**. Please include:

- the ErezAgent version (Settings -> System Health shows it) and how it is installed
  (Windows, Linux, Kubernetes);
- what the problem is and what someone could do with it;
- the steps to reproduce it, and any proof-of-concept code or screenshots;
- whether you want to be credited, and under which name.

Please do not include personal data or business data from a real installation. If you need
to send something sensitive, say so in your first message and we will agree a way to send it.

## 2. What happens next

- We confirm that we received your report within 3 business days.
- We tell you whether we could reproduce the problem and how serious we consider it.
- For a problem rated high or critical, we publish a fixed release within 30 days of
  confirming it. We tell you before it is published.
- We announce security fixes in the change log and in the customer portal. With your
  permission, we credit you there.

Please give us reasonable time to fix the problem before you tell anyone else about it.

## 3. Good-faith research

We will not take legal action against research that is done in good faith and follows this
page: you test only installations you own or are allowed to test, you do not access, change
or delete other people's data, you do not disrupt a service, and you report what you find to
us promptly. Do not test `erezagent.com`, `license.erezagent.com` or
`downloads.erezagent.com` with automated scanners or with attacks that affect their
availability; report what you notice instead.

## 4. Supported versions

A supported version is the latest release and any release published in the previous 90 days.
Every active license includes upgrades to the latest release at no extra charge, so the way
to receive a security fix is to upgrade. An installation without an active license receives
no updates. The License Agreement (Section 12) sets out the same commitment.

## 5. What is in scope

- The ErezAgent software: the web application, the server, the workers, the installers,
  the phone app and the Docker images we publish.
- The customer portal and the license server at `license.erezagent.com`.

Problems in a service you connect (an AI provider, Google, Meta, HeyGen and similar) should go
to that service. Problems in a deployment's own configuration (for example a server that is
open to the internet without the protections the deployment guide describes) are the
operator's to fix, but we are glad to hear about anything the software could do better.
