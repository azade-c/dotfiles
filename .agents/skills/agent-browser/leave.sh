#!/usr/bin/env bash
set -euo pipefail

[ $# -eq 1 ] || {
  echo "✗ Usage: leave.sh <session>" >&2
  exit 1
}
you="$1"
port="${AGENT_BROWSER_CDP_PORT:-9222}"
state="${XDG_RUNTIME_DIR:+$XDG_RUNTIME_DIR/agent-browser}"
state="${state:-$HOME/.agent-browser}"

shopt -s nullglob
files=("$state/$you".*)
shopt -u nullglob
[ ${#files[@]} -gt 0 ] || {
  echo "✗ No session $you in $state" >&2
  exit 1
}

if ws=$("$HOME/.agents/skills/agent-browser/cdp.sh" 2>/dev/null); then
  if ! closed=$(agent-browser --session "$you" --cdp "$ws" tab close 2>&1); then
    case "$closed" in
      *"✗ tab_gone:"*) ;;
      *)
        echo "$closed" >&2
        exit 1
        ;;
    esac
  fi
  agent-browser --session "$you" --cdp "$ws" close >/dev/null 2>&1 || true
elif [ -e "$state/$you.pid" ] && kill -0 "$(cat "$state/$you.pid")" 2>/dev/null; then
  kill "$(cat "$state/$you.pid")" 2>/dev/null || true
fi

rm -f "$state/$you".*
echo "✓ Left $you: tab closed, session cleared"
