from django.contrib.auth.models import User
from django.contrib.auth import authenticate


class AuthSignupController:
    """
    Handles signup logic.
    """
    def __init__(self, request_data):
        self.data = request_data

    def signup(self):
        username = self.data.get("username")
        password = self.data.get("password")

        if not username or not password:
            raise ValueError("Username and password are required.")

        if User.objects.filter(username=username).exists():
            raise ValueError("Username already exists.")

        user = User.objects.create_user(username=username, password=password)

        return {
            "user_id": user.id,
            "username": user.username
        }


class AuthLoginController:
    """
    Handles login logic.
    """
    def __init__(self, request_data):
        self.data = request_data
        self.user = None

    def login(self):
        username = self.data.get("username")
        password = self.data.get("password")

        if not username or not password:
            raise ValueError("Username and password are required.")

        user = authenticate(username=username, password=password)

        if not user:
            raise ValueError("Invalid username or password.")

        self.user = user

        return {
            "user_id": user.id,
            "username": user.username
        }
