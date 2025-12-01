from debts.db_manager.db_manager import ProfileDB


class ProfileDataController:

    @staticmethod
    def get_profile_by_user_id(user_id):
        return ProfileDB().get(user_id=user_id)

    @staticmethod
    def create_profile(user_id, salary=0, rent=0, expenses=0, essentials=0):
        return ProfileDB().create(
            user_id=user_id,
            salary=salary,
            rent=rent,
            expenses=expenses,
            essentials=essentials,
        )

    @staticmethod
    def update_profile(user_id, **updates):
        return ProfileDB().update_via_filter(
            filters={"user_id": user_id},
            updates=updates,
        )

    @staticmethod
    def get_all_profiles():
        return ProfileDB().filter()

    @staticmethod
    def delete_profile(user_id):
        return ProfileDB().update_via_filter(
            filters={"user_id": user_id},
            updates={"is_active": False},
        )
