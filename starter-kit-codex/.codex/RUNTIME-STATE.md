# État d’exécution agentique

## Identité

- current_work_item_id: none
- Projet : [[A_COMPLETER]]
- Work item actif : [[A_COMPLETER]]
- Dernière mise à jour : [[A_COMPLETER]]
- Responsable : Coordinateur
- execution_session: [[A_COMPLETER]]
- execution_status: running
- active_card: [[A_COMPLETER]]
- current_action: [[A_COMPLETER]]
- next_action: [[A_COMPLETER]]
- recovery_trigger: none
- open_checklist_items: [[A_COMPLETER]]
- last_observable_evidence: [[A_COMPLETER]]
- ci_status: not-applicable
- trello_sync_status: disabled
- attempt_count: 0
- max_attempts: 3
- redundant_confirmation_requested: no
- goal_status: none
- goal_execution_mode: local-fallback
- work_item_mode: quick-fix
- exhaustive_audit_required: no
- goal_objective: [[A_COMPLETER]]
- goal_verification: [[A_COMPLETER]]
- goal_constraints: [[A_COMPLETER]]
- goal_budget: [[A_COMPLETER]]
- goal_blocked_condition: [[A_COMPLETER]]
- goal_session_id: none
<!-- native_goal_status accepts active, unavailable, complete, blocked, budget-limited, paused -->
- native_goal_status: unavailable
- native_goal_id: none
- native_goal_evidence: [[A_COMPLETER]]
- native_goal_blocked_condition: none
- native_goal_pause_origin: unknown
- goal_cancellation_status: not-required
- goal_cancellation_authorization: not-required
- goal_cancellation_evidence: none
- native_goal_cancel_status: not-required
- native_goal_cancel_evidence: none
- goal_delivery_status: not-required
- goal_delegation_plan: [[A_COMPLETER]]
- goal_agents_created: none
- goal_agent_assignments: none
- goal_agent_evidence: none
- integration_branch: none
- pushed_integration_commit: none
- integration_remote_evidence: none
- pull_request_status: not-required
- required_action_type: none
- required_action_id: none
- required_action_status: none
- last_session_event_id: none
- last_persisted_item_id: none
- reconnect_attempts: 0
- pending_request_id: none
- pending_request_key: none
- pending_request_delivery_status: not-required
- pending_request_delivery_evidence: none
- pending_request_created_at: none
- pending_request_choice_labels: none
- last_resolved_request_id: none
- pending_turn_id: none
- environment_status: not-required
- environment_shutdown_status: not-required
- browser_session_status: not-required
- browser_session_id: none
- browser_open_tabs: none
- browser_last_action: none
- browser_shutdown_evidence: none
- budget_status: not-applicable
- trace_id: none
- artifact_manifest: none
- webhook_event_id: none
- last_turn_id: none
- last_turn_status: not-applicable
- tool_failures: 0
- session_status: not-required

## Cycle

- Étape : intake | questionnaire | onboarding | conception | planning | implementation | validation | audit | delivery | maintenance | blocked
- Prochaine action autorisée : [[A_COMPLETER]]
- État d’échéance : none | time-gated | ready-to-resume
- Reprise prévue : [[A_COMPLETER]]
- Raison de la pause : [[A_COMPLETER]]
- Dernière action réalisée : [[A_COMPLETER]]

## Registre d obligations

- Obligations ouvertes : [[A_COMPLETER]]
- Portes vérifiées : [[A_COMPLETER]]
- Portes non vérifiées : [[A_COMPLETER]]
- Dernière preuve observable : [[A_COMPLETER]]
- État CI : unknown | running | passed | failed | not-applicable
- État des intégrations : [[A_COMPLETER]]

## Reprise

- Dernier commit : [[A_COMPLETER]]
- Branche : [[A_COMPLETER]]
- Fichiers modifiés : [[A_COMPLETER]]
- Tests exécutés : [[A_COMPLETER]]
- Résultats : [[A_COMPLETER]]
- Erreurs ouvertes : [[A_COMPLETER]]
- Tentatives de récupération : 0 / 3
- Sources consultées : [[A_COMPLETER]]

## Décisions et limites

- Décisions réversibles prises : [[A_COMPLETER]]
- Questions réellement bloquantes : [[A_COMPLETER]]
- Risques résiduels : [[A_COMPLETER]]
- Reprise possible sans nouvelle confirmation : oui | non

## Historique des checkpoints

Les événements détaillés sont conservés dans `runtime-events.log`. Utiliser `scripts/checkpoint.sh` après chaque étape, erreur, reprise ou blocage.
