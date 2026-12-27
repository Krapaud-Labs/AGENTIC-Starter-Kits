#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/gnu-bin"
cat > "$tmp/gnu-bin/stat" <<'STAT'
#!/usr/bin/env bash
if [ "$1" = -c ] && [ "$2" = %a ]; then printf '644\n'; exit 0; fi
exit 1
STAT
chmod +x "$tmp/gnu-bin/stat"

for kit in codex claude; do
  hidden=".$kit"
  if [ "$kit" = codex ]; then entry_name=AGENTS.md; else entry_name=CLAUDE.md; fi
  source_kit="$root/starter-kit-$kit"
  source_config="$source_kit/$hidden"
  version="$(sed -n 's/^kit_version = "\([^"]*\)"/\1/p' "$source_config/KIT.toml")"
  kit_home="$tmp/$kit/shared-kits"
  active="$kit_home/$kit/$version"
  old="$kit_home/$kit/2.1.12"
  project="$tmp/$kit/project"
  mkdir -p "$active/$hidden/scripts" "$old" "$project/$hidden"
  active="$(cd -- "$active" && pwd -P)"
  cp "$source_kit/$entry_name" "$active/$entry_name"
  cp "$source_config/KIT.toml" "$active/$hidden/KIT.toml"
  cp "$source_config/scripts/update-entrypoint-contract.sh" "$active/$hidden/scripts/"
  cp "$source_config/scripts/validate-entrypoint.sh" "$active/$hidden/scripts/"
  printf '%s\n' '<!-- ENTRYPOINT-CONTRACT: 2.1.12 -->' 'old shared target must remain intact' > "$old/$entry_name"
  printf 'orchestrator = "%s"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$project/.workspace.toml"
  ln -s "$old/$entry_name" "$project/$entry_name"

  if KIT_PROJECT_ROOT="$project" bash "$active/$hidden/scripts/validate-entrypoint.sh" >/dev/null 2>&1; then
    echo "FAIL: $kit validator accepted an entrypoint symlink to an older kit" >&2
    exit 1
  fi
  KIT_PROJECT_ROOT="$project" bash "$active/$hidden/scripts/update-entrypoint-contract.sh" >/dev/null
  [ "$(readlink "$project/$entry_name")" = "$active/$entry_name" ] || {
    echo "FAIL: $kit did not repoint the symlink to the current shared kit" >&2; exit 1;
  }
  [ "$(cat "$old/$entry_name")" = "$(printf '%s\n' '<!-- ENTRYPOINT-CONTRACT: 2.1.12 -->' 'old shared target must remain intact')" ] || {
    echo "FAIL: $kit modified the old shared kit target" >&2; exit 1;
  }
  KIT_PROJECT_ROOT="$project" bash "$active/$hidden/scripts/validate-entrypoint.sh" >/dev/null

  linked_script_project="$tmp/$kit/project-with-linked-script"
  mkdir -p "$linked_script_project/$hidden/scripts"
  printf 'orchestrator = "%s"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$linked_script_project/.workspace.toml"
  ln -s "$old/$entry_name" "$linked_script_project/$entry_name"
  ln -s "$active/$hidden/scripts/update-entrypoint-contract.sh" "$linked_script_project/$hidden/scripts/update-entrypoint-contract.sh"
  KIT_PROJECT_ROOT="$linked_script_project" bash "$linked_script_project/$hidden/scripts/update-entrypoint-contract.sh" >/dev/null
  [ "$(readlink "$linked_script_project/$entry_name")" = "$active/$entry_name" ] || {
    echo "FAIL: $kit did not resolve its shared update script symlink before repairing the entrypoint" >&2; exit 1;
  }
  KIT_PROJECT_ROOT="$linked_script_project" bash "$active/$hidden/scripts/validate-entrypoint.sh" >/dev/null

  regular_project="$tmp/$kit/regular-project"
  mkdir -p "$regular_project/$hidden"
  cp "$source_kit/$entry_name" "$regular_project/$entry_name"
  sed -i.bak 's/^<!-- ENTRYPOINT-CONTRACT:.*-->$/<!-- ENTRYPOINT-CONTRACT: stale -->/' "$regular_project/$entry_name"
  rm -f "$regular_project/$entry_name.bak"
  printf 'orchestrator = "%s"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$regular_project/.workspace.toml"
  PATH="$tmp/gnu-bin:$PATH" KIT_PROJECT_ROOT="$regular_project" bash "$active/$hidden/scripts/update-entrypoint-contract.sh" >/dev/null
  KIT_PROJECT_ROOT="$regular_project" bash "$active/$hidden/scripts/validate-entrypoint.sh" >/dev/null

  same_target_home="$tmp/$kit/current-kit-at-old-path"
  same_target="$same_target_home/$kit/2.1.12"
  same_project="$tmp/$kit/project-with-stale-marker"
  mkdir -p "$same_target/$hidden/scripts" "$same_project/$hidden"
  cp "$source_kit/$entry_name" "$same_target/$entry_name"
  cp "$source_config/KIT.toml" "$same_target/$hidden/KIT.toml"
  cp "$source_config/scripts/update-entrypoint-contract.sh" "$same_target/$hidden/scripts/"
  cp "$source_config/scripts/validate-entrypoint.sh" "$same_target/$hidden/scripts/"
  sed -i.bak 's/^<!-- ENTRYPOINT-CONTRACT:.*-->$/<!-- ENTRYPOINT-CONTRACT: 2.1.14 -->/' "$same_target/$entry_name"
  rm -f "$same_target/$entry_name.bak"
  printf 'orchestrator = "%s"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$same_target_home" > "$same_project/.workspace.toml"
  ln -s "$same_target/$entry_name" "$same_project/$entry_name"
  if KIT_PROJECT_ROOT="$same_project" bash "$same_target/$hidden/scripts/validate-entrypoint.sh" >/dev/null 2>&1; then
    echo "FAIL: $kit validator accepted a stale marker on the active symlink target" >&2
    exit 1
  fi
  KIT_PROJECT_ROOT="$same_project" bash "$same_target/$hidden/scripts/update-entrypoint-contract.sh" >/dev/null
  [ "$(readlink "$same_project/$entry_name")" = "$same_target/$entry_name" ] || {
    echo "FAIL: $kit changed the valid shared link while repairing its target marker" >&2; exit 1;
  }
  KIT_PROJECT_ROOT="$same_project" bash "$same_target/$hidden/scripts/validate-entrypoint.sh" >/dev/null
  [ "$(grep -c "^<!-- ENTRYPOINT-CONTRACT: $version -->$" "$same_target/$entry_name")" = 1 ] || {
    echo "FAIL: $kit did not write the exact current marker to the regular symlink target" >&2; exit 1;
  }
  [ ! -e "$same_target/$entry_name.bak" ] || { echo "FAIL: $kit left a backup artifact beside the shared entrypoint" >&2; exit 1; }

  aligned_project="$tmp/$kit/project-already-aligned-readonly"
  mkdir -p "$aligned_project/$hidden"
  printf 'orchestrator = "%s"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$aligned_project/.workspace.toml"
  ln -s "$active/$entry_name" "$aligned_project/$entry_name"
  chmod 444 "$active/$entry_name"
  aligned_before="$(shasum -a 256 "$active/$entry_name" | awk '{print $1}')"
  KIT_PROJECT_ROOT="$aligned_project" bash "$active/$hidden/scripts/update-entrypoint-contract.sh" >/dev/null
  aligned_after="$(shasum -a 256 "$active/$entry_name" | awk '{print $1}')"
  chmod 644 "$active/$entry_name"
  [ "$aligned_before" = "$aligned_after" ] || { echo "FAIL: $kit rewrote an already-aligned readonly entrypoint" >&2; exit 1; }
  [ "$(readlink "$aligned_project/$entry_name")" = "$active/$entry_name" ] || { echo "FAIL: $kit changed the already-aligned shared symlink" >&2; exit 1; }

  unmanaged_project="$tmp/$kit/project-with-external-link"
  unmanaged_target="$tmp/$kit/unmanaged/$entry_name"
  mkdir -p "$unmanaged_project/$hidden" "$(dirname -- "$unmanaged_target")"
  cp "$source_kit/$entry_name" "$unmanaged_target"
  printf 'orchestrator = "%s"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$unmanaged_project/.workspace.toml"
  ln -s "$unmanaged_target" "$unmanaged_project/$entry_name"
  if KIT_PROJECT_ROOT="$unmanaged_project" bash "$active/$hidden/scripts/update-entrypoint-contract.sh" >/dev/null 2>&1; then
    echo "FAIL: $kit rewrote a symlink outside the shared registry" >&2
    exit 1
  fi
  [ "$(readlink "$unmanaged_project/$entry_name")" = "$unmanaged_target" ] || {
    echo "FAIL: $kit changed an external symlink after rejecting it" >&2; exit 1;
  }
done

for kit in codex claude; do
  hidden=".$kit"
  grep -Fq 'bash "$script_dir/update-entrypoint-contract.sh"' "$root/starter-kit-$kit/$hidden/scripts/session-start-gate.sh" || {
    echo "FAIL: $kit startup gate does not run the entrypoint repair" >&2; exit 1;
  }
  bash -n "$root/starter-kit-$kit/$hidden/scripts/update-entrypoint-contract.sh"
  bash -n "$root/starter-kit-$kit/$hidden/scripts/validate-entrypoint.sh"
done

echo 'PASS: shared entrypoint symlink repair and exact-version validation for Codex and Claude'
