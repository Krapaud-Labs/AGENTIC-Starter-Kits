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
    # Canonical enums are accepted; prose stays prose and cannot become proof.
    if key == "ci_status" and v == "verified": return "success"
    if key == "required_action_status" and v in {"aucune", "aucun", "not required", "non requise", "non requis"}: return "none"
    if key == "next_action" and v in {"aucune", "aucun", "rien", "terminé", "termine"}: return "none"
    if key == "session_status" and v in {"idle", "completed", "not-required"}: return value
    return value
for k in list(values): values[k] = canonical(k, values[k])
def done_value(k): return values.get(k, "") in {"none", "0", "aucune", "aucun", "resolved", "not-required"}
proof = values.get("last_observable_evidence", "")
commit = values.get("pushed_integration_commit", "")
remote = values.get("integration_remote_evidence", "")
cancelled = values.get("execution_status") == "cancelled" and values.get("goal_status") == "cancelled"
if cancelled:
    required_cancel = {
        "goal_cancellation_status": "confirmed",
        "goal_cancellation_authorization": "explicit-user-request",
        "native_goal_cancel_status": values.get("native_goal_cancel_status", ""),
    }
    missing_cancel = [f"{key}={expected}" for key, expected in required_cancel.items() if not expected or values.get(key) != expected]
    for key in ("goal_cancellation_evidence", "native_goal_cancel_evidence"):
        if values.get(key, "") in {"", "none"} or "A_COMPLETER" in values.get(key, ""):
            missing_cancel.append(f"{key}=<preuve>")
    if values.get("native_goal_cancel_status") not in {"cancelled", "paused", "unsupported", "not-attempted", "not-required"}:
        missing_cancel.append("native_goal_cancel_status=<état explicite>")
    if missing_cancel:
        print("TERMINAL: annulation non finalisée; champs manquants: " + ", ".join(missing_cancel))
        raise SystemExit(0)
    values["next_action"] = "none"
    values["session_status"] = "completed"
    out=[]; seen=set()
    for line in lines:
        m=re.match(r"^- ([A-Za-z0-9_]+):\s*.*$", line)
        if not m: out.append(line); continue
        key=m.group(1)
        if key in seen: continue
        seen.add(key); out.append(f"- {key}: {values.get(key, m.group(0))}")
    for key in ("next_action", "session_status"):
        if key not in seen: out.append(f"- {key}: {values[key]}")
    if out == lines:
        print("TERMINAL: annulation déjà canonique")
        raise SystemExit(0)
    fd, tmp = tempfile.mkstemp(prefix=path.name+".cancel.", dir=path.parent)
    with os.fdopen(fd,"w",encoding="utf-8") as f: f.write("\n".join(out)+"\n")
    shutil.copystat(path,tmp); os.replace(tmp,path)
    print("TERMINAL: annulation canonique enregistrée; aucun statut livré n’a été inventé")
    raise SystemExit(0)
required_values = {
    "execution_status": "complete",
    "goal_status": "complete",
    "native_goal_status": "complete",
    "goal_delivery_status": "verified",
    "pull_request_status": "verified",
    "ci_status": "success",
}
missing = [f"{key}={expected}" for key, expected in required_values.items() if values.get(key) != expected]
if values.get("integration_branch") not in {"dev", "develop"}: missing.append("integration_branch=dev|develop")
if commit in {"", "none"}: missing.append("pushed_integration_commit=<sha>")
if remote in {"", "none"}: missing.append("integration_remote_evidence=<verified>")
ci_sha = values.get("ci_verified_sha", "")
if ci_sha in {"", "none"}: missing.append("ci_verified_sha=<pushed_integration_commit>")
elif ci_sha != commit: missing.append("ci_verified_sha must equal pushed_integration_commit")
if values.get("ci_evidence", "") in {"", "none"} or "A_COMPLETER" in values.get("ci_evidence", ""):
    missing.append("ci_evidence=<checks verified for exact SHA>")
if not done_value("open_checklist_items"): missing.append("open_checklist_items=0")
if not done_value("pending_request_id"): missing.append("pending_request_id=none|resolved")
if not done_value("pending_turn_id"): missing.append("pending_turn_id=none|resolved")
if proof in {"", "none"} or "A_COMPLETER" in proof: missing.append("last_observable_evidence=<verified>")
if missing:
    print("TERMINAL: finalisation non appliquée; champs canoniques manquants: " + ", ".join(missing))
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