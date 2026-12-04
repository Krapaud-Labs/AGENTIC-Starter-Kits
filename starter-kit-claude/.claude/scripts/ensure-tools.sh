#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config="$(cd "$script_dir/.." && pwd)"
source "$script_dir/tool-env.sh"
if ! mkdir -p "$AGENTIC_TOOLS_HOME/bin" "$AGENTIC_NPM_PREFIX" "$AGENTIC_TOOLS_HOME/cache" 2>/dev/null || ! touch "$AGENTIC_TOOLS_HOME/.write-test" 2>/dev/null; then
  fallback_root="${TMPDIR:-/tmp}/agentic-starter-kits"
  mkdir -p "$fallback_root/bin" "$fallback_root/cache" "$fallback_root/npm"
  AGENTIC_TOOLS_HOME="$fallback_root"
  AGENTIC_NPM_PREFIX="$fallback_root/npm"
  AGENTIC_PYTHON_HOME="$fallback_root/python"
  UV_TOOL_DIR="$AGENTIC_PYTHON_HOME/uv"
  UV_TOOL_BIN_DIR="$AGENTIC_PYTHON_HOME/bin"
  UV_PYTHON_INSTALL_DIR="$AGENTIC_PYTHON_HOME/versions"
  UV_PYTHON_BIN_DIR="$AGENTIC_PYTHON_HOME/bin"
  UV_PYTHON_INSTALL_BIN=1
  PIPX_HOME="$AGENTIC_PYTHON_HOME/pipx"
  PIPX_BIN_DIR="$AGENTIC_PYTHON_HOME/bin"
  PATH="$AGENTIC_NPM_PREFIX/bin:$AGENTIC_PYTHON_HOME/bin:$AGENTIC_TOOLS_HOME/bin:$PATH"
  export AGENTIC_TOOLS_HOME AGENTIC_NPM_PREFIX AGENTIC_PYTHON_HOME UV_TOOL_DIR UV_TOOL_BIN_DIR UV_PYTHON_INSTALL_DIR UV_PYTHON_BIN_DIR UV_PYTHON_INSTALL_BIN PIPX_HOME PIPX_BIN_DIR PATH
else
  rm -f "$AGENTIC_TOOLS_HOME/.write-test"
