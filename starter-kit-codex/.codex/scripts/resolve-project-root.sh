#!/usr/bin/env bash
# Resolve the active consumer/worktree instead of inferring it from a shared kit path.
kit_resolve_project_root() {
  local config="$1" candidate="" root_override=""
  root_override="$(printenv KIT_PROJECT_ROOT 2>/dev/null || true)"
  if [ -n "$root_override" ]; then
    candidate="$(cd "$root_override" 2>/dev/null && git rev-parse --show-toplevel 2>/dev/null)" || {
      echo "KIT_ROOT: KIT_PROJECT_ROOT n’est pas un dépôt Git accessible" >&2
      return 2
    }
    printf '%s\n' "$candidate"
    return 0
  fi
  candidate="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  if [ -n "$candidate" ]; then printf '%s\n' "$candidate"; return 0; fi
  if [ -n "$config" ]; then candidate="$(git -C "$config/.." rev-parse --show-toplevel 2>/dev/null || true)"; fi
  [ -n "$candidate" ] || return 1
  printf '%s\n' "$candidate"
}
kit_resolve_config_root() {
  local config="$1" root hidden
  root="$(kit_resolve_project_root "$config")" || return
  hidden="$(basename "$config")"
  if [ -d "$root/starter-kit-codex" ] && [ -d "$root/starter-kit-claude" ] && [[ "$config" == "$root"/starter-kit-*/* ]]; then
    printf '%s\n' "$config"
  else
    printf '%s\n' "$root/$hidden"
  fi
}
