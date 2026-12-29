#!/usr/bin/env bash
set -euo pipefail

writer="$(dirname -- "${BASH_SOURCE[0]}")/agenda-stamp.sh"
device=$(head -n 1 "$HOME/.current-device" 2>/dev/null || true)
if [ "$device" = oracle ]; then
  AGENDA_FILE="$HOME/org/botlog/agenda/20260227T160847--agent-agenda__agenda_oracle.org" \
    exec "$writer" "$@"
fi
exec "$writer" "$@"
