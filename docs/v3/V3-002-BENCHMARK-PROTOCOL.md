# V3-002 : Protocole de baseline et de benchmark

## Objet

Ce protocole fixe une comparaison reproductible entre AGENTIC V2 et les candidats V3. Il sépare les contrats exécutés localement, les intégrations réellement observées et les métriques indisponibles. Un résultat de test ne prouve pas à lui seul un parcours natif Codex, Claude Code ou distant.

La comparaison V2/V3 complète et ses conclusions de gain appartiennent à V3-042. V3-002 établit la référence V2 et les méthodes de mesure.

## Référence figée

- Version : V2.1.24.
- Commit : `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`.
- Arbre Git : `a8b6a44961a73ba425e757fa7abe96aecadb2f71`.
- Source : clone temporaire propre et détaché à ce commit.
- Les changements non suivis du checkout de travail ne font pas partie de cette baseline.

Tout candidat V3 doit être consigné par son SHA complet et son empreinte d'arbre. Une mesure sans identifiant de révision, environnement et commande est inexploitable.

## Niveaux de preuve

| Étiquette | Signification |
|---|---|
| `LOCAL_FIXTURE` | Contrat ou test isolé exécuté localement, sans prétendre observer un produit natif ou service distant. |
| `STUBBED_EXTERNAL` | Dépendance externe simulée par le test. Cela ne prouve pas l'accès au vrai service. |
| `NATIVE_OBSERVED` | Client ou intégration réelle identifiés, action et résultat observés avec une preuve liée à la révision. |
| `NOT_PROVEN` | La capacité ou le résultat n'a pas été observé avec une preuve suffisante. |
| `NOT_MEASURED` | La métrique n'a pas été collectée. Ne jamais la remplacer par zéro. |

Une suite locale peut être PASS tout en laissant le parcours natif `NOT_PROVEN`.

## Conditions communes

Pour chaque exécution, conserver :

- SHA du kit, version, OS, architecture, shell et versions des runtimes;
- versions exactes des extensions Codex ou Claude Code et du modèle, uniquement si un vrai client a été utilisé;
- prompt, brief, contexte de départ, configuration et état des caches;
- fixture isolée, étapes de remise à zéro, commande exacte, horodatage, code de sortie et sortie brute;
- label de preuve par résultat et liste des assertions observées;
- métriques avec unité, méthode de collecte et limites;
- résultat qualité indépendant du temps et du coût.

Utiliser le même hôte, la même configuration et les mêmes entrées. Lors d'une comparaison V2/V3, effectuer cinq paires de runs par scénario comme plan initial, conserver tous les essais et échecs, et alterner l'ordre V2/V3 d'une paire à l'autre. Résumer les observations individuelles, médiane et min/max. Si cinq paires ne permettent pas de distinguer le bruit, augmenter le nombre de paires et consigner cette décision avant de relire les résultats étendus. Ne pas arrêter tôt après un résultat favorable. Ne fixer des objectifs de performance qu'après observation de la variance de la baseline. Un résultat n'est comparable que si les critères de qualité et les protections attendues sont satisfaits dans les deux versions.

## Scénarios minimums

| ID | Scénario | Fixtures/contracts V2 | Résultat requis |
|---|---|---|---|
| B-01 | Démarrage shared avec point d'entrée absent ou obsolète | `tests/test-entrypoint-symlink-repair.sh`, `tests/test-shared-sync-transaction.sh`, `tests/test-sync-installed-snapshot.sh` | Distinguer réparation locale, validation de lien et fallback de synchronisation. Ne pas inférer un téléchargement réseau depuis un test stubé. |
| B-02 | Interruption puis reprise d'une décision en attente | `tests/test-pending-question-hook.sh`, `tests/test-interactive-response.sh`, `tests/test-session-isolation.sh` | Vérifier stabilité de l'identifiant, persistance de la réponse et absence de confusion entre questions ou sessions. Distinguer fixture locale d'une vraie question affichée par l'extension. |
| B-03 | Clôture avec preuves vérifiées et appels répétés à Stop | `tests/test-terminal-runtime-canonicalization.sh`, `tests/test-stop-preserves-runtime-lock.sh`, `tests/test-hook-recovery-scenarios.sh` | Vérifier les assertions réellement présentes et noter séparément toute assertion manquante. Les fixtures PR/CI ne prouvent pas une relecture GitHub distante. |
| B-04 | Suites de contrats complètes | `bash scripts/run-shell-contract-suite.sh`, `python3 -m unittest discover -s tests -p 'test_*.py'` | Enregistrer nombre de tests, durée observée, code final et sorties brutes. |

