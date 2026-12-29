# V3-001  :  Inventaire des surfaces transverses du dépôt V2

Baseline : commit `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`, arbre `a8b6a44961a73ba425e757fa7abe96aecadb2f71`.

## Sources hors des distributions Codex et Claude

| Surface | Fichiers recensés | Capacités à rattacher au catalogue |
|---|---:|---|
| Workflows et modèles GitHub | 5 | validation kit, release/about, rapports d’incident, modèle de PR |
| Scripts racine | 25 | orchestration, audits, rapports, compatibilité, migration de cartes, qualité, tests sandbox, désinstallation |
| Documentation racine | 10 fichiers | cadrage, installation, contribution, versioning, changelog, carte documentaire |
| Documentation `docs/` | 26 fichiers | contrats d’évidence, compatibilité, fonctionnalités, scénarios, politiques, migration V2, Langfuse |
| Tests racine | 85 fichiers | contrats shell/Python, fixtures, récupération, orchestration, sécurité, parité, sandbox |

## Liste observée

Workflows : `.github/workflows/publish-release-and-about.yml`, `.github/workflows/validate-starter-kits.yml`; modèles d’issues et PR sous `.github/ISSUE_TEMPLATE/` et `.github/pull_request_template.md`.

Outils racine notables : orchestration Python, audits de contexte/gouvernance, correcteur et registre de rapports, test chaos, migration de cartes, normalisation GitHub Projects, validation d’évidence externe, vérification du registre central, suite shell, préflight d’intégration, sandbox, désinstallation.

Documentation canonique observée : `docs/IMPLEMENTED-FEATURES.md`, `docs/TEST-SCENARIO-MATRIX.md`, `docs/COMPATIBILITY-RELEASE-MATRIX.md`, `docs/CONNECTOR-EVIDENCE-CONTRACT.md`, politiques d’orchestration V2, migration de cartes, build freshness, coûts/contexte, GitHub Projects, sécurité des rapports et qualité documentaire.

## Limites

Ce relevé catégorise les chemins, pas chaque comportement. Il faut relier les 25 scripts racine et les 85 tests à des identifiants de capacité et au catalogue CAT-001..CAT-144, puis vérifier les responsabilités en lisant leurs assertions et contrats. Les workflows de validation ne démontrent pas à eux seuls que les intégrations distantes/native sont exécutées dans les tests.

Statut : surface repository-wide recensée; traçabilité individuelle et décision MIG-001 encore incomplètes.
