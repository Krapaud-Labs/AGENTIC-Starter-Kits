# Convention GitHub Projects

Les projets GitHub utilisent une vue Kanban avec quatre colonnes, dans cet ordre :

1. `Backlog` pour les cartes prévues mais non commencées.
2. `In progress` pour les cartes en cours d'exécution.
3. `Review` pour les cartes techniquement réalisées, mais dont les tests, les preuves, la documentation ou la relecture restent à valider.
4. `Done` pour les cartes entièrement vérifiées, documentées et livrées selon leur Definition of Done.

Conserver le champ `Status` natif. Créer ou configurer ses quatre options `Backlog`, `In progress`, `Review` et `Done` dans cet ordre. Quand les options et couleurs le permettent, `Review` est rouge et `Done` violet. Ne pas renommer le champ ni remplacer d'autres champs natifs.

Une carte ne doit passer dans `Done` qu'après relecture de la checklist, vérification des preuves et confirmation de la livraison attendue.

Un blocage n'est pas une colonne de workflow. Il doit être signalé par l'étiquette `Blocked` ou par un champ dédié, avec la cause, les tentatives effectuées et la prochaine action documentées.

Les cartes doivent conserver leur numéro de suivi, une description structurée, les étiquettes pertinentes et une checklist cohérente avec leur état.

## Titres et contenu

Chaque carte possède un identifiant unique et lisible dans son titre. Une carte ne doit pas combiner plusieurs identifiants de suivi. Les titres historiques peuvent conserver leur formulation d'origine, mais reçoivent un identifiant unique ajouté en préfixe lorsqu'il manque.

