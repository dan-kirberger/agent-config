# Personal Skills

Reusable, on-demand skills loaded by progressive disclosure when relevant:

- `t3-code` — T3 Code workflow reminders (`request_secret`, local/network disk access, inline visuals, browser preview, delegation, Windows shell gotchas).
- `homelab-primer` — overview of Dan's active repos, Unraid (`VAULT`) shares (`studio`, `vault`), `workhorse` GPU worker, GitHub Project #1, and shared conventions.
- `unraid-patterns` — reusable blueprint and guardrails for building, packaging, deploying, and safely managing Unraid-hosted homelab apps.
- `whats-next` — session-kickoff decision process (Project #1 → repo issues/PRs → docs), issue ownership & stale-issue checks, and standard GitHub labels.

## Adding a Skill

Use the standard `SKILL.md` layout:

```text
skills/
└── my-skill/
    └── SKILL.md
```

Each `SKILL.md` should start with YAML frontmatter:

```markdown
---
name: my-skill
description: Explain what this skill does and when an agent should load it.
---
```

Run `.\sync.ps1` from your main repo checkout root after adding or updating a skill so it is synced to Antigravity (`~/.gemini/config/skills/`), Claude Code (`~/.claude/skills/`), and Codex (`~/.agents/skills/`).
