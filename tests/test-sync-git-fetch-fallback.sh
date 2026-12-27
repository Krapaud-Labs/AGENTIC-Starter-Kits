#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
source_bare="$tmp/source.git"
source_seed="$tmp/source-seed"
mkdir -p "$source_seed/starter-kit-codex/.codex/scripts" "$source_seed/starter-kit-claude/.claude/scripts"
printf '2.1.22\n' > "$source_seed/VERSION"
mkdir -p "$tmp/bin"
for kit in codex claude; do
  cat > "$tmp/bin/curl" <<'STUB'
#!/usr/bin/env bash
printf 'curl intentionally unavailable\n' >&2
exit 6
STUB
  chmod +x "$tmp/bin/curl"
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  source_config="$source_seed/starter-kit-$kit/$hidden"
  cp "$root/starter-kit-$kit/$hidden/scripts/git-source-utils.sh" "$source_config/scripts/git-source-utils.sh"
  printf 'kit_name = "%s"\nkit_version = "2.1.22"\nschema_version = 1\n' "$kit" > "$source_config/KIT.toml"
  printf '{}\n' > "$source_config/hooks.json"
  printf '# entry\n<!-- ENTRYPOINT-CONTRACT: 2.1.22 -->\n' > "$source_seed/starter-kit-$kit/$entry"
  for file in update-entrypoint-contract.sh validate-entrypoint.sh validate-agentic-contract.sh verify-billing-mode.sh validate-documentation.sh session-start-gate.sh hash-kit-contract.sh resolve-project-root.sh; do
    printf '#!/usr/bin/env bash\nexit 0\n' > "$source_config/scripts/$file"
    chmod +x "$source_config/scripts/$file"
  done
  printf '#!/usr/bin/env bash\nexit 0\n' > "$source_config/scripts/deliver-workspace-update.sh"
  chmod +x "$source_config/scripts/deliver-workspace-update.sh"
done
git init --bare --quiet "$source_bare"
git init --quiet -b main "$source_seed"
git -C "$source_seed" config user.name Kit-Test
git -C "$source_seed" config user.email kit-test@example.invalid
git -C "$source_seed" config commit.gpgsign false
git -C "$source_seed" add .
git -C "$source_seed" commit --quiet -m 'kit source 2.1.22'
git -C "$source_seed" remote add origin "$source_bare"
git -C "$source_seed" push --quiet origin main

mkdir -p "$tmp/bin"
cat > "$tmp/bin/curl" <<'STUB'
#!/usr/bin/env bash
printf 'curl intentionally unavailable\n' >&2
exit 6
STUB
cat > "$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
chmod +x "$tmp/bin/curl" "$tmp/bin/gh"

for kit in codex claude; do
  cat > "$tmp/bin/curl" <<'STUB'
