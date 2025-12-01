from django.views import View
from django.shortcuts import render, redirect
from django.contrib.auth import authenticate, login, logout
from django.contrib import messages
from debts.models import Profile


class SignupView(View):
    def get(self, request):
        return render(request, "registration/signup.html")

    def post(self, request):
        username = request.POST.get("username")
        password = request.POST.get("password")

        if Profile.objects.filter(user_id=username).exists():
            messages.error(request, "User already exists")
            return redirect("signup")

        Profile.objects.create(user_id=username)
        messages.success(request, "Signup successful. Please log in.")
        return redirect("login")


class LoginView(View):
    def get(self, request):
        return render(request, "registration/login.html")

    def post(self, request):
        username = request.POST.get("username")
        password = request.POST.get("password")

        user = authenticate(request, username=username, password=password)
        if user is None:
            messages.error(request, "Invalid credentials")
            return redirect("login")

        login(request, user)
        return redirect("dashboard")


class LogoutView(View):
    def get(self, request):
        logout(request)
        return redirect("login")


class ChangePasswordView(View):
    def get(self, request):
        return render(request, "debts/change_password.html")

    def post(self, request):
        old_pw = request.POST.get("old_password")
        new_pw = request.POST.get("new_password")

        if not request.user.check_password(old_pw):
            messages.error(request, "Incorrect old password")
            return redirect("change-password")

        request.user.set_password(new_pw)
        request.user.save()
        messages.success(request, "Password changed successfully")
        return redirect("login")
