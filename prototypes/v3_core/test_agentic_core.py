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

    def test_dependency_list_boundary_255_valid_256_invalid(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"bounds"}, "s"))
        roots=[{"action_id":"r"+str(i),"title":"R"+str(i)} for i in range(255)]
        join={"action_id":"join","title":"Join","depends_on":["r"+str(i) for i in range(255)]}
        accepted=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,
            "actions":roots+[join]}, "max-deps"))
        self.assertTrue(accepted["ok"], accepted)
        self.core.handle(req("start", {"work_item_id":"w2","objective":"bounds"}, "s2"))
        roots2=[{"action_id":"r"+str(i),"title":"R"+str(i)} for i in range(255)]
        # The plan is capped at 256 actions, so 256 distinct non-self
        # dependencies cannot exist. This deliberately includes a self-reference
        # to isolate validation order: the size guard must report its 255 limit
        # before the later semantic self-dependency check. All IDs resolve.
        join2={"action_id":"join","title":"Join",
               "depends_on":["r"+str(i) for i in range(255)]+["join"]}
        rejected=self.core.handle(req("plan", {"work_item_id":"w2","expected_revision":1,
            "actions":roots2+[join2]}, "too-many-deps"))
        self.assertEqual(rejected["error"]["code"], "INVALID_PLAN")
        self.assertEqual(rejected["error"]["message"],
                         "depends_on must contain up to 255 valid action IDs")

    def test_evidence_reference_boundary_256_valid_257_invalid(self):
        self.core.handle(req("start", {"work_item_id":"w1","objective":"evidence bounds"}, "s"))
        self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,
            "actions":[{"action_id":"a","title":"A"}]}, "p"))
        refs=["proof:"+str(i) for i in range(256)]
        accepted=self.core.handle(req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":"a","outcome":"pass","evidence_refs":refs}, "max-evidence"))
        self.assertTrue(accepted["ok"], accepted)
        self.core.handle(req("start", {"work_item_id":"w2","objective":"evidence bounds"}, "s2"))
        self.core.handle(req("plan", {"work_item_id":"w2","expected_revision":1,
            "actions":[{"action_id":"a","title":"A"}]}, "p2"))
        refs.append("proof:256")
        rejected=self.core.handle(req("verify", {"work_item_id":"w2","expected_revision":2,
            "action_id":"a","outcome":"pass","evidence_refs":refs}, "too-many-evidence"))
        self.assertEqual(rejected["error"]["code"], "INVALID_REQUEST")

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

    def test_scope_and_identifiers_match_schema_boundaries(self):
        scope={"project_id":"p"*256,"conversation_id":"c"*256,"worktree_id":"w"*256}
        valid=req("start", {"work_item_id":"i"*128,"objective":"x"*4096}, "k"*128)
        valid["request_id"]="r"*128
        valid["scope"]=scope
        self.assertTrue(self.core.handle(valid)["ok"])
        too_long=req("start", {"work_item_id":"i"*129,"objective":"valid"}, "long-id")
        self.assertEqual(self.core.handle(too_long)["error"]["code"], "INVALID_REQUEST")
        long_worktree=req("resume", {"work_item_id":"i"*128}, "long-tree")
        long_worktree["scope"]={"project_id":"p1","conversation_id":"c1","worktree_id":"w"*257}
        self.assertEqual(self.core.handle(long_worktree)["error"]["code"], "INVALID_SCOPE")

    def test_omitted_and_null_worktree_share_persisted_identity(self):
        omitted=req("start", {"work_item_id":"same","objective":"one"}, "omit")
        self.assertTrue(self.core.handle(omitted)["ok"])
        explicit_null=req("start", {"work_item_id":"same","objective":"two"}, "null")
        explicit_null["scope"]["worktree_id"]=None
        result=self.core.handle(explicit_null)
        self.assertEqual(result["error"]["code"], "WORK_ITEM_EXISTS")

    def test_action_and_evidence_length_boundaries(self):
        actions=[{"action_id":"a"*128,"title":"t"*512}]
        started=self.core.handle(req("start", {"work_item_id":"w1","objective":"test"}, "s"))
        self.assertTrue(started["ok"])
        plan=self.core.handle(req("plan", {"work_item_id":"w1","expected_revision":1,"actions":actions}, "p"))
        self.assertTrue(plan["ok"])
        invalid=req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":"a"*129,"outcome":"pass","evidence_refs":["proof"]}, "too-long-action")
        self.assertEqual(self.core.handle(invalid)["error"]["code"], "INVALID_REQUEST")
        invalid=req("verify", {"work_item_id":"w1","expected_revision":2,
            "action_id":"a"*128,"outcome":"pass","evidence_refs":["e"*1025]}, "too-long-ref")
        self.assertEqual(self.core.handle(invalid)["error"]["code"], "INVALID_REQUEST")

    def test_concurrent_same_key_replays_one_committed_operation(self):
        import threading
        from concurrent.futures import ThreadPoolExecutor
        barrier=threading.Barrier(2)
        request=req("start", {"work_item_id":"w1","objective":"race"}, "race")

        def worker():
            core=Core(self.db)
            try:
                barrier.wait()
                return core.handle(request)
            finally:
                core.close()

        with ThreadPoolExecutor(max_workers=2) as pool:
            results=list(pool.map(lambda unused: worker(), range(2)))
        self.assertEqual(results[0], results[1])
        self.assertTrue(results[0]["ok"])
        self.assertEqual(self.core.event_count("w1"), 1)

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
