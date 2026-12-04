# Kit d'orchestration Codex portable

La version 2.0 inclut le runtime canonique, la migration shared et les contrôles de release multi-plateforme.

![Version du kit](https://img.shields.io/badge/version-2.1.10-blue.svg)

Les gestionnaires sélectionnables (local, Trello ou GitHub Projects) suivent la politique commune dans `starter-kit-codex/.codex/policies/PROJECT-TRACKER-VISUAL-SYSTEM.md`.

Le hook `SessionStart` initialise `AGENTIC_TOOLS_HOME` et vérifie uniquement les outils de portée `session`. Un outil manquant déclenche une demande de consentement avant installation. Les outils de portée `task` ne sont contrôlés qu au moment où le projet ou la tâche en a besoin.

Lorsqu'une décision utilisateur est indispensable, le Coordinateur émet un questionnaire unique en état `waiting-for-user` et reprend après la réponse sans répéter le blocage.

Les outils manquants sont recherchés dans le registre partagé puis proposés dans un questionnaire avant toute installation.

Python 3.11 ou plus récent est requis pour les scripts TOML. Si aucun interpréteur compatible n’est disponible, le bootstrap demande l’accord, puis installe uv et Python 3.12 dans `AGENTIC_TOOLS_HOME/python`; l’installation n’est jamais silencieuse. Les scripts d’initialisation vérifient ce prérequis avant de modifier le projet.

La version 2.1.10 borne à 30 secondes la synchronisation distante au démarrage, l’isole dans son groupe de processus et arrête ses sous-processus avant le fallback local tracé. La CI exécute toute la suite des contrats shell Codex et Claude. La version 2.1.9 corrige le registre d’outils, le consentement avant installation et le provisionnement partagé de Python.

Les rapports spécialistes sont maintenant contrôlés par le hook de fin.

Avant toute modification, le kit diagnostique `.git/index.lock`, récupère uniquement un verrou orphelin et bloque sans suppression lorsqu’un processus le détient.

Les outils uv sont installés dans `AGENTIC_TOOLS_HOME/python/uv` et leurs exécutables dans `AGENTIC_TOOLS_HOME/python/bin`.

Ce kit installe une gouvernance projet pour Codex. Il ne construit rien tant que le cahier des charges n'a pas été fourni et formalisé.

En mode shared, la porte de session relit la racine Git du projet appelant et répare automatiquement le marqueur de version de `AGENTS.md` avant la validation.

Si `.workspace.toml` est absent lors d'une nouvelle session, le synchroniseur shared l'initialise automatiquement dans la racine Git du projet, sans remplacer les fichiers de contexte locaux.

Cette réparation intervient avant le garde pretool, y compris lors d'une reprise bloquée.

Les liens symboliques `AGENTS.md` obsolètes sont repointés vers le registre partagé courant.

Le validateur traite ce repointage avant toute vérification de contrat.

La cible partagée est résolue depuis la racine de la version active du kit.

`AGENTS.md` reste toujours un fichier local au projet.

Les réponses aux questionnaires sont consommées par `resolve-user-input.sh` avant toute clôture.

Le résolveur est installé avec ses permissions exécutables.

L'inventaire transversal des fonctionnalités, hooks, preuves, limites et scénarios de tests est disponible dans [docs/IMPLEMENTED-FEATURES.md](../docs/IMPLEMENTED-FEATURES.md).

Une conception incomplète ou un blocage récupérable déclenche automatiquement la reprise du Goal avec les agents requis et une prochaine action observable. Le Coordinateur ne demande pas un nouveau message « continue » lorsqu'une action autonome reste possible.

Un audit indépendant en `REWORK` déclenche la correction attribuée et sa nouvelle relecture dans le même Goal.

Les blocages locaux, outils, tests, preuves ou synchronisations récupérables sont traités automatiquement avant toute réponse.

Un échec de contrôle ou un écart documentaire corrigeable déclenche correction, nouvelle validation et nouvelle relecture.

Une preuve documentaire manquante est recherchée ou déléguée avant toute escalade.

Les fichiers locaux d'onboarding sont créés avant la validation structurelle de première installation.

Les gates d'audit et de livraison ouverts déclenchent la suite des actions autonomes jusqu'à leur preuve, sans blocage prématuré.

Tout rebuild vérifie que le checkout correspond au dernier commit de `origin/dev` ou `origin/main`, puis compare le SHA de l'image et du conteneur avec ce commit via `verify-build-freshness.sh`.

Un rebuild sans cible explicite `dev` ou `main` est refusé, comme tout rebuild lancé depuis une branche de fonctionnalité.

## Prérequis

- Codex est installé et ouvert sur le dossier du projet.
- Le projet possède une racine dédiée. Un dépôt Git est recommandé, mais l'initialisation fonctionne avant `git init`.
- Le cahier des charges est prêt ou peut être envoyé dans le chat au premier échange.

## Installation pas à pas

L'installation officielle est exclusivement `shared`. Ne copiez pas manuellement `AGENTS.md` ou `.codex`. Utilisez le guide commun [docs/INSTALLATION.md](../docs/INSTALLATION.md) et l'installateur racine :

```bash
bash install.sh --kit codex --mode shared --target "/chemin/absolu/vers/mon-projet" --updates off
```

Ajouter `--langfuse local` pour préparer une instance Docker locale ou `--langfuse vps --langfuse-url "https://..."` pour une instance VPS. En mode interactif, l'installateur propose ces choix.
Pour un projet déjà installé, utiliser `.codex/scripts/configure-langfuse.sh --mode local`, `.codex/scripts/configure-langfuse.sh --mode vps --url "https://..."` ou `--mode off`, sans réinitialiser le projet.

Les anciennes commandes `cp` ne sont pas une méthode d'installation supportée.

1. Ouvrir un terminal dans le nouveau projet.

2. Définir le chemin du kit source :

```bash
KIT_SOURCE="/chemin/vers/agentic-starter-kits/starter-kit-codex"
```

3. Lancer l'initialisation non destructive depuis le projet installé :

```bash
bash .codex/scripts/init-project.sh
```

Cette commande crée `project-profile.toml` s'il est absent et génère un inventaire des fichiers détectés. Elle ne modifie pas le code du produit.

L'initialisation valide aussi le contrat agentic complet avec `validate-agentic-contract.sh`. Elle bloque si le point d'entrée, l'état runtime, les politiques de coordination, les garde-fous de continuité ou les preuves de délégation sont absents ou incomplets. Ce contrôle est rejouable avant chaque Goal.

Le fichier `.codex/hooks.json` active les hooks de cycle de vie Codex. Ils rechargent le contexte à chaque session, bloquent les outils d'écriture avant initialisation du Goal, enregistrent les sous-agents et relancent automatiquement le travail lorsqu'une clôture n'est pas prouvée. Les hooks doivent être approuvés par Codex avant leur première exécution.

5. Ouvrir Codex à la racine du projet. Envoyer une demande projet normale, par exemple :

```text
Je veux construire une application de réservation pour des associations locales.
```

6. Codex doit répondre uniquement par une demande de cahier des charges. Envoyer alors le cahier dans le chat. Il peut être rédigé naturellement, mais doit préciser le besoin, les utilisateurs, le périmètre, les contraintes, les critères de réussite et le hors périmètre.

7. Après acceptation, Codex remplit `.codex/PROJECT-BRIEF.md`, applique le Skill `project-onboarding` et complète `.codex/project-profile.toml` avec les technologies réellement présentes ou validées.

8. Vérifier que le projet est prêt :

```bash
bash .codex/scripts/preflight.sh
```

`Preflight OK` confirme que le cahier est accepté, que le profil est complet et que les contrôles structurels du kit passent.

## Facturation externe

Les scripts d’initialisation parcourent les noms des variables exportées et détectent les familles courantes de credentials API, jetons d’accès et configurations d’authentification cloud. La présence d’un nom correspondant suffit, même si sa valeur est vide; le script ne déréférence ni n’affiche les valeurs. Un credential détecté bloque l’initialisation sauf si `AGENTIC_EXTERNAL_BILLING_APPROVED=1` est défini explicitement; cet opt-in désactive entièrement ce contrôle pour cette exécution. La détection s’appuie sur les noms conventionnels et ne peut pas repérer une valeur placée sous un nom arbitraire; ses motifs larges peuvent aussi bloquer une configuration non facturable. Les tests utilisent uniquement des fixtures synthétiques. Le hook PermissionRequest laisse passer la simple mention d’un nom de credential dans une commande locale; il refuse les clients curl, wget, http et httpie vers les endpoints OpenAI et Anthropic couverts, les commandes de push détectées vers les branches protégées et les commandes destructives. Ce filtre textuel ne garantit pas l’innocuité d’un script arbitraire ou obfusqué.

## Utilisation quotidienne

Après l'onboarding, décrire une tâche avec son résultat attendu et ses critères d'acceptation. Le Coordinateur attribue ensuite les rôles, demande des preuves et impose l'audit avant clôture.

Tout audit suit le [protocole exhaustif](../docs/policies/EXHAUSTIVE-AUDIT-PROTOCOL.md). Une conclusion exige une matrice complète, les spécialistes réellement appelés, les tests négatifs, la recherche de contradictions et une relecture indépendante après correction.

Pour ne pas déclencher la porte projet dans une conversation générale, commencer le message par :

```text
Mode général : explique-moi la différence entre REST et GraphQL.
```

Pour entretenir le kit sans démarrer le produit :

```text
Mode maintenance : vérifie les Skills du kit.
```

## Arborescence importée

```text
AGENTS.md                         Instructions permanentes chargées par Codex
.codex/agents/                    Profils des 16 agents, dont six du noyau
.codex/skills/                    Procédures réutilisables
.codex/project-profile.toml       Technologies et commandes du projet
.codex/PROJECT-BRIEF.md           Cahier des charges formalisé après réception
.codex/policies/                  Qualité, Gitflow, incidents et validation
.codex/scripts/                   Initialisation et contrôles
.codex/work-items/                Tâches suivies et archives
.codex/decisions/                 Décisions traçables
.codex/metrics/                   Mesures coût et qualité
.codex/reports/                   Rapports d'audit et de livraison
```

Les dossiers initialement vides contiennent un `.gitkeep`, afin qu'ils restent présents dans Git après import ou clonage.

## À ne pas faire

- Ne pas importer le kit Claude dans le même projet.
- Ne pas modifier `PROJECT-BRIEF.md` pour simuler son acceptation sans cahier réel.
- Ne pas lancer le preflight avant l'onboarding en attendant un succès : son blocage est intentionnel.
- Ne pas copier une CI générique sans adapter les commandes à `project-profile.toml`.

## Validation avant GitHub

`init-project.sh` installe un hook Git pre-push lorsque le projet est un dépôt. Avant chaque push, le rôle responsable exécute :

```bash
bash .codex/scripts/verify-before-push.sh
```

Le contrôle lance le preflight, le socle cybersécurité et les commandes configurées dans `project-profile.toml`. Pour un projet frontend ou backend, les commandes `lint` et `test` sont obligatoires. Un échec bloque le push. Ne jamais utiliser `--no-verify`.

Après l’onboarding, générer si nécessaire le workflow GitHub Actions du projet :

```bash
bash .codex/scripts/generate-github-ci.sh
```

La génération des runners GitHub hébergés est conditionnée par la visibilité déclarée dans `[delivery].github_repository_visibility`. Une visibilité `public` explicitement confirmée par le propriétaire suffit; `private` ou `unknown` exige `github_actions_private_billing_approved = true` et une référence de limite vérifiée dans `github_actions_usage_limit_evidence`. L’approbation vaut `false` et la preuve est vide par défaut; les clés absentes d’un ancien profil prennent les mêmes valeurs prudentes. Ces champs sont des attestations locales, non des vérifications en direct. `github_actions_max_minutes_per_run` (1 à 360, défaut 30) borne un job sans plafonner le cumul mensuel. Le workflow généré accorde uniquement `contents: read` et utilise une concurrence par workflow et référence avec annulation des exécutions obsolètes. Si la garde échoue, le générateur ne crée aucun workflow; il ne configure pas de runner auto-hébergé. Voir les politiques CI/CD et zéro dépense avant génération.

## Compatibilité machine

macOS et Linux : utiliser Bash avec Git. Le bootstrap partagé détecte Python 3.11+ ou propose son installation après accord.

Windows : installer Git for Windows et utiliser Git Bash. Le bootstrap partagé détecte Python 3.11+ ou propose son installation après accord. PowerShell peut utiliser le wrapper suivant :

```powershell
.\.codex\scripts\run.ps1 preflight
```

Les commandes disponibles dans le wrapper sont `init-project`, `preflight`, `verify-before-push`, `run-project-checks`, `generate-github-ci`, `show-project-context` et `doctor`.

## Conception obligatoire

Après le cahier accepté et avant toute implémentation, le Coordinateur exécute :

```bash
bash .codex/scripts/initialize-project-design.sh
```

Le Concepteur complète ensuite `docs/` avec vision, user stories, parcours, architecture, diagrammes, données, contrats, sécurité, roadmap et décisions. Tout document non applicable contient une justification. Chaque work item met à jour les documents touchés et l’Auditeur bloque une livraison si le code diverge de la conception.

## Délégation obligatoire des Goals

Chaque Goal déclare les rôles spécialistes requis et leurs identifiants réels avant la première action. Le Coordinateur ne travaille pas seul lorsqu’un spécialiste est disponible. Le mode séquentiel exige une preuve explicite d’indisponibilité.

Le bootstrap shared conserve le lien symbolique `AGENTS.md`; l’updater `.github/workflows/update-workspace-kit.yml` est absent par défaut et créé uniquement après demande explicite et validation de la garde de facturation.

## Gitflow obligatoire

Chaque feature, correctif ou tâche documentaire se fait sur une branche dédiée. Les agents ne committent ni ne poussent directement vers `main`, `master` ou la branche d’intégration. Les commits sont atomiques, limités par défaut à 75 fichiers et 1200 lignes, et ne mélangent jamais plusieurs features. `verify-before-push.sh` bloque les écarts.

Si une demande de livraison arrive alors que le checkout est sur une branche protégée, le refus est routé automatiquement vers une branche dédiée puis une PR vers `dev` ou `develop`. Ce contrôle ne doit pas interrompre le Goal ni demander une confirmation supplémentaire.

Après vérification de `dev`, le Coordinateur prépare l’unique PR de promotion vers `main`, mais sa création ou sa fusion exige toujours une demande humaine explicite.


## Dossier de conception de niveau CDA

Le générateur de conception produit des documents structurés, mais aucun marqueur `[[A_COMPLETER]]` ne peut rester avant le preflight. Après le cahier accepté, le Concepteur transforme chaque modèle en dossier complet : contexte, objectifs mesurables, acteurs, user stories et critères, règles métier, scénarios d’erreur, parcours, diagrammes Mermaid, architecture, données, contrats, sécurité, roadmap, stratégie de validation, rollback et décisions. Un simple squelette ne valide pas le projet.


Le journal qualité partagé est `docs/quality/quality-journal.md`. Il est alimenté par tous les audits et toutes les corrections. Une anomalie possède un identifiant stable, une preuve, un propriétaire, une correction et une vérification indépendante.

## Choix du gestionnaire de suivi

Après acceptation du cahier des charges, choisir un seul mode dans `[tracking].mode` : `local` (recommandé par défaut), `github` ou `trello`. Le mode local conserve les work items dans le dépôt sans intégration externe. GitHub Projects organise des Issues, dont les tâches restent dans le corps Markdown; les champs disponibles dépendent du Project. Trello organise les cartes et checklists lorsqu’il est explicitement choisi.

Le profil active uniquement le service distant sélectionné. Si l’intégration n’est pas disponible, le suivi reste local avec `pending_activation`; aucune synchronisation distante n’est déclarée sans relecture. Les statuts de travail communs sont `Todo`, `In Progress` et `Done`; le blocage et la revue sont des étiquettes ou métadonnées, pas des colonnes supplémentaires. Dans Trello, les membres assignés et la phase MVP/Post-MVP se suivent sur la carte; ils ne créent pas de colonnes.

## Documentation d’installation

Le tutoriel unique et complet se trouve dans [INSTALLATION.md](../INSTALLATION.md). Il décrit toute la procédure, depuis la copie du kit jusqu’à la première livraison.

## Agents Codex

Le kit Codex comprend 16 agents : six agents du noyau et dix spécialistes optionnels activables selon le profil, le risque et les besoins du projet.

| Fichier | Rôle | Responsabilité |
| --- | --- | --- |
| `.codex/agents/coordinateur.toml` | Coordinateur | plan, dépendances, budget, modèles, orchestration et clôture |
| `.codex/agents/concepteur.toml` | Concepteur | conception CDA, contrats, architecture et décisions |
| `.codex/agents/frontend.toml` | Frontend | interface, accessibilité, tests client et preuves visuelles |
| `.codex/agents/backend.toml` | Backend | API, données, logique métier, tests et observabilité |
| `.codex/agents/cybersecurite.toml` | Cybersécurité | menaces, vulnérabilités, contrôles et blocage critique |
| `.codex/agents/auditeur.toml` | Auditeur | vérification indépendante, preuves, régressions et décision |

Les spécialistes optionnels sont activés dans `[agents]` de `.codex/project-profile.toml` : `produit`, `qa`, `devops`, `performance`, `ux_research`, `accessibilite`, `seo`, `data`, `documentation`, `release`, `conformite` et `juriste`. Le Coordinateur les active selon les besoins détectés, le risque et le budget.

Le hook de fin distingue un événement générique du Goal d’un spécialiste identifié. Une référence orpheline ne bloque donc pas en boucle, mais un spécialiste réel sans rapport vérifiable reste bloqué.

Dans le dépôt source du kit, `scripts/check-kit-reports.sh` est lu par `SessionStart`. Il classe les issues `kit-report` en `BLOQUANT` ou `NORMAL` et impose le traitement prioritaire des blocages ; ce contrôle ne s’active pas dans les projets consommateurs.

Dans un projet consommateur, `scripts/report-kit-blocker.sh` est appelé par la garde de réponse pour les états bloqués. Il ne transmet que la gravité, la version du kit, un résumé court et une preuve filtrée, conserve les rapports hors ligne dans `.kit-reports/outbox/` et ignore les doublons grâce à une empreinte stable.

Le correcteur central conserve l’historique dans `docs/audit/kit-report-history.jsonl`. Il doit appeler `scripts/record-kit-report.sh` après chaque traitement pour classer l’empreinte en `bloquant`, `normal`, `resolved` ou `duplicate`. Les blocages prévus par le contrat du kit sont classés `normal` et ne doivent pas interrompre la maintenance.

Un projet consommateur recherche l’empreinte dans toutes les issues `kit-report`, pas uniquement les issues ouvertes. Un problème déjà classé `normal`, `resolved` ou `duplicate` n’est donc plus reporté.

Avant l’envoi, `auto-remediate-kit-report.sh` tente une correction locale connue, valide le runtime et le rapport indique le résultat de cette correction. Les problèmes inconnus restent signalés sans modification automatique.

Le dépôt central peut exécuter `scripts/auto-correct-kit-report.sh --report <fichier> --apply`. Le correcteur n’emploie que des playbooks connus, travaille sur une branche isolée, exécute les tests et produit un statut de correction. Les cas inconnus restent en revue et ne modifient jamais `main`.

| Identifiant | Fichier | Livrable principal |
| --- | --- | --- |
| `produit` | `.codex/agents/produit.toml` | Priorités, valeur métier et critères fonctionnels. |
| `qa` | `.codex/agents/qa.toml` | Stratégie de tests, couverture et régression. |
| `devops` | `.codex/agents/devops.toml` | CI/CD, environnements, observabilité et rollback. |
| `performance` | `.codex/agents/performance.toml` | Baseline, mesures et budget de performance. |
| `ux_research` | `.codex/agents/ux_research.toml` | Hypothèses utilisateur, parcours et validation. |
| `accessibilite` | `.codex/agents/accessibilite.toml` | Contrôles WCAG, clavier et lecteurs d’écran. |
| `data` | `.codex/agents/data.toml` | Modèle, qualité des données et migrations. |
| `documentation` | `.codex/agents/documentation.toml` | Documentation utilisateur, API et exploitation. |
| `release` | `.codex/agents/release.toml` | Version, changelog, migration et notes de livraison. |
| `conformite` | `.codex/agents/conformite.toml` | Exigences RGPD, licences et preuves de conformité. |
| `juriste` | `.codex/agents/juriste.toml` | Recherche juridique sourcée et décision humaine attendue. |

Le Coordinateur ne les appelle pas tous systématiquement. Il lit `.codex/SPECIALIST-AGENTS.md`, vérifie la condition d’activation, inscrit la justification dans le work item et exige le livrable correspondant.

Une CI en cours ne clôture jamais le work item. Le Coordinateur attend les résultats, traite les erreurs, corrige les lints et les dettes historiques du périmètre par lots, puis relance les contrôles jusqu’à la Definition of Done.

Le kit est actuellement en version `2.1.4`. Toute modification du kit doit mettre à jour ce README, le changelog et la version selon `VERSIONING.md`.

Le contrat central `.codex/policies/CORE-EXECUTION-CONTRACT.md` impose un registre d obligations, huit portes de validation et une reprise persistante. Une tâche ne peut être clôturée tant qu une obligation applicable ne possède pas de preuve.

Chaque nouveau work item reçoit `obligations.tsv`. `bash .codex/scripts/validate-obligations.sh --require-active` vérifie les huit portes et `verify-before-push.sh` bloque automatiquement une livraison incomplète.

## Gouvernance complète disponible

Le flux d'initialisation ouvre automatiquement la PR vers `dev` ou `develop` dès que la branche et les contrôles sont prêts. Il ne demande pas une confirmation supplémentaire pour une étape déjà autorisée.

Le fichier `.codex/SPECIALIST-AGENTS.md` définit les conditions d’activation, les livrables et l’ordre de contrôle des dix spécialistes. Le Coordinateur lit ce fichier avant toute délégation, consulte `[agents]` dans le profil et justifie chaque activation dans le work item.

Le kit comprend aussi `RUNTIME-STATE.md`, `scripts/checkpoint.sh` et `scripts/guard-before-response.sh` pour reprendre une session et empêcher une conclusion prématurée, `scripts/cost-tracker.sh` pour aider le Coordinateur à réduire les coûts, et le mode Trello `time-gated` pour suspendre uniquement une carte dépendante d’une échéance. Pour les tâches longues, `policies/SESSION-CONTINUITY-POLICY.md` décrit l'usage d'un objectif persistant natif lorsqu'il existe. Les flux indépendants continuent.

Toute évolution doit mettre à jour ce README, `CHANGELOG.md`, la version SemVer, le titre et la description de la Pull Request. Une livraison sans documentation correspondante est refusée.

## Skills Codex

Les Skills sont des procédures distinctes et réutilisables dans `.codex/skills/`. Les Skills d’entrée, onboarding, conception, coordination, planification Trello, implémentation, audit qualité, audit sécurité, journal qualité, livraison et optimisation coût sont disponibles. Le Coordinateur choisit le Skill adapté et fournit le contexte minimal nécessaire.

Codex reste l’orchestrateur unique. Les agents spécialisés ne se délèguent pas entre eux sans décision du Coordinateur.

## Optimisation pilotée par le Coordinateur

Le script `.codex/scripts/cost-tracker.sh` conserve les appels dans `.codex/metrics/usage.jsonl` et produit un résumé exploitable :

```bash
bash .codex/scripts/cost-tracker.sh report
```

Le Coordinateur utilise ces données pour réduire le contexte, supprimer les relances, regrouper les tâches et router chaque demande vers Luna, Terra ou Sol selon le risque. Les prix sont optionnels dans le profil et aucune estimation monétaire n’est inventée.

Après une instruction « fais tout », le Coordinateur poursuit jusqu’à la Definition of Done sans demander « Continue ». Il corrige les erreurs récupérables, vérifie les résultats et ne sollicite l’utilisateur que pour une décision sensible ou irréversible.

## Synchronisation automatique

Le préflight distingue les simulations des preuves externes. Utiliser `CONNECTOR_EVIDENCE_FILE=/chemin/evidence.json bash scripts/test-integration-preflight.sh --require-real` pour refuser toute campagne où GitHub, Trello, les agents ou le navigateur n'ont pas fourni une preuve réelle anonymisée avec relecture distante.

L’initialisation propose par défaut le déclenchement manuel (`workflow_dispatch`); en mode non interactif `ask`, le choix est `dispatch` et en mode interactif oui choisit `pr`, non choisit `off`. La garde de facturation s’applique à tout updater hébergé, même manuel, car une exécution peut consommer du quota facturable : visibilité `public` confirmée par le propriétaire, ou pour `private`/`unknown`, `github_actions_private_billing_approved = true` et `github_actions_usage_limit_evidence` non vide et non placeholder. Les attestations sont locales et non vérifiées via API. Si la garde échoue, aucun nouveau workflow updater n’est installé. Après validation, `dispatch` reste manuel et seul `--updates pr` active le calendrier; `--updates off` ne crée aucun nouvel updater mais n’en désactive pas un préexistant. Les workflows existants sont conservés et ne sont jamais migrés ou écrasés; un workflow personnalisé ou un mode discordant fait échouer l’opération avant mutation et demande une revue manuelle. L’installateur `./install.sh` conserve `off` par défaut. Le script `.codex/scripts/update-starter-kit.sh` permet aussi une mise à jour manuelle avec un remote, une référence et une branche.

## Qualité documentaire premium

Le synchroniseur partagé met à jour le registre central et conserve les données projet protégées.

Utilisez `documentation-authoring` pour rédiger et `documentation-audit` pour relire. Le contrôle `bash .codex/scripts/validate-documentation.sh` vérifie les métadonnées, les dates et les marqueurs incomplets avant la livraison.
La version du kit évolue uniquement lorsqu’un changement consommé par un projet importateur le justifie. Après promotion sur `main`, le workflow de release crée automatiquement le tag SemVer et la GitHub Release correspondante.
L’installateur vérifie que le workflow de mise à jour est suivi par Git avant la première publication.
Le Coordinateur applique une politique universelle de routage pour toute demande nouvelle, corrective ou hors cahier des charges.

La validation navigateur est obligatoire pour les changements frontend et doit être documentée dans le work item.

Le gestionnaire de suivi configuré est utilisé. Après chaque écriture distante et aux checkpoints importants (fin de lot, blocage ou reprise, livraison, PR, CI, fusion), relire les champs concernés. Regrouper les mises à jour liées à un même checkpoint et éviter les synchronisations après chaque micro-événement local.

Le Coordinateur distingue désormais les tâches terminées, les sous-tâches en attente d’autorisation et les blocages réels.

Une carte ne passe dans `Done` qu’après validation complète, y compris juridique ou externe si elle est requise.

Les descriptions Trello utilisent de vrais retours à la ligne et sont relues après synchronisation.

Une fusion de Pull Request est un checkpoint et non une fin de carte. Le Coordinateur reprend automatiquement la prochaine étape ouverte.

Le workflow récupère le script officiel à l’exécution et ne dépend plus d’un script ignoré dans `.codex/`.

L’installateur utilise exclusivement le mode `shared`. Il installe le socle universel une seule fois dans `AGENTIC_KIT_HOME` et conserve dans chaque projet uniquement les liens et le contexte local.

Une mise à jour détectée en cours de work item déclenche la suspension obligatoire. Le Coordinateur sauvegarde l’état, livre la mise à jour par PR vers `dev`, vérifie `dev`, puis exécute `resume-kit-update.sh` et reprend `next_action`.

Dans une conversation existante, utiliser `Mode initialisation :` pour relancer de façon fiable la porte obligatoire du cahier des charges.

Envoyer cette commande seule depuis la racine du projet. Codex recharge alors les instructions et l'état du kit, vérifie le cahier des charges et n'autorise aucune analyse technique, aucun work item ni aucune modification produit avant sa réception et son acceptation. La procédure détaillée est documentée dans le guide d'installation du dépôt principal.
La procédure de synchronisation vérifie désormais les fichiers obligatoires et la cohérence de version du kit installé.
L initialisation demande explicitement la revue et l approbation des hooks avant toute action produit.

## Récupération des outils et du navigateur

Le Coordinateur recherche d'abord le registre shared, le `PATH`, les environnements du projet, les binaires de l'IDE et les intégrations exposées. Pour un navigateur, il répare la session existante, puis utilise un connecteur, une CLI ou API authentifiée, ou un contrôle local. Après deux échecs identiques, il change de voie, isole uniquement la tâche dépendante et poursuit les tâches indépendantes.

## Mise à jour du kit

Le script de réconciliation utilise la racine Git du projet pour préserver le registre shared.

Le bootstrap de session écrit ses marqueurs dans le projet appelant.

La racine Git est résolue sans concaténation de sortie shell.
Les gardes shared relisent le runtime local du projet et non le registre du kit.

Le hook autorise le résolveur de réponse même lorsque les autres outils sont suspendus.

La validation avant push refuse tout fichier interne staged dans un projet consommateur.

En cas de commande prématurée, le hook indique l identifiant pending et la commande de réconciliation.
