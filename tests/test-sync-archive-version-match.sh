#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/tmp" "$tmp/archive/AGENTIC-Starter-Kits-main"
printf '2.1.22\n' > "$tmp/archive/AGENTIC-Starter-Kits-main/VERSION"
for kit in codex claude; do
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  mkdir -p "$tmp/archive/AGENTIC-Starter-Kits-main/starter-kit-$kit/$hidden"
  printf 'kit_name = "%s"\nkit_version = "2.1.22"\nschema_version = 1\n' "$kit" > "$tmp/archive/AGENTIC-Starter-Kits-main/starter-kit-$kit/$hidden/KIT.toml"
done
tar -czf "$tmp/mismatched.tar.gz" -C "$tmp/archive" AGENTIC-Starter-Kits-main
cat > "$tmp/bin/curl" <<'CURL'
#!/usr/bin/env bash
if [[ "$*" == *raw.githubusercontent.com/Krapaud-Labs/AGENTIC-Starter-Kits/main/VERSION* ]]; then
  printf '2.1.23\n'
  exit 0
fi
if [[ "$*" == *archive/refs/heads/main.tar.gz* ]]; then
  cp "$KIT_TEST_ARCHIVE" "${@: -1}"
  exit 0
fi
exit 22
CURL
chmod +x "$tmp/bin/curl"
for kit in codex claude; do
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  kit_home="$tmp/$kit/kits"
  kit_root="$kit_home/$kit/2.1.20"
  project="$tmp/$kit/project"
  mkdir -p "$kit_root/$hidden/scripts" "$project"
  cp "$root/starter-kit-$kit/$hidden/scripts/sync-workspace-kit.sh" "$root/starter-kit-$kit/$hidden/scripts/lock-utils.sh" "$kit_root/$hidden/scripts/"
  cat > "$kit_root/$hidden/scripts/git-source-utils.sh" <<'GIT'
kit_git_source_url() { :; }
kit_git_fetch_main() { return 1; }
kit_git_remote_version() { return 1; }
kit_git_remote_archive() { return 1; }
GIT
  printf 'kit_name = "%s"\nkit_version = "2.1.20"\nschema_version = 1\n' "$kit" > "$kit_root/$hidden/KIT.toml"
  printf '# entry\n<!-- ENTRYPOINT-CONTRACT: 2.1.20 -->\n' > "$kit_root/$entry"
  printf 'orchestrator = "%s"\nkit_version = "2.1.20"\nsource = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$project/.workspace.toml"
  ln -s "$kit_root/$entry" "$project/$entry"
  git -C "$project" init --quiet
  status=0
  (cd "$project" && PATH="$tmp/bin:$PATH" TMPDIR="$tmp/tmp" KIT_PROJECT_ROOT="$project" KIT_TEST_ARCHIVE="$tmp/mismatched.tar.gz" bash "$kit_root/$hidden/scripts/sync-workspace-kit.sh") >"$tmp/$kit.out" 2>"$tmp/$kit.err" || status=$?
  [ "$status" -eq 21 ] || { echo "FAIL: $kit accepted a stale archive (status $status)" >&2; cat "$tmp/$kit.out" "$tmp/$kit.err" >&2; exit 1; }
  grep -Fq 'l’archive téléchargée ne correspond pas à la version distante vérifiée' "$tmp/$kit.err"
  [ "$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$project/.workspace.toml")" = 2.1.20 ]
  [ "$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$kit_root/$hidden/KIT.toml")" = 2.1.20 ]
done
echo 'PASS: Codex and Claude reject a downloaded archive whose embedded version differs from the verified remote version.'
