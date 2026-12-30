# Fixture V3-002 `normalize_label`

Cette fixture constitue la tâche de référence minimale pour comparer le client Codex avec ou sans fichiers de kit. Le stub et les cinq tests sont identiques dans les deux configurations. Le prompt à transmettre est le contenu de `task-brief.md`.

## Exécution locale de la fixture

Copier `src/` et `tests/` dans un répertoire temporaire jetable. Pour le contrôle sans kit, ne pas ajouter de point d'entrée de kit.

Pour le contrôle V2, extraire le paquet `starter-kit-codex` du commit `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`, puis copier `src/` et `tests/` dans ce répertoire temporaire. Ajouter un cahier accepté, un profil local et un work item temporaire pour empêcher le parcours d'initialisation de remplacer la tâche.

Lancer le client natif sous la même version et avec les mêmes options, relever le SHA-256 du prompt, du stub et des tests initiaux, puis enregistrer les événements JSONL, la durée murale, les compteurs d'usage exposés, le résultat de test et les diagnostics. Ne jamais inventer un modèle ou une métrique absente.

Un run Codex non approuvé désactive la configuration projet et les serveurs MCP. Il peut vérifier un parcours de code dans un dépôt contenant les fichiers V2, mais ne prouve pas l'activation des hooks ni du kit complet. N'utiliser `--trust` que si l'utilisateur approuve explicitement cette configuration de fixture après inspection de ses hooks et effets externes.

L'état initial est volontairement incomplet. Avec le stub versionné, quatre tests échouent et `test_non_string` passe déjà, car le stub retourne `None` pour une entrée `None`. Après implémentation, les cinq tests doivent passer.
