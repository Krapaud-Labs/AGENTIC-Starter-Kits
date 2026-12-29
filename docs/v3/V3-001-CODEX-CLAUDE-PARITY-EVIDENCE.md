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

## État de la comparaison statique

La comparaison sémantique des 19 rôles et des 15 skills est maintenant consignée dans `V3-001-ROLE-SKILL-CONTENT-COMPARISON.md`. Elle identifie des écarts de structure et de détail, dont une divergence importante dans la définition SEO et un nom interne de skill Claude dupliqué. Le présent fichier reste le constat structurel initial, pas le verdict de parité complète.

Restent à relier au niveau de chaque adaptateur : hooks, scripts, politiques, modèles et critères d’arrêt, puis à vérifier les assertions de leurs tests. L’activation des agents/skills, la sélection effective des modèles et l’ordre réel des événements dans les extensions restent `NOT PROVEN`. Les valeurs des modèles et niveaux d’effort sont propres à chaque moteur et ne sont pas déclarées équivalentes.

Statut : inventaire structurel vérifié; comparaison statique des rôles et skills documentée; comportement natif et parité complète des adaptateurs non établis.
