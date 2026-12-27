#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source_script="$root/starter-kit-codex/.codex/scripts/cancel-goal.sh"
consumer_state="$root/.codex/RUNTIME-STATE.md"
source_work_item="$root/starter-kit-codex/.codex/work-items/local/brief.md"

if git -C "$root" check-ignore -q "$source_script"; then
  echo 'ECHEC: les scripts du kit Codex source sont ignorés par Git' >&2
  exit 1
fi
if ! git -C "$root" check-ignore -q "$consumer_state"; then
  echo 'ECHEC: la configuration locale .codex d’un projet consommateur n’est plus ignorée' >&2
  exit 1
fi
if ! git -C "$root" check-ignore -q "$source_work_item"; then
  echo 'ECHEC: les work items locaux mélangés au kit source ne sont plus ignorés' >&2
  exit 1
fi

echo 'Git suit les scripts source prévus et ignore les états locaux .codex: OK'
