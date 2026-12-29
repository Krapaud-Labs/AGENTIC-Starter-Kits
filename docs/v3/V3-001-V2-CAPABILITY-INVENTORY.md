# V3-001  :  Inventaire V2 et incidents historiques

- Référence examinée : commit `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`
- Arbre Git : `a8b6a44961a73ba425e757fa7abe96aecadb2f71`
- Version déclarée : 2.1.24
- État : inventaire initial en cours, ne vaut pas validation de migration.

## Méthode et limites

L’inventaire part de l’arbre Git de la release, des manifestes des distributions et de `docs/IMPLEMENTED-FEATURES.md`. La release locale est identifiée par son commit de promotion, car le tag `v2.1.24` n’est pas présent dans le clone local. Les capacités marquées « à examiner » demandent une lecture du code et des tests associés avant décision de transfert. Une description documentaire n’est pas une preuve d’exécution native.

L’arbre Git contient 626 fichiers suivis. Le manifeste exhaustif [`V3-001-SOURCE-FILES.tsv`](V3-001-SOURCE-FILES.tsv) donne le chemin, le blob Git, la distribution et la surface pour chaque entrée. La classification par chemin compte 234 fichiers Codex, 233 Claude et 159 à la racine. Les autres repères sont 38 définitions d’agents (19 par distribution), 30 skills (15 par distribution), 117 fichiers de politiques, 176 scripts dans les distributions et 85 fichiers de tests. Les nombres de distribution désignent des fichiers, non des entrées incluant les répertoires; ces comptages ne mesurent pas la couverture.

## Matrice de capacités

