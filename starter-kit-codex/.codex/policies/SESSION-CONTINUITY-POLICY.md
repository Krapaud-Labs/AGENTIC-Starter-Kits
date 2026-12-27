# Politique de continuité de session

## Principe

## Garde native-first

Pour une carte ou un work item, créer ou reprendre le Goal natif avant la première lecture du travail actif. Tenter le Goal natif en premier lorsqu'il est disponible; si son API ou sa reprise est indisponible, enregistrer `native_goal_status=unavailable`, préserver son statut réel et utiliser le fallback local documenté pour continuer les actions autonomes.

Une demande ponctuelle et un objectif persistant ne sont pas équivalents. Pour un travail multi-étapes, le Coordinateur doit utiliser le mécanisme d'objectif persistant de l'environnement lorsqu'il est disponible, par exemple `/goal`, avec une fin mesurable, les preuves attendues, les contraintes, le budget et la condition de blocage.

Cette politique ne prétend pas transformer une conversation ordinaire en boucle autonome. Si l'environnement ne fournit pas d'objectif ou de session persistante, l'agent conserve l'état local et indique clairement que la reprise nécessite un nouveau tour utilisateur. L'indisponibilité d'un Goal natif ne rend pas le projet entier inexécutable : le Coordinateur poursuit les actions locales indépendantes avec le suivi local, sans prétendre que le Goal natif est actif.

## Contrat d'un objectif persistant

Avant activation, enregistrer dans `RUNTIME-STATE.md` :

- `goal_status: active | waiting | waiting-for-user | paused | complete | blocked | none` ;
- `goal_objective` : résultat attendu, formulé de façon vérifiable ;
- `goal_verification` : tests, fichiers, logs ou artefacts qui prouvent le résultat ;
- `goal_constraints` : limites à préserver ;
- `goal_budget` : limite de tours, temps ou tentatives ;
- `goal_blocked_condition` : décision ou accès qui justifie un arrêt ;
- `goal_session_id` si l'environnement en fournit un.

Un objectif actif n'autorise pas une clôture fondée sur une impression. La clôture exige les preuves du work item, l'état terminal local et la vérification du dernier tour. `idle` ou `turn completed` ne signifie pas que les outils ont tous réussi.

Lorsqu'une décision utilisateur est réellement indispensable, le Coordinateur utilise `waiting-for-user`. Il émet une seule question structurée avec un identifiant stable de demande et des choix numérotés, renseigne la question, les choix, la preuve et l'état de livraison (`pending_request_delivery_status`), puis interdit les actions qui dépendent de cette réponse tant qu'elle n'est pas reçue. Les tâches indépendantes restent autorisées et sont poursuivies. La question existante est réaffichée depuis le runtime uniquement si l'interface ne la présente plus; elle n'est jamais recréée sous un nouvel identifiant. Une sortie texte visible est le secours si l'interface interactive ne confirme pas sa livraison. Une relance, un refus de hook ou un silence n'est jamais une réponse ni une approbation.
Toute question ou demande adressée à l'utilisateur, quel que soit l'agent et le type de décision, doit passer par l'interface interactive native ou son secours persistant officiel. Un message libre ne constitue jamais une demande valide et ne peut pas suspendre ou clôturer un Goal.

## Reprise et limites

L'agent reprend les actions autonomes si le Goal natif est actif ou si un mode local de secours est enregistré et que l'utilisateur n'a pas explicitement demandé une pause. Un objectif en mode Plan ne déclenche pas l'implémentation. Un état natif `blocked`, `paused` ou `budget-limited` est rapporté fidèlement; il ne prouve pas à lui seul une demande de pause de l'utilisateur et n'efface pas les tâches indépendantes. Si l'API native ne permet pas de reprendre le Goal, conserver l'identifiant et le statut natif, passer `goal_execution_mode` à `local-fallback`, enregistrer la cause et continuer les actions indépendantes avec le runtime local. Seule une pause explicitement demandée par l'utilisateur suspend l'exécution. Une CI en cours, une intégration temporairement indisponible, une commande réessayable ou une reconnexion attendue sont des états `waiting`, jamais `blocked` et jamais une pause native inférée. Le Coordinateur conserve `next_action`, enregistre un checkpoint et reprend dès que la condition est résolue.

