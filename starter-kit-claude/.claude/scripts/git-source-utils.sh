#!/usr/bin/env bash

kit_git_source_url() {
  local source_url="${1%/}"
  source_url="${source_url%.git}"
  case "$source_url" in
    https://raw.githubusercontent.com/*)
      source_url="https://github.com/${source_url#https://raw.githubusercontent.com/}"
      source_url="${source_url%/main/VERSION}"
      ;;
    https://github.com/*) ;;
    git@github.com:*) ;;
    *) return 1 ;;
  esac
  printf '%s.git\n' "$source_url"
}

kit_git_fetch_main() {
  local checkout="$1" source_url="$2" ref="${3:-main}" scripts_dir="$4" timeout_seconds="${5:-15}"
  command -v git >/dev/null 2>&1 || return 127
  git init --quiet "$checkout" || return 1
  GIT_TERMINAL_PROMPT=0 bash "$scripts_dir/python.sh" "$scripts_dir/run-process-group-with-timeout.py" "$timeout_seconds" git -C "$checkout" fetch --quiet --depth=1 "$source_url" "refs/heads/$ref"
}

kit_git_remote_version() {
  git -C "$1" show FETCH_HEAD:VERSION 2>/dev/null | tr -d '[:space:]'
}

kit_git_remote_archive() {
  local checkout="$1" archive="$2"
  git -C "$checkout" archive --format=tar --prefix=agentic-kit-source/ FETCH_HEAD | gzip -c > "$archive"
}