| ID | Capacité V2 | Codex | Claude Code | Sources V2 | Preuve initiale | Limites / décision V3 |
|---|---|---|---|---|---|---|
| CAP-001 | Installation partagée et manifestes de version | présente | présente | `.codex/KIT.toml`, `.claude/KIT.toml`, `install.sh`, `docs/INSTALLATION.md` | manifestes déclarent 2.1.24 | auditer idempotence, intégrité, rollback et parité avant transfert |
| CAP-002 | Point d’entrée et chargement des consignes | `AGENTS.md` | `CLAUDE.md` | racines de distributions, hooks SessionStart | fonctionnalité 2.1.22/2.1.24 décrite dans IMPLEMENTED-FEATURES | disponibilité et comportement dépendent des extensions natives |
| CAP-003 | Hooks de cycle de vie | `hooks.json` | `.claude/hooks.json` | hooks SessionStart, PreToolUse, PermissionRequest, PostToolUse, SubagentStart/Stop, Stop | contrats et tests de formes d’événements présents | tester événement réel par moteur, distinction simulation/natif |
| CAP-004 | Runtime persistant, Goal et reprise | `.codex/RUNTIME-STATE.md` | `.claude/RUNTIME-STATE.md` | templates, runtime_v2, scripts reconcile/bootstrap/resume | tests runtime, legacy, recovery et terminal | séparer état natif observé du fallback local |
| CAP-005 | Work items, checklist et registre d’obligations | modèle commun adapté | modèle commun adapté | templates work-item, obligations TSV, validateurs | tests current-work-item et obligations | migration des schémas anciens et sélection non ambiguë à prouver |
| CAP-006 | Orchestration et budget de délégation | adaptateur/scripts Codex | adaptateur/scripts Claude | `agentic_orchestration.py`, contrats spécialistes, tests | tests d’orchestration disponibles | contrat Python ne prouve pas création native effective |
| CAP-007 | Agents spécialisés | 19 définitions recensées | 19 définitions recensées | répertoires agents, prompts et contrats | contrôle partiel de contrat/présence; audit statique des 19 rôles documenté dans `V3-001-ROLE-SKILL-CONTENT-COMPARISON.md` | divergence de détail SEO et adaptations de structure relevées; activation native et sélection effective des modèles non prouvées |
| CAP-008 | Skills de tâche | 15 fichiers SKILL recensés | 15 fichiers SKILL recensés | `skills/*/SKILL.md` | présence et comparaison statique des 15 paires documentées dans `V3-001-ROLE-SKILL-CONTENT-COMPARISON.md` | doublon du nom interne Claude pour les deux skills documentaires; activation réelle par chaque moteur non prouvée |
| CAP-009 | Synchronisation du kit partagé | implémentée | implémentée | `sync-workspace-kit.sh`, `update-starter-kit.sh`, registre shared | tests transaction, fallback, diagnostics | mesurer scénarios de source distante, lien et version physique |
| CAP-010 | Contrôle d’outils et registre central | manifeste dédié | manifeste dédié | tool-manifest, ensure-tools, registry scripts | tests central registry et bootstrap | disponibilité varie selon OS, PATH et permissions |
| CAP-011 | GitFlow et vérification avant push | hooks/scripts | hooks/scripts | verify-before-push, validate-card-gitflow, policies | tests GitFlow et branches intégrées | tester hooks installés et état réel du remote |
| CAP-012 | GitHub Projects / Trello | politiques et validateurs | politiques et validateurs | workflow policy, scripts, skills | tests de politiques/sandbox | intégrations natives/distantes non prouvées par simulation |
| CAP-013 | Preuve externe et fraîcheur des builds | scripts de validation | scripts de validation | build freshness, external evidence, visual proof | tests correspondants présents | lier preuve au commit/build/URL réellement observés |
| CAP-014 | Questions interactives et attente | adaptateur Codex | adaptateur Claude | scripts request/resolve-user-input, hooks | tests pending-question et questionnaire | rendu UI persistant dépend de l’extension |
| CAP-015 | Annulation et transitions terminales | runtime/hooks | runtime/hooks | cancel-goal, finalizer, guards | tests cancelled-goal et terminal | ne pas confondre annulation, pause et livraison |
| CAP-016 | Sécurité, permissions et rapports | politiques/scripts | politiques/scripts | SECURITY, PermissionRequest, report_security | tests de sécurité et rapports | limite de détection des scripts arbitraires à documenter |
| CAP-017 | Langfuse facultatif | intégration locale/VPS documentée | intégration locale/VPS documentée | scripts setup/configure, policies, docs | tests d’installation existent | aucun service externe ne doit être présumé opérationnel |
| CAP-018 | Documentation, version et release | documentation partagée | documentation partagée | README, docs, changelog, version history, workflows | validateurs de cohérence présents | vérifier exemples exécutables et parité effective |
| CAP-019 | Observabilité et efficacité | audits/scripts | audits/scripts | context tokens, chaos observability, cost tracker | tests de métriques/contrats | distinguer métriques observées de compteurs indisponibles |

## Décisions d’inventaire pour la migration

Décision commune : aucune capacité recensée n’est supprimée ou exclue de V3 par défaut. Les 19 capacités sont conservées dans le périmètre cible, avec correction et renforcement selon les preuves. Cette décision porte sur le périmètre, pas sur un portage aveugle ni sur une implémentation déjà livrée. Chaque transfert effectif reste conditionné à V3-005. Les différences natives demeurent des adaptations explicites.

