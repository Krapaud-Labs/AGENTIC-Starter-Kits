#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

make_register() {
  local path="$1"
  mkdir -p "$(dirname "$path")"
  printf 'gate\towner\ttrigger\tstatus\tevidence\tnext_check\n' > "$path"
  for gate in intake-gate design-gate scope-gate validation-gate documentation-gate integration-gate audit-gate delivery-gate; do
    printf '%s\tcoordinateur\ttest\tverified\tproof-%s\tnext\n' "$gate" "$gate" >> "$path"
  done
}

for kit in codex claude; do
  if [ "$kit" = codex ]; then source="$root/starter-kit-codex/.codex"; else source="$root/starter-kit-claude/.claude"; fi
  config="$tmp/$kit/.codex"
  [ "$kit" = claude ] && config="$tmp/$kit/.claude"
  mkdir -p "$tmp/$kit"
  git -C "$tmp/$kit" init -q
  mkdir -p "$config/scripts" "$config/work-items/one" "$config/work-items/two"
  cp "$source/scripts/validate-obligations.sh" "$source/scripts/resolve-project-root.sh" "$config/scripts/"
  for item in one two; do
    printf '# %s\n\n| Statut | in-progress |\n' "$item" > "$config/work-items/$item/brief.md"
  done
  make_register "$config/work-items/one/obligations.tsv"
  printf '%s\n' '- current_work_item_id: one' > "$config/RUNTIME-STATE.md"
  KIT_PROJECT_ROOT="$tmp/$kit" bash "$config/scripts/validate-obligations.sh" --require-active >/dev/null

  printf '%s\n' '- current_work_item_id: missing' > "$config/RUNTIME-STATE.md"
  output="$(KIT_PROJECT_ROOT="$tmp/$kit" bash "$config/scripts/validate-obligations.sh" --require-active 2>&1 || true)"
  [[ "$output" == *'current_work_item_id doit désigner exactement le work item courant'* ]]

  printf '%s\n' '- current_work_item_id: one' '- goal_status: complete' > "$config/RUNTIME-STATE.md"
  sed -i.bak 's/\tverified\tproof-/\tpending\tnot-collected\t/' "$config/work-items/one/obligations.tsv"
  rm -f "$config/work-items/one/obligations.tsv.bak"
  if KIT_PROJECT_ROOT="$tmp/$kit" bash "$config/scripts/validate-obligations.sh" --if-present >/dev/null 2>&1; then
    echo "ÉCHEC: le registre d’un work item terminé avec une porte pending a été ignoré pour $kit" >&2
    exit 1
  fi
  sed -i.bak 's/\tpending\tnot-collected\t/\tverified\tproof-/g' "$config/work-items/one/obligations.tsv"
  rm -f "$config/work-items/one/obligations.tsv.bak"
  printf '%s\n' '| Statut | in-progress |' > "$config/work-items/one/brief.md"

  rm -rf "$config/work-items/two"
  : > "$config/RUNTIME-STATE.md"
  KIT_PROJECT_ROOT="$tmp/$kit" bash "$config/scripts/validate-obligations.sh" --require-active >/dev/null

  cp "$source/scripts/new-work-item.sh" "$config/scripts/"
  mkdir -p "$config/templates"
  cp "$source/templates/work-item.md" "$source/templates/obligation-register.tsv" "$config/templates/"
  rm -f "$config/work-items/one/obligations.tsv"
  KIT_PROJECT_ROOT="$tmp/$kit" bash "$config/scripts/validate-obligations.sh" --require-active >/dev/null 2>&1 || true
  [ -f "$config/work-items/one/obligations.tsv" ]
  printf '%s\n' '- current_work_item_id: prior' > "$config/RUNTIME-STATE.md"
  KIT_PROJECT_ROOT="$tmp/$kit" bash "$config/scripts/new-work-item.sh" 2026-12-27-pointer-test >/dev/null
  grep -qx -- '- current_work_item_id: 2026-12-27-pointer-test' "$config/RUNTIME-STATE.md"
done

printf 'Sélection déterministe du work item courant vérifiée pour Codex et Claude\n'
