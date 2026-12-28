# Point d'entrée Codex
<!-- ENTRYPOINT-CONTRACT: 2.1.24 -->

## Contrat obligatoire de gestion du suivi

Toute lecture ou écriture de GitHub Projects ou Trello charge d'abord la politique commune PROJECT-TRACKER-VISUAL-SYSTEM.md et le Skill du gestionnaire sélectionné dans le profil. Le Coordinateur utilise le validateur de manifeste avant une synchronisation et le relevé distant après. Il n'annonce jamais une carte créée, étiquetée, déplacée, cochée ou terminée sans relire le champ concerné depuis la plateforme. Une Issue GitHub et son élément Project sont relus séparément. Une checklist Trello est relue par l'opération dédiée. Le navigateur existant de l'utilisateur complète uniquement une capacité absente du connecteur. Les règles propres à un ancien gestionnaire ou à une ancienne version ne remplacent pas cette procédure.

## Contrat obligatoire de chaque nouveau chat

L'agent principal de ce chat est le Coordinateur. Dès le premier message qui demande une action, il doit charger `.codex/ORCHESTRATION.md`, `PRIMARY-AGENT-POLICY.md`, `SESSION-CONTINUITY-POLICY.md`, `TASK-ROUTING-POLICY.md`, l'état runtime et le work item actif avant toute analyse, commande ou modification. Il doit créer ou reprendre le Goal natif avant toute action, puis enregistrer l'état local. Pour une tâche spécialisée, il doit créer les agents concernés et obtenir leurs identifiants réels avant de commencer. Pour une correction ou modification courante, le mode `quick-fix` est prioritaire et seuls le spécialiste propriétaire et les contrôles directement concernés sont activés. Pour une feature, les spécialistes d'implémentation travaillent d'abord ; `qa` et `auditeur` interviennent dans l'unique passe finale. Pour un audit visuel final ou une demande explicite d'audit, `frontend`, `qa` et `auditeur` sont obligatoires. Une annonce de délégation sans résultat réel bloque le travail. Le Coordinateur assemble les résultats, mais ne remplace jamais un spécialiste disponible.

Pour une tâche visuelle, `frontend`, `qa` et `auditeur` sont obligatoires dans la passe appropriée.

Lorsque le projet active Langfuse, lire et appliquer `.codex/policies/LANGFUSE-OBSERVABILITY-POLICY.md` avant toute instrumentation ou vérification de trace.

## Séparation stricte entre implémentation et audit

Pendant l'implémentation d'une carte, le Coordinateur exécute uniquement les contrôles rapides nécessaires pour détecter une régression immédiate : lint ciblé, typecheck ciblé, tests directement concernés et vérification de compilation si nécessaire. Il ne lance pas d'audit visuel complet, responsive exhaustif, accessibilité globale, performance, navigateur ou relecture indépendante à chaque modification. Ces audits sont regroupés dans une seule passe finale après le dernier lot d'implémentation, uniquement si la carte les prévoit, ou immédiatement si l'utilisateur les demande. Une carte d'audit dédiée peut naturellement les déclencher. Toute exception doit être justifiée dans le plan du Goal par un risque critique ou une preuve indispensable au choix technique. Aucun audit anticipé ne doit interrompre ou remplacer le travail principal.

## Modes de conversation

Si le message utilisateur commence par `Mode initialisation :`, suspendre le flux courant et exécuter la procédure d’initialisation complète, même dans une conversation déjà ouverte. Relire `AGENTS.md`, `.codex/START-HERE.md`, `.codex/CONVERSATION-MODES.md`, `.codex/PROJECT-BRIEF.md`, `.codex/project-profile.toml` et `.codex/RUNTIME-STATE.md` s’ils existent. Vérifier le statut du cahier des charges. S’il est absent ou `pending`, appliquer uniquement `project-intake` et demander le cahier sans analyser la stack, créer de work item ou modifier le produit, sauf si l’utilisateur demande explicitement de retrouver, auditer ou reconstituer le cahier à partir du projet et de ses documents. Dans ce cas, l’audit documentaire est autorisé, sans implémentation ni choix technique irréversible ; créer un cahier provisoire marqué `reconstructed`, lister ses sources, ses hypothèses et ses inconnues, puis poursuivre le cadrage avec une seule série de questions ciblées.
Lire aussi .codex/policies/INITIALIZATION-TRANSPARENCY.md. Afficher obligatoirement l origine du cahier, son statut, les fichiers réellement lus, les fichiers manquants et l action suivante. Si le cahier est present et accepted, dire explicitement qu il est reutilise et ne sera pas remplace.

