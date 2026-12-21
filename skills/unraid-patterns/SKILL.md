---
name: unraid-patterns
description: >-
  Reusable blueprint and guardrails for building, packaging, deploying, and
  safely managing Dan's Unraid-hosted homelab apps — Python 3.12 + FastAPI + uv
  app stack, React/Vite vs CDN UIs, tools/ui-check.mjs, multi-stage Docker +
  GHCR publishing, Unraid 7 Tailscale Serve XML template, LAN port registry,
  SMB share permissions (99:100, 666/777), Tailscale identity & workhorse GPU
  contracts, public-vs-private boundaries + gitleaks, and safe Unraid/*arr
  change protocols. Load when creating or updating a homelab app, Docker/CI
  workflow, Unraid XML template, workhorse client, or Unraid/*arr tooling.
---

# Unraid & Homelab Shared Patterns

Canonical conventions shared across `gifslop`, `workhorse`, `3d-printing/studio`, `house-watcher`, and `dan-land`. For the cross-repo map, `VAULT` shares, and GitHub Project #1 overview, load `homelab-primer`.

## 1. Repo Layout & App Stack Defaults

### Repo & Agent Docs
- **`AGENTS.md` + `CLAUDE.md`:** Developer workflow, layout, commands, design rules, gotchas, and don'ts live in `AGENTS.md`. `CLAUDE.md` contains only `@AGENTS.md`.
- **`README.md`:** User-facing (what it does, how to use, Unraid/Docker deploy, config).
- **Handoff doc (`PLAN.md` or `docs/projects/`):** *Start here* (state, next steps, what works), Open questions, Decisions, Lessons — read first, update last. Tag claims with how you know: **verified on Unraid** / **checked locally** / **assumed**.

### Backend (Python Default)
- **Runtime:** Python 3.12 + FastAPI + `uvicorn`, managed with `uv` (`uv sync --locked` in CI and Docker).
- **Settings (`config.py`):** Read `<APP>_*` env vars inside a `load()` function returning a frozen `Settings` dataclass — **never at import time**, so tests construct isolated `Settings` without `conftest.py` env hacks.
- **App factory (`main.py`):** Expose `create_app(settings: Settings | None = None) -> FastAPI` and run via:
  ```sh
  uvicorn <pkg>.main:create_app --factory --host 0.0.0.0 --port 8000
  ```
- **Lint & tests (`pyproject.toml`):**
  - `ruff`: `line-length = 130`, `target-version = "py312"`, `select = ["E", "F", "W", "I", "B", "UP"]`, `ignore = ["E501", "B904"]`.
  - `pytest` + `httpx` with FastAPI `TestClient`.
- **Exception (Node/Next.js):** `dan-land` uses Next.js (App Router, `output: "standalone"`, `node:24-alpine`, port `3000`, `linux/amd64`). Keep npm scripts cross-platform (Windows dev, Linux deploy).

### Frontend & UX
- **Stateful UI:** React + Vite + TypeScript + `vitest`; Vite dev server proxies `/api` to Python; production `web/dist` is built into the single Docker image. Extract pure logic into unit-tested modules (`layers.ts`, `geometry.ts`).
- **Small / utility UI:** Plain ES modules + CDN import maps (e.g. `three.js`), no build step (`studio`, `workhorse` status page).
- **UX habits:**
  - Keep navigable view state in the URL hash so refresh and shared links land in the same place.
  - Design to be **judged blind** — visible labels and status explain themselves.
  - Write errors and refusals as plain sentences safe to display as-is.
  - Close enough first, then make correction easy.

### Headless UI Verification (`tools/ui-check.mjs`)
- Dependency-free Node 22+ script driving headless Chrome/Edge over CDP with a throwaway temp profile (flags: `--url`, `--size`, `--storage`, `--click`, `--click-at`, `--drag`, `--wheel`, `--wait-for`/`--wait-gone`, `--eval`, `--shot`; include `--enable-unsafe-swiftshader --use-angle=swiftshader` for WebGL scenes).
- Reference: `house-watcher/tools/ui-check.mjs` (extends `gifslop`'s copy with `--click-at`, `--storage`, and software WebGL).
- Always **open and inspect** the saved screenshot yourself — never assume it rendered properly.
- Test phone layouts at **520 px** wide (headless Chrome's minimum width is ~500 px).

### Windows Dev & CI Housekeeping
- `.gitattributes`: `* text=auto eol=lf` and `*.ps1 text eol=crlf`.
- On Windows, run `uv run python` (never bare `python`) and use Git Bash for `.sh` scripts.
- CI runs the exact lint/typecheck/test/build commands documented in `AGENTS.md`, with `concurrency` canceling superseded PR runs; enable monthly Dependabot for `github-actions`, `uv`, and `npm`.

---

## 2. Docker & GHCR Conventions

### Multi-Stage `Dockerfile` Skeleton (Python + React/Vite)
```dockerfile
# Replace myapp / MYAPP with your package name and env var prefix.
FROM node:22-bookworm-slim AS web
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ ./
RUN npm run build

FROM python:3.12-slim-bookworm
COPY --from=ghcr.io/astral-sh/uv:0.10.2 /uv /bin/uv
ENV UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never
WORKDIR /app/server
COPY server/pyproject.toml server/uv.lock ./
RUN uv sync --locked --no-dev --no-install-project
COPY server/ ./
RUN uv sync --locked --no-dev --no-editable
COPY --from=web /web/dist /app/web

ENV PATH=/opt/venv/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    MYAPP_DATA_DIR=/data \
    MYAPP_WEB_DIST=/app/web
# Keep build identity args last so they don't bust dependency layers.
ARG MYAPP_VERSION=dev
ARG MYAPP_COMMIT=
ENV MYAPP_VERSION=${MYAPP_VERSION} \
    MYAPP_COMMIT=${MYAPP_COMMIT}

VOLUME /data
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/api/info', timeout=4)"
CMD ["uvicorn", "myapp.main:create_app", "--factory", "--host", "0.0.0.0", "--port", "8000"]
```

- **Build identity:** Bake `<APP>_VERSION` (UTC date-time) and `<APP>_COMMIT` into the image and expose them via `/api/info`. Optionally record the last seen version in `/data/version.json` to display "updated from X → Y" (`gifslop/server/gifslop/version.py`).
- **Never bake runtime env vars or secrets into the image.** Ship a `compose.yaml` (reading `.env`, documented in `.env.example`) alongside the Unraid template.

### GHCR Publishing Workflow
- Build on PRs and pushes; publish on `main` pushes and `workflow_dispatch` using `GITHUB_TOKEN` (`permissions: { contents: read, packages: write }`).
- Publish `ghcr.io/dan-kirberger/<app>` with three tags:
  - `:latest` (default branch)
  - UTC date-time tag: `$(date -u +%Y.%m.%d-%H%M)` (e.g. `:2026.12.20-1730`, also passed as `<APP>_VERSION`)
  - `:sha-<short-commit>` (`type=sha`)
- Use `cache-from: type=gha` / `cache-to: type=gha,mode=max` for standard images; for huge CUDA images exceeding the 10 GB GHA cache (`workhorse`), free runner disk space first and use `type=registry,ref=ghcr.io/${{ github.repository }}:buildcache`.
- **First-push gotcha:** GHCR creates new packages as **private**; flip the package visibility to **public** once in GitHub package settings so Unraid pulls without credentials.

---

## 3. Unraid 7 Deployment, Template & Permissions

### LAN Port Registry
Pick an unused port in the `87xx` range when adding a new app and update this table:

| Port | App | Host / Container Port |
| :--- | :--- | :--- |
| `3000` | `dan-land` | Unraid Docker (`3000`) |
| `8765` | `gifslop` | Unraid Docker (`8000`) |
| `8770` | `workhorse` | Windows RTX 5090 Docker (`8770`) |
| `8780` | `house-watcher` | Unraid Docker (`8000`) |
| `8790` | `3d-printing/studio` | Unraid Docker (`8000`) |

### Unraid 7 Template Skeleton (`unraid/<app>.xml`)
Install on Unraid with:
```sh
wget -O /boot/config/plugins/dockerMan/templates-user/my-<app>.xml \
  https://raw.githubusercontent.com/dan-kirberger/<repo>/main/unraid/<app>.xml
```
Then in Unraid UI: **Docker → Add Container → Template: `<app>`**.

```xml
<?xml version="1.0"?>
<!-- Replace myapp / MYAPP / my-repo with your app, env prefix, and repo name. -->
<Container version="2">
  <Name>myapp</Name>
  <Repository>ghcr.io/dan-kirberger/myapp:latest</Repository>
  <Registry>https://github.com/dan-kirberger/my-repo/pkgs/container/myapp</Registry>
  <Network>bridge</Network>
  <Shell>bash</Shell>
  <Privileged>false</Privileged>
  <Support>https://github.com/dan-kirberger/my-repo/issues</Support>
  <Project>https://github.com/dan-kirberger/my-repo</Project>
  <Overview>Short description of what the app does.</Overview>
  <Category>Tools:</Category>
  <WebUI>http://[IP]:[PORT:8000]/</WebUI>
  <TemplateURL>https://raw.githubusercontent.com/dan-kirberger/my-repo/main/unraid/myapp.xml</TemplateURL>
  <Icon>https://raw.githubusercontent.com/dan-kirberger/my-repo/main/unraid/icon.png</Icon>
  <ExtraParams/>
  <PostArgs/>
  <!-- Unraid 7 "Use Tailscale" + Serve -> https://myapp.<tailnet>.ts.net
       Requires MagicDNS + HTTPS certificates enabled on the tailnet. -->
  <TailscaleEnabled>true</TailscaleEnabled>
  <TailscaleHostname>myapp</TailscaleHostname>
  <TailscaleIsExitNode>false</TailscaleIsExitNode>
  <TailscaleSSH>false</TailscaleSSH>
  <TailscaleUserspaceNetworking>true</TailscaleUserspaceNetworking>
  <TailscaleLANAccess>false</TailscaleLANAccess>
  <TailscaleServe>serve</TailscaleServe>
  <TailscaleServePort>8000</TailscaleServePort>
  <TailscaleWebUI>https://[hostname][magicdns]/</TailscaleWebUI>
  <TailscaleStateDir>/data/.tailscale_state</TailscaleStateDir>
  <Config Name="App data" Target="/data" Default="/mnt/user/appdata/myapp" Mode="rw" Description="App state and Tailscale state." Type="Path" Display="always" Required="true" Mask="false">/mnt/user/appdata/myapp</Config>
  <Config Name="Web UI port" Target="8000" Default="8795" Mode="tcp" Description="Plain HTTP on LAN; Tailscale HTTPS does not require it." Type="Port" Display="always" Required="false" Mask="false">8795</Config>
  <Config Name="API Token" Target="MYAPP_TOKEN" Default="" Mode="" Description="Optional integration secret." Type="Variable" Display="always" Required="false" Mask="true"/>
  <Config Name="Timezone" Target="TZ" Default="America/Chicago" Mode="" Description="For log and export timestamps." Type="Variable" Display="advanced" Required="false" Mask="false">America/Chicago</Config>
</Container>
```

- **State & mounts:** Always mount `/data` → `/mnt/user/appdata/<app>` (holds app state + `/data/.tailscale_state`). Mount media shares read-only (`Mode="ro"`) unless writing is required. Mark secret variables `Mask="true"`.
- **Reaching other Unraid services:** Configure base URLs via env vars, never hardcode. In production on Unraid, prefer container names on a shared custom Docker network (`http://radarr:7878`) or the Unraid LAN host address — never `localhost` inside a container. During local dev on a workstation, point those same env vars at the Unraid host's Tailscale URL.

### SMB Share Permissions (`99:100`, `666`/`777`)
When a container writes to an Unraid user share (`/mnt/user/...`), files created as `root` with default `umask` cannot be edited or deleted over SMB. Set permissions and ownership (`nobody:users` = `99:100`) on every created file/directory (`studio/library.py` pattern):

```python
import os
from pathlib import Path

OWNER = (int(os.environ.get("MYAPP_UID", "99")), int(os.environ.get("MYAPP_GID", "100")))

def give_to_share_owner(path: Path) -> None:
    try:
        os.chmod(path, 0o777 if path.is_dir() else 0o666)
    except OSError:
        pass
    if hasattr(os, "geteuid") and os.geteuid() == 0:
        try:
            os.chown(path, *OWNER)
        except OSError:
            pass
```

---

## 4. Identity & Integration Contracts

### Login-Free Tailscale Identity (`who()`)
Apps are LAN/Tailscale-only — never expose them publicly and don't add login systems unless Dan explicitly asks.
- **Simple tier (`house-watcher`, `studio`):** Read `Tailscale-User-Login` and `Tailscale-User-Name` headers added by Tailscale Serve, falling back to `request.client.host`:
  ```python
  def who(request: Request) -> dict[str, str]:
      login = request.headers.get("tailscale-user-login") or ""
      ip = request.client.host if request.client else ""
      return {"login": login, "name": request.headers.get("tailscale-user-name") or login or ip, "ip": ip}
  ```
- **Rich tier (`gifslop/server/gifslop/who.py`):** Headers → Tailscale LocalAPI `whois` (`/var/run/tailscale/tailscaled.sock` or `tailscale whois --json` for `100.64.0.0/10` IPs, cached) → IP, plus optional user nickname overrides in `/data/users.json`.

### `workhorse` GPU Worker Contract
Add new GPU/ML tasks to `dan-kirberger/workhorse` rather than spinning up separate GPU containers.
- **Discovery (unauthenticated):** `GET /health` returns `ok`, `version`, `api`, `capabilities` (sorted task names), `state`, `paused`, `mode` (`pause`|`share`), `game`, `load`, `loaded`, `auth`.
- **Auth:** Send `X-Token: <token>` (or `Authorization: Bearer <token>`).
- **Waiting & backpressure:** Pass `X-Wait: <seconds>` if the caller can wait out a pause. When paused, gaming, or short on VRAM, `workhorse` returns HTTP `503` with a `Retry-After` header and JSON:
  ```json
  {"detail": "<readable message>", "busy": "paused|gaming|vram", "retry_after": 30}
  ```
  Surface `detail` cleanly to the user instead of a raw 503 error.

### Graceful Degradation
Optional remote services (`workhorse`, Home Assistant, etc.) must never block app startup. Start in a clear degraded/mock mode when unconfigured or unreachable, report live status on `/api/info` (or `/api/status`), and show an honest status chip in the UI.

---

## 5. Public-Repo vs Private-State Boundaries & Secret Scanning

### Three-Way Split
| Category | Where It Lives | Examples |
| :--- | :--- | :--- |
| **Code, tooling, skills, conventions** | Public repos (`dan-kirberger/*`) | App source, Dockerfiles, XML templates, `.env.example`, synthetic demo fixtures |
| **Private config & household state** | Private `homelab-state` repo, Unraid `/mnt/user/appdata/<app>`, `VAULT` shares | Sanitized service snapshots, Recyclarr YAML, `home.yaml`/house models, real photos/media |
| **Secrets** | **Never in git** (not even private repos) — stays on Unraid or git-ignored local `.env` | API keys, passwords, Tailscale keys, HA tokens, RTSP credentials |

Even sanitized config reveals LAN IPs, tailnet names, indexers, and paths — keep it out of public repos.

### Gitleaks Baseline (Every Repo)
- `.githooks/pre-commit`: Cross-platform POSIX `sh` hook locating `gitleaks` (PATH, WinGet, Scoop, Homebrew, `/usr/local/bin`) and running `gitleaks git --pre-commit --staged --redact --verbose --no-banner` (emergency bypass: `SKIP_GITLEAKS=1 git commit ...`).
- `.gitleaks.toml`: Extends default rules (`useDefault = true`) plus custom `tailscale-key` rule matching `tskey-(auth|api|client|ephemeral)-...` tokens.
- `.github/workflows/gitleaks.yml`: Runs `gitleaks/gitleaks-action@v3` on pushes to `main` and pull requests (`fetch-depth: 0`).
- Enable once per clone: `git config core.hooksPath .githooks`.

---

## 6. Safe Unraid & `*arr` Management Guardrails

- **Read-only dashboards:** Keep `dan-land` strictly read-only. Service/config mutations happen through on-demand CLI/skills, never web UI buttons.
- **Keep secrets on the box:** Prefer running `*arr` management tooling on Unraid so API keys are read in place from each app's `config.xml` in appdata without creating a second copy. Remember `*arr` API keys are full-power (no read-only scope).
- **Five-step change protocol (every write):**
  1. Trigger the app's built-in backup: `POST /api/v3/command {"name":"Backup"}`.
  2. Snapshot current settings (stripping sensitive fields) into `homelab-state`.
  3. Compute the change and show a dry-run diff.
  4. Apply only after explicit user confirmation.
  5. Snapshot again and commit so `git log` is the audit trail (rollback = re-apply prior snapshot or restore backup zip).
- **Hard guardrails:**
  - Enforce an endpoint allowlist (settings changes only). **Refuse movie/series `DELETE` and never pass `deleteFiles=true`.**
  - Verify Unraid safety nets before risky changes: `*arr` **Recycling Bin** enabled and **Appdata Backup** plugin scheduled with an off-array copy (**parity ≠ backup**).
  - Prefer **Recyclarr** (YAML in `homelab-state`, secrets via `!secret` / `!env_var`) for TRaSH Guides quality profiles and custom formats (such as rejecting Dolby Vision Profile 5 without HDR fallback).