À chaque reprise : relire `RUNTIME-STATE.md`, le work item, les preuves et le dernier résultat de tour, puis exécuter `next_action`. Si le Goal natif est `blocked`, `paused` ou indisponible et qu'aucune commande de reprise native n'existe, garder ce statut natif exact, activer explicitement le mode local de secours et exécuter les actions autonomes indépendantes. Ne jamais écrire `native_goal_status: active` sans preuve native actuelle. Ne jamais annoncer « je poursuis » sans lancer une action observable dans le même tour lorsque l'environnement le permet.

Un même blocage ne peut pas être répété plus de deux tours de Goal. Au deuxième tour, le Coordinateur doit changer d'approche et exécuter une action de déblocage concrète, par exemple installer provisoirement un outil gratuit, déléguer une analyse indépendante, utiliser une alternative locale, réduire le périmètre ou demander une décision humaine consolidée avec toutes les alternatives tentées. Il est interdit de produire un troisième tour identique ou de rendre la main avec le même `next_action` sans preuve de changement.

Après deux reprises sans changement, le hook `Stop` doit laisser la session en attente au lieu de bloquer et relancer automatiquement le même message. L'état, la preuve, la cause et l'action attendue restent enregistrés dans `RUNTIME-STATE.md`; une nouvelle reprise ne peut être déclenchée que par une réponse utilisateur, un changement externe vérifié ou une nouvelle action différente.

Un agent spécialiste ne peut pas rester actif sur le même symptôme sans sortie. Le Coordinateur borne chaque agent à deux tentatives par signature de blocage avec `scripts/guard-agent-loop.sh`. Après un échec, toute reprise utilise un contexte neuf par défaut, sans `fork_context` de l'historique saturé, un périmètre réduit et une sortie courte. Après la seconde tentative, l'agent est arrêté proprement, son rapport est récupéré, et le lot est réattribué ou traité par une alternative. Trois agents ne doivent jamais être relancés en boucle sur la même signature.

## Commandes d'environnement

Quand elles existent, utiliser les commandes natives de l'environnement : `/goal`, `/goal pause`, `/goal resume`, `/goal clear`. Ne pas inventer une commande équivalente et ne pas traiter un mode Agent ou Work locally comme une garantie de persistance.

### Garde Goal natif et secours local

Pour toute demande qui implique une action, tenter le Goal natif lorsque l'environnement le fournit, puis enregistrer identifiant, statut et preuve. `start-goal.sh` ne crée pas le Goal natif. Si l'API est indisponible, ou si le Goal est bloqué/arrêté et qu'aucune commande de reprise n'est exposée, utiliser `goal_execution_mode: local-fallback`, garder le statut natif exact et poursuivre les tâches autonomes. Une pause explicitement demandée par l'utilisateur reste une vraie suspension. Une porte humaine suspend seulement les actions qui en dépendent. Les validations de runtime ne doivent pas transformer une absence d'API en incohérence ni falsifier un statut natif.

## Activation automatique depuis Trello

Lorsqu’une demande contient « enchaîner les cartes », « poursuivre les cartes », « traiter la suite » ou une formulation équivalente, le Goal porte sur toute la séquence autorisée et non sur la première carte. Le Coordinateur doit inscrire la file ordonnée des cartes, leurs dépendances et la condition finale de livraison dans `RUNTIME-STATE.md` avant la première action.

Le marquage d’un élément par une étiquette de revue ne termine jamais ce Goal de séquence. Pour le gestionnaire de suivi configuré, Review ne termine jamais un work item ou une carte : seule la Definition of Done complète autorise son passage à `Done`. Cette règle s’applique au tracker sélectionné et ne rend pas Trello obligatoire. Le Coordinateur relit la carte, exécute la revue prévue, puis démarre la prochaine carte éligible dans le même Goal. `Goal achieved`, `complete` ou une réponse finale sont interdits tant qu’une carte autonome de la file reste ouverte ou qu’une décision humaine explicitement requise n’est pas le seul prochain événement.