fi
registry="$AGENTIC_TOOLS_HOME/registry.tsv"
registry_lock="$registry.lock"
interactive_bootstrap=false
missing_tools=""
required_tools=""
[ -f "$registry" ] || printf 'tool\tcommand\tversion\tsource\tlast_checked\n' > "$registry"
record() {
  local name="$1" command_name="$2" version="$3" source="$4"
  local attempt tmp
  for attempt in $(seq 1 100); do
    if mkdir "$registry_lock" 2>/dev/null; then
      tmp="$registry.$$.$attempt.tmp"
      if awk -F '\t' -v name="$name" 'NR == 1 || $1 != name' "$registry" > "$tmp" \
        && printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$command_name" "$version" "$source" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$tmp" \
        && mv "$tmp" "$registry"; then
        rmdir "$registry_lock"
        return 0
      fi
      rm -f "$tmp"
      rmdir "$registry_lock"
      return 1
    fi
    sleep 0.05
  done
  echo "REGISTRE OUTILS: écriture concurrente différée" >&2
  return 0
}
version_of() { "$1" --version 2>/dev/null | head -n 1 || "$1" -v 2>/dev/null | head -n 1 || echo unknown; }
check_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    record "$command_name" "$command_name" "$(version_of "$command_name")" existing-or-central
    printf 'Disponible %-16s %s\n' "$command_name" "$(command -v "$command_name")"
  else
    printf 'Absent     %-16s installer avec --install ou une commande projet\n' "$command_name"
    missing_tools="${missing_tools}${missing_tools:+ }$command_name"
  fi
}
install_uv_centrally() {
  command -v curl >/dev/null 2>&1 || { echo "curl est requis pour installer uv dans le registre partagé" >&2; return 1; }
  mkdir -p "$AGENTIC_TOOLS_HOME/bin"
  local installer
  installer="$(mktemp "${TMPDIR:-/tmp}/agentic-uv-install.XXXXXX")"
  if ! curl --fail --location --silent --show-error --proto '=https' --tlsv1.2 https://astral.sh/uv/install.sh -o "$installer"; then
    rm -f "$installer"
    return 1
  fi
  if ! UV_UNMANAGED_INSTALL="$AGENTIC_TOOLS_HOME/bin" UV_NO_MODIFY_PATH=1 sh "$installer"; then
    rm -f "$installer"
    return 1
  fi
  rm -f "$installer"
  PATH="$AGENTIC_TOOLS_HOME/bin:$PATH"
  export PATH
  command -v uv >/dev/null 2>&1
}
install_system_tool() {
  local command_name="$1"
  case "$command_name" in
    uv) install_uv_centrally; return $? ;;
    node|npm)
      if command -v brew >/dev/null 2>&1; then brew install node; return $?; fi
      if command -v apt-get >/dev/null 2>&1; then sudo apt-get update && sudo apt-get install -y nodejs npm; return $?; fi
      ;;
    rg|jq|gh|shellcheck)
      if command -v brew >/dev/null 2>&1; then brew install "$command_name"; return 0; fi
      if command -v apt-get >/dev/null 2>&1; then sudo apt-get update && sudo apt-get install -y "$command_name"; return 0; fi
      ;;
  esac
  return 1
}
python_runtime_path() {
  local candidate minor
  for minor in 20 19 18 17 16 15 14 13 12 11; do
    candidate="python3.$minor"
    command -v "$candidate" >/dev/null 2>&1 || continue
    if "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) and sys.version_info.releaselevel == "final" else 1)' >/dev/null 2>&1; then
      command -v "$candidate"
      return 0
    fi
  done
  for candidate in python3 python; do
    command -v "$candidate" >/dev/null 2>&1 || continue
    if "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) and sys.version_info.releaselevel == "final" else 1)' >/dev/null 2>&1; then
      command -v "$candidate"
      return 0
    fi
  done
  if command -v py >/dev/null 2>&1 && py -3 -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) and sys.version_info.releaselevel == "final" else 1)' >/dev/null 2>&1; then
    command -v py
    return 0
  fi
  return 1
}
install_python_runtime() {
  local interpreter version
  if interpreter="$(python_runtime_path)"; then
    version="$(version_of "$interpreter")"
    record python3 "$interpreter" "$version" existing-or-central
    printf 'Disponible %-16s %s (%s)\n' python3 "$interpreter" "$version"
    return 0
  fi
  if ! command -v uv >/dev/null 2>&1; then install_uv_centrally || { echo "Impossible d’installer uv dans le registre partagé" >&2; return 1; }; fi
  uv python install 3.12
  PATH="$AGENTIC_PYTHON_HOME/bin:$PATH"
  export PATH
  interpreter="$(python_runtime_path)" || { echo "uv a terminé sans rendre Python 3.12 disponible dans le registre partagé" >&2; return 1; }
  version="$(version_of "$interpreter")"
  record python3 "$interpreter" "$version" uv-central
  printf 'Installé   %-16s %s (%s)\n' python3 "$interpreter" "$version"
}
bootstrap_command() {
  local command_name="$1"
  if [ "$command_name" = python3 ]; then
    if python_runtime_path >/dev/null 2>&1; then install_python_runtime; return $?; fi
    if [ "$interactive_bootstrap" = true ]; then
      printf 'Absent     %-16s installation Python gérée dans le registre partagé requise\n' python3
      missing_tools="${missing_tools}${missing_tools:+ }python3"
      return 1
    fi
    install_python_runtime
    return $?
  fi
  if command -v "$command_name" >/dev/null 2>&1; then check_command "$command_name"; return 0; fi
  if [ "$interactive_bootstrap" = true ]; then
    check_command "$command_name"
    return 1
  fi
  install_system_tool "$command_name" >/dev/null 2>&1 || true
  check_command "$command_name"
  command -v "$command_name" >/dev/null 2>&1
}
install_npm() {
  local package="$1"
  command -v npm >/dev/null 2>&1 || { echo "npm est requis pour installer $package" >&2; exit 1; }
  npm install --global --prefix "$AGENTIC_NPM_PREFIX" "$package"
  local executable="${package%@*}"; executable="${executable##*/}"
  record "$package" "$executable" "$(version_of "$executable")" npm-central
}
install_python() {
  local package="$1"
  if command -v uv >/dev/null 2>&1; then
    uv tool install --force "$package"
  elif command -v pipx >/dev/null 2>&1; then
    pipx install --force "$package"
  else
    install_uv_centrally || { echo "Impossible d’installer uv dans le registre partagé pour $package" >&2; return 1; }
    uv tool install --force "$package"
  fi
  record "$package" "$package" "$(version_of "$package")" python-central
}
is_requested_tool() {
  local candidate
  for candidate in $required_tools; do
    [ "$candidate" = "$1" ] && return 0
  done
  return 1
}
manifest_has_tool() {
  local wanted="$1" manifest="$2"
  awk -F '\t' -v wanted="$wanted" 'NR > 1 && $3 == wanted { found = 1 } END { exit !found }' "$manifest"
}
bootstrap_manifest() {
  local manifest="$1" category package command_name hint scope
  [ -f "$manifest" ] || return 0
  while IFS=$'\t' read -r category package command_name hint scope; do
    [ "$category" = "category" ] && continue
    [ -n "${command_name:-}" ] || continue
    scope="${scope:-session}"
    case "$scope" in
      session) ;;
      task) is_requested_tool "$command_name" || continue ;;
      *) echo "REGISTRE OUTILS: portée inconnue pour $command_name: $scope" >&2; missing_manifest=1; continue ;;
    esac
    if [ "$category" = runtime ] && [ "$command_name" = python3 ]; then
      bootstrap_command "$command_name" || missing_manifest=1
      continue
    fi
    if command -v "$command_name" >/dev/null 2>&1; then
      check_command "$command_name"
      continue
    fi
    case "$category" in
      cli|runtime) bootstrap_command "$command_name" || missing_manifest=1 ;;
      npm)
        if ! command -v npm >/dev/null 2>&1; then
          bootstrap_command npm || missing_manifest=1
        fi
        if command -v npm >/dev/null 2>&1; then
          if [ "$interactive_bootstrap" = true ]; then
            missing_tools="${missing_tools}${missing_tools:+ }$command_name"
            missing_manifest=1
          else
            install_npm "$package" >/dev/null 2>&1 || missing_manifest=1
          fi
        else
          missing_manifest=1
        fi
        ;;
      python)
        if [ "$interactive_bootstrap" = true ]; then
          missing_tools="${missing_tools}${missing_tools:+ }$command_name"
          missing_manifest=1
        else
          install_python "$package" >/dev/null 2>&1 || missing_manifest=1
        fi
        ;;
    esac
  done < "$manifest"
}
manifest_tool_command() {
  local package_name="$1" manifest="$2"
  awk -F '\t' -v package_name="$package_name" 'NR > 1 && ($2 == package_name || $3 == package_name) { print $3; found = 1; exit } END { if (!found) exit 1 }' "$manifest"
}
validate_requested_tools() {
  local manifest="$1" candidate
  for candidate in $required_tools; do
    manifest_has_tool "$candidate" "$manifest" || {
      echo "REGISTRE OUTILS: outil demandé absent du manifeste: $candidate" >&2
      return 2
    }
  done
}

