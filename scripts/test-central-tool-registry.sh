#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bash "$root/scripts/verify-central-tool-registry.sh"
for kit in codex claude; do
  hidden=".$kit"
  script="$root/starter-kit-$kit/$hidden/scripts/ensure-tools.sh"
  env_script="$root/starter-kit-$kit/$hidden/scripts/tool-env.sh"
  manifest="$root/starter-kit-$kit/$hidden/tool-manifest.tsv"
  bash -n "$script" "$env_script"
  bash -n "$root/starter-kit-$kit/.$kit/scripts/repair-git-index-lock.sh"
  bash -n "$root/starter-kit-$kit/.$kit/hooks/session-start.sh"
  grep -q 'AGENTIC_TOOLS_HOME' "$script"
  grep -q 'AGENTIC_NPM_PREFIX' "$script"
  grep -q -- '--python' "$script"
  awk -F '\t' '$1 == "npm" && $2 == "eslint" && $3 == "eslint" && $5 == "task" { npm = 1 } $1 == "python" && $2 == "ruff" && $3 == "ruff" && $5 == "task" { python = 1 } $3 == "python3" && $5 == "session" { runtime = 1 } END { exit !(npm && python && runtime) }' "$manifest"
  test -f "$env_script"
  bash "$root/scripts/verify-central-tool-registry.sh" >/dev/null
