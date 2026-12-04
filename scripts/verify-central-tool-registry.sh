#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
codex="$root/starter-kit-codex/.codex/tool-manifest.tsv"
claude="$root/starter-kit-claude/.claude/tool-manifest.tsv"
for manifest in "$codex" "$claude"; do
  [ -s "$manifest" ] || { echo "REGISTRE: manifeste absent $manifest" >&2; exit 1; }
  awk -F '\t' 'NR == 1 { if (NF != 5 || $1 != "category" || $2 != "name" || $3 != "command" || $5 != "scope") exit 1; next } NF != 5 || $1 !~ /^(cli|runtime|npm|python)$/ || $2 == "" || $3 == "" || $4 == "" || $5 !~ /^(session|task)$/ { exit 1 } { count[$3]++ } END { for (command in count) if (count[command] > 1) exit 2; if (NR < 2) exit 3 }' "$manifest" || {
    echo "REGISTRE: TSV invalide, champ absent ou commande dupliquée dans $manifest" >&2
    exit 1
  }
  awk -F '\t' 'NR > 1 {
    if ($5 == "session") {
      if ($3 !~ /^(git|rg|jq|python3)$/) exit 1
      session[$3] = 1
    }
    if ($3 ~ /^(gh|shellcheck|uv|node|npm|docker|eslint|prettier|tsc|vitest|playwright|ruff|pytest|mypy)$/ && $5 != "task") exit 2
  } END { if (!session["git"] || !session["rg"] || !session["jq"] || !session["python3"]) exit 3 }' "$manifest" || {
    echo "REGISTRE: périmètres session/task inattendus dans $manifest" >&2
    exit 1
  }
done
for script in scripts/ensure-tools.sh scripts/python.sh scripts/tool-env.sh; do
  cmp -s "$root/starter-kit-codex/.codex/$script" "$root/starter-kit-claude/.claude/$script" || { echo "REGISTRE: scripts partagés Codex et Claude divergents: $script" >&2; exit 1; }
done
diff -u <(tail -n +2 "$codex" | cut -f1-5) <(tail -n +2 "$claude" | cut -f1-5) >/dev/null || {
  echo 'REGISTRE: les manifestes Codex et Claude divergent' >&2
  exit 1
}
echo 'Registre central des outils: OK'
