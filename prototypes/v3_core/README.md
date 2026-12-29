# V3 core lifecycle prototype

Isolated design prototype for V3-003. It is not production code and transfers no V2 capability.

## Run

Requires Python 3.9+ and its standard library:

    python3 -m unittest -v test_agentic_core.py

The tests cover the local command lifecycle, obligation gate, idempotency, scope and revision checks, cycle rejection, and SQLite persistence. Evidence references are strings only: the prototype does not independently establish provenance or freshness. It does not integrate with native Codex or Claude Code clients, GitHub, CI, or production services.

The architecture choice remains provisional pending V3-004 native proof and measured multi-process and OS behavior.
