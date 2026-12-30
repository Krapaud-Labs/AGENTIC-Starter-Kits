# V3-003 : ADR du noyau local

- **État :** décision confirmée pour le prototype V3 après les observations V3-004, avec limites explicites sur les clients natifs.
- **Issue :** [V3-003 #1068](https://github.com/Krapaud-Labs/AGENTIC-Starter-Kits/issues/1068).
- **Référence V2 :** 2.1.24, commit `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`.
- **Périmètre :** architecture et contrats du prototype. Aucune capacité V2 n'est transférée; la porte V3-005 s'appliquera à chaque transfert ultérieur.

## Contexte

La V2 est distribuée en shared pour Codex et Claude Code. Elle comporte déjà des scripts et hooks shell, des états de projet, des contrôles de délégation et des tests de contrats. Son orchestration Python (`scripts/agentic_orchestration.py`) valide des missions de délégation, rôles, modèles, capacités et budgets; elle ne constitue pas un moteur complet de cycle de vie ou de reprise.

La V3 doit donner une source d'état durable et déterministe sans remplacer les modèles, contourner les permissions de l'IDE ou imposer un service payant. Plusieurs conversations et projets doivent garder leurs états isolés. Les outils natifs différents ne doivent pas être supposés équivalents avant observation.

## Contraintes

1. Codex et Claude Code restent les surfaces d'interaction et d'inférence.
2. Aucun appel de modèle par le noyau, aucune clé API ou infrastructure payante obligatoire.
3. Le noyau décide de l'état et des obligations à partir d'entrées structurées; le modèle réalise le travail autorisé.
4. Redémarrage, retry, concurrence et réponse tardive ne doivent pas produire de doublon ni écraser un autre scope.
5. Les projets consommateurs et les états V2 ne sont jamais migrés pendant un prototype.
6. La décision d'architecture est confirmée après V3-004. Le packaging multi-OS et les capacités natives non observées restent à valider dans les cartes dédiées.

## Options comparées

| Option | Avantages | Coûts et risques | Décision pour ce lot |
|---|---|---|---|
| Python local | Continuité avec les scripts V2; bibliothèque standard SQLite; test unitaire simple; aucun service requis. | Runtime à détecter et packager; démarrage, compatibilité OS et coût ressource à mesurer. | Candidat du prototype. |
| Rust local | Binaire natif, types et concurrence contrôlés, distribution potentiellement compacte. | Réécriture du socle, toolchain multi-OS, coût d'itération et d'entretien; contrats IDE toujours à adapter. | Écarté du prototype initial; réévaluer si Python ne satisfait pas les mesures de robustesse/distribution. |
| TypeScript / extension VS Code | Bon accès à certaines API de VS Code et intégration possible dans un panneau dédié. | Extension supplémentaire non requise, runtime Node et dépendances; ne prouve pas l'équivalence Codex/Claude ni l'accès à leurs états privés. | Écarté du noyau initial; reconsidérer uniquement si le PoC révèle un besoin VS Code que CLI/hooks ne couvrent pas. |
| Fichiers atomiques | Lisibles, inspectables, simples à sauvegarder/exporter, faibles dépendances. | Transactions multi-objets, journal d'événements et écritures concurrentes difficiles à garantir. | Garder pour configuration, exports et secours observables; comparer comme stockage de référence. |
| SQLite local | Transactions, contraintes, index et lecture cohérente; bibliothèque standard Python; aucune infrastructure distante. | Verrouillage, corruption, sauvegarde, migrations, chemins et concurrence entre worktrees doivent être testés. | Candidat de stockage du prototype, sans décision finale. |
| CLI JSON + hooks natifs | Faible couplage aux interfaces; testable indépendamment; hooks minces et adaptateurs distincts par moteur. | Le cycle natif et certaines capacités diffèrent selon moteur; le contrat JSON ne rend pas les événements disponibles par magie. | Surface provisoire principale. |
| MCP local | Appels structurés disponibles à un client compatible; peut exposer le noyau sans extension VS Code. | Processus/protocole/configuration/permissions supplémentaires; disponibilité et parité moteur à prouver. | Option facultative uniquement si V3-004 démontre une valeur, jamais un prérequis. |

Ces comparaisons reposent sur le code et les documents V2 inspectés, pas sur un benchmark de toutes les plateformes. Voir `docs/v2/ARCHITECTURE.md`, `docs/policies/AGENTIC-2.0-ORCHESTRATION-CONTRACT.md`, `scripts/agentic_orchestration.py`, `tests/test_agentic_orchestration.py` et `docs/COMPATIBILITY-RELEASE-MATRIX.md`.

## Proposition de prototype

**Python standard library + SQLite, commande CLI JSON locale, hooks comme adaptateurs fins; MCP facultatif.**

- Un contexte d'appel transporte `schema_version`, `request_id`, `idempotency_key` et `scope` explicite : projet, conversation, work item et, si nécessaire, worktree.
- Les données durables restent propres au projet et ne sont pas stockées dans un état partagé entre projets par défaut. Le chemin précis du stockage sera validé au PoC et lors du contrat d'installation.
- Le stockage expose révisions optimistes et opérations transactionnelles; un événement et son résultat idempotent sont écrits dans la même transaction.
- Les commandes visées sont `start`, `resume`, `plan`, `next`, `verify` et `complete`. Chaque requête renvoie une enveloppe versionnée et corrélée.
- Les appels répétés avec la même clé et la même requête retournent le résultat enregistré. Réutiliser la clé avec un contenu différent produit un conflit explicite.
- Une écriture exige le scope exact et, si l'appelant en dispose, la révision attendue. Un scope différent ou une révision obsolète échoue sans mutation.
- `complete` n'est accepté que lorsque les obligations applicables et preuves requises sont vérifiées; le prototype ne simule pas un Goal natif ni une fusion distante.
- Les adaptateurs Codex et Claude traduisent uniquement les événements et capacités effectivement disponibles. Les différences sont consignées, pas masquées par le noyau.
- Aucun daemon, serveur TCP, télémétrie distante, service IA ni dépendance tierce n'est ajouté au prototype.

## Décision confirmée après V3-004

Le noyau V3 adopte Python de la bibliothèque standard, SQLite local, une CLI JSON versionnée et des hooks/adaptateurs natifs minces. Il ne contient pas d'appel de modèle et n'impose ni extension VS Code AGENTIC, ni serveur MCP, ni infrastructure ou API payante. MCP reste une option distincte qui ne sera ajoutée que si un besoin mesuré le justifie.

Les adaptateurs Codex et Claude restent séparés. Chacun expose uniquement les capacités effectivement disponibles dans son client. Une capacité indisponible ou non observée est signalée comme telle, sans fabriquer une parité. V3-004 a observé un fil Codex natif, mais n'a pas identifié avec preuve la surface IDE. L'exécution Claude reste non vérifiée, car aucun abonnement Claude n'est disponible pour ce projet. Ces limites ne justifient pas de demander un abonnement ni de retarder le noyau déterministe.

Cette décision confirme le candidat du prototype et les frontières du noyau. Elle ne constitue pas un benchmark de performance, une preuve de compatibilité multi-OS ou une validation de toutes les intégrations natives. Ces éléments restent mesurés dans les cartes correspondantes avant distribution stable.

### Raisons

- La CLI JSON et les hooks préservent les surfaces natives existantes et évitent de supposer un accès aux états privés des IDE.
- Python et SQLite sont déjà utilisables sans service distant ni dépendance tierce obligatoire, et le prototype couvre transactions, reprise, idempotence et isolation de scope.
- Les preuves V3-004 ne démontrent ni une parité d'exécution Claude ni une surface Codex spécifique à VS Code. L'architecture doit donc modéliser les différences plutôt que les masquer.
- Le noyau local minimal est réversible et conserve l'option d'un adaptateur supplémentaire si les tests de capacité et de performance en démontrent la valeur.

## Critères du prototype

Le prototype devra réussir des tests isolés pour :

- transition nominale `start -> plan -> next -> verify -> complete`;
- reprise après fermeture/réouverture de la base sans perte d'état;
- répétition idempotente et conflit de même clé/données divergentes;
- refus de complétion avec actions ou preuves encore ouvertes;
- isolation entre conversation et projet;
- refus sur scope incorrect et révision périmée;
- transaction interrompue sans état partiel;
- deux clients simultanés n'écrasant pas le même état;
- export/lecture observables sans appel réseau.

Ces tests prouvent le contrat local du prototype uniquement. Ils ne prouvent pas encore l'intégration native, le comportement multi-OS ni le transfert d'une fonctionnalité V2.

## Résultats ajoutés au prototype isolé

La suite `prototypes/v3_core/test_agentic_core.py` vérifie le cycle nominal, le refus de complétion anticipée, la persistance après réouverture, les conflits de clé, l'isolation de scope, les révisions obsolètes, les plans cycliques et les erreurs de stockage occupé.

Les commandes et payloads sont vérifiés par la même forme stricte que le schéma v1. Le résultat métier d'une requête valide est enregistré pour une clé donnée, qu'il s'agisse d'un succès ou d'un refus métier. Réutiliser la clé rejoue le résultat initial; une nouvelle tentative après changement d'état requiert une nouvelle clé. Une erreur de contention avant l'ouverture de transaction renvoie `STORE_BUSY` et permet de réessayer la même requête.

La vérification `verify` exige une référence de preuve non vide, mais ce prototype ne contrôle ni son existence, ni sa provenance, ni son SHA, ni sa fraîcheur. Cela ne constitue donc pas une preuve suffisante pour une livraison réelle. Cette validation appartient au registre de preuves à concevoir et tester dans les cartes dépendantes.


Le prototype inclut `worktree_id` dans la clé d'idempotence, l'identité persistante, les requêtes de lecture et les mises à jour lorsque cette valeur est fournie. Les plans rejettent les champs d'action inconnus, les dépendances répétées et les cycles. Ces contrôles sont couverts par la suite de tests locale. Les lectures ne sont pas figées par révision dans cette version du contrat; les mutations exigent une révision attendue.


Le contrat applique aussi des bornes d'entrée (identifiants, objectif, taille de plan et références) et rejette les chaînes blanches. JSON Schema traite `1.0` comme un entier mathématique; le parseur du prototype accepte donc les nombres JSON intégralement équivalents à 1 ou à une révision positive, mais jamais les booléens Python. Le validateur JSON Schema complet n'est pas installé dans l'environnement de ce prototype; le JSON est parsé et les règles équivalentes sont exercées côté Python.


Le JSON Schema décrit les contraintes locales des champs. Les invariants inter-éléments du plan (identifiants d'action uniques, dépendances existantes, absence de cycles) sont des règles sémantiques appliquées par le moteur et ne sont pas exprimées intégralement par ce JSON Schema.


Dans le contrat de scope, `worktree_id` absent et `null` ont la même identité persistante; une chaîne vide est invalide. Les tests de frontières et une course à deux connexions avec la même requête/clé vérifient que l'opération ne crée qu'un événement.


Avec 256 actions maximum et aucune dépendance à soi-même, une action peut avoir au maximum 255 dépendances distinctes. Les références d'évidence sont limitées à 256 par vérification. La suite couvre les valeurs au maximum et juste au-delà.
