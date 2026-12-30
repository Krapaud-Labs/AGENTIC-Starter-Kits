import json
import unittest
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[1]
EVIDENCE_PATH = (
    REPO_ROOT
    / "docs/v3/evidence/V3-004-codex-local-thread-metadata.json"
)
REPORT_PATH = REPO_ROOT / "docs/v3/V3-004-NATIVE-INTEGRATION-POC.md"


class V3004NativeMetadataEvidenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.raw_evidence = EVIDENCE_PATH.read_text(encoding="utf-8")
        cls.evidence = json.loads(cls.raw_evidence)
        cls.report = REPORT_PATH.read_text(encoding="utf-8")

    def test_native_codex_observation_is_structured(self):
        self.assertEqual(
            self.evidence["evidence_class"], "NATIVE_THREAD_METADATA_ONLY"
        )
        self.assertEqual(self.evidence["thread"]["kind"], "codex")
        self.assertEqual(self.evidence["thread"]["status"], "active")
        self.assertTrue(self.evidence["goal"]["native_goal_observed"])
        self.assertTrue(
            self.evidence["delegation"]["separate_reports_received"]
        )
        self.assertTrue(self.evidence["thread"]["model"])

    def test_unobserved_surfaces_are_not_promoted_to_pass(self):
        self.assertEqual(self.evidence["ide_surface"], "NOT_IDENTIFIED")
        self.assertEqual(
            self.evidence["claude_authenticated_execution"], "NOT_VERIFIED"
        )
        self.assertEqual(
            self.evidence["v2_project_configuration"], "NOT_PROVEN"
        )
        self.assertIn("surface hôte", self.report)
        self.assertIn("extension VS Code", self.report)
        self.assertIn("Claude Code authentifié", self.report)

    def test_personal_thread_identifiers_are_redacted(self):
        self.assertNotIn("01a0dd6b", self.raw_evidence)
        self.assertNotIn("/Users/krapaud/", self.raw_evidence)

    def test_report_links_to_the_sanitized_artifact(self):
        self.assertIn(EVIDENCE_PATH.name, self.report)


if __name__ == "__main__":
    unittest.main()
