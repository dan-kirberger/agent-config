# agent-config

Personal agent ground rules and reusable skills synced across all local T3 Code providers.

## Layout

- `GLOBAL_RULES.md` — always-on personal instructions loaded in every session.
- `skills/` — optional on-demand skills (`skills/<name>/SKILL.md`):
  - `t3-code` — T3 Code habits & tips (`request_secret`, local/network disk access, inline HTML previews, browser tools, delegation, Windows shell gotchas).
  - `homelab-primer` — active repos, Unraid (`VAULT`) shares (`studio`, `vault`), `workhorse` GPU worker, GitHub Project #1, and shared deployment conventions.
  - `unraid-patterns` — blueprint and guardrails for Unraid-hosted homelab apps (Python/FastAPI/`uv` stack, Docker + GHCR, Unraid 7 Tailscale Serve template, port registry, SMB permissions, `workhorse`/Tailscale contracts, gitleaks, and safe `*arr` changes).
  - `whats-next` — session-kickoff triage across Project #1, repo issues/PRs (stale assigned vs `icebox`), and repo docs, plus standard GitHub labels.
- `sync.ps1` — links (or copies, if Windows symlinks are disabled) `GLOBAL_RULES.md` and `skills/*` to every provider's user-level config path:
  - **Antigravity (Gemini):** `~/.gemini/GEMINI.md` and `~/.gemini/config/skills/`
  - **Claude Code:** `~/.claude/CLAUDE.md` and `~/.claude/skills/`
  - **Codex:** `~/.codex/AGENTS.md` and `~/.agents/skills/`

## Usage

After editing `GLOBAL_RULES.md` or adding/updating a skill (and merging to `main`), run `sync.ps1` from your persistent main checkout — **not** from a temporary worktree, so junctions/symlinks don't point into a folder that gets removed:

```powershell
.\sync.ps1
```

### Secret scanning (gitleaks)

This repo uses a tracked Git pre-commit hook (`.githooks/pre-commit`) to block accidental secret commits on Windows, macOS, and Linux, plus a CI check (`.github/workflows/gitleaks.yml`).

- Install `gitleaks`: `winget install Gitleaks.Gitleaks` (Windows), `brew install gitleaks` (macOS), or from [gitleaks releases](https://github.com/gitleaks/gitleaks/releases) (Linux).
- Enable hooks once per clone: `git config core.hooksPath .githooks`.
- Emergency bypass: `SKIP_GITLEAKS=1 git commit ...`.
