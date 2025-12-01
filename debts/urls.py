from django.urls import path

# Auth APIs
from .views.api.auth_api import SignupAPI, LoginAPI, LogoutAPI, RefreshTokenAPI

# Profile
from .views.api.profile_api import ProfileAPI

# Entry
from .views.api.entry_api import EntryListAPI, EntryCreateAPI, EntryDetailAPI,SettleEntryAPI,DeleteEntryAPI,UpdatePriorityAPI

# Repayment
from .views.api.repayment_plan_api import RepaymentPlanGenerateAPI,RepaymentSettingsAPI

# Dashboard
from .views.api.dashboard_api import DashboardAPI


urlpatterns = [
    # ---------------------
    # Auth (Public)
    # ---------------------
    path("auth/signup/", SignupAPI.as_view(), name="api-signup"),
    path("auth/login/", LoginAPI.as_view(), name="api-login"),
    path("auth/refresh/", RefreshTokenAPI.as_view(), name="api-refresh"),   # << NEW
    path("auth/logout/", LogoutAPI.as_view(), name="api-logout"),
    
    # ---------------------
    # Profile (Protected)
    # ---------------------
    path("profile/<int:user_id>/", ProfileAPI.as_view(), name="api-profile"),

    # ---------------------
    # Entries (Protected)
    # ---------------------
    path("entries/<int:user_id>/", EntryListAPI.as_view(), name="api-entry-list"),
    path("entry/create/<int:user_id>/", EntryCreateAPI.as_view(), name="api-entry-create"),
    path("entry/<int:entry_id>/", EntryDetailAPI.as_view(), name="api-entry-detail"),
    # in debts/api_urls.py (add under Entries section)
    path("entry/priority/<int:entry_id>/", UpdatePriorityAPI.as_view(), name="api-entry-priority"),

    path("entry/settle/<int:entry_id>/", SettleEntryAPI.as_view(), name="api-entry-settle"),
    path("entry/delete/<int:entry_id>/", DeleteEntryAPI.as_view(), name="api-entry-delete"),

    # ---------------------
    # Repayment (Protected)
    # ---------------------
    # path("repayment/<int:user_id>/", RepaymentPlanAPI.as_view(), name="api-repayment-plan"),
    # path("repayment/detail/<int:entry_id>/", RepaymentDetailAPI.as_view(), name="api-repayment-detail"),
    path("repayment/plan/", RepaymentPlanGenerateAPI.as_view(), name="repayment-plan-generate"),
    path("repayment/settings/", RepaymentSettingsAPI.as_view(), name="repayment-settings"),

    # ---------------------
    # Dashboard (Protected)
    # ---------------------

    path("dashboard/<int:user_id>/", DashboardAPI.as_view(), name="api-dashboard"),
]
