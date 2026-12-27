#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
  echo "Usage: $0 KIT_CONFIG_DIRECTORY" >&2
  exit 2
fi
config="$(cd "$1" && pwd -P)"
find "$config" \
  \( -type d \( -name backups -o -name work-items -o -name reports -o -name metrics -o -name evaluations -o -name decisions -o -name __pycache__ -o -name .pytest_cache -o -name node_modules -o -name test-results -o -name coverage \) -prune \) -o \
  \( -type f ! -name RUNTIME-STATE.md ! -name PROJECT-BRIEF.md ! -name project-profile.toml ! -name project-inventory.md ! -name '*.log' ! -name '.session-kit-validated' ! -name '.kit-update-error' ! -name '.kit-sync-diagnostic' ! -name '.sync-attempted' -print \) \
  | LC_ALL=C sort \
  | while IFS= read -r file; do
      relative="${file#"$config"/}"
      digest="$(shasum -a 256 "$file" | awk '{print $1}')"
      printf '%s\t%s\n' "$relative" "$digest"
    done \
  | shasum -a 256 | awk '{print $1}'
