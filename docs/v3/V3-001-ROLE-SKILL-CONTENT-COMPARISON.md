# V3-001  :  Comparaison de contenu des rôles et skills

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

## Audit sémantique des 19 agents

Une revue spécialisée statique a comparé les 19 paires de définitions, le contrat global, les index et les déclarations de skills. Elle établit des différences de représentation et de contenu, pas le comportement effectif des deux moteurs.

| Rôle | Constat comparatif |
|---|---|
| accessibilite | Intention commune. Codex structure entrées, livrables et refus; Claude les exprime plus brièvement en prose. Équivalence complète non démontrée. |
| auditeur | Indépendance et preuves présentes dans les deux. Codex formalise les sorties et refus; Claude ajoute des consignes en prose. |
| backend | Périmètre commun. Les artefacts et interdictions sont structurés dans Codex et davantage rédigés en prose dans Claude. |
| concepteur | Intention de conception commune. Les portes sont structurées dans Codex; Claude décrit davantage le déroulé. |
| conformite | Applicabilité et preuve présentes des deux côtés; différence de structure, parité détaillée non démontrée. |
| coordinateur | Rôle commun. La définition Claude est sensiblement plus longue et comporte des directives opérationnelles additionnelles; le contrat Codex expose plusieurs contraintes comme champs structurés. |
| cybersecurite | Périmètre commun. Codex structure escalade, sorties et refus; Claude les formule en prose. |
| data | Périmètre commun. Codex détaille migrations, intégrité et refus sous forme structurée; Claude est plus bref. |
| devops | Périmètre commun. Codex rend les sorties et restrictions explicites en champs; Claude utilise surtout la prose. |
| documentation | Périmètre commun. Les livrables et refus sont structurés dans Codex et moins détaillés dans le fichier Claude. |
| frontend | Claude ajoute des instructions détaillées sur la composition, la structure, les preuves Playwright et la cadence des audits. Codex expose une partie des exigences sous forme de champs structurés, sans texte équivalent pour chaque consigne. |
| image-generation | Intention commune de qualité et provenance. Claude ajoute des vérifications explicites de rendu, zoom, mode sombre et mobile; Codex exige notamment variantes responsive et preuves visuelles. |
| juriste | Précautions et sources présentes des deux côtés. Codex exige explicitement juridiction et sources officielles datées; Claude formule ces attentes en prose. |
| performance | Périmètre commun; Claude ne reprend pas explicitement la limitation Codex qui restreint les analyses rapides au chemin concerné. |
| produit | Périmètre commun; Claude ne reprend pas explicitement la limitation Codex des analyses rapides au périmètre de la carte. |
| qa | Forte proximité sur audit ciblé versus complet et Playwright pour les preuves visuelles. Codex référence en plus la politique de preuve visuelle dans les lectures requises. |
| release | Forte proximité sur livraison et GitFlow; les restrictions sont plus structurées côté Codex. |
| seo | Divergence importante au niveau des définitions de rôle : Claude détaille des audits séparés SEO/GEO/E-E-A-T, l'état initial, la recherche et la transmission au frontend. Codex définit sorties, interdictions et politiques, mais ne décrit pas dans ce fichier un workflow aussi détaillé. Cela ne prouve pas que le reste du kit ne couvre pas ces besoins. |
| ux-research | Intention commune; Claude ne reprend pas explicitement la limitation Codex qui circonscrit la recherche rapide au parcours concerné. |

Les modèles, efforts et profils sont des réglages propres aux plateformes. Ils ne sont pas déclarés équivalents et cette comparaison ne vérifie pas leur disponibilité, leur sélection ni leur application par les extensions. Le rôle `image-generation` existe dans les deux kits, mais il manque toujours à `role_defaults` de la configuration Codex relevée pendant l'inventaire.

## Audit des 15 skills

Les 15 répertoires et fichiers existent dans les deux distributions. Les statuts ci-dessous portent sur le corps du workflow et les adaptations identifiées, non sur l'activation réelle.

| Skill | Résultat statique | Écart vérifié |
|---|---|---|
| conception | PARTIAL | Corps du workflow identique; frontmatter Claude ajouté. |
| coordination | DIFFERENT | Frontmatter et chemins de profil adaptés; une ligne de fixture QA diffère également. |
| cost-optimization | PARTIAL | Corps identique; frontmatter Claude ajouté. |
| delivery | PARTIAL | Corps identique; frontmatter Claude ajouté. |
| documentation-audit | DIFFERENT | Le frontmatter Claude déclare `documentation-quality`, pas `documentation-audit`. |
| documentation-authoring | DIFFERENT | Le frontmatter Claude déclare aussi `documentation-quality`; doublon de nom interne avec documentation-audit. |
| github-projects-planning | DIFFERENT | Frontmatter absent côté Codex; chemins du validateur adaptés côté Claude. |
| implementation | DIFFERENT | Frontmatter Claude et chemin du profil projet adapté. |
| project-intake | DIFFERENT | Frontmatter et chemins brief, templates et politiques adaptés à Claude. |
| project-onboarding | DIFFERENT | Frontmatter et chemins de configuration/script adaptés. |
| quality-audit | PARTIAL | Corps identique; frontmatter Claude ajouté. |
| quality-journal | PARTIAL | Corps identique; frontmatter Claude ajouté. |
| security-audit | PARTIAL | Corps identique; frontmatter Claude ajouté. |
| trello-planning | DIFFERENT | Frontmatter absent côté Codex; chemin du validateur adapté côté Claude. |
| visual-design | PARTIAL | Corps identique; frontmatter Claude ajouté. |

Le contrôle de préflight Claude vérifie la présence d'un nom et d'une description, mais l'audit n'a pas trouvé de test d'unicité des noms internes. L'existence, la déclaration dans un rôle ou une instruction de chargement ne prouve pas qu'une extension a réellement chargé ou appliqué un skill.

## Conclusions V3-001 pour CAP-007 et CAP-008

- Noms et chemins : 19 rôles et 15 skills présents dans les deux kits.
- Contrat global des spécialistes : valeurs TOML identiques hors commentaires; ce constat ne garantit pas l'équivalence de chaque définition.
- Rôles : comparaison statique menée sur les 19 paires; écarts de structure ou de détail consignés ci-dessus. La divergence de consignes SEO est importante et doit être évaluée avant migration.
- Skills : comparaison menée sur les 15 paires; doublon de nom interne Claude identifié pour les deux skills documentaires.
- Chargement effectif, dispatch natif, modèle réellement choisi et application des règles par Codex ou Claude Code : non prouvés.
- Ces constats alimentent les cartes de migration V3; ils ne constituent pas une correction des kits V2 ni une décision de transfert.

