def normalize_entry_type(value: str) -> str:
    """
    Convert various labels into unified GIVE / TAKE values.
    """
    if not value:
        return "OTHER"

    v = value.strip().lower()

    take_words = {"take", "borrow", "loan", "debt", "owed", "due"}
    give_words = {"give", "lend", "gave", "lent"}

    if v in take_words:
        return "TAKE"

    if v in give_words:
        return "GIVE"

    return "OTHER"
