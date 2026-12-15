#!/usr/bin/env python3
"""Valide un manifeste de suivi et son relevé distant normalisé."""
from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

COLUMNS = {
    "github": ["Backlog", "In progress", "Review", "Done"],
    "trello": ["À faire", "En cours", "À vérifier", "Terminé"],
}
SECTIONS = [
    "## Contexte",
    "## Objectif",
    "## Périmètre",
    "## Réalisation attendue",
    "## Critères d'acceptation",
    "## Preuves",
    "## Risques",
    "## Retour arrière",
    "## Définition de terminé",
]
DOCS_CHECK = "Mettre à jour et relire les README, la documentation, le changelog et les notes de release applicables avant la PR"
READBACK_FIELDS = {
    "github": {"issue", "project_item", "status", "priority", "labels", "body", "assignees", "issue_type", "milestone", "project_fields", "issue_state"},
    "trello": {"card", "list", "status", "priority", "labels", "description", "checklist"},
}


def _strings(value: Any) -> bool:
    return isinstance(value, list) and bool(value) and all(isinstance(item, str) and item.strip() for item in value)


def _timestamp(value: Any) -> datetime | None:
    if not isinstance(value, str) or not value.strip():
        return None
    try:
        parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
        return parsed.replace(tzinfo=timezone.utc) if parsed.tzinfo is None else parsed
    except ValueError:
        return None