Lorsqu'une demande explicite porte sur la finalisation d'une carte Trello, le Coordinateur doit créer un objectif persistant dès le début, quel que soit le nombre de cases ouvertes, y compris une seule case. L'objectif doit reprendre le titre de la carte, inclure toutes les cases ouvertes, la Definition of Done, les preuves attendues, les contraintes de branche/PR et la condition de blocage. Une carte à une seule case n'active pas la parallélisation, mais elle active bien le Goal.

Si la checklist contient au moins deux tâches ouvertes indépendantes, ou plusieurs lots clairement parallélisables, le Goal doit aussi inclure avant sa première action un plan de délégation accélérée : agents à créer ou activer, rôle de chacun, partition exacte des tâches, fichiers autorisés, preuves attendues, dépendances et agent intégrateur. Le Coordinateur lance les agents parallèles dans le même cycle d'autorisation lorsque les partitions sont sûres, puis conserve une seule branche et une seule PR finale pour la carte. Il ne crée pas d'agent supplémentaire si les tâches partagent un fichier, un contrat, une migration ou une dépendance séquentielle.

Cette vérification est une porte obligatoire de création du Goal. Avant toute commande, délégation ou premier check, le Coordinateur crée ou active réellement les agents requis, inscrit leurs identifiants et affectations vérifiées dans `RUNTIME-STATE.md`, puis seulement démarre le Goal. `pending-assessment` est interdit pour une délégation annoncée. Il compte les checks ouverts et les lots indépendants, compare leurs fichiers et contrats, puis crée ou active immédiatement les agents nécessaires lorsque le parallélisme est sûr. Si le parallélisme n'est pas sûr, il inscrit explicitement `séquentiel justifié`, avec la cause vérifiée.

Tout Goal qui implique une modification, un audit, un test, une livraison ou une action externe doit contenir cette décision de délégation avant de démarrer, même sans carte Trello. La valeur `none` est interdite pour un travail ; seul `séquentiel justifié` ou un registre d’agents réellement créés et affectés permet de poursuivre.

À la création du Goal et à chaque relecture du Goal, le Coordinateur réévalue la checklist restante et le registre des agents. Pour chaque check autonome non attribué, il attribue immédiatement le check à un agent disponible ; si aucun agent compétent n'est disponible et que le check est parallélisable, il crée ou active l'agent requis avant de poursuivre. Il ne laisse pas un agent disponible inactif lorsqu'un check compatible est ouvert. Toute attribution est enregistrée avec le check, le périmètre, la preuve attendue et l'heure de début.

## Pool d'agents et limite de threads

Le Goal maintient un registre vivant des agents `required`, `active`, `available`, `completed` et `closed`, avec identifiant réel, rôle, lot, état et preuve. Un agent `completed` reste réutilisable jusqu'à la fin du Goal et de la carte ; sa fermeture est interdite tant qu'un lot compatible, une relecture ou une reprise peut encore lui être attribué. Avant de créer un nouvel agent, le Coordinateur réutilise d'abord un agent disponible ou réactive un agent terminé. Si la limite de threads est atteinte, il ne prétend jamais avoir créé un agent : il partitionne les lots en séquentiel, consigne la limite et reprend dès qu'un thread se libère. Toute carte comportant plusieurs lots indépendants exige un nombre d'agents égal au nombre de lots exécutés en parallèle, avec une preuve de création ou de réactivation pour chacun.

La présence historique d'un agent ne vaut jamais activation pour le Goal courant. À chaque création ou reprise de Goal, le Coordinateur recalcule les rôles requis, réactive ou crée chaque spécialiste, vérifie son identifiant et son état `active` dans le registre courant, lui affecte un lot et exige un rapport daté pour cette passe. Tant que ces preuves ne sont pas présentes, le coordinateur ne lance aucune validation spécialisée et ne peut pas déclarer l'audit ou la carte terminés.

`start-goal.sh` doit recevoir `GOAL_REQUIRED_ROLES` et refuser tout démarrage si un rôle requis n'a pas un identifiant réel dans `GOAL_AGENTS_CREATED`. La valeur `séquentiel justifié` n'est admise qu'avec `GOAL_SPECIALIST_AVAILABILITY=none` et `GOAL_SEQUENTIAL_REASON` non vide. Le Coordinateur ne peut donc plus choisir silencieusement de travailler seul lorsqu'un spécialiste est disponible.

