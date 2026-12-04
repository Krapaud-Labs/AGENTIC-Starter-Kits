#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export AGENTIC_KIT_HOME="$tmp/shared-kits"
export AGENTIC_TOOLS_HOME="$tmp/shared-tools"

run_install() {
  local target="$1" mode="$2" url="${3:-}"
  mkdir -p "$target" "$tmp/briefs"
  local args=(bash "$root/install.sh" --kit codex --mode shared --target "$target" --briefs-root "$tmp/briefs" --langfuse "$mode" --force)
  [ -n "$url" ] && args+=(--langfuse-url "$url")
  "${args[@]}" >/dev/null
}

local_target="$tmp/local"
run_install "$local_target" local
grep -Fq 'deployment = "local"' "$local_target/.workspace.toml"
grep -Fq 'base_url = "http://localhost:3000"' "$local_target/.workspace.toml"
test -f "$local_target/.agentic/observability/langfuse.toml"
test -f "$local_target/.agentic/observability/langfuse.env.example"
grep -Fq '.agentic/observability/*.env' "$local_target/.gitignore"

vps_target="$tmp/vps"
run_install "$vps_target" vps https://langfuse.example.test
grep -Fq 'deployment = "vps"' "$vps_target/.workspace.toml"
grep -Fq 'base_url = "https://langfuse.example.test"' "$vps_target/.workspace.toml"

existing_target="$tmp/existing"
run_install "$existing_target" off
cp "$root/starter-kit-codex/.codex/scripts/configure-langfuse.sh" "$existing_target/.codex/scripts/configure-langfuse.sh"
chmod +x "$existing_target/.codex/scripts/configure-langfuse.sh"
(cd "$existing_target" && bash .codex/scripts/configure-langfuse.sh --mode local)
grep -Fq 'provider = "langfuse"' "$existing_target/.workspace.toml"
grep -Fq 'deployment = "local"' "$existing_target/.workspace.toml"
test -f "$existing_target/.agentic/observability/langfuse.toml"
(cd "$existing_target" && bash .codex/scripts/configure-langfuse.sh --mode off)
grep -Fq 'provider = "none"' "$existing_target/.workspace.toml"

if bash "$root/install.sh" --kit codex --mode shared --target "$tmp/invalid" --briefs-root "$tmp/briefs" --langfuse vps --langfuse-url http://unsafe.example.test >/dev/null 2>&1; then
  echo 'ECHEC: une URL VPS HTTP a été acceptée' >&2
  exit 1
fi

echo 'langfuse-installation: OK'
