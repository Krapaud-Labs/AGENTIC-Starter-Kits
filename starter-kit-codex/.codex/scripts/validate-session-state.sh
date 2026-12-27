#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if root="$(git rev-parse --show-toplevel 2>/dev/null)" && [ -f "$root/.codex/RUNTIME-STATE.md" ]; then state="$root/.codex/RUNTIME-STATE.md"; else state="$(cd "$script_dir/.." && pwd)/RUNTIME-STATE.md"; fi
[ -f "$state" ] || { echo "SESSION: RUNTIME-STATE.md absent" >&2; exit 1; }
schema="$script_dir/validate-runtime-schema.sh"
[ -x "$schema" ] && bash "$schema" "$state"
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
for key in execution_status next_action last_observable_evidence required_action_status pending_request_id pending_turn_id budget_status environment_status session_status native_goal_status native_goal_id native_goal_evidence; do
  v="$(value "$key")"
  [ -n "$v" ] && [[ "$v" != *A_COMPLETER* ]] || { echo "SESSION: champ absent ou incomplet: $key" >&2; exit 1; }
done
if [ "$(value execution_status)" = "complete" ]; then
  case "$(value pending_request_id):$(value required_action_status)" in
    none:none|none:resolved|resolved:none|resolved:resolved) ;;
    *) echo "SESSION: Goal terminal avec une demande utilisateur en attente" >&2; exit 1 ;;
  esac
fi
execution="$(value execution_status)"
case "$execution" in running|waiting-ci|waiting-for-user|needs-review|blocked|paused|complete|cancelled) ;; *) echo "SESSION: execution_status invalide: $execution" >&2; exit 1 ;; esac
if [ "$execution" = "waiting-for-user" ]; then
  [ "$(value pending_request_id)" != "none" ] || { echo "SESSION: questionnaire sans identifiant" >&2; exit 1; }
  [ "$(value required_action_status)" = "pending" ] || { echo "SESSION: questionnaire sans réponse attendue" >&2; exit 1; }
  [ "$(value pending_request_key)" = "$(value pending_request_id)" ] || { echo "SESSION: clé de demande utilisateur incohérente" >&2; exit 1; }
  [[ "$(value pending_request_delivery_status)" =~ ^(persisted-awaiting-delivery|interactive-delivered|text-fallback-emitted)$ ]] || { echo "SESSION: demande utilisateur non délivrée" >&2; exit 1; }
  [ -n "$(value pending_request_question)" ] && [ -n "$(value pending_request_choices)" ] || { echo "SESSION: question persistée incomplète" >&2; exit 1; }
fi
if [ "$execution" = "cancelled" ]; then
  [ "$(value goal_status)" = cancelled ] || { echo "SESSION: annulation avec goal_status incohérent" >&2; exit 1; }
  [ "$(value goal_cancellation_status)" = confirmed ] || { echo "SESSION: annulation sans statut confirmé" >&2; exit 1; }
  [ "$(value goal_cancellation_authorization)" = explicit-user-request ] || { echo "SESSION: annulation sans demande utilisateur explicite" >&2; exit 1; }
  [ -n "$(value goal_cancellation_evidence)" ] || { echo "SESSION: annulation sans motif enregistré" >&2; exit 1; }
fi
native_status="$(value native_goal_status)"
native_id="$(value native_goal_id)"
native_evidence="$(value native_goal_evidence)"
native_blocked_condition="$(value native_goal_blocked_condition)"
goal_mode="$(value goal_execution_mode)"
case "$native_status" in
  active) [ "$native_id" != "none" ] && [ -n "$native_evidence" ] || { echo "SESSION: Goal natif actif sans identifiant ou preuve" >&2; exit 1; } ;;
  complete) [ "$(value execution_status)" = complete ] && [ "$(value goal_status)" = complete ] && [ "$native_id" != "none" ] && [ -n "$native_evidence" ] || { echo "SESSION: Goal natif terminé sans clôture runtime/Goal, identifiant ou preuve" >&2; exit 1; } ;;
  unavailable) [ -n "$native_evidence" ] || { echo "SESSION: indisponibilité native sans preuve" >&2; exit 1; }; [ -z "$goal_mode" ] || [ "$goal_mode" = local-fallback ] || { echo "SESSION: Goal natif indisponible déclaré à tort comme mode natif" >&2; exit 1; } ;;
  blocked|budget-limited) [ "$native_id" != "none" ] && [ -n "$native_evidence" ] && [ -n "$native_blocked_condition" ] || { echo "SESSION: Goal natif arrêté sans identifiant, preuve ou cause séparée" >&2; exit 1; }; [ -z "$goal_mode" ] || [ "$goal_mode" = local-fallback ] || { echo "SESSION: Goal natif arrêté déclaré à tort comme mode natif" >&2; exit 1; } ;;
  paused) [ "$native_id" != "none" ] && [ -n "$native_evidence" ] || { echo "SESSION: Goal natif en pause sans identifiant ou preuve" >&2; exit 1; }; if [ "$(value native_goal_pause_origin)" = user ]; then [ "$execution" = paused ] && [ "$goal_mode" != local-fallback ] || { echo "SESSION: pause utilisateur explicite non respectée" >&2; exit 1; }; fi ;;
  *) echo "SESSION: native_goal_status invalide: $native_status" >&2; exit 1 ;;
esac
echo "État de session lisible et complet"
