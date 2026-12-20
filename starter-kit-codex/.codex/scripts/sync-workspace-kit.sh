#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
kit_root="$(cd "$script_dir/.." && pwd)"
if project_root="$(git -C "${KIT_PROJECT_ROOT:-$PWD}" rev-parse --show-toplevel 2>/dev/null)" && [ -n "$project_root" ]; then
  :
else
  project_root="$(cd "$kit_root/.." && pwd)"
fi
manifest="$project_root/.workspace.toml"
source "$script_dir/lock-utils.sh"
source "$script_dir/git-source-utils.sh"
lock_parent="$(cd "$(dirname "$kit_root")" && pwd)"
lock_dir="$lock_parent/.sync-workspace-kit.lock"
legacy_lock_dir="$kit_root/.sync-workspace-kit.lock"
sync_lock_wait_seconds="${KIT_SYNC_LOCK_WAIT_SECONDS:-20}"
legacy_lock_deadline=$(( $(date +%s) + sync_lock_wait_seconds ))
while [ -d "$legacy_lock_dir" ]; do
  if KIT_LOCK_EMPTY_GRACE_SECONDS="${KIT_LEGACY_SYNC_LOCK_GRACE_SECONDS:-120}" kit_lock_reclaim "$legacy_lock_dir"; then
    echo "KIT_SYNC_RECOVERY: ancien verrou de synchronisation périmé récupéré." >&2
    break
  fi
  if [ "$(date +%s)" -ge "$legacy_lock_deadline" ]; then
    echo "KIT_SYNC_BLOCKED: un ancien verrou de synchronisation est encore actif ou ambigu; son état est conservé ($legacy_lock_dir)." >&2
    exit 22
  fi
  sleep 1
done
if ! kit_lock_acquire "$lock_dir" "$sync_lock_wait_seconds" "KIT_SYNC_BLOCKED" "une synchronisation shared"; then
  exit 22
fi
lock_token="$KIT_LOCK_TOKEN"
trap 'kit_lock_release "$lock_dir" "$lock_token" >/dev/null 2>&1 || true' EXIT
if [ ! -f "$manifest" ]; then
  cat > "$manifest" <<EOF
