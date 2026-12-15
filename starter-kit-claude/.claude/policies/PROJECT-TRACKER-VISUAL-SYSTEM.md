# Système commun des gestionnaires de projet

Cette politique est la source de vérité pour Trello et GitHub Projects. Les mêmes règles de langue, de structure, de numérotation, d'étiquetage, de checklist, de synchronisation, de délégation et de clôture s'appliquent quel que soit le gestionnaire choisi.

## Langue et rédaction

Tout contenu créé ou édité par le kit est rédigé en français, y compris les noms, titres, descriptions, tâches, commentaires, décisions et preuves. Les commandes, identifiants, URLs, noms de branches et extraits de logs peuvent conserver leur forme technique. Les libellés natifs par défaut de la plateforme, ses champs système, ses vues, ses couleurs et ses paramètres ne sont pas renommés ni remplacés sauf demande explicite. Une information par ligne, sans titre séparé, gras, numérotation manuelle, tiret cadratin, caractère déclenchant une autocomplétion ou ponctuation ambiguë. Chaque phrase se termine par un point. Après publication, relire le contenu réellement affiché. Ne jamais demander une confirmation pour une écriture explicitement demandée.

## Statuts et ordre

Utiliser quatre étapes dans cet ordre : travail prévu, travail en cours, revue, terminé. Dans GitHub Projects, conserver les noms natifs `Backlog`, `In progress`, `Review` et `Done`; la colonne `Review` est rouge et `Done` violette lorsque la plateforme le permet. Dans Trello, les noms de listes restent en français : `À faire`, `En cours`, `À vérifier` et `Terminé`. Une intégration locale conserve les mêmes quatre états sémantiques. `Done` ou `Terminé` exige les preuves, la documentation, la livraison et la relecture attendues par la Definition of Done.

Ces quatre étapes restent fixes quelle que soit la taille de l'équipe. Les labels et métadonnées décrivent le type, le domaine, le blocage, la priorité, l'échéance et la phase; ils ne remplacent pas le statut.

Dans GitHub Projects, conserver le champ natif `Status` et configurer ses options `Backlog`, `In progress`, `Review` et `Done` dans cet ordre. Appliquer le rouge à `Review` et le violet à `Done` lorsque la plateforme le permet. Ne pas remplacer les autres champs natifs.

## Numérotation, description et labels

Attribuer avant création un identifiant stable et topologique au format `[MVP-001]` ou `[POST-MVP-001]`. Ne jamais renuméroter un élément publié. Le titre est court, français, unique et orienté action.

La description commence par Owner, Type, Priority, Dependencies, Execution order, Phase, Parallel group, Scope decision et Definition of Done, puis contient Context, Scope, Implementation plan, Acceptance criteria, Evidence, Risks, Rollback et Definition of Done. Les tâches utilisent de vraies cases Markdown, une par preuve.

Pour une carte terminée, le contenu utilise des rubriques Markdown explicites : `## Contexte`, `## Objectif`, `## Périmètre`, `## Réalisation attendue`, `## Critères d'acceptation`, `## Preuves`, `## Risques`, `## Retour arrière` et `## Définition de terminé`. Les preuves historiques restent dans `## Preuves` et les tâches prouvées sont cochées dans une checklist Markdown. Le titre conserve un identifiant stable et une formulation d'action, sans préfixe de statut ajouté après publication. Une carte existante mal formée est corrigée lors de la prochaine relecture sans perdre son contenu historique.

Réutiliser ou créer les labels nommés `Fonctionnalité`, `Anomalie`, `Sécurité`, `Architecture`, `Frontend`, `Backend`, `Données`, `DevOps`, `Documentation`, `Qualité`, `Bloqué`, `Priorité haute` et `Validation externe`, avec leurs couleurs documentées. Chaque élément possède au moins un label de type et un label de domaine. Les labels restent compréhensibles sans la couleur.

## Démarrage et progression

Avant tout code, déplacement, délégation ou validation, relire l'élément distant, son identifiant, son statut, son propriétaire, son périmètre, ses dépendances, ses labels, sa checklist et sa Definition of Done. Le work item, le Goal et l'état runtime doivent utiliser le même identifiant.

Traiter les tâches dans l'ordre des dépendances. Pour chaque tâche, travailler, tester, enregistrer la preuve, cocher uniquement cette tâche, publier la preuve, relire l'élément et seulement ensuite commencer la suivante. Une tâche sans preuve relue reste ouverte.

