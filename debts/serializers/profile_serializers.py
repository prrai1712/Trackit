# debts/serializers/profile_serializers.py
from rest_framework import serializers

class ProfileFetchSerializer(serializers.Serializer):
    user_id = serializers.IntegerField()

class ProfileUpdateSerializer(serializers.Serializer):
    full_name = serializers.CharField(max_length=255, required=False, allow_null=True, allow_blank=True)
    email = serializers.EmailField(required=False, allow_null=True, allow_blank=True)
