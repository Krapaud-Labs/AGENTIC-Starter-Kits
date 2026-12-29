# V3-001  :  Matrice structurelle des 19 agents

Baseline : SHA `5d18f9e94bfba0a95d2140b8319737af38f1f8d6`. Extraction TOML Codex et frontmatter Markdown Claude avec noms de fichiers `name.md`, puis fallback `name.replace('-', '_').md`.

| Identifiant logique | Fichier Claude | Contrat global | Skills Codex trouvées côté Claude | Champ Claude skills | execution_rule structuré Codex |
|---|---|---:|---|---:|---:|
| accessibilite | accessibilite.md | oui | oui | oui | oui |
| auditeur | auditeur.md | oui | oui | non | non |
| backend | backend.md | oui | oui | non | oui |
| concepteur | concepteur.md | oui | oui | non | non |
| conformite | conformite.md | oui | oui | oui | oui |
| coordinateur | coordinateur.md | oui | oui | non | non |
| cybersecurite | cybersecurite.md | oui | oui | non | oui |
| data | data.md | oui | oui | oui | oui |
| devops | devops.md | oui | oui | oui | oui |
| documentation | documentation.md | oui | oui | oui | oui |
| frontend | frontend.md | oui | oui | oui | non |
| image-generation | image-generation.md | oui | oui | oui | non |
| juriste | juriste.md | oui | oui | oui | oui |
| performance | performance.md | oui | oui | oui | oui |
| produit | produit.md | oui | oui | oui | oui |
| qa | qa.md | oui | oui | oui | oui |
| release | release.md | oui | oui | oui | oui |
| seo | seo.md | oui | oui | oui | non |
| ux-research | ux_research.md | oui | oui | oui | oui |

## Interprétation et limites

Les 19 identités sont présentes et figurent toutes dans `SPECIALIST-CONTRACTS.toml`. Pour les 19 rôles, les chemins de skills listés par Codex existent dans la distribution Claude.

Les booléens ne mesurent que des champs structurés en TOML/frontmatter. Ils ne signifient pas qu'une consigne est absente : par exemple, une règle Codex structurée peut être formulée en prose dans le corps Claude. Il faut comparer le sens de chaque instruction et son effet consommateur avant de conclure à une divergence.

Cette matrice ne compare pas encore exhaustivement mission, exclusions, modèle, effort, lecture requise, livrables et critères de fin. Elle ne prouve pas davantage que chaque runtime consomme ces valeurs comme attendu. Aucun verdict de parité complète n'est posé.
