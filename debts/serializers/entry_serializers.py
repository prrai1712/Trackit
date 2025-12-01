# debts/serializers/entry_serializers.py
from rest_framework import serializers
from debts.models import Entry

class EntryListSerializer(serializers.Serializer):
    user_id = serializers.IntegerField()

class EntryCreateSerializer(serializers.Serializer):
    user_id = serializers.IntegerField()
    friend_name = serializers.CharField(max_length=255)
    amount = serializers.FloatField()
    entry_type = serializers.ChoiceField(choices=["TAKE", "GIVE"])
    category = serializers.CharField(max_length=255, allow_null=True, allow_blank=True, required=False)
    notes = serializers.CharField(allow_blank=True, required=False)

class EntryDetailSerializer(serializers.Serializer):
    entry_id = serializers.IntegerField()
    class Meta:
        model = Entry
        fields = ["id", "friend_name", "amount", "entry_type", "category", "notes", "created_at", "priority"]
