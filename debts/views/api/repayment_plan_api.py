from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status

from debts.serializers.repayment_plan_serializers import RepaymentPlanInputSerializer
from debts.controllers.repayment_plan_controller import RepaymentPlanController
from debts.utils.auth_mixin import AuthMixin
from debts.utils.api_response import generate_success_response, generate_error_response
from debts.models import Profile



class RepaymentPlanGenerateAPI(AuthMixin, APIView):
    def post(self, request):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error
        
        user = request.user
        data = request.data

        # 1️⃣ Save repayment settings inside Profile
        profile, _ = Profile.objects.get_or_create(user=user)
        profile.salary = data.get("salary", 0) or 0
        profile.rent = data.get("rent", 0) or 0
        profile.expenses = data.get("expenses", 0) or 0
        profile.essentials = data.get("essentials", 0) or 0
        profile.save()

        # 2️⃣ Existing logic
        controller = RepaymentPlanController(data, user)
        success = controller.generate()

        return Response(generate_success_response(controller.get_result()))


class RepaymentSettingsAPI(AuthMixin, APIView):
    def get(self, request):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error
        
        user = request.user

        profile, _ = Profile.objects.get_or_create(user=user)

        data = {
            "salary": float(profile.salary),
            "rent": float(profile.rent),
            "expenses": float(profile.expenses),
            "essentials": float(profile.essentials),
        }

        return Response(generate_success_response(data))
