#!/bin/bash
# Hermes Agent on the local Qwen4, plus WhatsApp -> Apple Reminders.
# First add a sub-key in oMLX and put it in ~/.hermes/.env as OMLX_API_KEY=...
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
mkdir -p ~/.hermes/scripts && cp chat_todos.py ~/.hermes/scripts/
hermes cron create "0 8-20/2 * * *" --name chat-todos --script chat_todos.py --no-agent --deliver local --paused
hermes gateway install --start-now --start-on-login
echo "Now run: wacli auth   and: remindctl authorize   then: hermes cron resume chat-todos"