| ID | Décision d’inventaire | Adaptation ou réserve obligatoire |
|---|---|---|
| CAP-001 | Conserver l’installation shared et les manifestes de version. | Transfert après preuve d’intégrité, idempotence, rollback et activation de la release physique. |
| CAP-002 | Conserver un point d’entrée par moteur natif. | Ne pas remplacer les entrées Codex et Claude par un fichier supposé commun; vérifier les liens et contrats. |
| CAP-003 | Conserver les hooks comme adaptateurs distincts. | Ne pas aplatir les événements ou permissions qui diffèrent entre moteurs; tester les payloads natifs disponibles. |
| CAP-004 | Conserver l’état durable et la reprise, en séparant état natif observé et fallback local. | Migration de schéma réversible; aucune simulation déclarée comme état natif. |
| CAP-005 | Conserver work items, checklists et obligations. | Modèle versionné, migration des formats legacy et refus explicite des clés inconnues. |
| CAP-006 | Conserver l’orchestration spécialisée et le contrat de délégation. | Le validateur Python ne remplace pas la création native; comparer les capacités effectives avant le transfert. |
| CAP-007 | Conserver les 19 rôles recensés, avec responsabilités et limites révisées. | Corriger les écarts prouvés et tester l’affectation; aucune invocation déduite d’un fichier présent. |
| CAP-008 | Conserver les 15 skills recensés. | Corriger les identifiants en collision et distinguer installation, disponibilité et invocation réelle. |
| CAP-009 | Conserver la synchronisation shared transactionnelle. | Vérifier release physique, manifeste, liens, empreintes et rollback avant tout succès annoncé. |
| CAP-010 | Conserver le registre central d’outils et le bootstrap. | Détecter OS, PATH, versions et permissions; toute installation respecte la permission native. |
| CAP-011 | Conserver GitFlow et les protections de livraison. | Une branche par work item cohérent; aucune promotion vers main sans autorisation explicite. |
| CAP-012 | Conserver les adaptateurs GitHub Projects et Trello lorsqu’ils sont choisis. | Champs, transitions et readback doivent être vérifiés; une fixture ne prouve pas une mutation distante. |
| CAP-013 | Conserver le registre de preuves et la fraîcheur des builds. | Lier chaque preuve au commit, artefact, cible, route, viewport et données observés. |
| CAP-014 | Conserver les questions interactives persistantes. | Identifiant stable et fallback texte; une relance ne vaut ni réponse ni approbation. |
| CAP-015 | Conserver les transitions distinctes de pause, annulation et complétion. | L’annulation reste terminale et distincte d’une livraison réussie. |
| CAP-016 | Conserver les permissions minimales et les rapports assainis. | Ne jamais transmettre de secret; les contrôles ne prétendent pas garantir l’absence de tout script arbitraire. |
| CAP-017 | Conserver Langfuse comme intégration facultative. | Aucun service, compte, coût ou ingestion externe n’est obligatoire par défaut. |
| CAP-018 | Conserver la documentation canonique versionnée. | Corriger les divergences et tester les exemples; ne pas multiplier les références concurrentes. |
| CAP-019 | Conserver l’observabilité et les mesures d’efficacité. | Publier seulement les métriques réellement exposées; ne pas inférer les tokens ou coûts indisponibles. |

## Correspondance CAP, tests exécutés et dépendances repérées

Les dépendances ci-dessous sont des couplages visibles dans les manifestes, scripts et contrats V2. Elles doivent être confirmées sur chaque chemin d’exécution avant le transfert effectif par V3-005. Les suites shell (74/74) et Python (59/59) ont été exécutées sur la baseline propre; les tests restent locaux, sauf mention native explicite.

