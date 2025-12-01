from rest_framework import serializers

class DashboardRequestSerializer(serializers.Serializer):
    user_id = serializers.IntegerField()


class DashboardEntrySerializer(serializers.Serializer):
    id = serializers.IntegerField()
    title = serializers.CharField(allow_blank=True)
    amount = serializers.FloatField()
    entry_type = serializers.CharField()
    created_at = serializers.CharField()
