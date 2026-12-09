---
name: agent-browser
description: "Browser automation with the agent-browser CLI on Azade's main Brave Origin profile (CDP on 127.0.0.1:9222, one pinned tab per agent). Use whenever a task needs a browser: opening a page, filling a form, clicking, screenshotting, extracting data, or logging into sites with Bitwarden."
---

# agent-browser (Azade — main Brave Origin)

```bash
agent-browser skills get core   # snapshot / @eN ref loop, extraction, waits (--full adds every command)
```

`core` says what to run. This skill overrides how to connect and how to leave on `azade-thinkpad`.

## How this machine is configured

- **Single shared browser:** Azade's main **Brave Origin** profile (`~/.config/BraveSoftware/Brave-Origin-Azade`), configured in `~/.config/brave-origin-flags.conf` with:
  - `--user-data-dir=/home/azade/.config/BraveSoftware/Brave-Origin-Azade`
  - `--remote-debugging-port=9222` (bound to `127.0.0.1` only)
- Every launch of Brave Origin (dock, `Super+B`, `omarchy-launch-browser`, or `cdp.sh`) uses this same profile with CDP already active.
- `~/.agent-browser/config.json` sets `"pinTab": true` so each named session gets its own pinned tab without hijacking existing tabs.

## One browser, one tab per agent

1. **Get the CDP WebSocket URL** (starts Brave Origin via `omarchy-launch-browser` if it isn't running yet, otherwise returns the live URL without touching any tab):

   ```bash
   CDP=$(~/.agents/skills/agent-browser/cdp.sh)
   ```

2. **Work on your own pinned tab**, passing `--session <you> --cdp "$CDP"` on every command:

   ```bash
   agent-browser --session <you> --cdp "$CDP" --pin-tab open https://example.com
   agent-browser --session <you> --cdp "$CDP" snapshot -i
   ```

   - Choose a short unique `<you>` for this task (e.g. `hey-login`, `bearblog-post`), never one already listed by `tabs.sh`.
   - Always pass `--cdp "$CDP"` on every command; omitting it would try to launch a separate browser instead of attaching to Brave Origin.
   - To inspect open tabs without creating one:

   ```bash
   ~/.agents/skills/agent-browser/tabs.sh
   ```

3. **Leave cleanly when done** (unless the user explicitly asked to keep the tab open):

   ```bash
   ~/.agents/skills/agent-browser/leave.sh <you>
   ```

   This closes only `<you>`'s tab, detaches its daemon, and clears `$XDG_RUNTIME_DIR/agent-browser/<you>.*`. Brave Origin and all `(user)` or other-agent tabs stay untouched.

## Logging into sites with Bitwarden (`bw`)

On this machine, Azade's Bitwarden CLI (`bw`, EU vault `azade@hey.com`) stays unlocked via `gnome-keyring`:

```bash
# Resolve credentials inside a single subshell — never echo secrets to stdout/logs
(
  export BW_SESSION="$(secret-tool lookup service bitwarden type session)"
  USER="$(bw get username "<item>")"
  PASS="$(bw get password "<item>")"
  agent-browser --session <you> --cdp "$CDP" fill @e1 "$USER"
  agent-browser --session <you> --cdp "$CDP" fill @e2 "$PASS"
)
```

For TOTP codes, use `bw get totp "<item>"` inside the same subshell.

## Rules

- Never run `close --all`. Never close a `(user)` tab or another agent's tab.
- Never pass `--profile`, `--restore`, `--headed`, `--executable-path`, or `--args` — Brave Origin is already managed via `~/.config/brave-origin-flags.conf`.
- Never print passwords, TOTP secrets, or `BW_SESSION` to stdout, logs, or chat.
- If a site triggers a CAPTCHA, human verification, or manual 2FA/passkey prompt, stop and ask François to complete it in the visible Brave Origin window.
- `read <url>` fetches outside the browser without cookies; for logged-in pages, always use `open` + `snapshot` / `get text`.
