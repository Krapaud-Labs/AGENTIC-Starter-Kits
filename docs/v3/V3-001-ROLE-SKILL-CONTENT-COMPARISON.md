# V3-001 — Comparaison de contenu des rôles et skills

## Baseline et méthode

Comparaison locale des fichiers de l’arbre Git de `HEAD` au SHA `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`. Les skills Markdown ont été comparés octet pour octet et par similarité de séquence. Les définitions d’agents TOML et Markdown ne sont pas directement comparables par similarité brute, car leurs formats et consignes de plateforme diffèrent.

## Skills

Les deux kits contiennent les mêmes 15 chemins de skills. Résultats de comparaison normalisée brute :

| Skill | Similarité des textes | Lignes Codex / Claude |
|---|---:|---:|
| conception | 0,980 | 40 / 45 |
| coordination | 0,994 | 90 / 95 |
| cost-optimization | 0,949 | 33 / 38 |
| delivery | 0,972 | 38 / 43 |
| documentation-audit | 0,972 | 44 / 49 |
| documentation-authoring | 0,973 | 41 / 46 |
| github-projects-planning | 0,998 | 58 / 58 |
| implementation | 0,966 | 43 / 48 |
| project-intake | 0,977 | 43 / 48 |
| project-onboarding | 0,985 | 50 / 55 |
| quality-audit | 0,970 | 42 / 47 |
| quality-journal | 0,963 | 36 / 41 |
| security-audit | 0,962 | 38 / 43 |
| trello-planning | 0,999 | 41 / 41 |
| visual-design | 0,989 | 79 / 84 |

Les 15 skills sont très proches en contenu, mais ne sont pas textuellement identiques. L’écart de lignes indique notamment un ajout de texte dans Claude; l’équivalence d’intention n’est pas encore vérifiée. Aucune conclusion de parité complète n’est autorisée par le score de similarité seul.

## Agents

Les deux côtés contiennent 19 identifiants correspondants. Les formats divergent (TOML Codex, Markdown Claude), donc les scores textuels bruts sont non interprétables pour juger la qualité. Ils confirment uniquement que les fichiers ne sont pas des copies textuelles.

La vérification sémantique doit extraire et comparer pour chaque rôle : mission, exclusions, déclencheurs, permissions/outils, modèle, effort, contexte à lire, livrables, critères d’arrêt et revue. Le contrat global partagé et les noms identiques ne couvrent pas ces champs.

## Conclusion V3-001

- Parité des identifiants : vérifiée pour agents et skills.
- Contrat global des spécialistes : valeurs TOML identiques hors commentaires; les deux fichiers ne sont pas identiques octet pour octet.
- Skills : similarité textuelle mesurée, écarts spécifiques non encore qualifiés.
- Définitions d’agents : correspondance sémantique champ par champ non terminée.
- Parité de comportement natif : non prouvée.
- Aucun test de performance ou d’exécution inter-moteur n’est déduit de cette comparaison statique.

Prochaine étape d’inventaire : qualifier les écarts des 15 skills puis extraire les champs des 19 agents avant de décider s’ils sont des adaptations légitimes ou des incohérences à corriger en V3.
