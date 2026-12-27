#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for kit in codex claude; do
  hidden=".$kit"
  project="$tmp/$kit"
  mkdir -p "$project/$hidden/hooks" "$project/$hidden/scripts" "$project/$hidden/runtime-events.log.lock"
  cp "$root/starter-kit-$kit/$hidden/hooks/stop.sh" "$project/$hidden/hooks/"
  cp "$root/starter-kit-$kit/$hidden/hooks/hook-runtime.sh" "$project/$hidden/hooks/"
  cat > "$project/$hidden/RUNTIME-STATE.md" <<'EOF'
- execution_status: blocked
- pending_request_id: none
- blocker_repeat_count: 2
EOF
  output="$(cd "$project" && printf '{"stop_hook_active":false}' | bash "$project/$hidden/hooks/stop.sh")"
  [[ "$output" == *'"decision":"allow"'* ]]
  [ -d "$project/$hidden/runtime-events.log.lock" ] || {
    echo "ÉCHEC: Stop a supprimé un verrou runtime existant pour $kit" >&2
    exit 1
  }
  printf '%s\n' '- execution_status: running' '- pending_request_id: none' '- blocker_repeat_count: 0' > "$project/$hidden/RUNTIME-STATE.md"
  mkdir -p "$project/$hidden/scripts"
  cat > "$project/$hidden/scripts/guard-before-response.sh" <<'GUARD'
#!/usr/bin/env bash
echo 'GARDE REPONSE: ci_status=success absent'
exit 1
GUARD
  chmod +x "$project/$hidden/scripts/guard-before-response.sh"
  output="$(cd "$project" && printf '{"stop_hook_active":false}' | bash "$project/$hidden/hooks/stop.sh")"
  [[ "$output" == *'ci_status=success absent'* ]] || {
    echo "ÉCHEC: le diagnostic exact du garde n’a pas été transmis pour $kit" >&2
    exit 1
  }
  [ -d "$project/$hidden/runtime-events.log.lock" ] || {
    echo "ÉCHEC: Stop a supprimé le verrou runtime pendant le diagnostic pour $kit" >&2
    exit 1
  }
done
echo 'Stop préserve les verrous runtime pour Codex et Claude'
