---
name: whats-next
description: >-
  Session kickoff and task-selection workflow ("what's next?"). Checks GitHub
  Project #1, the current repo's issues and open PRs (watching for stale
  assigned issues vs icebox), and local docs (README, PLAN, TODO, handoff docs)
  for untracked tasks, then recommends concrete next steps and applies standard
  GitHub labels and issue ownership. Load whenever starting a session, deciding
  what to work on next, or triaging/labeling GitHub issues.
---

# What's Next — Session Kickoff & Triage Workflow

Use this checklist whenever Dan starts a session with "what's next?" or asks to pick the next task in a repo.

## 1. Check Sources in Order

1. **GitHub Project #1 (cross-repo priorities)**
   - Check `https://github.com/users/dan-kirberger/projects/1` via `gh project item-list 1 --owner dan-kirberger` (on Windows, `gh` may be at `C:\Program Files\GitHub CLI\gh.exe`).
   - If the token lacks `read:project`, note that briefly and continue straight to step 2 without stalling.
2. **Current repo's open issues & open PRs**
   - Run `gh issue list --state open --limit 30` and `gh pr list --state open`.
   - **Read assignees carefully:** Because Dan's agents work on issues assigned to `@dan-kirberger`, every issue actively being worked on should have his name on it — **and** an assigned issue is not guaranteed to be active:
     - **Active / in flight:** Assigned + has an open PR, active branch, or recent comments/commits → don't collide with it.
     - **Stale / scoopable:** Assigned + **no recent movement** (no open PR, no recent commits/comments) and **no `icebox` label** → flag it explicitly as likely stalled and ready to scoop up (or ask if it should get `icebox`).
     - **Parked (`icebox`):** Skip unless Dan explicitly asks for it.
     - **Needs a decision (`idea` / `blocked` / `epic`):** Note separately from ready-to-build tasks (don't try to bite off an entire `epic` in one session).
3. **Basic repo docs (untracked work & drift)**
   - Skim the repo's top-level planning/handoff docs — e.g. `README.md`, `PLAN.md`, `TODO.md`, `MODELS.md`, `AGENTS.md`, `plan/`, or `docs/projects/` — to catch unchecked milestones, "next steps", or non-issue tasks that haven't been turned into GitHub issues yet.
   - Note any drift (e.g., something already done in code but still unchecked in docs, or a concrete doc task missing an issue).

## 2. Recommend Concrete Options

Present **2–4 ranked options** concisely:
- Group/label each as **Ready issue**, **Stale assigned (scoop up?)**, or **Doc-only / untracked task**.
- Briefly note why it's a good next pick (dependencies, impact, rough scope for a single session).
- Flag any `idea`/`blocked` items or stale issues worth labeling `icebox` as a quick one-liner, without turning triage into a side quest.

## 3. Claim & Start Cleanly

Once Dan picks a task:
- **Put a name on it:** Make sure the task has a GitHub issue (create one if it came from docs and Dan wants it tracked) and **assign it to `@dan-kirberger`** (`gh issue edit <n> --add-assignee @me`) so concurrent sessions/agents know someone owns it.
- **Apply standard labels** from the table below (create missing standard labels if needed).
- **Start on a fresh feature branch** (never commit directly to `main`).

## 4. Standard GitHub Labels

Standard label set across Dan's repos (in addition to repo-specific area labels such as `studio`, `print`, `dashboard`, `deploy`, `homelab`):

### Triage & Status
| Label | Meaning |
| :--- | :--- |
| `icebox` | Intentionally parked/paused. Skip in "what's next" triage and don't treat as stale even if assigned. |
| `idea` | Early concept or open question; needs a decision before implementation. |
| `blocked` | Waiting on hardware, another issue, manual setup, or an external dependency. |
| `epic` | High-level tracking issue broken into smaller child issues; pick a child task instead. |

### Work Type
| Label | Meaning |
| :--- | :--- |
| `bug` | Something is broken or regressed. |
| `enhancement` | New feature or user-facing improvement. |
| `documentation` | Docs, READMEs, plans, or agent instructions. |
| `chore` | Maintenance, refactors, tooling, or CI housekeeping (repos may also use `ci` / `dependencies`). |