install_mode=false
while [ "$#" -gt 0 ]; do
  case "$1" in
    --install) install_mode=true; shift ;;
    --bootstrap) install_mode=true; interactive_bootstrap=true; shift ;;
    --require) [ "$#" -ge 2 ] || { echo '--require exige une commande du manifeste' >&2; exit 2; }; required_tools="${required_tools}${required_tools:+ }$2"; shift 2 ;;
    --npm)
      [ "$#" -ge 2 ] || { echo '--npm exige un paquet déclaré dans le manifeste' >&2; exit 2; }
      package_name="${2%@*}"; package_name="${package_name##*/}"
      manifest="${AGENTIC_TOOL_MANIFEST:-$config/tool-manifest.tsv}"
      package_command="$(manifest_tool_command "$package_name" "$manifest")" || { echo "Paquet absent du manifeste partagé: $package_name" >&2; exit 2; }
      required_tools="${required_tools}${required_tools:+ }$package_command"
      install_mode=true
      shift 2
      ;;
    --python)
      [ "$#" -ge 2 ] || { echo '--python exige un paquet déclaré dans le manifeste' >&2; exit 2; }
      package_name="${2%@*}"; package_name="${package_name##*/}"
      manifest="${AGENTIC_TOOL_MANIFEST:-$config/tool-manifest.tsv}"
      package_command="$(manifest_tool_command "$package_name" "$manifest")" || { echo "Paquet absent du manifeste partagé: $package_name" >&2; exit 2; }
      required_tools="${required_tools}${required_tools:+ }$package_command"
      install_mode=true
      shift 2
      ;;
    --list) awk -F '\t' 'NR > 1 { print $1 "\t" $2 "\t" $3 "\t" $4 }' "$registry"; exit 0 ;;
    -h|--help) echo 'Usage: ensure-tools.sh [--install|--bootstrap] [--require commande] [--npm paquet] [--python paquet] [--list] [commande ...]'; exit 0 ;;
    *) check_command "$1"; shift ;;
  esac