done
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
(cd "$tmp" && AGENTIC_TOOLS_HOME="$tmp/tools" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" git npm >/dev/null)
printf 'category\tname\tcommand\tinstall_hint\tscope\ncli\tgit\tgit\ttest\tsession\ncli\tnpm\tnpm\ttest\ttask\n' > "$tmp/manifest.tsv"
(cd "$tmp" && env -u config AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tmp/tools" AGENTIC_TOOL_MANIFEST="$tmp/manifest.tsv" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" --bootstrap >/dev/null 2>&1 || test "$?" -eq 4)
test -s "$tmp/tools/registry.tsv"
fallback_tmp="$tmp/readonly"
mkdir -p "$fallback_tmp"
chmod a-w "$fallback_tmp"
fallback_output="$(cd "$tmp" && AGENTIC_TOOLS_HOME="$fallback_tmp" TMPDIR="$tmp" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" git 2>&1)"
grep -Fq 'Registre central' <<< "$fallback_output"
fallback_registry="$tmp/agentic-starter-kits/registry.tsv"
grep -Fq $'git\t' "$fallback_registry"
(cd "$tmp" && AGENTIC_TOOLS_HOME="$tmp/tools" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" git >/dev/null) &
registry_pid_a=$!
(cd "$tmp" && AGENTIC_TOOLS_HOME="$tmp/tools" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" npm >/dev/null) &
registry_pid_b=$!
wait "$registry_pid_a"
wait "$registry_pid_b"
awk -F '\t' 'NR == 1 || NF == 5' "$tmp/tools/registry.tsv" >/dev/null
test ! -e "$tmp/tools/registry.tsv.lock"
git init -q "$tmp/repo"
git -C "$tmp/repo" checkout -q -b feat/lock-test
touch "$tmp/repo/.git/index.lock"
(cd "$tmp/repo" && bash "$root/starter-kit-codex/.codex/scripts/repair-git-index-lock.sh" >/dev/null)
test ! -e "$tmp/repo/.git/index.lock"
# Les outils de tâche restent silencieux au démarrage et ne sont vérifiés que sur demande.
cat > "$tmp/task-only.tsv" <<'MANIFEST'
category	name	command	install_hint	scope
npm	eslint	eslint	shared-npm	task
MANIFEST
(cd "$tmp" && AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tmp/task-tools" AGENTIC_TOOL_MANIFEST="$tmp/task-only.tsv" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" --bootstrap >/dev/null)
if (cd "$tmp" && AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tmp/task-tools" AGENTIC_TOOL_MANIFEST="$tmp/task-only.tsv" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" --bootstrap --require eslint >/dev/null 2>&1); then
  echo 'ECHEC: l’outil de tâche absent n’a pas demandé de consentement' >&2
  exit 1
else
  task_status=$?
fi
[ "$task_status" -eq 4 ] || { echo "ECHEC: l’outil de tâche n’a pas transmis waiting-for-user ($task_status)" >&2; exit 1; }
if (cd "$tmp" && AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tmp/direct-install-tools" AGENTIC_TOOL_MANIFEST="$tmp/task-only.tsv" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" --npm eslint >/dev/null 2>&1); then
  echo 'ECHEC: --npm a installé sans passer par le consentement' >&2
  exit 1
else
  direct_install_status=$?
fi
[ "$direct_install_status" -eq 4 ] || { echo "ECHEC: --npm sans consentement n’a pas attendu ($direct_install_status)" >&2; exit 1; }
test ! -e "$tmp/direct-install-tools/npm/bin/eslint"

# Un bootstrap sans runtime Python doit demander l'accord, puis installer
# uv et Python dans le registre partagé uniquement après --install.
mock_bin="$tmp/mock-bin"
mkdir -p "$mock_bin"
cat > "$mock_bin/uv" <<'UV'
#!/usr/bin/env bash
set -euo pipefail
if [ "${1:-}" = "--version" ]; then echo 'uv mock 0.1'; exit 0; fi
if [ "${1:-}" = python ] && [ "${2:-}" = install ] && [ "${3:-}" = 3.12 ]; then
  mkdir -p "$UV_PYTHON_BIN_DIR"
  cat > "$UV_PYTHON_BIN_DIR/python3.12" <<'PYTHON'
#!/usr/bin/env bash
if [ "${1:-}" = "--version" ]; then echo 'Python 3.12.0'; exit 0; fi
if [ "${1:-}" = "-c" ]; then exit 0; fi
exit 0
PYTHON
  chmod +x "$UV_PYTHON_BIN_DIR/python3.12"
  echo installed >> "$FAKE_UV_LOG"
  exit 0
fi
echo "Commande uv inattendue: $*" >&2
exit 2
UV
chmod +x "$mock_bin/uv"
# Masquer tout Python récent de l'hôte pour rendre le scénario 3.9 déterministe.
for python_name in python python3 py; do
  printf '#!/usr/bin/env bash\nexit 1\n' > "$mock_bin/$python_name"
  chmod +x "$mock_bin/$python_name"
done
for minor in $(seq 11 20); do
  printf '#!/usr/bin/env bash\nexit 1\n' > "$mock_bin/python3.$minor"
  chmod +x "$mock_bin/python3.$minor"
done
for command_name in git rg jq gh node npm; do
  command -v "$command_name" >/dev/null 2>&1 && continue
  printf '#!/usr/bin/env bash\nprintf "%s mock\n" --version\n' "$command_name" > "$mock_bin/$command_name"
  chmod +x "$mock_bin/$command_name"
done
printf 'category\tname\tcommand\tinstall_hint\tscope\nruntime\tuv\tuv\tshared\ttask\nruntime\tpython3\tpython3\tuv-central\tsession\n' > "$tmp/python-runtime.tsv"
for kit in codex claude; do
  hidden=".$kit"
  tools_script="$root/starter-kit-$kit/$hidden/scripts/ensure-tools.sh"
  python_script="$root/starter-kit-$kit/$hidden/scripts/python.sh"
  tools_home="$tmp/python-tools-$kit"
  fake_uv_log="$tmp/fake-uv-$kit.log"
  export FAKE_UV_LOG="$fake_uv_log"
  if (cd "$tmp" && PATH="$mock_bin:$PATH" AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tools_home" AGENTIC_TOOL_MANIFEST="$tmp/python-runtime.tsv" bash "$tools_script" --bootstrap >/dev/null 2>&1); then
    echo "ECHEC: bootstrap Python a continue sans consentement pour $kit" >&2
    exit 1
  else
    bootstrap_status=$?
  fi
  [ "$bootstrap_status" -eq 4 ] || { echo "ECHEC: bootstrap Python n'a pas transmis waiting-for-user pour $kit ($bootstrap_status)" >&2; exit 1; }
  test ! -s "$fake_uv_log" || { echo "ECHEC: le bootstrap a installé Python avant consentement pour $kit" >&2; exit 1; }
  test ! -x "$tools_home/python/bin/python3.12" || { echo "ECHEC: Python installé avant consentement pour $kit" >&2; exit 1; }
  if (cd "$tmp" && PATH="$mock_bin:$PATH" AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tools_home" AGENTIC_TOOL_MANIFEST="$tmp/python-runtime.tsv" bash "$tools_script" --install >/dev/null 2>&1); then
    echo "ECHEC: --install a ignoré l’absence de réponse utilisateur pour $kit" >&2
    exit 1
  else
    unapproved_status=$?
  fi
  [ "$unapproved_status" -eq 4 ] || { echo "ECHEC: --install non approuvé n’a pas demandé de consentement pour $kit ($unapproved_status)" >&2; exit 1; }
  test ! -s "$fake_uv_log" || { echo "ECHEC: --install a provisionné Python sans consentement pour $kit" >&2; exit 1; }
  declined_project="$tmp/declined-$kit"
  mkdir -p "$declined_project/.$kit"
  git init -q "$declined_project"
  cat > "$declined_project/.$kit/RUNTIME-STATE.md" <<'RUNTIME'
# Runtime
- execution_status: running
- session_status: active
- goal_status: active
- current_action: user-response-install-tools-python3
- next_action: skip-missing-tools
- pending_request_id: resolved
- user_response_id: skip
- required_action_status: resolved
RUNTIME
  if (cd "$declined_project" && PATH="$mock_bin:$PATH" AGENTIC_TOOLS_HOME="$tools_home" AGENTIC_TOOL_MANIFEST="$tmp/python-runtime.tsv" bash "$tools_script" --install >/dev/null 2>&1); then
    echo "ECHEC: --install a ignoré le refus utilisateur pour $kit" >&2
    exit 1
  else
    declined_status=$?
  fi
  [ "$declined_status" -eq 5 ] || { echo "ECHEC: --install n’a pas respecté le refus pour $kit ($declined_status)" >&2; exit 1; }
  test ! -s "$fake_uv_log" || { echo "ECHEC: le refus a tout de même provisionné Python pour $kit" >&2; exit 1; }
  consented_project="$tmp/consented-$kit"
  mkdir -p "$consented_project/.$kit"
  git init -q "$consented_project"
  cat > "$consented_project/.$kit/RUNTIME-STATE.md" <<'RUNTIME'
# Runtime
- execution_status: running
- session_status: active
- goal_status: active
- current_action: user-response-install-tools-python3
- next_action: install-approved-tools
- pending_request_id: resolved
- user_response_id: install
- required_action_status: resolved
RUNTIME
  (cd "$consented_project" && PATH="$mock_bin:$PATH" AGENTIC_TOOLS_HOME="$tools_home" AGENTIC_TOOL_MANIFEST="$tmp/python-runtime.tsv" bash "$tools_script" --install >/dev/null)
  test -x "$tools_home/python/bin/python3.12"
  grep -Fq $'python3\t' "$tools_home/registry.tsv"
  grep -Fq -- '- user_response_id: consumed' "$consented_project/.$kit/RUNTIME-STATE.md"
  (cd "$tmp" && PATH="$mock_bin:$PATH" AGENTIC_TOOLS_HOME="$tools_home" bash "$python_script" -c 'import sys')
  rm -f "$tools_home/python/bin/python3.12"
  installs_before="$(wc -l < "$fake_uv_log")"
  if (cd "$consented_project" && PATH="$mock_bin:$PATH" AGENTIC_NON_INTERACTIVE=true AGENTIC_TOOLS_HOME="$tools_home" AGENTIC_TOOL_MANIFEST="$tmp/python-runtime.tsv" bash "$tools_script" --install >/dev/null 2>&1); then
    echo "ECHEC: une ancienne approbation a autorisé une réinstallation pour $kit" >&2
    exit 1
  else
    replay_status=$?
  fi
  [ "$replay_status" -eq 4 ] || { echo "ECHEC: l’approbation consommée n’a pas été redemandée pour $kit ($replay_status)" >&2; exit 1; }
  [ "$(wc -l < "$fake_uv_log")" -eq "$installs_before" ] || { echo "ECHEC: une approbation ancienne a été réutilisée pour $kit" >&2; exit 1; }
done

# L'initialisation directe doit échouer avant la première mutation si Python
# 3.11+ est absent, au lieu de laisser un profil ou un .gitignore partiel.
for kit in codex claude; do
  hidden=".$kit"
  source_root="$root/starter-kit-$kit/$hidden"
  project="$tmp/no-python-project-$kit"
  project_config="$project/$hidden"
  command_bin="$tmp/no-python-bin-$kit"
  tools_home="$tmp/no-python-tools-$kit"
  mkdir -p "$project_config/scripts" "$command_bin" "$tools_home"
  git init -q "$project"
  printf 'user-entry\n' > "$project/.gitignore"
  cp "$source_root/scripts/init-project.sh" "$source_root/scripts/python.sh" "$source_root/scripts/tool-env.sh" "$project_config/scripts/"
  for command_name in bash git dirname; do
    command_path="$(command -v "$command_name")"
    ln -s "$command_path" "$command_bin/$command_name"
  done
  cat > "$command_bin/python3" <<'PYTHON39'
#!/bin/sh
exit 1
PYTHON39
  chmod +x "$command_bin/python3"
  before="$(shasum -a 256 "$project/.gitignore" | cut -d' ' -f1)"
  if (cd "$project" && PATH="$command_bin" AGENTIC_TOOLS_HOME="$tools_home" bash "$project_config/scripts/init-project.sh" --updates off >"$tmp/no-python-$kit.log" 2>&1); then
    echo "ECHEC: l'initialisation a continué sans Python 3.11+ pour $kit" >&2
    exit 1
  else
    init_status=$?
  fi
  [ "$init_status" -eq 4 ] || { echo "ECHEC: le préflight Python n'a pas transmis le statut d'attente pour $kit ($init_status)" >&2; exit 1; }
  grep -q 'arrêtée avant toute modification' "$tmp/no-python-$kit.log"
  after="$(shasum -a 256 "$project/.gitignore" | cut -d' ' -f1)"
  [ "$before" = "$after" ]
  test ! -e "$project_config/project-profile.toml"
done

echo 'Registre central des outils OK'
