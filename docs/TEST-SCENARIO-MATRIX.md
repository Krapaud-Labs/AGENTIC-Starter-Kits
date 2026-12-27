# Matrice des scénarios de validation

Cette matrice décrit les comportements attendus des kits Codex et Claude. Elle sépare les contrats vérifiables en CI, les essais dans un projet temporaire et les intégrations réelles. Elle ne prétend pas qu'un scénario a été exécuté : le rapport de CI et les artefacts associés en donnent la preuve.

## Régressions de reprise et de clôture 2.1.23

| Scénario | Résultat attendu | Niveau | Test |
|---|---|---|---|
| Goal annulé par demande explicite | État terminal `cancelled`, séparé de la livraison, sans réactivation au démarrage | Sandbox Codex/Claude | `tests/test-cancelled-goal-terminal.sh` |
| Work item terminé avec obligation `pending` | Le garde refuse la clôture et garde visible la porte ouverte | Sandbox Codex/Claude | `tests/test-obligation-current-work-item.sh`, `scripts/test-executable-gates.sh` |
| Plusieurs work items actifs avec pointeur valide | Seul l'item désigné par `current_work_item_id` est validé | Sandbox Codex/Claude | `tests/test-obligation-current-work-item.sh` |
| Worktree différent du dépôt source du kit | Les scripts résolvent le projet où Git exécute le contrôle | Sandbox Git | `tests/test-worktree-root-routing.sh` |
| Verrou runtime existant ou diagnostic de garde | Le hook Stop préserve le verrou et transmet la cause précise | Sandbox Codex/Claude | `tests/test-stop-preserves-runtime-lock.sh` |
| Runtime historique à clés répétées | Le garde lit l'état canonique final sans traiter l'historique comme l'état courant | Sandbox Codex/Claude | `tests/test-runtime-legacy-read.sh` |
| Initialisation répétée ou reprise locale | L'état est normalisé sans écraser les données du projet ni démarrer deux reprises concurrentes | Sandbox Codex/Claude | `tests/test-initialization-recovery-scenarios.sh`, `tests/test-runtime-auto-repair.sh` |
| Kit déclaré à jour mais snapshot partagé incohérent | La synchronisation ne retourne pas succès sans version physique, cible de lien et dossier de release vérifiés | Sandbox Codex/Claude | `tests/test-sync-installed-snapshot.sh`, `tests/test-sync-shared-release-path.sh` |
| Archive lue après une vérification distante | `VERSION` et `KIT.toml` embarqués correspondent à la version distante avant toute écriture | Sandbox Codex/Claude | `tests/test-sync-archive-version-match.sh` |
| Mise à jour shared depuis une version plus ancienne | Le dossier versionné est réel, l’ancien chemin reste compatible, un chemin relatif est résolu et le runtime local reste intact | Sandbox Codex/Claude | `tests/test-sync-shared-release-path.sh` |
| Script de synchronisation invoqué par lien projet | La racine calculée est celle du kit shared réel, pas le dossier de configuration consommateur | Sandbox Codex/Claude | `tests/test-sync-installed-snapshot.sh`, `tests/test-sync-shared-release-path.sh` |
| Clôture avec CI non rattachée au commit livré | La finalisation refuse un SHA absent ou différent et exige une preuve CI explicite | Sandbox Codex/Claude | `tests/test-terminal-runtime-canonicalization.sh` |

## Comment lire la matrice

- **CI** : vérification automatisée sans service externe.
- **Sandbox** : exécution dans un projet temporaire isolé, sans données réelles.
- **Conditionnel** : essai réel uniquement si le projet active ce fournisseur ou si le changement touche cette intégration.
- Un scénario externe non exécuté est `not-executed`, jamais `passed`. Il ne bloque une livraison que si l'intégration est activée, modifiée ou nécessaire à la Definition of Done.

## Installation et initialisation

| Scénario | Résultat attendu | Niveau | Preuve |
|---|---|---|---|
| Nouveau projet, installation Codex `shared` | Un registre commun, des liens valides, un manifeste cohérent et un contexte local initialisé | Sandbox | Sortie de l'installateur, diagnostic et inspection des liens |
| Nouveau projet, installation Claude `shared` | Même contrat d'installation et de diagnostic que Codex | Sandbox | Sortie de l'installateur, diagnostic et inspection des liens |
| Installation répétée du même projet | Opération idempotente, aucune perte de contexte | Sandbox | Comparaison avant/après des fichiers locaux |
| Projet existant avec changements locaux | Les changements et documents existants sont préservés | Sandbox | Diff avant/après et inventaire des fichiers |
| Cahier accepté déjà présent | Le cahier est réutilisé sans réinitialiser le projet | Sandbox | Statut, provenance et empreinte du document |
| Cahier absent ou incomplet | L'agent demande ou reconstitue selon la demande explicite, sans implémenter prématurément | CI + Sandbox | État runtime et réponse attendue |
| Git ignore et fichiers locaux | États internes non publiés; seuls les fichiers de projet prévus sont suivis | Sandbox | `git status`, `git check-ignore` et liste des fichiers suivis |

