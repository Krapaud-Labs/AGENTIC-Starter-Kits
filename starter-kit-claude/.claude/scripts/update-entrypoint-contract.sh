#!/usr/bin/env bash
set -euo pipefail

source_path="${BASH_SOURCE[0]}"
while [ -L "$source_path" ]; do
  source_dir="$(cd -P -- "$(dirname -- "$source_path")" >/dev/null 2>&1 && pwd)"
  source_target="$(readlink "$source_path")"
  case "$source_target" in
    /*) source_path="$source_target" ;;
    *) source_path="$source_dir/$source_target" ;;
  esac
done
script_dir="$(cd -P -- "$(dirname -- "$source_path")" && pwd)"
config="$(cd -- "$script_dir/.." && pwd -P)"
kit_root="$(cd -- "$config/.." && pwd -P)"
kit_name="claude"
entry_name="CLAUDE.md"
project_root="${KIT_PROJECT_ROOT:-}"
if [ -z "$project_root" ]; then
  project_root="$(git -C "$PWD" rev-parse --show-toplevel 2>/dev/null || true)"
fi
project_root="${project_root:-$kit_root}"
entry="$project_root/$entry_name"
manifest="$project_root/.workspace.toml"
kit_version="$(sed -n 's/^kit_version = "\([^"]*\)"/\1/p' "$config/KIT.toml")"
[ -n "$kit_version" ] || { echo "ENTRYPOINT: version KIT.toml absente" >&2; exit 1; }
kit_mode="$(sed -n 's/^kit_mode = "\(.*\)"/\1/p' "$manifest" 2>/dev/null || true)"
kit_home="$(sed -n 's/^kit_home = "\(.*\)"/\1/p' "$manifest" 2>/dev/null || true)"
if [ "$kit_mode" = shared ]; then
  kit_home="${kit_home:-${AGENTIC_KIT_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/agentic-starter-kits/kits}}"
  case "$kit_home" in /*) ;; *) kit_home="$project_root/$kit_home" ;; esac
  [ -d "$kit_home" ] || { echo "ENTRYPOINT: registre shared absent: $kit_home" >&2; exit 1; }
  kit_home="$(cd -- "$kit_home" && pwd -P)"
  shared_root="$kit_home/$kit_name/$kit_version"
  if [ ! -f "$shared_root/.claude/KIT.toml" ] && [[ "$kit_root" == "$kit_home/$kit_name/"* ]] && [ -f "$kit_root/.claude/KIT.toml" ]; then
    current_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$kit_root/.claude/KIT.toml" 2>/dev/null || true)"
    [ "$current_version" = "$kit_version" ] && shared_root="$kit_root"
  fi
  shared_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$shared_root/.claude/KIT.toml" 2>/dev/null || true)"
  [ "$shared_version" = "$kit_version" ] || { echo "ENTRYPOINT: release shared $kit_version absente ou incohérente dans $shared_root" >&2; exit 1; }
  kit_root="$shared_root"
  config="$shared_root/.claude"
fi
active_entry="$kit_root/$entry_name"
[ -f "$active_entry" ] && [ ! -L "$active_entry" ] || { echo "ENTRYPOINT: point d'entrée actif absent ou symbolique: $active_entry" >&2; exit 1; }

if [ -L "$entry" ]; then
  link_target="$(readlink "$entry")"
  case "$link_target" in /*) ;; *) link_target="$(dirname -- "$entry")/$link_target" ;; esac
  if [ -d "$(dirname -- "$link_target")" ]; then
    link_target="$(cd -- "$(dirname -- "$link_target")" && pwd -P)/$(basename -- "$link_target")"
  fi
  if [ "$link_target" != "$active_entry" ]; then
    if [ "$kit_mode" != shared ]; then
      echo "ENTRYPOINT: lien symbolique inattendu hors installation shared; lien préservé: $entry" >&2
      exit 1
    fi
    managed_prefix="$kit_home/$kit_name/"
    case "$link_target" in
      "$managed_prefix"*)
        managed_relative="${link_target#"$managed_prefix"}"
        case "$managed_relative" in */"$entry_name")
          version_dir="${managed_relative%/"$entry_name"}"
          case "$version_dir" in ''|*/*|.|..) echo "ENTRYPOINT: ancienne cible shared invalide; lien préservé" >&2; exit 1 ;; esac
          ;;
          *) echo "ENTRYPOINT: ancienne cible shared invalide; lien préservé" >&2; exit 1 ;;
        esac
        ;;
      *) echo "ENTRYPOINT: lien $entry est hors du registre shared connu; lien préservé" >&2; exit 1 ;;
    esac
    ln -sfn "$active_entry" "$entry"
    echo "ENTRYPOINT: lien shared actualisé vers le kit actif $kit_version" >&2
  fi
  entry_target="$active_entry"
elif [ ! -e "$entry" ]; then
  if [ "$kit_mode" != shared ]; then
    echo "ENTRYPOINT: point d'entrée absent hors installation shared: $entry" >&2
    exit 1
  fi
  ln -s "$active_entry" "$entry" || { echo "ENTRYPOINT: création du lien shared impossible: $entry" >&2; exit 1; }
  entry_target="$active_entry"
  echo "ENTRYPOINT: point d'entrée absent recréé vers le kit shared $kit_version" >&2
else
  entry_target="$entry"
fi

marker_count="$(grep -c '^<!-- ENTRYPOINT-CONTRACT:' "$entry_target" || true)"
[ "$marker_count" = 1 ] || { echo "ENTRYPOINT: un marqueur de contrat unique est requis dans $entry_target" >&2; exit 1; }
current_marker="$(sed -n 's/^<!-- ENTRYPOINT-CONTRACT: \(.*\) -->$/\1/p' "$entry_target")"
if [ "$current_marker" = "$kit_version" ]; then
  echo "ENTRYPOINT: contrat Claude déjà aligné sur $kit_version"
  exit 0
fi
temporary="$(mktemp "${entry_target}.tmp.XXXXXX")"
if ! awk -v version="$kit_version" '
  BEGIN { count = 0 }
  /^<!-- ENTRYPOINT-CONTRACT:/ { count++; print "<!-- ENTRYPOINT-CONTRACT: " version " -->"; next }
  { print }
  END { if (count != 1) exit 2 }
' "$entry_target" > "$temporary"; then
  rm -f "$temporary"
  echo "ENTRYPOINT: mise à jour atomique du marqueur impossible" >&2
  exit 1
fi
mode=""
if mode="$(stat -c '%a' "$entry_target" 2>/dev/null)" && [[ "$mode" =~ ^[0-7]{3,4}$ ]]; then
  :
else
  mode="$(stat -f '%Lp' "$entry_target" 2>/dev/null || true)"
fi
[[ "$mode" =~ ^[0-7]{3,4}$ ]] || { rm -f "$temporary"; echo "ENTRYPOINT: mode du point d'entrée illisible" >&2; exit 1; }
chmod "$mode" "$temporary"
mv -f "$temporary" "$entry_target"
echo "ENTRYPOINT: contrat Claude aligné sur $kit_version"
