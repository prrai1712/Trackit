from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status

from debts.serializers.repayment_plan_serializers import RepaymentPlanInputSerializer
from debts.controllers.repayment_plan_controller import RepaymentPlanController
from debts.utils.auth_mixin import AuthMixin
from debts.utils.api_response import generate_success_response, generate_error_response


class RepaymentPlanGenerateAPI(AuthMixin, APIView):

    def post(self, request):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        ser = RepaymentPlanInputSerializer(data=request.data)
        ser.is_valid(raise_exception=True)

        controller = RepaymentPlanController(request_data=ser.validated_data, user=request.user)

        ok = controller.generate()
        result = controller.get_result()

        if not ok:
            return Response(generate_error_response(result), status=400)

        return Response(generate_success_response(result), status=200)
