# debts/views/api/dashboard_api.py

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status

from debts.serializers.dashboard_serializers import DashboardRequestSerializer
from debts.controllers.dashboard_controller import DashboardController
from debts.utils.api_response import generate_success_response
from debts.utils.auth_mixin import AuthMixin


class DashboardAPI(AuthMixin, APIView):
    def get(self, request, user_id):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        ser = DashboardRequestSerializer(data={"user_id": user_id})
        ser.is_valid(raise_exception=True)

        controller = DashboardController(request_data=ser.validated_data, user=request.user)
        controller.build()
        return Response(generate_success_response(controller.get_result()), status=status.HTTP_200_OK)
