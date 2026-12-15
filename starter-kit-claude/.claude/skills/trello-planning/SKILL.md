---
name: trello-planning
description: Crée et synchronise des tableaux Trello détaillés selon le contrat commun de suivi.
---

# Skill trello-planning

## Périmètre

Utiliser ce Skill uniquement si Trello est sélectionné et accepté dans le profil. La politique PROJECT-TRACKER-VISUAL-SYSTEM.md est la source de vérité commune. Ce Skill décrit uniquement l'adaptateur Trello et ne peut pas créer une convention concurrente.

## Avant la synchronisation

Rechercher les connecteurs Trello déjà disponibles dans la session et vérifier leurs opérations de lecture et d'écriture. Si aucune écriture n'est exposée, maintenir un checkpoint local et poursuivre les tâches indépendantes. La checklist Trello est relue avec l'opération de lecture dédiée.

1. Lire le cahier accepté, le profil, les décisions de conception, les work items, les politiques communes et le tableau local s'il existe.
2. Rechercher un tableau existant par nom, URL et identifiant avant d'en créer un. Lire toutes les listes, étiquettes nommées, membres et cartes. Les listes sont en français et restent dans l'ordre À faire, En cours, À vérifier, Terminé.
Avant toute création de carte, vérifier que les étiquettes obligatoires du manifeste existent dans le catalogue distant ou les créer avant la carte.\n\n3. Vérifier la couverture des fonctionnalités prévues par le cahier et les documents de conception. Chaque carte d'exécution possède une feature distincte, un identifiant stable, une priorité, un responsable si connu, ses dépendances et une Definition of Done. Les cartes macro ne remplacent pas les cartes d'exécution.
4. Préparer un manifeste de carte pour chaque création ou mise à jour, avec les colonnes, le catalogue de labels, le titre, la liste, la description française détaillée, les labels nommés, la checklist ordonnée et les preuves attendues. classer chaque proposition hors périmètre si elle n’est pas prévue par le cahier ou une conception acceptée. Une proposition hors périmètre ne doit pas être ajoutée à la carte.
5. Exécuter python3 .claude/scripts/validate-project-tracker.py --plan manifeste.json. Ne synchroniser aucun élément tant que le manifeste échoue.

## Création et mise à jour

1. Utiliser le connecteur Trello en lecture-écriture pour les opérations qu'il expose. Le navigateur général de l'utilisateur sert uniquement aux opérations absentes ou défaillantes du connecteur. Ne créer ni navigateur vierge ni navigateur dédié.
2. Créer ou réutiliser les quatre listes dans l'ordre commun. Créer ou réutiliser les labels par nom exact et couleur lisible; vérifier le catalogue distant avant de créer des labels pour éviter les doublons.
3. Créer ou mettre à jour une carte à la fois. Après chaque écriture, relire via le connecteur le titre, la liste, la description, les labels attachés, la priorité et les checklists. La lecture d'une carte ne remplace pas la lecture dédiée des checklists. Si le navigateur complète une capacité absente, vérifier visuellement cette action et relire ensuite l'état via le connecteur lorsqu'il est disponible.
4. N'annoncer le succès d'une écriture qu'après relecture du contenu réellement enregistré. Corriger immédiatement les champs manquants ou tronqués avant de commencer la carte suivante.
5. Après le lot, créer un relevé JSON normalisé des valeurs distantes et exécuter python3 .claude/scripts/validate-project-tracker.py --plan manifeste.json --snapshot relevé.json. Une erreur laisse le tableau syncing et énumère uniquement les écarts observés. En cas d’écart, interdire toute carte suivante tant que la carte courante n’est pas conforme.

## Travail et clôture d'une carte

Si une carte comporte au moins deux lots indépendants et que le parallélisme réduit le délai, le coordinateur doit créer ou activer plusieurs agents spécialisés avant le démarrage. Si une carte contient au moins deux tâches indépendantes, évaluer explicitement ce seuil avant de commencer. Enregistrer leurs identifiants, lots disjoints, dépendances et preuves attendues dans le Goal et dans la carte. Si le parallélisme n'est pas utile, continuer avec le spécialiste propriétaire sans créer de threads superflus.

Avant le travail, relire la carte exacte et la déplacer dans la liste En cours, puis confirmer sa position distante. À chaque checkpoint de travail, ne cocher que les tâches réalisées et prouvées. Publier une synthèse uniquement quand une preuve, un statut, un blocage ou la prochaine action change de façon utile. Les commentaires Trello respectent les consignes de ponctuation, de langue et de rendu de la politique commune.

Une PR n'est pas un journal de progression. La checklist de livraison place en dernière position la mise à jour et la relecture des README, de la documentation, du changelog et des notes de release applicables avant la PR. Une carte utilise une branche et une seule PR finale par carte. Créer la PR après l'achèvement vérifié de la carte, attendre toutes les CI requises et traiter les échecs. Ne déplacer en Terminé qu'après fusion vers dev, CI entièrement verte, documentation relue et relecture finale de la carte et de chaque checklist. Aucune promotion vers main n'est implicite.

## Reprise et indisponibilité

Si Trello est inaccessible, enregistrer les écritures à reprendre dans le work item et le manifeste local, sans réessayer la même opération en boucle. Après deux échecs identiques, changer de voie. Utiliser le navigateur existant pour les capacités absentes, puis relire le tableau. Si aucune voie ne fonctionne, noter pending_activation, préserver les preuves et avancer les tâches indépendantes.

Toute action expressément demandée par l'utilisateur est autorisée sans confirmation répétée. Ne pas demander une seconde confirmation pour une action Trello déjà autorisée. Ne jamais demander une seconde confirmation pour une écriture réversible déjà autorisée.
