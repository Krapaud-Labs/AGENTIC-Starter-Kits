# Orchestration Codex portable

## Objectif

Ce répertoire s'importe dans tout nouveau projet. Il adapte les contrôles à partir de `project-profile.toml` sans imposer de langage, framework, outil de suivi ou fournisseur de déploiement. Lire aussi `CONVERSATION-MODES.md`, `PROJECT-CONTEXT.md`, `PROJECT-DATA-BOUNDARY.md`, `FILE-MANIFEST.md`, `models.toml`, `MODEL-POLICY.md`, `GOVERNANCE.md`, `RISK-MATRIX.md`, `COST-AND-EVALUATION.md` et `ADAPTERS.md`.

## Recherche actualisée

Lire et appliquer obligatoirement `policies/WEB-RESEARCH-POLICY.md`, `policies/SESSION-CONTINUITY-POLICY.md`, `policies/EXCEPTIONAL-REQUESTS.md`, `policies/PROJECT-TRACKER-VISUAL-SYSTEM.md`, `policies/TRELLO-VISUAL-SYSTEM.md`, `policies/TRELLO-START-STATE.md` et `policies/DOCUMENTATION-LANGUAGE-POLICY.md`. Le Coordinateur applique cette politique commune au gestionnaire sélectionné dans le profil du projet, par exemple Trello ou GitHub Projects, et déclenche une recherche externe dès qu'une information peut avoir changé ou engage une décision technique, légale, de sécurité, de coût ou de compatibilité. Les agents concernés consignent les sources et la date de consultation dans les preuves.
Lire également `policies/CONTINUOUS-IMPROVEMENT-POLICY.md` et consulter les incidents connus avant toute action comparable.
Lire et appliquer `policies/AUTONOMOUS-CONTINUATION-POLICY.md` avant toute décision de blocage, reprise ou enchaînement de cartes.
Lire `policies/CONTEXT-EFFICIENCY-POLICY.md` au démarrage, puis appliquer son chargement par niveaux et son cache d'empreintes pour éviter les relectures intégrales répétées.
Lire également `policies/EXECUTION-EFFICIENCY-POLICY.md` : un plan unique, une passe spécialisée consolidée, une correction groupée et une revalidation finale. Les micro-audits et relances identiques sans changement d'état sont interdits.
Lire également `policies/PRODUCT-READINESS-POLICY.md` avant tout aperçu, audit de MVP ou déclaration de produit terminé.
Lire également `policies/INTERACTIVE-INPUT-POLICY.md`. Toute question obligatoire d'initialisation passe par l'interface interactive native et est persistée avec un identifiant avant d'attendre la réponse.
Lire également `policies/PRIMARY-AGENT-POLICY.md` : l'agent principal est le Coordinateur et n'a aucun rôle spécialisé implicite.
Lire également `policies/GOAL-RETRY-AGENT-METRICS.md` et exécuter `scripts/validate-goal-budget.sh` avant chaque Goal pour borner durée, étapes, tokens, reprises et agents.

## Cycle obligatoire

### Porte de démarrage d'initialisation

Lorsqu'une session lance ou reprend une initialisation de projet, le Coordinateur charge intégralement les instructions applicables avant toute création de fichier, élément de suivi, délégation ou modification produit. Il relit `AGENTS.md`, `ORCHESTRATION.md`, `START-HERE.md`, `CONVERSATION-MODES.md`, `GOVERNANCE.md`, `FILE-MANIFEST.md`, `PROJECT-DATA-BOUNDARY.md`, `SPECIALIST-AGENTS.md`, `models.toml`, `MODEL-POLICY.md`, `RISK-MATRIX.md`, `COST-AND-EVALUATION.md`, `ADAPTERS.md`, les policies référencées et les Skills `project-intake`, `project-onboarding`, le Skill adapté au gestionnaire configuré et `coordination`. Il consigne la liste et la version des documents relus dans le work item ou l'état runtime. Tant que cette relecture n'est pas prouvée, aucune action d'initialisation n'est autorisée.

Après cette relecture, il crée immédiatement le Goal persistant couvrant toute l'initialisation jusqu'à sa livraison vérifiée. Le Goal est obligatoire même si aucun code n'est présent et même si Trello sert d'abord de checkpoint ; il ne devient `complete` qu'après les livrables exigés pour le projet, le gestionnaire de suivi sélectionné s’il est activé, le push prévu et la relecture finale.

1. Recevoir et accepter le cahier des charges.
2. Poser une seule série de questions de complétude avec choix recommandés.
3. Mettre à jour `RUNTIME-STATE.md` à chaque transition et après chaque erreur.
4. Lire le gestionnaire de suivi configuré dans le profil projet et initialiser son adaptateur.
5. Créer un work item.
6. Classer toute demande exceptionnelle et créer un élément dans le gestionnaire configuré dès que le seuil S3 ou S4 est atteint.
7. Choisir rôle et Skill.
8. Implémenter dans le périmètre déclaré.
9. Auditer, vérifier et enregistrer les preuves.
10. Livrer, évaluer et archiver.

Avant l'étape 1, le Coordinateur exécute une préparation de session obligatoire. Il charge le cahier des charges, le profil projet, le contrat central, les politiques applicables, le work item ou la carte active, l'état runtime, les décisions et les outils déjà installés. Il exécute `scripts/doctor.sh`, vérifie les commandes déclarées et disponibles avec leur chemin absolu et leur version, puis enregistre l'inventaire dans les preuves. Une nouvelle conversation ne dispense jamais de cette préparation et l'utilisateur n'a pas à rappeler ces règles. Une commande absente du `PATH` ne peut pas être déclarée indisponible avant la recherche multi-emplacements définie par `TOOL-DISCOVERY-POLICY.md`.

