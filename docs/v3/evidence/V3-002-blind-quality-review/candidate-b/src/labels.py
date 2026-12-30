import re


def normalize_label(value):
    """Normalize a user-facing label to a lowercase kebab-case slug."""
    if not isinstance(value, str):
        return None
    label = re.sub(r"[\s_]+", "-", value.strip().lower())
    label = re.sub(r"-+", "-", label).strip("-")
    return label or None
