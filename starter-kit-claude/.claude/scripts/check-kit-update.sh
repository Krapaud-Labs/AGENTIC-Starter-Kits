#!/usr/bin/env bash
set -euo pipefail
config="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$config/scripts/git-source-utils.sh"
local_version="$(sed -n 's/^kit_version = "\(.*\)"/\1/p' "$config/KIT.toml")"
project_root="$(git -C "$config/.." rev-parse --show-toplevel 2>/dev/null || (cd "$config/.." && pwd))"
manifest="$project_root/.workspace.toml"
source_url="${AGENTIC_KIT_SOURCE:-}"
if [ -z "$source_url" ] && [ -f "$manifest" ]; then
  source_url="$(sed -n 's/^source = "\(.*\)"/\1/p' "$manifest")"
fi
source_url="${source_url:-https://raw.githubusercontent.com/Krapaud-Labs/AGENTIC-Starter-Kits/main/VERSION}"
if [[ "$source_url" == https://github.com/* ]]; then
  source_url="https://raw.githubusercontent.com/${source_url#https://github.com/}"
fi
source_url="${source_url%/}"
source_url="${source_url%.git}"
case "$source_url" in */VERSION) ;; *) source_url="${source_url}/main/VERSION" ;; esac
printf 'Version locale du kit: %s\n' "$local_version"
printf 'Source distante du kit: %s\n' "$source_url"
cache="$config/.kit-remote-version-cache"
cache_ttl="${AGENTIC_KIT_CHECK_TTL_SECONDS:-300}"
now="$(date +%s)"
remote_version=""
cache_hit=false
if [ "${AGENTIC_KIT_CHECK_FORCE:-0}" != "1" ] && [ -s "$cache" ]; then
  IFS=$'\t' read -r cached_at cached_source cached_version < "$cache" || true
  if [ "$cached_source" = "$source_url" ] && [ -n "$cached_version" ] && [ "$cached_at" -ge 0 ] 2>/dev/null && [ $((now - cached_at)) -lt "$cache_ttl" ]; then
    remote_version="$cached_version"
    cache_hit=true
    echo "Vérification distante réutilisée depuis le cache (${cache_ttl}s)"
  fi
fi
if [ -z "$remote_version" ]; then
  curl_status=127
  if command -v curl >/dev/null 2>&1; then
    if remote_candidate="$(curl --fail --silent --show-error --location --connect-timeout "${AGENTIC_KIT_CHECK_CONNECT_TIMEOUT_SECONDS:-3}" --max-time "${AGENTIC_KIT_CHECK_TIMEOUT_SECONDS:-5}" "${source_url}?_kit_check=$now" 2>/dev/null | tr -d '[:space:]')" && [ -n "$remote_candidate" ]; then
      remote_version="$remote_candidate"
      remote_channel="raw"
    else
      curl_status=$?
    fi
  fi
  if [ -z "$remote_version" ] && [[ "$source_url" == https://raw.githubusercontent.com/Krapaud-Labs/AGENTIC-Starter-Kits/main/VERSION ]] && command -v gh >/dev/null 2>&1; then
    encoded_version="$(gh api 'repos/Krapaud-Labs/AGENTIC-Starter-Kits/contents/VERSION?ref=main' --jq .content 2>/dev/null | tr -d '\n' || true)"
    if [ -n "$encoded_version" ]; then
      decoded_version="$(printf '%s' "$encoded_version" | base64 --decode 2>/dev/null || printf '%s' "$encoded_version" | base64 -D 2>/dev/null || true)"
      remote_version="$(printf '%s' "$decoded_version" | tr -d '[:space:]')"
      [ -z "$remote_version" ] || remote_channel="github-api-via-gh"
    fi
  fi
  if [ -z "$remote_version" ] && command -v git >/dev/null 2>&1; then
    git_source="${AGENTIC_KIT_GIT_SOURCE_OVERRIDE:-$(kit_git_source_url "$source_url" 2>/dev/null || true)}"
    if [ -n "$git_source" ]; then
      git_checkout="$(mktemp -d "${TMPDIR:-/tmp}/agentic-kit-version.XXXXXX")"
      if kit_git_fetch_main "$git_checkout" "$git_source" main "$config/scripts" "${AGENTIC_KIT_GIT_TIMEOUT_SECONDS:-15}" >/dev/null 2>&1; then
        remote_version="$(kit_git_remote_version "$git_checkout")"
        [ -z "$remote_version" ] || remote_channel="git-fetch"
      fi
      rm -rf "$git_checkout"
    fi
  fi
  if [ -z "$remote_version" ]; then
    printf 'Vérification distante impossible: curl absent ou en échec (code %s); secours GitHub CLI et fetch Git borné absents ou indisponibles. Le kit local reste utilisable.\n' "$curl_status" >&2
    exit 2
  fi
  if ! [[ "$remote_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$ ]]; then
    echo "Vérification distante invalide: la version reçue ne respecte pas SemVer." >&2
    exit 2
  fi
  printf '%s\t%s\t%s\n' "$now" "$source_url" "$remote_version" > "$cache"
fi
printf 'Version distante du kit: %s (source: %s)\n' "$remote_version" "${remote_channel:-cache}"
version_key() { local a b c; IFS=. read -r a b c _ <<< "$1"; printf '%03d%03d%03d' "${a:-0}" "${b:-0}" "${c:-0}"; }
if [ "$(version_key "$local_version")" -ge "$(version_key "$remote_version")" ]; then echo 'Kit à jour'; else echo "Mise à jour du kit disponible: $local_version -> $remote_version"; exit 3; fi
