#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for kit in codex claude; do
  hidden=".$kit"
  project="$tmp/$kit"
  config="$project/$hidden"
  mkdir -p "$config/scripts" "$config/work-items/old"
  git -C "$project" init -q
  for script in cancel-goal.sh ensure-native-goal.sh finalize-runtime-state.sh reconcile-runtime.sh guard-before-response.sh guard-repeated-blocker.sh validate-obligations.sh resolve-project-root.sh validate-runtime-schema.sh validate-session-state.sh; do
    cp "$root/starter-kit-$kit/$hidden/scripts/$script" "$config/scripts/"
    chmod +x "$config/scripts/$script"
  done
  printf '%s\n' '| Statut | in-progress |' > "$config/work-items/old/brief.md"
  cat > "$config/work-items/old/obligations.tsv" <<'EOF'
gate	owner	trigger	status	evidence	next_check
intake-gate	coordinator	start	pending	not-collected	next
EOF
  cat > "$config/RUNTIME-STATE.md" <<'EOF'
- execution_status: running
- goal_status: active
- goal_execution_mode: local-fallback
- native_goal_status: active
- native_goal_id: native-1
- native_goal_evidence: observed-active
- native_goal_pause_origin: unknown
- goal_budget: within-limit
- goal_delivery_status: pending
- pull_request_status: not-required
- integration_branch: none
- pushed_integration_commit: none
- integration_remote_evidence: none
- open_checklist_items: 3
- next_action: implement-feature
- last_observable_evidence: active-goal-observed
- pending_request_id: none
- pending_turn_id: none
- required_action_status: none
- current_work_item_id: old
- blocker_repeat_count: 0
- attempt_count: 0
- max_attempts: 3
- budget_status: not-applicable
- environment_status: not-required
- environment_shutdown_status: not-required
- ci_status: not-applicable
- trello_sync_status: disabled
- redundant_confirmation_requested: no
- last_turn_status: not-applicable
- tool_failures: 0
- session_status: active
EOF
  (cd "$project" && bash "$config/scripts/cancel-goal.sh" 'Utilisateur abandonne cette demande')
  (cd "$project" && bash "$config/scripts/reconcile-runtime.sh" | grep -q 'annulation explicite conservée')
  grep -qx -- '- goal_status: cancelled' "$config/RUNTIME-STATE.md"
  grep -qx -- '- execution_status: cancelled' "$config/RUNTIME-STATE.md"
  grep -qx -- '- native_goal_status: active' "$config/RUNTIME-STATE.md"
  grep -qx -- '- next_action: none' "$config/RUNTIME-STATE.md"
  (cd "$project" && bash "$config/scripts/finalize-runtime-state.sh" "$config/RUNTIME-STATE.md" >/dev/null)
  (cd "$project" && bash "$config/scripts/guard-before-response.sh" >/dev/null)
  grep -qx -- '- goal_status: cancelled' "$config/RUNTIME-STATE.md"
  grep -qx -- '- execution_status: cancelled' "$config/RUNTIME-STATE.md"
  grep -qx -- '- next_action: none' "$config/RUNTIME-STATE.md"
  (cd "$project" && NATIVE_GOAL_STATUS=active NATIVE_GOAL_ID=native-1 bash "$config/scripts/ensure-native-goal.sh" | grep -q 'ne pas réactiver')
  (cd "$project" && bash "$config/scripts/validate-obligations.sh" --if-present | grep -q 'aucun Goal actif')
  (cd "$project" && bash "$config/scripts/cancel-goal.sh" 'Utilisateur abandonne cette demande' | grep -q 'déjà enregistré')
  # A local cancellation is never inferred from the status alone.
  sed -i.bak 's/goal_cancellation_authorization: explicit-user-request/goal_cancellation_authorization: not-required/' "$config/RUNTIME-STATE.md"
  rm -f "$config/RUNTIME-STATE.md.bak"
  if (cd "$project" && bash "$config/scripts/guard-before-response.sh") >/dev/null 2>&1; then
    echo "ÉCHEC: annulation sans autorisation explicite acceptée pour $kit" >&2
    exit 1
  fi
done
echo 'Annulation locale terminale et non livrée vérifiée pour Codex et Claude'