orchestrator = "codex"
kit_version = "$(sed -n 's/^kit_version = "\([^"]*\)"/\1/p' "$kit_root/KIT.toml")"
source = "https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits"
kit_mode = "shared"
kit_home = "${AGENTIC_KIT_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/agentic-starter-kits/kits}"
update_channel = "stable"
EOF
  echo "Manifest .workspace.toml initialisé dans $project_root" >&2
fi
source_url="$(sed -n 's/^source = "\(.*\)"/\1/p' "$manifest")"
[ -n "$source_url" ] || { echo "Source du kit absente du manifeste." >&2; exit 1; }
legacy_source="github.com/""krapaud/AGENTIC-Starter-Kits"
case "$source_url" in
  *"$legacy_source"*) source_url="https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits" ;;
esac
raw_base="${source_url/github.com/raw.githubusercontent.com}"
latest=""
remote_channel=""
git_source_dir=""
git_source_url=""
if latest_candidate="$(curl -fsSL --connect-timeout 5 --max-time 15 "$raw_base/main/VERSION" 2>/dev/null | tr -d '[:space:]')" && [ -n "$latest_candidate" ]; then
  latest="$latest_candidate"
  remote_channel="raw"
fi
if [ -z "$latest" ] && command -v gh >/dev/null 2>&1; then
  if latest_candidate="$(gh api 'repos/Krapaud-Labs/AGENTIC-Starter-Kits/contents/VERSION?ref=main' --jq .content 2>/dev/null | tr -d '\n' | base64 --decode 2>/dev/null | tr -d '[:space:]')" && [ -n "$latest_candidate" ]; then
    latest="$latest_candidate"
    remote_channel="github-api-via-gh"
  fi
fi
if [ -z "$latest" ] && command -v git >/dev/null 2>&1; then
  git_source_url="${AGENTIC_KIT_GIT_SOURCE_OVERRIDE:-$(kit_git_source_url "$source_url" 2>/dev/null || true)}"
  if [ -n "$git_source_url" ]; then
    git_source_dir="$(mktemp -d "${TMPDIR:-/tmp}/agentic-kit-source.XXXXXX")"
    if kit_git_fetch_main "$git_source_dir" "$git_source_url" main "$script_dir" "${AGENTIC_KIT_GIT_TIMEOUT_SECONDS:-15}" >/dev/null 2>&1; then
      latest="$(kit_git_remote_version "$git_source_dir")"
      if [ -n "$latest" ]; then remote_channel="git-fetch"; else rm -rf "$git_source_dir"; git_source_dir=""; fi
    else
      rm -rf "$git_source_dir"
      git_source_dir=""
    fi
  fi
fi
[ -n "$latest" ] || { echo "KIT_SYNC_BLOCKED: aucune version vérifiable via raw, GitHub CLI ou fetch Git borné." >&2; echo "KIT_SYNC_ACTION: conserver le kit installé et laisser le fallback local démarrer; retenter à la prochaine session." >&2; exit 20; }
if ! [[ "$latest" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$ ]]; then
  [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"
  echo "KIT_SYNC_BLOCKED: la version distante ne respecte pas SemVer." >&2
  exit 20
fi
installed="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$manifest")"
[ -n "$installed" ] || { [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"; echo "Version installée absente du manifeste." >&2; exit 1; }
[ "$installed" = "$latest" ] && { [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"; echo "Kit Codex déjà à jour : $installed (source: $remote_channel)"; exit 0; }
backup_parent="$(mktemp -d "${TMPDIR:-/tmp}/agentic-kit-backup.XXXXXX")"
backup_root="$backup_parent/kit-$installed-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_root"
printf 'prepared\n' > "$backup_root/operation.phase"
mkdir -p "$backup_root/codex-before-update"; rsync -a --exclude backups/ "$kit_root/" "$backup_root/codex-before-update/"
cp "$manifest" "$backup_root/workspace.toml.before-update"
tmp_dir=""
rollback_dir="$backup_root/codex-before-update"
cleanup() {
  status="$?"
  if [ "$status" -ne 0 ] && [ -d "$rollback_dir" ]; then
    echo "Échec de la mise à jour. Restauration du kit Codex précédent." >&2
    rsync -a --delete --exclude backups/ "$rollback_dir/" "$kit_root/"
    cp "$backup_root/workspace.toml.before-update" "$manifest"
  fi
  [ -z "$tmp_dir" ] || rm -rf "$tmp_dir"
  [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"
  kit_lock_release "$lock_dir" "$lock_token" >/dev/null 2>&1 || true
  exit "$status"
}
trap cleanup EXIT
tmp_dir="$(mktemp -d)"
archive="$tmp_dir/kit.tar.gz"
if ! curl -fsSL --connect-timeout 5 --max-time 30 -L "${source_url%/}/archive/refs/heads/main.tar.gz" -o "$archive"; then
  if [ -z "$git_source_dir" ] && command -v git >/dev/null 2>&1; then
    git_source_url="${AGENTIC_KIT_GIT_SOURCE_OVERRIDE:-$(kit_git_source_url "$source_url" 2>/dev/null || true)}"
    if [ -n "$git_source_url" ]; then
      git_source_dir="$(mktemp -d "${TMPDIR:-/tmp}/agentic-kit-source.XXXXXX")"
      if ! kit_git_fetch_main "$git_source_dir" "$git_source_url" main "$script_dir" "${AGENTIC_KIT_GIT_TIMEOUT_SECONDS:-15}" >/dev/null 2>&1; then
        rm -rf "$git_source_dir"
        git_source_dir=""
      fi
    fi
  fi
  if [ -n "$git_source_dir" ]; then
    git_archive_version="$(kit_git_remote_version "$git_source_dir")"
    if [ "$git_archive_version" != "$latest" ]; then
      echo "KIT_SYNC_BLOCKED: la version lue via Git a changé entre vérification et récupération." >&2
      echo "KIT_SYNC_ACTION: relancer une vérification de version avant d'appliquer une archive." >&2
      exit 21
    fi
    : > "$archive"
    if kit_git_remote_archive "$git_source_dir" "$archive"; then
      echo "KIT_SYNC_SOURCE: archive récupérée via git-fetch" >&2
    else
      echo "KIT_SYNC_BLOCKED: Git a répondu, mais l'archive du kit n'a pas pu être construite." >&2
      exit 21
    fi
  else
    echo "KIT_SYNC_BLOCKED: version distante $latest détectée via $remote_channel, mais les transports curl et git ne fournissent pas l'archive." >&2
    echo "KIT_SYNC_ACTION: conserver le kit installé et réessayer à la prochaine session; ne pas relancer en boucle." >&2
    exit 21
  fi
fi
tar -xzf "$archive" -C "$tmp_dir"
source_kit="$(find "$tmp_dir" -mindepth 2 -maxdepth 2 -type d -name starter-kit-codex | head -n 1)"
[ -n "$source_kit" ] || { echo "Kit Codex absent de l'archive." >&2; exit 1; }
rsync -a --delete --exclude 'backups/' --exclude 'PROJECT-BRIEF.md' --exclude 'project-profile.toml' --exclude 'project-inventory.md' --exclude 'RUNTIME-STATE.md' --exclude 'decisions/' --exclude 'work-items/' --exclude 'reports/' --exclude 'metrics/' --exclude 'evaluations/' "$source_kit/.codex/" "$kit_root/"
printf 'applied\n' > "$backup_root/operation.phase"
if [ ! -f "$project_root/AGENTS.md" ]; then
  cp "$source_kit/AGENTS.md" "$project_root/AGENTS.md"
fi
[ -x "$kit_root/scripts/validate-entrypoint.sh" ] || chmod +x "$kit_root/scripts/validate-entrypoint.sh"
for required_file in KIT.toml hooks.json scripts/git-source-utils.sh scripts/update-entrypoint-contract.sh scripts/validate-entrypoint.sh scripts/validate-agentic-contract.sh scripts/verify-billing-mode.sh scripts/validate-documentation.sh; do
  [ -e "$kit_root/$required_file" ] || { echo "Fichier obligatoire absent après synchronisation: .codex/$required_file" >&2; exit 1; }
done
sed -i.bak "s/^kit_version = .*/kit_version = \"$latest\"/" "$kit_root/KIT.toml"
rm -f "$kit_root/KIT.toml.bak"
for local_file in PROJECT-BRIEF.md project-profile.toml RUNTIME-STATE.md; do
  if [ ! -f "$kit_root/$local_file" ]; then
    candidate="$source_kit/.codex/$local_file"
    [ -f "$candidate" ] || candidate="$source_kit/.codex/templates/$local_file"
    [ -f "$candidate" ] && cp "$candidate" "$kit_root/$local_file"
  fi
done
sed -i.bak "s/^kit_version = .*/kit_version = \"$latest\"/" "$manifest"
rm -f "$manifest.bak"
installed_manifest="$(sed -n 's/^kit_version = \"\(.*\)\"/\1/p' "$manifest")"
installed_kit="$(sed -n 's/^kit_version = \"\(.*\)\"/\1/p' "$kit_root/KIT.toml")"
[ "$installed_manifest" = "$latest" ] && [ "$installed_kit" = "$latest" ] || {
  echo "Échec de cohérence de version après synchronisation." >&2
  exit 1
}
printf 'validated\n' > "$backup_root/operation.phase"
bash "$kit_root/scripts/deliver-workspace-update.sh" "$latest"
printf 'committed\n' > "$backup_root/operation.phase"
printf 'Kit Codex mis à jour : %s -> %s\nSauvegarde : %s\n' "$installed" "$latest" "$backup_root"
