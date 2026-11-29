#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for kit in codex claude; do
  hidden=".$kit"
  policy="$root/starter-kit-$kit/$hidden/policies/GLOBAL-FRONTEND-REDESIGN-POLICY.md"
  coordinator="$root/starter-kit-$kit/$hidden/agents/coordinateur.$([ "$kit" = codex ] && printf toml || printf md)"
  test -s "$policy"
  grep -Fq 'un seul Goal' "$policy"
  grep -Fq 'plusieurs agents frontend' "$policy"
  grep -Fq 'deux cycles maximum' "$policy"
  grep -Fq 'max_audit_cycles=2' "$policy"
  grep -Fq 'GLOBAL-FRONTEND-REDESIGN-POLICY' "$coordinator"
done
echo "Refonte frontend globale et limites anti-boucle Codex Claude: OK"
