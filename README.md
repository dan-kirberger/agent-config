# agent-config

Personal agent ground rules and reusable skills synced across all local T3 Code providers.

## Layout

- `GLOBAL_RULES.md` — always-on personal instructions loaded in every session.
- `skills/` — optional on-demand skills (`skills/<name>/SKILL.md`).
- `sync.ps1` — links (or copies, if Windows symlinks are disabled) `GLOBAL_RULES.md` and `skills/*` to every provider's user-level config path:
  - **Antigravity (Gemini):** `~/.gemini/GEMINI.md` and `~/.gemini/config/skills/`
  - **Claude Code:** `~/.claude/CLAUDE.md` and `~/.claude/skills/`
  - **Codex:** `~/.codex/AGENTS.md` and `~/.agents/skills/`

## Usage

After editing `GLOBAL_RULES.md` or adding a skill, run:

```powershell
.\sync.ps1
```

## Publishing to GitHub

Once you create an empty repo at `https://github.com/dan-kirberger/agent-config` (private or public):

```powershell
git remote add origin https://github.com/dan-kirberger/agent-config.git
git push -u origin main
```
