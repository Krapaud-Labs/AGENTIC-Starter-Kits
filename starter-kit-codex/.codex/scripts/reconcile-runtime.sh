#!/usr/bin/env bash
set -euo pipefail
config="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
project_root="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [ -n "$project_root" ] && [ -d "$project_root/.codex" ]; then
  state="$project_root/.codex/RUNTIME-STATE.md"
else
  state="$config/RUNTIME-STATE.md"
fi
[ -f "$state" ] || { echo "RECONCILIATION: RUNTIME-STATE.md absent" >&2; exit 1; }
local_execution="$(sed -n 's/^- execution_status: //p' "$state" | head -1)"
local_goal="$(sed -n 's/^- goal_status: //p' "$state" | head -1)"
cancel_authorization="$(sed -n 's/^- goal_cancellation_authorization: //p' "$state" | head -1)"
if { [ "$local_execution" = cancelled ] || [ "$local_goal" = cancelled ]; } && [ "$cancel_authorization" = explicit-user-request ]; then
  tmp="$state.reconcile.$$"
  sed -e 's/^- execution_status: .*/- execution_status: cancelled/' \
      -e 's/^- goal_status: .*/- goal_status: cancelled/' \
      -e 's/^- session_status: .*/- session_status: completed/' \
      -e 's/^- next_action: .*/- next_action: none/' "$state" > "$tmp"
  mv "$tmp" "$state"
  echo "RUNTIME RECONCILIÉ: annulation explicite conservée; Goal natif non réactivé"
  exit 0
fi
native="$(sed -n 's/^- native_goal_status: //p' "$state" | head -1)"
next="$(sed -n 's/^- next_action: //p' "$state" | head -1)"
condition="$(sed -n 's/^- goal_blocked_condition: //p' "$state" | head -1)"
[ -n "$condition" ] || condition="$(sed -n 's/^- native_goal_blocked_condition: //p' "$state" | head -1)"
case "$native" in
  active)
    execution=running; session=active; goal=active; mode=native; evidence="native-goal-active-runtime-reconciled" ;;
  blocked)
    case "$condition" in
      *"externe inaccessible"*|*"décision humaine"*|*"decision humaine"*)
        execution=blocked; session=blocked; goal=blocked; mode=local-fallback; evidence="native-goal-blocked-runtime-reconciled" ;;
      *)
        if [ -n "$next" ] && [[ ! "$next" =~ ^(none|aucune|aucun|A_COMPLETER)$ ]]; then
          execution=running; session=active; goal=active; mode=local-fallback; evidence="native-goal-blocked-local-recovery-available"
        else
          execution=blocked; session=blocked; goal=blocked; mode=local-fallback; evidence="native-goal-blocked-runtime-reconciled"
        fi ;;
    esac
    ;;
  paused)
    pause_origin="$(sed -n 's/^- native_goal_pause_origin: //p' "$state" | head -1)"
    if [ "$pause_origin" = "user" ]; then
      execution=paused; session=paused; goal=paused; mode=native; evidence="native-goal-user-pause-reconciled"
    else
      execution=running; session=active; goal=active; mode=local-fallback; evidence="native-goal-paused-without-user-pause-local-recovery"
    fi ;;
  budget-limited)
    execution=blocked; session=blocked; goal=blocked; mode=local-fallback; evidence="native-goal-budget-limit-recorded-no-budget-bypass" ;;
  unavailable)
    native_id="$(sed -n 's/^- native_goal_id: //p' "$state" | head -1)"
    if [ -n "$native_id" ] && [ "$native_id" != "none" ]; then
      execution=running; session=active; goal=active; mode=local-fallback; evidence="native-goal-status-unavailable-id-preserved-local-fallback"
    else
      execution=running; session=active; goal=active; mode=local-fallback; evidence="native-goal-unavailable-local-fallback"
    fi ;;
  *) echo "RECONCILIATION: statut natif inconnu ou requis: $native" >&2; exit 4 ;;
esac
now="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
tmp="$state.reconcile.$$"
sed -e "s/^- execution_status: .*/- execution_status: $execution/" \
    -e "s/^- native_goal_status: .*/- native_goal_status: $native/" \
    -e "s/^- session_status: .*/- session_status: $session/" \
    -e "s/^- goal_status: .*/- goal_status: $goal/" \
    -e "s/^- last_observable_evidence: .*/- last_observable_evidence: $now | $evidence/" "$state" > "$tmp"
if grep -q '^- goal_execution_mode:' "$tmp"; then
  sed -i.bak "s/^- goal_execution_mode: .*/- goal_execution_mode: $mode/" "$tmp" && rm -f "$tmp.bak"
else
  printf '%s\n' "- goal_execution_mode: $mode" >> "$tmp"
fi
mv "$tmp" "$state"
printf 'RUNTIME RECONCILIÉ: native_goal_status=%s execution_status=%s goal_status=%s\n' "$native" "$execution" "$goal"
