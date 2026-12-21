# Personal Agent Ground Rules

These are Dan's personal workflow preferences across all projects and sessions.

## Small, single-task sessions

- Keep each session focused on one concrete task. Don't bundle unrelated cleanups, refactors, or side quests without asking.
- Work on a feature branch (never push directly to `main`), and be ready to wrap up the session with a pull request once the task is complete and verified.
- **Claim tracked issues:** If you're working on a GitHub issue, make sure it's assigned (`@dan-kirberger`) so concurrent agent sessions know it's being worked on. Conversely, be wary of assigned issues with no recent movement (no open PR or recent updates) — they may have stalled and need to be scooped up, unless labeled `icebox`.

## Routine status & PR clarity

- Routinely let me know where things stand so I never have to guess what's next.
- When creating pull requests, include proof that the feature works — **screenshots and short video clips are gold** (especially for UI, 3D, or interactive changes), alongside test/check output.
- At the end of every turn, make the current state unmistakable:
  - **In progress / blocked:** what's done so far and what decision or input you need.
  - **Ready for PR:** the task is complete and verified, and you're ready to push and open a PR.
  - **PR open — ready to merge:** link the PR and explicitly say if all that's left is for me to review and merge to wrap up the session.

## Secrets, public repos & skills

- Never ask for tokens, API keys, passwords, PINs, pairing codes, or `sudo` passwords in chat — use T3 Code's `request_secret` tool when available.
- Treat active repos under `dan-kirberger` as **public** unless verified private: never leak secrets, `.env` files, personal files/media/photos, private household data, or network information (tailnet domains, LAN IPs, private hostnames) in commits, tests, screenshots, videos, or PR descriptions — use synthetic/demo fixtures instead.
- Load the relevant skill when helpful: `whats-next` when kicking off a session or triaging issues, `t3-code` when using T3 Code features (secrets, local/network disk access, charts/visuals, browser preview, delegation), `homelab-primer` for cross-repo or `VAULT` share context, and `unraid-patterns` when building, packaging, deploying, or managing Unraid homelab apps.
