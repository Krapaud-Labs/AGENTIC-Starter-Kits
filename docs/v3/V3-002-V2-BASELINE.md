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
| Octets des fichiers suivis | 2 001 569, hors `.git`, caches et temporaires |

## Suites complètes

### Contrats shell

Commande :

```bash
bash scripts/run-shell-contract-suite.sh
```

Collecte chronométrée avec `time.perf_counter()` autour de `subprocess.run()`. Le code ci-dessous décrit explicitement la portée de chaque mesure.

| Mesure | Résultat |
|---|---:|
| Contrats annoncés par le runner | 74 |
| Échecs | 0 |
| Code de sortie du runner | 0 |
| Temps écoulé | 56,765 s |
| CPU utilisateur cumulé des enfants terminés | 13,896 s |
| CPU système cumulé des enfants terminés | 18,595 s |
| `ru_maxrss` fourni par macOS pour les enfants terminés | 74 760 192 octets |

Collecteur : Python 3.9 `resource.getrusage(resource.RUSAGE_CHILDREN)` après la fin du runner. Les durées CPU sont les compteurs cumulés rapportés pour les processus enfants terminés. `ru_maxrss` est le maximum de mémoire résidente rapporté par l'OS pour cette portée, pas une somme du processus-arbre ni la consommation de toute l'extension ou du Mac. Les mesures CPU/RSS ne sont pas ventilées par scénario.

Sortie finale du runner : `Contrats shell exécutés: 74; échecs: 0`.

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
| Temps rapporté par unittest dans la sortie de cette exécution | 0,657 s |
| Temps écoulé externe mesuré par Python | 0,722 s |

## Scénarios minimums rejoués

Les neuf commandes ciblées ont été relancées individuellement sur le clone propre épinglé à la révision indiquée. Mesures d'horloge monotone autour du processus enfant. Classe de preuve pour chaque résultat : `LOCAL_FIXTURE`.

| ID | Commande | Code | Temps écoulé |
|---|---|---:|---:|
| B-01 | `bash tests/test-entrypoint-symlink-repair.sh` | 0 | 1,512 s |
| B-01 | `bash tests/test-shared-sync-transaction.sh` | 0 | 0,048 s |
| B-01 | `bash tests/test-sync-installed-snapshot.sh` | 0 | 2,513 s |
| B-02 | `bash tests/test-pending-question-hook.sh` | 0 | 0,278 s |
| B-02 | `bash tests/test-interactive-response.sh` | 0 | 0,539 s |
| B-02 | `bash tests/test-session-isolation.sh` | 0 | 0,017 s |
| B-03 | `bash tests/test-terminal-runtime-canonicalization.sh` | 0 | 0,270 s |
| B-03 | `bash tests/test-stop-preserves-runtime-lock.sh` | 0 | 0,135 s |
| B-03 | `bash tests/test-hook-recovery-scenarios.sh` | 0 | 0,032 s |

Résultat : 9/9 codes 0. Le code de sortie prouve que les scripts se sont terminés sans erreur; les assertions précises et les limites sont décrites dans la correspondance V3-001. B-03 ne démontre pas à lui seul que plusieurs appels Stop avec toutes les preuves complètes ne déclenchent aucune action superflue.

## Critères binaires couverts par chaque rejeu

Ces neuf commandes sont des fixtures locales sans prompt utilisateur ni appel de modèle. Leur tâche de référence est le scénario donné dans le tableau et les critères binaires proviennent du script de test épinglé à la révision indiquée. Cela ne remplace pas les runs natifs avec brief, prompt, version de modèle et qualité évaluée.

| Scénario | Commande | État de fixture | Assertions binaires contrôlées | Limite de preuve |
|---|---|---|---|---|
| B-01 | `tests/test-entrypoint-symlink-repair.sh` | Points d’entrée Codex et Claude absents, périmés, gérés ou non gérés selon le cas | Refuser une cible ancienne ou hors registre; réparer un lien partagé absent ou périmé; résoudre le registre depuis un script copié; préserver les liens hors shared; ne pas réécrire un lien déjà aligné en lecture seule; ne pas laisser de sauvegarde latérale | Fixture locale de liens et de marqueurs, sans téléchargement GitHub réel |
| B-01 | `tests/test-shared-sync-transaction.sh` | Scripts de synchronisation des deux kits présents dans le checkout épinglé | Bash parse; verrou borné, chemin et période de transition présents; phases prepared/applied/validated/committed présentes; réparation du point d’entrée appelée; copie directe de AGENTS.md interdite | Contrôle statique du script, aucune transaction réseau ou disque n’est exécutée |
| B-01 | `tests/test-sync-installed-snapshot.sh` | Réponse distante simulée et snapshots physique courant ou périmé | Vérifier le contenu installé et la cible du lien; un manifeste à jour avec un kit physique périmé retourne le statut de réparation 21; ne jamais annoncer « déjà à jour » dans ce cas, pour Codex et Claude | La source distante est simulée par la fixture |
| B-02 | `tests/test-pending-question-hook.sh` | runtime avec une décision utilisateur pendante | Autoriser la lecture seule; refuser une édition et une commande composée qui mutent le projet, pour Codex et Claude | Test de hook local, sans affichage natif du questionnaire |
| B-02 | `tests/test-interactive-response.sh` | création, répétition, résolution et nouvelle demande distincte | Persister la clé, l’identifiant et les choix; rejouer la même question sans la remplacer; enregistrer la réponse et l’état résolu; refuser la réutilisation de la clé résolue; déclencher une demande distincte après résolution; préserver les caractères spéciaux | Interface représentée par le fallback textuel; la fixture ne teste pas l’ajout d’une nouvelle clé pendant qu’une autre question reste pendante |
| B-02 | `tests/test-session-isolation.sh` | scripts et politiques des deux kits | Vérifier syntaxe, identifiant de Goal natif, détection d’une liaison à une autre branche et présence du contrat d’isolation | Vérification de contrat source, sans deux sessions natives concurrentes |
| B-03 | `tests/test-terminal-runtime-canonicalization.sh` | runtime terminal complet, incomplet, en prose ou avec SHA CI discordant | Vérifier champs terminaux canoniques; diagnostics des champs CI absents; refuser une prose à la place du statut; exiger égalité du SHA vérifié et du commit poussé | Fixtures locales, sans PR ni CI distante réelle |
| B-03 | `tests/test-stop-preserves-runtime-lock.sh` | runtime bloqué et cas où le garde signale ci_status absent | Autoriser l’arrêt dans le cas prévu; transmettre le diagnostic du garde; conserver le verrou runtime dans les deux cas, pour Codex et Claude | Ne prouve pas l’idempotence de plusieurs arrêts avec toutes les preuves complètes |
| B-03 | `tests/test-hook-recovery-scenarios.sh` | commandes de récupération autorisées et commande de promotion protégée | Vérifier la syntaxe du helper et du hook; accepter les six commandes de récupération listées par le test; refuser `git push origin main` | Test local du classifieur de commandes, sans appel du moteur natif |