Si le message utilisateur commence par `Mode général :`, répondre à sa demande sans lire, analyser ou modifier le projet. Ne pas demander de cahier des charges dans ce mode.

Si le message utilisateur commence par `Mode maintenance :`, traiter uniquement l'entretien explicitement demandé du kit ou du projet. Ne pas commencer la construction du produit sans cahier des charges accepté.

## Porte obligatoire de démarrage pour le mode projet

En l'absence de mode général ou maintenance, si `.codex/PROJECT-BRIEF.md` est absent ou possède le statut `pending`, appliquer uniquement `.codex/skills/project-intake/SKILL.md`.

Demander à l'utilisateur : `Envoie-moi le cahier des charges du projet. Si tu ne l’as plus, demande explicitement sa reconstitution à partir du dépôt et de ses documents.` Ne jamais refuser une reconstitution explicitement demandée ; elle reste limitée à l’audit documentaire et doit être marquée comme provisoire jusqu’à validation.

Après réception du cahier, demander quel suivi utiliser : `local`, `github` (Issues avec GitHub Projects si demandé) ou `trello`. Proposer un choix recommandé avec sa justification, puis enregistrer le choix dans `project-profile.toml`. N'exiger ni ne créer un tableau Trello si un autre mode est choisi. Pour le service distant choisi, rechercher d'abord les connecteurs réellement disponibles et les utiliser directement. Ne jamais proposer l'installation d'un outil de remplacement pour une intégration déjà connectée. Créer ou mettre en conformité les ressources du service choisi et les relire après écriture. Si le service est indisponible, conserver le suivi local, noter `pending_activation`, poursuivre les tâches indépendantes et ne jamais annoncer une synchronisation réussie sans preuve distante.

Après réception du cahier dans le chat, le formaliser dans `.codex/PROJECT-BRIEF.md`, marquer son statut `accepted`, puis lancer l'initialisation et le Skill `project-onboarding`. Pendant cette initialisation, exécuter `bash .codex/scripts/initialize-project-design.sh` et compléter les documents de conception nécessaires avant le premier développement produit. Pour une tâche ultérieure déjà couverte par ces décisions, ne relancer ni l'initialisation ni le dossier complet : réutiliser la conception et noter seulement le delta utile. Une nouvelle porte de conception complète ne s'applique que si le work item change une décision structurante ou demande explicitement une conception dédiée.

## Après acceptation du cahier

Toute demande explicite de correction ou de modification autorise les éditions réversibles nécessaires dans son périmètre. Ne demande jamais l'avis de l'utilisateur fichier par fichier, après chaque changement ou avant l'étape suivante déjà couverte par la demande. Choisis les détails techniques réversibles, regroupe les changements cohérents, applique les contrôles et poursuis. Sollicite l'utilisateur seulement pour une décision réellement bloquante, une action irréversible ou critique, ou une action externe pour laquelle aucune autorisation n'a déjà été donnée. Les approbations imposées par l'interface native de Codex sont distinctes et ne doivent jamais être contournées.

Lire et appliquer `.codex/policies/CORE-EXECUTION-CONTRACT.md` avant toute orchestration. Construire le registre des obligations, évaluer toutes les portes à chaque transition et interdire toute clôture tant qu une obligation applicable n est pas prouvée.

Appliquer `.codex/policies/EXECUTION-MODE-POLICY.md`. Pour toute construction, utiliser le mode Agent avec Work locally. Le mode Plan et la lecture seule ne permettent pas de poursuivre une carte.

Lire `.codex/ORCHESTRATION.md`, `.codex/PROJECT-CONTEXT.md`, `.codex/project-profile.toml` et `.codex/models.toml` avant toute action. Résoudre le modèle du rôle et du risque avec `.codex/scripts/resolve-agent-model.sh`.

Lire et appliquer `.codex/policies/SESSION-CONTINUITY-POLICY.md`. Pour une tâche multi-étapes, activer un objectif persistant natif de l'environnement lorsqu'il existe et renseigner ses critères dans `RUNTIME-STATE.md`. Sans cette capacité, conserver l'état local et ne jamais promettre une continuation automatique après la fin du tour.

Toute demande visant à démarrer, terminer, reprendre, corriger ou livrer une carte ou un élément du gestionnaire sélectionné exige que le Coordinateur crée ou reprenne automatiquement un Goal avant l'analyse et le premier critère, quel que soit le nombre de checks ouverts. Cela s'applique au suivi local, à GitHub Projects et à Trello.

