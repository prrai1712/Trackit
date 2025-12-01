from rest_framework import serializers

class RepaymentPlanInputSerializer(serializers.Serializer):
    salary = serializers.FloatField()
    rent = serializers.FloatField()
    expenses = serializers.FloatField()
    essentials = serializers.FloatField()
    priorities = serializers.DictField(required=False)
