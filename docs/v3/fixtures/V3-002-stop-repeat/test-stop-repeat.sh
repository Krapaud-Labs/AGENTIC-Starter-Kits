#!/usr/bin/env bash
set -euo pipefail

repo_root="${1:-$(git rev-parse --show-toplevel)}"
expected_commit="5d18f9e94bfba0a95d2140b8319737af38f1f8d6"
origin_url="$(git -C "$repo_root" remote get-url origin)"
case "$origin_url" in
  git@github.com:Krapaud-Labs/AGENTIC-Starter-Kits|\
  git@github.com:Krapaud-Labs/AGENTIC-Starter-Kits.git|\
  https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits|\
  https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits.git|\
  ssh://git@github.com/Krapaud-Labs/AGENTIC-Starter-Kits|\
  ssh://git@github.com/Krapaud-Labs/AGENTIC-Starter-Kits.git) ;;
  *) echo "Dépôt source inattendu pour la baseline V2: $origin_url" >&2; exit 1 ;;
esac
actual_commit="$(git -C "$repo_root" rev-parse "$expected_commit^{commit}")"
[[ "$actual_commit" == "$expected_commit" ]] || {
  echo "Baseline V2 inattendue: $actual_commit" >&2
  exit 1
}

tmp="$(mktemp -d "${TMPDIR:-/tmp}/v3-002-stop-repeat.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/archive" "$tmp/project/.codex/work-items/fixture-item"

fake_source="$tmp/fake-source"
mkdir -p "$fake_source"
git init -q "$fake_source"
git -C "$fake_source" remote add origin \
  https://evilgithub.com/Krapaud-Labs/AGENTIC-Starter-Kits.git
if "$0" "$fake_source" > "$tmp/wrong-origin.out" 2>&1; then
  echo "Le fixture a accepté un hôte Git non autorisé" >&2
  exit 1
fi
grep -Fq 'Dépôt source inattendu' "$tmp/wrong-origin.out" || {
  echo "L'hôte Git incorrect n'a pas été refusé pour la raison attendue" >&2
  exit 1
}

git -C "$repo_root" archive "$expected_commit" \
  starter-kit-codex/.codex/hooks starter-kit-codex/.codex/scripts \
  | tar -xf - -C "$tmp/archive"
cp -R "$tmp/archive/starter-kit-codex/.codex/hooks" \
  "$tmp/archive/starter-kit-codex/.codex/scripts" "$tmp/project/.codex/"
git init -q "$tmp/project"

printf '| Statut | in-progress |\n' > "$tmp/project/.codex/work-items/fixture-item/brief.md"
printf 'gate\towner\ttrigger\tstatus\tevidence\tnext_check\n' \
  > "$tmp/project/.codex/work-items/fixture-item/obligations.tsv"
for gate in intake-gate design-gate scope-gate validation-gate documentation-gate \
  integration-gate audit-gate delivery-gate; do
  printf '%s\tfixture\tfixture\tverified\tfixture-proof\tnone\n' "$gate" \
    >> "$tmp/project/.codex/work-items/fixture-item/obligations.tsv"
done

state="$tmp/project/.codex/RUNTIME-STATE.md"
sha256_file() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    echo "Outil SHA-256 absent (shasum ou sha256sum requis)" >&2
    return 127
  fi
}
cat > "$state" <<'EOF'
- execution_status: complete
- goal_status: complete
- native_goal_status: complete
- goal_delivery_status: verified
- integration_branch: dev
- pushed_integration_commit: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
- integration_remote_evidence: fixture verified remote branch
- pull_request_status: verified
- current_work_item_id: fixture-item
- open_checklist_items: 0
- next_action: none
- last_observable_evidence: fixture verified completion evidence
- ci_status: success
- ci_verified_sha: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
- ci_evidence: fixture checks verified for exact SHA
- trello_sync_status: not-applicable
- attempt_count: 0
- max_attempts: 3
- redundant_confirmation_requested: no
- required_action_status: none
- budget_status: not-applicable
- environment_status: not-required
- environment_shutdown_status: not-required
- pending_request_id: none
- pending_turn_id: none
- goal_agents_created: fixture specialist IDs recorded
- goal_agent_evidence: fixture reports validated
- last_turn_status: completed
- tool_failures: 0
- session_status: completed
- exhaustive_audit_required: no
EOF

before="$(sha256_file "$state")"
for _ in 1 2 3; do
  output="$(cd "$tmp/project" && printf '{"stop_hook_active":false}' \
    | bash .codex/hooks/stop.sh 2>&1)"
  [[ -z "$output" ]] || {
    echo "Stop terminal a produit une réponse inattendue: $output" >&2
    exit 1
  }
  after="$(sha256_file "$state")"
  [[ "$before" == "$after" ]] || {
    echo "Stop terminal a modifié le runtime lors d'un appel répété" >&2
    exit 1
  }
done

complete_copy="$tmp/RUNTIME-STATE-complete.md"
cp "$state" "$complete_copy"
[[ "$(grep -c '^- ci_status: success$' "$complete_copy" || true)" == 1 ]] || {
  echo "La fixture complète doit contenir exactement un ci_status=success" >&2
  exit 1
}
sed -e 's/^- ci_status: success$/- ci_status: pending/' \
  -e 's/^- ci_verified_sha: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa$/- ci_verified_sha: none/' \
  -e 's/^- ci_evidence: fixture checks verified for exact SHA$/- ci_evidence: none/' \
  "$complete_copy" > "$state"
[[ "$(grep -c '^- ci_status: pending$' "$state" || true)" == 1 \
  && "$(grep -c '^- ci_verified_sha: none$' "$state" || true)" == 1 \
  && "$(grep -c '^- ci_evidence: none$' "$state" || true)" == 1 ]] || {
  echo "Le scénario négatif CI n'a pas été appliqué exactement" >&2
  exit 1
}
incomplete_before="$(sha256_file "$state")"
blocked="$(cd "$tmp/project" && printf '{"stop_hook_active":false}' \
  | bash .codex/hooks/stop.sh 2>&1)"
[[ "$blocked" == *'"decision":"block"'* && "$blocked" == *'CI non prouvée'* ]] || {
  echo "Stop n'a pas bloqué avec un diagnostic CI précis: $blocked" >&2
  exit 1
}
incomplete_after="$(sha256_file "$state")"
[[ "$incomplete_before" == "$incomplete_after" ]] || {
  echo "Stop a modifié le runtime malgré les preuves CI absentes" >&2
  exit 1
}
cp "$complete_copy" "$state"

printf 'PASS pinned_v2=%s origin_host_validation=true complete_stop_calls=3 state_unchanged=true incomplete_ci=blocked precise_reason=true\n' \
  "$expected_commit"
