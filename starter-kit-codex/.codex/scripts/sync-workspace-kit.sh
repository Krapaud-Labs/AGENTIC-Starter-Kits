#!/usr/bin/env bash
set -euo pipefail
script_path="${BASH_SOURCE[0]}"
link_depth=0
while [ -L "$script_path" ]; do
  link_depth=$((link_depth + 1))
  [ "$link_depth" -le 40 ] || { echo "KIT_SYNC_BLOCKED: chaîne de liens du synchroniseur trop profonde." >&2; exit 23; }
  link_target="$(readlink "$script_path")" || { echo "KIT_SYNC_BLOCKED: lien du synchroniseur illisible." >&2; exit 23; }
  if [[ "$link_target" = /* ]]; then
    script_path="$link_target"
  else
    script_path="$(dirname -- "$script_path")/$link_target"
  fi
done
script_dir="$(cd -- "$(dirname -- "$script_path")" && pwd -P)"
kit_root="$(cd "$script_dir/.." && pwd -P)"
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
resolve_kit_file() {
  local path="$1" target depth=0
  while [ -L "$path" ]; do
    depth=$((depth + 1))
    [ "$depth" -le 40 ] || return 1
    target="$(readlink "$path")" || return 1
    case "$target" in /*) path="$target" ;; *) path="$(dirname -- "$path")/$target" ;; esac
  done
  [ -f "$path" ] || return 1
  printf '%s/%s\n' "$(cd "$(dirname -- "$path")" && pwd -P)" "$(basename -- "$path")"
}

kit_snapshot_matches() {
  local expected="$1" kit_file physical_version active_root active_entry project_entry marker_count marker mode resolved_project_entry
  kit_file="$(resolve_kit_file "$kit_root/KIT.toml")" || return 1
  physical_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$kit_file")"
  [ "$physical_version" = "$expected" ] || return 1
  active_root="$(cd "$(dirname -- "$(dirname -- "$kit_file")")" && pwd -P)"
  active_entry="$active_root/AGENTS.md"
  [ -f "$active_entry" ] || return 1
  marker_count="$(grep -c '^<!-- ENTRYPOINT-CONTRACT:' "$active_entry" || true)"
  [ "$marker_count" = 1 ] || return 1
  marker="$(sed -n 's/^<!-- ENTRYPOINT-CONTRACT: \(.*\) -->$/\1/p' "$active_entry")"
  [ "$marker" = "$expected" ] || return 1
  mode="$(sed -n 's/^kit_mode = "\(.*\)"/\1/p' "$manifest" | head -1)"
  project_entry="$project_root/AGENTS.md"
  if [ "$mode" = shared ]; then
    [ -L "$project_entry" ] || return 1
    resolved_project_entry="$(resolve_kit_file "$project_entry")" || return 1
    [ "$resolved_project_entry" = "$active_entry" ] || return 1
    kit_home="$(sed -n 's/^kit_home = "\(.*\)"/\1/p' "$manifest" | head -1)"
    kit_id="$(sed -n 's/^orchestrator = "\(.*\)"/\1/p' "$manifest" | head -1)"
    [ -n "$kit_home" ] && [ -n "$kit_id" ] || return 1
    case "$kit_home" in /*) ;; *) kit_home="$project_root/$kit_home" ;; esac
    expected_release="$kit_home/$kit_id/$expected"
    [ -d "$expected_release" ] || return 1
    resolved_release="$(cd "$expected_release" && pwd -P)" || return 1
    [ "$resolved_release" = "$active_root" ] || return 1
  else
    [ -f "$project_entry" ] && [ ! -L "$project_entry" ] || return 1
    marker_count="$(grep -c '^<!-- ENTRYPOINT-CONTRACT:' "$project_entry" || true)"
    [ "$marker_count" = 1 ] || return 1
    marker="$(sed -n 's/^<!-- ENTRYPOINT-CONTRACT: \(.*\) -->$/\1/p' "$project_entry")"
    [ "$marker" = "$expected" ] || return 1
  fi
  return 0
}
if [ "$installed" = "$latest" ]; then
  if kit_snapshot_matches "$latest"; then
    [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"
    echo "Kit Codex déjà à jour et vérifié : $installed (source: $remote_channel)"
    exit 0
  fi
  echo "KIT_SYNC_REPAIR: le manifeste annonce $installed, mais le kit physique ou son point d'entrée shared diverge; réparation transactionnelle lancée." >&2
fi
[ -n "$installed" ] || { [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"; echo "Version installée absente du manifeste." >&2; exit 1; }
backup_parent="$(mktemp -d "${TMPDIR:-/tmp}/agentic-kit-backup.XXXXXX")"
backup_root="$backup_parent/kit-$installed-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_root"
printf 'prepared\n' > "$backup_root/operation.phase"
mkdir -p "$backup_root/codex-before-update"; rsync -a --exclude backups/ "$kit_root/" "$backup_root/codex-before-update/"
cp "$manifest" "$backup_root/workspace.toml.before-update"
tmp_dir=""
release_alias_path=""
release_old_path=""
release_alias_backup=""
release_alias_created=false
rollback_dir="$backup_root/codex-before-update"
cleanup() {
  status="$?"
  if [ "$status" -ne 0 ] && [ -d "$rollback_dir" ]; then
    echo "Échec de la mise à jour. Restauration du kit Codex précédent." >&2
    rsync -a --delete --exclude backups/ "$rollback_dir/" "$kit_root/"
    cp "$backup_root/workspace.toml.before-update" "$manifest"
  fi
  if [ "$status" -ne 0 ] && [ "$release_alias_created" = true ] && [ -n "$release_alias_path" ] && [ -n "$release_old_path" ]; then
    if [ -L "$release_old_path" ]; then rm -f "$release_old_path"; fi
    if [ -d "$release_alias_path" ] && [ ! -e "$release_old_path" ]; then mv "$release_alias_path" "$release_old_path"; fi
    if [ -n "$release_alias_backup" ] && { [ -e "$release_alias_backup" ] || [ -L "$release_alias_backup" ]; }; then
      mv "$release_alias_backup" "$release_alias_path"
    fi
  fi
  [ -z "$tmp_dir" ] || rm -rf "$tmp_dir"
  [ -z "$git_source_dir" ] || rm -rf "$git_source_dir"
  kit_lock_release "$lock_dir" "$lock_token" >/dev/null 2>&1 || true
  exit "$status"
}
trap cleanup EXIT
ensure_shared_release_alias() {
  local mode kit_home kit_id expected_release current_physical expected_physical backup_dir
  mode="$(sed -n 's/^kit_mode = "\(.*\)"/\1/p' "$manifest" | head -1)"
  [ "$mode" = shared ] || return 0
  kit_home="$(sed -n 's/^kit_home = "\(.*\)"/\1/p' "$manifest" | head -1)"
  kit_id="$(sed -n 's/^orchestrator = "\(.*\)"/\1/p' "$manifest" | head -1)"
  [ -n "$kit_home" ] && { [ "$kit_id" = codex ] || [ "$kit_id" = claude ]; } || { echo "KIT_SYNC_BLOCKED: manifeste shared sans kit_home ou orchestrateur valide." >&2; return 1; }
  case "$kit_home" in /*) ;; *) kit_home="$project_root/$kit_home" ;; esac
  expected_release="$kit_home/$kit_id/$latest"
  current_physical="$(cd "$kit_root/.." && pwd -P)"
  [ "$current_physical" != "$expected_release" ] || return 0
  mkdir -p "$(dirname "$expected_release")"
  if [ -d "$expected_release" ] || [ -e "$expected_release" ] || [ -L "$expected_release" ]; then
    expected_physical="$(cd "$expected_release" 2>/dev/null && pwd -P || true)"
    [ "$expected_physical" != "$current_physical" ] || return 0
    backup_dir="$kit_home/$kit_id/backups/release-$latest-$(date +%Y%m%d-%H%M%S)-$$"
    mkdir -p "$(dirname "$backup_dir")"
    mv "$expected_release" "$backup_dir"
    release_alias_backup="$backup_dir"
  fi
  release_alias_path="$expected_release"
  release_old_path="$current_physical"
  release_alias_created=true
  if ! mv "$current_physical" "$expected_release"; then
    release_alias_created=false
    if [ -n "$release_alias_backup" ] && { [ -e "$release_alias_backup" ] || [ -L "$release_alias_backup" ]; }; then
      mv "$release_alias_backup" "$expected_release"
    fi
    echo "KIT_SYNC_BLOCKED: impossible de déplacer la release vers $expected_release." >&2
    return 1
  fi
  if ! ln -s "$expected_release" "$current_physical"; then
    mv "$expected_release" "$current_physical"
    release_alias_created=false
    if [ -n "$release_alias_backup" ] && { [ -e "$release_alias_backup" ] || [ -L "$release_alias_backup" ]; }; then
      mv "$release_alias_backup" "$expected_release"
    fi
    echo "KIT_SYNC_BLOCKED: impossible de conserver le chemin de compatibilité shared $current_physical." >&2
    return 1
  fi
  echo "KIT_SYNC_RELEASE: release $expected_release activée; ancien chemin conservé comme lien de compatibilité" >&2
}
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
archive_version_file="$(find "$tmp_dir" -mindepth 2 -maxdepth 2 -type f -name VERSION -print -quit)"
archive_version=""
[ -z "$archive_version_file" ] || archive_version="$(tr -d '[:space:]' < "$archive_version_file")"
archive_kit_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$source_kit/.codex/KIT.toml" | head -1)"
if [ "$archive_version" != "$latest" ] || [ "$archive_kit_version" != "$latest" ]; then
  echo "KIT_SYNC_BLOCKED: l’archive téléchargée ne correspond pas à la version distante vérifiée (VERSION=${archive_version:-absente}, KIT.toml=${archive_kit_version:-absent}, attendu=$latest)." >&2
  echo "KIT_SYNC_ACTION: conserver l’installation existante et relancer une synchronisation propre; aucune version ne sera réétiquetée." >&2
  exit 21
fi
rsync -a --delete --exclude 'backups/' --exclude 'PROJECT-BRIEF.md' --exclude 'project-profile.toml' --exclude 'project-inventory.md' --exclude 'RUNTIME-STATE.md' --exclude 'decisions/' --exclude 'work-items/' --exclude 'reports/' --exclude 'metrics/' --exclude 'evaluations/' "$source_kit/.codex/" "$kit_root/"
printf 'applied\n' > "$backup_root/operation.phase"
if [ ! -f "$project_root/AGENTS.md" ]; then
  cp "$source_kit/AGENTS.md" "$project_root/AGENTS.md"
fi
[ -x "$kit_root/scripts/validate-entrypoint.sh" ] || chmod +x "$kit_root/scripts/validate-entrypoint.sh"
for required_file in KIT.toml hooks.json scripts/git-source-utils.sh scripts/update-entrypoint-contract.sh scripts/validate-entrypoint.sh scripts/validate-agentic-contract.sh scripts/verify-billing-mode.sh scripts/validate-documentation.sh scripts/hash-kit-contract.sh; do
  [ -e "$kit_root/$required_file" ] || { echo "Fichier obligatoire absent après synchronisation: .codex/$required_file" >&2; exit 1; }
done
sed -i.bak "s/^kit_version = .*/kit_version = \"$latest\"/" "$kit_root/KIT.toml"
rm -f "$kit_root/KIT.toml.bak"
project_config="$project_root/.codex"
mkdir -p "$project_config"
for local_file in PROJECT-BRIEF.md project-profile.toml RUNTIME-STATE.md; do
  if [ ! -f "$project_config/$local_file" ]; then
    candidate="$source_kit/.codex/$local_file"
    [ -f "$candidate" ] || candidate="$source_kit/.codex/templates/$local_file"
    [ -f "$candidate" ] && cp "$candidate" "$project_config/$local_file"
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
KIT_PROJECT_ROOT="$project_root" bash "$kit_root/scripts/update-entrypoint-contract.sh"
KIT_PROJECT_ROOT="$project_root" bash "$kit_root/scripts/validate-entrypoint.sh"
ensure_shared_release_alias
printf 'Kit Codex mis à jour : %s -> %s\nSauvegarde : %s\n' "$installed" "$latest" "$backup_root"
