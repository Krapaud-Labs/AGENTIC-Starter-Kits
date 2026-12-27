#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

for kit in codex claude; do
  hidden=".$kit"
  source_dir="$root/starter-kit-$kit/$hidden"
  project="$tmp/$kit"
  mkdir -p "$project/$hidden/scripts"
  git init -q "$project"
  for script in guard-before-response.sh guard-repeated-blocker.sh verify-recovery-state.sh validate-obligations.sh resolve-project-root.sh; do
    cp "$source_dir/scripts/$script" "$project/$hidden/scripts/"
  done
  chmod +x "$project/$hidden/scripts/"*.sh

  for ((index = 0; index < 8192; index++)); do
    printf 'execution_status: legacy-%s\n' "$index"
  done > "$project/$hidden/RUNTIME-STATE.md"
  cat >> "$project/$hidden/RUNTIME-STATE.md" <<'EOF'
- execution_status: complete
goal_status: active
- goal_status: none
current_action: old action
- current_action: historical-state-read-regression
next_action: stale action
- next_action: none
open_checklist_items: 3
- open_checklist_items: 0
last_observable_evidence: old evidence
- last_observable_evidence: legacy duplicate runtime regression test
ci_status: failure
- ci_status: not-applicable
trello_sync_status: pending
- trello_sync_status: not-applicable
attempt_count: 99
- attempt_count: 0
max_attempts: 1
- max_attempts: 3
redundant_confirmation_requested: yes
- redundant_confirmation_requested: no
required_action_status: pending
- required_action_status: none
budget_status: blocked
- budget_status: not-applicable
environment_status: blocked
- environment_status: not-required
environment_shutdown_status: pending
- environment_shutdown_status: not-required
pending_request_id: request-123
- pending_request_id: none
pending_turn_id: turn-123
- pending_turn_id: none
goal_delivery_status: pending
integration_branch: none
pushed_integration_commit: none
integration_remote_evidence: none
pull_request_status: none
goal_agents_created: none
goal_agent_evidence: none
last_turn_status: active
- last_turn_status: not-applicable
tool_failures: 3
- tool_failures: 0
session_status: active
- session_status: not-required
exhaustive_audit_required: no
EOF

  output="$(cd "$project" && bash "$hidden/scripts/guard-before-response.sh" 2>&1)"
  grep -Fq 'Garde réponse OK: état terminal complete' <<<"$output"
done

echo "Garde de réponse sur les anciens runtimes Codex/Claude: OK"
