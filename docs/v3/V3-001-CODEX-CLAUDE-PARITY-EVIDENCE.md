# V3-001  :  Preuve initiale de parité Codex / Claude

## Baseline

- Commit : `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`
- Arbre : `a8b6a44961a73ba425e757fa7abe96aecadb2f71`
- Version des manifestes : 2.1.24

## Résultats vérifiés dans l’arbre Git

| Surface | Codex | Claude Code | Résultat |
|---|---|---|---|
| Définitions de rôles | 19 fichiers TOML | 19 fichiers Markdown | mêmes identifiants de rôle |
| Skills | 15 fichiers SKILL.md | 15 fichiers SKILL.md | mêmes chemins relatifs |
| Contrat global des spécialistes | `SPECIALIST-CONTRACTS.toml` | `SPECIALIST-CONTRACTS.toml` | mêmes valeurs TOML hors commentaires |
| Manifestes kit | `.codex/KIT.toml` | `.claude/KIT.toml` | version 2.1.24; orchestrateur distinct |
| Hooks | configuration et scripts Codex | configuration et scripts Claude | surface à comparer événement par événement |
| Politiques et scripts | arborescences dédiées | arborescences dédiées | parité comportementale non encore établie |

Le diff des valeurs TOML, commentaires exclus, est vide. Les fichiers diffèrent dans leurs commentaires d’en-tête et ont des SHA de blob distincts. Les listes triées des identifiants d’agents et des chemins de skills n’ont montré aucun écart.

## Limites de preuve

La parité des noms et du contrat partagé ne prouve pas la parité des rôles : les définitions natives ont des formats différents et peuvent diverger en instructions, permissions, outils, modèles et déclencheurs. La présence de tests de parité ne prouve pas leur couverture complète; leur implémentation doit être lue et exécutée.

Aucun test d’intégration natif Codex ou Claude Code n’a été exécuté dans cette vérification. Les adaptations propres à chaque plateforme doivent être distinguées des écarts accidentels.

## Suite nécessaire pour clôturer cette partie

1. Comparer les 19 rôles champ par champ : responsabilités, exclusions, outils, modèle, effort, prérequis, sorties et critères de fin.
2. Comparer les 15 skills par contenu et références de fichiers.
3. Relier chaque hook et script à sa capacité, sa politique et ses tests.
4. Exécuter les contrôles de parité pertinents, inspecter leur code et documenter les faux positifs ou angles morts.
5. Compléter la matrice principale avant toute décision de transfert V3.

Statut : preuve structurelle initiale vérifiée; audit sémantique et comportemental incomplet.
