# Politique d'accès GitHub et de repli

## Principe

L'échec du binaire local `gh` ne signifie pas que GitHub est indisponible. Chaque capacité doit être testée séparément et l'exécution doit utiliser la première voie réellement disponible.

La synchronisation du kit, la lecture ou la modification d'une Issue, la gestion d'une Pull Request et le push Git sont des capacités distinctes. L'échec de la récupération de la source du kit ne permet pas de conclure que les Issues GitHub sont inaccessibles; inversement, la lecture d'une Issue ne prouve pas que l'archive du kit ou le push fonctionnent. Enregistrer le résultat de chaque capacité séparément.

## Ordre des voies

1. Connecteur GitHub exposé par la session.
2. API GitHub authentifiée exposée par l'environnement de l'agent.
3. Chrome connecté de l'utilisateur, uniquement pour les opérations absentes de l'API ou lorsque l'utilisateur a explicitement demandé cette voie.
4. Binaire local `gh`, en dernier recours.

## Règles obligatoires

- `gh auth status` est un diagnostic du CLI, pas un diagnostic de GitHub.
- Un token `gh` invalide doit être enregistré comme `cli_unavailable`.
- Une API, un connecteur ou une session Chrome fonctionnelle doit permettre la poursuite sans demander à l'utilisateur de réauthentifier `gh`.
- Les opérations Project V2 doivent vérifier que la mutation demandée est réellement exposée avant de choisir un fallback.
- Après chaque mutation, relire la ressource par la même voie ou par une voie de lecture indépendante.
- Ne jamais annoncer GitHub indisponible sans avoir testé les voies exposées.
- Ne jamais ouvrir ou utiliser Chrome si une API capable de réaliser l'action est disponible.
- Avant de rattacher un Goal à une Issue existante, relire cette Issue avec une voie GitHub vérifiée et confirmer le dépôt, le numéro et le contenu pertinent. Ne jamais présenter le rattachement comme effectué si seule la synchronisation du kit ou une preuve historique a été vérifiée.
- Si la lecture de l'Issue échoue, conserver son identifiant comme référence à vérifier, noter `tracker_link_status: pending-verification` dans le work item ou le runtime, puis poursuivre les tâches locales indépendantes. Ne pas créer une Issue de remplacement et ne pas répéter indéfiniment la même requête.
- Avant de créer un Goal, vérifier l'état natif dans le scope courant, puis relire le runtime et le work item. L'absence de Goal dans le runtime seul n'autorise pas à en créer un second. Réutiliser tout Goal courant encore actif, en pause ou bloqué; si l'API native confirme qu'il n'y en a pas et qu'un travail doit commencer, créer un seul Goal, enregistrer son identifiant et son statut, puis seulement traiter le rattachement à l'Issue.

## Gestion des limites

- Une limite REST, GraphQL ou secondaire doit être classée séparément de `api_unavailable`.
- Lire le délai de réinitialisation fourni par GitHub avant toute nouvelle tentative.
- Ne pas boucler sur la même requête, ne pas changer de voie sans vérifier sa capacité réelle et ne pas demander une réauthentification lorsque le token est valide.
- Pendant l'attente, poursuivre les contrôles locaux et les opérations indépendantes.
- Une mutation Project V2 ne doit être déclarée non exposée qu'après un test de capacité hors limite ou une preuve d'absence dans le catalogue.
- Conserver la dernière réponse GitHub, la date de réinitialisation et la prochaine action dans l'état runtime.

## Classification des échecs

- `api_unavailable` signifie que l'API ou le connecteur requis n'est pas exposé ou ne répond pas.
- `api_rate_limited` signifie que GitHub répond mais impose une limite temporaire.
- `cli_unavailable` signifie que seul le binaire `gh` échoue.
- `browser_unavailable` signifie que Chrome ne peut pas être utilisé lorsque son emploi est nécessaire.
- `permission_denied` signifie que la voie répond mais refuse l'opération.

Seul `api_unavailable` sans fallback admissible peut bloquer une opération GitHub. Un échec `cli_unavailable` ne doit jamais bloquer à lui seul.
