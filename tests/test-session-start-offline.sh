#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
temporary="$(mktemp -d)"
trap 'rm -rf "$temporary"' EXIT
for kit in codex claude; do
  if [ "$kit" = codex ]; then config_name=".codex"; entry_name="AGENTS.md"; else config_name=".claude"; entry_name="CLAUDE.md"; fi
  source_config="$repo_root/starter-kit-$kit/$config_name"
  case_root="$temporary/$kit"
  mkdir -p "$case_root/project/$config_name/scripts" "$case_root/bin"
  project="$case_root/project"; config="$project/$config_name"
  for file in session-start-gate.sh hash-kit-contract.sh update-entrypoint-contract.sh check-kit-update.sh git-source-utils.sh lock-utils.sh resolve-project-root.sh; do cp "$source_config/scripts/$file" "$config/scripts/"; done
  cp "$source_config/KIT.toml" "$config/KIT.toml"
  local_version="$(sed -n 's/^kit_version = "\([^"]*\)"/\1/p' "$config/KIT.toml")"
  shared_home="$case_root/shared-kits"
  shared_root="$shared_home/$kit/$local_version"
  mkdir -p "$shared_root/$config_name"
  cp "$repo_root/starter-kit-$kit/$entry_name" "$shared_root/$entry_name"
  cp "$config/KIT.toml" "$shared_root/$config_name/KIT.toml"
  printf 'source = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "shared"\nkit_home = "%s"\n' "$shared_home" > "$project/.workspace.toml"
  ln -s "$shared_root/$entry_name" "$project/$entry_name"
  git init --quiet "$project"
  cat > "$config/scripts/ensure-tools.sh" <<'STUB'
#!/usr/bin/env bash
exit 0
STUB
  cat > "$config/scripts/validate-agentic-contract.sh" <<'STUB'
#!/usr/bin/env bash
printf 'validated\n' > "$KIT_TEST_PROJECT/contract-ran"
STUB
  chmod +x "$config/scripts/ensure-tools.sh" "$config/scripts/validate-agentic-contract.sh"
  cat > "$case_root/bin/curl" <<'STUB'
#!/usr/bin/env bash
printf 'curl\n' >> "$KIT_TEST_CALLS"
printf 'Could not resolve host\n' >&2
exit 6
STUB
  cat > "$case_root/bin/gh" <<'STUB'
#!/usr/bin/env bash
printf 'gh\n' >> "$KIT_TEST_CALLS"
if [ "$KIT_TEST_GH_MODE" = success ]; then printf '%s' "$KIT_TEST_VERSION" | /usr/bin/base64 | tr -d '\n'; exit 0; fi
exit 1
STUB
  chmod +x "$case_root/bin/curl" "$case_root/bin/gh"
  local_version="$(sed -n 's/^kit_version = "\([^"]*\)"/\1/p' "$config/KIT.toml")"
  export KIT_TEST_PROJECT="$project" KIT_TEST_CALLS="$case_root/calls" KIT_TEST_VERSION="$local_version"
  export KIT_TEST_GH_MODE=unavailable KIT_SYNC_RETRY_AFTER_SECONDS=3600 AGENTIC_KIT_GIT_TIMEOUT_SECONDS=1
  (cd "$project" && PATH="$case_root/bin:$PATH" bash "$config/scripts/session-start-gate.sh") >"$case_root/first.out" 2>"$case_root/first.err"
  grep -Fq 'verification_mode=local-fallback' "$config/.session-kit-validated"
  grep -Fq 'reason=remote-check-unavailable' "$config/.kit-sync-diagnostic"
  grep -Fq 'GitHub CLI et fetch Git borné absents ou indisponibles' "$config/.kit-sync-diagnostic"
  [ -f "$project/contract-ran" ] || { echo "Le kit $kit n'a pas terminé la porte locale hors ligne." >&2; exit 1; }
  grep -Fq 'failed_at=' "$config/.sync-attempted"
  (cd "$project" && PATH="$case_root/bin:$PATH" bash "$config/scripts/session-start-gate.sh") >"$case_root/second.out" 2>"$case_root/second.err"
  [ "$(wc -l < "$KIT_TEST_CALLS" | tr -d ' ')" = 2 ] || { echo "Le kit $kit a relancé le réseau pendant le délai de reprise." >&2; cat "$KIT_TEST_CALLS" >&2; exit 1; }
  grep -Fq 'verification_mode=local-fallback' "$config/.session-kit-validated"
  grep -Fq 'KIT-SESSION: échec réseau récent' "$case_root/second.err"

  gh_root="$temporary/$kit-gh"; mkdir -p "$gh_root/project/$config_name/scripts"
  gh_project="$gh_root/project"; gh_config="$gh_project/$config_name"
  for file in session-start-gate.sh hash-kit-contract.sh update-entrypoint-contract.sh check-kit-update.sh git-source-utils.sh lock-utils.sh resolve-project-root.sh ensure-tools.sh validate-agentic-contract.sh; do cp "$config/scripts/$file" "$gh_config/scripts/"; done
  cp "$config/KIT.toml" "$gh_config/KIT.toml"
  gh_shared_home="$gh_root/shared-kits"
  gh_shared_root="$gh_shared_home/$kit/$local_version"
  mkdir -p "$gh_shared_root/$config_name"
  cp "$repo_root/starter-kit-$kit/$entry_name" "$gh_shared_root/$entry_name"
  cp "$gh_config/KIT.toml" "$gh_shared_root/$config_name/KIT.toml"
  ln -s "$gh_shared_root/$entry_name" "$gh_project/$entry_name"
  printf 'source = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"\nkit_mode = "shared"\nkit_home = "%s"\n' "$gh_shared_home" > "$gh_project/.workspace.toml"
  git init --quiet "$gh_project"
  export KIT_TEST_PROJECT="$gh_project" KIT_TEST_CALLS="$gh_root/calls" KIT_TEST_GH_MODE=success
  (cd "$gh_project" && PATH="$case_root/bin:$PATH" bash "$gh_config/scripts/session-start-gate.sh") >"$gh_root/run.out" 2>"$gh_root/run.err"
  grep -Fq 'verification_mode=remote-verified' "$gh_config/.session-kit-validated"
  grep -Fq gh "$gh_root/calls"
  grep -Fq curl "$gh_root/calls"
done
echo "Démarrage hors ligne, temporisation réseau et secours GitHub CLI Codex/Claude: OK"
