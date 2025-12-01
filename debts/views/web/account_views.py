from django.views import View
from django.shortcuts import render
from debts.models import Profile


class DashboardView(View):
    def get(self, request):
        profile = Profile.objects.filter(user=request.user).first()
        context = {"profile": profile}
        return render(request, "debts/dashboard.html", context)


class ProfileView(View):
    def get(self, request):
        profile = Profile.objects.filter(user=request.user).first()
        context = {"profile": profile}
        return render(request, "debts/profile.html", context)
