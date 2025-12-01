from django.db import connection
from django.db.utils import OperationalError

from debts.models import Profile, Entry


# =====================================================================
#  BASE DB MANAGER  (Lightweight version for TrackIt)
# =====================================================================
class BaseDBManager:
    model = None

    # ------- Basic GET -------
    def get(self, **filters):
        try:
            return self.model.objects.get(**filters)
        except self.model.DoesNotExist:
            return None

    # ------- Create -------
    def create(self, **data):
        return self.model.objects.create(**data)

    # ------- Filter -------
    def filter(self, **filters):
        return self.model.objects.filter(**filters)

    # ------- Update multiple items -------
    def update(self, filters: dict, updates: dict):
        try:
            return self.model.objects.filter(**filters).update(**updates)
        except OperationalError:
            return self.model.objects.filter(**filters).update(**updates)

    # ------- Update 1 object -------
    def update_obj(self, obj, **updates):
        for k, v in updates.items():
            setattr(obj, k, v)
        obj.save(update_fields=list(updates.keys()))
        return obj

    # ------- Raw SQL (used rarely) -------
    def raw(self, query):
        return self.model.objects.raw(query)

    # ------- Execute raw SQL & return dict rows -------
    def raw_dict(self, query):
        with connection.cursor() as cursor:
            cursor.execute(query)
            cols = [col[0] for col in cursor.description]
            return [
                dict(zip(cols, row))
                for row in cursor.fetchall()
            ]


# =====================================================================
#  PROFILE DB MANAGER
# =====================================================================
class ProfileDB(BaseDBManager):
    model = Profile

    def get_or_create_profile(self, user):
        """Safe helper used in repayment plan flow."""
        profile, created = Profile.objects.get_or_create(user=user)
        return profile


# =====================================================================
#  ENTRY DB MANAGER
# =====================================================================
class EntryDB(BaseDBManager):
    model = Entry

    def get_user_entries(self, user):
        return Entry.objects.filter(user=user).order_by("-created_at")

    def get_unsettled_entries(self, user):
        return Entry.objects.filter(user=user, is_settled=False)

    def get_unsettled_take_entries(self, user):
        return Entry.objects.filter(
            user=user,
            is_settled=False,
            entry_type="TAKE"
        )
