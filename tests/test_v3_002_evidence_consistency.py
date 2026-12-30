import json
import hashlib
import subprocess
import sys
import unittest
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[1]
EVIDENCE_PATH = REPO_ROOT / "docs/v3/evidence/V3-002-targeted-runs.json"


class V3002EvidenceConsistencyTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.evidence = json.loads(EVIDENCE_PATH.read_text(encoding="utf-8"))

    def test_blind_review_reference_resolves(self):
        review = self.evidence["blind_quality_review"]
        review_path = REPO_ROOT / "docs/v3/evidence" / Path(review["artifact"]).name
        review_markdown = review_path.read_text(encoding="utf-8")
        runs_by_id = {
            run["run_id"]: run for run in self.evidence["native_microtask_runs"]
        }

        self.assertTrue(review["reviewer"])
        self.assertTrue(review_path.is_file())
        self.assertEqual(review["pair_count"], 1)
        self.assertEqual(review["verdict"].split(";")[0],
                         "both implementations correct and functionally equivalent in this pair")
        for candidate, details in review["candidate_mapping"].items():
            self.assertIn(details["run_id"], runs_by_id)
            self.assertIn(details["run_id"], review_markdown)
            self.assertIn(candidate, review_markdown)
            self.assertIn(details["configuration"], review_markdown)

    def test_native_run_does_not_deny_recorded_blind_review(self):
        run = next(
            item for item in self.evidence["native_microtask_runs"]
            if item["run_id"] == "codex-v2-20261230-092851Z"
        )
        limitations = " ".join(run["limitations"]).lower()

        self.assertIn("blind_quality_review", self.evidence)
        self.assertIn("blinded quality review exists", limitations)
        self.assertNotIn("no blinded quality review", limitations)
        self.assertIn("does not establish a causal kit effect", limitations)

    def test_fixture_documents_and_reproduces_its_initial_failure_count(self):
        fixture = REPO_ROOT / "docs/v3/fixtures/V3-002-normalize-label"
        readme = (fixture / "README.md").read_text(encoding="utf-8")
        tests_path = fixture / "tests/test_labels.py"
        run = next(
            item for item in self.evidence["native_microtask_runs"]
            if item["run_id"] == "codex-no-kit-matched-20261230-093651Z"
        )
        result = subprocess.run(
            [sys.executable, "-m", "unittest", "discover", "-s", "tests", "-v"],
            cwd=fixture,
            capture_output=True,
            text=True,
            check=False,
        )
        output = result.stdout + result.stderr

        self.assertIn("quatre tests échouent", readme)
        self.assertIn("test_non_string", readme)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Ran 5 tests", output)
        self.assertIn("FAILED (failures=4)", output)
        self.assertEqual(
            hashlib.sha256(tests_path.read_bytes()).hexdigest(),
            run["starting_tests_sha256"],
        )

    def test_single_run_limit_does_not_conflict_with_pair_review(self):
        no_kit = next(
            item for item in self.evidence["native_microtask_runs"]
            if item["run_id"] == "codex-no-kit-matched-20261230-093651Z"
        )
        limitations = " ".join(no_kit["limitations"]).lower()

        self.assertIn("one matched pair", limitations)
        self.assertNotIn("no quality review", limitations)

        baseline = (REPO_ROOT / "docs/v3/V3-002-V2-BASELINE.md").read_text(
            encoding="utf-8"
        )
        self.assertIn("était associé aux runs au moment de la première analyse", baseline)
        self.assertIn("Une revue ultérieure de cette paire est décrite plus bas", baseline)

    def test_codex_startup_failure_is_excluded_before_model_invocation(self):
        attempts = {
            item["run_id"]: item for item in self.evidence["excluded_attempts"]
        }
        attempt = attempts["codex-explicit-model-20261230T123602Z"]

        self.assertEqual(attempt["status"], "excluded_before_model")
        self.assertFalse(attempt["model_invocation_observed"])
        self.assertIn("Operation not permitted", attempt["reason"])
        self.assertNotIn(
            attempt["run_id"],
            {item["run_id"] for item in self.evidence["native_microtask_runs"]},
        )


if __name__ == "__main__":
    unittest.main()
