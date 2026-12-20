#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
kit_root="$(cd -- "$script_dir/../.." && pwd -P)"
if [ -n "${KIT_PROJECT_ROOT:-}" ]; then root="$KIT_PROJECT_ROOT"; elif root="$(git -C "$PWD" rev-parse --show-toplevel 2>/dev/null)" && [ -f "$root/CLAUDE.md" ]; then :; else root="$kit_root"; fi
entry="$root/CLAUDE.md"
[ -f "$entry" ] || { echo "ENTRYPOINT: CLAUDE.md absent" >&2; exit 1; }
kit_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$script_dir/../KIT.toml")"
[ -n "$kit_version" ] || { echo "ENTRYPOINT: version KIT.toml absente" >&2; exit 1; }
if [ -L "$entry" ]; then
  link_target="$(readlink "$entry")"
  case "$link_target" in /*) ;; *) link_target="$(dirname -- "$entry")/$link_target" ;; esac
  if [ -d "$(dirname -- "$link_target")" ]; then link_target="$(cd -- "$(dirname -- "$link_target")" && pwd -P)/$(basename -- "$link_target")"; fi
  [ "$link_target" = "$kit_root/CLAUDE.md" ] || { echo "ENTRYPOINT: le lien shared ne pointe pas vers le kit actif $kit_version" >&2; exit 1; }
fi
if ! grep -Fqx "<!-- ENTRYPOINT-CONTRACT: $kit_version -->" "$entry"; then
  echo "ENTRYPOINT: version attendue $kit_version absente; mettre à jour explicitement le point d'entrée" >&2
  exit 1
fi
for marker in 'agent principal de ce chat est le Coordinateur' 'créer ou reprendre le Goal natif' 'frontend`, `qa` et `auditeur'; do
  grep -Fq "$marker" "$entry" || { echo "ENTRYPOINT: règle manquante dans CLAUDE.md: $marker" >&2; exit 1; }
done
echo "Point d'entrée Claude robuste et versionné"
