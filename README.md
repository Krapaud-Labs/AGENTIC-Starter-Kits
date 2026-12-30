# Agentic Starter Kits

Kit partagé d'orchestration pour Codex et Claude Code. Il transforme une demande en processus de travail traçable, avec cahier des charges, conception, agents spécialisés, tests, GitFlow, contrôles de livraison et reprise autonome.

Version actuelle **2.1.24**. Les points d'entrée Codex et Claude sont alignés sur cette version.

[![Version](https://img.shields.io/badge/version-2.1.24-blue.svg)](VERSION)

La branche `dev` peut être alimentée automatiquement par les agents autorisés. La promotion vers `main` reste soumise à une demande humaine explicite.

## Ce que garantit le kit

- Le Coordinateur est le seul orchestrateur de la session.
- Chaque tâche spécialisée est confiée à l'agent compétent avant modification ou validation.
- Un spécialiste réel doit avoir un identifiant, un thread correspondant, un périmètre et un rapport attendu.
- Le Coordinateur ne peut pas se déclarer spécialiste ni remplacer silencieusement un agent disponible.
- Les agents parallèles sont créés uniquement pour des lots indépendants et leurs résultats sont intégrés par le Coordinateur.
- Une erreur récupérable déclenche immédiatement diagnostic, correction, test et reprise.
- Un outil absent est recherché dans le registre partagé avant toute installation.
- Un navigateur indisponible déclenche une récupération puis une alternative vérifiable.
- Après deux échecs identiques, la stratégie change et seule la tâche dépendante est isolée.
- Les tâches indépendantes continuent sans boucle globale ni demande artificielle de « continue ».
- `blocked` est réservé à une dépendance externe réellement inaccessible ou à une décision humaine indispensable.
- Une conclusion exige des preuves, un état runtime cohérent et une livraison vérifiée.
- Une annulation explicite du Goal est terminale, distincte d'une livraison et ne réactive pas l'ancien Goal.
- La clôture relit les obligations du work item courant même après son passage au statut terminé.
- Avant push, le registre exige des preuves pour toutes les portes locales. Seules les portes d’intégration et de livraison peuvent rester `pending` jusqu’aux preuves du push, de la PR, de la CI verte et de la fusion. La clôture exige alors toutes les portes vérifiées.
- Une vérification réseau indisponible ne bloque pas le démarrage : le kit installé est validé, le diagnostic est conservé et les tentatives sont espacées. Après `raw.githubusercontent.com` et GitHub CLI, un fetch Git borné peut vérifier la version et fournir les fichiers du commit `main`; le kit installé reste intact si les voies échouent.
- Un échec du contrôle navigateur déclenche un diagnostic de la capacité exposée, de la session et de l'onglet. La réparation est bornée et le fallback respecte la preuve attendue.
- Les verrous de démarrage et de synchronisation sont libérés par leur propriétaire, récupérés s'ils sont périmés et conservés s'ils sont actifs ou ambigus; la synchronisation reste bornée et diagnostiquée.
- Les scripts d’entrée symboliques résolvent leur cible dans le registre partagé avant de contrôler le point d'entrée du projet.
- Au démarrage, le kit retrouve la release shared depuis `.workspace.toml`, y compris si un ancien projet contient encore une copie du script; un point d’entrée partagé absent est recréé avant les contrôles Git.
- La CI exécute la suite complète des tests shell des deux kits, pas seulement une sélection fixe.

Le détail des fonctionnalités et des tests est disponible dans [docs/IMPLEMENTED-FEATURES.md](docs/IMPLEMENTED-FEATURES.md).

## Installation shared uniquement

Le kit est installé une seule fois dans le registre partagé `AGENTIC_KIT_HOME`. Chaque projet conserve uniquement ses liens symboliques, son contexte local, son cahier des charges et son état d'exécution.

Les anciennes installations par copie manuelle ne sont pas supportées.

### Prérequis

- macOS ou Linux.
- Git.
- Codex ou Claude Code selon l'orchestrateur choisi.
- Un projet déjà présent sur le disque.
- Aucun service payant supplémentaire n'est activé par défaut.
- Python 3.11+ est détecté dans le registre partagé; si absent, le bootstrap demande l’accord avant d’installer uv et Python 3.12 dans ce registre.

### Installation Codex

```bash
./install.sh --kit codex --mode shared \
  --target "/chemin/absolu/vers/mon-projet" \
  --updates off \
  --langfuse local
```

### Installation Claude Code

```bash
./install.sh --kit claude --mode shared \
  --target "/chemin/absolu/vers/mon-projet" \
  --updates off \
  --langfuse vps --langfuse-url "https://langfuse.exemple.fr"
```

Le chemin cible doit exister. L'installateur demande le dossier commun des cahiers des charges lorsqu'il n'est pas fourni. Pour utiliser l'assistant interactif, lancer simplement `./install.sh`.

Le guide complet se trouve dans [docs/INSTALLATION.md](docs/INSTALLATION.md).

L'observabilité Langfuse est facultative. L'installation propose une instance locale Docker ou une instance VPS HTTPS et ne stocke aucun secret dans Git. Voir [docs/observability/LANGFUSE-INTEGRATION.md](docs/observability/LANGFUSE-INTEGRATION.md).

## Premier lancement

1. Ouvrir le projet à sa racine dans Codex ou Claude Code.
2. Envoyer le cahier des charges complet.
3. Laisser le Coordinateur charger les instructions, les politiques, les Skills, le profil, le runtime et les outils partagés.
4. Répondre aux questions de cadrage via l'interface lorsqu'une décision est réellement nécessaire.
5. Laisser l'onboarding auditer le projet existant, la structure, les outils, la documentation et le suivi configuré.
6. Laisser l'agent créer les cartes ou Issues nécessaires, avec descriptions, labels, priorités, dépendances et checklists conformes.
7. Le développement commence uniquement après la conception exigée par le périmètre.

Pour initialiser une conversation déjà ouverte, envoyer seul :

```text
Mode initialisation :
```

Le Coordinateur reprend l'état existant sans recréer le Goal, les cartes, les agents ou les changements déjà prouvés.

## Orchestration et agents

Le kit comprend six agents du noyau et dix spécialistes optionnels. Les spécialistes sont activés selon le périmètre réel, le risque et les lots indépendants.

Les agents du noyau couvrent notamment le Coordinateur, la conception, le frontend, le backend, la cybersécurité et l'audit. Les spécialistes optionnels couvrent le produit, la QA, le DevOps, la performance, la recherche UX, l'accessibilité, le SEO, la data, la documentation, la release, la conformité et le juridique selon le registre du kit.

Avant une tâche spécialisée, le plan doit être validé par `verify-specialist-plan.sh`. Le contrôle refuse un rôle absent du registre officiel, `coordinateur` comme spécialiste, un identifiant fictif, un thread différent de l'identifiant, une affectation incomplète ou des périmètres qui se chevauchent.

Pour une refonte visuelle ou un audit explicitement demandé, `frontend`, `qa` et `auditeur` sont obligatoires. Pour un correctif ciblé, seuls le spécialiste propriétaire et les contrôles directement concernés sont activés, sauf risque démontré.

## Récupération des outils et du navigateur

Avant de déclarer un outil indisponible, le Coordinateur vérifie le `PATH`, les emplacements système et utilisateur, le registre partagé, les environnements du projet, les binaires de l'IDE et les intégrations de la session.

Pour un navigateur, il vérifie et répare d'abord la session utilisateur déjà ouverte, puis utilise le connecteur équivalent, une CLI ou une API authentifiée, et enfin un contrôle local ou une fixture vérifiable. Après deux échecs identiques, la voie change obligatoirement et seule la tâche dépendante est isolée.

Un navigateur vierge ne doit pas être créé lorsqu'une session existante est contrôlable. Le navigateur généraliste peut être utilisé pour Trello, GitHub, VPS, Dokploy et les autres services autorisés. Les tâches indépendantes continuent sans boucle globale.

## Autonomie et limites

Une demande comme « fais tout », « termine », « corrige » ou « livre » autorise les étapes réversibles nécessaires jusqu'à la livraison vers `dev` : correction, tests, documentation, branche, commit, push, PR, CI, fusion et synchronisation de `dev`.

Une demande humaine reste nécessaire pour la promotion ou la fusion vers `main`, un secret ou un accès manquant, une dépense ou un service payant, une action destructive, une décision métier, juridique ou réglementaire non déductible, ou une action de production sensible non autorisée.

Une demande de correction ou de modification vaut autorisation continue pour les éditions réversibles nécessaires dans le périmètre. Les agents ne demandent pas d'approbation à chaque fichier ou changement : ils choisissent les détails techniques réversibles, regroupent les modifications, effectuent leurs contrôles et poursuivent. Ils sollicitent l'utilisateur uniquement pour une décision réellement bloquante, une action irréversible ou critique, ou une action externe qui n'a pas déjà été autorisée. Les demandes d'approbation natives de Codex ou Claude Code restent soumises à l'interface de la plateforme et ne peuvent pas être supprimées par le kit.

Le kit ne simule jamais une preuve et ne prétend pas garantir la sécurité de production à lui seul.

## GitFlow et livraison

Chaque carte, Issue ou feature utilise une branche dédiée. Les agents ne poussent jamais directement vers `dev` ou `main`.

1. Créer une branche depuis `dev`.
2. Regrouper le travail de la feature sur cette branche.
3. Effectuer les commits et contrôles nécessaires.
4. Pousser la branche et créer une seule PR vers `dev` à la fin de la carte.
5. Attendre et corriger la CI, puis fusionner vers `dev`.
6. Vérifier que le checkout local et `origin/dev` sont alignés.
7. Demander explicitement la promotion vers `main` lorsque nécessaire.
8. Supprimer les branches fusionnées localement et sur le remote.

Une PR n'est pas un journal de progression. Les corrections intermédiaires restent sur la branche de la carte.

## Suivi du projet

Le suivi est choisi explicitement dans `[tracking].mode` : `local`, `github` ou `trello`.

- `local` conserve les work items dans le dépôt.
- `github` utilise les Issues et GitHub Projects.
- `trello` utilise les cartes et checklists.

Les règles de contenu, labels, priorités, colonnes, checklists, commentaires, relecture et statut sont communes aux modes GitHub Projects et Trello. Une carte ou Issue n'est jamais créée sans description détaillée, propriétaire, périmètre, dépendances, critères d'acceptation, preuves attendues et Definition of Done.

Avant une synchronisation, le Coordinateur valide un manifeste de cartes. Après le lot, il compare ce manifeste à un relevé réellement relu du service avec un validateur fourni dans les deux distributions. Une carte absente, tronquée, sans labels, mal placée, restée en brouillon ou prématurément terminée fait échouer ce contrôle.

Le suivi utilise quatre étapes : prévu, en cours, en revue et terminé. GitHub Projects conserve `Backlog`, `In progress`, `Review` et `Done`; Trello utilise `À faire`, `En cours`, `À vérifier` et `Terminé`. Sur GitHub Projects, `Review` est rouge et `Done` violet lorsque les options natives le permettent. Les labels de blocage, de priorité ou de domaine restent distincts du statut.

## Conception, audits et tests

Le mode `quick-fix` effectue uniquement les contrôles rapides directement nécessaires. Le mode `feature` regroupe la validation finale proportionnée. Le mode `audit` active la matrice exhaustive.

Les audits visuels, responsive, accessibilité, performance et navigateur ne sont pas relancés à chaque modification. Ils sont réalisés en une passe finale, sur une carte dédiée ou sur demande explicite.

Les contrôles locaux, les tests projet, les tests sandbox Codex et Claude, la CI et les preuves externes sont distingués. Une CI verte ne remplace pas une vérification navigateur ou une preuve de déploiement demandée.

## Runtime, hooks et continuité

Chaque projet possède un `RUNTIME-STATE.md` local. Le kit shared ne mélange jamais le runtime de deux projets ou de deux conversations.

À `SessionStart`, Codex et Claude résolvent explicitement la racine Git avant l’auto-réparation du runtime. Les scripts de réparation sont exécutables dans la distribution shared; si le runtime est absent ou non canonique, sa normalisation sauvegardée s’exécute avant les validateurs.

Le runtime conserve le Goal, l'état d'exécution, l'action courante, la prochaine action, les portes ouvertes, les agents créés et les preuves. `guard-before-response.sh` refuse une conclusion si une action autonome, une preuve ou une livraison reste ouverte.

Les hooks doivent être relus et approuvés dans l'interface de l'orchestrateur avant la première action projet. Si un hook se bloque lui-même, le kit utilise la procédure de bootstrap ou de réconciliation prévue, sans supprimer le runtime ni créer un second Goal.

## Rapports du kit

Les projets consommateurs peuvent produire des rapports anonymisés dans `.kit-reports/outbox/`. Le dépôt central conserve l'historique dans `docs/audit/kit-report-history.jsonl`.

Une empreinte déjà classée `normal`, `resolved` ou `duplicate` n'est pas renvoyée. Les corrections connues peuvent être appliquées automatiquement par le correcteur central sur une branche isolée. Les cas inconnus restent en revue et ne modifient jamais `main` directement.

## Mise à jour du kit

Le kit vérifie sa version au démarrage et utilise le registre partagé. Une mise à jour détectée pendant un work item suspend le travail produit, sauvegarde le runtime, met à jour le kit par son propre GitFlow, vérifie `dev`, puis reprend la prochaine action.

L'updater est désactivé par défaut avec `--updates off`. Les modes `dispatch` et `pr` nécessitent une configuration explicite et la validation de la garde d'usage hébergé. Aucun paiement ni workflow hébergé supplémentaire n'est activé sans autorisation.

## Documentation et références

- [Installation](docs/INSTALLATION.md)
- [Fonctionnalités implémentées](docs/IMPLEMENTED-FEATURES.md)
- [Contribution et GitFlow](CONTRIBUTING.md)
- [Sécurité](SECURITY.md)
- [Versionnement](VERSIONING.md)
- [Changelog](CHANGELOG.md)
- [Historique complet](VERSION-HISTORY.md)
- [README Codex](starter-kit-codex/README.md)
- [README Claude Code](starter-kit-claude/README.md)

Toute modification du kit doit mettre à jour la documentation concernée, les tests, le changelog et le versionnement dans le même work item.

## Clôture automatique du runtime

Avant de rendre la main, le garde canonise les statuts descriptifs uniquement si le Goal natif est terminé, que la livraison et la PR sont vérifiées, que la CI est réussie, que la branche distante est relue et qu'aucune case ne reste ouverte. Il ferme alors automatiquement l'action suivante et marque la session terminée. Si une preuve ou une case manque, il conserve l'état courant et le garde indique le contrôle restant.

## Programme de validation V3

Le chantier V3 est en cours de cadrage et de mesure. La baseline de migration V2.1.24, ses scénarios locaux et les limites des parcours Codex mesurés sont consignés dans [docs/v3/V3-002-V2-BASELINE.md](docs/v3/V3-002-V2-BASELINE.md). Ces observations ne constituent ni un benchmark V2/V3 stabilisé ni une release V3.
La validation native Codex et Claude Code est documentée avec ses preuves et limites dans [docs/v3/V3-004-NATIVE-INTEGRATION-POC.md](docs/v3/V3-004-NATIVE-INTEGRATION-POC.md). Aucune session Claude authentifiée n’est présentée comme vérifiée ni requise pour poursuivre le projet.
