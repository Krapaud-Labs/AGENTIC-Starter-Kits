# V3-001  :  Revue ciblée de scripts racine à effet ou risque élevé

Baseline : SHA `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`. Lecture statique des sources et des références de tests.

| Composant | Comportement observé | Test associé | Limite / point de conception V3 |
|---|---|---|---|
| `scripts/migrate_agentic_card.py` | Lit `agentic-card.json`, vérifie version 1.x, ID et titre; dry-run; sauvegarde sous `.migration-backups`; remplace atomiquement depuis un temporaire; rollback de la sauvegarde | `tests/test_migrate_agentic_card.py`, référencé aussi par contrat V2 | rollback copie la sauvegarde sans contrôle de checksum; l’écriture fichier peut laisser un temporaire après crash; mesurer tests de panne/injection et sémantique du backup. N’affirme pas que la migration est multi-fichier transactionnelle |
| `scripts/validate-external-evidence.py` | Exige exactement github/trello/browser/agents, status real, evidence ID, horodatage et SHA source; filtre les placeholders | couverture recherchée dans tests externes/contrats; résultat exact à inspecter individuellement | validation de forme, pas preuve de vérité de la source ni appel réel au connecteur |
| `scripts/report_security.py` | Assainit structures JSON, redacte motifs de secrets, chemins et e-mails, puis refuse les motifs sensibles restants | `tests/test_report_security.py`, `tests/test_report_security_qa.py`, test executable gates | regex ne constitue pas un DLP complet; sortie écrite directement, atomicité/permissions du fichier de sortie à examiner |
| `scripts/normalize-github-project-done.sh` | Liste les items Done via gh+jq, puis modifie le titre et corps de chaque Issue via GraphQL | aucune référence de test directe trouvée par recherche de nom dans `tests/` | mutation externe en masse; prend `base64 -D` (syntaxe macOS, incompatible GNU base64 standard), n’affiche pas de relecture post-écriture et n’a pas de dry-run visible. Risque portability/traçabilité prioritaire à caractériser |
| `scripts/validate-card-gitflow.sh` | contrôle les conditions GitFlow associées à une carte | `scripts/test-executable-gates.sh` et tests GitFlow | test de contrat local, pas preuve que les mutations distantes Project sont réellement faites |
| `scripts/chaos_observability.py` | scénarios déterministes dans espaces temporaires et mesures agrégées | tests chaos Python | simulation isolée; ne reproduit pas toute restriction OS/runtime native |

## Constats à traiter dans V3

1. Différencier validation syntaxique d’une preuve d’intégration réellement observée.
2. Protéger les outils mutatifs de suivi par dry-run/relecture, déduplication et résultat vérifiable.
3. Vérifier la portabilité macOS/Linux avant classer un outil comme partagé.
4. Définir atomicité et rollback pour chaque écriture projet et mutation API.
5. Conserver les tests actuels, puis ajouter les cas de panne issus de leur inspection; ne pas modifier la V2 ici.

## Statut de preuve

Les comportements ci-dessus sont tirés de la lecture statique des sources. Les références de tests indiquent des tests présents, pas tous des résultats exécutés dans cette passe. La découverte d’un risque dans un script n’est pas assimilée à un défaut confirmé en production.
