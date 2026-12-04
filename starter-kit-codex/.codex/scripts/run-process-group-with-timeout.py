#!/usr/bin/env python3
"""Run a command in an isolated process group and terminate its descendants on timeout."""

import os
import math
import signal
import subprocess
import sys


def main() -> int:
    if len(sys.argv) < 3:
        print("Usage: run-process-group-with-timeout.py SECONDS COMMAND [ARG ...]", file=sys.stderr)
        return 2
    try:
        timeout = float(sys.argv[1])
    except ValueError:
        print("Le délai doit être un nombre positif.", file=sys.stderr)
        return 2
    if not math.isfinite(timeout) or timeout <= 0:
        print("Le délai doit être un nombre positif.", file=sys.stderr)
        return 2

    command = sys.argv[2:]
    if os.name == "posix":
        process = subprocess.Popen(command, start_new_session=True)
    else:
        process = subprocess.Popen(command, creationflags=subprocess.CREATE_NEW_PROCESS_GROUP)
    try:
        return process.wait(timeout=timeout)
    except subprocess.TimeoutExpired:
        try:
            if os.name == "posix":
                os.killpg(process.pid, signal.SIGTERM)
            else:
                process.send_signal(signal.CTRL_BREAK_EVENT)
        except (ProcessLookupError, OSError):
            pass
        try:
            process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            pass
        try:
            if os.name == "posix":
                os.killpg(process.pid, signal.SIGKILL)
            else:
                subprocess.run(
                    ["taskkill", "/PID", str(process.pid), "/T", "/F"],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                    check=False,
                )
        except (ProcessLookupError, OSError):
            pass
        try:
            process.wait(timeout=2)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()
        return 124


if __name__ == "__main__":
    raise SystemExit(main())
