#!/usr/bin/env bash
set -euo pipefail
project_root="$(git rev-parse --show-toplevel)"
manifest="$project_root/.workspace.toml"
version="${1:?version requise}"
repo="$(git config --get remote.origin.url | sed -E 's#.*github.com[:/]([^/]+/[^/.]+)(\.git)?#\1#')"
[ -n "$repo" ] || { echo "Remote GitHub introuvable." >&2; exit 1; }
git fetch origin dev >/dev/null
tmp="$(mktemp -d)"
trap 'git worktree remove --force "$tmp" >/dev/null 2>&1 || rm -rf "$tmp"' EXIT
branch="chore/kit-update-$version"
branch_is_checked_out() {
  git worktree list --porcelain | grep -Fqx "branch refs/heads/$1"
}

branch_is_safe_to_reuse() {
  local candidate="$1" subject
  git show-ref --verify --quiet "refs/heads/$candidate" || return 1
  git merge-base --is-ancestor origin/dev "$candidate" || return 1
  while IFS= read -r subject; do
    [ "$subject" = "chore(kit): update shared kit to $version" ] || return 1
  done < <(git log --format=%s "origin/dev..$candidate")
  while IFS= read -r path; do
    [ "$path" = ".workspace.toml" ] || return 1
  done < <(git diff --name-only "origin/dev...$candidate")
  return 0
}

if git show-ref --verify --quiet "refs/heads/$branch"; then
  if branch_is_safe_to_reuse "$branch" && ! branch_is_checked_out "$branch"; then
    git worktree add --quiet "$tmp" "$branch"
    echo "Réutilisation de la branche locale de mise à jour $branch." >&2
  else
    base_suffix="$(git rev-parse --short origin/dev)"
    branch="$branch-recovery-$base_suffix"
    suffix=2
    while git show-ref --verify --quiet "refs/heads/$branch" || branch_is_checked_out "$branch"; do
      branch="chore/kit-update-$version-recovery-$base_suffix-$suffix"
      suffix=$((suffix + 1))
    done
    git worktree add --quiet -b "$branch" "$tmp" origin/dev
    echo "La branche existante est occupée ou contient d'autres changements; branche isolée créée: $branch." >&2
  fi
else
  git worktree add --quiet -b "$branch" "$tmp" origin/dev
fi
cp "$manifest" "$tmp/.workspace.toml"
git -C "$tmp" add .workspace.toml
if ! git -C "$tmp" diff --cached --quiet; then
  git -C "$tmp" -c user.name="Agentic Kit" -c user.email="agentic-kit@users.noreply.github.com" commit -m "chore(kit): update shared kit to $version" >/dev/null
fi
git -C "$tmp" push -u origin "$branch" >/dev/null
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  existing_pr="$(gh pr list --repo "$repo" --base dev --head "$branch" --state open --json number --jq '.[0].number // empty')"
  if [ -n "$existing_pr" ]; then
    echo "PR #$existing_pr déjà ouverte pour $branch."
  else
    gh pr create --repo "$repo" --base dev --head "$branch" --title "chore(kit): update shared kit to $version" --body "Mise à jour automatique de .workspace.toml vers le kit shared $version." >/dev/null
  fi
else
  echo "Branche poussée sans PR automatique : authentification gh requise pour créer la PR." >&2
fi
echo "PR de mise à jour préparée sur $branch vers dev."
