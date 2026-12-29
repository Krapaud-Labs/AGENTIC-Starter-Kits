# V3-001 : Comparaison de contenu des rôles et skills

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

Une revue spécialisée a comparé les 19 paires de définitions à la baseline. Les références ci-dessous pointent vers les lignes réellement examinées. « Adaptation » signifie que l’intention est présente mais encodée différemment, notamment en prose Claude plutôt qu’en champs Codex structurés.

| Rôle | Preuve Codex | Preuve Claude | Classement et constat |
|---|---|---|---|
| accessibilite | `agents/accessibilite.toml:10-12` | `agents/accessibilite.md:8-10` | ADAPTATION. Cadence et livrables présents dans les deux; modèle Codex `gpt-5.6-terra`, Claude `sonnet`. |
| auditeur | `agents/auditeur.toml:10-13` | `agents/auditeur.md:9-11` | ADAPTATION. Sorties et déclencheurs structurés dans Codex, exprimés en prose dans Claude; Claude ajoute des consignes visuelles. |
| backend | `agents/backend.toml:9-12` | `agents/backend.md:7-9` | ADAPTATION. Portée, cas négatifs et migrations se recoupent; les champs `execution_rule`, `must_produce` et `forbidden` Codex n’ont pas d’équivalents structurés dans Claude. |
| concepteur | `agents/concepteur.toml:9-11` | `agents/concepteur.md:7-9` | ADAPTATION. Mission proche, livrables et limites formulés différemment; modèle Codex `gpt-5.6-sol`, Claude `opus`. |
| conformite | `agents/conformite.toml:9-12` | `agents/conformite.md:8-10` | ADAPTATION. Même limitation de périmètre, sorties formalisées différemment. |
| coordinateur | `agents/coordinateur.toml:7-12` | `agents/coordinateur.md:8-22` | DIVERGENCE. Claude ajoute des règles opérationnelles de continuité et d’état runtime; Codex rend plus de contraintes directement structurées. Modèles `gpt-5.6-sol` et `opus`; Claude ne déclare pas de liste `skills` en frontmatter. |
| cybersecurite | `agents/cybersecurite.toml:9-13` | `agents/cybersecurite.md:7-9` | ADAPTATION. Blocage critique présent des deux côtés; `can_block_critical_risk` est un champ structuré uniquement dans Codex. |
| data | `agents/data.toml:9-12` | `agents/data.md:8-10` | ADAPTATION. Le contrôle ciblé et les livrables propres aux données sont plus explicites dans Codex. |
| devops | `agents/devops.toml:9-12` | `agents/devops.md:8-10` | EQUIVALENT-INTENT. Même portée d’outillage/livraison, règle structurée dans Codex et écrite en prose dans Claude. |
| documentation | `agents/documentation.toml:9-12` | `agents/documentation.md:8-10` | DIVERGENCE. Claude ne reprend pas explicitement la cadence Codex qui limite une correction aux documents concernés et conditionne la consolidation globale. |
| frontend | `agents/frontend.toml:9-13` | `agents/frontend.md:8-20` | ADAPTATION. La cadence d’audit est présente dans les deux, structurée dans Codex et détaillée en prose dans Claude; Claude ajoute des contrôles visuels et médias. |
| image-generation | `agents/image-generation.toml:7-11` | `agents/image-generation.md:13-19` | ADAPTATION. Provenance et variantes présentes; Claude ajoute les vérifications zoom, mode sombre et mobile. |
| juriste | `agents/juriste.toml:9-12` | `agents/juriste.md:8-10` | EQUIVALENT-INTENT. Juridiction, dates et prudence présentes des deux côtés; modèle propre à chaque moteur. |
| performance | `agents/performance.toml:9-12` | `agents/performance.md:8-10` | DIVERGENCE. Claude ne précise pas la règle Codex de mesure ciblée ni le déclencheur d’audit global. |
| produit | `agents/produit.toml:9-12` | `agents/produit.md:8-10` | DIVERGENCE. Claude ne précise pas le cadrage à la carte ni le déclencheur d’audit global présent dans Codex. |
| qa | `agents/qa.toml:9-12` | `agents/qa.md:8-12` | ADAPTATION. Cadence ciblée et Playwright présents des deux côtés; politique de preuve visuelle explicitement requise dans les lectures Codex. |
| release | `agents/release.toml:9-12` | `agents/release.md:8-10` | EQUIVALENT-INTENT. Portée GitFlow/livraison similaire, structure différente. |
| seo | `agents/seo.toml:6-11` | `agents/seo.md:5,8-12` | DIVERGENCE importante. Claude détaille SEO/GEO/E-E-A-T, baseline, recherche et handoff frontend; ce workflow n’est pas décrit avec le même détail dans le rôle Codex. Skills différentes : `quality-audit` et `web-research`. |
| ux-research | `agents/ux_research.toml:9-12` | `agents/ux_research.md:8-10` | DIVERGENCE. Claude ne précise pas le ciblage du parcours ni le déclencheur d’audit global Codex. |

Les chemins ci-dessus sont relatifs à `starter-kit-codex/.codex/` pour les fichiers TOML et à `starter-kit-claude/.claude/` pour les fichiers Markdown. Les modèles et efforts sont propres aux moteurs; cette comparaison ne prouve ni disponibilité, ni sélection effective, ni coût. La revue porte sur les définitions et ne prouve pas l’application des instructions par les extensions.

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

Les sources de chaque ligne sont les paires `starter-kit-codex/.codex/skills/<skill>/SKILL.md` et `starter-kit-claude/.claude/skills/<skill>/SKILL.md`, extraites de la baseline. Pour les deux collisions, les noms Claude sont explicitement à la ligne 2 de `starter-kit-claude/.claude/skills/documentation-audit/SKILL.md` et `starter-kit-claude/.claude/skills/documentation-authoring/SKILL.md`. Les différences de contenu ne prouvent pas à elles seules quel skill un moteur charge.

Le contrôle de préflight Claude vérifie la présence d'un nom et d'une description, mais l'audit n'a pas trouvé de test d'unicité des noms internes. L'existence, la déclaration dans un rôle ou une instruction de chargement ne prouve pas qu'une extension a réellement chargé ou appliqué un skill.

## Conclusions V3-001 pour CAP-007 et CAP-008

- Noms et chemins : 19 rôles et 15 skills présents dans les deux kits.
- Contrat global des spécialistes : valeurs TOML identiques hors commentaires; ce constat ne garantit pas l'équivalence de chaque définition.
- Rôles : comparaison statique menée sur les 19 paires; écarts de structure ou de détail consignés ci-dessus. La divergence de consignes SEO est importante et doit être évaluée avant migration.
- Skills : comparaison menée sur les 15 paires; doublon de nom interne Claude identifié pour les deux skills documentaires.
- Chargement effectif, dispatch natif, modèle réellement choisi et application des règles par Codex ou Claude Code : non prouvés.
- Ces constats alimentent les cartes de migration V3; ils ne constituent pas une correction des kits V2 ni une décision de transfert.

