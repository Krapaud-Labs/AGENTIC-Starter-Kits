#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if root="$(git rev-parse --show-toplevel 2>/dev/null)" && [ -f "$root/.codex/RUNTIME-STATE.md" ]; then state="$root/.codex/RUNTIME-STATE.md"; else state="$(cd "$script_dir/.." && pwd)/RUNTIME-STATE.md"; fi

fail() { echo "GARDE REPONSE: $*" >&2; exit 1; }
[ -f "$state" ] || fail "RUNTIME-STATE.md absent"
finalizer="$script_dir/finalize-runtime-state.sh"
[ -x "$finalizer" ] && bash "$finalizer" "$state" >/dev/null
"$script_dir/guard-repeated-blocker.sh" || fail "même blocage répété sans changement d'approche"

value() {
  awk -v key="$1" '
    {
      line = $0
      sub(/^[[:space:]]*-[[:space:]]*/, "", line)
      if (line ~ ("^" key ":[[:space:]]*")) {
        sub("^" key ":[[:space:]]*", "", line)
        result = line
      }
    }
    END { print result }
  ' "$state"
}
status="$(value execution_status)"
next="$(value next_action)"
open="$(value open_checklist_items)"
evidence="$(value last_observable_evidence)"
ci="$(value ci_status)"; trello="$(value trello_sync_status)"
attempts="$(value attempt_count)"; max_attempts="$(value max_attempts)"; redundant="$(value redundant_confirmation_requested)"
required="$(value required_action_status)"; budget="$(value budget_status)"; environment="$(value environment_status)"; shutdown="$(value environment_shutdown_status)"; pending_request="$(value pending_request_id)"; pending_turn="$(value pending_turn_id)"
goal_status="$(value goal_status)"; goal_delivery="$(value goal_delivery_status)"; integration_branch="$(value integration_branch)"; pushed_commit="$(value pushed_integration_commit)"; remote_evidence="$(value integration_remote_evidence)"; pr_status="$(value pull_request_status)"
agents_created="$(value goal_agents_created)"; agent_evidence="$(value goal_agent_evidence)"
turn_status="$(value last_turn_status)"; tool_failures="$(value tool_failures)"; session_status="$(value session_status)"; audit_required="$(value exhaustive_audit_required)"

