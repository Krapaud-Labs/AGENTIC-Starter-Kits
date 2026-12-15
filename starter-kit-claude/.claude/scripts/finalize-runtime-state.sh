#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
state="${1:-$(cd "$script_dir/.." && pwd)/RUNTIME-STATE.md}"
[ -s "$state" ] || { echo "TERMINAL: runtime absent" >&2; exit 1; }
python3 - "$state" <<'PY'
from pathlib import Path
import os, re, shutil, sys, tempfile
path = Path(sys.argv[1])
lines = path.read_text(encoding="utf-8").splitlines()
values = {}
for line in lines:
    m = re.match(r"^- ([A-Za-z0-9_]+):\s*(.*)$", line)
    if m: values[m.group(1)] = m.group(2).strip()
def norm(value): return re.sub(r"\s+", " ", value.strip().casefold())
def canonical(key, value):
    v = norm(value)
    if key in {"execution_status", "goal_status", "native_goal_status"} and v in {"complete", "completed", "terminé", "termine", "terminée", "terminee", "achevé", "achevee", "livré", "livree"}: return "complete"
    if key == "session_status" and v in {"complete", "completed", "terminé", "termine", "terminée", "terminee"}: return "completed"
    if key == "ci_status" and (v in {"success", "verified"} or ("tous les jobs" in v and any(x in v for x in ("réussi", "reussi", "réussite", "reussite", "verte", "vert")))): return "success"
    if key == "goal_delivery_status" and (v in {"verified", "complete"} or ("fusion" in v and "ci" in v and any(x in v for x in ("réussi", "reussi", "réussite", "reussite", "verte", "vert")))): return "verified"
    if key == "pull_request_status" and (v == "verified" or ("fusion" in v or "merged" in v) and any(x in v for x in ("#", "pr", "pull request"))): return "verified"
    if key == "required_action_status" and v in {"aucune", "aucun", "not required", "non requise", "non requis"}: return "none"
    if key == "next_action" and v in {"aucune", "aucun", "rien", "terminé", "termine"}: return "none"
    if key == "session_status" and v in {"idle", "completed", "not-required"}: return value
    return value
for k in list(values): values[k] = canonical(k, values[k])
def done_value(k): return values.get(k, "") in {"none", "0", "aucune", "aucun", "resolved", "not-required"}
proof = values.get("last_observable_evidence", "")
commit = values.get("pushed_integration_commit", "")
remote = values.get("integration_remote_evidence", "")
terminal_proven = (values.get("execution_status") == "complete" and values.get("goal_status") == "complete" and values.get("native_goal_status") == "complete" and values.get("goal_delivery_status") == "verified" and values.get("pull_request_status") == "verified" and values.get("integration_branch") in {"dev", "develop"} and commit not in {"", "none"} and remote not in {"", "none"} and done_value("open_checklist_items") and values.get("ci_status") == "success" and done_value("pending_request_id") and done_value("pending_turn_id") and proof not in {"", "none"})
if not terminal_proven:
    print("TERMINAL: aucune canonicalisation terminale, preuves complètes non réunies")
    raise SystemExit(0)
values["next_action"] = "none"
values["session_status"] = "completed"
for k in ("goal_status", "execution_status", "native_goal_status"): values[k] = "complete"
out=[]; seen=set()
for line in lines:
    m=re.match(r"^- ([A-Za-z0-9_]+):\s*.*$", line)
    if not m: out.append(line); continue
    k=m.group(1)
    if k in seen: continue
    seen.add(k); out.append(f"- {k}: {values.get(k, m.group(0))}")
for k in ("next_action", "session_status"):
    if k not in seen: out.append(f"- {k}: {values[k]}")
if out == lines: print("TERMINAL: état déjà canonique"); raise SystemExit(0)
fd, tmp = tempfile.mkstemp(prefix=path.name+".", dir=path.parent)
with os.fdopen(fd,"w",encoding="utf-8") as f: f.write("\n".join(out)+"\n")
shutil.copystat(path,tmp); os.replace(tmp,path)
print("TERMINAL: preuves complètes reconnues, next_action=none, session_status=completed")
PY