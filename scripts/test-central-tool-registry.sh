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
  grep -Fq 'npm\teslint' "$manifest"
  grep -Fq 'python\truff' "$manifest"
  test -f "$env_script"
  bash "$root/scripts/verify-central-tool-registry.sh" >/dev/null
done
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
(cd "$tmp" && AGENTIC_TOOLS_HOME="$tmp/tools" bash "$root/starter-kit-codex/.codex/scripts/ensure-tools.sh" git npm >/dev/null)
printf 'category\tname\tcommand\tsource\ncli\tgit\tgit\ttest\ncli\tnpm\tnpm\ttest\n' > "$tmp/manifest.tsv"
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
echo 'Registre central des outils OK'
