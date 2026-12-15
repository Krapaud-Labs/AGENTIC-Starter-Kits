from __future__ import annotations

import copy
import importlib.util
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).parents[1]
SCRIPT = ROOT / "starter-kit-codex/.codex/scripts/validate-project-tracker.py"
spec = importlib.util.spec_from_file_location("tracker_validator", SCRIPT)
validator = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = validator
spec.loader.exec_module(validator)

DOCS = validator.DOCS_CHECK
SECTIONS = validator.SECTIONS


def make_plan(platform="github", status=None):
    columns = validator.COLUMNS[platform]
    status = status or columns[0]
    description = "\n\n".join([*SECTIONS, "Contenu détaillé et vérifiable."])
    checklist = ["Réaliser et prouver le travail.", DOCS]
    return {
        "platform": platform,
        "columns": columns,
        "label_catalog": ["Fonctionnalité", "Frontend"],
        "strict_inventory": True,
        "project_field_catalog": ["Phase", "Priority"],
        "cards": [{
            "id": "MVP-001",
            "execution_order": 1,
            "title": "[MVP-001] Réaliser le parcours principal",
            "status": status,
            "priority": "P1",
            "type_label": "Fonctionnalité",
            "domain_label": "Frontend",
            "labels": ["Fonctionnalité", "Frontend"],
            "description": description,
            "checklist": checklist,
            "requires_delivery_docs": True,
            "assignees": ["project-owner"],
            "issue_type": "Feature",
            "milestone": "MVP",
            "project_fields": {"Phase": "MVP", "Priority": "P1"},
        }],
    }


def make_snapshot(plan, status=None):
    card = plan["cards"][0]
    actual_status = status or card["status"]
    checklist = [{"text": text, "checked": actual_status == plan["columns"][-1]} for text in card["checklist"]]
    result = {
        "platform": plan["platform"],
        "columns": list(plan["columns"]),
        "label_catalog": list(plan["label_catalog"]),
        "readback": {
            "source": f'{plan["platform"]}_connector',
            "reference": "https://example.test/board",
            "observed_at": "2026-12-15T12:00:00Z",
            "last_write_at": "2026-12-15T11:59:00Z",
            "fields": sorted(validator.READBACK_FIELDS[plan["platform"]]),
        },
        "cards": [{
            "id": card["id"],
            "title": card["title"],
            "status": actual_status,
            "priority": card["priority"],
            "labels": list(card["labels"]),
            "description": card["description"],
            "checklist": checklist,
            "is_draft": False,
            "project_linked": True,
            "assignees": list(card.get("assignees", [])),
            "issue_type": card.get("issue_type"),
            "milestone": card.get("milestone"),
            "project_fields": dict(card.get("project_fields", {})),
            "project_status": actual_status,
            "issue_state": "closed" if actual_status == plan["columns"][-1] else "open",
            "delivery_verified": actual_status == plan["columns"][-1],
            "completion_evidence": ["PR fusionnée et CI verte"] if actual_status == plan["columns"][-1] else [],
        }],
    }
    return result