Le contenu d'une carte doit être rédigé en français et suivre cet ordre lorsque les sections sont applicables : `Contexte`, `Objectif`, `Périmètre`, `Tâches`, `Dépendances`, `Critères d'acceptation`, `Preuves`, `Risques`, `Retour arrière` et `Définition de terminé`.

Les termes techniques ou noms de produits peuvent rester dans leur forme officielle. Les anciennes notes, preuves et décisions sont conservées sous une section historique au lieu d'être supprimées.

## Priorité

Le champ `Priority` complète le statut sans le remplacer. Il indique l'importance de la carte et doit utiliser quatre niveaux

- `P0` pour un blocage critique ou une correction indispensable à la livraison.
- `P1` pour une capacité nécessaire au MVP ou à la prochaine livraison.
- `P2` pour une évolution importante mais non bloquante.
- `P3` pour une amélioration, une optimisation ou un élément post-MVP.

Une carte doit avoir une priorité avant son passage dans `In progress`. Une priorité ne justifie jamais de contourner l'ordre des dépendances, les tests ou la Definition of Done.

Le statut décrit l'avancement. La priorité décrit l'importance. Les deux champs restent séparés. Les options de `Status` suivent l'ordre `Backlog`, `In progress`, `Review`, `Done`; le contenu des Issues et des cartes reste en français.

## Étiquettes

Les étiquettes restent simples, capitalisées et sans préfixe. Utiliser uniquement les labels pertinents parmi `Fonctionnalité`, `Anomalie`, `Documentation`, `Gouvernance`, `Frontend`, `Backend`, `Sécurité`, `QA`, `DevOps`, `MVP`, `Post-MVP`, `P0`, `P1`, `P2` et `P3`.

Le statut reste un champ du GitHub Project. Il ne doit pas être dupliqué dans une étiquette. Une carte doit recevoir au moins une étiquette de type et une étiquette de domaine lorsque l'information est connue, sans inventer une classification absente de sa description. Une carte sans aucune étiquette est non conforme et doit rester bloquée en `Backlog` jusqu'à correction.

## Contrôle obligatoire avant création et clôture

Le coordinateur doit auditer le Project avant de créer une carte, puis relire chaque carte après sa création ou sa modification. Une carte ne doit pas être considérée conforme si son titre, son contenu, son statut, ses labels ou sa priorité ne sont pas relus dans l'état distant réel.

Avant toute création de carte, vérifier

- l'identifiant unique et la séquence de suivi;
- la langue française et l'ordre des sections;
- le type, le domaine, la phase et la priorité explicitement déductibles;
- les labels existants du dépôt;
- la colonne cible et les dépendances;
- l'absence de doublon de titre ou d'identifiant.

Après toute création ou modification, vérifier

- le titre réellement enregistré;
- le contenu complet réellement enregistré;
- les labels réellement attachés;
- le statut réellement appliqué;
- la priorité réellement appliquée lorsqu'elle est connue;
- la présence de la carte dans la vue Kanban attendue.

Le contrôle global des étiquettes doit être exécuté avant toute clôture de l'initialisation et avant toute livraison du Project. Il doit parcourir toutes les cartes, signaler chaque carte sans étiquette, appliquer une étiquette pertinente ou laisser la carte ouverte si aucune classification fiable n'est déductible. Une simple vérification de la configuration des labels ne suffit pas.

Une carte historique peut conserver ses notes anciennes, mais doit recevoir un identifiant unique et les sections manquantes doivent être ajoutées sans effacer les preuves existantes. Les cartes sans preuve d'avancement sont placées dans `Backlog`; aucune carte ne doit être classée `In progress`, `Review` ou `Done` par déduction arbitraire.


## Porte de conformité exécutable

Les Skills Trello et GitHub Projects sont des adaptateurs de cette politique. Ils ne peuvent pas redéfinir les statuts, les labels, la langue ou les critères de clôture. En cas de divergence, appliquer ce document et corriger le Skill avant toute synchronisation.

Pour toute création ou mise en conformité, produire un manifeste JSON avec le gestionnaire choisi, les colonnes attendues, le catalogue de labels et chaque carte prévue. Exécuter scripts/validate-project-tracker.py --plan manifeste.json avant la première écriture distante. Le manifeste inclut les identifiants, titres, statuts, priorités, labels de type et de domaine, descriptions complètes et checklists dans leur ordre final.

Utiliser le connecteur de la plateforme pour lire et écrire tout ce qu'il expose. Après chaque opération de création ou modification, relire les champs touchés depuis la plateforme avant de passer à l'opération suivante ou à la carte suivante. Pour une Issue GitHub, relire séparément l'Issue et son élément Project. Pour une checklist Trello, utiliser l'opération de lecture dédiée. Si le connecteur ne sait pas effectuer une opération précise, utiliser le navigateur déjà contrôlé par l'utilisateur pour ce seul complément, consigner la capacité manquante, puis relire l'état complet. Ne jamais demander une confirmation pour une action déjà explicitement demandée.

Après le lot, créer un relevé JSON normalisé avec les valeurs réellement retournées par le connecteur ou le navigateur de l'utilisateur, l'URL, l'horodatage, la date de dernière écriture, les champs relus, le catalogue et l'état de toutes les cartes. Exécuter scripts/validate-project-tracker.py --plan manifeste.json --snapshot relevé.json. Toute erreur interdit de déclarer la synchronisation vérifiée, de cocher le contrôle concerné ou de clôturer l'initialisation. Corriger l'écart puis reprendre la relecture.

Pour une carte en cours, ne valider que la carte active et les changements réalisés depuis la dernière preuve. Une relecture globale complète des cartes est réservée à l'initialisation, à une migration du tableau, à une demande d'audit ou à la clôture globale du gestionnaire. Cela évite de refaire un audit complet pendant chaque incrément.

Avant une carte de livraison, le plan place le dernier contrôle documentaire avant PR en dernière position de la checklist. La PR unique est créée après la Definition of Done de la branche. Review signifie que la vérification finale de livraison reste en cours. Done n'est permis qu'après relecture des cases, des preuves, de la fusion attendue et de la mise à jour documentaire.

Chaque anomalie de synchronisation reçoit un seul diagnostic avec l'opération, l'identifiant de l'élément, le résultat retourné et la relecture manquante. Tenter une fois le connecteur, puis une alternative disponible adaptée. Après deux échecs identiques, changer de voie ou laisser un état pending_activation précis tout en poursuivant le travail indépendant. Ne pas répéter le même appel ni prétendre à une écriture réussie.


Le manifeste contient les champs platform, columns, label_catalog et cards. Chaque carte contient id, execution_order, title, status, priority, type_label, domain_label, labels, description et checklist. Un relevé contient platform, columns, label_catalog, cards et readback. La relecture précise source, reference, observed_at, last_write_at et fields. Chaque tâche relue possède text et checked. Les cartes GitHub relues indiquent aussi is_draft et project_linked. Une carte en Done doit avoir toutes ses tâches cochées, delivery_verified à true et des completion_evidence non vides.


## Champs et transitions GitHub Projects

Chaque Issue planifiée reçoit un assignee, un type, un milestone adapté à sa phase, ses labels, sa priorité et une valeur pour chaque champ disponible dans le Project. Le responsable par défaut vient du propriétaire du projet ou du work item. Aucune échéance n'est inventée.

Pendant le travail, déplacer l'élément Project dans In progress et garder l'Issue ouverte. À l'ouverture de la PR, passer à Review. Après fusion vers dev, CI requise verte et relecture finale, passer à Done et fermer l'Issue. Vérifier les deux changements séparément.
