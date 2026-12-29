# V3-001  :  Inventaire des modèles et outils configurés

Baseline : SHA `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`.

## Profils de modèles déclarés

Chaque kit possède cinq profils nommés `orchestration`, `coding`, `audit`, `critical` et `routine`, avec modèle, effort de raisonnement, fallback et finalité. Chaque manifeste définit 18 valeurs `role_defaults` pour 19 agents recensés. `image-generation` n’a pas d’entrée dans les deux tableaux, Codex et Claude. Des overrides de risque low/elevated/critical sont définis. Cette lacune commune de configuration ne prouve pas qu’aucun fallback runtime n’existe.

| Profil | Codex | Claude Code | Correspondance |
|---|---|---|---|
| orchestration | gpt-5.6-sol, high, fallback gpt-5.6-terra | opus, high, fallback sonnet | même intention, modèles propres au moteur |
| coding | gpt-5.6-terra, medium, fallback sol | sonnet, medium, fallback opus | même intention |
| audit | gpt-5.6-terra, high, fallback sol | sonnet, high, fallback opus | même intention |
| critical | gpt-5.6-sol, xhigh, fallback terra xhigh | opus, high, fallback sonnet | effort non équivalent en configuration |
| routine | gpt-5.6-luna, low, fallback terra | sonnet, low, fallback sonnet | fallback Claude identique au modèle principal |

Les noms sont des valeurs configurées. Cette lecture ne prouve ni disponibilité dans le plan du développeur, ni sélection effective par le moteur, ni équivalence de coût ou de qualité. Le profil `critical` présente un écart explicite de granularité d’effort.

## Manifestes d’outils

Les deux `tool-manifest.tsv` sont textuellement identiques, 18 enregistrements + en-tête chacun. Catégories visibles : cli, runtime, npm et outils installables à la demande. Les commandes comprennent notamment git, rg, jq, gh, shellcheck, uv, python3, node, npm, docker, eslint et autres contrôles de projet.

Présence déclarée n’équivaut pas à installation ou permission effective. Le registre prévoit plusieurs voies d’installation selon l’outil; aucune installation globale n’est prouvée par le manifeste.

## Écarts et décisions V3 à instruire

1. Définir une représentation de niveau d’effort portable avec mapping explicite des valeurs non équivalentes; ne pas prétendre que xhigh égale high.
2. Tester la résolution réelle d’un modèle selon moteur, offre visible, fallback et absence de capacité.
3. Enregistrer modèle demandé, modèle résolu et source de preuve sans inférer une disponibilité d’abonnement.
4. Détecter outils par exécution/version/permission, pas par seul `PATH`; préserver l’accord utilisateur et éviter les services payants.
5. Mesurer tokens uniquement quand le runtime expose une valeur réelle, sinon marquer la métrique indisponible.

Statut : configuration statique inventoriée; résolution native, facturation d’abonnement et mesure comparative non prouvées.
