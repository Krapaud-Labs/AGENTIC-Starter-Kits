# Politique d'efficacité d'exécution

## Routage par mode

Chaque demande reçoit un seul mode avant le premier outil.

| Mode | Usage | Contrôles avant livraison |
|---|---|---|
| `intake-fast` | Initialisation d'un projet | inventaire, cadrage, documentation minimale, tracker et livraison de l'onboarding |
| `quick-fix` | Correction ciblée | agent de domaine et tests directement concernés |
| `feature` | Fonctionnalité ou refonte limitée | implémentation complète et validation finale proportionnée |
| `global-feature` | Plusieurs pages ou dashboards liés | socle partagé, lots parallèles et revue finale groupée |
| `audit` | Demande explicite d'audit complet | matrice exhaustive et agents de revue requis |

Les modes `intake-fast`, `quick-fix`, `feature` et `global-feature` n'activent jamais automatiquement l'audit exhaustif. Le mode `audit` est le seul mode qui l'active par défaut.

Le work item déclare `orchestration_mode`, `max_inventory_passes=1`, `max_correction_cycles=2`, `max_full_audits=1` et `audit_requested`. Une phase terminée ne peut pas être relancée sans changement de code, de preuve, de configuration, de SHA ou de demande explicite.

Une initialisation `intake-fast` ne construit pas le produit et ne lance pas d'audit responsive, navigateur, accessibilité, performance ou sécurité exhaustif. Elle crée le cahier, le profil, la conception initiale, le tracker et le backlog, puis livre l'onboarding selon le Git Flow.

## Contrat 2.1 de construction rapide

Chaque Goal utilise exactement quatre phases visibles et dans cet ordre :

1. `discover` : inventaire ciblé et définition du périmètre.
2. `build` : réalisation et délégation des lots indépendants.
3. `verify` : contrôles proportionnés au mode choisi.
4. `deliver` : documentation finale, branche, PR et synchronisation.

Une phase ne peut pas revenir à la précédente sans changement d'état documenté. Le Coordinateur ne relit pas le dépôt complet, ne recrée pas le cahier, ne recrée pas le tracker et ne relance pas un agent déjà validé. Il réutilise les empreintes et les rapports existants.

Les plafonds par défaut sont les suivants : une passe de découverte, une création de Goal, une activation de chaque spécialiste, deux cycles de correction, une passe de vérification finale et une PR par branche d'intégration. Un dépassement produit un rapport de dérive et déclenche une consolidation, jamais une nouvelle boucle silencieuse.

Le mode `intake-fast` s'arrête après `deliver` de l'onboarding. Le mode `feature` ne lance que les tests directement concernés puis une validation finale. Le mode `global-feature` lance les lots parallèles après le socle partagé. Le mode `audit` seul peut ouvrir la matrice exhaustive.

Cette politique réduit la durée et le nombre d'appels sans supprimer les contrôles obligatoires.

## Plan unique par carte ou feature

Chaque work item déclare un mode d'exécution : `quick-fix` pour une correction ciblée, `feature` pour une fonctionnalité complète, ou `audit` pour une revue exhaustive. Le mode `quick-fix` utilise l'agent de domaine et les contrôles ciblés. Le mode `feature` ajoute les tests fonctionnels et une validation finale groupée. Le mode `audit` active les agents de revue et la matrice complète. Aucun mode ne doit déclencher automatiquement un audit exhaustif pour une modification ciblée.

Avant le premier outil, le Coordinateur produit un plan consolidé contenant le périmètre, les lots indépendants, les agents requis, les preuves et la Definition of Done. Il ne découpe pas une même feature en micro-goals, micro-branches, micro-PR ou micro-audits.

Une carte ou feature conserve une seule branche de travail et une seule PR finale. Les commits intermédiaires restent des checkpoints locaux ou sur cette branche. Une PR de déploiement n'est ouverte que si l'utilisateur demande explicitement une mise à jour de la branche d'intégration avant la fin.

Le lien de livraison est déterministe : l'identifiant de la carte figure dans le nom de branche et la PR, la branche part de la dernière référence `dev`, et une seule PR ouverte peut exister pour cette carte. Une relance, un agent, un résultat CI ou une correction documentaire met à jour la branche et la PR existantes, sans créer un nouvel objet.

## Passe spécialisée consolidée

Les agents spécialisés nécessaires sont créés ou réactivés dans le même cycle avant l'implémentation. Chaque agent reçoit un lot non recouvrant et un contexte minimal. Le Coordinateur attend les rapports du lot complet avant de lancer l'audit final.

Pour une tâche visuelle ou multi-écrans, une seule matrice couvre tous les écrans, états, dimensions, interactions, accessibilité et preuves. Les agents peuvent remplir des lignes distinctes en parallèle, mais aucun contrôle identique ne doit être répété.

Les audits lourds de rendu, responsive, accessibilité, performance et navigateur sont différés jusqu'à la fin du lot d'implémentation. Pendant le développement, seuls les contrôles rapides nécessaires pour éviter une régression immédiate sont autorisés. Une passe anticipée n'est permise que si l'utilisateur la demande, si un risque critique doit être tranché avant de continuer, ou si une preuve locale est indispensable pour choisir l'implémentation. Cette exception doit être inscrite dans le plan du Goal.

## Limites d'itération

- Une passe d'inventaire et une passe de correction groupée avant la revalidation.
- Une revalidation finale complète après le lot de corrections.
- Une seule relance par agent pour un rapport incomplet ou invalide.
- Après deux échecs avec la même signature, changement d'approche obligatoire et journalisé.
- Aucun nouveau micro-audit sans changement de code, preuve, configuration ou état externe.

Un résultat `REWORK` est regroupé en actions correctives par domaine, puis relu en une seule passe. Les remarques identiques sont dédupliquées par identifiant stable.

## Règle de progression

Le Coordinateur poursuit automatiquement les actions autonomes du plan. Il ne demande pas « continue », « confirme » ou une validation intermédiaire pour une action déjà autorisée. Un blocage ne peut être déclaré qu'après exécution du lot autonome, de l'alternative prévue et d'une preuve externe réelle.

## Mesures obligatoires

Le rapport final indique le nombre de lots, agents, appels, relances, audits, revalidations et minutes. Une dérive de plus de 50 pour cent par rapport au budget du work item déclenche une consolidation immédiate, pas une nouvelle série de micro-tâches.

Les plafonds exécutables sont validés par `validate-goal-budget.sh` et les dépassements de minutes, étapes, tokens, reprises ou agents doivent échouer avant le démarrage d une action supplémentaire. Les contrôles de contexte et les tests négatifs sont exécutés par la CI.