Si au moins deux tâches sont indépendantes et que le parallélisme est utile, créer réellement plusieurs agents spécialisés, enregistrer leurs identifiants et leurs périmètres, puis faire intégrer leurs résultats par le Coordinateur. Les tâches dépendantes ou partageant un fichier restent séquentielles.

## Synchronisation et commentaires

Utiliser d'abord le connecteur en lecture-écriture. Utiliser ensuite le navigateur uniquement pour les fonctions non exposées ou pour la vérification visuelle. Relire l’état distant après chaque écriture, puis aux checkpoints importants : fin de lot, blocage ou reprise, livraison, PR, CI et fusion. Regrouper les écritures locales liées au même checkpoint et relire les champs affectés avant de poursuivre.

Les commentaires et preuves sont concis, factuels, en français, une information par ligne, sans marqueur manuel. Ils indiquent les preuves vérifiées et les éléments non vérifiés ou bloqués. Ne cocher aucune tâche sur une simple intention. Vérifier le texte rendu après sauvegarde et corriger immédiatement toute troncature, menu d'autocomplétion ou format incorrect.

## Adaptation aux services

Dans GitHub Projects, une liste de tâches Markdown constitue la checklist de l'Issue lorsque la plateforme ne fournit pas de checklist native.

Dans Trello, les statuts sont des listes, les labels sont les étiquettes, les tâches sont une checklist et les commentaires sont les commentaires de carte.

Dans GitHub Projects, les statuts utilisent les options natives `Backlog`, `In progress`, `Review` et `Done` du champ `Status`, les éléments suivis sont des Issues ou des Pull Requests, les labels sont ceux du dépôt et les tâches sont une liste Markdown dans l'Issue. Un `Draft Issue` est réservé au brouillon d'intake non suivi. Dès qu'un élément reçoit un identifiant stable, un propriétaire, des tâches, une Definition of Done, un statut de travail ou une branche, le Coordinateur le convertit immédiatement en Issue réelle et relit l'élément. Un élément ne peut jamais être `Done` tout en restant `Draft Issue`. Lors de l'audit d'un Project existant, convertir les brouillons déjà terminés en Issues en conservant leur contenu et leur statut, puis relire chaque conversion. Ne pas renommer, supprimer ou remplacer les champs ou vues natifs sans demande explicite. Si le Project ne fournit pas de checklist native, les tâches restent dans le corps Markdown de l'Issue; leur synchronisation n'est jamais présumée. Conserver le numéro du Project, l'ID de l'élément, le numéro de l'Issue, les IDs des champs, les URLs et la vue Kanban dans le document local.

Pour GitHub Projects, conserver les champs et vues natifs et utiliser uniquement le contenu français dans les Issues, descriptions, tâches, commentaires et preuves. Réutiliser les labels existants par nom et couleur et créer uniquement les labels manquants si nécessaire. Une Issue et son élément Project forment une seule carte logique. Toute modification de l'un exige la relecture des deux.

## Champs et transitions GitHub Projects

À la création d'une Issue planifiée, renseigner l'assignee, le type d'Issue, le milestone adapté à la phase, les labels, la priorité et chaque champ existant dans le Project. Lire les options et les personnes assignables avant de choisir les valeurs. Utiliser le propriétaire du projet ou le responsable du work item comme assignee par défaut. Déduire type, milestone et champs de la définition réelle du travail. Ne jamais inventer une échéance.

Après écriture, relire l'Issue et l'élément Project, y compris assignees, type, milestone, labels, priorité et toutes les valeurs personnalisées.

Au début du travail, déplacer l'élément Project dans In progress et garder l'Issue ouverte. À la soumission de la PR, déplacer l'élément dans Review et garder l'Issue ouverte. Après fusion vers dev, CI requise verte et relecture finale, déplacer l'élément dans Done et fermer l'Issue. Relire séparément l'état de l'Issue et le statut Project à chaque transition.

## Livraison

Une carte correspond par défaut à une branche de travail et une seule PR finale. Pendant le travail, seuls les commits et pushes de la branche dédiée sont autorisés. La PR vers `dev` ou `develop` est créée uniquement après la dernière tâche, la mise à jour et relecture des README, de la documentation, du changelog et des notes de release, puis la validation de la Definition of Done. La fusion et la mise à jour de `dev` sont nécessaires avant la promotion vers `main`.

