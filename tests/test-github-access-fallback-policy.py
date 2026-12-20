from pathlib import Path

POLICY = Path(__file__).parents[1] / "docs/policies/GITHUB-ACCESS-FALLBACK-POLICY.md"


def test_cli_failure_is_not_global_github_failure():
    text = POLICY.read_text(encoding="utf-8")
    assert "gh auth status" in text
    assert "cli_unavailable" in text
    assert "Un échec `cli_unavailable` ne doit jamais bloquer" in text


def test_api_and_project_capability_are_checked_first():
    text = POLICY.read_text(encoding="utf-8")
    assert "Connecteur GitHub" in text
    assert "Project V2" in text
    assert "relire la ressource" in text


def test_kit_sync_issue_and_goal_access_are_independent():
    text = POLICY.read_text(encoding="utf-8")
    assert "La synchronisation du kit, la lecture ou la modification d'une Issue" in text
    assert "relire cette Issue avec une voie GitHub vérifiée" in text
    assert "tracker_link_status: pending-verification" in text
    assert "L'absence de Goal dans le runtime seul n'autorise pas à en créer un second" in text
    assert "créer un seul Goal" in text
