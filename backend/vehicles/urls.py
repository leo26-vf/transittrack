from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import VehicleViewSet, export_pdf

router = DefaultRouter()
router.register(r"", VehicleViewSet, basename="vehicles")

urlpatterns = [
    path("export-pdf/", export_pdf, name="export_pdf"),
    path("", include(router.urls)),
]