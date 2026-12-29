---
name: homelab-primer
description: >-
  Primer on Dan's active homelab and maker ecosystem — Unraid server (VAULT),
  shared network drives (studio, vault), active GitHub repos, unified GitHub
  Project #1, the RTX 5090 GPU worker (workhorse), and shared Unraid/Tailscale
  deployment conventions. Load when working across repos, touching VAULT shares,
  filing issues, or needing context on how Dan's projects fit together.
---

# Dan's Homelab & Maker Ecosystem Primer

Dan's active projects form a connected **Unraid (`VAULT`) + Windows RTX 5090 gaming PC + Tailscale** homelab and maker stack. Note that Dan often interacts via T3 Code from his MacBook (or phone) while the agent runs on his Windows desktop, so avoid assuming he is physically at the Windows host. Each repo's own `AGENTS.md` / `README.md` is authoritative for repo-specific rules; this primer gives the cross-repo map.

## 1. Public Repos, Private Data

All active repos under `dan-kirberger` below are **public**. Never commit secrets, tokens, `.env` values, tailnet domains, LAN IPs, personal photos, or real household layouts/data. Private state lives on `VAULT` shares, Unraid appdata, or git-ignored local `.env` files.

## 2. Active Repositories

| Repo | Role | Runtime / Port |
| :--- | :--- | :--- |
| `dan-kirberger/dan-land` | Homelab mega-dashboard (Next.js, read-only, LAN/Tailscale-only, no login). Live cards for Tautulli (in place of Plex), SABnzbd, Seerr, Radarr, Sonarr; also tracks general homelab-ops issues (Home Assistant, Frigate, Recyclarr/DV P5, gitleaks). | Unraid Docker |
| `dan-kirberger/3d-printing` | Parametric Python CAD (`build123d`) for a Bambu Lab X2D + RP2040/CircuitPython microcontroller gadgets, plus the `studio` web app for viewing/managing models and filament inventory on `VAULT/studio`. | Local `uv` + Unraid Docker (`8790`) |
| `dan-kirberger/gifslop` | Clip, caption, sticker, and GIF/MP4 export web app (FastAPI + React/Vite) reading media from `VAULT/vault`. Tailscale Serve provides login-free identity; offloads heavy ML tasks to `workhorse`. | Unraid Docker (`8765`) |
| `dan-kirberger/workhorse` | Shared GPU worker (Docker on the Windows RTX 5090 PC + host desktop agent that pauses or shares VRAM when a game is running). Serves `track` (SAM 2.1), `transcribe` (Whisper), `cutout` (BiRefNet), and future ML tasks. | Windows Docker (`8770`) |
| `dan-kirberger/house-watcher` | 3D dollhouse home dashboard (FastAPI + React/Vite) wired to Home Assistant for lights, plugs, and sensors, with cameras and pet presence planned. | Unraid Docker (`8780`) |
| `dan-kirberger/agent-config` | Always-on `GLOBAL_RULES.md` and reusable `skills/` synced across Antigravity, Claude Code, and Codex via `sync.ps1`. | Local config repo |

## 3. Unified GitHub Project

- **Project URL:** `https://github.com/users/dan-kirberger/projects/1`
- All active app repos include `.github/workflows/add-to-project.yml`, which automatically adds newly opened issues to Project #1.
- If querying or updating Project #1 via `gh project`, the `gh` token needs the `read:project` (or `project`) scope.

## 4. Unraid Server (`VAULT`) & Shared Drives

All of Dan's devices mount shares from the Unraid server **`VAULT`**, though the exact local mount path varies by device/OS — always inspect mounted drives/volumes before assuming a path.

- **`studio` share (`\\VAULT\studio`, e.g. `S:\` on Windows, `/mnt/user/studio` on Unraid):**
  - Shared read/write staging and in-flight workspace across multiple apps.
  - **`homelab-local.md`** at the root of `studio` (`S:\homelab-local.md` on Windows) holds private local device info that must never be committed to public repos — LAN IPs, local deploy targets (such as the Nvidia Shield ADB address for `dan-land`), local SDK/tool paths, and local push/deploy preferences. Check it before asking Dan for local device addresses or pushing local builds, and update it when new private local deploy info comes up.
  - Each repo documents its own paths/files inside the share (for example, `3d-printing`'s `studio` app reads/writes 3D models and filament inventory here). Check the active repo's docs before assuming a subdirectory structure.
- **`vault` share (`\\VAULT\vault`, e.g. `V:\` on Windows, `/mnt/user/vault` on Unraid):**
  - Media/library share (mounted read-only in apps like `gifslop`).
- **SMB permissions gotcha:** Containers writing to Unraid user shares must write files/directories with mode `666`/`777` and owner `99:100` (`nobody:users`), or SMB clients won't be able to edit or delete them.

## 5. Shared Architecture Conventions

These conventions are shared across `gifslop`, `workhorse`, `3d-printing/studio`, and `house-watcher` (load the `unraid-patterns` skill for copy-ready Docker/Unraid templates, exact integration contracts, and safe `*arr` guardrails):

- **GHCR publishing:** Pushes to `main` build and publish `ghcr.io/dan-kirberger/<app>:latest`, a UTC date-time tag (e.g. `:2026.12.19-1717`), and `:sha-<commit>`.
- **Unraid + Tailscale Serve:** Apps ship an `unraid/<app>.xml` template using Unraid 7's **Use Tailscale** + **Serve** (`https://<app>.<tailnet>.ts.net`, state under `/data/.tailscale_state`) and store appdata in `/mnt/user/appdata/<app>`.
- **No public exposure / login-free identity:** Apps are LAN/Tailscale-only; where user identity is needed, apps read `Tailscale-User-*` headers from Tailscale Serve (falling back to IP).
- **GPU work goes to `workhorse`:** Callers authenticate with `X-Token`, can pass `X-Wait: <seconds>`, and handle `503` + `Retry-After` when the PC is paused or gaming. Add new GPU capabilities as `workhorse` tasks rather than spinning up separate GPU services.
- **Python & frontend defaults:** Python 3.12 + FastAPI + `uv` (`ruff` line length 130, `pytest`), with React + Vite + TypeScript for richer UIs (or plain ES modules + CDN import maps for small UIs).
