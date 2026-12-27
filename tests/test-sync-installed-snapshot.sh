#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/tmp"
cat > "$tmp/bin/curl" <<'CURL'
#!/usr/bin/env bash
if [[ "$*" == *raw.githubusercontent.com/Krapaud-Labs/AGENTIC-Starter-Kits/main/VERSION* ]]; then
  printf '2.1.22\n'
  exit 0
fi
printf 'archive intentionally unavailable\n' >&2
exit 22
CURL
chmod +x "$tmp/bin/curl"

for kit in codex claude; do
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  source_scripts="$root/starter-kit-$kit/$hidden/scripts"
  kit_home="$tmp/$kit/kits"
  make_fixture() {
    local version="$1" fixture="$2" kit_root project
    kit_root="$kit_home/$kit/$version"
    project="$tmp/$kit/$fixture-project"
    mkdir -p "$kit_root/$hidden/scripts" "$project"
    cp "$source_scripts/sync-workspace-kit.sh" "$source_scripts/lock-utils.sh" "$kit_root/$hidden/scripts/"
    cat > "$kit_root/$hidden/scripts/git-source-utils.sh" <<'GIT'
kit_git_source_url() { :; }
kit_git_fetch_main() { return 1; }
kit_git_remote_version() { return 1; }
kit_git_remote_archive() { return 1; }
GIT
    printf 'kit_name = "%s"\nkit_version = "%s"\nschema_version = 1\n' "$kit" "$version" > "$kit_root/$hidden/KIT.toml"
    printf '# entry\n<!-- ENTRYPOINT-CONTRACT: %s -->\n' "$version" > "$kit_root/$entry"
    printf 'orchestrator = "%s"\nkit_version = "2.1.22"\nsource = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "shared"\nkit_home = "%s"\n' "$kit" "$kit_home" > "$project/.workspace.toml"
    ln -s "$kit_root/$entry" "$project/$entry"
    mkdir -p "$project/$hidden/scripts"
    ln -s "$kit_root/$hidden/scripts/sync-workspace-kit.sh" "$project/$hidden/scripts/sync-workspace-kit.sh"
    git -C "$project" init --quiet
  }

  make_fixture 2.1.22 matching
  matching_project="$tmp/$kit/matching-project"
  if ! (cd "$matching_project" && PATH="$tmp/bin:$PATH" TMPDIR="$tmp/tmp" KIT_PROJECT_ROOT="$matching_project" bash "$matching_project/$hidden/scripts/sync-workspace-kit.sh") >"$tmp/$kit-matching.out" 2>"$tmp/$kit-matching.err"; then cat "$tmp/$kit-matching.out" "$tmp/$kit-matching.err" >&2; exit 1; fi
  grep -Fq "Kit $([ "$kit" = codex ] && printf Codex || printf Claude) déjà à jour et vérifié : 2.1.22" "$tmp/$kit-matching.out"

  make_fixture 2.1.20 stale
  stale_project="$tmp/$kit/stale-project"
  status=0
  (cd "$stale_project" && PATH="$tmp/bin:$PATH" TMPDIR="$tmp/tmp" KIT_PROJECT_ROOT="$stale_project" bash "$stale_project/$hidden/scripts/sync-workspace-kit.sh") >"$tmp/$kit-stale.out" 2>"$tmp/$kit-stale.err" || status=$?
  [ "$status" -eq 21 ] || { echo "FAIL: $kit stale shared snapshot returned $status instead of trying repair" >&2; cat "$tmp/$kit-stale.out" "$tmp/$kit-stale.err" >&2; exit 1; }
  grep -Fq 'KIT_SYNC_REPAIR:' "$tmp/$kit-stale.err"
  if grep -Fq 'déjà à jour et vérifié' "$tmp/$kit-stale.out"; then
    echo "FAIL: $kit claimed an outdated physical snapshot was current" >&2
    exit 1
  fi
  [ "$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$stale_project/.workspace.toml")" = 2.1.22 ]
  [ "$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$kit_home/$kit/2.1.20/$hidden/KIT.toml")" = 2.1.20 ]
  [ -L "$stale_project/$hidden/scripts/sync-workspace-kit.sh" ]
done

echo 'PASS: shared sync verifies physical kit version and link target for Codex and Claude; stale manifests never report success.'
