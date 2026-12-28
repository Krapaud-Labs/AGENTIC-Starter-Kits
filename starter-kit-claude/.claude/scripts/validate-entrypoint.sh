#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
kit_root="$(cd -- "$script_dir/../.." && pwd -P)"
if [ -n "${KIT_PROJECT_ROOT:-}" ]; then
  root="$KIT_PROJECT_ROOT"
else
  root="$kit_root"
fi
entry="$root/CLAUDE.md"
[ -f "$entry" ] || { echo "ENTRYPOINT: CLAUDE.md absent" >&2; exit 1; }
kit_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$script_dir/../KIT.toml")"
[ -n "$kit_version" ] || { echo "ENTRYPOINT: version KIT.toml absente" >&2; exit 1; }
kit_mode="$(sed -n 's/^kit_mode = "\(.*\)"/\1/p' "$root/.workspace.toml" 2>/dev/null || true)"
if [ "$kit_mode" = shared ]; then
  kit_home="$(sed -n 's/^kit_home = "\(.*\)"/\1/p' "$root/.workspace.toml" 2>/dev/null || true)"
  kit_home="${kit_home:-${AGENTIC_KIT_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/agentic-starter-kits/kits}}"
  case "$kit_home" in /*) ;; *) kit_home="$root/$kit_home" ;; esac
  [ -d "$kit_home" ] || { echo "ENTRYPOINT: registre shared absent: $kit_home" >&2; exit 1; }
  kit_home="$(cd -- "$kit_home" && pwd -P)"
  shared_root="$kit_home/claude/$kit_version"
  if [ ! -f "$shared_root/.claude/KIT.toml" ] && [[ "$kit_root" == "$kit_home/claude/"* ]] && [ -f "$kit_root/.claude/KIT.toml" ]; then
    current_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$kit_root/.claude/KIT.toml" 2>/dev/null || true)"
    [ "$current_version" = "$kit_version" ] && shared_root="$kit_root"
  fi
  shared_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$shared_root/.claude/KIT.toml" 2>/dev/null || true)"
  [ "$shared_version" = "$kit_version" ] || { echo "ENTRYPOINT: release shared $kit_version absente ou incohérente dans $shared_root" >&2; exit 1; }
  kit_root="$shared_root"
fi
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
