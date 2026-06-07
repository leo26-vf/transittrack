from rest_framework import serializers
from .models import Vehicle, GpsTracker

class GpsTrackerSerializer(serializers.ModelSerializer):
    class Meta:
        model  = GpsTracker
        fields = ["id", "imei", "is_online", "battery",
                  "signal", "last_seen"]

class VehicleSerializer(serializers.ModelSerializer):
    tracker = GpsTrackerSerializer(read_only=True)

    class Meta:
        model  = Vehicle
        fields = ["id", "immatriculation", "marque", "modele",
                  "chauffeur", "is_active", "tracker", "created_at"]