## Mise à jour et reprise

| Scénario | Résultat attendu | Niveau | Preuve |
|---|---|---|---|
| Kit déjà à jour | Pas de copie inutile; version et empreintes cohérentes | CI + Sandbox | Résultat du synchroniseur |
| Nouvelle version disponible | Sauvegarde sûre, mise à jour atomique et reprise du contexte local | Sandbox | Versions avant/après et diff du kit |
| Réseau indisponible ou délai dépassé | Fallback local borné, diagnostic causal, aucun verrou permanent | CI + Sandbox | Code de sortie, journal et état du verrou |
| Deux conversations démarrent ensemble | Sessions séparées; synchronisation protégée contre les collisions | Sandbox | Identifiants de session et résultat des verrous |
| Runtime absent, incomplet ou contenant des clés dupliquées | Bootstrap/réconciliation récupérable sans boucle auto-bloquante ni perte du Goal; une annulation explicite n'est jamais réactivée | CI + Sandbox | État normalisé et `tests/test-cancelled-goal-terminal.sh` |
| Garde de réponse sur un runtime historique à clés répétées | Lecture de la dernière valeur sans SIGPIPE; état terminal validé ou refus explicite avec diagnostic utile | CI + Sandbox | Tests Codex/Claude avec doublons et valeurs anciennes |
| Réponse interactive reçue | Réponse conservée jusqu'à résolution; les messages intermédiaires ne l'effacent pas | CI + Sandbox | Identifiant de demande et état après reprise |

## Routage, Goals et agents

| Scénario | Résultat attendu | Niveau | Preuve |
|---|---|---|---|
| Demande exigeant plusieurs étapes | Goal initialisé avant les actions et prochaine action observable | CI + Sandbox | État natif disponible et runtime local |
| Carte avec un ou plusieurs critères | Goal associé avant le premier critère; suivi selon le tracker choisi | CI + Sandbox | État du Goal et élément de suivi |
| Tâches spécialisées indépendantes | Agents spécialisés effectivement créés, avec identifiants, périmètres distincts et rapports | Sandbox | Événements de création et rapports validés |
| Plusieurs agents susceptibles d'aider | Délégation parallèle seulement si les écritures sont isolées; intégrateur unique pour Git | CI + Sandbox | Affectations, chemins et vérification de non-chevauchement |
| Refonte multi-écrans | Un plan synthétique, implémentation du lot complet avec responsive, puis une passe Playwright consolidée sans validation par page | CI + Sandbox | Nombre de passes, routes et viewports dans le rapport |
| Correction CSS localisée | Contrôles ciblés seulement; aucun rebuild Docker ni audit responsive complet sans nécessité démontrée | CI + Sandbox | Commandes lancées, SHA et delta vérifié |
| Correction après passe finale | Une correction groupée, puis revalidation uniquement des routes, états et viewports affectés | CI + Sandbox | Diff avant/après et preuve de delta |
| Agent hors de son rôle | Le contrat bloque la substitution de rôle et demande une restitution au spécialiste approprié | CI + Sandbox | Rapport de violation et état de tâche |
| Agent termine sans chemin de rapport dans l'événement | Le rapport est retrouvé par identifiant ou chemin assigné, validé, puis associé à l'agent | CI + Sandbox | Résultat du validateur de rapport |
| Agent ou outil indisponible | Diagnostic multi-voies, réparation ou alternative, puis poursuite des tâches indépendantes | CI + Sandbox | Journal des tentatives et action suivante |

## Travail et suivi de projet

