#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
for kit in codex claude; do
  hidden="$root/starter-kit-$kit/.${kit}"
  tmp="$(mktemp -d)"
  mkdir -p "$tmp/.${kit}/scripts"
  cp "$hidden/scripts/reconcile-runtime.sh" "$hidden/scripts/validate-runtime-schema.sh" "$hidden/scripts/ensure-native-goal.sh" "$hidden/scripts/resolve-project-root.sh" "$tmp/.${kit}/scripts/"
  chmod +x "$tmp/.${kit}/scripts/"*.sh
  git -C "$tmp" init -q
  cat > "$tmp/.${kit}/RUNTIME-STATE.md" <<'EOF'
- execution_status: blocked
- session_status: blocked
- goal_status: blocked
- native_goal_status: blocked
- native_goal_id: goal-test
- native_goal_evidence: native-blocked
- native_goal_pause_origin: unknown
- native_goal_blocked_condition: local action remains available
- current_action: recovery
- next_action: execute-local-recovery
- last_observable_evidence: initial
- goal_budget: 10
EOF
  (cd "$tmp" && bash ".${kit}/scripts/reconcile-runtime.sh") >/dev/null
  grep -q '^- execution_status: running$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q '^- native_goal_status: blocked$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q '^- goal_execution_mode: local-fallback$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q '^- session_status: active$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q 'native-goal-blocked-local-recovery-available' "$tmp/.${kit}/RUNTIME-STATE.md"
  (cd "$tmp" && NATIVE_GOAL_STATUS=blocked bash ".${kit}/scripts/ensure-native-goal.sh") >/dev/null
  sed -i.bak 's/local action remains available/externe inaccessible/' "$tmp/.${kit}/RUNTIME-STATE.md"
  (cd "$tmp" && bash ".${kit}/scripts/reconcile-runtime.sh") >/dev/null
  grep -q '^- execution_status: blocked$' "$tmp/.${kit}/RUNTIME-STATE.md"
  blocked_status=0
  (cd "$tmp" && NATIVE_GOAL_STATUS=blocked bash ".${kit}/scripts/ensure-native-goal.sh") >/dev/null 2>&1 || blocked_status=$?
  [ "$blocked_status" -eq 4 ]

  perl -0pi -e 's/^- native_goal_status: blocked$/- native_goal_status: unavailable/m; s/^- native_goal_blocked_condition:.*$/- native_goal_blocked_condition: none/m' "$tmp/.${kit}/RUNTIME-STATE.md"
  (cd "$tmp" && bash ".${kit}/scripts/reconcile-runtime.sh") >/dev/null
  grep -q '^- native_goal_status: unavailable$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q '^- execution_status: running$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q '^- goal_execution_mode: local-fallback$' "$tmp/.${kit}/RUNTIME-STATE.md"
  (cd "$tmp" && NATIVE_GOAL_STATUS=unavailable bash ".${kit}/scripts/ensure-native-goal.sh") >/dev/null

  perl -0pi -e 's/^- native_goal_status: unavailable$/- native_goal_status: paused/m; s/^- native_goal_pause_origin:.*$/- native_goal_pause_origin: unknown/m' "$tmp/.${kit}/RUNTIME-STATE.md"
  (cd "$tmp" && bash ".${kit}/scripts/reconcile-runtime.sh") >/dev/null
  grep -q '^- native_goal_status: paused$' "$tmp/.${kit}/RUNTIME-STATE.md"
  grep -q '^- execution_status: running$' "$tmp/.${kit}/RUNTIME-STATE.md"

  perl -0pi -e 's/^- native_goal_pause_origin: unknown$/- native_goal_pause_origin: user/m' "$tmp/.${kit}/RUNTIME-STATE.md"
  (cd "$tmp" && bash ".${kit}/scripts/reconcile-runtime.sh") >/dev/null
  grep -q '^- execution_status: paused$' "$tmp/.${kit}/RUNTIME-STATE.md"
  paused_status=0
  (cd "$tmp" && NATIVE_GOAL_STATUS=paused bash ".${kit}/scripts/ensure-native-goal.sh") >/dev/null 2>&1 || paused_status=$?
  [ "$paused_status" -eq 4 ]
  rm -rf "$tmp"
done
echo "Reprise Goal natif avec fallback local Codex/Claude: OK"
