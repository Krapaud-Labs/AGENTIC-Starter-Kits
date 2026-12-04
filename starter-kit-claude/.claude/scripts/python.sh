#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/tool-env.sh"

supports_python() {
  "$1" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) and sys.version_info.releaselevel == "final" else 1)' >/dev/null 2>&1
}

for minor in 20 19 18 17 16 15 14 13 12 11; do
  candidate="python3.$minor"
  command -v "$candidate" >/dev/null 2>&1 || continue
  supports_python "$candidate" || continue
  exec "$candidate" "$@"
done
for candidate in python3 python; do
  command -v "$candidate" >/dev/null 2>&1 || continue
  supports_python "$candidate" || continue
  exec "$candidate" "$@"
done
if command -v py >/dev/null 2>&1 && py -3 -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) and sys.version_info.releaselevel == "final" else 1)' >/dev/null 2>&1; then
  exec py -3 "$@"
fi
echo "Python 3.11+ est requis. Lancez scripts/ensure-tools.sh --bootstrap, puis choisissez l’installation partagée gratuite." >&2
exit 1
