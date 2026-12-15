---
name: trello-planning
description: Crée et synchronise des tableaux Trello détaillés selon le contrat commun de suivi.
---

# Skill trello-planning

## Objectif

Appliquer le contrat commun PROJECT-TRACKER-VISUAL-SYSTEM.md au tableau Trello sélectionné, sans dupliquer ni contredire ses conventions.

## Entrées

Lire le cahier accepté, le profil, les décisions de conception, les work items, le contrat commun et le tableau local s'il existe. Rechercher les connecteurs Trello déjà disponibles et vérifier leurs opérations de lecture et d'écriture. Si aucune écriture n'est exposée, conserver un checkpoint local et poursuivre les tâches indépendantes. La checklist requiert une lecture dédiée via l'opération Trello correspondante. Lire le tableau existant par nom, URL et identifiant avant toute création. Préparer un manifeste de carte avec le titre français, la description détaillée, la liste, la priorité, les étiquettes obligatoires, les labels nommés, les dépendances, la checklist ordonnée et les preuves attendues.

## Procédure

1. Vérifier la couverture des fonctionnalités prévues par le cahier et les documents de conception. Chaque carte d'exécution correspond à une feature distincte et possède un identifiant stable, une priorité, ses dépendances et une Definition of Done.
2. Avant toute création de carte, vérifier que les étiquettes obligatoires du manifeste existent dans le catalogue distant ou les créer avant la carte. classer chaque proposition hors périmètre si elle n’est pas prévue par le cahier ou une conception acceptée. Une proposition hors périmètre ne doit pas être ajoutée à la carte.
3. Les listes sont en français et restent dans l'ordre À faire, En cours, À vérifier, Terminé. Réutiliser les listes et labels nommés existants, sans créer de doublons.
4. Exécuter python3 .claude/scripts/validate-project-tracker.py --plan manifeste.json. Ne synchroniser aucun élément tant que le manifeste échoue.
5. Utiliser le connecteur Trello en lecture-écriture pour les capacités exposées. Le navigateur général de l'utilisateur complète uniquement les opérations absentes ou défaillantes. Après chaque écriture, relire la carte et sa checklist avec les opérations dédiées. Corriger immédiatement tout champ manquant ou tronqué.
6. Après chaque lot, produire un snapshot JSON des valeurs distantes et exécuter le validateur avec --plan manifeste.json --snapshot relevé.json. Une erreur laisse le tableau en synchronisation incomplète. Le contrat impose d'interdire toute carte suivante tant que la carte courante n'est pas conforme.
7. Avant le travail, relire la carte exacte et la déplacer dans En cours, puis confirmer sa position distante. À chaque checkpoint, ne cocher que les tâches réalisées et prouvées.
8. Si une carte comporte au moins deux lots indépendants, évaluer explicitement le parallélisme. Quand il réduit le délai, le coordinateur doit créer ou activer plusieurs agents spécialisés avant le démarrage. Les cartes avec au moins deux tâches indépendantes déclenchent cette évaluation. Enregistrer les identifiants réels, lots disjoints, dépendances et preuves attendues. Sinon, garder un seul spécialiste propriétaire.
9. Une PR n'est pas un journal de progression. Ajouter comme dernière tâche de checklist la mise à jour et la relecture des README, de la documentation, du changelog et des notes de release applicables avant la PR. Utiliser une branche et une seule PR finale par carte, après achèvement vérifié. Attendre toutes les CI requises, traiter les échecs et ne déplacer en Terminé qu'après fusion vers dev et relecture finale complète. Aucune promotion vers main n'est implicite.
10. Toute action expressément demandée par l'utilisateur est autorisée sans confirmation répétée. Ne pas demander une seconde confirmation équivalente. Ne pas demander une seconde confirmation équivalente. Ne jamais demander une seconde confirmation pour une action Trello déjà autorisée.

## Sortie

Fournir le lien du tableau ou de la carte, le statut relu, les étiquettes visibles, la checklist vérifiée, le snapshot validé et les preuves de livraison. Distinguer clairement les éléments non vérifiés et les limites externes.

## Mesures

Consigner le nombre de cartes et de listes relues, les écarts corrigés, les checklists ouvertes, les doublons détectés et les validations du manifeste et du snapshot. Ne publier une synthèse que lorsqu'une preuve, un statut, un blocage ou la prochaine action change utilement.

## Arrêt

Si Trello est inaccessible, enregistrer les écritures à reprendre dans le work item et le manifeste local, puis poursuivre les tâches indépendantes. Après deux échecs identiques, changer de voie et utiliser le navigateur existant pour les capacités absentes, puis relire l'état distant via le connecteur. Si aucune voie ne fonctionne, marquer la synchronisation comme en attente, préserver les preuves et ne prétendre à aucune écriture non vérifiée.

Toute erreur de manifeste ou écart de relecture interdit toute carte suivante tant que la carte courante n'est pas conforme.
