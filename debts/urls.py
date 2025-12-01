from django.urls import path, include

# Web Views
from .views.web.home_views import HomeView
from .views.web.auth_views import (
    SignupView,
    LoginView,
    LogoutView,
    ChangePasswordView,
)
from .views.web.account_views import (
    DashboardView,
    ProfileView,
)
from .views.web.entry_views import (
    EntryListView,
    EntryCreateView,
    EntryDetailView,
)
from .views.web.repayment_views import (
    RepaymentPlanView,
    RepaymentDetailView,
)

# ---------------------------
# Grouped URLs (Web)
# ---------------------------

auth_urls = [
    path("signup/", SignupView.as_view(), name="signup"),
    path("login/", LoginView.as_view(), name="login"),
    path("logout/", LogoutView.as_view(), name="logout"),
    path("change-password/", ChangePasswordView.as_view(), name="change-password"),
]

account_urls = [
    path("dashboard/", DashboardView.as_view(), name="dashboard"),
    path("profile/", ProfileView.as_view(), name="profile"),
]

entry_urls = [
    path("", EntryListView.as_view(), name="entry-list"),
    path("create/", EntryCreateView.as_view(), name="entry-create"),
    path("<int:pk>/", EntryDetailView.as_view(), name="entry-detail"),
]

repayment_urls = [
    path("", RepaymentPlanView.as_view(), name="repayment-plan"),
    path("<int:pk>/", RepaymentDetailView.as_view(), name="repayment-detail"),
]

# ---------------------------
# Main Web URL Patterns
# ---------------------------

urlpatterns = [
    path("", HomeView.as_view(), name="home"),

    # Web grouped routes
    path("auth/", include(auth_urls)),
    path("account/", include(account_urls)),
    path("entries/", include(entry_urls)),
    path("repayment/", include(repayment_urls)),
]