Les tests ci-dessus démarrent leurs propres fixtures selon leur code. Pour un parcours natif, créer un environnement jetable distinct, documenter son état initial et ne pas réutiliser de données de projet ou de secrets.

## Mesures

| Mesure | Collecte acceptable | Limite |
|---|---|---|
| Temps écoulé | Horloge monotone autour de la commande complète, en secondes | Inclut le coût du runner; conserver toutes les répétitions. |
| CPU et mémoire | Nommer l'API/outil, ses processus inclus et l'unité; distinguer CPU cumulé et RSS maximal | Un maximum RSS de processus enfants n'est pas la somme de la mémoire du processus-arbre ni la consommation complète du Mac. |
| Temps actif / attente | Événements horodatés du client ou runtime qui distinguent ces phases | Si les frontières d'activité ne sont pas exposées, inscrire `NOT_MEASURED`; ne pas les déduire du temps écoulé. |
| Appels et relances | Événements de l'outil observés avec définition stable d'une relance | Le comptage du seul transcript visible peut omettre des appels internes. |
| Interventions humaines | Décisions ou réponses réellement demandées pendant le scénario | Ne pas compter le silence ou une notification non livrée comme une réponse. |
| Tokens | Compteur d'entrée/sortie fourni par le client pour ce run | Pas d'estimation depuis les caractères et pas de zéro implicite. |
| Stockage CI | Taille des artefacts du run GitHub Actions et rétention lues depuis le run concerné | Séparer artefacts uploadés, cache et espace local. L'absence de run donne `NOT_MEASURED`. |
| Empreinte de dépôt | Somme des octets des fichiers suivis à la révision fixée | Exclure explicitement `.git`, caches et fichiers temporaires; ne pas la présenter comme empreinte d'installation. |

Sur macOS, `/usr/bin/time -l` peut échouer après le test si la lecture de `sysctl` est refusée. Dans ce cas, ne traite pas son code final comme succès du test : relancer le runner seul ou utiliser un minuteur monotone autorisé, et préserver le code de sortie du runner et celui du collecteur séparément.

## Barème de qualité

Avant le premier run comparatif, écrire pour chaque scénario une liste binaire d'assertions métier et de sûreté. Une version n'est éligible à une comparaison de performance que si elle :

1. produit le résultat fonctionnel attendu;
2. conserve les fichiers, réponses et états qui doivent survivre;
3. n'annonce aucune preuve que le scénario n'a pas observée;
4. ne contourne ni permissions, ni décision humaine réelle, ni gate de livraison;
5. évite doublons et effets répétés au redémarrage;
6. satisfait les validations obligatoires de sa révision.

Une version plus rapide qui échoue à une de ces assertions est une régression, pas un gain.

## Format de relevé par exécution

Chaque run doit pouvoir être repris depuis un tableau ou JSON comportant au minimum :

```json
{
  "scenario_id": "B-01",
  "kit_version": "2.1.24",
  "commit": "5d18f9e94bfba0a95d2140b8319737af38f1f8d6",
  "tree": "a8b6a44961a73ba425e757fa7abe96aecadb2f71",
  "evidence_class": "LOCAL_FIXTURE",
  "environment": {},
  "client_version": null,
  "model": null,
  "command": [],
  "started_at": null,
  "elapsed_seconds": null,
  "exit_code": null,
  "assertions": [],
  "tool_calls": "NOT_MEASURED",
  "retries": "NOT_MEASURED",
  "tokens": "NOT_MEASURED",
  "ci_artifact_bytes": "NOT_MEASURED",
  "quality": "PASS | FAIL | NOT_PROVEN",
  "limitations": []
}
```

Les valeurs `null` et `NOT_MEASURED` signalent une collecte absente, pas une valeur nulle. Ajouter les résultats bruts et identifiants de run lorsque disponibles.

## Limites de baseline

- Les contrats locaux valident les comportements explicitement assertés par leurs tests.
- Les connecteurs natifs, modèles et intégrations distantes ne sont pas prouvés par ces replays.
- Les tokens, l'activité cachée des agents, les appels non exposés par le runtime et les interventions hors du scénario restent inconnus sans instrumentation.
- V3-042 doit exécuter le protocole sur les deux versions et publier une comparaison à qualité équivalente. Aucun gain chiffré ne doit être annoncé avant cette comparaison.
