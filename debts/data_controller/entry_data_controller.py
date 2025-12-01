from debts.db_manager.db_manager import EntryDB


class EntryDataController:

    @staticmethod
    def create_entry(user_id, friend_name, amount, entry_type, category=None, notes=None):
        return EntryDB().create(
            user_id=user_id,
            friend_name=friend_name,
            amount=amount,
            entry_type=entry_type,
            category=category,
            notes=notes,
            is_settled=False,
        )

    @staticmethod
    def get_entries_by_user(user_id):
        return EntryDB().filter(user_id=user_id)

    @staticmethod
    def get_unsettled_entries(user_id):
        return EntryDB().filter(
            user_id=user_id,
            is_settled=False,
        )

    @staticmethod
    def get_entry_by_id(entry_id):
        return EntryDB().get(id=entry_id)

    @staticmethod
    def settle_entry(entry_id):
        return EntryDB().update_via_filter(
            filters={"id": entry_id},
            updates={"is_settled": True},
        )

    @staticmethod
    def update_entry(entry_id, **updates):
        return EntryDB().update_via_filter(
            filters={"id": entry_id},
            updates=updates,
        )

    @staticmethod
    def delete_entry(entry_id):
        return EntryDB().update_via_filter(
            filters={"id": entry_id},
            updates={"is_active": False},
        )
