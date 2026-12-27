#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 AAAA-MM-JJ-identifiant-court"
  exit 2
fi

identifier="$1"
case "$identifier" in
  ????-??-??-*[!a-z0-9-]*|????-??-??-) echo "Identifiant invalide"; exit 2 ;;
esac

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config="$(cd "$script_dir/.." && pwd)"
source "$script_dir/resolve-project-root.sh"
config="$(kit_resolve_config_root "$config")"
root="$(git -C "$config/.." rev-parse --show-toplevel 2>/dev/null || (cd "$config/.." && pwd))"
target="$config/work-items/$identifier"
[ ! -e "$target" ] || { echo "Work item existant: $target"; exit 1; }
mkdir "$target"
sed "s/<identifiant>/$identifier/" "$config/templates/work-item.md" > "$target/brief.md"
cp "$config/templates/obligation-register.tsv" "$target/obligations.tsv"
echo "Work item créé: $target/brief.md"
state="$config/RUNTIME-STATE.md"
if [ -f "$state" ]; then
  python3 - "$state" "$identifier" <<'PY_STATE'
from pathlib import Path
import re
import sys
path = Path(sys.argv[1])
item_id = sys.argv[2]
text = path.read_text()
pattern = r"(?m)^- current_work_item_id:[^\n]*$"
replacement = f"- current_work_item_id: {item_id}"
if re.search(pattern, text):
    text = re.sub(pattern, replacement, text, count=1)
else:
    text = text.rstrip() + "\n" + replacement + "\n"
path.write_text(text)
PY_STATE
fi
