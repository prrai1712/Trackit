from rest_framework_simplejwt.authentication import JWTAuthentication
from rest_framework.response import Response
from rest_framework import status
from debts.utils.api_response import generate_error_response


class AuthMixin:
    def initial(self, request, *args, **kwargs):
        # call DRF initial first
        super().initial(request, *args, **kwargs)

        # authenticate token manually
        authenticator = JWTAuthentication()

        try:
            user_auth = authenticator.authenticate(request)
            if user_auth:
                self.user, self.payload = user_auth
            else:
                self.user, self.payload = None, None
        except Exception:
            self.user, self.payload = None, None

    def require_authentication(self):
        if not self.user:
            return Response(
                generate_error_response("Authentication required"),
                status=status.HTTP_401_UNAUTHORIZED
            )