done
if [ "$install_mode" = true ]; then
  missing=0
  missing_manifest=0
  manifest="${AGENTIC_TOOL_MANIFEST:-$config/tool-manifest.tsv}"
  validate_requested_tools "$manifest" || exit $?
  if [ "$interactive_bootstrap" != true ]; then
    # Discover the exact missing set before installation. A persisted affirmative
    # response must match this set; direct --install cannot bypass consent.
    interactive_bootstrap=true
    bootstrap_manifest "$manifest"
    interactive_bootstrap=false
    if [ -n "$missing_tools" ]; then
      request_id="install-tools-${missing_tools// /-}"
      if root="$(git rev-parse --show-toplevel 2>/dev/null)"; then
        kit_config_name="$(basename "$config")"
        if [ "$kit_config_name" = ".claude" ]; then
          state="$root/.claude/RUNTIME-STATE.md"
        else
          state="$root/.codex/RUNTIME-STATE.md"
        fi
      else
        state="$(cd "$script_dir/.." && pwd)/RUNTIME-STATE.md"
      fi
      current_action="$(sed -n 's/^- current_action:[[:space:]]*//p' "$state" 2>/dev/null | head -1 || true)"
      response_id="$(sed -n 's/^- user_response_id:[[:space:]]*//p' "$state" 2>/dev/null | head -1 || true)"
      pending_request="$(sed -n 's/^- pending_request_id:[[:space:]]*//p' "$state" 2>/dev/null | head -1 || true)"
      action_status="$(sed -n 's/^- required_action_status:[[:space:]]*//p' "$state" 2>/dev/null | head -1 || true)"
      if [ "$current_action" = "user-response-$request_id" ] && [ "$pending_request" = "resolved" ] && [ "$action_status" = "resolved" ] && [ "$response_id" = "skip" ]; then
        echo "INSTALLATION REFUSÉE par la réponse enregistrée pour $missing_tools" >&2
        exit 5
      fi
      if [ "$current_action" != "user-response-$request_id" ] || [ "$pending_request" != "resolved" ] || [ "$action_status" != "resolved" ] || [ "$response_id" != "install" ]; then
        if [ -f "$script_dir/request-user-input.sh" ]; then
          bash "$script_dir/request-user-input.sh" "$request_id" "Autoriser l’installation gratuite de ces outils dans le registre partagé : $missing_tools ?" install "Installer" skip "Poursuivre sans eux" >&2 || true
        else
          echo "CONSENTEMENT REQUIS: exécuter --bootstrap avant --install pour $missing_tools" >&2
        fi
        exit 4
      fi
      REQUEST_ID="$request_id" perl -0pi -e 's/^- user_response_id: install$/- user_response_id: consumed/m' "$state"
    fi
    missing_tools=""
    missing_manifest=0
  fi
  bootstrap_manifest "$manifest"
  [ "$missing_manifest" -eq 0 ] || missing=1
  if [ "$missing" -ne 0 ]; then
    if [ "$interactive_bootstrap" = true ] && [ -f "$script_dir/request-user-input.sh" ]; then
      bash "$script_dir/request-user-input.sh" "install-tools-${missing_tools// /-}" "Des outils manquent dans le registre partagé. Autoriser leur installation gratuite dans le registre central ?" install "Installer $missing_tools" skip "Poursuivre sans ces outils" >&2 || true
      exit 4
    fi
    echo "OUTILS CENTRAUX INDISPONIBLES: $missing_tools" >&2
    exit 1
  fi
fi
printf 'Registre central : %s\nPrefix npm central : %s\n' "$registry" "$AGENTIC_NPM_PREFIX"
