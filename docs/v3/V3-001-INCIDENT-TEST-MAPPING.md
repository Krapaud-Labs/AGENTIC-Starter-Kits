# V3-001  :  Correspondance incidents et tests exécutés

## Baseline d’exécution

- Révision testée : `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`.
- Les suites ont été relancées depuis un clone Git temporaire propre, détaché à ce SHA. Les deux fichiers non suivis déjà présents dans le checkout de travail n’ont donc pas été inclus.
- Shell : `bash scripts/run-shell-contract-suite.sh`  :  74 contrats exécutés, 0 échec, code 0.
- Python : `python3 -m unittest discover -s tests -p 'test_*.py'`  :  59 tests, code 0.
- Ces commandes prouvent les suites locales existantes à cette révision. Elles ne prouvent pas les intégrations natives externes.
- Ces résultats couvrent les tests locaux existants. Ils ne démontrent pas un appel natif à Codex, Claude Code, GitHub Projects, Trello ou au navigateur.

## Carte de couverture initiale

| Incident | Tests exécutés identifiés | Couverture observée | Non démontré / travail restant |
|---|---|---|---|
| INC-01 Clôture et Stop | `test-terminal-runtime-canonicalization.sh`, `test-terminal-transition-autonomy.sh`, `test-stop-preserves-runtime-lock.sh`, `test-hook-recovery-scenarios.sh` | Tests shell passés; transitions terminales, continuité et conservation du verrou sont explicitement nommées dans leurs sorties | Un scénario unique de clôture complète avec toutes les preuves externes exactes, Goal natif absent après clôture, appels Stop répétés sans nouvelle action |
| INC-02 Goal/runtime/work item | `test-runtime-normalization.sh`, `test-runtime-bootstrap.sh`, `test-runtime-legacy-read.sh`, `test-native-goal-recovery.sh`, `test-obligation-current-work-item.sh` | Tests shell passés; bootstrap, normalisation legacy, fallback Goal et sélection déterministe du work item | Réconciliation contre des états natifs réellement observés et toutes les séquences de compaction/changement de carte |
| INC-03 Shared sync | `test-shared-sync-transaction.sh`, `test-sync-installed-snapshot.sh`, `test-sync-archive-version-match.sh`, `test-sync-git-fetch-fallback.sh`, `test-sync-diagnostics.sh` | Tests shell passés; transaction, snapshot physique, version d’archive, fallback Git et diagnostic | Mutation réelle du registre shared sur OS multiples et interruption à chaque phase; intégration distante réelle |
| INC-04 Entrypoint symbolique | `test-entrypoint-symlink-repair.sh` | Test shell passé; fixtures de réparation et vérification de version pour Codex et Claude | Le cas « déjà aligné, aucun fichier écrit » n’est pas isolé comme preuve distincte; exécution depuis chaque extension et matrice macOS/BSD/Linux effective non vérifiées |
| INC-05 Verrous / coûts démarrage | `test-session-lock-recovery.sh`, `test-session-start-cache-scope.sh`, `test-session-sync-timeout.sh` | Tests shell passés; verrou actif préservé, cache ciblé et timeout borné | Mesure reproductible avec gros historique réel; comportement du système de fichiers sous refus d’accès et verrous partagés réels |
| INC-06 Spécialistes / accès | `test-specialist-delegation.sh`, `test-specialist-role-boundaries.sh`, `test-subagent-report-recovery.sh`, `test-parallel-intermediate-request.sh` | Tests shell passés; contrats de délégation, frontières de rôle et récupération de rapports | Création et exécution d’agents natifs, disponibilité de capacité dans une session réelle et repli approuvé |
| INC-07 Obligations / schémas | `test-obligation-current-work-item.sh`, `tests/test_migrate_agentic_card.py`, `test-project-tracker-policy.sh` | Tests shell ou Python passés dans leurs suites; sélection d’item, migration de carte, règles du tracker | Registre canonique absent/invalide et noms de portes inconnus vérifiés sur les deux moteurs |
| INC-08 Isolation worktree | `test-worktree-root-routing.sh`, tests de build freshness | Le routeur worktree est passé; les tests de build freshness figurent dans les 59 tests Python réussis | Deux worktrees simultanés, runtime distincts et protections contre la lecture du dépôt parent dans un test de bout en bout |
| INC-09 Restrictions et capacités | `test-permission-request.sh`, `test-session-start-offline.sh`, `test-tool-recovery-policy.sh`, `test-integration-preflight.sh`, chaos tests Python | Tests locaux passés; chemins simulés de refus, fallback, préflight et réseau | Permissions OS réelles, socket Docker/Chromium et preuve de distinction entre sandbox, service et périmètre observable |
| INC-10 Annulation / demande concurrente | `test-cancelled-goal-terminal.sh`, `test-session-isolation.sh`, `test-pending-question-hook.sh`, `test-interactive-response.sh` | Tests shell passés; annulation terminale locale, isolation et persistance d’une question | Annulation native et changement de demande en cours de Goal réel, sans réactivation d’un ancien item |

## Interprétation

Un nom de test ou une sortie PASS ne suffit pas à démontrer toute une famille. Les tests exécutés sont des preuves de contrats locaux précis. Les limites restent ouvertes jusqu’à l’inspection de chaque assertion et à la création de scénarios de régression couvrant les cas manquants.

Ce fichier n’est pas le verdict final de MIG-001. La matrice doit encore relier toutes les capacités et les 144 CAT aux sources, tests, incidents, dépendances et décisions V3.
