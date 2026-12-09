#!/usr/bin/env bash
set -euo pipefail

port="${AGENT_BROWSER_CDP_PORT:-9222}"
state="${XDG_RUNTIME_DIR:+$XDG_RUNTIME_DIR/agent-browser}"
state="${state:-$HOME/.agent-browser}"

if ! curl -fsS "http://127.0.0.1:${port}/json/version" >/dev/null 2>&1; then
  echo "✗ Brave Origin is not running with CDP on 127.0.0.1:${port}" >&2
  exit 1
fi

PORT="$port" STATE="$state" node <<'JS'
const fs = require("fs")
const { PORT, STATE } = process.env

const owners = new Map()
if (fs.existsSync(STATE)) {
  for (const file of fs.readdirSync(STATE)) {
    if (!file.endsWith(".target")) continue
    try {
      const targetId = JSON.parse(fs.readFileSync(`${STATE}/${file}`, "utf8")).targetId
      if (targetId) owners.set(targetId, file.slice(0, -".target".length))
    } catch {}
  }
}

fetch(`http://127.0.0.1:${PORT}/json/list`)
  .then((r) => r.json())
  .then((targets) => {
    const rows = targets
      .filter((t) => t.type === "page")
      .map((t) => [owners.get(t.id) ?? "(user)", t.url])
    if (rows.length === 0) return
    const width = Math.max(...rows.map(([owner]) => owner.length))
    for (const [owner, url] of rows) console.log(`${owner.padEnd(width)}  ${url}`)
  })
JS
