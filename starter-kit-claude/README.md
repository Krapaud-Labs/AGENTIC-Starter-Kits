# Agentic Starter Kit pour Claude Code

<!-- Version: 2.1.24 -->
Le contrôle navigateur est diagnostiqué séparément du navigateur installé. Le kit réattache une session existante quand il le peut et sélectionne une solution de repli qui ne prétend pas contrôler Chrome utilisateur.

La version 2.1.20 ajoute une vérification et une synchronisation par fetch Git borné si les routes raw, GitHub CLI ou archive sont indisponibles.

Le kit transforme Claude Code en Coordinateur de projet. Il charge les règles du projet, route le travail vers des agents spécialisés, conserve un état de reprise et vérifie les preuves de livraison. Les agents spécialisés restent dans leur domaine; le Coordinateur planifie, intègre et suit le flux.

La synchronisation shared essaie raw et GitHub CLI, puis un fetch Git limité dans le temps. Si les transports échouent, elle conserve le kit installé et fournit un diagnostic sans boucle de tentatives.

## Installation prise en charge

L'installation `shared` est l'unique mode pris en charge. Elle installe une copie du kit dans le registre commun de la machine et relie le projet à cette copie. Ne copiez pas manuellement `CLAUDE.md` ou `.claude`. Au démarrage, le réparateur retrouve la release versionnée depuis `.workspace.toml`, même si son script a été copié dans `.claude`. Il peut recréer un point d'entrée absent et réparer un lien géré vers une ancienne release. Un lien externe au registre est préservé et signalé, sans écriture sur sa cible.

```bash
bash install.sh --kit claude --mode shared --target "/chemin/absolu/vers/mon-projet"
```

Pour les prérequis, le dossier commun des cahiers des charges, Langfuse, l'initialisation, les mises à jour et la récupération, suivre le [guide complet](../docs/INSTALLATION.md).

## Démarrer un projet

Ouvrez Claude Code à la racine du projet. Pour initialiser ou reprendre un projet, envoyez :

```text
Mode initialisation :
```

Joignez le cahier des charges, ou demandez explicitement sa reconstitution à partir du dépôt et des documents du projet. Le Coordinateur vérifie d'abord les instructions, la version du kit, l'état Git et le contexte existant. Il préserve les changements et le cahier des charges accepté, puis crée les documents et le suivi requis. L'initialisation n'implémente pas les cartes produit.

## Fonctionnement

- **Coordinateur** : comprend la demande, maintient le Goal, choisit les spécialistes, assemble leurs résultats et assure le Git Flow.
- **Spécialistes** : réalisent uniquement les tâches de leur domaine et fournissent des preuves réelles.
- **Suivi** : local, GitHub Projects ou Trello selon `tracking.mode` dans le profil du projet. Les synchronisations distantes passent par un manifeste et une relecture vérifiée avec `.claude/scripts/validate-project-tracker.py`.
- **Validation** : contrôles rapides ciblés pendant l'implémentation; audits complets à la fin de la carte, sur demande ou dans une carte d'audit dédiée.
- **Installation d'outils** : vérifie d'abord le registre partagé; demande le consentement avant toute installation.
- **Livraison** : branche dédiée et PR unique vers `dev`; la promotion vers `main` exige une demande explicite et des contrôles CI requis entièrement verts.

## Documentation utile

- [Convention commune GitHub Projects et Trello](.claude/policies/PROJECT-TRACKER-VISUAL-SYSTEM.md)

- [Présentation générale](../README.md)
- [Carte de tous les documents](../DOCUMENTATION-MAP.md)
- [Fonctionnalités et limites vérifiables](../docs/IMPLEMENTED-FEATURES.md)
- [Scénarios et niveaux de preuve](../docs/TEST-SCENARIO-MATRIX.md)
- [Architecture 2.x](../docs/v2/ARCHITECTURE.md)
- [Orchestration Claude Code](.claude/ORCHESTRATION.md)
- [Rôles des agents](.claude/SPECIALIST-AGENTS.md)
- [Politiques Claude Code](.claude/policies/)
- [Skills disponibles](.claude/skills/)

## Contrôle avant push

Le contrôle valide le registre du work item en mode pré-push. Avant le push, seules les portes d'intégration (`integration-gate`) et de livraison (`delivery-gate`) peuvent rester `pending` : leurs preuves apparaissent après le push, la PR, la CI verte et la fusion. Toutes les portes locales doivent déjà être prouvées. La clôture relance le validateur et exige toutes les preuves de livraison, y compris si la carte a déjà été marquée terminée.

Une annulation explicitement demandée est un état local terminal distinct de `complete`; elle ne prétend pas avoir livré le travail et ne réactive pas l'ancien Goal.

## Limites importantes

Le kit ne modifie pas l'orchestrateur Claude Code et ne peut pas garantir qu'une plateforme native relance un Goal après la fin d'un tour. Les hooks appliquent les contrôles que Claude Code expose; leur approbation dépend de l'interface et de la configuration de l'utilisateur. Une règle de documentation ne remplace jamais une preuve d'exécution. Les connecteurs, le navigateur, les accès distants et les workflows CI ne sont utilisés que s'ils sont disponibles et autorisés.

La version affichée est maintenue avec `VERSION` et `.claude/KIT.toml`. Consulter [VERSIONING.md](../VERSIONING.md) pour les changements et releases.

## Clôture automatique du runtime

À `SessionStart`, le réparateur runtime est exécutable et résout la racine Git du projet séparément de son chemin d’installation shared. Il peut ainsi normaliser et valider le runtime local sans confondre le projet avec le kit.

Avant de rendre la main, le garde canonise les statuts descriptifs uniquement si le Goal natif est terminé, que la livraison et la PR sont vérifiées, que la CI est réussie, que la branche distante est relue et qu'aucune case ne reste ouverte. Il ferme alors automatiquement l'action suivante et marque la session terminée. Si une preuve ou une case manque, il conserve l'état courant et le garde indique le contrôle restant.

## Programme V3

Le kit V2.1.24 reste la version distribuée. Le chantier V3 est suivi séparément dans [le rapport d’intégration native](../docs/v3/V3-004-NATIVE-INTEGRATION-POC.md) et [l’ADR du noyau local](../docs/v3/V3-003-ARCHITECTURE-ADR.md). Aucune session Claude authentifiée n’est prouvée, et aucun abonnement ou accès payant n’est requis pour poursuivre le chantier. Les contrats documentés et les tests locaux ne sont pas présentés comme une exécution Claude.

La baseline et le protocole V2 sont documentés dans [V3-002](../docs/v3/V3-002-V2-BASELINE.md) et [son protocole de benchmark](../docs/v3/V3-002-BENCHMARK-PROTOCOL.md). Les tests de contrats Claude ne sont pas une session Claude réelle; aucune exécution Claude ni aucun abonnement payant ne sont requis pour la baseline.
