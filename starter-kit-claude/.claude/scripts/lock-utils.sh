#!/usr/bin/env bash

kit_lock_host() {
  hostname 2>/dev/null || printf 'unknown\n'
}

kit_lock_process_start() {
  ps -p "$1" -o lstart= 2>/dev/null | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}

kit_lock_pid_is_dead() {
  local pid="$1" error normalized
  if error="$(kill -0 "$pid" 2>&1)"; then
    return 1
  fi
  normalized="$(printf '%s' "$error" | tr '[:upper:]' '[:lower:]')"
  case "$normalized" in
    *"no such process"*|*"no process"*|*"process does not exist"*) return 0 ;;
    *"permission denied"*|*"operation not permitted"*|*"not permitted"*|*"access denied"*|*"denied"*) return 1 ;;
    *) return 1 ;;
  esac
}

kit_lock_mtime() {
  stat -f %m "$1" 2>/dev/null || stat -c %Y "$1" 2>/dev/null
}

kit_lock_reclaimable() {
  local lock_dir="$1" owner="$1/owner" pid host process_start current_start started now age grace legacy_pid legacy_command
  now="$(date +%s)"
  grace="${KIT_LOCK_EMPTY_GRACE_SECONDS:-5}"
  if [ ! -s "$owner" ]; then
    legacy_pid="$(cat "$lock_dir/pid" 2>/dev/null || true)"
    if [[ "$legacy_pid" =~ ^[0-9]+$ ]]; then
      if kit_lock_pid_is_dead "$legacy_pid"; then
        return 0
      fi
      legacy_command="$(ps -p "$legacy_pid" -o command= 2>/dev/null || true)"
      if [ -n "$legacy_command" ] && [[ "$legacy_command" != *session-start-gate.sh* ]]; then
        return 0
      fi
      return 1
    fi
    started="$(kit_lock_mtime "$lock_dir" 2>/dev/null || true)"
    [ -n "$started" ] || return 1
    age=$((now - started))
    [ "$age" -gt "$grace" ]
    return
  fi

  pid="$(sed -n 's/^pid=//p' "$owner" | head -1)"
  host="$(sed -n 's/^host=//p' "$owner" | head -1)"
  process_start="$(sed -n 's/^process_start=//p' "$owner" | head -1)"
  started="$(sed -n 's/^started_epoch=//p' "$owner" | head -1)"
  if [[ ! "$pid" =~ ^[0-9]+$ ]] || [[ "$started" && ! "$started" =~ ^[0-9]+$ ]]; then
    started="$(kit_lock_mtime "$owner" 2>/dev/null || true)"
    [ -n "$started" ] || return 1
    age=$((now - started))
    [ "$age" -gt 120 ]
    return
  fi

  [ -n "$host" ] || host="$(kit_lock_host)" # legacy PID-only locks were created on this machine
  [ "$host" != unknown ] && [ "$host" = "$(kit_lock_host)" ] || return 1
  if kit_lock_pid_is_dead "$pid"; then
    return 0
  fi
  [ -n "$process_start" ] || return 1
  current_start="$(kit_lock_process_start "$pid")"
  [ -n "$current_start" ] && [ "$current_start" != "$process_start" ]
}

kit_lock_reclaim() {
  local lock_dir="$1" quarantine
  [ -d "$lock_dir" ] || return 1
  kit_lock_reclaimable "$lock_dir" || return 1
  quarantine="${lock_dir}.stale.$$.${RANDOM}"
  mv "$lock_dir" "$quarantine" 2>/dev/null || return 1
  rm -f "$quarantine/owner" "$quarantine/pid"
  rmdir "$quarantine" 2>/dev/null || {
    echo "KIT-LOCK: verrou périmé mis en quarantaine, contenu inattendu conservé dans $quarantine" >&2
  }
  return 0
}

kit_lock_acquire() {
  local lock_dir="$1" wait_seconds="$2" label="$3" purpose="$4"
  local started_at deadline owner_tmp owner_pid owner_host owner_started
  [[ "$wait_seconds" =~ ^[0-9]+$ ]] || {
    echo "KIT-LOCK: délai d’attente invalide pour $lock_dir" >&2
    return 2
  }
  started_at="$(date +%s)"
  deadline=$((started_at + wait_seconds))
  while :; do
    if mkdir "$lock_dir" 2>/dev/null; then
      owner_host="$(kit_lock_host)"
      owner_started="$(date +%s)"
      KIT_LOCK_TOKEN="${owner_host}:$$:${owner_started}:${RANDOM}:${RANDOM}"
      owner_tmp="$lock_dir/.owner.${RANDOM}"
      if ! {
        printf 'pid=%s\n' "$$"
        printf 'host=%s\n' "$owner_host"
        printf 'started_epoch=%s\n' "$owner_started"
        printf 'process_start=%s\n' "$(kit_lock_process_start "$$")"
        printf 'token=%s\n' "$KIT_LOCK_TOKEN"
      } > "$owner_tmp" || ! mv "$owner_tmp" "$lock_dir/owner"; then
        rm -f "$owner_tmp"
        rmdir "$lock_dir" 2>/dev/null || true
        echo "KIT-LOCK: impossible d’enregistrer le propriétaire de $purpose" >&2
        return 1
      fi
      return 0
    fi

    if kit_lock_reclaim "$lock_dir"; then
      continue
    fi
    if [ "$(date +%s)" -ge "$deadline" ]; then
      owner_pid="$(sed -n 's/^pid=//p' "$lock_dir/owner" 2>/dev/null | head -1)"
      [ -n "$owner_pid" ] || owner_pid="$(cat "$lock_dir/pid" 2>/dev/null || true)"
      owner_host="$(sed -n 's/^host=//p' "$lock_dir/owner" 2>/dev/null | head -1)"
      echo "$label: $purpose reste verrouillé après ${wait_seconds}s (pid=${owner_pid:-inconnu}, hôte=${owner_host:-inconnu}, chemin=$lock_dir). L’état a été conservé; aucune suppression forcée." >&2
      return 4
    fi
    sleep 1
  done
}

kit_lock_release() {
  local lock_dir="$1" token="$2" recorded
  [ -d "$lock_dir" ] || return 0
  recorded="$(sed -n 's/^token=//p' "$lock_dir/owner" 2>/dev/null | head -1)"
  if [ -z "$token" ] || [ "$recorded" != "$token" ]; then
    echo "KIT-LOCK: libération refusée, le propriétaire de $lock_dir a changé" >&2
    return 1
  fi
  rm -f "$lock_dir/owner"
  rmdir "$lock_dir" 2>/dev/null || {
    echo "KIT-LOCK: verrou non libéré, contenu inattendu conservé dans $lock_dir" >&2
    return 1
  }
}
