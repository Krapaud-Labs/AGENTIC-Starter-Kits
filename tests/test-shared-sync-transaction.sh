#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

for sync in \
  "$root/starter-kit-codex/.codex/scripts/sync-workspace-kit.sh" \
  "$root/starter-kit-claude/.claude/scripts/sync-workspace-kit.sh"; do
  bash -n "$sync"
  grep -Fq 'source "$script_dir/lock-utils.sh"' "$sync"
  grep -Fq 'KIT_SYNC_LOCK_WAIT_SECONDS:-20' "$sync"
  grep -Fq 'sync-workspace-kit.lock' "$sync"
  grep -Fq 'lock_parent="$(cd "$(dirname "$kit_root")" && pwd)"' "$sync"
  grep -Fq 'KIT_LEGACY_SYNC_LOCK_GRACE_SECONDS:-120' "$sync"
  grep -Fq 'operation.phase' "$sync"
  grep -Fq "printf 'prepared\\n'" "$sync"
  grep -Fq "printf 'applied\\n'" "$sync"
  grep -Fq "printf 'validated\\n'" "$sync"
  grep -Fq "printf 'committed\\n'" "$sync"
  grep -Fq 'rsync -a --delete' "$sync"
done

if ! grep -Fq 'KIT_PROJECT_ROOT="$project_root" bash "$kit_root/scripts/update-entrypoint-contract.sh"' \
  "$root/starter-kit-codex/.codex/scripts/sync-workspace-kit.sh"; then
  echo 'ÉCHEC: la synchronisation ne répare pas le point d’entrée via son garde dédié' >&2
  exit 1
fi
if grep -Fq 'cp "$source_kit/AGENTS.md" "$project_root/AGENTS.md"' "$root/starter-kit-codex/.codex/scripts/sync-workspace-kit.sh"; then
  echo 'ÉCHEC: la synchronisation copie directement AGENTS.md au lieu de réparer le lien shared' >&2
  exit 1
fi

echo 'Synchronisation shared transactionnelle: contrôles statiques OK'