#!/usr/bin/env bash
printf 'curl intentionally unavailable\n' >&2
exit 6
STUB
  chmod +x "$tmp/bin/curl"
  if [ "$kit" = codex ]; then hidden=.codex; entry=AGENTS.md; else hidden=.claude; entry=CLAUDE.md; fi
  project="$tmp/$kit-project"
  config="$project/$hidden"
  mkdir -p "$config/scripts"
  source_config="$root/starter-kit-$kit/$hidden"
  for file in check-kit-update.sh sync-workspace-kit.sh git-source-utils.sh lock-utils.sh python.sh tool-env.sh run-process-group-with-timeout.py hash-kit-contract.sh resolve-project-root.sh; do
    cp "$source_config/scripts/$file" "$config/scripts/"
  done
  chmod +x "$config/scripts/"*.sh
  cp "$source_config/KIT.toml" "$config/KIT.toml"
  sed -i.bak 's/^kit_version = .*/kit_version = "2.1.19"/' "$config/KIT.toml"
  rm -f "$config/KIT.toml.bak"
  printf '# entry\n<!-- ENTRYPOINT-CONTRACT: 2.1.19 -->\n' > "$project/$entry"
  printf 'orchestrator = "%s"\nkit_version = "2.1.19"\nsource = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "vendor"\n' "$kit" > "$project/.workspace.toml"
  git init --quiet "$project"

  check_status=0
  (cd "$project" && PATH="$tmp/bin:$PATH" AGENTIC_KIT_GIT_SOURCE_OVERRIDE="$source_bare" AGENTIC_KIT_CHECK_FORCE=1 bash "$config/scripts/check-kit-update.sh") >"$tmp/$kit-check.out" 2>"$tmp/$kit-check.err" || check_status=$?
  [ "$check_status" -eq 3 ] || { echo "FAIL: $kit check expected update exit 3, got $check_status" >&2; cat "$tmp/$kit-check.out" "$tmp/$kit-check.err" >&2; exit 1; }
  grep -Fq 'source: git-fetch' "$tmp/$kit-check.out" || { echo "FAIL: $kit checker did not record Git fallback provenance" >&2; cat "$tmp/$kit-check.out" "$tmp/$kit-check.err" >&2; exit 1; }

  if ! (cd "$project" && PATH="$tmp/bin:$PATH" AGENTIC_KIT_GIT_SOURCE_OVERRIDE="$source_bare" bash "$config/scripts/sync-workspace-kit.sh") >"$tmp/$kit-sync.out" 2>"$tmp/$kit-sync.err"; then cat "$tmp/$kit-sync.out" "$tmp/$kit-sync.err" >&2; exit 1; fi
  grep -Fq 'KIT_SYNC_SOURCE: archive récupérée via git-fetch' "$tmp/$kit-sync.err"
  grep -Fq 'kit_version = "2.1.22"' "$project/.workspace.toml"
  grep -Fq 'kit_version = "2.1.22"' "$config/KIT.toml"
  [ -f "$config/scripts/git-source-utils.sh" ]
  grep -Fq "Kit $([ "$kit" = codex ] && printf Codex || printf Claude) mis à jour : 2.1.19 -> 2.1.22" "$tmp/$kit-sync.out"

  archive_project="$tmp/$kit-archive-project"
  archive_config="$archive_project/$hidden"
  mkdir -p "$archive_config/scripts"
  cp "$source_config"/scripts/{sync-workspace-kit.sh,git-source-utils.sh,lock-utils.sh,python.sh,tool-env.sh,run-process-group-with-timeout.py,hash-kit-contract.sh,resolve-project-root.sh} "$archive_config/scripts/"
  chmod +x "$archive_config/scripts/"*.sh
  cp "$source_config/KIT.toml" "$archive_config/KIT.toml"
  sed -i.bak 's/^kit_version = .*/kit_version = "2.1.19"/' "$archive_config/KIT.toml"
  rm -f "$archive_config/KIT.toml.bak"
  printf '# entry\n<!-- ENTRYPOINT-CONTRACT: 2.1.19 -->\n' > "$archive_project/$entry"
  printf 'orchestrator = "%s"\nkit_version = "2.1.19"\nsource = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "vendor"\n' "$kit" > "$archive_project/.workspace.toml"
  git init --quiet "$archive_project"
  cat > "$tmp/bin/curl" <<'STUB'
#!/usr/bin/env bash
if [[ "$*" == *raw.githubusercontent.com/Krapaud-Labs/AGENTIC-Starter-Kits/main/VERSION* ]]; then
  printf '2.1.22\n'
  exit 0
fi
printf 'archive endpoint intentionally unavailable\n' >&2
exit 22
STUB
  chmod +x "$tmp/bin/curl"
  if ! (cd "$archive_project" && PATH="$tmp/bin:$PATH" AGENTIC_KIT_GIT_SOURCE_OVERRIDE="$source_bare" bash "$archive_config/scripts/sync-workspace-kit.sh") >"$tmp/$kit-archive-sync.out" 2>"$tmp/$kit-archive-sync.err"; then
    cat "$tmp/$kit-archive-sync.out" "$tmp/$kit-archive-sync.err" >&2
    exit 1
  fi
  grep -Fq 'KIT_SYNC_SOURCE: archive récupérée via git-fetch' "$tmp/$kit-archive-sync.err"
  grep -Fq 'kit_version = "2.1.22"' "$archive_project/.workspace.toml"
done

echo 'PASS: Codex et Claude vérifient puis synchronisent le kit via un fetch Git borné quand curl et gh échouent.'
