from pathlib import Path
import unittest


DOCUMENT = Path(__file__).parents[1] / "docs/policies/GITHUB-PROJECT-WORKFLOW.md"


class GitHubProjectWorkflowTests(unittest.TestCase):
    def test_github_project_convention_is_complete(self) -> None:
        content = DOCUMENT.read_text(encoding="utf-8")
        for value in ("Backlog", "In progress", "Review", "Done", "P0", "P1", "P2", "P3"):
            with self.subTest(value=value):
                self.assertIn(f"`{value}`", content)
        for value in (
            "Feature",
            "Bug",
            "Documentation",
            "Frontend",
            "Backend",
            "Security",
            "QA",
            "DevOps",
        ):
            with self.subTest(value=value):
                self.assertIn(f"`{value}`", content)
        for text in (
            "Contrôle obligatoire avant création et clôture",
            "titre réellement enregistré",
            "contenu complet réellement enregistré",
            "labels réellement attachés",
            "Une carte sans aucune étiquette est non conforme",
            "contrôle global des étiquettes",
        ):
            with self.subTest(text=text):
                self.assertIn(text, content)


if __name__ == "__main__":
    unittest.main()