class TrackerSnapshotTests(unittest.TestCase):
    def test_requires_assignee_type_milestone_and_all_project_fields(self):
        plan = make_plan()
        card = plan["cards"][0]
        card["assignees"] = []
        card["issue_type"] = ""
        card["milestone"] = ""
        card["project_fields"].pop("Phase")
        errors = validator.validate(plan)
        for phrase in ("assignees", "issue_type", "milestone", "champs Project non renseignés"):
            self.assertTrue(any(phrase in error for error in errors), phrase)

    def test_working_issue_must_remain_open_and_move_with_project(self):
        plan = make_plan(status="In progress")
        snapshot = make_snapshot(plan, status="In progress")
        self.assertEqual([], validator.validate(plan, snapshot))
        snapshot["cards"][0]["issue_state"] = "closed"
        self.assertTrue(any("Issue doit être open" in error for error in validator.validate(plan, snapshot)))

    def test_done_requires_project_done_and_closed_issue(self):
        plan = make_plan(status="Done")
        snapshot = make_snapshot(plan, status="Done")
        self.assertEqual([], validator.validate(plan, snapshot))
        snapshot["cards"][0]["issue_state"] = "open"
        snapshot["cards"][0]["project_status"] = "Review"
        errors = validator.validate(plan, snapshot)
        self.assertTrue(any("Issue doit être closed" in error for error in errors))
        self.assertTrue(any("statut de l'élément Project" in error for error in errors))
    def test_valid_plan_and_readback_for_both_platforms(self):
        for platform in ("github", "trello"):
            with self.subTest(platform=platform):
                plan = make_plan(platform)
                self.assertEqual([], validator.validate(plan, make_snapshot(plan)))

    def test_rejects_noncanonical_column_order(self):
        plan = make_plan()
        plan["columns"] = ["Backlog", "Review", "In progress", "Done"]
        self.assertTrue(any("Colonnes prévues incorrectes" in e for e in validator.validate(plan)))

    def test_rejects_missing_execution_order(self):
        plan = make_plan()
        plan["cards"][0].pop("execution_order")
        self.assertTrue(any("ordre d'exécution absent" in e for e in validator.validate(plan)))

    def test_rejects_duplicate_execution_order(self):
        plan = make_plan()
        second = copy.deepcopy(plan["cards"][0])
        second["id"] = "MVP-002"
        second["title"] = "[MVP-002] Terminer le parcours"
        second["execution_order"] = 1
        plan["cards"].append(second)
        self.assertTrue(any("Ordres d'exécution dupliqués" in e for e in validator.validate(plan)))

    def test_rejects_missing_or_unnamed_label(self):
        plan = make_plan()
        plan["label_catalog"].remove("Frontend")
        errors = validator.validate(plan, make_snapshot(plan))
        self.assertTrue(any("catalogue des étiquettes" in e or "catalogue distant" in e or "catalogue" in e for e in errors))

    def test_rejects_label_not_attached_to_card(self):
        plan = make_plan()
        snapshot = make_snapshot(plan)
        snapshot["cards"][0]["labels"].remove("Frontend")
        self.assertTrue(any("étiquette non attachée" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_truncated_description(self):
        plan = make_plan()
        snapshot = make_snapshot(plan)
        snapshot["cards"][0]["description"] = "## Contexte\nTexte partiel"
        self.assertTrue(any("description différent" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_missing_or_reordered_checklist_item(self):
        plan = make_plan()
        snapshot = make_snapshot(plan)
        snapshot["cards"][0]["checklist"].reverse()
        self.assertTrue(any("checklist absente" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_done_card_with_open_check(self):
        plan = make_plan(status="Done")
        snapshot = make_snapshot(plan, status="Done")
        snapshot["cards"][0]["checklist"][0]["checked"] = False
        self.assertTrue(any("checklist ouverte" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_github_draft_or_unlinked_issue(self):
        plan = make_plan()
        snapshot = make_snapshot(plan)
        snapshot["cards"][0]["is_draft"] = True
        snapshot["cards"][0]["project_linked"] = False
        errors = validator.validate(plan, snapshot)
        self.assertTrue(any("brouillon" in e for e in errors))
        self.assertTrue(any("non reliée" in e for e in errors))

    def test_rejects_stale_readback(self):
        plan = make_plan()
        snapshot = make_snapshot(plan)
        snapshot["readback"]["observed_at"] = "2026-12-15T11:00:00Z"
        self.assertTrue(any("antérieure à la dernière écriture" in e for e in validator.validate(plan, snapshot)))

    def test_browser_fallback_requires_reason(self):
        plan = make_plan("trello")
        snapshot = make_snapshot(plan)
        snapshot["readback"]["source"] = "user_browser"
        self.assertTrue(any("expliquer la capacité absente" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_duplicate_and_missing_card(self):
        plan = make_plan()
        snapshot = make_snapshot(plan)
        snapshot["cards"].append(copy.deepcopy(snapshot["cards"][0]))
        errors = validator.validate(plan, snapshot)
        self.assertTrue(any("identifiant dupliqué dans le relevé" in e for e in errors))
        snapshot["cards"].clear()
        self.assertTrue(any("carte absente du service distant" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_status_mismatch(self):
        plan = make_plan()
        snapshot = make_snapshot(plan, status="Review")
        self.assertTrue(any("champ status différent" in e for e in validator.validate(plan, snapshot)))

    def test_rejects_done_without_delivery_evidence(self):
        plan = make_plan(status="Done")
        snapshot = make_snapshot(plan, status="Done")
        snapshot["cards"][0]["delivery_verified"] = False
        snapshot["cards"][0]["completion_evidence"] = []
        errors = validator.validate(plan, snapshot)
        self.assertTrue(any("livraison non vérifiée" in e for e in errors))
        self.assertTrue(any("preuve de clôture absente" in e for e in errors))

    def test_malformed_platform_returns_validation_error(self):
        self.assertTrue(validator.validate({"platform": []}))

    def test_requires_platform_specific_readback_fields(self):
        plan = make_plan("trello")
        snapshot = make_snapshot(plan)
        snapshot["readback"]["fields"].remove("checklist")
        self.assertTrue(any("checklist" in e for e in validator.validate(plan, snapshot)))


DOCUMENT = ROOT / "docs/policies/GITHUB-PROJECT-WORKFLOW.md"
CLAUDE_SCRIPT = ROOT / "starter-kit-claude/.claude/scripts/validate-project-tracker.py"


class GitHubProjectWorkflowTests(unittest.TestCase):
    def test_tracker_policy_documents_canonical_fields(self):
        content = DOCUMENT.read_text(encoding="utf-8")
        for value in ("Backlog", "In progress", "Review", "Done", "P0", "P1", "P2", "P3"):
            with self.subTest(value=value):
                self.assertIn(f"`{value}`", content)
        for value in ("Fonctionnalité", "Anomalie", "Documentation", "Frontend", "Backend", "Sécurité", "QA", "DevOps"):
            with self.subTest(value=value):
                self.assertIn(f"`{value}`", content)
        self.assertIn("Porte de conformité exécutable", content)

    def test_both_distributions_ship_the_same_validator(self):
        self.assertTrue(SCRIPT.is_file())
        self.assertTrue(CLAUDE_SCRIPT.is_file())
        self.assertEqual(SCRIPT.read_bytes(), CLAUDE_SCRIPT.read_bytes())


if __name__ == "__main__":
    unittest.main()
