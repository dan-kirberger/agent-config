# Personal Skills

Add reusable, on-demand skills here using the standard `SKILL.md` layout:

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

Run `..\sync.ps1` from the repo root after adding a new skill so it is synced to Antigravity (`~/.gemini/config/skills/`), Claude Code (`~/.claude/skills/`), and Codex (`~/.agents/skills/`).
