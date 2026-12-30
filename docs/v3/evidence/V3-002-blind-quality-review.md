# Revue qualité aveugle des sorties Codex

## Méthode

Deux sorties de code et leurs tests ont été copiés sous les noms neutres `candidate-a` et `candidate-b`. Le reviewer a reçu les exigences fonctionnelles sans les étiquettes « sans kit » et « fichiers V2 présents ». Le même reviewer a exécuté les deux suites et quelques sondes supplémentaires.

Le questionnaire détaillé, le barème item par item et une trace de la session de revue n'ont pas été conservés. Le résultat est donc une appréciation indépendante ponctuelle dont les candidats et les empreintes sont vérifiables, mais la procédure de notation n'est pas entièrement reproductible.

Les candidats proviennent des deux runs Codex CLI appariés décrits dans `V3-002-V2-BASELINE.md`. Le run V2 avait les fichiers V2.1.24 présents, mais la configuration projet non approuvée était désactivée. Cette revue ne constitue donc pas une évaluation du comportement complet du kit.

## Résultat

- **Correction :** les deux implémentations satisfont les exigences et passent leurs tests.
- **Qualité d’implémentation :** équivalente dans cette paire. Aucune différence significative de lisibilité ou de correction n’a été relevée.
- **Couverture des tests :** le candidat B ajoute deux tests, avec plusieurs types non textuels et des séparateurs mixtes. Les sondes supplémentaires du reviewer passent pour les deux candidats.
- **Portée :** revue d’une paire, modèle effectif non rapporté, pas d’évaluation de masse ni de mesure causale du kit.

Le candidat A correspond au contrôle sans kit. Le candidat B correspond au run avec les fichiers V2 présents. Le fait que B contienne deux tests supplémentaires ne prouve pas que le kit les a causés, car la configuration du kit n’était pas approuvée ou activée. La baseline ne revendique donc aucune supériorité générale.

## Artefacts et empreintes

Les fichiers revus sont conservés dans les deux dossiers de candidats. La revue porte sur une paire de runs, reliée aux identifiants natifs du relevé JSON :

| Candidat aveugle | Run source | Configuration observée |
|---|---|---|
| `candidate-a` | `codex-no-kit-matched-20261230-093651Z` | Sans kit |
| `candidate-b` | `codex-v2-20261230-092851Z` | Fichiers V2.1.24 présents, configuration projet non approuvée et désactivée |

SHA-256 relevés :

| Artefact | SHA-256 |
|---|---|
| `candidate-a/src/labels.py` | `74f72a87de402d4d8c60d668e55831aae9db843a256aa2bb8345bf571398b7f8` |
| `candidate-a/tests/test_labels.py` | `5c782ff908b8658cb39106a6dae14495b5b98403de498c9505fc95df58e8c240` |
| `candidate-b/src/labels.py` | `0a78d965c794168f2973a455760ed462448fc956f1347c70df2aa5e8ba3d4228` |
| `candidate-b/tests/test_labels.py` | `04404169be0615eb0ea2b564c4c52b124a1d6964a2ee7c99286439bbbcb31c9a` |
