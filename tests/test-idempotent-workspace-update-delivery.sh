#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_script="$root/starter-kit-codex/.codex/scripts/deliver-workspace-update.sh"
claude_script="$root/starter-kit-claude/.claude/scripts/deliver-workspace-update.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git config --file "$tmp/test-gitconfig" commit.gpgsign false
export GIT_CONFIG_GLOBAL="$tmp/test-gitconfig"

cmp -s "$source_script" "$claude_script" || { echo "Les scripts Codex et Claude divergent." >&2; exit 1; }
bash -n "$source_script"

setup_repo() {
  local name="$1" bare="$tmp/$1.git" seed="$tmp/$1-seed" clone="$tmp/$1-project"
  git init --bare --quiet "$bare"
  git --git-dir="$bare" symbolic-ref HEAD refs/heads/dev
  git init --quiet -b dev "$seed"
  git -C "$seed" config user.name Test
  git -C "$seed" config user.email test@example.invalid
  git -C "$seed" config commit.gpgsign false
  printf 'orchestrator = "codex"\nkit_version = "2.1.14"\nsource = "https://github.com/org/repo"\n' > "$seed/.workspace.toml"
  git -C "$seed" add .workspace.toml
  git -C "$seed" commit -m baseline --quiet
  git -C "$seed" remote add origin "$bare"
  git -C "$seed" push origin dev --quiet
  git clone --quiet "$bare" "$clone"
  git -C "$clone" checkout -q dev
  git -C "$clone" config user.name Test
  git -C "$clone" config user.email test@example.invalid
  mkdir -p "$tmp/bin"
  cat > "$tmp/bin/gh" <<'EOF'
#!/usr/bin/env bash
exit 1
EOF
  chmod +x "$tmp/bin/gh"
  printf '%s\n' "$clone" "$bare"
}

fixture="$(setup_repo reusable)"
project="${fixture%%$'\n'*}"
bare="${fixture#*$'\n'}"
branch="chore/kit-update-2.1.16"
git -C "$project" branch "$branch" origin/dev
printf 'orchestrator = "codex"\nkit_version = "2.1.16"\nsource = "https://github.com/org/repo"\n' > "$project/.workspace.toml"
(cd "$project" && PATH="$tmp/bin:$PATH" bash "$source_script" 2.1.16)
git --git-dir="$bare" show "refs/heads/$branch:.workspace.toml" | grep -Fq 'kit_version = "2.1.16"'

fixture="$(setup_repo occupied)"
project="${fixture%%$'\n'*}"
bare="${fixture#*$'\n'}"
branch="chore/kit-update-2.1.16"
occupied="$tmp/occupied-worktree"
git -C "$project" branch "$branch" origin/dev
git -C "$project" worktree add --quiet "$occupied" "$branch"
printf 'keep this local work\n' > "$occupied/owner-work.txt"
printf 'orchestrator = "codex"\nkit_version = "2.1.16"\nsource = "https://github.com/org/repo"\n' > "$project/.workspace.toml"
(cd "$project" && PATH="$tmp/bin:$PATH" bash "$source_script" 2.1.16 2>&1 | tee "$tmp/occupied.log")
grep -Fq 'branche isolée créée: chore/kit-update-2.1.16-recovery-' "$tmp/occupied.log"
grep -Fq 'keep this local work' "$occupied/owner-work.txt"
git --git-dir="$bare" for-each-ref --format='%(refname:short)' refs/heads | grep -Fq 'chore/kit-update-2.1.16-recovery-'

echo "Livraison de mise à jour réentrante Codex/Claude: OK"
