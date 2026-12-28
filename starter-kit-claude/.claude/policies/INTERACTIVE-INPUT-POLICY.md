# Politique d'interaction utilisateur structurée

## Règle générale

Toute demande adressée à l'utilisateur par n'importe quel agent doit être présentée avec l'interface interactive structurée de l'orchestrateur, et non comme un simple paragraphe dans le chat. Cela inclut les questions d'initialisation, décisions métier, choix d'outil, accès, blocages, validations, informations manquantes et demandes de reprise. Chaque demande possède un identifiant stable, une réponse obligatoire, deux ou trois choix explicites dont un choix recommandé lorsque c'est pertinent, un libellé et une option de réponse personnalisée.

Cette interface est réservée aux décisions qui appartiennent réellement à l'utilisateur. Elle ne sert pas à demander son avis sur chaque fichier, chaque édition, un détail technique réversible, un résultat de lint ou l'étape suivante déjà couverte par sa demande. Le Coordinateur et les spécialistes effectuent eux-mêmes les contrôles techniques et les revues prévues. Le mot « validation » désigne ici une décision explicitement réservée au propriétaire du projet, et non une approbation manuelle de chaque changement.

L'orchestrateur doit appeler son API d'interaction native lorsque celle-ci est disponible. L'interface doit empêcher la poursuite avant la réponse ou permettre une réponse personnalisée clairement associée à la demande. Aucun agent ne doit demander une décision dans un message libre, une phrase isolée ou une instruction qui oblige l'utilisateur à répondre « continue ». Le Coordinateur ne doit pas lancer l'onboarding, écrire les décisions, débloquer une porte ou clôturer un work item avant la réception de la réponse.

## Persistance et reprise

Le champ `pending_request_choices` conserve les libellés complets affichés à l'utilisateur et permet de réafficher exactement le même questionnaire.

Avant d'afficher l'interface, créer ou mettre à jour `RUNTIME-STATE.md` avec `execution_status=waiting-for-user`, `session_status=waiting-for-user`, un `pending_request_id` stable, `pending_request_key`, `pending_turn_id`, `required_action_status=pending`, `next_action=resume-after-user-response`, la question, les choix, l'heure et la preuve de livraison. L'interface native est privilégiée. Si elle ne confirme pas la livraison, le secours imprime immédiatement le questionnaire complet en texte visible et marque `pending_request_delivery_status=text-fallback-emitted`. Une demande déjà en attente est réaffichée depuis son contenu persisté sous le même identifiant; elle ne peut pas être écrasée ni dupliquée. Une relance, un refus de hook ou un silence n'est jamais une réponse. Avant d'ouvrir la porte, le Coordinateur lance ou termine les lots indépendants déjà autorisés. Pendant l'attente, le hook permet leur inspection en lecture seule; toute mutation, décision ou livraison reste suspendue jusqu'à la réponse.

Après la réponse, l'orchestrateur doit valider l'identifiant, refuser une réponse vide ou un choix numérique inexistant, convertir un numéro en identifiant stable, enregistrer `user_response`, `user_response_id` et `user_response_kind`, puis passer par le résolveur officiel. Il relit ensuite le runtime avant de reprendre automatiquement `next_action`. Une réponse libre reste possible uniquement comme réponse personnalisée rattachée à la demande en attente.

## Perte d'interface ou interruption

Si l'interface interactive n'est pas disponible, le Coordinateur appelle `request-user-input.sh`, qui imprime le questionnaire complet et conserve la demande dans le runtime. Il ne doit jamais continuer sur les tâches dépendantes, demander à l'utilisateur de dire « continue », ni recréer une question déjà en attente. Une nouvelle conversation relit et réaffiche la demande existante si elle n'est plus visible, sans créer de seconde entrée.

## Contrôles

Une question en attente interdit les mutations et clôtures jusqu'à sa résolution. Les lectures indépendantes restent autorisées par les hooks; les lots indépendants modifiables doivent être exécutés ou lancés avant l'émission de la question. Toute question posée pendant l'intake apparaît dans le rapport d'initialisation avec sa réponse, son statut et sa preuve. La résolution est idempotente, conserve l'identifiant résolu et refuse la réutilisation de la même clé pour une nouvelle décision.
