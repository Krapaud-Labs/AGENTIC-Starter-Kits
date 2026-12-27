import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from starter_kit_codex_runtime import InvalidTransition as CodexInvalidTransition
from starter_kit_codex_runtime import Runtime as CodexRuntime, RuntimeStatus as CodexStatus
from starter_kit_claude_runtime import InvalidTransition as ClaudeInvalidTransition
from starter_kit_claude_runtime import Runtime as ClaudeRuntime, RuntimeStatus as ClaudeStatus


class GoalRuntimeRecoveryCases:
    def test_finish_cannot_overwrite_a_pending_cancellation(self):
        runtime = self.runtime_type("run-cancel-race")
        runtime.start("goal-1")
        runtime.cancel("goal-1")

        with self.assertRaises(self.invalid_transition_type):
            runtime.finish("goal-1", {"ok": True})

        self.assertEqual(runtime.state.status, self.status_type.CANCELLING)
        with self.assertRaises(RuntimeError):
            runtime.checkpoint("goal-1")
        self.assertEqual(runtime.state.status, self.status_type.CANCELLED)

    def test_cancelled_operation_replay_does_not_report_success(self):
        runtime = self.runtime_type("run-cancel-replay")
        runtime.start("goal-1")
        runtime.cancel("goal-1")
        with self.assertRaises(RuntimeError):
            runtime.checkpoint("goal-1")

        with self.assertRaises(self.invalid_transition_type):
            runtime.finish("goal-1", {"ok": True})
        self.assertEqual(runtime.state.status, self.status_type.CANCELLED)
        self.assertEqual(runtime.start("goal-1").status, self.status_type.CANCELLED)
        self.assertEqual(runtime.start("goal-2").status, self.status_type.RUNNING)

    def test_cancel_request_is_idempotent_while_pending(self):
        runtime = self.runtime_type("run-cancel-idempotent")
        runtime.start("goal-1")
        cancellation = runtime.cancel("goal-1")

        self.assertEqual(runtime.cancel("goal-1"), cancellation)
        self.assertEqual(runtime.state.revision, cancellation.revision)
        self.assertEqual(runtime.state.status, self.status_type.CANCELLING)


class CodexGoalRuntimeRecoveryTests(GoalRuntimeRecoveryCases, unittest.TestCase):
    runtime_type = CodexRuntime
    status_type = CodexStatus
    invalid_transition_type = CodexInvalidTransition


class ClaudeGoalRuntimeRecoveryTests(GoalRuntimeRecoveryCases, unittest.TestCase):
    runtime_type = ClaudeRuntime
    status_type = ClaudeStatus
    invalid_transition_type = ClaudeInvalidTransition


if __name__ == "__main__":
    unittest.main()
