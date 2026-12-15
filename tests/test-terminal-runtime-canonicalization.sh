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
- goal_delivery_status: PR #659 fusionnée après réussite de tous les jobs de la CI #1719
- integration_branch: dev
- pushed_integration_commit: a18ea38
- integration_remote_evidence: dev synchronisé et relu au commit a18ea38
- pull_request_status: PR #659 fusionnée et vérifiée
- open_checklist_items: 0
- next_action: fermer la carte après livraison
- last_observable_evidence: PR #659 fusionnée, CI #1719 réussie
- ci_status: réussite de tous les jobs de la CI #1719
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
  rm -rf "$tmp"
done
echo 'Terminal runtime canonicalization: OK'