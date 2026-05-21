from rest_framework import serializers
from .models import GpsPosition

class GpsPositionSerializer(serializers.ModelSerializer):
    imei = serializers.CharField(source="tracker.imei", read_only=True)
    immatriculation = serializers.CharField(
        source="tracker.vehicle.immatriculation",
        read_only=True
    )

    class Meta:
        model  = GpsPosition
        fields = ["id", "imei", "immatriculation",
                  "latitude", "longitude", "speed",
                  "timestamp", "created_at"]