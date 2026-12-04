#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
version="$(tr -d '[:space:]' < "$root/VERSION")"
for readme in README.md starter-kit-codex/README.md starter-kit-claude/README.md; do
  grep -Fq "$version" "$root/$readme" || { echo "Version absente de $readme: $version" >&2; exit 1; }
done
for kit in codex claude; do
  kit_file="$root/starter-kit-$kit/.${kit}/KIT.toml"
  grep -Fq "kit_version = \"$version\"" "$kit_file" || { echo "Version incohérente: $kit_file" >&2; exit 1; }
done
grep -Fq "version-" "$root/README.md" || { echo "Version absente du README principal" >&2; exit 1; }
grep -Fq "## $version -" "$root/CHANGELOG.md" || { echo "Entrée changelog absente: $version" >&2; exit 1; }
grep -Fq "| $version |" "$root/VERSION-HISTORY.md" || { echo "Entrée historique absente: $version" >&2; exit 1; }
duplicate_changelog_bullets="$(awk '/^## / { previous = ""; next } /^- / { if ($0 == previous) print NR ":" $0; previous = $0; next } { previous = "" }' "$root/CHANGELOG.md")"
[ -z "$duplicate_changelog_bullets" ] || { echo "Puces consécutives dupliquées dans CHANGELOG.md: $duplicate_changelog_bullets" >&2; exit 1; }
grep -Fq 'Créer une branche depuis `dev`' "$root/CONTRIBUTING.md" || { echo "Le flux source CONTRIBUTING.md doit partir de dev" >&2; exit 1; }
grep -Fq 'branche dédiée depuis `dev`' "$root/VERSIONING.md" || { echo "Le flux source VERSIONING.md doit partir de dev" >&2; exit 1; }
grep -Fq "Version actuelle | \`$version\`" "$root/docs/IMPLEMENTED-FEATURES.md" || { echo "Version fonctionnelle obsolète" >&2; exit 1; }
if rg -n 'Le kit est actuellement en version \`(0|1\.[0-9]+\.[0-9]+)\`' "$root/starter-kit-codex/README.md" "$root/starter-kit-claude/README.md" | rg -v "\`$version\`" >/dev/null; then
  echo "Version actuelle obsolète dans un README" >&2
  exit 1
fi
bash "$root/scripts/audit-governance-consistency.sh"
printf 'Documentation et version cohérentes: %s\n' "$version"
