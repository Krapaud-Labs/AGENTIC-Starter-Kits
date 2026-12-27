#!/usr/bin/env bash
set -euo pipefail
event="$(cat)"
active="$(printf '%s' "$event" | jq -r '.stop_hook_active // false' 2>/dev/null || echo false)"
[ "$active" = "true" ] && exit 0
source "$(dirname -- "${BASH_SOURCE[0]}")/hook-runtime.sh"
state="$project_root/.claude/RUNTIME-STATE.md"
if [ -f "$state" ]; then
  status="$(sed -n 's/^- execution_status: //p' "$state" | head -1)"
  pending="$(sed -n 's/^- pending_request_id: //p' "$state" | head -1)"
  repeats="$(sed -n 's/^- blocker_repeat_count: //p' "$state" | head -1)"
  if [[ "$status" =~ ^(blocked|needs-review|waiting-for-user)$ ]] && { [ "$pending" != "none" ] || [[ "$repeats" =~ ^[2-9][0-9]*$ ]]; }; then
    printf '{"decision":"allow","reason":"État en attente enregistré; aucune reprise automatique répétitive avant nouvel événement."}\n'
    exit 0
  fi
fi
if ! guard_output="$(run_with_timeout 30 bash "$project_root/.claude/scripts/guard-before-response.sh" 2>&1)"; then
  reason="$(printf '%s' "$guard_output" | head -c 1200)"
  [ -n "$reason" ] || reason="La clôture reste ouverte; lire le diagnostic du garde avant de choisir la prochaine action."
  if command -v jq >/dev/null 2>&1; then
    jq -cn --arg reason "$reason" '{decision:"block",reason:$reason}'
  else
    printf '%s\n' '{"decision":"block","reason":"Le garde de clôture a refusé la réponse; lire son diagnostic et traiter uniquement les champs manquants."}'
  fi
fi
