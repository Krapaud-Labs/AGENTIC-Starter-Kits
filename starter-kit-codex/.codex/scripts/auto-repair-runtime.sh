#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config="$(cd "$script_dir/.." && pwd)"
source "$script_dir/resolve-project-root.sh"
config="$(kit_resolve_config_root "$config")"
root="$(cd "$config/.." && pwd)"
state="$config/RUNTIME-STATE.md"
[ -s "$state" ] || KIT_PROJECT_ROOT="$root" bash "$script_dir/bootstrap-runtime-state.sh"
budget="$(sed -n 's/^- goal_budget:[[:space:]]*//p' "$state" | head -1)"
case "$budget" in unlimited|none|\[\[A_COMPLETER\]\]|'') sed -i.bak 's/^- goal_budget:.*/- goal_budget: 100000/' "$state"; rm -f "$state.bak" ;; esac
bash "$script_dir/normalize-runtime-state.sh" "$state" >/dev/null
bash "$script_dir/validate-runtime-schema.sh" "$state" >/dev/null
printf 'RUNTIME AUTO-REPAIR: état bootstrapé, normalisé et validé\n'
