# Third-Party Notices

ErezAgent includes or may integrate with third-party open-source components.
Each third-party component remains licensed under its own license.

Direct dependencies and their pinned versions are listed in:
- `frontend/package.json`, `installer/web_installer/frontend/package.json`, and
  `mobile/package.json` (npm packages)
- `backend/api/requirements.txt`, `backend/worker/requirements.txt`, and the other
  per-service `requirements.txt` files under `backend/`, plus
  `installer/web_installer/backend/requirements.txt` (Python packages)

Licenses below are taken from each package's own published metadata. For the
authoritative text, refer to the package itself.

## Notable direct dependencies

| Component | License |
|---|---|
| FastAPI, Pydantic, pydantic-settings, SQLAlchemy, Alembic, Redis client, ARQ, pgvector, slowapi, python-docx, python-pptx, openpyxl, pyotp, argon2-cffi, croniter, MCP SDK, PyYAML, Anthropic SDK, SQLGlot, PyMySQL, mssql-python with its mssql-python-rs runtime (Microsoft) | MIT |
| Starlette, Uvicorn, HTTPX, websockets, psutil, pypdf, ReportLab | BSD-3-Clause (ReportLab: BSD-style) |
| asyncpg, python-multipart, OpenAI SDK, Google GenAI SDK, OpenTelemetry, Playwright (Python), Bandit, prometheus-client, PyNaCl | Apache-2.0 |
| structlog | MIT OR Apache-2.0 |
| markdownify | MIT |
| detect-secrets, pip-audit | Apache-2.0 |
| matplotlib | Matplotlib license (PSF-based) |
| cryptography | Apache-2.0 OR BSD-3-Clause |
| psycopg (v3) | LGPL-3.0 (used unmodified as a library) |
| pywebpush | MPL-2.0 |
| asyncssh | EPL-2.0 OR GPL-2.0-or-later |
| Pillow | MIT-CMU |
| pypdfium2 (reads scanned PDF pages for Build My Business; bundles the PDFium library) | BSD-3-Clause and Apache-2.0, with the licenses of the bundled PDFium components shipped inside the package |
| defusedxml | PSF-2.0 |
| docker-socket-proxy (`tecnativa/docker-socket-proxy` container image, run unmodified as a separate container; bundles HAProxy) | Apache-2.0 (HAProxy: GPL-2.0 with an OpenSSL exception) |
| email-validator | Unlicense |
| React, React DOM, Vite, Tailwind CSS, Zustand, Recharts, Framer Motion, React Router, React Flow (`@xyflow/react`), Three.js, Sonner, clsx, tailwind-merge, dagre, react-markdown, remark-gfm, react-qr-code | MIT |
| Lucide React, dnspython (DNS TXT lookup for domain ownership proof) | ISC |
| Inter (variable font files bundled with the web application; copyright The Inter Project Authors) | SIL Open Font License 1.1 |
| JetBrains Mono (variable font files bundled with the web application; copyright The JetBrains Mono Project Authors) | SIL Open Font License 1.1 |
| Heebo (variable font, Hebrew subset, bundled with the web application; copyright The Heebo Project Authors) | SIL Open Font License 1.1 |
| Noto Sans Arabic (variable font, Arabic subset, bundled with the web application; static weights bundled with the phone app; copyright The Noto Project Authors) | SIL Open Font License 1.1 |
| TypeScript | Apache-2.0 |
| axe-core React integration (`@axe-core/react`, development/accessibility checks only) | MPL-2.0 |
| Expo SDK packages (`expo`, `expo-router`, `expo-notifications`, `expo-secure-store`, `expo-device`, `expo-constants`, `expo-linking`, `expo-status-bar`, `expo-splash-screen`, `expo-audio`, `expo-file-system`, `expo-localization`), React Native, React Native Async Storage, React Native Screens, React Native Safe Area Context, Babel core (mobile app) | MIT |
| Vitest, Testing Library, ESLint, jest-axe, jsdom, Jest, jest-expo (development and test tooling only) | MIT |
| pytest, anyio (backend test tooling only) | MIT |
| pytest-asyncio (backend test tooling only) | Apache-2.0 |

Licenses for markdownify, detect-secrets, pip-audit, matplotlib and pypdfium2 are as
classified on PyPI; the mobile app packages are as published on the npm registry.

The font files of Inter, JetBrains Mono, Heebo and Noto Sans Arabic are taken unmodified from the published `@fontsource-variable/inter`
5.3.0, `@fontsource-variable/jetbrains-mono` 5.3.0, `@fontsource-variable/heebo` 5.3.0 and `@fontsource-variable/noto-sans-arabic` 5.3.0 packages and are served by the
web application itself, so no page requests a font from another host. They ship with their license texts,
`OFL-Inter.txt`, `OFL-JetBrainsMono.txt`, `OFL-Heebo.txt` and `OFL-NotoSansArabic.txt`, next to them in `frontend/src/assets/fonts/`.

The phone app bundles the static Noto Sans Arabic weights (400, 500, 600 and 700) unmodified from the published
`@expo-google-fonts/noto-sans-arabic` 0.4.2 package, under the same SIL Open Font License 1.1. The document renderer
image installs Debian's `fonts-noto-core` package (Noto Sans Hebrew, Noto Sans Arabic and the other Noto faces, SIL Open
Font License 1.1, unmodified) so that documents in Hebrew and Arabic render with real glyphs.

## Third-party container images

