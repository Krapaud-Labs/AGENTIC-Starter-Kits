"""Isolated V3 core lifecycle prototype. Not a production adapter."""
from __future__ import annotations

import hashlib
import json
import sqlite3
import time
from pathlib import Path
from typing import Any


class ContractError(Exception):
    def __init__(self, code: str, message: str):
        super().__init__(message)
        self.code = code


class Core:
    def __init__(self, database: str):
        self.db = sqlite3.connect(database, timeout=2.0, isolation_level=None)
        self.db.row_factory = sqlite3.Row
        self.db.execute("PRAGMA foreign_keys = ON")
        self.db.execute("PRAGMA busy_timeout = 2000")
        if database != ":memory:":
            self.db.execute("PRAGMA journal_mode = WAL")
        self.db.executescript(
            """
            CREATE TABLE IF NOT EXISTS work_items (
                project_id TEXT NOT NULL,
                conversation_id TEXT NOT NULL,
                worktree_id TEXT NOT NULL,
                work_item_id TEXT NOT NULL,
                objective TEXT NOT NULL,
                status TEXT NOT NULL CHECK(status IN ('active', 'complete')),
                revision INTEGER NOT NULL,
                plan_json TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                PRIMARY KEY(project_id, conversation_id, worktree_id, work_item_id)
            );
            CREATE TABLE IF NOT EXISTS events (
                project_id TEXT NOT NULL,
                conversation_id TEXT NOT NULL,
                worktree_id TEXT NOT NULL,
                work_item_id TEXT NOT NULL,
                sequence INTEGER NOT NULL,
                event_type TEXT NOT NULL,
                request_id TEXT NOT NULL,
                created_at TEXT NOT NULL,
                PRIMARY KEY(project_id, conversation_id, worktree_id, work_item_id, sequence),
                FOREIGN KEY(project_id, conversation_id, worktree_id, work_item_id)
                    REFERENCES work_items(project_id, conversation_id, worktree_id, work_item_id)
            );
            CREATE TABLE IF NOT EXISTS operations (
                scope_key TEXT NOT NULL,
                idempotency_key TEXT NOT NULL,
                request_hash TEXT NOT NULL,
                response_json TEXT NOT NULL,
                PRIMARY KEY(scope_key, idempotency_key)
            );
            """
        )

    def close(self) -> None:
        self.db.close()

    def handle(self, request: dict[str, Any]) -> dict[str, Any]:
        request_id = request.get("request_id") if isinstance(request, dict) else None
        try:
            self._validate_envelope(request)
            return self._execute(request)
        except ContractError as exc:
            return self._error(request_id, exc.code, str(exc))
        except sqlite3.OperationalError as exc:
            if "locked" in str(exc).lower() or "busy" in str(exc).lower():
                return self._error(request_id, "STORE_BUSY", "Local state is busy; retry the same request with the same idempotency key")
            return self._error(request_id, "STORE_ERROR", "Local state transaction failed")
        except sqlite3.DatabaseError:
            return self._error(request_id, "STORE_ERROR", "Local state transaction failed")
        except (KeyError, TypeError, ValueError):
            return self._error(request_id, "INVALID_REQUEST", "Request fields are invalid")

    @staticmethod
    def _validate_envelope(request: Any) -> None:
        if not isinstance(request, dict):
            raise ContractError("INVALID_REQUEST", "Request must be an object")
        version = request.get("schema_version")
        if isinstance(version, bool) or not isinstance(version, (int, float)) or version != 1:
            raise ContractError("UNSUPPORTED_SCHEMA", "schema_version must equal integer 1")
        envelope_fields = {"schema_version", "request_id", "idempotency_key", "scope", "command", "payload"}
        if set(request) != envelope_fields:
            raise ContractError("INVALID_REQUEST", "request fields do not match the v1 envelope")
        for field in ("request_id", "idempotency_key"):
            value = request.get(field)
            if not isinstance(value, str) or not value.strip() or len(value) > 128:
                raise ContractError("INVALID_REQUEST", field + " must contain 1 to 128 non-whitespace characters")
        scope = request.get("scope")
        if not isinstance(scope, dict) or set(scope) - {"project_id", "conversation_id", "worktree_id"}:
            raise ContractError("INVALID_SCOPE", "scope fields do not match the v1 contract")
        for field in ("project_id", "conversation_id"):
            if not isinstance(scope.get(field), str) or not scope[field].strip() or len(scope[field]) > 256:
                raise ContractError("INVALID_SCOPE", field + " must contain 1 to 256 non-whitespace characters")
        if "worktree_id" in scope and scope["worktree_id"] is not None:
            value = scope["worktree_id"]
            if not isinstance(value, str) or not value.strip() or len(value) > 256:
                raise ContractError("INVALID_SCOPE", "worktree_id must be null or a non-empty string up to 256 characters")
        command = request.get("command")
        if command not in {"start", "resume", "plan", "next", "verify", "complete"}:
            raise ContractError("UNKNOWN_COMMAND", "command is not supported")
        payload = request.get("payload")
        if not isinstance(payload, dict):
            raise ContractError("INVALID_REQUEST", "payload must be an object")
        shapes = {
            "start": ({"work_item_id", "objective"}, {"work_item_id", "objective"}),
            "resume": ({"work_item_id"}, {"work_item_id"}),
            "plan": ({"work_item_id", "expected_revision", "actions"}, {"work_item_id", "expected_revision", "actions"}),
            "next": ({"work_item_id"}, {"work_item_id"}),
            "verify": ({"work_item_id", "expected_revision", "action_id", "outcome", "evidence_refs"},
                       {"work_item_id", "expected_revision", "action_id", "outcome", "evidence_refs"}),
            "complete": ({"work_item_id", "expected_revision"}, {"work_item_id", "expected_revision"}),
        }
        required, allowed = shapes[command]
        if not required.issubset(payload) or set(payload) - allowed:
            raise ContractError("INVALID_REQUEST", "payload fields do not match the command contract")
        for field in ("work_item_id",):
            if not isinstance(payload[field], str) or not payload[field].strip():
                raise ContractError("INVALID_REQUEST", field + " is required")
        if "expected_revision" in payload and (
            isinstance(payload["expected_revision"], bool)
            or not isinstance(payload["expected_revision"], (int, float))
            or payload["expected_revision"] < 1
            or int(payload["expected_revision"]) != payload["expected_revision"]
        ):
            raise ContractError("INVALID_REQUEST", "expected_revision must be a positive integer")
        if command == "start" and (
            not isinstance(payload["objective"], str)
            or not payload["objective"].strip()
            or len(payload["objective"]) > 4096
        ):
            raise ContractError("INVALID_REQUEST", "objective must contain 1 to 4096 characters")
        if command == "verify":
            Core._required_text(payload, "action_id")
        if command == "verify" and payload["outcome"] not in {"pass", "fail"}:
            raise ContractError("INVALID_REQUEST", "outcome must be pass or fail")
        if command == "verify" and (
            not isinstance(payload["evidence_refs"], list)
            or len(payload["evidence_refs"]) > 256
            or any(not isinstance(ref, str) or not ref.strip() or len(ref) > 1024 for ref in payload["evidence_refs"])
        ):
            raise ContractError("INVALID_REQUEST", "evidence_refs must be a string list")

    @staticmethod
    def _error(request_id: Any, code: str, message: str) -> dict[str, Any]:
        safe_request_id = request_id if isinstance(request_id, str) and request_id.strip() else "unknown"
        return {
            "schema_version": 1,
            "request_id": safe_request_id,
            "ok": False,
            "error": {"code": code, "message": message},
        }

    @staticmethod
    def _scope_key(scope: dict[str, Any]) -> str:
        return json.dumps(
            [scope["project_id"], scope["conversation_id"], scope.get("worktree_id") or ""],
            separators=(",", ":"),
        )

    @staticmethod
    def _now() -> str:
        return str(time.time_ns())

    @staticmethod
    def _canonical_hash(request: dict[str, Any]) -> str:
        encoded = json.dumps(request, sort_keys=True, separators=(",", ":")).encode()
        return hashlib.sha256(encoded).hexdigest()

    def _execute(self, request: dict[str, Any]) -> dict[str, Any]:
        command = request["command"]
        scope = request["scope"]
        payload = request["payload"]
        scope_key = self._scope_key(scope)
        request_hash = self._canonical_hash(request)
        self.db.execute("BEGIN IMMEDIATE")
        try:
            prior = self.db.execute(
                "SELECT request_hash, response_json FROM operations "
                "WHERE scope_key = ? AND idempotency_key = ?",
                (scope_key, request["idempotency_key"]),
            ).fetchone()
            if prior is not None:
                if prior["request_hash"] != request_hash:
                    raise ContractError(
                        "IDEMPOTENCY_CONFLICT",
                        "idempotency_key was already used for a different request",
                    )
                self.db.execute("COMMIT")
                return json.loads(prior["response_json"])

            try:
                if command == "start":
                    result = self._start(request)
                else:
                    work_id = self._required_text(payload, "work_item_id")
                    row = self._get_scoped_work(work_id, scope)
                    if command == "resume":
                        result = self._view(row)
                    elif command == "plan":
                        result = self._plan(request, row)
                    elif command == "next":
                        result = self._next(row)
                    elif command == "verify":
                        result = self._verify(request, row)
                    else:
                        result = self._complete(request, row)
            except ContractError as exc:
                response = self._error(request["request_id"], exc.code, str(exc))
                self.db.execute(
                    "INSERT INTO operations(scope_key, idempotency_key, request_hash, response_json) "
                    "VALUES (?, ?, ?, ?)",
                    (
                        scope_key,
                        request["idempotency_key"],
                        request_hash,
                        json.dumps(response, sort_keys=True, separators=(",", ":")),
                    ),
                )
                self.db.execute("COMMIT")
                return response

            response = {
                "schema_version": 1,
                "request_id": request["request_id"],
                "ok": True,
                "result": result,
            }
            self.db.execute(
                "INSERT INTO operations(scope_key, idempotency_key, request_hash, response_json) "
                "VALUES (?, ?, ?, ?)",
                (
                    scope_key,
                    request["idempotency_key"],
                    request_hash,
                    json.dumps(response, sort_keys=True, separators=(",", ":")),
                ),
            )
            self.db.execute("COMMIT")
            return response
        except Exception:
            self.db.execute("ROLLBACK")
            raise

    def _start(self, request: dict[str, Any]) -> dict[str, Any]:
        payload = request["payload"]
        work_id = self._required_text(payload, "work_item_id")
        objective = self._required_text(payload, "objective")
        scope = request["scope"]
        worktree_id = scope.get("worktree_id") or ""
        existing = self.db.execute(
            "SELECT 1 FROM work_items WHERE project_id = ? AND conversation_id = ? "
            "AND worktree_id = ? AND work_item_id = ?",
            (scope["project_id"], scope["conversation_id"], worktree_id, work_id),
        ).fetchone()
        if existing is not None:
            raise ContractError("WORK_ITEM_EXISTS", "work item already exists in this scope")
        now = self._now()
        self.db.execute(
            "INSERT INTO work_items VALUES (?, ?, ?, ?, ?, 'active', 0, '[]', ?)",
            (scope["project_id"], scope["conversation_id"], worktree_id, work_id, objective, now),
        )
        row = self._get_scoped_work(work_id, scope)
        return self._mutate(row, request, "started", [])

    def _plan(self, request: dict[str, Any], row: sqlite3.Row) -> dict[str, Any]:
        self._check_revision(request, row)
        if row["status"] != "active":
            raise ContractError("TERMINAL_WORK_ITEM", "work item is complete")
        actions = request["payload"].get("actions")
        if not isinstance(actions, list) or not actions or len(actions) > 256:
            raise ContractError("INVALID_PLAN", "plan requires 1 to 256 actions")
        seen = set()
        plan = []
        for action in actions:
            if not isinstance(action, dict):
                raise ContractError("INVALID_PLAN", "each action must be an object")
            if set(action) - {"action_id", "title", "depends_on"}:
                raise ContractError("INVALID_PLAN", "action contains an unknown field")
            action_id = self._required_text(action, "action_id")
            title = self._required_text(action, "title")
            if action_id in seen:
                raise ContractError("INVALID_PLAN", "action_id values must be unique")
            depends = action.get("depends_on", [])
            if not isinstance(depends, list) or len(depends) > 255 or any(
                not isinstance(x, str) or not x.strip() or len(x) > 128 for x in depends
            ):
                raise ContractError("INVALID_PLAN", "depends_on must contain up to 255 valid action IDs")
            if len(depends) != len(set(depends)):
                raise ContractError("INVALID_PLAN", "depends_on entries must be unique")
            seen.add(action_id)
            plan.append(
                {
                    "action_id": action_id,
                    "title": title,
                    "depends_on": depends,
                    "status": "pending",
                    "evidence_refs": [],
                }
            )
        if any(dependency not in seen for action in plan for dependency in action["depends_on"]):
            raise ContractError("INVALID_PLAN", "dependency refers to an unknown action")
        if any(action["action_id"] in action["depends_on"] for action in plan):
            raise ContractError("INVALID_PLAN", "an action cannot depend on itself")
        graph = {action["action_id"]: action["depends_on"] for action in plan}
        visiting = set()
        visited = set()

        def visit(action_id: str) -> None:
            if action_id in visiting:
                raise ContractError("INVALID_PLAN", "plan dependencies must be acyclic")
            if action_id in visited:
                return
            visiting.add(action_id)
            for dependency in graph[action_id]:
                visit(dependency)
            visiting.remove(action_id)
            visited.add(action_id)

        for action_id in graph:
            visit(action_id)
        return self._mutate(row, request, "planned", plan)

    def _next(self, row: sqlite3.Row) -> dict[str, Any]:
        plan = json.loads(row["plan_json"])
        for action in plan:
            if action["status"] not in {"pending", "failed"}:
                continue
            if all(
                next((x for x in plan if x["action_id"] == dependency), {}).get("status") == "verified"
                for dependency in action["depends_on"]
            ):
                return {**self._view(row), "next_action": action}
        return {**self._view(row), "next_action": None}

    def _verify(self, request: dict[str, Any], row: sqlite3.Row) -> dict[str, Any]:
        self._check_revision(request, row)
        payload = request["payload"]
        action_id = self._required_text(payload, "action_id")
        outcome = payload.get("outcome")
        refs = payload.get("evidence_refs")
        if outcome not in {"pass", "fail"}:
            raise ContractError("INVALID_VERIFICATION", "outcome must be pass or fail")
        if not isinstance(refs, list) or len(refs) > 256 or any(
            not isinstance(ref, str) or not ref.strip() or len(ref) > 1024 for ref in refs
        ):
            raise ContractError("INVALID_VERIFICATION", "evidence_refs must contain up to 256 non-empty references")
        if outcome == "pass" and not refs:
            raise ContractError("EVIDENCE_REQUIRED", "passing verification requires an evidence reference")
        plan = json.loads(row["plan_json"])
        action = next((item for item in plan if item["action_id"] == action_id), None)
        if action is None:
            raise ContractError("UNKNOWN_ACTION", "action_id is not in the current plan")
        if not all(
            next((x for x in plan if x["action_id"] == dependency), {}).get("status") == "verified"
            for dependency in action["depends_on"]
        ):
            raise ContractError("DEPENDENCY_PENDING", "action dependencies are not verified")
        action["status"] = "verified" if outcome == "pass" else "failed"
        action["evidence_refs"] = refs
        return self._mutate(row, request, "verified" if outcome == "pass" else "verification_failed", plan)

    def _complete(self, request: dict[str, Any], row: sqlite3.Row) -> dict[str, Any]:
        self._check_revision(request, row)
        plan = json.loads(row["plan_json"])
        if not plan or any(action["status"] != "verified" or not action["evidence_refs"] for action in plan):
            raise ContractError("OBLIGATIONS_OPEN", "all planned actions need verified evidence")
        updated = self._mutate(row, request, "completed", plan, status="complete")
        return updated

    def _mutate(
        self,
        row: sqlite3.Row,
        request: dict[str, Any],
        event_type: str,
        plan: list[dict[str, Any]],
        status: str | None = None,
    ) -> dict[str, Any]:
        old_revision = row["revision"]
        new_revision = old_revision + 1
        changed = self.db.execute(
            "UPDATE work_items SET status = ?, plan_json = ?, revision = ?, updated_at = ? "
            "WHERE project_id = ? AND conversation_id = ? AND worktree_id = ? "
            "AND work_item_id = ? AND revision = ?",
            (
                status or row["status"],
                json.dumps(plan, sort_keys=True, separators=(",", ":")),
                new_revision,
                self._now(),
                row["project_id"],
                row["conversation_id"],
                row["worktree_id"],
                row["work_item_id"],
                old_revision,
            ),
        ).rowcount
        if changed != 1:
            raise ContractError("STALE_REVISION", "work item changed during the operation")
        self.db.execute(
            "INSERT INTO events VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            (
                row["project_id"], row["conversation_id"], row["worktree_id"],
                row["work_item_id"], new_revision, event_type,
                request["request_id"], self._now(),
            ),
        )
        updated = self._get_scoped_work(row["work_item_id"], request["scope"])
        return self._view(updated)

    def _get_scoped_work(self, work_id: str, scope: dict[str, Any]) -> sqlite3.Row:
        worktree_id = scope.get("worktree_id") or ""
        row = self.db.execute(
            "SELECT * FROM work_items WHERE project_id = ? AND conversation_id = ? "
            "AND worktree_id = ? AND work_item_id = ?",
            (scope["project_id"], scope["conversation_id"], worktree_id, work_id),
        ).fetchone()
        if row is not None:
            return row
        exists_elsewhere = self.db.execute(
            "SELECT 1 FROM work_items WHERE work_item_id = ?",
            (work_id,),
        ).fetchone()
        if exists_elsewhere is not None:
            raise ContractError("SCOPE_MISMATCH", "work item belongs to another scope")
        raise ContractError("WORK_ITEM_NOT_FOUND", "work item was not found")

    @staticmethod
    def _view(row: sqlite3.Row) -> dict[str, Any]:
        return {
            "work_item_id": row["work_item_id"],
            "scope": {
                "project_id": row["project_id"],
                "conversation_id": row["conversation_id"],
                "worktree_id": row["worktree_id"] or None,
            },
            "status": row["status"],
            "revision": row["revision"],
            "actions": json.loads(row["plan_json"]),
        }

    @staticmethod
    def _check_revision(request: dict[str, Any], row: sqlite3.Row) -> None:
        expected = request["payload"].get("expected_revision")
        if (
            isinstance(expected, bool)
            or not isinstance(expected, (int, float))
            or expected < 1
            or int(expected) != expected
            or int(expected) != row["revision"]
        ):
            raise ContractError("STALE_REVISION", "expected_revision does not match current state")

    @staticmethod
    def _required_text(data: dict[str, Any], field: str) -> str:
        value = data.get(field)
        limits = {"work_item_id": 128, "action_id": 128, "title": 512}
        if not isinstance(value, str) or not value.strip():
            raise ContractError("INVALID_REQUEST", field + " is required")
        if field in limits and len(value) > limits[field]:
            raise ContractError("INVALID_REQUEST", field + " exceeds the contract length")
        return value

    def event_count(self, work_item_id: str) -> int:
        return self.db.execute(
            "SELECT count(*) FROM events WHERE work_item_id = ?",
            (work_item_id,),
        ).fetchone()[0]


def main() -> int:
    import argparse
    import sys

    parser = argparse.ArgumentParser(description="V3 local lifecycle prototype")
    parser.add_argument("--db", required=True, help="path to isolated SQLite database")
    args = parser.parse_args()
    try:
        request = json.load(sys.stdin)
    except (ValueError, TypeError):
        print(json.dumps(Core._error("", "INVALID_JSON", "stdin must contain one JSON object")))
        return 2
    core = Core(str(Path(args.db)))
    try:
        response = core.handle(request)
        print(json.dumps(response, sort_keys=True))
        return 0 if response["ok"] else 1
    finally:
        core.close()


if __name__ == "__main__":
    raise SystemExit(main())
