from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import AllowAny

from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenRefreshView   # <<< ADD THIS

from debts.serializers.auth_serializers import SignupSerializer, LoginSerializer
from debts.controllers.auth_controllers import AuthSignupController, AuthLoginController
from debts.utils.api_response import generate_success_response, generate_error_response


class SignupAPI(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        ser = SignupSerializer(data=request.data)
        ser.is_valid(raise_exception=True)

        try:
            controller = AuthSignupController(request.data)
            user_data = controller.signup()
            return Response(
                generate_success_response(user_data, message="Signup successful"),
                status=status.HTTP_201_CREATED
            )
        except Exception as exc:
            return Response(generate_error_response(str(exc)), status=status.HTTP_400_BAD_REQUEST)


class LoginAPI(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        ser = LoginSerializer(data=request.data)
        ser.is_valid(raise_exception=True)

        try:
            controller = AuthLoginController(request.data)
            user_data = controller.login()
            user = controller.user   # authenticated user instance

            refresh = RefreshToken.for_user(user)

            data = {
                "access": str(refresh.access_token),
                "refresh": str(refresh),
                "user": {
                    "id": user.id,
                    "username": user.username,
                }
            }

            return Response(
                generate_success_response(data, message="Login successful"),
                status=status.HTTP_200_OK
            )

        except ValueError as exc:
            return Response(generate_error_response(str(exc)), status=status.HTTP_400_BAD_REQUEST)


class LogoutAPI(APIView):
    def post(self, request):
        # if you implement token invalidation, add here.
        return Response(generate_success_response({}, message="Logged out"), status=status.HTTP_200_OK)



class RefreshTokenAPI(TokenRefreshView):
    permission_classes = [AllowAny]