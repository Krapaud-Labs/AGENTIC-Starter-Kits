#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
common="$root/docs/policies/EXECUTION-EFFICIENCY-POLICY.md"
test -s "$common"
for mode in intake-fast quick-fix feature global-feature audit; do
  grep -Fq "\`$mode\`" "$common"
done
grep -Fq 'max_correction_cycles=2' "$common"
grep -Fq 'max_full_audits=1' "$common"
for kit in codex claude; do
  policy="$root/starter-kit-$kit/.$kit/policies/EXECUTION-EFFICIENCY-POLICY.md"
  test -s "$policy"
  grep -Fq 'intake-fast' "$policy"
  grep -Fq 'global-feature' "$policy"
  grep -Fq 'max_full_audits=1' "$policy"
done
echo "Modes d orchestration rapides et audit proportionné Codex Claude: OK"