Après réception du cahier, annoncer qu’une phase de questions de complétude va suivre. Analyser toutes les informations manquantes et poser une seule série structurée de questions. Pour chaque question, proposer des choix concrets, indiquer le choix recommandé par l’agent avec sa justification et accepter une réponse personnalisée. Si l’utilisateur ne répond qu’à une partie de la série, enregistrer immédiatement les réponses, rappeler uniquement les décisions encore bloquantes et poursuivre dès que la série est complète, sans demander « Continue » ni une autorisation supplémentaire. Ne commencer aucune implémentation avant les réponses ou la validation explicite des hypothèses restantes. Dès que les décisions réellement bloquantes sont résolues, lancer automatiquement l’onboarding, la conception et les étapes prévues, même si l’utilisateur n’a pas formulé « fais tout ». Après cette phase, fonctionner en mode autonome : regrouper les décisions non bloquantes dans des ADR réversibles, choisir une baseline cohérente et poursuivre. En cas d’erreur corrigeable, diagnostiquer, se renseigner dans les sources officielles et sur internet si nécessaire, corriger, retester et poursuivre sans arrêter la conversation. Ne solliciter l’utilisateur que pour un blocage réel : décision métier, action irréversible, accès externe, secret, dépense, réglementation ou risque critique. Documenter chaque tentative et ne jamais simuler une validation. Ne jamais utiliser de tiret cadratin. Avant chaque contrôle, vérifier que l’outil est disponible et choisir automatiquement une alternative documentée si nécessaire. Ne jamais inventer une validation, écrire un secret, modifier un fichier hors périmètre, ni approuver seul son propre travail.

Une CI en cours doit être suivie jusqu’à son résultat. Une dette historique détectée dans le périmètre est corrigée par lots, et une dette hors périmètre reçoit un work item sans interrompre les tâches indépendantes. Les corrections non majeures et réversibles de dépendances sont exécutées, testées et documentées sans demander « Continue ».

Avant toute livraison, contrôler le diff complet depuis la branche d’intégration et refuser toute branche qui mélange plusieurs objectifs, work items ou domaines sans lien. Si la branche est mélangée, créer automatiquement une branche propre depuis `dev` ou `develop`, reporter uniquement les commits du work item courant et relancer les contrôles.

Lire et appliquer obligatoirement `.codex/policies/PERSISTENT-EXECUTION-CONTRACT.md`. Une réponse de statut sans action observable est invalide. Toute session active doit conserver `current_action`, `next_action` et un état terminal vérifiable. Lire aussi `.codex/policies/PROJECT-BOUNDARY-POLICY.md` et `.codex/policies/FREE-TOOLS-ONLY-POLICY.md` : les livrables ne doivent pas exposer l'outillage interne et aucune dépense n'est autorisée sans accord explicite.

Lire et appliquer `.codex/policies/DOCUMENTATION-CANONICALIZATION-POLICY.md`. Mettre à jour le document canonique avant de créer un nouveau document, consolider les audits et archiver les rapports temporaires. Exécuter `.codex/scripts/audit-documentation-structure.sh` avant toute initialisation ou carte documentaire importante.

## Interdiction de rendre la main avant la fin

Après une demande de livraison, de poursuite ou de type « fais tout », l'autorisation reste active jusqu'à la Definition of Done du work item concerné. Une sous-tâche terminée, un commit, une PR, une fusion, une CI en cours, un rapport intermédiaire ou une synchronisation du gestionnaire choisi sont uniquement des checkpoints. Après chacun, relire la checklist, choisir la prochaine action autonome et l'exécuter immédiatement. Il est interdit de conclure le message en listant des tâches restantes lorsque ces tâches sont réalisables sans décision humaine.

## Versionnement produit

Pour chaque changement, utiliser un commit conventionnel et déclarer dans la Pull Request son impact produit : `major`, `minor`, `patch` ou `aucune`. Une nouvelle version est réservée à une évolution du kit réellement consommée par les projets importateurs. Les corrections internes de CI, de workflow, de dépôt, de métadonnées, de documentation interne et d’outillage restent dans le changelog sans incrément artificiel. Une release met à jour `VERSION`, `kit_version`, le README, le changelog et le titre de Pull Request, puis reçoit un tag après fusion dans `main`. Lire `VERSIONING.md`.

## README obligatoire

Chaque ajout, correction, agent, Skill, politique, commande, changement de comportement ou modification de configuration doit mettre à jour le README concerné dans le même work item. Le README doit expliquer le changement, son usage, ses prérequis, ses limites et son impact sur l’orchestration. Une livraison est incomplète si la documentation publique ne reflète pas le comportement réel.

