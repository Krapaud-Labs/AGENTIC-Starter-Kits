#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
common="$root/docs/policies/EXECUTION-EFFICIENCY-POLICY.md"
for phase in discover build verify deliver; do
  grep -Fq "\`$phase\`" "$common"
done
grep -Fq 'une passe de découverte' "$common"
grep -Fq 'une activation de chaque spécialiste' "$common"
grep -Fq 'jamais une nouvelle boucle silencieuse' "$common"
for kit in codex claude; do
  policy="$root/starter-kit-$kit/.$kit/policies/EXECUTION-EFFICIENCY-POLICY.md"
  grep -Fq 'discover' "$policy"
  grep -Fq 'deliver' "$policy"
done
echo "Contrat d orchestration 2.1 en quatre phases: OK"
