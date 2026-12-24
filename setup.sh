#!/bin/bash
# Run after installing the oMLX app and completing its first-run setup.
set -euo pipefail
cd "$(dirname "$0")"
command -v brew >/dev/null || { echo "Install Homebrew first"; exit 1; }
[ -d /Applications/oMLX.app ] || { echo "Install oMLX first: https://github.com/jundot/omlx/releases"; exit 1; }
brew install caddy cloudflared

for m in translategemma-27b-it-8bit Qwen4-35B-A3B-oQ6e-mtp; do
  python3 scripts/download-model.py "mlx-community/$m"
done
python3 scripts/patch-translategemma.py

osascript -e 'tell application "oMLX" to quit' || true
sleep 5
[ -f ~/.omlx/model_settings.json ] && cp ~/.omlx/model_settings.json ~/.omlx/model_settings.json.bak
cp omlx/model_settings.json ~/.omlx/model_settings.json
open /Applications/oMLX.app

umask 077
mkdir -p ~/.config/ai-proxy ~/.cloudflared ~/Library/LaunchAgents
sed "s|__HOME__|$HOME|g" proxy/Caddyfile > ~/.config/ai-proxy/Caddyfile

token=~/.cloudflared/mac-studio-ai.token
if [ ! -s "$token" ]; then
  read -rsp "Cloudflare tunnel token (starts with eyJ): " t; echo
  [[ $t == eyJ* ]] || { echo "Not a tunnel token"; exit 1; }
  printf %s "$t" > "$token"
fi

for n in nl.l95.ai-proxy nl.l95.cloudflared-ai; do
  p=~/Library/LaunchAgents/$n.plist
  sed "s|__HOME__|$HOME|g" "launchagents/$n.plist" > "$p"
  launchctl bootout "gui/$(id -u)/$n" 2>/dev/null || true
  launchctl enable "gui/$(id -u)/$n"
  launchctl bootstrap "gui/$(id -u)" "$p"
done
echo "Done. Test: curl -i https://ai.l95.nl/v1/models   (401 = working, key required)"
