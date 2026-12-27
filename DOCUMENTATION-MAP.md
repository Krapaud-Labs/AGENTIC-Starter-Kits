# Carte de la documentation

Cette carte indique quel document consulter selon la question. Les procédures complètes restent dans leurs guides canoniques; les README des kits donnent une vue propre à chaque outil.

## Découvrir et installer

- [README principal](README.md) : objectif, capacités, limites et démarrage rapide.
- [Guide d'installation](docs/INSTALLATION.md) : installation partagée, cahiers des charges, Langfuse, mise à jour et dépannage.
- [Point d'entrée court](INSTALLATION.md) : résumé et liens vers le guide complet.
- [Distribution partagée](distributions/README.md) : registre commun et fonctionnement des liens de projet.
- [Exigences du kit](CAHIER-DES-CHARGES-KITS-AGENTIQUES.md) : contrats attendus par les deux variantes.

## Comprendre le fonctionnement

- [Fonctionnalités livrées](docs/IMPLEMENTED-FEATURES.md) : inventaire vérifiable par version.
- [Architecture 2.x](docs/v2/ARCHITECTURE.md) : flux, rôles, runtime, limites et migration.
- [Matrice de compatibilité](docs/COMPATIBILITY-RELEASE-MATRIX.md) : plateformes et contrôles associés.
- [Scénarios de validation](docs/TEST-SCENARIO-MATRIX.md) : parcours automatisés, sandbox et intégrations conditionnelles.
- [Audit reprise et clôture 2.1.23](docs/audit/RESUME-CLOTURE-2.1.23.md) : matrice des dix familles d'incidents, correctifs, preuves et limites.
- [Preuves de connecteurs](docs/CONNECTOR-EVIDENCE-CONTRACT.md) : critères de preuve externe.
- [Langfuse](docs/observability/LANGFUSE-INTEGRATION.md) : configuration et vérification de l'observabilité.

## Utiliser le suivi de projet

- [Convention GitHub Projects](docs/policies/GITHUB-PROJECT-WORKFLOW.md) : colonnes, priorités, étiquettes, contenu et vérification des cartes.
- [Système visuel commun des suivis](starter-kit-codex/.codex/policies/PROJECT-TRACKER-VISUAL-SYSTEM.md) et [version Claude](starter-kit-claude/.claude/policies/PROJECT-TRACKER-VISUAL-SYSTEM.md) : règles partagées entre GitHub Projects et Trello.
- [Démarrage Trello](starter-kit-codex/.codex/policies/TRELLO-START-STATE.md) et [conventions visuelles Trello](starter-kit-codex/.codex/policies/TRELLO-VISUAL-SYSTEM.md) : détails spécifiques à Trello.
- [Planification GitHub Projects](starter-kit-codex/.codex/skills/github-projects-planning/SKILL.md) et [version Claude](starter-kit-claude/.claude/skills/github-projects-planning/SKILL.md).
- Validateur de manifeste et de relevé distant : `.codex/scripts/validate-project-tracker.py` et `.claude/scripts/validate-project-tracker.py`. Ses scénarios sont dans `tests/test_github_project_workflow.py`.

## Codex

- [README Codex](starter-kit-codex/README.md) : capacités, prérequis, commandes et liens utiles.
- [Point d'entrée du Coordinateur](starter-kit-codex/AGENTS.md) : règles de démarrage et hiérarchie des politiques.
- [Démarrage](starter-kit-codex/.codex/START-HERE.md) et [modes de conversation](starter-kit-codex/.codex/CONVERSATION-MODES.md).
- [Orchestration](starter-kit-codex/.codex/ORCHESTRATION.md), [agents spécialistes](starter-kit-codex/.codex/SPECIALIST-AGENTS.md) et [gouvernance](starter-kit-codex/.codex/GOVERNANCE.md).
- [Politiques Codex](starter-kit-codex/.codex/policies/) : contrats opérationnels indexés dans `FILE-MANIFEST.md`.

## Claude Code

- [README Claude Code](starter-kit-claude/README.md) : capacités, prérequis, commandes et liens utiles.
- [Point d'entrée du Coordinateur](starter-kit-claude/CLAUDE.md) : règles de démarrage et hiérarchie des politiques.
- [Démarrage](starter-kit-claude/.claude/START-HERE.md) et [modes de conversation](starter-kit-claude/.claude/CONVERSATION-MODES.md).
- [Orchestration](starter-kit-claude/.claude/ORCHESTRATION.md), [agents spécialistes](starter-kit-claude/.claude/SPECIALIST-AGENTS.md) et [gouvernance](starter-kit-claude/.claude/GOVERNANCE.md).
- [Politiques Claude](starter-kit-claude/.claude/policies/) : contrats opérationnels indexés dans `FILE-MANIFEST.md`.

## Contribuer et livrer

- [Contribuer](CONTRIBUTING.md) : branches, commits, contrôles et revue.
- [Versionnement](VERSIONING.md) : impact, changelog, version et release.
- [Changelog](CHANGELOG.md) : changements publiés et en préparation.
- [Historique des versions](VERSION-HISTORY.md) : chronologie depuis l'origine.
- [Sécurité](SECURITY.md) : signalement et traitement des vulnérabilités.
- [Modèle de Pull Request](.github/pull_request_template.md) et [modèle de rapport de bug](.github/ISSUE_TEMPLATE/bug_report.md).

## Par où commencer

Un nouvel utilisateur lit le [README](README.md), suit le [guide d'installation](docs/INSTALLATION.md), puis ouvre le kit dans Codex ou Claude Code à la racine du projet. Pour évaluer une fonctionnalité précise, commencer par l'[inventaire des fonctionnalités](docs/IMPLEMENTED-FEATURES.md), puis consulter la politique ou le Skill auquel il renvoie.
