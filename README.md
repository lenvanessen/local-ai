# Local AI on the Mac Studio

oMLX (models) → Caddy on :8001 (path and IP allowlist) → Cloudflare tunnel → https://ai.l95.nl/v1

This is not Docker Compose: Docker on macOS cannot use the Apple GPU (Metal), so oMLX
runs natively and the proxy and tunnel run as LaunchAgents.

## Setup on a new Mac
1. Install the [oMLX app](https://github.com/jundot/omlx/releases) (used: v0.8.9) and set an API key.
2. In Cloudflare, tunnel `mac-studio-ai`: hostname `ai.l95.nl`, service `HTTP 127.0.0.1:8001`.
   Never point it at port 8000: that exposes the admin page.
3. Run `./setup.sh`.
4. For the speed test and colleague access, add a sub-key named `collega` in oMLX.

## Layout
`skills/` local skills, `tools/` own tools, `scripts/` setup and maintenance.

## Not in this repo (secrets)
oMLX API keys and `settings.json`, the tunnel token, access logs, and the colleague's instructions.

## Common changes
Allow an IP: edit the `@blocked not client_ip` line in `~/.config/ai-proxy/Caddyfile`, then
`launchctl kickstart -k gui/$(id -u)/nl.l95.ai-proxy`. Copy the change back here.

## Speed (M5 Max, 128 GB; one short run)
| Model | 1 request | 4 requests total |
|---|---|---|
| Qwen4 35B 6-bit | 147 tok/s | 258 tok/s |
| TranslateGemma 27B 8-bit | 17 tok/s | 51 tok/s |

## T3 Code
`t3/` holds settings and keybindings. Copy them to `~/.t3/userdata/` while T3 Code is closed.

## Hermes
`hermes/setup.sh` installs Hermes Agent on the local Qwen4. 
- `hermes/jci_tasks.py`: tasks from the JCI board group go to the Reminders list "Bestuur JCI" (every 2 hours).
- `hermes/open_loops.py`: direct chats waiting on me for 3 to 45 days go to Telegram, with chat links (08:10).

Both only read WhatsApp and only use the local model. `--preview 14` shows results without saving.
Never commit `~/.wacli` or `~/.hermes/.env`: they hold the WhatsApp session and keys.
