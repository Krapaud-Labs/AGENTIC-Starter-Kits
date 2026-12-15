---
name: github-projects-planning
description: Crée et synchronise des Issues et GitHub Projects en appliquant le contrat de suivi commun.
---

# Skill github-projects-planning

## Objectif

Utiliser ce Skill uniquement si le profil sélectionne GitHub Projects et l'activation est confirmée. Pour Trello, utiliser le Skill Trello. La politique PROJECT-TRACKER-VISUAL-SYSTEM.md reste la source de vérité commune.

## Entrées

1. Lire le cahier accepté, le profil, les décisions de conception, les work items et la politique commune.
2. Repérer le Project existant par nom et URL avant d'en créer un. Lire ses vues, champs, statuts, labels disponibles et toutes les Issues déjà liées.
3. Construire la matrice de couverture source vers carte détaillée. Éviter les doublons en recherchant les identifiants et les titres existants.
4. Préparer le manifeste de toutes les cartes du lot, avec identifiants stables, texte français, colonne, assignee, type d'Issue, milestone, chaque champ Project et sa valeur, priorité, labels de type et de domaine, description complète et checklist ordonnée.
5. Exécuter python3 .claude/scripts/validate-project-tracker.py --plan manifeste.json. Corriger le manifeste jusqu'à réussite avant toute écriture distante.

## Procédure

### Statuts et champs

Les quatre statuts sont Backlog, In progress, Review et Done, dans cet ordre. Conserver le champ natif Status et régler ses quatre options aux valeurs canoniques si elles manquent. Appliquer les couleurs prévues par la politique commune sans remplacer les autres champs natifs. Une Issue et son élément Project sont une seule carte logique. Une Issue planifiée est liée au Project, porte les labels de type et de domaine et conserve la checklist dans son corps Markdown. Le champ Priority reste distinct du statut.

## Création et mise à jour

1. Utiliser le connecteur GitHub en lecture-écriture pour les capacités exposées. Le navigateur de l'utilisateur est un complément limité aux capacités que le connecteur ne fournit pas.
2. Créer ou réutiliser les labels de dépôt nécessaires avec leur nom exact, puis relire le catalogue. Réutiliser les noms déjà présents sans créer de variantes.
3. Créer une Issue réelle avec son identifiant de suivi et son corps complet en français. Un Draft Issue sert uniquement à un intake sans identifiant, périmètre ni tâches. Convertir immédiatement en Issue toute carte devenue planifiée.
4. Ajouter l'Issue au Project choisi. Renseigner l'assignee, le type, le milestone et tous les champs du Project après lecture de leur schéma et de leurs options. Utiliser le propriétaire du projet ou le responsable du work item comme assignee par défaut. Ne pas inventer d'échéance. Relire chaque valeur sur l'Issue et l'élément Project.
5. Après chaque écriture, relire l'Issue et l'élément du Project. Confirmer le corps, les labels attachés, les champs et la checklist Markdown. N'utiliser le navigateur que pour un champ manquant du connecteur, puis relire à nouveau les deux représentations.
6. Créer la carte suivante uniquement après confirmation distante de la carte précédente. Les tâches Markdown restent dans le corps de l'Issue, aucun champ de checklist natif n'est présumé.

## Travail et clôture d'une carte

Si une carte contient au moins deux tâches indépendantes et que le parallélisme réduit le délai, créer ou activer les agents spécialisés concernés avant le démarrage. Enregistrer leurs identifiants, lots disjoints et preuves attendues dans le Goal et l'Issue. Sinon, traiter séquentiellement sans créer d'agent superflu.

Avant le travail, déplacer l'élément Project dans In progress et garder l'Issue ouverte. À l'ouverture de la PR, passer dans Review et garder l'Issue ouverte. Après fusion vers dev, CI requise verte et relecture finale, passer dans Done puis fermer l'Issue. Relire séparément les deux états à chaque transition. Cocher uniquement une tâche dont le résultat et la preuve ont été relus.

La checklist de livraison place en dernière position la mise à jour et la relecture des README, de la documentation, du changelog et des notes de release applicables avant la PR. Une carte utilise une branche et une seule PR finale par carte. Créer la PR après l'achèvement vérifié de la carte, attendre toutes les CI requises et les corriger en cas d'échec. Ne déclarer Done qu'après fusion vers dev, CI entièrement verte, documentation relue et dernière relecture de l'Issue et du Project. Aucune promotion vers main n'est implicite.

## Sortie

### Vérification distante

À la fin du lot ou de l'initialisation, exporter un relevé normalisé des colonnes, labels, Issues, éléments Project, champs, descriptions, checklists et preuves de relecture. Le relier au manifeste et exécuter .claude/scripts/validate-project-tracker.py --plan manifeste.json --snapshot relevé.json. Un échec bloque seulement la synchronisation ou la clôture concernée. Corriger les écarts prouvables, puis exécuter une nouvelle lecture. Une intégration absente ne justifie jamais d'inventer une synchronisation réussie ou de bloquer les tâches indépendantes.

Toute modification requise par l'utilisateur est autorisée sans confirmation répétée. En cas de limitation du connecteur, utiliser le navigateur existant de l'utilisateur pour la capacité manquante et poursuivre avec les lectures disponibles.


## Mesures

Consigner le nombre d'Issues et d'éléments Project relus, les écarts corrigés, les doublons détectés, les checklists ouvertes et les résultats des validations du manifeste et du snapshot.

## Arrêt

Arrêter uniquement l'écriture ou la clôture concernée lorsqu'une lecture distante échoue ou qu'un écart reste prouvé. Préserver les données existantes, tenter la voie alternative autorisée après deux échecs identiques et poursuivre les tâches indépendantes. Ne jamais présenter comme vérifiée une écriture dont la relecture n'a pas confirmé le résultat.
