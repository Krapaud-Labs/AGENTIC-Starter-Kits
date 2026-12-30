import re


def normalize_label(value):
    """Normalize a user-facing label to a lowercase kebab-case slug."""
    if not isinstance(value, str):
        return None
    value = re.sub(r"[\s_]+", "-", value.strip().lower())
    value = re.sub(r"-+", "-", value).strip("-")
    return value or None
