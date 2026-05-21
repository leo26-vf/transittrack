from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Vehicle, GpsTracker
from .serializers import VehicleSerializer, GpsTrackerSerializer
from positions.models import GpsPosition
from positions.serializers import GpsPositionSerializer

class VehicleViewSet(viewsets.ModelViewSet):
    queryset         = Vehicle.objects.all().order_by("-created_at")
    serializer_class = VehicleSerializer

    @action(detail=True, methods=["get"], url_path="last-position")
    def last_position(self, request, pk=None):
        """Retourne la dernière position GPS du véhicule"""
        vehicle = self.get_object()
        try:
            pos = vehicle.tracker.positions.first()
            if pos:
                return Response(GpsPositionSerializer(pos).data)
            return Response({"message": "Pas de position"}, status=404)
        except Exception:
            return Response({"message": "Pas de tracker"}, status=404)

    @action(detail=True, methods=["get"], url_path="history")
    def history(self, request, pk=None):
        """Retourne l'historique des positions GPS"""
        vehicle  = self.get_object()
        limit    = int(request.query_params.get("limit", 50))
        try:
            positions = vehicle.tracker.positions.all()[:limit]
            return Response(GpsPositionSerializer(positions, many=True).data)
        except Exception:
            return Response([], status=200)