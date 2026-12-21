---
name: t3-code
description: >-
  Practical tips and habits for working inside T3 Code — private secret box
  (request_secret), local and network share access, inline HTML charts/previews,
  shared browser automation, multi-device handoff, and subagent delegation. Load
  when a task needs secrets/tokens/sudo, local or network disk access, visuals,
  browser work, cross-device actions, or guidance on T3 Code features.
---

# T3 Code Workflow & Tips

You are running inside **T3 Code** on the user's machine (or a linked remote environment). Use T3 Code's built-in tools instead of falling back to chat workarounds.

> Note: Many T3 tools are deferred — call `tool_search` to load their schema, then `tool_call` to invoke them.

## 1. Secrets & Credentials (`request_secret`)

- **Never ask the user to paste a secret in chat.** For any login, API key, token, PIN, pairing code, or `sudo` password only the user can supply, call `request_secret` so it goes through T3 Code's private secret box.
- **Check existing access first:** Don't prompt for secrets you already have locally (e.g., an already-authenticated `gh` keyring session or an existing `.env` file).
- **`sudo` pattern (Linux/macOS):** If `sudo -n <cmd>` needs a password, request it with `delivery: "file"` and pass it via stdin: `sudo -S -p '' <cmd> < "$file"`.

## 2. Remote Client vs Host Machine & Disk Access

- **User's device ≠ agent's host:** Dan frequently uses T3 Code from his MacBook (or phone) while the agent runs on his Windows desktop. Never assume he is sitting at the host machine — don't tell him to open `localhost` on the desktop or run Windows-only commands unless he's at that box; prefer Tailscale/LAN URLs or handle host actions yourself.
- **Inspect locally:** You have direct access to the host filesystem and mounted network shares — verify files and paths directly instead of guessing.
- **Don't hardcode OS-specific share mounts:** Network shares from Unraid (`VAULT`) are mounted on all of Dan's devices, but the mount path varies by device (e.g. `\\VAULT\studio` → `S:\` on Windows; macOS/Linux paths differ). Discover the active mount on the current host first (`Get-PSDrive -PSProvider FileSystem` on Windows, `/Volumes` or `/mnt` on macOS/Linux).
- **Clickable file links:** Always link files you cite or create using clickable absolute paths so the user can open them directly in T3 Code's file viewer.
- **Worktrees are temporary:** When working in a T3 worktree, never point persistent symlinks, junctions, scheduled tasks, or install scripts at the worktree path. Merge to `main` first, then run sync/install scripts (like `.\sync.ps1`) from the persistent main checkout.

## 3. Visuals, Charts & Browser Preview

- **Charts & interactive visuals:** When showing trends, comparisons, or any visual in-chat, pass inline HTML or an HTML file path to `html_preview`, then `html_render`. Don't spin up an ad-hoc local web server for it.
- **Shareable images:** Only save a `.png` file (and link its path) when the user explicitly wants an image to post, send, or use outside T3 Code.
- **Shared browser (`preview_*`):** Use `preview_status` → `preview_open` only when the current request asks for browser work or names a page/tab — never unasked just to inspect your own edits. Close tabs you opened before replying unless the user is using them.

## 4. Delegation, Threads & Linked Devices

- **Subagents vs `delegate_task`:** Use native subagents when staying on your current provider/model with default settings. Use `delegate_task` (after calling `orchestrator_capabilities` once per thread) for another provider's model, custom options, background execution, or an isolated checkout (`isolation: "worktree"`).
- **Top-level threads:** Only create new top-level threads (`t3_thread_launch` / `create_threads`) when the user explicitly asks for a new thread. Always cite threads by their verbatim `link`.
- **Other machines:** Use `t3_environment_links` to see linked machines and `t3_thread_handoff` to move the current thread there. If unlinked, call `t3_environment_link` with a hint — never exchange pairing codes in chat.
- **MCP servers:** Add or update T3 Code MCP servers via `t3_mcp_server_update`, not by hand-editing `settings.json`.

## 5. Windows Shell Gotchas

- **PowerShell 5.1:** Subshells on Windows default to Windows PowerShell 5.1. Don't use `&&` or `||` — chain with `;` and check `$LASTEXITCODE` / `$?`, and use PowerShell cmdlets instead of assuming POSIX flags.
- **GitHub CLI (`gh`):** If `gh` isn't on the subshell `PATH`, check `C:\Program Files\GitHub CLI\gh.exe`.
- **Python projects:** Prefer `uv run python` rather than bare `python`.