case "$status" in
  waiting-for-user)
    [[ "$(value pending_request_id)" != "none" && "$(value required_action_status)" == "pending" ]] || fail "questionnaire utilisateur incomplet"
    echo "Garde réponse OK: réponse utilisateur attendue"
    exit 0
    ;;
  cancelled)
    [[ "$goal_status" == "cancelled" ]] || fail "annulation runtime incohérente"
    [[ "$(value goal_cancellation_status)" == "confirmed" ]] || fail "annulation sans enregistrement canonique"
    [[ "$(value goal_cancellation_authorization)" == "explicit-user-request" ]] || fail "annulation sans demande utilisateur explicite"
    [[ -n "$(value goal_cancellation_evidence)" && "$(value goal_cancellation_evidence)" != *"A_COMPLETER"* ]] || fail "motif d’annulation absent"
    [[ "$(value native_goal_cancel_status)" =~ ^(cancelled|paused|unsupported|not-attempted|not-required)$ ]] || fail "état de l’annulation native absent ou invalide"
    [[ -n "$(value native_goal_cancel_evidence)" ]] || fail "preuve de l’état natif après annulation absente"
    [[ "$next" == "none" && "$session_status" == "completed" ]] || fail "état runtime non terminal après annulation"
    [[ "$pending_request" =~ ^(none|resolved|cancelled)$ && "$pending_turn" =~ ^(none|resolved|cancelled)$ ]] || fail "demande utilisateur encore ouverte après annulation"
    [[ "$required" =~ ^(none|resolved|cancelled|not-required)$ ]] || fail "action requise encore ouverte après annulation"
    echo "Garde réponse OK: Goal annulé, sans le présenter comme livré"
    exit 0
    ;;
  complete)
    audit_guard="$script_dir/validate-exhaustive-audit.sh"
    if [[ "$audit_required" =~ ^(yes|true|exhaustive)$ ]] && [ -x "$audit_guard" ]; then bash "$audit_guard" "$state" || fail "audit exhaustif requis mais non vérifié"; fi
    [[ "$(value pending_request_id)" =~ ^(none|resolved)$ && "$(value required_action_status)" =~ ^(none|resolved|not-required)$ ]] || fail "demande utilisateur encore en attente"
    if [[ "$goal_status" != "none" && "$goal_status" != "not-required" ]]; then
      [[ "$goal_status" == "complete" ]] || fail "goal encore actif: $goal_status"
      [[ "$goal_delivery" == "verified" ]] || fail "livraison du goal non prouvée: $goal_delivery"
      [[ "$integration_branch" =~ ^(dev|develop)$ ]] || fail "branche d'intégration absente ou invalide: $integration_branch"
      [[ -n "$pushed_commit" && "$pushed_commit" != "none" && "$pushed_commit" != *"A_COMPLETER"* ]] || fail "commit poussé vers l'intégration absent"
      [[ "$pr_status" == "verified" ]] || fail "PR d'intégration non fusionnée ou branche distante non relue: $pr_status"
      [[ -n "$remote_evidence" && "$remote_evidence" != "none" && "$remote_evidence" != *"A_COMPLETER"* ]] || fail "preuve de mise à jour de la branche distante absente"
      [[ -n "$agents_created" && "$agents_created" != "none" && "$agents_created" != *"A_COMPLETER"* ]] || fail "agents du Goal non enregistrés"
      [[ -n "$agent_evidence" && "$agent_evidence" != "none" && "$agent_evidence" != *"A_COMPLETER"* ]] || fail "preuves des livrables agents absentes"
    fi
    [[ "$next" =~ ^(none|aucune|aucun)$ ]] || fail "next_action reste ouverte: $next"
    [[ "$open" =~ ^(0|none|aucune|aucun)$ ]] || fail "open_checklist_items non nul: $open"
    [[ -n "$evidence" && "$evidence" != *"A_COMPLETER"* ]] || fail "last_observable_evidence absente"
    [[ "$ci" =~ ^(success|verified|not-applicable)$ ]] || fail "CI non prouvée: $ci"
    [[ "$trello" =~ ^(verified|disabled|not-applicable)$ ]] || fail "Trello non relu: $trello"
    [[ "$attempts" =~ ^[0-9]+$ && "$max_attempts" =~ ^[0-9]+$ && "$attempts" -le "$max_attempts" ]] || fail "limite de tentatives dépassée"
    [[ "$redundant" != "yes" ]] || fail "confirmation redondante enregistrée"
    [[ "$required" =~ ^(none|resolved|not-required)$ ]] || fail "action requise non traitée: $required"
    [[ "$budget" =~ ^(not-applicable|within-limit|verified)$ ]] || fail "budget non vérifié: $budget"
    [[ "$environment" =~ ^(not-required|connected|safe|stopped)$ ]] || fail "environnement non vérifié: $environment"
    [[ "$shutdown" =~ ^(not-required|safe|complete)$ ]] || fail "arrêt environnement non vérifié: $shutdown"
    [[ "$pending_request" =~ ^(none|resolved)$ && "$pending_turn" =~ ^(none|resolved)$ ]] || fail "requête ou tour encore en attente"
    [[ "$turn_status" =~ ^(completed|verified|not-applicable)$ ]] || fail "dernier tour non vérifié: $turn_status"
    [[ "$tool_failures" =~ ^0$ ]] || fail "échec outil non traité: $tool_failures"
    [[ "$session_status" =~ ^(idle|completed|not-required)$ ]] || fail "session non vérifiée: $session_status"
    obligations="$script_dir/validate-obligations.sh"
    if [ -x "$obligations" ]; then
      bash "$obligations" --if-present >/dev/null || fail "obligations non vérifiées"
    fi
    ;;
  needs-review|blocked)
    [[ -n "$evidence" && "$evidence" != *"A_COMPLETER"* ]] || fail "preuve obligatoire absente pour $status"
    [[ -n "$next" && ! "$next" =~ ^(none|aucune|aucun)$ ]] || fail "next_action absente pour $status"
    recovery="$script_dir/verify-recovery-state.sh"
    [ -x "$recovery" ] && bash "$recovery" || fail "blocage récupérable ou état de reprise invalide"
    reporter="$script_dir/report-kit-blocker.sh"
    if [ -x "$reporter" ]; then
      severity=normal; [ "$status" = blocked ] && severity=bloquant
      details="execution_status=$status; goal_status=$goal_status; current_action=$status; next_action=$next; last_observable_evidence=$evidence; required_action_status=$required; budget_status=$budget; pending_request_id=$pending_request"
      KIT_REPORT_FAIL_ON_BLOCKING=0 bash "$reporter" --severity "$severity" --summary "Garde agentique $severity" --details "$details" >/dev/null 2>&1 || true
    fi
    ;;
  running|waiting-ci) fail "état non terminal: $status" ;;
  *) fail "execution_status absent ou invalide: ${status:-absent}" ;;
esac

echo "Garde réponse OK: état terminal $status"
