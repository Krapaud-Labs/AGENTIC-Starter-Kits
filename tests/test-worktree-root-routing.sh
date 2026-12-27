#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
shared="$tmp/shared/.codex"
mkdir -p "$shared/scripts" "$shared/hooks" "$tmp/project"
cp "$root/starter-kit-codex/.codex/scripts/resolve-project-root.sh" "$shared/scripts/"
cp "$root/starter-kit-codex/.codex/hooks/hook-runtime.sh" "$shared/hooks/"
source "$shared/scripts/resolve-project-root.sh"
git -C "$tmp/project" init -q
git -C "$tmp/project" config user.email test@example.invalid
git -C "$tmp/project" config user.name test
touch "$tmp/project/tracked"
git -C "$tmp/project" add tracked
git -C "$tmp/project" -c commit.gpgsign=false commit -qm init
mkdir -p "$tmp/project/.git-worktrees"
git -C "$tmp/project" worktree add -qb feature/test "$tmp/project/.git-worktrees/current"
resolved="$(cd "$tmp/project/.git-worktrees/current" && kit_resolve_project_root "$shared")"
expected="$(cd "$tmp/project/.git-worktrees/current" && pwd -P)"
[ "$resolved" = "$expected" ] || { echo "ÉCHEC: worktree résolu vers $resolved, attendu $expected" >&2; exit 1; }
hook_root="$(cd "$shared/hooks" && pwd -P)"
resolved_hook="$(cd "$tmp/project/.git-worktrees/current" && bash -c 'source "$1/hook-runtime.sh"; printf "%s" "$project_root"' _ "$hook_root")"
[ "$resolved_hook" = "$expected" ] || { echo "ÉCHEC: hook runtime résolu vers $resolved_hook, attendu $expected" >&2; exit 1; }
explicit="$(KIT_PROJECT_ROOT="$tmp/project" kit_resolve_project_root "$shared")"
expected="$(cd "$tmp/project" && pwd -P)"
[ "$explicit" = "$expected" ]
echo 'Routage Git vers le worktree actif, sans confondre racine du kit'
