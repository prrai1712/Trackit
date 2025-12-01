def normalize_entry_type(value: str) -> str:
    """
    Normalize all variations of entry types into:
    - TAKE → user borrowed
    - GIVE → user lent
    - OTHER → non-debt entries
    """
    if not value:
        return "OTHER"

    v = value.strip().lower()

    TAKE_WORDS = {"take", "borrow", "loan", "debt", "due", "owed"}
    GIVE_WORDS = {"give", "lend", "lent", "gave"}

    if v in TAKE_WORDS:
        return "TAKE"

    if v in GIVE_WORDS:
        return "GIVE"

    return "OTHER"
