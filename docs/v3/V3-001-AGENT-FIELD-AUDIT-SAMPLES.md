# V3-001 — Audit de champs agents, échantillons vérifiés

## Baseline

- Révision : `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`
- Comparaison directe des sources `starter-kit-codex/.codex/agents/*.toml` et `starter-kit-claude/.claude/agents/*.md`.

## Résultats

Le cas `ux_research` n’est pas un agent manquant : Claude utilise le fichier `ux_research.md`, avec un nom frontmatter `ux-research`. Le contrat et les deux définitions utilisent cette même identité logique; l’écart est uniquement une convention de nommage de fichier.

Les contrats natifs ne portent pas les mêmes champs en frontmatter. L’inspection des rôles `ux-research` et `frontend` montre que plusieurs règles Codex sont formulées dans le corps Claude plutôt qu’en métadonnées :
- UX recherche : même mission optionnelle, compétences, politique qualité, non-auto-approbation et risques; Codex ajoute un champ `execution_rule` et `must_read` structurés.
- Frontend : Claude décrit dans le corps une composition cible, une refonte non contrainte par l’ancien arbre, l’usage final de Playwright et des critères détaillés de rendu. Codex structure plus explicitement la liste `must_read`, `must_produce`, `forbidden` et les déclencheurs d’audit final.

Ces exemples ne suffisent pas à établir les écarts des 19 agents. L’absence d’un champ YAML en frontmatter n’est pas en soi la preuve que la règle manque dans le corps; inversement, une consigne en prose n’est pas automatiquement équivalente à une valeur structurée consommée par un script.

## Décision de preuve

- Identité `ux-research` : correspondance confirmée, aucune anomalie de capacité démontrée.
- Échantillons frontend et UX : adaptation de représentation détectée; équivalence des règles non automatisée.
- Verdict global sur les 19 rôles : non établi.
- Prochaine action : tableau champ par champ pour tous les rôles, avec citations de lignes et classification « équivalent », « adaptation moteur », « divergence » ou « non prouvé ».
