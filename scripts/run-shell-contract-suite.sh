#!/usr/bin/env bash
set -uo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
count=0
failures=0
failed_tests=()

while IFS= read -r -d '' test_file; do
  count=$((count + 1))
  relative="${test_file#"$root"/}"
  printf '\n=== %s ===\n' "$relative"
  if bash "$test_file"; then
    printf 'PASS: %s\n' "$relative"
  else
    status=$?
    failures=$((failures + 1))
    failed_tests+=("$relative (exit $status)")
    printf 'FAIL: %s (exit %s)\n' "$relative" "$status" >&2
  fi
done < <(find "$root/tests" "$root/scripts" -maxdepth 1 -type f -name 'test*.sh' -print0)

printf '\nContrats shell exécutés: %s; échecs: %s\n' "$count" "$failures"
if [ "$failures" -gt 0 ]; then
  printf 'Échecs:\n' >&2
  printf ' - %s\n' "${failed_tests[@]}" >&2
  exit 1
fi
