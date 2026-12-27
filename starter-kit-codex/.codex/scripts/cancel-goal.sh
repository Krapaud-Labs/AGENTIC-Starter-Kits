#!/usr/bin/env bash
set -euo pipefail
reason="${1:-}"
[ -n "$reason" ] || { echo "Usage: cancel-goal.sh MOTIF" >&2; exit 2; }
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config="$(cd "$script_dir/.." && pwd)"
hidden="$(basename "$config")"
if root="$(git rev-parse --show-toplevel 2>/dev/null)" && [ -f "$root/$hidden/RUNTIME-STATE.md" ]; then
  state="$root/$hidden/RUNTIME-STATE.md"
else
  state="$config/RUNTIME-STATE.md"
fi
[ -s "$state" ] || { echo "ANNULATION: runtime absent" >&2; exit 1; }
python3 - "$state" "$reason" <<'PY_STATE'
from pathlib import Path
import os, re, sys, tempfile
path=Path(sys.argv[1])
reason=re.sub(r"\s+"," ",sys.argv[2]).strip()[:500]
if not reason: raise SystemExit("ANNULATION: motif vide")
lines=path.read_text(encoding="utf-8").splitlines()
values={}
for line in lines:
 m=re.match(r"^- ([A-Za-z0-9_]+):\s*(.*)$",line)
 if m: values[m.group(1)]=m.group(2).strip()
if values.get("goal_status")=="cancelled" and values.get("goal_cancellation_status")=="confirmed":
 print("ANNULATION: état déjà enregistré")
 raise SystemExit(0)
updates={
 "execution_status":"cancelled",
 "goal_status":"cancelled",
 "session_status":"completed",
 "current_action":"goal-cancelled",
 "current_work_item_id":"none",
 "next_action":"none",
 "goal_cancellation_status":"confirmed",
 "goal_cancellation_authorization":"explicit-user-request",
 "goal_cancellation_evidence":reason,
 "native_goal_cancel_status":"not-attempted",
 "native_goal_cancel_evidence":"annulation runtime locale; aucune action native prétendue",
 "pending_request_id":"cancelled",
 "pending_turn_id":"cancelled",
 "required_action_status":"cancelled",
 "last_observable_evidence":"goal-cancellation-recorded: "+reason,
}
for key,value in updates.items():
 pattern=re.compile(rf"(?m)^- {re.escape(key)}:.*$")
 if any(pattern.match(line) for line in lines):
  seen=False; output=[]
  for line in lines:
   if pattern.match(line):
    if not seen: output.append(f"- {key}: {value}"); seen=True
   else: output.append(line)
  lines=output
 else: lines.append(f"- {key}: {value}")
fd,tmp=tempfile.mkstemp(prefix=path.name+".cancel.",dir=path.parent)
with os.fdopen(fd,"w",encoding="utf-8") as f: f.write("\n".join(lines)+"\n")
os.chmod(tmp,path.stat().st_mode)
os.replace(tmp,path)
print("ANNULATION: état local terminal enregistré; le statut natif n’a pas été modifié")
PY_STATE
