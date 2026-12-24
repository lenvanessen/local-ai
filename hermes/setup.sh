#!/bin/bash
# Hermes Agent on the local Qwen4, plus WhatsApp overviews.
# First add a sub-key in oMLX and put it in ~/.hermes/.env as OMLX_API_KEY=...
# For Telegram also set TELEGRAM_BOT_TOKEN, TELEGRAM_ALLOWED_USERS and TELEGRAM_HOME_CHANNEL there.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH"
if ! command -v hermes >/dev/null; then
  f=$(mktemp)
  curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh -o "$f"
  bash "$f" --non-interactive --skip-browser --skip-computer-use --no-gateway-service
fi
brew install openclaw/tap/wacli steipete/tap/remindctl
hermes config set model.provider custom
hermes config set model.base_url http://127.0.0.1:8000/v1
hermes config set model.default Qwen4-35B-A3B-oQ6e-mtp
hermes config set model.key_env OMLX_API_KEY
hermes config set model.context_length 131072
mkdir -p ~/.hermes/scripts ~/.hermes/skills && cp open_loops.py jci_tasks.py ~/.hermes/scripts/
cp -R ../skills/whatsapp-feedback ~/.hermes/skills/
hermes config set platforms.telegram.extra.disable_link_previews true
hermes cron create "0 8-22/2 * * *" --name jci-bestuur --script jci_tasks.py --no-agent --deliver local --failure-deliver telegram --paused
hermes cron create "10 8 * * *" --name blijft-liggen --script open_loops.py --no-agent --deliver telegram --no-wrap-response --paused
hermes gateway install --start-now --start-on-login
echo "Now run: wacli auth. Then resume both jobs with: hermes cron resume <id> (see: hermes cron list)."
echo "macOS asks for Reminders access the first time the JCI job runs; click Allow."