def validate(plan: dict[str, Any], snapshot: dict[str, Any] | None = None) -> list[str]:
    errors: list[str] = []
    platform = plan.get("platform")
    if not isinstance(platform, str) or platform not in COLUMNS:
        return ["platform doit valoir github ou trello"]

    expected_columns = COLUMNS[platform]
    if plan.get("columns") != expected_columns:
        errors.append(f"Colonnes prévues incorrectes pour {platform}: {expected_columns}")

    catalog = plan.get("label_catalog")
    if not _strings(catalog):
        errors.append("label_catalog doit contenir les noms exacts des étiquettes")
        catalog = []
    elif len({label.casefold() for label in catalog}) != len(catalog):
        errors.append("label_catalog contient des doublons de noms")

    cards = plan.get("cards")
    if not isinstance(cards, list) or not cards:
        errors.append("cards doit contenir au moins une carte")
        cards = []

    expected_ids: list[str] = []
    seen_titles: set[str] = set()
    for card in cards:
        if not isinstance(card, dict):
            errors.append("Chaque carte prévue doit être un objet")
            continue
        card_id = card.get("id")
        title = card.get("title")
        prefix = f"{card_id or 'carte inconnue'}"
        if not isinstance(card_id, str) or not card_id.strip():
            errors.append("Une carte prévue n'a pas d'identifiant stable")
        else:
            if card_id in expected_ids:
                errors.append(f"{prefix}: identifiant dupliqué")
            expected_ids.append(card_id)
        if not isinstance(title, str) or not title.strip() or not isinstance(card_id, str) or card_id not in title:
            errors.append(f"{prefix}: titre vide ou sans identifiant stable")
        elif title.casefold() in seen_titles:
            errors.append(f"{prefix}: titre dupliqué")
        else:
            seen_titles.add(title.casefold())
        execution_order = card.get("execution_order")
        if not isinstance(execution_order, int) or execution_order < 1:
            errors.append(f"{prefix}: ordre d'exécution absent ou invalide")
        if card.get("status") not in expected_columns:
            errors.append(f"{prefix}: statut absent ou non canonique")
        if not isinstance(card.get("priority"), str) or card.get("priority") not in {"P0", "P1", "P2", "P3"}:
            errors.append(f"{prefix}: priorité absente ou non canonique")
        labels = card.get("labels")
        if not _strings(labels):
            errors.append(f"{prefix}: labels doit contenir les noms attendus")
            labels = []
        elif len({label.casefold() for label in labels}) != len(labels):
            errors.append(f"{prefix}: étiquettes dupliquées")
        if not card.get("type_label") or card.get("type_label") not in labels:
            errors.append(f"{prefix}: étiquette de type absente")
        if not card.get("domain_label") or card.get("domain_label") not in labels:
            errors.append(f"{prefix}: étiquette de domaine absente")
        for label in labels:
            if label not in catalog:
                errors.append(f"{prefix}: étiquette prévue absente du catalogue: {label}")
        description = card.get("description")
        if not isinstance(description, str) or not description.strip():
            errors.append(f"{prefix}: description manquante")
        else:
            missing = [section for section in SECTIONS if section not in description]
            if missing:
                errors.append(f"{prefix}: rubriques manquantes: {', '.join(missing)}")
        checklist = card.get("checklist")
        if not _strings(checklist):
            errors.append(f"{prefix}: checklist vide ou invalide")
            checklist = []
        if card.get("requires_delivery_docs", True):
            if not checklist or DOCS_CHECK.casefold() not in checklist[-1].casefold():
                errors.append(f"{prefix}: le dernier élément de checklist doit être le contrôle documentaire avant PR")
        if platform == "github":
            for field in ("assignees", "issue_type", "milestone"):
                value = card.get(field)
                valid = _strings(value) if field == "assignees" else isinstance(value, str) and bool(value.strip())
                if not valid:
                    errors.append(f"{prefix}: champ GitHub obligatoire absent ou vide: {field}")
            project_values = card.get("project_fields")
            if not isinstance(project_values, dict):
                errors.append(f"{prefix}: project_fields doit renseigner chaque champ du Project")
            else:
                expected_fields = plan.get("project_field_catalog", [])
                missing_fields = sorted(set(expected_fields) - set(project_values)) if isinstance(expected_fields, list) else []
                if missing_fields:
                    errors.append(f"{prefix}: champs Project non renseignés: {', '.join(missing_fields)}")
                for field_name, value in project_values.items():
                    if value is None or value == "" or value == []:
                        errors.append(f"{prefix}: valeur vide pour le champ Project {field_name}")

    orders = [card.get("execution_order") for card in cards if isinstance(card, dict) and isinstance(card.get("execution_order"), int)]
    if len(orders) != len(set(orders)):
        errors.append("Ordres d'exécution dupliqués")
    if orders != sorted(orders):
        errors.append("Les cartes prévues ne sont pas classées par ordre d'exécution")
    if snapshot is None:
        return errors
    if not isinstance(snapshot, dict):
        return errors + ["snapshot distant invalide"]
    if snapshot.get("platform") != platform:
        errors.append("Le relevé distant ne correspond pas au gestionnaire sélectionné")
    if snapshot.get("columns") != expected_columns:
        errors.append(f"Colonnes distantes incorrectes ou mal ordonnées: attendu {expected_columns}")
    remote_catalog = snapshot.get("label_catalog")
    if not _strings(remote_catalog):
        errors.append("Le catalogue distant des étiquettes n'a pas été relu")
        remote_catalog = []
    if isinstance(remote_catalog, list) and all(isinstance(label, str) for label in remote_catalog) and len({label.casefold() for label in remote_catalog}) != len(remote_catalog):
        errors.append("Le catalogue distant contient des noms d'étiquettes dupliqués")
    for label in catalog:
        if label not in remote_catalog:
            errors.append(f"Étiquette absente ou non nommée sur le service: {label}")

    readback = snapshot.get("readback")
    if not isinstance(readback, dict):
        errors.append("Preuve de relecture distante absente")
    else:
        source = readback.get("source")
        if not isinstance(source, str) or source not in {f"{platform}_connector", "user_browser"}:
            errors.append("La relecture doit provenir du connecteur ou du navigateur utilisateur")
        if source == "user_browser" and not str(readback.get("fallback_reason", "")).strip():
            errors.append("Le recours au navigateur doit expliquer la capacité absente du connecteur")
        if not str(readback.get("reference", "")).startswith("http"):
            errors.append("La preuve de relecture doit référencer l'URL du tableau ou du Project")
        observed_at = _timestamp(readback.get("observed_at"))
        if observed_at is None:
            errors.append("L'horodatage de relecture distante est absent ou invalide")
        last_write = _timestamp(readback.get("last_write_at"))
        if readback.get("last_write_at") and (last_write is None or observed_at is None or observed_at < last_write):
            errors.append("La relecture est antérieure à la dernière écriture distante")
        fields = {field for field in readback.get("fields", []) if isinstance(field, str)} if isinstance(readback.get("fields"), list) else set()
        missing_fields = sorted(READBACK_FIELDS[platform] - fields)
        if missing_fields:
            errors.append(f"Champs distants non relus: {', '.join(missing_fields)}")

    remote_cards = snapshot.get("cards")
    if not isinstance(remote_cards, list):
        return errors + ["La liste distante des cartes n'a pas été relue"]
    by_id: dict[str, dict[str, Any]] = {}
    for card in remote_cards:
        if not isinstance(card, dict):
            errors.append("Le relevé contient une carte invalide")
            continue
        card_id = card.get("id")
        if not isinstance(card_id, str) or not card_id:
            errors.append("Une carte distante n'a pas d'identifiant stable")
        elif card_id in by_id:
            errors.append(f"{card_id}: identifiant dupliqué dans le relevé distant")
        else:
            by_id[card_id] = card
    if plan.get("strict_inventory") and set(by_id) != set(expected_ids):
        errors.append("L'inventaire distant diffère de l'inventaire attendu")
    for expected in cards:
        if not isinstance(expected, dict):
            continue
        card_id = expected.get("id")
        if not isinstance(card_id, str) or not card_id:
            continue
        actual = by_id.get(card_id)
        if actual is None:
            errors.append(f"{card_id}: carte absente du service distant")
            continue
        for field in ("title", "status", "priority", "description"):
            left = expected.get(field, "")
            right = actual.get(field, "")
            if field == "description" and isinstance(left, str) and isinstance(right, str):
                left, right = left.replace("\r\n", "\n").rstrip(), right.replace("\r\n", "\n").rstrip()
            if left != right:
                errors.append(f"{card_id}: champ {field} différent du manifeste")
        actual_labels = actual.get("labels")
        if not _strings(actual_labels):
            actual_labels = []
        expected_labels = expected.get("labels", []) if _strings(expected.get("labels")) else []
        for label in expected_labels:
            if label not in actual_labels:
                errors.append(f"{card_id}: étiquette non attachée: {label}")
        expected_checklist = expected.get("checklist", [])
        actual_checklist = actual.get("checklist")
        if not isinstance(actual_checklist, list):
            actual_checklist = []
        actual_texts = [item.get("text") if isinstance(item, dict) else None for item in actual_checklist]
        if actual_texts != expected_checklist:
            errors.append(f"{card_id}: checklist absente, incomplète ou dans le mauvais ordre")
        if platform == "github":
            expected_assignees = expected.get("assignees", [])
            if actual.get("assignees") != expected_assignees or not _strings(actual.get("assignees")):
                errors.append(f"{card_id}: assignees distants absents ou différents du manifeste")
            for field in ("issue_type", "milestone"):
                if actual.get(field) != expected.get(field) or not str(actual.get(field, "")).strip():
                    errors.append(f"{card_id}: champ distant {field} absent ou différent du manifeste")
            if actual.get("project_fields") != expected.get("project_fields"):
                errors.append(f"{card_id}: champs Project absents ou différents du manifeste")
            expected_state = "closed" if expected.get("status") == expected_columns[-1] else "open"
            if actual.get("issue_state") != expected_state:
                errors.append(f"{card_id}: Issue doit être {expected_state} pour le statut {expected.get('status')}")
            if actual.get("project_status") != expected.get("status"):
                errors.append(f"{card_id}: statut de l'élément Project différent du statut attendu")
            if actual.get("is_draft") is not False:
                errors.append(f"{card_id}: une Issue suivie ne peut pas rester en brouillon")
            if actual.get("project_linked") is not True:
                errors.append(f"{card_id}: Issue non reliée au Project sélectionné")
        if expected.get("status") == expected_columns[-1]:
            if any(not isinstance(item, dict) or item.get("checked") is not True for item in actual_checklist):
                errors.append(f"{card_id}: statut terminé avec une checklist ouverte")
            if actual.get("delivery_verified") is not True:
                errors.append(f"{card_id}: livraison non vérifiée avant le statut terminé")
            proof = actual.get("completion_evidence")
            if not _strings(proof):
                errors.append(f"{card_id}: preuve de clôture absente")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--plan", required=True, help="Manifeste JSON attendu")
    parser.add_argument("--snapshot", help="Relevé distant normalisé après relecture")
    args = parser.parse_args()
    try:
        plan = json.loads(Path(args.plan).read_text(encoding="utf-8"))
        snapshot = json.loads(Path(args.snapshot).read_text(encoding="utf-8")) if args.snapshot else None
    except (OSError, json.JSONDecodeError) as error:
        print(f"TRACKER: JSON illisible: {error}", file=sys.stderr)
        return 2
    errors = validate(plan, snapshot)
    if errors:
        for error in errors:
            print(f"TRACKER: {error}", file=sys.stderr)
        return 1
    print("TRACKER: plan valide" if snapshot is None else "TRACKER: relevé distant conforme")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