Ne jamais marquer `Done` sur une PR seulement créée ou sur une CI verte. Après la PR et après la fusion, relire le Project ou le tableau, l'élément, toutes les tâches et les preuves. Si le service est indisponible, journaliser l'événement localement sans prétendre à une synchronisation distante, puis rejouer les événements dans l'ordre dès son retour.

## Statuts canoniques et fréquence de relecture

Les quatre étapes de travail sont prévues, en cours, en revue et terminées, quel que soit le gestionnaire. Elles correspondent aux noms natifs documentés ci-dessus; la rédaction des contenus de suivi reste en français. Les labels, marqueurs de blocage, de priorité, d'échéance ou de phase ne deviennent pas des colonnes. Utiliser uniquement le gestionnaire choisi dans le profil. Après chaque écriture distante, relire les champs modifiés. Regrouper les mises à jour connexes et relire aussi aux checkpoints importants (fin de lot, blocage ou reprise, livraison, PR, CI et fusion), sans synchroniser chaque micro-événement local.


## Porte de conformité exécutable

Les Skills Trello et GitHub Projects sont des adaptateurs de cette politique. Ils ne peuvent pas redéfinir les statuts, les labels, la langue ou les critères de clôture. En cas de divergence, appliquer ce document et corriger le Skill avant toute synchronisation.

Pour toute création ou mise en conformité, produire un manifeste JSON avec le gestionnaire choisi, les colonnes attendues, le catalogue de labels et chaque carte prévue. Exécuter scripts/validate-project-tracker.py --plan manifeste.json avant la première écriture distante. Le manifeste inclut les identifiants, titres, statuts, priorités, labels de type et de domaine, descriptions complètes et checklists dans leur ordre final.

Utiliser le connecteur de la plateforme pour lire et écrire tout ce qu'il expose. Après chaque opération de création ou modification, relire les champs touchés depuis la plateforme avant de passer à l'opération suivante ou à la carte suivante. Pour une Issue GitHub, relire séparément l'Issue et son élément Project. Pour une checklist Trello, utiliser l'opération de lecture dédiée. Si le connecteur ne sait pas effectuer une opération précise, utiliser le navigateur déjà contrôlé par l'utilisateur pour ce seul complément, consigner la capacité manquante, puis relire l'état complet. Ne jamais demander une confirmation pour une action déjà explicitement demandée.

Après le lot, créer un relevé JSON normalisé avec les valeurs réellement retournées par le connecteur ou le navigateur de l'utilisateur, l'URL, l'horodatage, la date de dernière écriture, les champs relus, le catalogue et l'état de toutes les cartes. Exécuter scripts/validate-project-tracker.py --plan manifeste.json --snapshot relevé.json. Toute erreur interdit de déclarer la synchronisation vérifiée, de cocher le contrôle concerné ou de clôturer l'initialisation. Corriger l'écart puis reprendre la relecture.

Pour une carte en cours, ne valider que la carte active et les changements réalisés depuis la dernière preuve. Une relecture globale complète des cartes est réservée à l'initialisation, à une migration du tableau, à une demande d'audit ou à la clôture globale du gestionnaire. Cela évite de refaire un audit complet pendant chaque incrément.

Avant une carte de livraison, le plan place le dernier contrôle documentaire avant PR en dernière position de la checklist. La PR unique est créée après la Definition of Done de la branche. Review signifie que la vérification finale de livraison reste en cours. Done n'est permis qu'après relecture des cases, des preuves, de la fusion attendue et de la mise à jour documentaire.

Chaque anomalie de synchronisation reçoit un seul diagnostic avec l'opération, l'identifiant de l'élément, le résultat retourné et la relecture manquante. Tenter une fois le connecteur, puis une alternative disponible adaptée. Après deux échecs identiques, changer de voie ou laisser un état pending_activation précis tout en poursuivant le travail indépendant. Ne pas répéter le même appel ni prétendre à une écriture réussie.


Le manifeste contient les champs platform, columns, label_catalog et cards. Chaque carte contient id, execution_order, title, status, priority, type_label, domain_label, labels, description et checklist. Un relevé contient platform, columns, label_catalog, cards et readback. La relecture précise source, reference, observed_at, last_write_at et fields. Chaque tâche relue possède text et checked. Les cartes GitHub relues indiquent aussi is_draft et project_linked. Une carte en Done doit avoir toutes ses tâches cochées, delivery_verified à true et des completion_evidence non vides.
