# V3 core lifecycle prototype

Isolated design prototype for V3-003. It is not production code and transfers no V2 capability.

## Run

Requires Python 3.9+ and its standard library:

    python3 -m unittest -v test_agentic_core.py

The suite covers nominal lifecycle, completion gates, scope and revision checks, cycle rejection, idempotency for successful and business-refused operations, storage contention diagnostics, and SQLite persistence. A business result is stable for the same idempotency key and request; after state changes, a new attempt uses a new key. A temporary lock contention before a transaction starts can be retried with the same request.

Evidence references are strings only. The prototype does not independently establish evidence existence, provenance, SHA, or freshness. It does not integrate with native Codex or Claude Code clients, GitHub, CI, or production services.

The architecture choice remains provisional pending V3-004 native proof and measured multi-process and OS behavior.

Un `worktree_id` fourni participe à l'isolation du work item et de la clé d'idempotence. Sans worktree, le scope correspond au couple projet/conversation. Les références vides, payloads inattendus et plans ambigus sont refusés.

The JSON Schema files are syntax-checked with Python's JSON parser in this environment. A full third-party JSON Schema validator is not installed here, so semantic schema validation is not claimed as executed.

An omitted `worktree_id` and explicit null are equivalent; an empty string is invalid. The same-request, same-key concurrent test exercises two SQLite connections and expects one committed event.

The plan is limited to 256 actions and 255 unique dependencies per action; a verification accepts at most 256 evidence references. Tests cover each upper boundary and the first rejected value above it.
