"""Main URL configuration for taxi_platform."""
from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView, SpectacularRedocView

from taxi_platform.interfaces.api.auth.views import (
    PassengerRegisterView, DriverRegisterView, UserLoginView,
    GetMeView, UpdateMeView, LogoutView,
)
from taxi_platform.interfaces.api.support.views import (
    SubmitTicketView, MyTicketsView,
    AdminTicketsView, AdminTicketDetailView,
)
from taxi_platform.interfaces.api.ride.views import (
    RequestRideView, RideDetailView, MyRidesView, AvailableRidesView,
    AcceptRideView, StartRideView, CompleteRideView, CancelRideView,
)
from taxi_platform.interfaces.api.driver.views import (
    DriversListView, DriverMeView, DriverProfileView,
    DriverAvailabilityView, DriverLocationView, DriverEarningsView,
    DriverApproveView, PendingDriversView,
)
from taxi_platform.interfaces.api.rating.views import (
    RatingsListView, RateView, PaymentListView,
)
from taxi_platform.interfaces.api.admin.views import (
    DashboardStatsView, ApproveDriverView, AdminUsersListView,
    SuspendUserView, ReportedAccountsView, SuspendReportedAccountView,
    AdminFaresView, AdminRidesListView, AdminSettingsView,
)
from taxi_platform.interfaces.api.admin.init_firestore import InitializeFirestoreView

urlpatterns = [

    # ── OpenAPI / Swagger ──────────────────────────────────────────
    path("api/schema/", SpectacularAPIView.as_view(), name="schema"),
    path("api/docs/", SpectacularSwaggerView.as_view(url_name="schema"), name="swagger-ui"),
    path("api/redoc/", SpectacularRedocView.as_view(url_name="schema"), name="redoc"),

    # ── Auth ───────────────────────────────────────────────────────
    path("api/v1/auth/register/passenger/", PassengerRegisterView.as_view(), name="register-passenger"),
    path("api/v1/auth/register/driver/",    DriverRegisterView.as_view(),    name="register-driver"),
    path("api/v1/auth/login/",              UserLoginView.as_view(),          name="login"),
    path("api/v1/auth/me/",                 GetMeView.as_view(),              name="me"),
    path("api/v1/auth/me/update/",          UpdateMeView.as_view(),           name="me-update"),
    path("api/v1/auth/logout/",             LogoutView.as_view(),             name="logout"),
    path("api/v1/support/ticket/",           SubmitTicketView.as_view(),        name="submit-ticket"),
    path("api/v1/support/my-tickets/",      MyTicketsView.as_view(),           name="my-tickets"),
    path("api/v1/auth/token/refresh/",      TokenRefreshView.as_view(),       name="token-refresh"),

    # ── Rides (specific paths before parameterised) ───────────────
    path("api/v1/rides/",                        RequestRideView.as_view(),    name="request-ride"),
    path("api/v1/rides/my-rides/",               MyRidesView.as_view(),        name="my-rides"),
    path("api/v1/rides/available/",              AvailableRidesView.as_view(), name="available-rides"),
    path("api/v1/rides/<str:ride_id>/",          RideDetailView.as_view(),     name="ride-detail"),
    path("api/v1/rides/<str:ride_id>/accept/",   AcceptRideView.as_view(),     name="accept-ride"),
    path("api/v1/rides/<str:ride_id>/start/",    StartRideView.as_view(),      name="start-ride"),
    path("api/v1/rides/<str:ride_id>/complete/", CompleteRideView.as_view(),   name="complete-ride"),
    path("api/v1/rides/<str:ride_id>/cancel/",   CancelRideView.as_view(),     name="cancel-ride"),

    # ── Drivers (specific paths before parameterised) ─────────────
    path("api/v1/drivers/",                         DriversListView.as_view(),        name="drivers-list"),
    path("api/v1/drivers/me/",                       DriverMeView.as_view(),           name="driver-me"),
    path("api/v1/drivers/availability/",             DriverAvailabilityView.as_view(), name="driver-availability"),
    path("api/v1/drivers/location/",                 DriverLocationView.as_view(),     name="driver-location"),
    path("api/v1/drivers/earnings/",                 DriverEarningsView.as_view(),     name="driver-earnings"),
    path("api/v1/drivers/<str:driver_id>/",          DriverProfileView.as_view(),      name="driver-profile"),
    path("api/v1/drivers/<str:driver_id>/approve/",  DriverApproveView.as_view(),      name="driver-approve"),

    # ── Admin ──────────────────────────────────────────────────────
    # Support admin
    path("api/v1/admin/support/tickets/",
         AdminTicketsView.as_view(),                    name="admin-support-tickets"),
    path("api/v1/admin/support/tickets/<str:ticket_id>/",
         AdminTicketDetailView.as_view(),               name="admin-support-ticket-detail"),

    path("api/v1/admin/init-firestore/",            InitializeFirestoreView.as_view(),  name="admin-init-firestore"),
    path("api/v1/admin/dashboard/stats/",           DashboardStatsView.as_view(),       name="admin-dashboard"),
    path("api/v1/admin/drivers/pending/",           PendingDriversView.as_view(),       name="pending-drivers"),
    path("api/v1/admin/drivers/<str:driver_id>/approve/", ApproveDriverView.as_view(),  name="admin-approve-driver"),
    path("api/v1/admin/users/",                     AdminUsersListView.as_view(),       name="admin-users"),
    path("api/v1/admin/users/<str:user_id>/suspend/",    SuspendUserView.as_view(),     name="admin-suspend-user"),
    path("api/v1/admin/reported-accounts/",         ReportedAccountsView.as_view(),    name="admin-reported-accounts"),
    path("api/v1/admin/accounts/<str:account_id>/suspend/", SuspendReportedAccountView.as_view(), name="admin-suspend-account"),
    path("api/v1/admin/fares/",                     AdminFaresView.as_view(),           name="admin-fares"),
    path("api/v1/admin/rides/",                     AdminRidesListView.as_view(),       name="admin-rides"),
    path("api/v1/admin/settings/",                  AdminSettingsView.as_view(),        name="admin-settings"),

    # ── Ratings & Payments ─────────────────────────────────────────
    path("api/v1/ratings/",      RatingsListView.as_view(), name="ratings-list"),
    path("api/v1/ratings/rate/", RateView.as_view(),        name="rate"),
    path("api/v1/payments/",     PaymentListView.as_view(), name="payments-list"),
]
