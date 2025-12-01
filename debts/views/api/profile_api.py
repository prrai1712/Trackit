from rest_framework import status
from rest_framework.views import APIView
from rest_framework.response import Response

from debts.serializers.profile_serializers import ProfileFetchSerializer, ProfileUpdateSerializer
from debts.controllers.profile_controller import ProfileFetchController, ProfileUpdateController
from debts.utils.api_response import generate_success_response, generate_error_response
from debts.utils.auth_mixin import AuthMixin


class ProfileAPI(AuthMixin, APIView):

    def get(self, request, user_id):
        # Require JWT authentication
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        ser = ProfileFetchSerializer(data={"user_id": user_id})
        ser.is_valid(raise_exception=True)

        controller = ProfileFetchController(request_data={"user_id": user_id})
        controller.fetch()
        result = controller.get_result()

        if not result:
            return Response(generate_error_response("Profile not found"), status=status.HTTP_404_NOT_FOUND)

        return Response(generate_success_response(result), status=status.HTTP_200_OK)

    def put(self, request, user_id):
        # Require JWT authentication
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        data = request.data.copy()
        data["user_id"] = user_id

        ser = ProfileUpdateSerializer(data=data)
        ser.is_valid(raise_exception=True)

        controller = ProfileUpdateController(request_data=data)
        controller.update()

        return Response(generate_success_response(controller.get_result()), status=status.HTTP_200_OK)
