# Politique d'efficacité d'exécution

Appliquer la politique commune située dans `docs/policies/EXECUTION-EFFICIENCY-POLICY.md`. Chaque demande reçoit un mode parmi `intake-fast`, `quick-fix`, `feature`, `global-feature` et `audit`. Une carte ou feature utilise un plan unique, une branche unique et une PR finale unique. Les agents spécialisés sont activés dans le même cycle, leurs lots sont non recouvrants, les audits sont consolidés et les revalidations identiques sont interdites sans changement d'état.

Déclarer dans `RUNTIME-STATE.md` `orchestration_mode`, `work_item_mode`, `audit_requested`, `max_correction_cycles=2` et `max_full_audits=1`. Les modes rapides n'activent pas la matrice exhaustive. `audit` seul l'active par défaut.

Appliquer aussi le contrat 2.1 en quatre phases `discover`, `build`, `verify`, `deliver`. Une phase validée ne revient pas en arrière sans changement d'état prouvé.

Le Coordinateur doit exécuter une passe d'inventaire, une passe de correction groupée et une revalidation finale. Il limite chaque agent à une relance, change d'approche après deux échecs identiques et poursuit les actions autonomes sans demander « continue » ou une confirmation intermédiaire déjà autorisée.

Les audits lourds de rendu, responsive, accessibilité, performance et navigateur sont différés jusqu'à la fin du lot d'implémentation. Pendant le développement, seuls les contrôles rapides nécessaires pour éviter une régression immédiate sont autorisés. Une passe anticipée n'est permise que si l'utilisateur la demande, si un risque critique doit être tranché avant de continuer, ou si une preuve locale est indispensable pour choisir l'implémentation. Cette exception doit être inscrite dans le plan du Goal.
