#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for kit in codex claude; do
  hidden=".$kit"
  policy="$root/starter-kit-$kit/$hidden/policies/FRONTEND-DELIVERY-PIPELINE.md"
  coordinator="$root/starter-kit-$kit/$hidden/agents/coordinateur.$([ "$kit" = codex ] && printf toml || printf md)"
  test -s "$policy"
  grep -Fq 'refonte desktop complète' "$policy"
  grep -Fq 'Aucun audit responsive' "$policy"
  grep -Fq 'docker_source_sha' "$policy"
    grep -Fq 'FRONTEND-DELIVERY-PIPELINE' "$coordinator"
done
echo "Pipeline frontend desktop puis responsive Codex/Claude: OK"
