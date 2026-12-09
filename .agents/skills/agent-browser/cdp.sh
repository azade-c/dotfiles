#!/usr/bin/env bash
set -euo pipefail

port="${AGENT_BROWSER_CDP_PORT:-9222}"
endpoint="http://127.0.0.1:${port}/json/version"

get_ws_url() {
  curl -fsS "$endpoint" 2>/dev/null | node -e '
    let s = "";
    process.stdin.on("data", c => s += c);
    process.stdin.on("end", () => {
      try {
        const j = JSON.parse(s);
        if (j.webSocketDebuggerUrl) process.stdout.write(j.webSocketDebuggerUrl + "\n");
        else process.exit(1);
      } catch { process.exit(1); }
    });
  '
}

if ws=$(get_ws_url); then
  printf '%s\n' "$ws"
  exit 0
fi

# Cold start: launch Azade's main Brave Origin (which reads ~/.config/brave-origin-flags.conf)
omarchy-launch-browser >/dev/null 2>&1 &

for _ in $(seq 1 40); do
  if ws=$(get_ws_url); then
    printf '%s\n' "$ws"
    exit 0
  fi
  sleep 0.35
done

echo "✗ Brave Origin CDP did not come up on 127.0.0.1:${port}" >&2
exit 1