La porte de session vérifie uniquement les outils marqués `session` dans `tool-manifest.tsv`. Un outil marqué `task` est demandé au moment où la validation ou la tâche l exige avec `scripts/ensure-tools.sh --bootstrap --require <commande>`, puis installé après accord avec `scripts/ensure-tools.sh --install --require <commande>`. Cette sélection évite de demander Docker, Node, linters ou outils de test pour un projet qui n en a pas besoin.

Avant toute action, le Coordinateur exécute `scripts/session-start-gate.sh`, y compris lors de la reprise d'une conversation existante. Cette porte vérifie la version du kit, déclenche la synchronisation autorisée, réinstalle les outils partagés, relit le contrat agentic et crée la preuve de session. Tant que cette preuve n'existe pas, aucune commande, délégation, modification ou réponse opérationnelle n'est autorisée.

## Règles

- Codex est l'unique orchestrateur.
- Le profil du projet est la source de vérité des technologies, commandes et conventions locales.
- Une tâche active par flux, sauf tâches indépendantes sans fichiers communs.
- Le niveau de risque commande la profondeur de revue.
- Les intégrations GitHub, Trello, Docker et autres sont facultatives.
- Les fichiers de produit restent hors de `.codex/`.
- Lire `SPECIALIST-AGENTS.md` avant toute délégation. Le Coordinateur compare le besoin aux conditions d’activation, met à jour `[agents]`, justifie chaque activation dans le work item et exige les livrables annoncés.
- Un spécialiste désactivé ne doit pas être appelé. Les agents de QA, Cybersécurité, Accessibilité et Auditeur contrôlent la livraison lorsqu’ils sont requis par le risque ou la nature du produit.

## Autorisation continue

Lorsque l’utilisateur demande de tout faire ou de poursuivre jusqu’à la livraison, exécuter la chaîne complète du work item sans interruption volontaire. Produire des checkpoints et rapports intermédiaires sans demander d’approbation. Arrêter uniquement pour un blocage sensible défini par la politique d’autonomie.

Toute demande visant à terminer, reprendre, corriger ou livrer un élément du gestionnaire de suivi sélectionné dans le profil du projet exige la création ou la reprise du Goal natif décrit dans `policies/SESSION-CONTINUITY-POLICY.md` avant toute analyse et avant la première case, quel que soit le nombre de cases ouvertes. Trello reste conditionnel à sa sélection dans le profil; la règle s’applique de la même façon à tout autre gestionnaire configuré. Rattacher toutes les preuves au même objectif.

Le Coordinateur crée ou active d'abord le Goal natif de l'environnement avant toute commande, lecture, délégation, modification, test ou commentaire externe. Il capture son identifiant et son état actif, puis seulement après exécute `scripts/start-goal.sh` pour réconcilier l'état local avec ce Goal. `start-goal.sh` n'est jamais une création de Goal natif. Si l'API native est indisponible, le Coordinateur doit consigner explicitement `native_goal_status=unavailable` et la preuve de cette indisponibilité ; il peut alors utiliser le mode local de secours, sans le présenter comme un Goal natif. Si l'API est disponible mais que le Goal n'est pas actif, tout travail est interdit jusqu'à sa création ou activation effective.

## Reprise automatique

À chaque nouvelle session, lire `RUNTIME-STATE.md`, le dernier work item, le dernier commit et les rapports avant de demander quoi que ce soit. Reprendre directement l’action autorisée.

Au démarrage de chaque session manuelle, exécuter d'abord `scripts/check-kit-update.sh`. Si une version distante est plus récente, appliquer la mise à jour du kit et relire les politiques, scripts et manifestes modifiés avant toute action projet. Si la vérification est indisponible, enregistrer ce résultat et ne jamais présenter le kit comme à jour.

Si le dernier work item était un onboarding terminé et que la nouvelle demande concerne le code, l'audit, le lint, les tests, TypeScript, la sécurité ou la livraison, créer immédiatement un nouveau Goal et un nouveau work item. L'agent doit inventorier les outils, exécuter les contrôles disponibles, corriger les écarts et conserver la PR fermée jusqu'à la preuve complète.

## Rapport exigé

```text
Statut: complete | blocked | needs-review
Perimetre: fichiers et limites
Travail: résumé factuel
Preuves: commandes et résultats
Risques: inconnues restantes
Suite: action recommandée
Sources: URLs consultées et décisions influencées
```

Lire et appliquer obligatoirement `.codex/policies/TASK-ROUTING-POLICY.md` ou `.claude/policies/TASK-ROUTING-POLICY.md` avant toute délégation, y compris pour une demande hors cahier des charges initial.

## Synchronisation du gestionnaire de suivi

Utiliser exclusivement le gestionnaire déclaré dans le profil projet. Relire l’état distant après chaque écriture et aux checkpoints importants (fin d’un lot, blocage ou déblocage, livraison, PR, CI, fusion). Regrouper les mises à jour locales liées à un même checkpoint, puis relire les champs et tâches affectés avant de poursuivre. Une indisponibilité se consigne localement sans simuler une synchronisation.

Lire et appliquer obligatoirement la politique DELIVERY-CLOSURE-POLICY.md avant de suspendre, clôturer ou déclarer bloqué un work item.
