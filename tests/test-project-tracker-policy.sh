#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for policy in "$root/starter-kit-codex/.codex/policies/PROJECT-TRACKER-VISUAL-SYSTEM.md" "$root/starter-kit-claude/.claude/policies/PROJECT-TRACKER-VISUAL-SYSTEM.md"; do
  test -s "$policy"
  rg -q 'Trello et GitHub Projects' "$policy"
  rg -Fq 'Draft Issue` est réservé au brouillon d' "$policy"
  rg -q 'convertir les brouillons déjà terminés en Issues' "$policy"
  rg -q 'Pour une carte terminée' "$policy"
  rg -q 'rubriques Markdown explicites' "$policy"
  rg -q 'Backlog.*In progress.*Review.*Done' "$policy"
  rg -q 'MVP-001.*POST-MVP-001' "$policy"
  rg -q 'Fonctionnalité.*Anomalie.*Sécurité' "$policy"
  rg -q 'connecteur en lecture-écriture' "$policy"
  rg -q 'liste de tâches Markdown' "$policy"
  rg -q 'une seule PR finale' "$policy"
  rg -Fq 'configurer ses options `Backlog`, `In progress`, `Review` et `Done`' "$policy"
  rg -q 'README.*documentation.*changelog' "$policy"
done
for wrapper in "$root/starter-kit-codex/.codex/policies/TRELLO-VISUAL-SYSTEM.md" "$root/starter-kit-claude/.claude/policies/TRELLO-VISUAL-SYSTEM.md"; do rg -q 'PROJECT-TRACKER-VISUAL-SYSTEM.md' "$wrapper"; done
for validator in "$root/starter-kit-codex/.codex/scripts/validate-project-tracker.py" "$root/starter-kit-claude/.claude/scripts/validate-project-tracker.py"; do test -s "$validator"; done
cmp -s "$root/starter-kit-codex/.codex/scripts/validate-project-tracker.py" "$root/starter-kit-claude/.claude/scripts/validate-project-tracker.py"
for skill in "$root/starter-kit-codex/.codex/skills/trello-planning/SKILL.md" "$root/starter-kit-claude/.claude/skills/trello-planning/SKILL.md"; do
  rg -q 'connecteurs Trello déjà disponibles' "$skill"
  rg -q 'lecture dédiée' "$skill"
  rg -q 'une seule PR finale' "$skill"
  ! rg -q 'Conserver exactement trois listes|Todo.*In Progress.*Done' "$skill"
done
for skill in "$root/starter-kit-codex/.codex/skills/github-projects-planning/SKILL.md" "$root/starter-kit-claude/.claude/skills/github-projects-planning/SKILL.md"; do
  rg -q 'Backlog.*In progress.*Review.*Done' "$skill"
  rg -q 'une seule PR finale' "$skill"
  ! rg -q 'Les trois statuts de travail canoniques sont.*Todo' "$skill"
done
echo "PROJECT-TRACKER-POLICY: OK"
