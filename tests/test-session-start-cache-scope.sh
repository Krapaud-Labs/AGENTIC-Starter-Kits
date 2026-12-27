#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for kit in codex claude; do
  hidden=".$kit"
  source="$root/starter-kit-$kit/$hidden/scripts/hash-kit-contract.sh"
  config="$tmp/$kit/config"
  mkdir -p "$config/scripts" "$config/work-items" "$config/backups" "$config/reports"
  cp "$source" "$config/scripts/hash-kit-contract.sh"
  printf 'kit_version = "2.1.22"\n' > "$config/KIT.toml"
  printf 'test contract\n' > "$config/scripts/contract.sh"
  first="$(bash "$config/scripts/hash-kit-contract.sh" "$config")"
  mkdir -p "$config/work-items/history-large" "$config/backups/old-kit" "$config/reports/archive"
  for i in $(seq 1 200); do printf 'historical payload %s\n' "$i" > "$config/work-items/history-large/$i.md"; done
  printf 'large backup\n' > "$config/backups/old-kit/bundle.tar"
  printf 'old report\n' > "$config/reports/archive/report.md"
  second="$(bash "$config/scripts/hash-kit-contract.sh" "$config")"
  [ "$first" = "$second" ] || { echo "FAIL: $kit hash includes project history/backups" >&2; exit 1; }
  printf 'changed\n' >> "$config/scripts/contract.sh"
  third="$(bash "$config/scripts/hash-kit-contract.sh" "$config")"
  [ "$third" != "$second" ] || { echo "FAIL: $kit contract change did not invalidate the hash" >&2; exit 1; }
done
echo 'PASS: SessionStart hashes contract files, excludes bulky project history, and notices script changes for Codex/Claude.'
