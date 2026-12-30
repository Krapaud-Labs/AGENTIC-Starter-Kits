# V3-004 : preuve d’intégration native Codex et Claude Code

- **État :** preuve partielle. Aucun abonnement Claude n’est disponible pour ce projet; aucune authentification Claude n’est requise pour poursuivre ou clore le cadrage.
- **Issue :** [V3-004 #1067](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1067).
- **Branche :** `v3-004-native-integration-poc`, créée depuis `dev` après fusion de V3-003.
- **Dates d’observation :** 29 et 30 décembre 2026.
- **Portée :** intégrations natives dans VS Code, sans clé API payante et sans contournement des permissions.

## Résumé

Cette passe confirme un usage natif de Codex avec Goal et sous-agents dans la session de travail. Une lecture des métadonnées du fil local le 30 décembre confirme aussi un Goal actif et le modèle `gpt-6-luna`. Les retours de plusieurs sous-agents sont observés séparément dans ce travail V3. Les métadonnées ne précisent cependant pas si cette surface Codex est l’extension VS Code ou une autre surface locale. Elles ne remplacent donc pas une preuve propre à l’extension. L’extension officielle Claude Code s’installe et démarre dans VS Code, mais aucune exécution Claude authentifiée n’est prouvée. L’extension attend une connexion. Le flux d’abonnement présenté par l’extension demande une autorisation OAuth étendue, incluant la création de clé d’organisation et des accès MCP/plugins. L’autorisation n’a pas été accordée et la page externe n’a pas été ouverte.

**Conclusion :** l’installation des extensions a été observée, mais la parité d’exécution ne l’est pas. V3-004 confirme pour le prototype le noyau Python/SQLite local avec CLI JSON et adaptateurs natifs séparés. Cette décision n’affirme ni une exécution Claude, ni une surface Codex spécifiquement VS Code. L’absence d’abonnement Claude n’est pas une porte.

## Matrice des preuves

| Capacité | Codex | Claude Code | Résultat |
|---|---|---|---|
| Extension VS Code détectée | Le panneau Codex est présent dans VS Code. | L’extension Marketplace `anthropic.claude-code` v2.1.358 a été installée et son panneau Sessions s’est ouvert. | Extension installée et panneau Sessions affiché. Aucune session authentifiée. |
| Démarrer/reprendre un travail natif | Le fil local expose un Goal natif actif. Les métadonnées de lecture indiquent `kind=codex`, `hostId=local` et `model=gpt-6-luna`. Elles ne nomment pas l’extension VS Code. | Non testé. L’extension affiche l’écran de connexion avant toute session. | Codex local observé. La surface VS Code n’est pas identifiée et Claude reste non vérifié. |
| État de session / Goal | La lecture native des métadonnées a retourné le fil actif et le modèle. L’outil Goal a retourné le Goal V3 actif. | Non testé. | L’état natif Codex est observé dans ce fil. Aucune parité Claude n’est prouvée. |
| Délégation de spécialistes | Des spécialistes natifs ont été lancés pour les vérifications de baseline, de dépendances et d’évidence. Leurs résultats ont été reçus séparément. | Non testé. | La délégation Codex est observée dans ce fil. Aucune délégation Claude n’est revendiquée. |
| Événements et rapports | Les retours séparés de spécialistes Codex affectés à cette revue sont observés. L’un a examiné l’installation et la documentation Claude Code sans exécuter Claude Code. | Non testé. | La provenance des spécialistes est Codex. Aucun événement de l’extension Claude n’est prouvé. |
| Abonnement existant, sans API payante | Le fil Codex utilise la session existante. Aucune clé API n’a été créée. | L’option « Claude.ai subscription » est disponible, mais aucune connexion n’a été autorisée. | Pas de preuve d’usage d’un abonnement Claude. |
| Permissions | Les permissions natives de la session ont été conservées. | Aucun consentement OAuth n’a été donné. | Aucun accès supplémentaire accordé. |

### Limite d’interprétation

La présence de l’extension, son ouverture et son écran de connexion ne prouvent ni l’authentification, ni l’accès au modèle, ni l’exécution d’une tâche, ni la délégation. De même, la disponibilité des outils Goal et sous-agents dans ce fil ne prouve pas que chaque installation Codex présente exactement les mêmes capacités ou permissions.

## Procédure et résultats observés

1. Vérification initiale des extensions via `code --list-extensions`. `openai.chatgpt` et `openai.codex-audio` apparaissaient, mais Claude Code n’était pas listé.
2. Installation depuis le Marketplace officiel : `code --install-extension anthropic.claude-code` a confirmé `anthropic.claude-code v2.1.358` installé.
3. Le CLI a aussi signalé un refus EPERM en créant un répertoire de logs VS Code. L’installation s’est néanmoins terminée avec succès et la commande a listé l’extension. Ce refus de logs ne prouve pas l’échec du composant.
4. Le panneau Claude Code « Sessions » s’est chargé. Il affichait « No sessions yet ».
5. L’action New Session a ouvert l’écran de connexion, qui proposait « Claude.ai subscription », « Anthropic Console » et « Bedrock, Foundry, or Vertex ».
6. Après sélection de « Claude.ai subscription », VS Code a demandé l’ouverture d’une page d’autorisation externe. Le contenu visible de la requête indiquait notamment les scopes `org:create_api_key`, `user:inference`, `user:mcp_servers`, `user:plugins` et `org:desktop_config`.
7. L’ouverture a été annulée. Aucun identifiant n’a été saisi, aucun code n’a été reçu ou collé et aucune autorisation n’a été accordée. Aucun appel de modèle Claude n’a été effectué.

## Limite d’accès Claude

Le propriétaire a confirmé ne disposer d’aucun abonnement Claude. Aucune souscription, clé API, connexion OAuth ou demande de scopes ne sera requise. L’exécution authentifiée Claude et ses événements restent **NON VÉRIFIÉS**, sans bloquer cette carte ni les travaux V3 indépendants. Les capacités Claude documentables depuis les fichiers versionnés et les sources officielles peuvent être décrites comme telles, sans être présentées comme une exécution observée. Une preuve native ne pourra être ajoutée que si un accès existant devient disponible ultérieurement, sans action demandée au propriétaire dans le cadre de ce Goal.

## Provenance et limite d’audit

Les sorties de commande et l’état de l’interface ont été observés pendant cette passe, mais aucun screenshot, export de log ni artefact signé n’a été conservé dans le dépôt. Le commit rend le compte rendu et sa méthode consultables. Il ne permet pas à un reviewer distant de reproduire l’état local de VS Code. L’installation est corroborée par la sortie du Marketplace CLI consignée ci-dessus. L’écran de connexion reste une observation manuelle non exportée.

La lecture native des métadonnées du fil Codex du 30 décembre est une preuve complémentaire de session, Goal et modèle. Une version expurgée des identifiants de fil et du chemin personnel est conservée dans [`evidence/V3-004-codex-local-thread-metadata.json`](evidence/V3-004-codex-local-thread-metadata.json). Elle ne retourne aucun champ permettant d’identifier VS Code comme surface hôte et ne fournit pas de capture ni de journal exportable. Elle est donc classée comme observation du fil Codex local, sans être comptée comme preuve d’exécution dans l’extension VS Code.

## Observation Codex CLI avec les fichiers V2

Le 30 décembre 2026, Codex CLI `0.180.0-alpha.5.1` a exécuté un micro-parcours Python dans une fixture jetable contenant les fichiers `starter-kit-codex` du snapshot V2.1.24, commit `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`. Le relevé apparié rapporte 7 tests réussis et 27,927 secondes mesurées par le wrapper externe. Les compteurs sont détaillés dans le suivi [V3-002 #1066](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1066#issuecomment-8216698822). Une tentative V2 antérieure distincte a rapporté 19,160665 secondes. Elle n'est pas utilisée dans la paire décrite ici.

Codex a signalé que le projet n'était pas approuvé et que sa configuration locale ainsi que ses serveurs MCP étaient désactivés. Ce run ne prouve donc pas l'activation des hooks V2. Il ne prouve pas non plus l'exécution dans l'extension VS Code, l'authentification de l'extension ou l'identité du modèle. Aucune approbation de cette configuration ni aucune exécution des hooks n'est établie par les traces disponibles.

Le journal du run a relevé 13 erreurs de chargement parmi les fichiers V2 `.codex/skills/*/SKILL.md`, en raison de l'absence de frontmatter YAML. Un inventaire séparé du snapshot a trouvé 15 fichiers Skill sans frontmatter en première ligne. Le journal ne rapporte explicitement que 13 erreurs. La documentation OpenAI précise qu'un Skill Codex doit déclarer `name` et `description` dans un frontmatter YAML ([guide d’évaluation des Skills Codex](https://developers.openai.com/blog/eval-skills)). C'est une incompatibilité observée avec ce chargeur Codex CLI. Son impact sur l'extension VS Code reste à vérifier séparément. La limite de confiance et la provenance déclarée du snapshot sont aussi consignées dans le [suivi V3-002 #1066](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1066#issuecomment-8216917759). Ces commentaires GitHub sont des références de suivi. Les traces JSONL brutes ne sont pas versionnées dans ce worktree.

Cette observation complète la matrice. L’authentification Claude reste non vérifiée faute d’abonnement, mais n’est pas une porte de cette carte. Cette observation est distincte d’une comparaison V2/V3 et d’une mesure générale d’efficacité.

## Sources officielles

- [Claude Code dans VS Code : installation, abonnement et démarrage](https://code.claude.com/docs/en/vs-code)
- [Claude Code pour VS Code sur le Marketplace officiel](https://marketplace.visualstudio.com/items?itemName=anthropic.claude-code)
- [Extension Codex dans l’IDE, documentation OpenAI](https://openai.com/index/introducing-upgrades-to-codex/)

Les pages officielles ont été ouvertes et relues pendant cette passe. Elles confirment les prérequis, l’option d’abonnement, le flux de connexion et les fonctions publiées, mais elles ne remplacent pas une observation d’exécution authentifiée.

## Statut de V3-004

- Installation Claude Code : **PASS**.
- Activation du panneau Sessions : **PASS**.
- Codex natif dans la session actuelle : **OBSERVÉ**, portée limitée au fil et à l’environnement présents.
- Modèle du fil local au relevé du 30 décembre : **OBSERVÉ** (`gpt-6-luna`). Surface VS Code spécifique : **NON IDENTIFIÉE**.
- Claude Code authentifié et exécutant une tâche : **NON VÉRIFIÉ**, aucun abonnement disponible; aucune action attendue du propriétaire.
- Parité des Goals, sessions, délégations et événements : **NON PROUVÉE**.
- Choix d’architecture pour le prototype : **CONFIRMÉ** dans [l’ADR V3-003](V3-003-ARCHITECTURE-ADR.md). Les limites d’exécution native Claude et d’identification de la surface Codex IDE restent explicites et ne sont pas présentées comme PASS.

Aucune clé API, dépense, modification d’un projet consommateur ou autorisation OAuth n’a été effectuée.
