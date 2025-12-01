# debts/controllers/profile_controller.py
from debts.models import Profile
from django.shortcuts import get_object_or_404

class ProfileFetchController:
    def __init__(self, request_data):
        self.user_id = request_data.get("user_id")
        self._result = None

    def fetch(self):
        profile = Profile.objects.filter(user_id=self.user_id).first()
        if not profile:
            self._result = None
            return None
        self._result = {
            "username": profile.user.username,
            "full_name": getattr(profile, "full_name", ""),
            "email": getattr(profile, "email", ""),
        }
        return self._result

    def get_result(self):
        return self._result

class ProfileUpdateController:
    def __init__(self, request_data):
        self.user_id = request_data.get("user_id")
        self.full_name = request_data.get("full_name")
        self.email = request_data.get("email")
        self._result = None

    def update(self):
        profile = get_object_or_404(Profile, user_id=self.user_id)
        if self.full_name is not None:
            profile.full_name = self.full_name
        if self.email is not None:
            profile.email = self.email
        profile.save()
        self._result = {"message": "updated"}
        return self._result

    def get_result(self):
        return self._result
