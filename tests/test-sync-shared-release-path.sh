#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
release_version="$(tr -d '[:space:]' < "$root/VERSION")"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/tmp" "$tmp/archive/AGENTIC-Starter-Kits-main"
printf '%s\n' "$release_version" > "$tmp/archive/AGENTIC-Starter-Kits-main/VERSION"
for kit in codex claude; do
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  cp -R "$root/starter-kit-$kit" "$tmp/archive/AGENTIC-Starter-Kits-main/starter-kit-$kit"
  source_kit="$tmp/archive/AGENTIC-Starter-Kits-main/starter-kit-$kit"
  # Keep the integration test local and deterministic. These final delivery hooks are
  # independently exercised by their own Git delivery and entrypoint tests.
  printf '#!/usr/bin/env bash\nexit 0\n' > "$source_kit/$hidden/scripts/deliver-workspace-update.sh"
  chmod +x "$source_kit/$hidden/scripts/deliver-workspace-update.sh"
done
tar -czf "$tmp/release.tar.gz" -C "$tmp/archive" AGENTIC-Starter-Kits-main
cat > "$tmp/bin/curl" <<'CURL'
#!/usr/bin/env bash
if [[ "$*" == *raw.githubusercontent.com/Krapaud-Labs/AGENTIC-Starter-Kits/main/VERSION* ]]; then
  printf '%s\n' "$release_version"
  exit 0
fi
if [[ "$*" == *archive/refs/heads/main.tar.gz* ]]; then
  cp "$KIT_TEST_ARCHIVE" "${@: -1}"
  exit 0
fi
exit 22
CURL
chmod +x "$tmp/bin/curl"
export release_version
for kit in codex claude; do
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  kit_home="$tmp/$kit/kits"
  kit_root="$kit_home/$kit/2.1.20"
  project="$tmp/$kit/project"
  mkdir -p "$kit_home/$kit/$release_version"
  printf 'preserve existing release data\n' > "$kit_home/$kit/$release_version/KEEP-ME"
  mkdir -p "$kit_root/$hidden/scripts" "$project/$hidden/scripts"
  cp "$root/starter-kit-$kit/$hidden/scripts/sync-workspace-kit.sh" "$root/starter-kit-$kit/$hidden/scripts/lock-utils.sh" "$kit_root/$hidden/scripts/"
  cat > "$kit_root/$hidden/scripts/git-source-utils.sh" <<'GIT'
kit_git_source_url() { :; }
kit_git_fetch_main() { return 1; }
kit_git_remote_version() { return 1; }
kit_git_remote_archive() { return 1; }
GIT
  printf 'kit_name = "%s"\nkit_version = "2.1.20"\nschema_version = 1\n' "$kit" > "$kit_root/$hidden/KIT.toml"
  cp "$root/starter-kit-$kit/$entry" "$kit_root/$entry"
  sed -i.bak 's/ENTRYPOINT-CONTRACT: 2.1.23/ENTRYPOINT-CONTRACT: 2.1.20/' "$kit_root/$entry"
  rm -f "$kit_root/$entry.bak"
  manifest_kit_home="$kit_home"
  [ "$kit" != claude ] || manifest_kit_home="../kits"
  printf 'orchestrator = "%s"\nkit_version = "2.1.20"\nsource = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$manifest_kit_home" > "$project/.workspace.toml"
  ln -s "$kit_root/$entry" "$project/$entry"
  ln -s "$kit_root/$hidden/KIT.toml" "$project/$hidden/KIT.toml"
  ln -s "$kit_root/$hidden/scripts/sync-workspace-kit.sh" "$project/$hidden/scripts/sync-workspace-kit.sh"
  printf '%s\n' '- execution_status: running' '- goal_status: active' > "$project/$hidden/RUNTIME-STATE.md"
  git -C "$project" init --quiet
  if ! (cd "$project" && PATH="$tmp/bin:$PATH" TMPDIR="$tmp/tmp" KIT_PROJECT_ROOT="$project" KIT_TEST_ARCHIVE="$tmp/release.tar.gz" bash "$project/$hidden/scripts/sync-workspace-kit.sh") >"$tmp/$kit.out" 2>"$tmp/$kit.err"; then cat "$tmp/$kit.out" "$tmp/$kit.err" >&2; exit 1; fi
  release="$kit_home/$kit/$release_version"
  if [ ! -d "$release" ] || [ -L "$release" ]; then cat "$tmp/$kit.out" "$tmp/$kit.err" >&2; exit 1; fi
  [ -L "$kit_root" ]
  [ "$(cd "$release" && pwd -P)" = "$(cd "$kit_root" && pwd -P)" ]
  if ! grep -qx "kit_version = \"$release_version\"" "$kit_root/$hidden/KIT.toml"; then cat "$kit_root/$hidden/KIT.toml" >&2; exit 1; fi
  grep -Fq 'KIT_SYNC_RELEASE: release' "$tmp/$kit.err"
  [ -f "$kit_home/$kit/backups/release-$release_version-"*/KEEP-ME ]
  grep -Fq 'Kit ' "$tmp/$kit.out"
  grep -qx -- '- execution_status: running' "$project/$hidden/RUNTIME-STATE.md"
  [ ! -e "$kit_root/$hidden/RUNTIME-STATE.md" ]
  if ! (cd "$project" && PATH="$tmp/bin:$PATH" TMPDIR="$tmp/tmp" KIT_PROJECT_ROOT="$project" KIT_TEST_ARCHIVE="$tmp/release.tar.gz" bash "$project/$hidden/scripts/sync-workspace-kit.sh") >"$tmp/$kit-second.out" 2>"$tmp/$kit-second.err"; then cat "$tmp/$kit-second.out" "$tmp/$kit-second.err" >&2; exit 1; fi
  if ! grep -Fq "déjà à jour et vérifié : $release_version" "$tmp/$kit-second.out"; then cat "$tmp/$kit-second.out" "$tmp/$kit-second.err" >&2; exit 1; fi
done
echo 'PASS: Codex and Claude create and verify the versioned shared release path after updating an older installation.'