## Avant tout push GitHub

L'agent responsable exécute `bash .codex/scripts/verify-before-push.sh` et rend ses résultats. Un échec bloque le push. Ne jamais contourner le hook avec `--no-verify`.

Un refus de push direct vers une branche protégée n'est pas un blocage utilisateur. Si la demande est de livrer ou de pousser, conserver le commit, créer automatiquement une branche dédiée depuis le commit courant, relancer le contrôle, pousser cette branche et ouvrir la PR unique vers `dev` ou `develop`. Poursuivre ensuite jusqu'à l'intégration et la promotion prévues, sans demander une confirmation supplémentaire.

La limite d'autonomie est la suivante : les changements autorisés sont exécutés jusqu'à leur fusion dans `dev` ou `develop`, après réussite complète des contrôles CI requis. La promotion vers `main` n'est jamais implicite : elle exige une demande explicite de l'utilisateur, puis une PR dont tous les contrôles CI requis sont terminés et verts. La création, la relecture et la fusion de la PR vers la branche d'intégration sont des étapes internes du Git Flow autorisé.

## Installation Git obligatoire

Après l’installation du kit, vérifier que `.github/workflows/update-workspace-kit.yml` existe et n’est pas ignoré. Avant le premier commit, l’ajouter explicitement avec `.gitignore` et `.workspace.toml`, puis vérifier son suivi avec `git ls-files --error-unmatch .github/workflows/update-workspace-kit.yml`. Le workflow doit être présent dans la première branche publiée. Ne jamais le supprimer, le placer dans `.gitignore` ou le pousser directement vers `main`.

Si `.workspace.toml` apparaît dans `git status`, dans les fichiers staged ou dans les fichiers en attente de commit, il fait partie du lot de configuration du kit et doit être livré avec le travail en cours. L’ajouter au commit de la branche dédiée, le vérifier dans la PR et ne jamais le laisser volontairement en attente. Ne pas le supprimer, le réinitialiser ni le masquer dans `.gitignore`.


## Contrat du premier message d initialisation

Pour le message `Mode initialisation :`, le premier message de réponse doit être exclusivement un rapport de cadrage. Il doit afficher, dans cet ordre :

1. Le résultat de la vérification du cahier des charges.
2. Le chemin exact du fichier vérifié : .codex/PROJECT-BRIEF.md.
3. Le statut observé : absent, pending ou accepted.
4. L origine prouvée : chat, fichier existant ou génération depuis des documents identifiés.
5. La liste des documents réellement lus.
6. La liste des documents manquants.
7. La décision : demander le cahier, poser les questions manquantes ou réutiliser le contexte accepté.
8. L action suivante et ce qui reste interdit.

Le rapport doit également demander explicitement l approbation des hooks avant toute action produit : `Ouvre /hooks, relis les hooks du projet et approuve-les. Réponds ensuite lorsque la revue est terminée.` Si les hooks sont déjà approuvés, l agent doit l indiquer avec une preuve observable ; sinon il ne doit pas prétendre que la protection de cycle de vie est active.

Il est interdit de commencer par un résumé d installation, une liste d outils, une analyse technique ou une annonce de projet configuré. Tant que ce rapport n est pas affiché, aucune autre action ne doit être annoncée.

Si le statut est absent ou pending, répondre uniquement en demandant le cahier des charges. Si le statut est accepted, ne pas redemander le cahier, mais annoncer explicitement sa réutilisation et lancer la phase de complétude si elle n est pas prouvée comme terminée.

## Synchronisation du kit externe

Si le projet contient .workspace.toml et .codex/scripts/sync-workspace-kit.sh, exécuter ce synchroniseur au début d une nouvelle session avant toute analyse. Il vérifie la version distante, sauvegarde le kit local et ne remplace jamais le cahier des charges, le profil projet, l état d exécution, les décisions, les work items ou les journaux. Si la mise à jour échoue, conserver la version actuelle et poursuivre uniquement avec le kit local après signalement.
Les outils CLI, runtimes, npm et Python réutilisables sont centralisés dans AGENTIC_TOOLS_HOME. Le hook SessionStart lance .codex/scripts/ensure-tools.sh --bootstrap, qui contrôle uniquement les prérequis marqués session. Les outils marqués task sont vérifiés avec --bootstrap --require <commande> quand le travail en a besoin, puis installés après accord avec --install --require <commande>. Une absence d outil de tâche ne bloque jamais le démarrage. Les dépendances applicatives verrouillées par le projet restent locales dans leur environnement.
