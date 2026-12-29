# V3-001 : Correspondance incidents et tests exécutés

## Baseline d’exécution

- Révision testée : `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`.
- Les suites ont été relancées depuis un clone Git temporaire propre, détaché à ce SHA. Les deux fichiers non suivis déjà présents dans le checkout de travail n’ont donc pas été inclus.
- Shell : `bash scripts/run-shell-contract-suite.sh` : 74 contrats exécutés, 0 échec, code 0.
- Python : `python3 -m unittest discover -s tests -p 'test_*.py'` : 59 tests, code 0.
- Ces commandes prouvent les suites locales existantes à cette révision. Elles ne prouvent pas les intégrations natives externes.
- Ces résultats couvrent les tests locaux existants. Ils ne démontrent pas un appel natif à Codex, Claude Code, GitHub Projects, Trello ou au navigateur.

## Sorties enregistrées des suites locales

Exécution refaite sur un clone Git temporaire propre, détaché à la baseline ci-dessus. Les deux fichiers non suivis du checkout de travail n’étaient pas présents dans ce clone.

Commande shell : `bash scripts/run-shell-contract-suite.sh`.

```text
Contrats shell exécutés: 74; échecs: 0
exit code: 0
```

Commande Python : `python3 -m unittest discover -s tests -p 'test_*.py'`.

```text
Ran 59 tests in 0.861s

OK
exit code: 0
```

Les messages `BUILD-FRESHNESS: build interdit depuis main` présents avant le résumé Python sont des sorties attendues de tests négatifs; le processus s’achève avec `OK` et code 0. Ces sorties documentent les suites locales sur la baseline, pas les intégrations natives ou distantes.


## Résultats des replays locaux ciblés

Les scénarios de contrat locaux associés aux dix familles ont été exécutés à nouveau depuis le checkout propre à la baseline `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`. Tous les scripts listés ci-dessous ont terminé avec le code 0. Il s’agit de replays de fixtures/contrats locaux, et non d’une reproduction des sessions historiques ou d’une observation native de Codex, Claude Code ou d’un service externe.

| Famille | Scripts exécutés | Résultat observé |
|---|---|---|
| INC-01 | `test-terminal-runtime-canonicalization.sh`, `test-terminal-transition-autonomy.sh`, `test-stop-preserves-runtime-lock.sh`, `test-hook-recovery-scenarios.sh` | 4/4 PASS |
| INC-02 | `test-runtime-normalization.sh`, `test-runtime-bootstrap.sh`, `test-runtime-legacy-read.sh`, `test-native-goal-recovery.sh`, `test-obligation-current-work-item.sh` | 5/5 PASS |
| INC-03 | `test-shared-sync-transaction.sh`, `test-sync-installed-snapshot.sh`, `test-sync-archive-version-match.sh`, `test-sync-git-fetch-fallback.sh`, `test-sync-diagnostics.sh`, `test-session-start-offline.sh` | 6/6 PASS |
| INC-04 | `test-entrypoint-symlink-repair.sh` | 1/1 PASS |
| INC-05 | `test-session-lock-recovery.sh`, `test-session-start-cache-scope.sh`, `test-session-sync-timeout.sh` | 3/3 PASS |
| INC-06 | `test-specialist-delegation.sh`, `test-specialist-role-boundaries.sh`, `test-subagent-report-recovery.sh`, `test-parallel-intermediate-request.sh`, `test-tool-recovery-policy.sh`, `test-pending-question-hook.sh` | 6/6 PASS |
| INC-07 | `test-obligation-current-work-item.sh`, `tests/test_migrate_agentic_card.py`, `test-project-tracker-policy.sh` | 3/3 PASS |
| INC-08 | `test-worktree-root-routing.sh`, `tests/test_build_freshness_policy.py` | 2/2 PASS |
| INC-09 | `test-permission-request.sh`, `test-session-start-offline.sh`, `test-tool-recovery-policy.sh`, `scripts/test-integration-preflight.sh`, `test-external-evidence.sh`, `tests/test_chaos_observability.py` | 6/6 PASS |
| INC-10 | `test-cancelled-goal-terminal.sh`, `test-session-isolation.sh`, `test-pending-question-hook.sh`, `test-interactive-response.sh`, `test-parallel-intermediate-request.sh` | 5/5 PASS |

Le lancement final des tests ciblés a terminé avec **41/41 PASS**. Deux premiers appels dans ce tour avaient un chemin relatif incorrect; ils ont été corrigés, puis les fichiers réellement présents ont été exécutés avec succès. Ces erreurs de commande ne sont pas des échecs de test. Elles ne changent pas les gaps de couverture ci-dessous : concurrence réelle, intégrations natives/distantes, compatibilité OS complète et scénarios non explicitement assertés restent non démontrés.

## Carte de couverture initiale

