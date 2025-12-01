# debts/controllers/entry_controller.py
from debts.models import Entry
from django.shortcuts import get_object_or_404
from django.utils.timezone import now

class EntryListController:
    def __init__(self, request_data, headers_data=None, payload_token=None):
        self.user_id = request_data.get("user_id")
        self.headers = headers_data or {}
        self.payload = payload_token
        self._result = None

    def get_entry_list(self):
        qs = Entry.objects.filter(user_id=self.user_id).order_by("-created_at")
        # return list of dicts with friend_name and category explicitly
        self._result = list(
            qs.values(
                "id",
                "friend_name",
                "category",
                "amount",
                "entry_type",
                "is_settled",
                "created_at",
            )
        )
        return self._result

    def get_result(self):
        return self._result or []


class EntryCreateController:
    def __init__(self, request_data, headers_data=None, payload_token=None):
        self.request_data = request_data
        self._created = None

    def create_entry(self):
        entry = Entry.objects.create(
            user_id=self.request_data.get("user_id"),
            friend_name=self.request_data.get("friend_name") or self.request_data.get("title"),
            category=self.request_data.get("category"),
            amount=self.request_data.get("amount"),
            entry_type=self.request_data.get("entry_type"),
            notes=self.request_data.get("notes", ""),
        )
        self._created = {"id": entry.id}
        return self._created

    def get_result(self):
        return self._created


class EntryDetailController:
    def __init__(self, request_data):
        self.entry_id = request_data.get("entry_id")
        self._result = None

    def get_detail(self):
        entry = get_object_or_404(Entry, id=self.entry_id)
        self._result = {
            "id": entry.id,
            "friend_name": entry.friend_name,
            "category": entry.category,
            "amount": float(entry.amount or 0),
            "entry_type": entry.entry_type,
            "is_settled": entry.is_settled,
            "notes": entry.notes,
            "created_at": entry.created_at,
            "settled_at": entry.settled_at,
        }
        return self._result

    def get_result(self):
        return self._result
    