| Scénario | Résultat attendu | Niveau | Preuve |
|---|---|---|---|
| Suivi local choisi | Work items ordonnés et conservés dans le projet sans service distant | Sandbox | Fichiers et dépendances |
| GitHub Projects choisi | Issues, colonnes, priorités et étiquettes conformes à la convention commune | Conditionnel | Relecture API du Project ou du navigateur autorisé |
| Trello choisi | Listes, cartes, étiquettes nommées, descriptions et checklists relues après écriture | Conditionnel | Relecture via connecteur; navigateur seulement en complément |
| Création d'un item demandée | Création sans confirmation redondante, contenu détaillé et classification justifiée | CI + Conditionnel | Item distant ou local relu |
| Ordre et dépendances | L'agent commence le premier item prêt et ne saute pas une dépendance | CI + Sandbox | Séquence, statuts et dépendances observés |
| Périmètre du cahier | Aucun critère ou item n'est ajouté pour une fonction non prévue | CI + Sandbox | Comparaison au périmètre et aux décisions |
| Passage à terminé | Tous les critères, preuves, docs requises et livraison sont vérifiés | CI + Conditionnel | Checklist relue et état final |
| Manifeste GitHub Projects ou Trello | Refus avant écriture si colonnes, ordre, labels, descriptions, priorités ou checklist sont incomplets | CI | tests de `test_github_project_workflow.py` |
| Relecture distante après écriture | Refus si le contenu est tronqué, si l'étiquette n'est pas attachée ou si la lecture précède la dernière écriture | CI | scénarios de relevé distant dans `test_github_project_workflow.py` |
| Issue GitHub planifiée | Refus si elle reste en brouillon ou n'est pas liée au Project | CI | scénario Issue brouillon ou non reliée |
| Clôture de carte | Refus de `Done` si une case reste ouverte, si la livraison n'est pas prouvée ou si la preuve de clôture manque | CI | scénarios de clôture du validateur

## Hooks, qualité et livraison

| Scénario | Résultat attendu | Niveau | Preuve |
|---|---|---|---|
| Première installation avec hooks déjà approuvés | La preuve est vérifiée et l'agent continue sans demander une approbation déjà acquise | Sandbox | État natif observable et résultat du démarrage |
| Hooks nouveaux ou modifiés | Demande de revue native claire avant les actions concernées | Conditionnel | Écran ou événement d'approbation |
| Outil d'écriture avant bootstrap | Refus ciblé; commandes de réparation nécessaires restent autorisées | CI + Sandbox | Codes de sortie et transitions |
| Garde de réponse en état non terminal | La réponse prématurée est refusée et la prochaine action est conservée | CI + Sandbox | Résultat du garde et runtime |
| Erreur de lint dans un fichier ouvert | Vérification du lint concerné et correction avant de poursuivre le changement | CI + Sandbox | Rapport du linter |
| Branche de travail | Aucun push direct vers la branche protégée et aucune PR avant la fin de la carte | CI + Sandbox | Historique Git et règles de cadence |
| PR vers la branche d'intégration | Une PR unique après la Definition of Done; la CI complète doit être terminée et verte avant fusion | Conditionnel | PR, checks terminaux et SHA intégré |
| Promotion vers `main` | Seulement après demande humaine explicite et CI verte complète | Conditionnel | Autorisation, PR, checks et SHA distant |
| Nettoyage après fusion | Branche supprimée localement et à distance après vérification de la fusion | Sandbox + Conditionnel | Références locales/distantes absentes |

## Intégrations optionnelles

| Intégration | Essai requis lorsque | Résultat attendu |
|---|---|---|
| GitHub | Le suivi GitHub est choisi ou la livraison en dépend | Accès, lecture et écritures autorisées vérifiés; aucun résultat inventé |
| GitHub Actions | Un workflow est créé ou modifié | Le coût et la visibilité respectent la politique; tous les checks requis sont observés |
| Langfuse | Langfuse est activé ou sa configuration change | Une trace non sensible est reçue; l'absence de clés ou d'instance reste explicitement non activée |
| Trello | Trello est choisi ou une carte est modifiée | Écriture puis relecture complète; connecteur prioritaire et navigateur en complément |
| Navigateur | Le projet ou la preuve exige une interaction web | Réutilisation de la session autorisée, tâches bornées et fermeture propre après l'usage |
| Navigateur | outil de contrôle absent du catalogue | Le binaire installé ne prouve pas le contrôle. Le kit inspecte les capacités et choisit une voie adaptée, vérifiée en CI et en sandbox. |
| Navigateur | onglet utilisateur périmé | Le Coordinateur relit l'inventaire, rattache l'onglet existant par l'API disponible et tente un contrôle en lecture seule. |
| Navigateur | Playwright local ne prouve pas le contrôle de Chrome utilisateur | Les captures locales prouvent uniquement le rendu. La session personnelle reste non vérifiée. |
| Navigateur | deux échecs identiques | Le kit arrête la répétition, isole l'action dépendante et poursuit les autres travaux. |

Les connecteurs externes ne doivent jamais écrire dans des comptes de production pour une simple simulation. Utiliser des adaptateurs simulés pour les tests automatisés et réserver les vérifications réelles aux intégrations explicitement actives.

## Règle de validation

Une livraison ne passe que lorsque tous les contrôles requis par le changement et le projet sont terminés et verts. Les scénarios conditionnels non applicables sont marqués avec une justification; ils ne sont ni présentés comme exécutés ni traités comme des échecs. Un contrôle requis qui est en attente, bloqué ou en échec interdit la fusion. Une revue complète de conception, de responsive ou de performance reste réservée à une carte dédiée ou à une demande explicite, conformément à la politique d'efficacité d'exécution.
