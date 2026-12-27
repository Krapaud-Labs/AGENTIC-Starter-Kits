# Audit des reprises et clôtures

## Objet

Cet audit couvre les dix familles d'incidents observées dans Codex et Claude Code. Les fils Skkup ont servi de corpus de reproduction; aucun projet Skkup, Goal, déploiement ou donnée produit n'a été modifié.

Les correctifs restent des contrôles du kit. Ils distinguent un défaut local réparable, une attente utilisateur réellement nécessaire et une preuve externe non disponible. Une attente humaine authentique reste visible et ne devient jamais une approbation implicite.

## Résultats

| Famille | Cause vérifiée | Correction | Vérification locale |
|---|---|---|---|
| Clôture et boucles Stop | Les valeurs terminales et leurs preuves pouvaient diverger, et Stop ne transmettait pas toujours le diagnostic exact. | La finalisation reste canonique et idempotente; le PASS CI doit citer le SHA livré et une preuve. Stop transmet la sortie du garde et préserve tout verrou dont le propriétaire est inconnu. | `test-terminal-runtime-canonicalization.sh`, `test-stop-preserves-runtime-lock.sh`, `test-executable-gates.sh` |
| Goal natif, runtime et work item | Les anciens work items actifs pouvaient rendre la sélection ambiguë; une clôture pouvait relire la mauvaise tâche. | `current_work_item_id` est persistant, mis à jour à la création et prioritaire à la reprise. La clôture inspecte encore son registre après la fin de la carte. | `test-native-goal-recovery.sh`, `test-obligation-current-work-item.sh`, `test-runtime-legacy-read.sh` |
| Synchronisation shared | Un manifeste à jour pouvait masquer un dossier partagé absent, périmé ou relié à une autre cible. | Le succès exige une version physique, un manifeste du kit, un point d'entrée et une cible cohérents; le synchroniseur résout son propre lien, refuse une archive dont la version diverge et active le vrai dossier shared versionné en gardant un lien de compatibilité; le runtime consommateur reste isolé. Le fallback reste local et borné. | `test-sync-installed-snapshot.sh`, `test-sync-archive-version-match.sh`, `test-sync-shared-release-path.sh`, `test-sync-diagnostics.sh`, `test-session-sync-timeout.sh` |
| Point d'entrée symbolique | L'édition d'un lien ou d'une cible inattendue peut échouer ou toucher un fichier hors registre. | Le script résout son installation, répare uniquement une cible shared connue et sort sans écriture quand le marqueur est déjà aligné. | `test-entrypoint-symlink-repair.sh` |
| Verrous et coût de démarrage | Un propriétaire illisible peut être confondu avec un verrou périmé; les historiques volumineux alourdissent le hash. | Les verrous actifs ou ambigus sont conservés; l'empreinte SessionStart se limite aux contrats du kit et invalide le cache sur changement pertinent. | `test-session-lock-recovery.sh`, `test-session-start-cache-scope.sh`, `test-sync-backup-isolation.sh` |
| Agents spécialistes et accès | Un rôle planifié pouvait ne pas correspondre à un agent actif ou à un rapport récupérable. | Le plan exige identifiants, affectations disjointes et rapports vérifiables; la récupération ne relance pas en boucle et les tâches indépendantes restent exécutables. | `test-specialist-delegation.sh`, `test-specialist-role-boundaries.sh`, `test-subagent-report-recovery.sh`, `test-tool-recovery-policy.sh` |
| Registre des obligations | Plusieurs items actifs ou un registre absent pouvaient bloquer sans sélectionner la tâche courante; un Goal terminé pouvait ignorer des portes ouvertes. | Sélection déterministe par pointeur; migration du registre depuis le modèle canonique; les obligations du work item courant sont contrôlées jusqu'à la clôture. | `test-obligation-current-work-item.sh`, `test-executable-gates.sh` |
| Isolation worktree | Le chemin du kit shared pouvait être pris pour la racine du dépôt produit. | Les scripts séparent la racine du kit, la racine projet et le worktree déterminé par Git. | `test-worktree-root-routing.sh` |
| Restrictions et outils indisponibles | Une commande refusée, un outil absent ou une erreur réseau pouvait être répétée sans alternative ni diagnostic exploitable. | Vérification des capacités, essais bornés, fallback réellement vérifiable et séparation explicite entre `PROVEN` et `NOT PROVEN`. Aucune protection d'environnement n'est contournée. | `test-permission-request.sh`, `test-tool-recovery-policy.sh`, `test-external-evidence.sh`, `test-session-start-offline.sh` |
| Annulation et nouvelle demande | Une tâche annulée ou en pause pouvait interférer avec une demande indépendante ou être présentée comme livrée. | L'annulation explicitement demandée possède un état local terminal idempotent, distinct de `complete`; la réconciliation ne réactive pas le Goal natif et n'en invente pas le statut. | `test-cancelled-goal-terminal.sh`, `test-pending-question-hook.sh`, `test-interactive-response.sh` |

## Portée de la preuve

Les tests cités sont des scénarios isolés des deux kits. Ils ne prouvent pas qu'une intégration native Codex ou Claude relancera un Goal après la fin de son propre tour, ni qu'un accès externe, un service de préproduction ou un approbateur humain existe. Dans ces cas, le kit doit enregistrer l'attente précise, fournir le diagnostic et poursuivre les tâches indépendantes, sans simuler la preuve manquante.

Le statut de CI distante, de branche ou de PR est distinct du résultat de ces tests locaux. Une promotion ou publication nécessite une vérification Git exploitable et les validations distantes requises.