| Incident | Tests exécutés identifiés | Couverture observée | Non démontré / travail restant |
|---|---|---|---|
| INC-01 Clôture et Stop | `test-terminal-runtime-canonicalization.sh`, `test-terminal-transition-autonomy.sh`, `test-stop-preserves-runtime-lock.sh`, `test-hook-recovery-scenarios.sh` | Assertions inspectées : finalisation locale, champs terminaux, refus si preuve CI manque, SHA de CI égal au commit poussé, diagnostic conservé par Stop et verrou runtime préservé | Pas de répétition de Stop avec preuve complète démontrant l’absence de nouvelle action; pas de test d’écriture atomique ni d’un objet de preuve structuré séparé de la prose. PR/CI sont des fixtures, pas une relecture distante réelle; Goal natif après clôture non observé |
| INC-02 Goal/runtime/work item | `test-runtime-normalization.sh`, `test-runtime-bootstrap.sh`, `test-runtime-legacy-read.sh`, `test-native-goal-recovery.sh`, `test-obligation-current-work-item.sh` | Assertions inspectées : champs legacy dupliqués, fallback local, statuts natifs simulés, pointeur d’item courant, registre pending et changement de pointeur | Pas de cycle natif observé, de disparition réelle du Goal après clôture, d’ancienne carte active réconciliée, de plusieurs items actifs, ni de reprise après interruption/compaction démontrée |
| INC-03 Shared sync | `test-shared-sync-transaction.sh`, `test-sync-installed-snapshot.sh`, `test-sync-archive-version-match.sh`, `test-sync-git-fetch-fallback.sh`, `test-sync-diagnostics.sh`, `test-session-start-offline.sh` | Assertions inspectées : snapshot valide ou périmé, archive de mauvaise version, répertoire shared versionné, sauvegarde, second passage déjà vérifié, fallback réseau borné et diagnostic local | curl/GitHub sont stubés : aucun téléchargement ou registre distant réel n’est prouvé. Les interruptions à chaque point de rollback, tous les liens cassés et la matrice multi-OS ne sont pas couverts de façon exhaustive |
| INC-04 Entrypoint symbolique | `test-entrypoint-symlink-repair.sh` | Assertions inspectées : réparation du lien périmé, script copié ou lié, fichier absent, refus d’un lien externe, marqueur exact, ancienne cible inchangée et hash inchangé en état déjà aligné | Le chemin de réparation utilise un utilitaire GNU de fixture : pas de preuve de compatibilité native macOS/BSD/Linux. Marqueurs dupliqués ou mal formés et chargement réel par extension non établis |
| INC-05 Verrous / coûts démarrage | `test-session-lock-recovery.sh`, `test-session-start-cache-scope.sh`, `test-session-sync-timeout.sh` | Assertions inspectées : création/libération, reprise de PID périmé, refus d’un verrou actif, permission refusée conservant le propriétaire, cache indépendant de l’historique et délai borné | Aucun benchmark de durée de démarrage; pas de concurrence avec fichier propriétaire vide/illisible ni de course prouvant qu’un verrou vivant n’est jamais supprimé |
| INC-06 Spécialistes / accès | `test-specialist-delegation.sh`, `test-specialist-role-boundaries.sh`, `test-subagent-report-recovery.sh`, `test-parallel-intermediate-request.sh`, `test-tool-recovery-policy.sh`, `test-pending-question-hook.sh` | Assertions inspectées : affectation avec identifiant, refus d’ID pending ou de scope chevauchant, frontières de rôle, récupération de rapport, lecture permise pendant attente utilisateur et politique de récupération | Pas de preuve qu’un agent natif a été créé ou a eu accès au dépôt; pas de détection runtime d’une capacité absente, ni de fallback humain livré une seule fois sans assimilation à un accord |
| INC-07 Obligations / schémas | `test-obligation-current-work-item.sh`, `tests/test_migrate_agentic_card.py`, `test-project-tracker-policy.sh` | Assertions inspectées : pointeur d’item, génération TSV depuis modèle et refus de clôture avec obligation pending; migration de carte et politique tracker existent dans les suites | Pas de test cité établissant tous les modes/profils, nom de porte inconnu, registre corrompu ni parité de chaque consommateur pre-push/clôture |
| INC-08 Isolation worktree | `test-worktree-root-routing.sh`, tests de build freshness | Assertion inspectée : racine projet et runtime de hook correspondent au worktree Git imbriqué; racine projet explicite résolue. Les tests Python de fraîcheur sont inclus dans la suite de 59 | Couverture de routage de racine seulement; sélection kit/runtime/branche, deux worktrees simultanés, refus de mismatch et preuve commit/branche exacte non démontrés en bout en bout |
| INC-09 Restrictions et capacités | `test-permission-request.sh`, `test-session-start-offline.sh`, `test-tool-recovery-policy.sh`, `test-integration-preflight.sh`, `test-external-evidence.sh`, tests chaos Python | Assertions inspectées : choix allow/deny sur commandes ciblées, réseau stubé, fallback local borné, refus de preuve synthétique ou sans readback externe | Le JSON d’évidence est une fixture avec `read_back: true`; curl/gh sont stubés. Ni connecteur externe, ni service, ni permission OS réelle, ni matrice générale d’outils indisponibles ne sont prouvés. Le fallback externe reste NOT PROVEN |
| INC-10 Annulation / demande concurrente | `test-cancelled-goal-terminal.sh`, `test-session-isolation.sh`, `test-pending-question-hook.sh`, `test-interactive-response.sh`, `test-parallel-intermediate-request.sh` | Assertions inspectées : annulation locale idempotente, état terminal conservé, question à identifiant stable, fallback texte, réponse persistée et refus d’écraser une réponse invalide | Le test de demande intermédiaire vérifie la politique, pas l’ordonnancement runtime. Pas de demande indépendante réelle pendant un Goal, réponse humaine tardive ni deux questions simultanées sans interférence démontrées |

## Interprétation

Un nom de test ou une sortie PASS ne suffit pas à démontrer toute une famille. Les tests exécutés sont des preuves de contrats locaux précis. Les limites restent ouvertes jusqu’à l’inspection de chaque assertion et à la création de scénarios de régression couvrant les cas manquants.

Ce fichier n’est pas le verdict final de MIG-001. La matrice doit encore relier toutes les capacités et les 144 CAT aux sources, tests, incidents, dépendances et décisions V3.