Le Coordinateur renseigne `goal_status: active`, `goal_objective`, `goal_verification`, `goal_constraints`, `goal_budget`, `goal_blocked_condition` et `goal_session_id` dans `RUNTIME-STATE.md`, puis active `/goal` ou l'API native lorsqu'elle est disponible. Toute demande ciblant une carte à reprendre ou à livrer active automatiquement le Goal, y compris une carte à une seule case ou une reprise ponctuelle. Une simple demande d'information sans travail sur une carte reste hors de ce mécanisme.

## Source de référence

## Matrice obligatoire de déclenchement

Le Coordinateur crée ou reprend un Goal avant toute action observable dès qu'une demande implique une exécution, une correction ou une livraison. Le déclenchement est obligatoire pour les formulations directes ou équivalentes suivantes : reprendre ou continuer une carte, traiter un check ou une anomalie, corriger un échec CI ou de test, effectuer un audit, appliquer une amélioration, mettre à jour la documentation, synchroniser ou publier une branche, préparer ou mettre à jour une Pull Request, installer ou configurer un outil pour valider, ou exécuter une demande aléatoire qui modifie le dépôt.

La clôture de l'onboarding ne clôture que l'onboarding. Toute demande ultérieure d'audit du code, de correction, de lint, de test, d'installation d'outil, de déploiement ou de livraison déclenche un nouveau Goal, un nouveau work item et une nouvelle branche ou reprise explicitement reliée à la demande. Le Coordinateur ne réutilise pas silencieusement le Goal d'onboarding et ne considère pas les preuves historiques comme des preuves actuelles sans revalidation.

Le nombre de cases, le nombre de fichiers, le nombre de tours prévus, le caractère ponctuel de la demande et l'absence de carte Trello visible ne désactivent jamais ce déclenchement. Dans ce dernier cas, le Coordinateur crée d'abord le work item local et la carte requise selon les règles Trello, puis rattache le Goal à cet identifiant. Une simple question d'information sans exécution, modification, diagnostic actif ou engagement de livraison ne déclenche pas de Goal.

Avant la première commande, lecture de log, délégation, modification, commentaire externe ou test, le Coordinateur doit renseigner `goal_status: active`, `goal_objective`, `goal_verification`, `goal_constraints`, `goal_blocked_condition` et `goal_session_id`, puis vérifier que le Goal natif est bien actif ou consigner la preuve de son indisponibilité. L'absence de cette preuve interdit de démarrer le travail et interdit toute conclusion de tour.

Le comportement attendu est aligné sur la documentation officielle OpenAI sur les Goals et les sessions. Les URLs et la date de consultation doivent être conservées dans le work item ou l'ADR lorsque cette politique influence une décision.

## Runtime distribué

Si une session distante ou l'Agents API est utilisée, renseigner aussi les identifiants d'événements, d'éléments persistés, de tour, de trace et d'artefact dans `RUNTIME-STATE.md`. Après une coupure, récupérer la session et les éléments sauvegardés avant de reprendre. Ne jamais renvoyer une requête dont le `pending_request_id` ou le `pending_turn_id` est encore actif.

Traiter `required_action_type` avant toute reprise. Les valeurs attendues sont `none`, `function_call` ou `environment_connection`, avec un `required_action_status` résolu avant `complete`. Les événements webhook doivent être vérifiés cryptographiquement et dédupliqués par `webhook_event_id`.

Une clôture exige `budget_status` non épuisé, `environment_shutdown_status` sûr ou non requis, et un manifeste d'artefacts associant chaque livrable à son tour et à son empreinte. Les secrets, clés d'environnement, signatures webhook et données sensibles ne doivent jamais apparaître dans les logs, preuves, commits ou prompts.

### Annulation explicite

Une demande explicite d’abandon clôt le Goal local avec goal_status=cancelled et execution_status=cancelled. Elle ne devient jamais une livraison réussie et ne demande ni CI ni PR. Le runtime conserve le motif et indique séparément si l’annulation du Goal natif a réellement été faite, n’est pas prise en charge ou n’a pas été tentée. Une nouvelle demande ne réactive pas l’ancien Goal. Les anciens work items et leurs preuves restent conservés.