The monitoring and proxy services run unmodified third-party images as separate containers. Each is
pinned in `docker-compose.yml` by tag and by index digest, so a pull always returns the image that was
reviewed. Grafana, Loki and Tempo are AGPL-3.0; ErezAgent does not modify or link them, and their
source is available from the upstream projects.

| Service | Image (tag) | License |
|---|---|---|
| grafana | `grafana/grafana:10.4.19` (latest patch release of the 10.4 line) | AGPL-3.0 |
| loki | `grafana/loki:2.9.17` (latest 2.9 patch release) | AGPL-3.0 |
| promtail | `grafana/promtail:2.9.17` (latest 2.9 patch release) | Apache-2.0 |
| tempo | `grafana/tempo:2.5.0` (no patch release of 2.5 exists) | AGPL-3.0 |
| prometheus | `prom/prometheus:v2.52.0` | Apache-2.0 |
| node_exporter | `prom/node-exporter:v1.8.0` | Apache-2.0 |
| cadvisor | `gcr.io/cadvisor/cadvisor:v0.49.1` (kept: newer releases need a containerd socket mount) | Apache-2.0 |
| caddy | `caddy:2.11.4-alpine` | Apache-2.0 |
| cloudflared (optional profile) | `cloudflare/cloudflared:2024.10.1` (kept, pinned by digest) | Apache-2.0 |
| docker-socket-proxy | `tecnativa/docker-socket-proxy:v0.5.0` | see the table above |

The database and cache services, and the two containers of one optional browser-automation service, also run unmodified
third-party images as separate containers.

| Service | Image (tag) | License |
|---|---|---|
| postgres | `pgvector/pgvector:0.8.6-pg16` (PostgreSQL 16 with the pgvector extension) | PostgreSQL License |
| redis | `redis:7.4-alpine` | RSALv2 or SSPLv1 (Redis 7.4) |
| playwright-mcp-browser (optional `mcp` profile) | `mcr.microsoft.com/playwright/mcp:v0.0.83` (`@playwright/mcp` with Chromium) | Apache-2.0 |
| playwright-mcp (optional `mcp` profile; the small access front of the browser service) | `python:3.12.14-slim` | Python Software Foundation License |

The ErezAgent images are built on these base images: `python:3.12.14-slim` (Python Software Foundation
License), `node:24.24.0-alpine` (MIT) and `nginx:1.31.6-alpine` (BSD-2-Clause) for the web frontend,
`docker:27.5.1-cli` and `docker/buildx-bin:0.19.3` (Apache-2.0) for the sandbox executor, and, for the
sandbox utility images, `eclipse-temurin:17.0.20_8-jdk-jammy` (GPL-2.0 with the Classpath Exception) and
`mcr.microsoft.com/playwright/python:v1.62.0-jammy` (Apache-2.0). Operating-system packages inside
these images carry their own licenses.

## Software the installers set up on the customer's computer

The installers do not bundle the following software; when the customer agrees to the installer's plan they download it
unmodified from its publisher and install it, and each stays under its own license:

- **Windows (since v4.119.0):** the Windows Subsystem for Linux (Microsoft, turned on and updated through `wsl.exe`), and a
  dedicated WSL distribution created from Microsoft's published **Ubuntu 24.04** image (Canonical; Ubuntu is a collection of
  packages, each under its own license, mostly GPL, LGPL, MIT, BSD and Apache-2.0).
- **Inside that distribution, and on Linux when the customer asks for it (`install.sh --install-docker`):** Docker Engine
  (`docker-ce`, `docker-ce-cli`), containerd, the Docker Buildx plugin and the Docker Compose plugin, from Docker's official
  package repository after its signing key is checked (Apache-2.0).

Docker Desktop is not installed by any installer; a customer who uses it does so under Docker's own terms.

## Copyleft-family components

The following direct dependencies are licensed under LGPL, MPL, or EPL/GPL-family
terms. Each is used unmodified, as a separately installed library (installed from
its package registry at build time; ErezAgent does not vendor, patch, or fork it).

| Package | License | Upstream source | License text |
|---|---|---|---|
| psycopg (v3) | LGPL-3.0 | https://github.com/psycopg/psycopg | https://github.com/psycopg/psycopg/blob/master/LICENSE.txt |
| pywebpush | MPL-2.0 | https://github.com/web-push-libs/pywebpush | https://www.mozilla.org/MPL/2.0/ |
| asyncssh | EPL-2.0 OR GPL-2.0-or-later | https://github.com/ronf/asyncssh | https://www.eclipse.org/legal/epl-2.0/ |
| @axe-core/react (development only; not part of the production frontend build) | MPL-2.0 | https://github.com/dequelabs/axe-core-npm | https://www.mozilla.org/MPL/2.0/ |
| axe-core (accessibility engine, fetched unmodified by the sandbox accessibility utility image; also pulled in by jest-axe for tests) | MPL-2.0 | https://github.com/dequelabs/axe-core | https://www.mozilla.org/MPL/2.0/ |

## Content

Earlier versions included Israel-market skill text from the Skills IL collection, which is
still present in the installation's database upgrade history. It is used under the MIT License:

Copyright (c) 2026 Skills IL (Yootech)

Permission is hereby granted, free of charge, to any person obtaining a copy of this software
and associated documentation files (the "Software"), to deal in the Software without
restriction, including without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or
substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING
BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

The inclusion of open-source components in this software does not grant any
rights to the ErezAgent source code, architecture, agents, or workflows beyond
those explicitly stated in the ErezAgent LICENSE file.
