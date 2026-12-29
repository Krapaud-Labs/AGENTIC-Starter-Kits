# V3-001  :  Inventaire initial des adaptateurs de hooks

## Référence

Baseline `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`, version déclarée 2.1.24.

## Configuration structurale observée

Les deux configurations `hooks.json` déclarent une entrée pour chacun des sept événements suivants :

| Événement logique | Codex | Claude Code | Résultat structurel |
|---|---:|---:|---|
| SessionStart | 1 | 1 | paire déclarée |
| PreToolUse | 1 | 1 | paire déclarée |
| PermissionRequest | 1 | 1 | paire déclarée |
| PostToolUse | 1 | 1 | paire déclarée |
| SubagentStart | 1 | 1 | paire déclarée |
| SubagentStop | 1 | 1 | paire déclarée |
| Stop | 1 | 1 | paire déclarée |

Les deux distributions possèdent les mêmes noms de scripts de hooks : `hook-runtime.sh`, `permission-request.sh`, `post-tool-use.sh`, `pre-push`, `pre-tool-use.sh`, `session-start.sh`, `stop.sh`, `subagent-start.sh`, `subagent-stop.sh`.

## Ce que cela établit

La surface de configuration et les noms de scripts sont parallèles. Cette constatation ne prouve pas l’équivalence de payloads, codes de sortie, politiques d’autorisation ou ordre d’exécution. Le test `tests/test-hook-event-shapes.sh` passé dans la suite shell valide certaines formes d’événements; il ne constitue pas un test end-to-end de deux extensions natives installées.

## Contrôles encore requis

- Comparer chaque entrée des configurations, commande, matcher, timeout, sélecteur d’événement et comportement d’échec.
- Relier chaque script aux formats d’événement attendus et aux tests correspondants.
- Exécuter les validateurs JSON et tests de contrats déjà présents avec résultats attachés au SHA.
- Marquer les événements non disponibles dans une plateforme comme adaptation ou limitation vérifiée, non comme parité implicite.

Statut : inventaire structural établi; comparaison sémantique complète et observation native non établies.