| CAP | Tests V2 exécutés ou preuve manquante | Surfaces de dépendance/couplage repérées | Limite et décision de migration |
|---|---|---|---|
| CAP-001 | `test-sync-installed-snapshot.sh`, `test-sync-shared-release-path.sh`, `test-shared-sync-transaction.sh` | `.workspace.toml`, manifestes KIT, registre de releases, installateur et liens d’entrée | Scénarios locaux transactionnels; intégrité d’un registre utilisateur réel non prouvée. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-002 | `test-entrypoint-symlink-repair.sh` | `AGENTS.md` ou `CLAUDE.md`, marqueur de version, racine shared active, événement SessionStart | Réparation testée sur fixtures; chargement natif par chaque extension non prouvé. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-003 | `test-hook-event-shapes.sh`, `test-hook-recovery-scenarios.sh` | `hooks.json`, formats d’événement, code de sortie et scripts de chaque adaptateur | Formes locales et scripts testés; ordre et comportement réel des extensions non prouvés. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-004 | `test_runtime_v2.py`, `test_goal_runtime_recovery.py`, tests bootstrap/normalisation/legacy/native-goal | runtime local, schéma, work item courant, API/état natif du Goal lorsqu’exposé | Le runtime local est couvert; la réconciliation sur un Goal natif réel ne l’est pas par ces tests. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-005 | `test-obligation-current-work-item.sh`, `test_migrate_agentic_card.py` | modèle work item, registre TSV, schéma de porte et sélection de l’item courant | Migration et sélection locales; registres absents/inconnus et synchronisation distante restent à prouver. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-006 | `test_agentic_orchestration.py`, `test-specialist-delegation.sh`, `test-parallel-intermediate-request.sh` | contrat spécialiste, profils de modèles, déclaration des capacités, budget et événements natifs | Le validateur Python et les fixtures passent; aucune création native n’est déduite d’un test local. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-007 | `test-agent-contract-parity.sh`, `test-specialist-role-boundaries.sh` | 19 fichiers de rôle par moteur, contrat partagé, modèles et références de skills | Le test de parité est partiel; revue sémantique statique des 19 rôles documentée; l’activation et le comportement natifs restent non prouvés. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-008 | Preuve de présence et comparaison des 15 fichiers par moteur; aucun test dédié d’activation native identifié | découverte des skills, chemins référencés par les rôles et règles de chargement propres au moteur | Présence et similarité ne prouvent pas qu’un skill est invoqué ou appliqué. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-009 | `test-sync-installed-snapshot.sh`, `test-sync-archive-version-match.sh`, `test-sync-git-fetch-fallback.sh`, `test-sync-diagnostics.sh` | manifestes, version physique, registre, transports raw/gh/git, sauvegarde et rollback | Fallback et transactions simulés/localisés; mutation du registre partagé réel et panne multi-OS non prouvées. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-010 | `test-central-tool-registry.sh`, `test-tool-recovery-policy.sh`, `test-verify-billing-mode.sh` | manifeste d’outils, PATH, registre partagé, OS, gestionnaire d’installation et permission | Les contrats et scénarios isolés passent; installation globale réelle non revendiquée. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-011 | `test-executable-gates.sh`, `test-gitflow-pr-efficiency.sh`, `test-integrated-branch-cleanup.sh` | racine Git/worktree, branche protégée, hooks, remote, CI et règles de fusion | Tests de contrats sur dépôts temporaires; protection et CI d’un dépôt distant ne sont pas prouvées ici. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-012 | `test_github_project_workflow.py`, `test-project-tracker-policy.sh`, `test-integration-preflight.sh` | schémas de champs GitHub Projects/Trello, connecteur, permissions et statut distant | Fixtures et politiques locales; écriture puis relecture d’un tableau réel non prouvées. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-013 | `test_build_freshness_policy.py`, `test_visual_proof_manifest.py`, `test-visual-proof-policy.sh` | SHA source, build/image servi, URL/route, viewport, données et capture | Validateurs et fixtures locales; parcours authentifié ou service en production non simulés comme preuve. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-014 | `test-pending-question-hook.sh`, `test-interactive-response.sh`, `test-questionnaire-lock.sh` | identifiant de question stable, runtime, interface native et fallback texte | Persistance locale testée; affichage/reprise réelle dans chaque extension non prouvé. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-015 | `test-cancelled-goal-terminal.sh`, `test-terminal-runtime-canonicalization.sh`, `test-terminal-transition-autonomy.sh` | transitions runtime, état natif du Goal, registre d’obligations et preuves de livraison | Annulation locale et transitions testées; comportement natif complet reste distinct. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-016 | `test-permission-request.sh`, `test_report_security.py`, `test_report_security_qa.py` | hook de permission, politiques de fichiers/réseau, assainisseur de rapport et stockage | Fixtures locales de refus/rédaction; protection contre toute donnée sensible ou script arbitraire non garantie par ces tests seuls. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-017 | `test-langfuse-installation.sh` | choix opt-in, Docker local ou VPS, configuration, secrets et endpoint de trace | Configuration testée localement; service Langfuse opérationnel ou ingestion réelle non prouvée. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-018 | `test-installation-documentation.sh`, `test-brief-templates.sh`, validations de documentation et release | sources Markdown, manifestes de version, changelog, templates et workflows CI | Cohérence ciblée vérifiée; exemples et documentation de toutes les fonctions ne sont pas encore audités ligne par ligne. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |
| CAP-019 | `test-context-cost-controls.sh`, `test_chaos_observability.py`, `scripts/test_context_token_audit.py` | index de contexte, compteurs exposés par le moteur, temps, retries, journaux | Mesures locales/synthétiques; tokens réellement consommés et métriques natives ne sont pas inférés quand indisponibles. La capacité est conservée dans le périmètre; transfert implémenté uniquement après V3-005. |

