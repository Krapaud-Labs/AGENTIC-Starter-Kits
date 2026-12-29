import tempfile
import unittest
from pathlib import Path
from agentic_core import Core

def req(command, payload, key, conversation="c1"):
    return {"schema_version": 1, "request_id": "r-" + key,
            "idempotency_key": key,
            "scope": {"project_id": "p1", "conversation_id": conversation},
            "command": command, "payload": payload}

class CoreTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = str(Path(self.temp.name) / "state.sqlite")
        self.core = Core(self.db)

    def tearDown(self):
        self.core.close()
        self.temp.cleanup()

    def start_plan(self, actions=None):
        self.assertTrue(self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))["ok"])
        return self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,
            "actions": actions or [{"action_id":"a1","title":"first"}]}, "p"))

    def test_lifecycle_and_completion_gate(self):
        planned=self.start_plan()
        self.assertTrue(planned["ok"])
        nxt=self.core.handle(req("next", {"work_item_id":"w1"}, "n"))
        self.assertEqual(nxt["result"]["next_action"]["action_id"], "a1")
        denied=self.core.handle(req("complete", {"work_item_id":"w1","expected_revision":2}, "c0"))
        self.assertEqual(denied["error"]["code"], "OBLIGATIONS_OPEN")
        verified=self.core.handle(req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":"a1","outcome":"pass","evidence_refs":["test:unit"]}, "v"))
        self.assertTrue(verified["ok"])
        done=self.core.handle(req("complete", {"work_item_id":"w1","expected_revision":3}, "c1"))
        self.assertEqual(done["result"]["status"], "complete")

    def test_idempotent_replay_and_conflicting_reuse(self):
        same=req("start", {"work_item_id":"w1","objective":"same"}, "same")
        first=self.core.handle(same)
        self.assertEqual(self.core.handle(same), first)
        other=self.core.handle(req("start", {"work_item_id":"w2","objective":"different"}, "same"))
        self.assertEqual(other["error"]["code"], "IDEMPOTENCY_CONFLICT")
        self.assertEqual(self.core.event_count("w1"), 1)

    def test_scope_and_revision_are_enforced(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        hidden=self.core.handle(req("resume", {"work_item_id":"w1"}, "read", "c2"))
        self.assertEqual(hidden["error"]["code"], "SCOPE_MISMATCH")
        stale=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":2,
            "actions":[{"action_id":"a","title":"a"}]}, "stale"))
        self.assertEqual(stale["error"]["code"], "STALE_REVISION")

    def test_worktree_scope_isolated_with_same_work_item_id(self):
        tree_a={"project_id":"p1","conversation_id":"c1","worktree_id":"a"}
        tree_b={"project_id":"p1","conversation_id":"c1","worktree_id":"b"}
        # Worktree scope is part of the persisted identity.
        first_req=req("start", {"work_item_id":"same","objective":"A"}, "tree-a")
        first_req["scope"]=tree_a
        self.assertTrue(self.core.handle(first_req)["ok"])
        second_req=req("start", {"work_item_id":"same","objective":"B"}, "tree-b")
        second_req["scope"]=tree_b
        self.assertTrue(self.core.handle(second_req)["ok"])
        hidden=req("resume", {"work_item_id":"same"}, "tree-a-read")
        hidden["scope"]=tree_a
        self.assertEqual(self.core.handle(hidden)["result"]["scope"]["worktree_id"], "a")
        self.assertEqual(self.core.event_count("same"), 2)

    def test_plan_size_and_verify_action_id_are_bounded(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        many=[{"action_id":"root","title":"Root"}]
        many.extend({"action_id":"a"+str(i),"title":"A"+str(i),"depends_on":["root"]} for i in range(257))
        result=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,"actions":many}, "too-many-deps"))
        self.assertEqual(result["error"]["code"], "INVALID_PLAN")
        self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,
            "actions":[{"action_id":"a","title":"A"}]}, "good-plan"))
        invalid=req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":" ","outcome":"pass","evidence_refs":["test:proof"]}, "bad-action")
        self.assertEqual(self.core.handle(invalid)["error"]["code"], "INVALID_REQUEST")

    def test_plan_rejects_whitespace_dependency_reference(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        actions=[{"action_id":"a","title":"A"},
                 {"action_id":"b","title":"B","depends_on":[" "]}]
        result=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,"actions":actions}, "space-dep"))
        self.assertEqual(result["error"]["code"], "INVALID_PLAN")

    def test_plan_rejects_duplicate_dependencies_and_unknown_action_fields(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        duplicate=[{"action_id":"a","title":"A"},
                   {"action_id":"b","title":"B","depends_on":["a","a"]}]
        result=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,"actions":duplicate}, "dup"))
        self.assertEqual(result["error"]["code"], "INVALID_PLAN")
        extra=[{"action_id":"a","title":"A","unreviewed":True}]
        result=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,"actions":extra}, "extra"))
        self.assertEqual(result["error"]["code"], "INVALID_PLAN")

    def test_dependency_cycle_is_rejected_without_state_change(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"cycle"}, "s"))
        actions=[{"action_id":"a","title":"A","depends_on":["b"]},
                 {"action_id":"b","title":"B","depends_on":["a"]}]
        result=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,"actions":actions}, "cycle"))
        self.assertEqual(result["error"]["code"], "INVALID_PLAN")
        view=self.core.handle(req("resume", {"work_item_id":"w1"}, "read"))
        self.assertEqual(view["result"]["revision"], 1)

    def test_database_survives_reopen(self):
        self.start_plan()
        self.core.close()
        self.core=Core(self.db)
        view=self.core.handle(req("resume", {"work_item_id":"w1"}, "resume"))
        self.assertEqual(view["result"]["revision"], 2)

    def test_business_failure_is_replayed_until_new_key_is_used(self):
        self.start_plan()
        attempt=req("complete", {"work_item_id":"w1","expected_revision":2}, "early")
        first=self.core.handle(attempt)
        self.assertEqual(first["error"]["code"], "OBLIGATIONS_OPEN")
        self.core.handle(req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":"a1","outcome":"pass","evidence_refs":["test:proof"]}, "v"))
        replay=self.core.handle(attempt)
        self.assertEqual(replay, first)
        done=self.core.handle(req("complete", {"work_item_id":"w1","expected_revision":3}, "new-complete"))
        self.assertTrue(done["ok"])

    def test_busy_database_returns_recoverable_error(self):
        import sqlite3
        self.core.db.execute("PRAGMA busy_timeout = 5")
        blocker=sqlite3.connect(self.db, timeout=0.01, isolation_level=None)
        blocker.execute("BEGIN IMMEDIATE")
        try:
            result=self.core.handle(req("start", {"work_item_id":"w1","objective":"busy"}, "busy"))
            self.assertEqual(result["error"]["code"], "STORE_BUSY")
        finally:
            blocker.execute("ROLLBACK")
            blocker.close()
        retried=self.core.handle(req("start", {"work_item_id":"w1","objective":"busy"}, "busy"))
        self.assertTrue(retried["ok"], retried)

    def test_boolean_schema_version_is_not_integer_one(self):
        invalid=req("resume", {"work_item_id":"w1"}, "bool-version")
        invalid["schema_version"]=True
        result=self.core.handle(invalid)
        self.assertEqual(result["error"]["code"], "UNSUPPORTED_SCHEMA")

    def test_integral_json_numbers_match_schema_integer_semantics(self):
        start=req("start", {"work_item_id":"w1","objective":"test"}, "numeric-start")
        start["schema_version"]=1.0
        self.assertTrue(self.core.handle(start)["ok"])
        plan=req("plan", {"work_item_id":"w1","expected_revision":1.0,
            "actions":[{"action_id":"a","title":"A"}]}, "numeric-plan")
        self.assertTrue(self.core.handle(plan)["ok"])

    def test_whitespace_evidence_reference_is_rejected(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,
            "actions":[{"action_id":"a","title":"A"}]}, "p"))
        result=self.core.handle(req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":"a","outcome":"pass","evidence_refs":[" "]}, "v"))
        self.assertEqual(result["error"]["code"], "INVALID_REQUEST")

    def test_boolean_revision_is_rejected(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        invalid=req("plan", {"work_item_id":"w1","expected_revision":True,
            "actions":[{"action_id":"a","title":"A"}]}, "bool-revision")
        result=self.core.handle(invalid)
        self.assertEqual(result["error"]["code"], "INVALID_REQUEST")

    def test_command_payload_rejects_unknown_fields(self):
        invalid=req("resume", {"work_item_id":"w1", "extra":"not allowed"}, "extra")
        result=self.core.handle(invalid)
        self.assertEqual(result["error"]["code"], "INVALID_REQUEST")

    def test_invalid_version_and_command_are_explicit(self):
        invalid=self.core.handle({"schema_version":7})
        self.assertEqual(invalid["error"]["code"], "UNSUPPORTED_SCHEMA")
        self.assertTrue(invalid["request_id"])
        unknown=self.core.handle(req("destroy", {}, "unknown"))
        self.assertEqual(unknown["error"]["code"], "UNKNOWN_COMMAND")

if __name__ == "__main__":
    unittest.main()
