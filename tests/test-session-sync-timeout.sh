#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for kit in codex claude; do
  hidden=".$kit"
  script="$root/starter-kit-$kit/$hidden/scripts/session-start-gate.sh"
  timeout_runner="$root/starter-kit-$kit/$hidden/scripts/run-process-group-with-timeout.py"
  bash -n "$script"
  python3 -c 'import ast, pathlib, sys; ast.parse(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))' "$timeout_runner"
  grep -Fq 'start_new_session=True' "$timeout_runner"
  grep -Fq 'os.killpg(process.pid, signal.SIGTERM)' "$timeout_runner"
  grep -Fq '"/T", "/F"' "$timeout_runner"
  grep -Fq 'KIT_SYNC_TIMEOUT_SECONDS:-30' "$script"
  grep -Fq '.sync-attempted' "$script"
  grep -Fq 'synchronisation interrompue après' "$script"
  grep -Fq 'run-process-group-with-timeout.py' "$script"

  python3 - "$timeout_runner" <<'PY'
import pathlib
import subprocess
import sys
import tempfile
import time

runner = pathlib.Path(sys.argv[1])
unrelated = subprocess.Popen(["sleep", "30"])
try:
    with tempfile.TemporaryDirectory() as temporary:
        root = pathlib.Path(temporary)
        child_script = root / "spawn-descendant.sh"
        child_script.write_text(
            "#!/usr/bin/env bash\n"
            "trap 'printf stopped > \"$1\"; exit 0' TERM\n"
            "(trap '' TERM; for attempt in $(seq 1 100); do printf 'tick\\n' >> \"$3\"; sleep 0.05; done) &\n"
            "child_pid=$!\nprintf '%s' \"$child_pid\" > \"$2\"\nwait \"$child_pid\"\n",
            encoding="utf-8",
        )
        invalid = subprocess.run([sys.executable, str(runner), "NaN", "true"], capture_output=True)
        if invalid.returncode != 2:
            raise SystemExit("ECHEC: un délai non fini a été accepté")
        result = subprocess.run(
            [sys.executable, str(runner), "0.2", "bash", str(child_script), str(root / "terminated"), str(root / "child.pid"), str(root / "child.ticks")],
            capture_output=True,
            timeout=10,
        )
        if result.returncode != 124:
            raise SystemExit(f"Code de timeout inattendu: {result.returncode} {result.stderr.decode(errors='replace')}")
        if not (root / "terminated").is_file():
            raise SystemExit("Le processus parent n’a pas exécuté son nettoyage TERM")
        tick_log = root / "child.ticks"
        if not tick_log.is_file():
            raise SystemExit("Le sous-processus de test ne s’est pas lancé")
        ticks_before = tick_log.read_text(encoding="utf-8").splitlines()
        time.sleep(0.2)
        ticks_after = tick_log.read_text(encoding="utf-8").splitlines()
        if ticks_before != ticks_after:
            raise SystemExit("Un descendant a survécu au timeout")
        if unrelated.poll() is not None:
            raise SystemExit("Le nettoyage a arrêté un processus sans lien")
finally:
    unrelated.terminate()
    unrelated.wait(timeout=2)
PY
done
echo "Timeout et circuit breaker de synchronisation Codex/Claude: OK"
