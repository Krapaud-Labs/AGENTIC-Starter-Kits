# V3-001  :  Responsabilités des scripts racine

Baseline : SHA `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`. Classification depuis les descriptions/docstrings d’entrée et les noms; détails de toutes les branches d’exécution restant à examiner.

| Script | Classe | Responsabilité observée | Pistes V3 pertinentes |
|---|---|---|---|
| `agentic_orchestration.py` | contrat exécutable | valider routage, capacités, budget et délégation | ORC, AGT, métriques |
| `audit-context-efficiency.sh` | audit | cohérence et volume des instructions | CTX, coûts |
| `audit-governance-consistency.sh` | audit | cohérence des politiques/gouvernance | documentation canonique, migration |
| `audit_context_tokens.py` | mesure | estimation/inspection du contexte | contexte et coûts |
| `auto-correct-kit-report.sh` | correcteur | traitement automatisé de rapports | sécurité, auto-récupération |
| `chaos_observability.py` | harness isolé | scénarios déterministes en workspace temporaire | reprise, concurrence, observabilité |
| `check-documentation-consistency.sh` | validateur | cohérence documentaire | documentation canonique |
| `check-kit-compatibility.py` | validateur | versions, OS, fichiers et contrat de release | installation/compatibilité |
| `check-kit-reports.sh` | triage | rapports du kit | incidents, déduplication |
| `check-version.sh` | validateur | version release | installation/release |
| `migrate_agentic_card.py` | migration | carte AGENTIC schema 1.x vers 2.x | suivi, compatibilité, rollback |
| `normalize-github-project-done.sh` | intégration externe | normaliser les éléments GitHub Project Done | tracker et transitions |
| `record-kit-report.sh` | registre | persister historique de rapports | incidents, provenance |
| `report_security.py` | sécurité | assainir et valider rapports non fiables | confidentialité, supply chain |
| `run-shell-contract-suite.sh` | runner de tests | exécuter les contrats shell | QA V2 |
| `test-central-tool-registry.sh` | runner de tests | tester le registre d’outils | outils |
| `test-executable-gates.sh` | runner de tests | tester les portes exécutables | gouvernance/runtime |
| `test-integration-preflight.sh` | test isolé | préflight d’intégration temporaire | détection capacités |
| `test-sandbox-adapters.sh` | test simulé | adaptateurs sandbox | intégrations simulées |
| `test-sandbox-scenarios.sh` | test simulé | scénarios d’initialisation isolés | onboarding/reprise |
| `test_context_token_audit.py` | test | test d’audit des tokens de contexte | coûts |
| `uninstall-kit.sh` | exploitation | désinstallation contrôlée | installation/rollback |
| `validate-card-gitflow.sh` | validateur | règles de branches/PR liées à une carte | GitFlow |
| `validate-external-evidence.py` | validateur | manifeste d’évidence connecteur sans secrets | preuves externes |
| `verify-central-tool-registry.sh` | validateur | intégrité du registre central | installation/outils |

## Limites

Cette classification identifie les domaines probables, pas la couverture complète de chaque code path. Le test/runner ne doit pas être compté comme une fonctionnalité runtime. `normalize-github-project-done.sh` n’établit pas à lui seul une intégration GitHub Project testée réellement. Les comportements externes sont à classifier selon leur harness, credentials, permissions et preuve de relecture.

Prochaine étape : associer chaque script à ses tests précis et aux CAT du backlog, puis inspecter les scripts dont la responsabilité touche sécurité, migration et publication.
