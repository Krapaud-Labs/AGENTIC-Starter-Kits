#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
for kit in codex claude; do
  hidden="$root/starter-kit-$kit/.$kit"
  tmp="$(mktemp -d)"
  state="$tmp/RUNTIME-STATE.md"
  cat > "$state" <<'EOF'
- execution_status: complete
- goal_status: terminé
- native_goal_status: completed
- goal_delivery_status: verified
- integration_branch: dev
- pushed_integration_commit: a18ea38
- integration_remote_evidence: dev synchronisé et relu au commit a18ea38
- pull_request_status: verified
- open_checklist_items: 0
- next_action: fermer la carte après livraison
- last_observable_evidence: PR #659 fusionnée, CI #1719 réussie
- ci_status: success
- ci_verified_sha: a18ea38
- ci_evidence: CI suite complete and green for a18ea38
- trello_sync_status: disabled
- attempt_count: 0
- max_attempts: 3
- redundant_confirmation_requested: no
- required_action_status: aucune
- budget_status: not-applicable
- environment_status: not-required
- environment_shutdown_status: not-required
- pending_request_id: none
- pending_turn_id: none
- goal_agents_created: deux agents spécialisés
- goal_agent_evidence: rapports des agents relus
- last_turn_status: completed
- tool_failures: 0
- session_status: terminée
- exhaustive_audit_required: no
EOF
  bash "$hidden/scripts/finalize-runtime-state.sh" "$state" >/dev/null
  grep -q '^- next_action: none$' "$state"
  grep -q '^- session_status: completed$' "$state"
  grep -q '^- goal_delivery_status: verified$' "$state"
  grep -q '^- pull_request_status: verified$' "$state"
  prose_state="$tmp/RUNTIME-STATE-prose.md"
  sed -e 's/^- goal_delivery_status: verified$/- goal_delivery_status: PR fusionnée après CI réussie/' \
      -e 's/^- pull_request_status: verified$/- pull_request_status: PR fusionnée/' \
      -e 's/^- ci_status: success$/- ci_status: tous les jobs ont réussi/' \
      -e 's/^- next_action: none$/- next_action: reprendre le travail/' "$state" > "$prose_state"
  diagnostic="$(bash "$hidden/scripts/finalize-runtime-state.sh" "$prose_state")"
  [[ "$diagnostic" == *'goal_delivery_status=verified'* && "$diagnostic" == *'pull_request_status=verified'* && "$diagnostic" == *'ci_status=success'* ]]
  grep -q '^- goal_delivery_status: PR fusionnée après CI réussie$' "$prose_state"
  grep -q '^- next_action: reprendre le travail$' "$prose_state"
  missing_ci="$tmp/RUNTIME-STATE-missing-ci.md"
  sed -e '/^- ci_verified_sha:/d' -e '/^- ci_evidence:/d' \
      -e 's/^- execution_status: complete$/- execution_status: running/' \
      -e 's/^- goal_status: complete$/- goal_status: active/' \
      -e 's/^- native_goal_status: complete$/- native_goal_status: active/' \
      -e 's/^- next_action: none$/- next_action: finish-ci-check/' \
      -e 's/^- session_status: completed$/- session_status: active/' "$state" > "$missing_ci"
  diagnostic="$(bash "$hidden/scripts/finalize-runtime-state.sh" "$missing_ci")"
  [[ "$diagnostic" == *'ci_verified_sha=<pushed_integration_commit>'* && "$diagnostic" == *'ci_evidence=<checks verified for exact SHA>'* ]]
  grep -q '^- execution_status: running$' "$missing_ci"
  grep -q '^- next_action: finish-ci-check$' "$missing_ci"
  mismatched_ci="$tmp/RUNTIME-STATE-mismatched-ci.md"
  sed 's/^- ci_verified_sha: a18ea38$/- ci_verified_sha: deadbee/' "$state" > "$mismatched_ci"
  diagnostic="$(bash "$hidden/scripts/finalize-runtime-state.sh" "$mismatched_ci")"
  [[ "$diagnostic" == *'ci_verified_sha must equal pushed_integration_commit'* ]]
  grep -q '^- ci_verified_sha: deadbee$' "$mismatched_ci"
  rm -rf "$tmp"
done
echo 'Terminal runtime canonicalization: OK'