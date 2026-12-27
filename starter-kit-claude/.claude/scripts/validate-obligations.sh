#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config="$(cd "$script_dir/.." && pwd)"
source "$script_dir/resolve-project-root.sh"
config="$(kit_resolve_config_root "$config")"
mode="${1:---if-present}"
case "$mode" in
  --if-present|--require-active|--pre-push) ;;
  *) echo "ECHEC OBLIGATIONS: mode invalide: $mode"; exit 2 ;;
esac

work_items_dir="$config/work-items"
state="$config/RUNTIME-STATE.md"
current_item="$(sed -n 's/^- current_work_item_id:[[:space:]]*//p' "$state" 2>/dev/null | head -1 || true)"
active=""
if [ -n "$current_item" ] && [ "$current_item" != "none" ]; then
  candidate="$work_items_dir/$current_item"
  if [ -f "$candidate/brief.md" ]; then
    active="$candidate"
  fi
fi

goal_status="$(sed -n 's/^- goal_status:[[:space:]]*//p' "$state" 2>/dev/null | tail -1 || true)"
if [ "$mode" = "--if-present" ] && [[ "$goal_status" =~ ^(cancelled|none|not-required)$ ]]; then
  echo "Validation obligations ignorée: aucun Goal actif pour ce work item ($goal_status)"
  exit 0
fi

if [ -z "$active" ]; then
  active_items=()
  while IFS= read -r brief; do
    if grep -Fq '| Statut | in-progress |' "$brief"; then
      active_items+=("$(dirname "$brief")")
    fi
  done < <(find "$work_items_dir" -mindepth 2 -maxdepth 2 -type f -name brief.md 2>/dev/null | sort)
  if [ "${#active_items[@]}" -gt 1 ]; then
    echo "ECHEC OBLIGATIONS: plusieurs work items actifs; current_work_item_id doit désigner exactement le work item courant" >&2
    exit 1
  fi
  if [ "${#active_items[@]}" -eq 1 ]; then
    active="${active_items[0]}"
  fi
fi

if [ -z "$active" ]; then
  if [ "$mode" = "--require-active" ]; then
    echo "ECHEC OBLIGATIONS: aucun work item actif; current_work_item_id=${current_item:-absent}" >&2
    exit 1
  fi
  echo "Validation obligations ignorée: aucun work item actif"
  exit 0
fi

register="$active/obligations.tsv"
if [ ! -f "$register" ]; then
  template="$config/templates/obligation-register.tsv"
  if [ -f "$template" ] && [ -w "$active" ]; then
    cp "$template" "$register" || { echo "ECHEC OBLIGATIONS: impossible de migrer le registre depuis le schéma canonique" >&2; exit 1; }
    echo "OBLIGATIONS: registre legacy initialisé depuis le schéma canonique pour $(basename "$active")"
  else
    echo "ECHEC OBLIGATIONS: registre absent et modèle canonique indisponible: $register" >&2
    exit 1
  fi
fi

required="intake-gate design-gate scope-gate validation-gate documentation-gate integration-gate audit-gate delivery-gate"
seen=" "
fail=0
line_number=0
while IFS=$'\t' read -r gate owner trigger status evidence next_check extra; do
  line_number=$((line_number + 1))
  [ "$line_number" -eq 1 ] && continue
  [ -n "$gate" ] || continue
  case " $required " in *" $gate "*) ;; *) echo "ECHEC OBLIGATIONS: porte inconnue $gate"; fail=1; continue ;; esac
  case "$seen" in *" $gate "*) echo "ECHEC OBLIGATIONS: porte dupliquée $gate"; fail=1 ;; esac
  seen="$seen$gate "
  [ -n "$owner" ] || { echo "ECHEC OBLIGATIONS: responsable absent pour $gate"; fail=1; }
  [ -n "$trigger" ] || { echo "ECHEC OBLIGATIONS: déclencheur absent pour $gate"; fail=1; }
  [ -n "$next_check" ] || { echo "ECHEC OBLIGATIONS: prochaine vérification absente pour $gate"; fail=1; }
  case "$status" in
    verified|not-applicable)
      if [ -z "$evidence" ] || [ "$evidence" = "not-collected" ]; then
        echo "ECHEC OBLIGATIONS: preuve absente pour $gate ($status)"; fail=1
      fi
      ;;
    pending)
      case "$mode:$gate" in
        --pre-push:integration-gate|--pre-push:delivery-gate)
          echo "Porte post-push conservée en attente: $gate"
          ;;
        *) echo "ECHEC OBLIGATIONS: $gate reste $status"; fail=1 ;;
      esac
      ;;
    running|needs-review|blocked)
      echo "ECHEC OBLIGATIONS: $gate reste $status"
      fail=1
      ;;
    *) echo "ECHEC OBLIGATIONS: statut invalide pour $gate: $status"; fail=1 ;;
  esac
done < "$register"

for gate in $required; do
  case "$seen" in *" $gate "*) ;; *) echo "ECHEC OBLIGATIONS: porte manquante $gate"; fail=1 ;; esac
done

[ "$fail" -eq 0 ] || exit 1
echo "Validation obligations OK: $(basename "$active")"
