#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config="$(cd "$script_dir/.." && pwd)"
source "$script_dir/resolve-project-root.sh"
config="$(kit_resolve_config_root "$config")"
state="$config/RUNTIME-STATE.md"
runtime_value() {
  [ -f "$state" ] || return 0
  awk -v key="$1" '
    { line=$0; sub(/^[[:space:]]*-[[:space:]]*/, "", line) }
    line ~ ("^" key ":[[:space:]]*") { sub("^" key ":[[:space:]]*", "", line); result=line }
    END { print result }
  ' "$state"
}
status="${NATIVE_GOAL_STATUS:-$(runtime_value native_goal_status)}"
goal_id="${NATIVE_GOAL_ID:-$(runtime_value native_goal_id)}"
execution_status="$(runtime_value execution_status)"
goal_status="$(runtime_value goal_status)"
goal_mode="$(runtime_value goal_execution_mode)"
pause_origin="$(runtime_value native_goal_pause_origin)"
if [ "$goal_status" = cancelled ]; then
  echo "GOAL ANNULÉ: ne pas réactiver ni reprendre l’ancien Goal; une nouvelle demande démarre son propre contexte."
  exit 0
fi
local_recovery_allowed=false
if [ "$goal_mode" = local-fallback ] && [ "$execution_status" = running ] && [ "$pause_origin" != user ]; then
  local_recovery_allowed=true
fi
case "$status" in
  active)
    [ -n "$goal_id" ] && [ "$goal_id" != none ] || { echo "GOAL NATIF: actif sans identifiant" >&2; exit 2; }
    echo "Goal natif actif: $goal_id"
    ;;
  paused|blocked)
    if [ "$local_recovery_allowed" = true ]; then
      echo "GOAL NATIF $status; runtime local actif, les tâches autonomes indépendantes continuent."
    else
      echo "GOAL NATIF NON ACTIF: pause utilisateur ou gate runtime bloquant; ne pas lancer les actions dépendantes." >&2
      exit 4
    fi
    ;;
  unavailable)
    if [ "$local_recovery_allowed" = true ]; then
      echo "GOAL NATIF INDISPONIBLE; runtime local actif et vérifié."
    else
      echo "GOAL NATIF INDISPONIBLE: aucun runtime local actif vérifié." >&2
      exit 5
    fi
    ;;
  *) echo "GOAL NATIF INCONNU: vérifier le statut avant toute action." >&2; exit 3 ;;
esac
