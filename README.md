# azade-c/dotfiles 🐐

Omarchy Linux dotfiles for `azade-thinkpad`, managed with [mise](https://mise.jdx.dev/) `[dotfiles]`.

## Apply

```bash
gh repo clone azade-c/dotfiles ~/.dotfiles
cd ~/.dotfiles
mise trust
mise dot apply
```

Close Brave Origin and apply its privacy, blank New Tab, and Memory Saver preferences:

```bash
mise -C ~/.dotfiles run brave-origin:apply
```

*(Note: Brave Origin's Shields "Aggressive" level is set in `chrome://settings/shields`.)*

## What's tracked

- `.config/hypr/hyprland.lua` — keeps `brave-origin` from stealing focus when Azade automates it over CDP
- `.config/hypr/looknfeel.lua` — no gaps/borders around a lone window, tighter gaps (`2`/`4`) on `eDP-1`, Omarchy defaults (`5`/`10`) on external displays
- `.config/brave-origin-flags.conf` — single main Brave Origin profile (`Brave-Origin-Azade`) with CDP on `127.0.0.1:9222`
- `.config/omarchy/branding/{about.txt,screensaver.txt}` (sources in `branding/`) — Azade Pyrenean goat ASCII logos for Omarchy About & screensaver
- `.agent-browser/config.json` & `.agents/skills/agent-browser/` — Azade's `agent-browser` skill and helpers (`cdp.sh`, `tabs.sh`, `leave.sh`)
- `brave-origin/{preferences.json,local-state.json}` — blank New Tab page, Memory Saver (Maximum), anti-tracking filter lists, zero telemetry
