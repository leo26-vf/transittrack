from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import GpsPositionViewSet

router = DefaultRouter()
router.register(r"", GpsPositionViewSet, basename="positions")

urlpatterns = [
    path("", include(router.urls)),
]