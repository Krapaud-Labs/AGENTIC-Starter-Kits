#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
codex_utils="$root/starter-kit-codex/.codex/scripts/lock-utils.sh"
claude_utils="$root/starter-kit-claude/.claude/scripts/lock-utils.sh"
cmp -s "$codex_utils" "$claude_utils" || {
  echo 'ÉCHEC: le gestionnaire de verrous Codex et Claude diverge' >&2
  exit 1
}

for kit in codex claude; do
  if [ "$kit" = codex ]; then hidden=.codex; else hidden=.claude; fi
  scripts="$root/starter-kit-$kit/$hidden/scripts"
  bash -n "$scripts/lock-utils.sh"
  bash -n "$scripts/session-start-gate.sh"
  bash -n "$scripts/sync-workspace-kit.sh"

  source "$scripts/lock-utils.sh"
  test_root="$(mktemp -d)"
  lock="$test_root/session-start.lock"
  trap 'rm -rf "$test_root"' EXIT

  kit_lock_acquire "$lock" 1 KIT-TEST 'verrou normal'
  normal_token="$KIT_LOCK_TOKEN"
  [ -s "$lock/owner" ] || { echo "ÉCHEC: propriétaire normal absent ($kit)" >&2; exit 1; }
  grep -Fq "pid=$$" "$lock/owner"
  kit_lock_release "$lock" "$normal_token"
  [ ! -e "$lock" ] || { echo "ÉCHEC: le verrou normal subsiste après libération ($kit)" >&2; exit 1; }

  dead_pid=99999999
  dead_start="stale-process-identity"
  mkdir "$lock"
  {
    printf 'pid=%s\n' "$dead_pid"
    printf 'host=%s\n' "$(kit_lock_host)"
    printf 'started_epoch=%s\n' "$(date +%s)"
    printf 'process_start=%s\n' "$dead_start"
    printf 'token=stale-test\n'
  } > "$lock/owner"
  kit_lock_acquire "$lock" 1 KIT-TEST 'reprise après processus mort'
  stale_token="$KIT_LOCK_TOKEN"
  kit_lock_release "$lock" "$stale_token"
  [ ! -d "$lock" ] || { echo "ÉCHEC: le verrou mort n’a pas été récupéré ($kit)" >&2; exit 1; }

  kit_lock_acquire "$lock" 1 KIT-TEST 'verrou actif'
  active_token="$KIT_LOCK_TOKEN"
  if kit_lock_acquire "$lock" 0 KIT-TEST 'verrou actif'; then
    echo "ÉCHEC: un verrou actif a été repris ($kit)" >&2
    exit 1
  else
    active_status=$?
  fi
  [ "$active_status" -eq 4 ] && [ -s "$lock/owner" ] || {
    echo "ÉCHEC: l’attente active n’a pas conservé le verrou ($kit)" >&2
    exit 1
  }
  kit_lock_release "$lock" "$active_token"
  [ ! -e "$lock" ] || { echo "ÉCHEC: le verrou actif n’a pas été libéré ($kit)" >&2; exit 1; }

  mkdir "$lock"
  printf '%s\n' "99999999" > "$lock/pid" # format legacy avec un processus terminé
  KIT_LOCK_EMPTY_GRACE_SECONDS=-1 kit_lock_acquire "$lock" 1 KIT-TEST 'récupération du verrou legacy'
  legacy_token="$KIT_LOCK_TOKEN"
  kit_lock_release "$lock" "$legacy_token"
  [ ! -e "$lock" ] || { echo "ÉCHEC: le verrou legacy n’a pas été récupéré ($kit)" >&2; exit 1; }

  # A permission error is ambiguous, not proof that the owner process is dead.
  mkdir "$lock"
  {
    printf 'pid=%s\n' 99999999
    printf 'host=%s\n' "$(kit_lock_host)"
    printf 'started_epoch=%s\n' "$(date +%s)"
    printf 'process_start=%s\n' 'unknown-owner-start'
    printf 'token=permission-test\n'
  } > "$lock/owner"
  kill() { printf 'kill: Operation not permitted\n' >&2; return 1; }
  if kit_lock_reclaimable "$lock"; then
    echo "ÉCHEC: permission refusée interprétée comme processus mort ($kit)" >&2
    exit 1
  fi
  unset -f kill
  [ -s "$lock/owner" ] || { echo "ÉCHEC: verrou ambigu supprimé ($kit)" >&2; exit 1; }
  rm -rf "$lock"

  rm -rf "$test_root"
  trap - EXIT
done

echo 'Verrous Codex/Claude: libération, récupération périmée et protection active OK'
