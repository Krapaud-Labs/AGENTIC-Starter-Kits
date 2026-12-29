# V3-001  :  Limite vérifiée du test de parité agents

## Source et exécution

- Révision locale examinée : `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`
- Test : `tests/test-agent-contract-parity.sh`
- Résultat observé : exit 0, « Parité des contrats agents Codex et Claude: OK ».

## Couverture réellement exercée

Le test charge `starter-kit-codex/.codex/SPECIALIST-CONTRACTS.toml`, les profils de modèles Codex et chaque agent Codex. Il vérifie que chaque rôle Codex figure dans le contrat, que son profil/modèle est cohérent, que la politique de qualité est lue, que ses skills Codex existent et que l’ensemble des noms Codex correspond aux contrats.

Pour Claude, le test parcourt les fichiers `agents/*.md` et vérifie seulement que le texte contient `AGENT-QUALITY-POLICY.md`.

## Écarts entre le nom du test et la couverture

Malgré son message de sortie, le test ne compare pas :

- les champs des définitions d’agents Claude avec les rôles Codex;
- les outils, permissions, modèles, efforts, prérequis, sorties ou critères d’arrêt des deux plateformes;
- les noms Claude à l’ensemble des contrats;
- les skills Claude à celles déclarées par les rôles;
- le contenu ou la version des politiques référencées;
- le comportement d’exécution natif d’un agent sur Codex ou Claude Code.

La preuve « test PASS » établit uniquement les assertions décrites dans le paragraphe précédent. Elle ne démontre ni parité sémantique complète, ni délégation native effective.

## Décision pour V3-001

Statut : lacune de couverture reproduite par inspection du test et exécution réussie.

La matrice de migration doit distinguer :
1. parité structurelle (identifiants et chemins);
2. parité contractuelle testée;
3. différences propres à l’adaptateur;
4. comportement natif observé;
5. capacités simulées ou non vérifiées.

La correction du test appartient à une carte de migration dédiée; ce constat ne transfère aucune capacité V2 vers V3 et ne justifie pas à lui seul un changement de code dans V2.
