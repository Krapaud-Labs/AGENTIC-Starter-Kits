# V3-002 : Baseline mesurée de V2.1.24

## Résumé

Cette baseline mesure les contrats et scripts locaux existants du kit V2. Elle ne constitue pas un benchmark comparatif V2/V3 et ne prouve pas l'usage réel d'un client, d'un modèle ou d'une intégration distante.

| Élément | Valeur observée |
|---|---|
| Kit | V2.1.24 |
| Commit | `5d18f9e94bfba0a95d2140b8319737af38f1f8d6` |
| Arbre | `a8b6a44961a73ba425e757fa7abe96aecadb2f71` |
| Checkout | Clone temporaire propre, HEAD détachée |
| OS / architecture | macOS 27.0.1 / arm64 |
| Bash | GNU Bash 3.2.57 Apple |
| Python | 3.9.6 |
| Fichiers suivis | 626 |
| Octets des fichiers suivis | 2 001 569 (hors `.git`, caches et temporaires) |

## Suites complètes

### Contrats shell

Commande :

```bash
bash scripts/run-shell-contract-suite.sh
```

Collecte chronométrée avec l'horloge monotone Python autour du processus enfant.

| Mesure | Résultat |
|---|---:|
| Contrats annoncés par le runner | 74 |
| Échecs | 0 |
| Code de sortie du runner | 0 |
| Temps écoulé | 57,237 s |
| CPU utilisateur des processus enfants | 13,970 s |
| CPU système des processus enfants | 18,678 s |
| Valeur `ru_maxrss` des enfants rapportée par macOS | 74 678 272 octets |

Sortie finale observée : `Contrats shell exécutés: 74; échecs: 0`.

### Tests Python

Commande :

```bash
python3 -m unittest discover -s tests -p 'test_*.py'
```

| Mesure | Résultat |
|---|---:|
| Tests | 59 |
| Résultat | OK |
| Code de sortie | 0 |
| Temps du runner unittest | 1,036 s |
| Temps écoulé mesuré par Python | 1,118 s |

## Scénarios minimums rejoués

Chaque commande a été exécutée dans le clone propre épinglé à la révision indiquée. Mesures d'horloge monotone du processus de test. Classe de preuve pour toutes les lignes : `LOCAL_FIXTURE`.

| ID | Commande | Code | Temps écoulé |
|---|---|---:|---:|
| B-01 | `bash tests/test-entrypoint-symlink-repair.sh` | 0 | 1,084 s |
| B-01 | `bash tests/test-shared-sync-transaction.sh` | 0 | 0,045 s |
| B-01 | `bash tests/test-sync-installed-snapshot.sh` | 0 | 1,702 s |
| B-02 | `bash tests/test-pending-question-hook.sh` | 0 | 0,259 s |
| B-02 | `bash tests/test-interactive-response.sh` | 0 | 0,527 s |
| B-02 | `bash tests/test-session-isolation.sh` | 0 | 0,016 s |
| B-03 | `bash tests/test-terminal-runtime-canonicalization.sh` | 0 | 0,270 s |
| B-03 | `bash tests/test-stop-preserves-runtime-lock.sh` | 0 | 0,134 s |
| B-03 | `bash tests/test-hook-recovery-scenarios.sh` | 0 | 0,032 s |

Résultat des commandes ciblées : 9/9 code 0. Le code de sortie prouve que les scripts se sont terminés sans erreur; les assertions précises et les limites sont décrites dans la correspondance V3-001. En particulier, B-03 ne démontre pas à lui seul que plusieurs appels Stop avec toutes les preuves complètes ne déclenchent aucune action superflue.

## Métriques indisponibles

| Mesure | État | Motif |
|---|---|---|
| Version réelle du client Codex et du modèle | NOT MEASURED | Ce replay exécute les scripts du dépôt, pas une tâche pilotée par le client/modèle. |
| Version réelle de Claude Code et du modèle | NOT MEASURED | Aucun client Claude n'est lancé dans ce replay. |
| Tokens entrée/sortie | NOT MEASURED | Aucun compteur client/modèle du run n'est exposé par ces commandes. |
| Temps actif / attente d'un agent | NOT MEASURED | Les scripts locaux n'émettent pas ces événements. |
| Interventions humaines | NOT MEASURED | Il n'y a pas de parcours natif utilisateur dans ces fixtures. |
| Relances natives du client | NOT MEASURED | La mesure ne couvre que les processus de test visibles. |
| Stockage et rétention GitHub Actions | NOT MEASURED | Aucun artefact CI correspondant à ce relevé n'a été lu. |
| Qualité comparative V2/V3 | NOT PROVEN | Aucun candidat V3 n'a encore exécuté les mêmes tâches et le même barème. |

Les métriques manquantes ne valent pas zéro. Elles ne peuvent pas servir à annoncer une économie, une amélioration de qualité ou une comparaison des agents.

## Lecture des résultats

- Les suites donnent une référence locale reproductible de V2.1.24 pour ces commandes et cet environnement.
- Les durées shell sont une mesure ponctuelle, pas un objectif de performance ni une distribution statistique. Les seuils doivent attendre des répétitions et un candidat V3.
- Les scripts d'intégration qui utilisent des fixtures ou des stubs restent des preuves locales. Ils ne démontrent ni service distant disponible, ni interface native utilisée, ni déploiement.
- La baseline de fichiers suivis décrit le checkout source et non l'espace disque total d'une installation shared.

## Limites et suite

La comparaison complète demeure dans V3-042. Elle devra reprendre les recettes B-01 à B-03, fixer le SHA du candidat V3, observer le client et le modèle réellement utilisés, appliquer le même barème de qualité, répéter les mesures et joindre les artefacts CI réels si disponibles.

Cette baseline ne définit volontairement aucun seuil arbitraire et ne revendique aucun gain avant cette comparaison.
