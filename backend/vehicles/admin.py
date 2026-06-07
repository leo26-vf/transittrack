from django.contrib import admin
from .models import Vehicle, GpsTracker

@admin.register(Vehicle)
class VehicleAdmin(admin.ModelAdmin):
    list_display  = ["immatriculation", "marque", "modele",
                     "chauffeur", "is_active", "created_at"]
    search_fields = ["immatriculation", "marque", "chauffeur"]
    list_filter   = ["is_active", "marque"]
    ordering      = ["-created_at"]

@admin.register(GpsTracker)
class GpsTrackerAdmin(admin.ModelAdmin):
    list_display  = ["imei", "vehicle", "is_online",
                     "battery", "signal", "last_seen"]
    list_filter   = ["is_online"]
    search_fields = ["imei"]