Cette correspondance complète les dix familles d’incidents ci-dessous. Elle ne remplace ni la comparaison sémantique des rôles et skills, ni la reproduction des scénarios qui restent marqués comme gaps.

## Dix familles d’incidents à reproduire

| ID | Famille | Sources V2 à confronter | Scénario de régression requis | État initial |
|---|---|---|---|---|
| INC-01 | Clôture et boucles Stop | runtime finalizer, guard-before-response, hooks Stop, tests terminal | livrer avec preuves puis appeler Stop plusieurs fois; succès idempotent, preuves absentes restent bloquantes avec champs nommés | à reproduire |
| INC-02 | Divergence Goal/runtime/work item | runtime_v2, reconcile/normalize, obligations, tests recovery/legacy | compaction, Goal retiré après completion, ancien item actif, runtime legacy dupliqué, reprise après interruption | à reproduire |
| INC-03 | Synchronisation shared faussement à jour | sync, release resolver, manifestes, tests transaction/version | version déclarée correcte avec release absente, lien cassé/ancien, contenu périmé, fallback réseau borné et rollback | à reproduire |
| INC-04 | Entrypoint symbolique et réparation | update-entrypoint-contract, validate-entrypoint, tests symlink | script copié ou lié, entrée manquante, lien managed et lien extérieur, macOS/BSD et Linux | partiellement documenté, comportement à rejouer |
| INC-05 | Verrous et scans coûteux | lock-utils, session-start-gate, verify-before-push, tests cache/lock | historique volumineux, verrou vivant/illisible/vide, concurrence; ne jamais supprimer propriétaire incertain | à reproduire |
| INC-06 | Spécialistes et blocage d’accès | contrats agents, hooks subagent, tests delegation/report | outil absent, agent réel absent, rapport non transmis dans événement, fallback autorisé et revue indépendante | à reproduire |
| INC-07 | Schémas d’obligations incohérents | templates TSV, validate-obligations, tests work item | registre absent, statut/champ inconnu, historique ancien et plusieurs items | à reproduire |
| INC-08 | Isolation worktree/projet | root resolver, bind-session, worktree tests | deux worktrees simultanés avec runtime et branches différents; preuve liée au bon root/SHA | à reproduire |
| INC-09 | Restrictions d’environnement et outil indisponible | tool registry, preflight, policies, tests sync/sandbox | permission refusée, DNS indisponible, binaire absent, socket refusé; fallback borné et statut NOT PROVEN | à reproduire |
| INC-10 | Annulation et changement de demande | cancel-goal, session isolation, interactive input, tests | annuler, nouvelle demande indépendante, question en attente, reprise d’un ancien item; aucun Goal annulé réactivé | à reproduire |

## Couverture du catalogue CAT par les cartes du backlog

Les identifiants V3 et CAT ci-dessous ont été relus directement dans les bodies des 42 issues existantes. Chaque numéro d’issue est lié à sa source distante afin de permettre une relecture. Les lignes sans CAT sont les quatre cartes de fondation (V3-001 à V3-004) et la carte de validation finale (V3-042).