## Métriques absentes

| Mesure | État | Motif |
|---|---|---|
| Client Codex et modèle réels | NOT MEASURED | Ce replay exécute les scripts du dépôt, pas une tâche pilotée par le client/modèle. |
| Client Claude Code et modèle réels | NOT MEASURED | Aucun client Claude n'est lancé dans ce replay. |
| Tokens d'entrée/sortie | NOT MEASURED | Aucun compteur client/modèle du run n'est exposé par ces commandes. |
| Temps actif / attente d'un agent | NOT MEASURED | Les scripts locaux n'émettent pas ces événements. |
| Appels d'outils et relances, y compris les processus de fixture | NOT MEASURED | Les suites comptent les contrats/tests, pas les appels d'outils ou leurs relances. |
| Interventions humaines | NOT MEASURED | Aucun parcours natif utilisateur n'est exécuté. |
| CPU/RSS propres à chaque scénario | NOT MEASURED | Les mesures de ressources disponibles concernent seulement la suite shell complète. |
| Croissance du stockage local temporaire | NOT MEASURED | Aucune mesure avant/après des répertoires temporaires n'a été collectée. |
| Stockage/rétention GitHub Actions | PARTIELLEMENT MESURÉ | Les runs #1771 et #251 associés au commit V2.1.24 ont chacun 0 artefact et 0 octet téléversé. Le stockage du replay local, des caches et des logs reste NOT MEASURED. |
| Qualité comparative V2/V3 | NOT PROVEN | Aucun candidat V3 n'a encore exécuté les mêmes tâches et le même barème. |

Les valeurs absentes ne valent pas zéro. Elles ne servent pas à annoncer une économie, une amélioration de qualité ou une comparaison des agents.

## Mesure des artefacts Actions associés au commit V2.1.24

Cette observation concerne les runs Actions déclenchés par le push de la baseline, pas les suites locales rejouées le 30 décembre.

| Run | Workflow | SHA de tête | Résultat | Artefacts téléversés | Taille téléversée |
|---|---|---|---|---:|---:|
| #1771 | Validate starter kits | `5d18f9e94bfba0a95d2140b8319737af38f1f8d6` | success | 0 | 0 octet |
| #251 | Publish release and repository about | `5d18f9e94bfba0a95d2140b8319737af38f1f8d6` | success | 0 | 0 octet |

Les listes d’artefacts des deux runs sont vides. Aucun nombre de jours de rétention n’est donc applicable aux artefacts uploadés. La taille des caches, des logs Actions et du stockage général du dépôt n’est pas mesurée par cette observation.

## Artefacts et reproductibilité

Les relevés structurés, sorties brutes conservées et scénarios sont versionnés dans `docs/v3/evidence/` :

- `V3-002-targeted-runs.json` : commandes, durée, code de sortie et sortie capturée pour chacun des neuf replays, plus le run Python mesuré.
- `V3-002-shell-suite.log` : sortie brute de la suite shell mesurée, avec résumé 74/74.
- `V3-002-shell-measurement.json` : horodatage, environnement, durée, CPU, RSS, code de sortie et sortie brute du run mesuré.
- `V3-002-python-suite.log` : sortie brute du run Python mesuré, avec résumé 59/59.
- `V3-002-python-measurement.json` : horodatage, environnement, durée externe, durée unittest, code et sortie du même run.

Le journal shell versionné est un run de validation séparé de la collecte de ressources; il confirme les mêmes 74 contrats et 0 échec. La collecte de ressources est consignée ci-dessus avec sa méthode et sa portée. Tous les artefacts identifient la baseline V2.1.24; ils ne constituent pas une preuve native Codex/Claude ou distante.

## Lecture et limites

- Les suites donnent une référence locale reproductible pour ces commandes et cet environnement.
- Les durées affichées sont des observations uniques, pas une distribution, un objectif ou une promesse.
- Les tests stubés restent des preuves locales. Ils ne démontrent ni service distant disponible, ni interface native utilisée, ni déploiement.
- Les octets de fichiers suivis décrivent le checkout source et non l'espace disque total d'une installation shared.
- Le comportement d'idempotence de plusieurs appels Stop avec preuves complètes reste `NOT_PROVEN` dans ces scénarios.

V3-042 devra appliquer le protocole à V2 et à un SHA V3, observer les clients/modèles réels, répéter les scénarios selon le plan fixé, contrôler l'équivalence de qualité et rattacher tout artefact CI à son run. Aucun gain chiffré n'est annoncé avant cette comparaison.