Source : bodies GitHub relus sur les issues [#1065](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1065)–[#1106](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1106) le 2026-12-29. Cette table indexe le découpage déjà présent; elle ne recrée ni ne modifie les cartes.

| Carte | Issue | Identifiants CAT déclarés |
|---|---:|---|
| V3-001 | [#1065](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1065) | aucun CAT direct |
| V3-002 | [#1066](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1066) | aucun CAT direct |
| V3-003 | [#1068](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1068) | aucun CAT direct |
| V3-004 | [#1067](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1067) | aucun CAT direct |
| V3-005 | [#1071](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1071) | CAT-138 |
| V3-006 | [#1070](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1070) | CAT-001, CAT-002, CAT-003, CAT-004 |
| V3-007 | [#1069](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1069) | CAT-005, CAT-006, CAT-007, CAT-008 |
| V3-008 | [#1072](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1072) | CAT-009, CAT-010, CAT-011, CAT-012 |
| V3-009 | [#1074](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1074) | CAT-013, CAT-014, CAT-015, CAT-016 |
| V3-010 | [#1073](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1073) | CAT-017, CAT-018, CAT-019, CAT-020 |
| V3-011 | [#1076](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1076) | CAT-021, CAT-022, CAT-023, CAT-024 |
| V3-012 | [#1077](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1077) | CAT-025, CAT-026, CAT-027, CAT-028 |
| V3-013 | [#1075](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1075) | CAT-029, CAT-030, CAT-031, CAT-032 |
| V3-014 | [#1080](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1080) | CAT-033, CAT-034, CAT-035, CAT-036 |
| V3-015 | [#1078](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1078) | CAT-037, CAT-038, CAT-039, CAT-040 |
| V3-016 | [#1079](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1079) | CAT-041, CAT-042, CAT-043, CAT-044 |
| V3-017 | [#1082](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1082) | CAT-045, CAT-046, CAT-047, CAT-048 |
| V3-018 | [#1081](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1081) | CAT-049, CAT-050, CAT-051, CAT-052 |
| V3-019 | [#1083](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1083) | CAT-053, CAT-054, CAT-055, CAT-056 |
| V3-020 | [#1085](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1085) | CAT-057, CAT-058, CAT-059, CAT-060 |
| V3-021 | [#1086](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1086) | CAT-061, CAT-062, CAT-063, CAT-064 |
| V3-022 | [#1084](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1084) | CAT-065, CAT-066, CAT-067, CAT-068 |
| V3-023 | [#1089](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1089) | CAT-069, CAT-070, CAT-071, CAT-072 |
| V3-024 | [#1088](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1088) | CAT-073, CAT-074, CAT-075, CAT-076 |
| V3-025 | [#1087](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1087) | CAT-077, CAT-078, CAT-079, CAT-080 |
| V3-026 | [#1090](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1090) | CAT-081, CAT-082, CAT-083, CAT-084 |
| V3-027 | [#1092](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1092) | CAT-085, CAT-086, CAT-087, CAT-088 |
| V3-028 | [#1091](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1091) | CAT-089, CAT-090, CAT-091, CAT-092 |
| V3-029 | [#1093](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1093) | CAT-093, CAT-094, CAT-095, CAT-096 |
| V3-030 | [#1094](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1094) | CAT-097, CAT-098, CAT-099, CAT-100 |
| V3-031 | [#1095](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1095) | CAT-101, CAT-102, CAT-103, CAT-104 |
| V3-032 | [#1097](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1097) | CAT-105, CAT-106, CAT-107, CAT-108 |
| V3-033 | [#1098](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1098) | CAT-109, CAT-110, CAT-111, CAT-112 |
| V3-034 | [#1096](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1096) | CAT-113, CAT-114, CAT-115, CAT-116 |
| V3-035 | [#1100](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1100) | CAT-117, CAT-118, CAT-119, CAT-120 |
| V3-036 | [#1101](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1101) | CAT-121, CAT-122, CAT-123, CAT-124 |
| V3-037 | [#1099](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1099) | CAT-125, CAT-126, CAT-127, CAT-128 |
| V3-038 | [#1102](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1102) | CAT-129, CAT-130, CAT-131, CAT-132 |
| V3-039 | [#1103](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1103) | CAT-133, CAT-134, CAT-135, CAT-136 |
| V3-040 | [#1104](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1104) | CAT-137, CAT-138, CAT-139, CAT-140 |
| V3-041 | [#1106](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1106) | CAT-141, CAT-142, CAT-143, CAT-144 |
| V3-042 | [#1105](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1105) | aucun CAT direct |

Contrôle de couverture : 144 identifiants CAT distincts détectés sur les 144 attendus; manquants : aucun. Chevauchements : CAT-138 (2 cartes). Les cartes fondation V3-001 à V3-004 et la validation finale V3-042 n’ont pas de CAT directement assigné dans leur body; elles couvrent le socle et la livraison. Le contenu exact des critères reste dans chaque issue.

## Trace initiale CAP vers le backlog V3

Ce croisement relie chaque capacité recensée aux lots existants et à leurs CAT, d’après les titres et critères actuels des 42 issues. Il s’agit d’une orientation d’inventaire : la validation de chaque correspondance au niveau des critères et des implémentations reste à faire dans les cartes concernées.

| CAP | Issues de couverture et CAT | Orientation de migration à auditer |
|---|---|---|
| CAP-001 | V3-036 [#1101](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1101) (CAT-121 à CAT-124), V3-037 [#1099](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1099) (CAT-125 à CAT-128) | Préserver l’installation shared unique; renforcer l’intégrité physique, l’idempotence et le rollback avant transfert. |
| CAP-002 | V3-004 [#1067](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1067) (fondation native, sans CAT), V3-006 [#1070](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1070) (CAT-001 à CAT-004), V3-036 [#1101](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1101) (CAT-121 à CAT-124) | Garder les entrées propres à chaque moteur; valider les liens et ne pas réécrire une entrée déjà conforme. |
| CAP-003 | V3-004 [#1067](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1067) (fondation native, sans CAT), V3-006 [#1070](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1070) (CAT-001 à CAT-004), V3-024 [#1088](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1088) (CAT-073 à CAT-076) | Préserver des adaptateurs séparés; prouver les événements natifs disponibles et distinguer leurs fixtures. |
| CAP-004 | V3-008 [#1072](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1072) (CAT-009 à CAT-012), V3-009 [#1074](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1074) (CAT-013 à CAT-016), V3-012 [#1077](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1077) (CAT-025 à CAT-028) | Préserver séparément Goal natif, runtime local et work item; rendre la récupération canonique et idempotente. |
| CAP-005 | V3-008 [#1072](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1072) (CAT-009 à CAT-012), V3-020 [#1085](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1085) (CAT-057 à CAT-060), V3-021 [#1086](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1086) (CAT-061 à CAT-064), V3-040 [#1104](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1104) (CAT-137 à CAT-140) | Garder un schéma versionné et une seule tâche courante vérifiable; migrer les registres sans effacer l’historique. |
| CAP-006 | V3-010 [#1073](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1073) (CAT-017 à CAT-020), V3-011 [#1076](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1076) (CAT-021 à CAT-024), V3-034 [#1096](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1096) (CAT-113 à CAT-116) | Préserver l’orchestration spécialisée; ne compter que les délégations observées et éviter les agents concurrents sur les mêmes fichiers. |
| CAP-007 | V3-010 [#1073](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1073) (CAT-017 à CAT-020), V3-011 [#1076](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1076) (CAT-021 à CAT-024), V3-038 [#1102](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1102) (CAT-129 à CAT-132) | Garder les rôles distincts; normaliser leur contrat inter-moteur après comparaison sémantique et tests. |
| CAP-008 | V3-004 [#1067](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1067) (fondation native, sans CAT), V3-011 [#1076](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1076) (CAT-021 à CAT-024), V3-038 [#1102](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1102) (CAT-129 à CAT-132) | Conserver les intentions de skills; corriger les identifiants en collision et démontrer l’invocation au lieu de déduire l’activation de la présence. |
| CAP-009 | V3-005 [#1071](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1071) (porte transversale de migration), V3-036 [#1101](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1101) (CAT-121 à CAT-124), V3-037 [#1099](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1099) (CAT-125 à CAT-128) | Préserver la synchronisation transactionnelle; contrôler release physique, manifeste, liens, empreintes et rollback. CAT-138 reste rattachée à la traçabilité documentaire CAP-018 et à la porte de migration, pas à la synchronisation. |
| CAP-010 | V3-006 [#1070](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1070) (CAT-001 à CAT-004), V3-032 [#1097](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1097) (CAT-105 à CAT-108), V3-036 [#1101](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1101) (CAT-121 à CAT-124) | Garder le registre central; séparer outil installé, service actif, permission et intégration réellement disponible. |
| CAP-011 | V3-022 [#1084](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1084) (CAT-065 à CAT-068), V3-023 [#1089](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1089) (CAT-069 à CAT-072), V3-042 [#1105](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1105) (validation finale, sans CAT) | Préserver le GitFlow et les protections CI; l’autorisation de promotion vers main reste distincte. |
| CAP-012 | V3-020 [#1085](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1085) (CAT-057 à CAT-060), V3-021 [#1086](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1086) (CAT-061 à CAT-064) | Conserver les adaptateurs de suivi; rendre chaque mutation idempotente et vérifier l’état distant après écriture. |
| CAP-013 | V3-022 [#1084](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1084) (CAT-065 à CAT-068), V3-024 [#1088](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1088) (CAT-073 à CAT-076), V3-026 [#1090](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1090) (CAT-081 à CAT-084) | Conserver la provenance des preuves; lier source, SHA, build servi, route, viewport et capture fraîche. |
| CAP-014 | V3-012 [#1077](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1077) (CAT-025 à CAT-028), V3-013 [#1075](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1075) (CAT-029 à CAT-032) | Garder une identité de question stable et une réponse persistante; prévoir un fallback texte sans approbation implicite. |
| CAP-015 | V3-009 [#1074](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1074) (CAT-013 à CAT-016), V3-012 [#1077](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1077) (CAT-025 à CAT-028) | Préserver l’annulation comme état terminal distinct de la livraison, sans réactivation silencieuse. |
| CAP-016 | V3-030 [#1094](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1094) (CAT-097 à CAT-100), V3-031 [#1095](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1095) (CAT-101 à CAT-104), V3-032 [#1097](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1097) (CAT-105 à CAT-108) | Maintenir permissions minimales et anonymisation; ne pas relâcher les garde-fous pour compenser une limite d’outil. |
| CAP-017 | V3-035 [#1100](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1100) (CAT-117 à CAT-120) | Garder l’observabilité facultative et sans service payant imposé; distinguer configuration et ingestion réelle. |
| CAP-018 | V3-040 [#1104](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1104) (CAT-137 à CAT-140), V3-041 [#1106](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1106) (CAT-141 à CAT-144), V3-042 [#1105](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1105) (validation finale, sans CAT) | Préserver une référence documentaire canonique; valider les exemples, versions et preuves de release. |
| CAP-019 | V3-015 [#1078](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1078) (CAT-037 à CAT-040), V3-034 [#1096](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1096) (CAT-113 à CAT-116), V3-035 [#1100](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1100) (CAT-117 à CAT-120) | Garder les mesures vérifiables et réduire les répétitions; ne pas fabriquer de compteurs ou de coûts indisponibles. |

## Décisions de migration

Aucune capacité n’est encore marquée « transférée ». Pour chaque ligne, la porte MIG-002 doit ajouter la preuve comportementale V2, les écarts et risques vérifiés, la décision (reprendre/améliorer/remplacer/déprécier), le test V3 et une comparaison avant/après. Les dix scénarios d’incident sont des plans de reproduction, pas des résultats PASS.

## Suite de l’inventaire

1. Relier chaque script et test à une ou plusieurs capacités et aux critères CAT-001 à CAT-144, puis vérifier les chemins cités.
2. Exécuter ou qualifier les scénarios reproductibles en sandbox V2 et consigner précisément ce qui reste simulé ou non prouvé.
3. Réconcilier les dix familles d’incidents avec leurs assertions et éviter de présenter les tests de contrat comme la reproduction intégrale des incidents historiques.
4. Faire une revue indépendante de couverture avant de présenter l’inventaire comme exhaustif.
