from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Vehicle, GpsTracker
from .serializers import VehicleSerializer, GpsTrackerSerializer

class VehicleViewSet(viewsets.ModelViewSet):
    queryset         = Vehicle.objects.all().order_by("-created_at")
    serializer_class = VehicleSerializer

    def destroy(self, request, *args, **kwargs):
        vehicle = self.get_object()
        immat   = vehicle.immatriculation
        vehicle.delete()
        return Response(
            {"message": f"{immat} supprimé avec succès"},
            status=status.HTTP_204_NO_CONTENT
        )

    @action(detail=True, methods=["get"], url_path="last-position")
    def last_position(self, request, pk=None):
        vehicle = self.get_object()
        try:
            pos = vehicle.tracker.positions.first()
            if pos:
                from positions.serializers import GpsPositionSerializer
                return Response(GpsPositionSerializer(pos).data)
            return Response(
                {"message": "Pas de position"},
                status=status.HTTP_404_NOT_FOUND
            )
        except Exception:
            return Response(
                {"message": "Pas de tracker"},
                status=status.HTTP_404_NOT_FOUND
            )

    @action(detail=True, methods=["get"], url_path="history")
    def history(self, request, pk=None):
        vehicle = self.get_object()
        limit   = int(request.query_params.get("limit", 50))
        try:
            from positions.serializers import GpsPositionSerializer
            positions = vehicle.tracker.positions.all()[:limit]
            return Response(
                GpsPositionSerializer(positions, many=True).data
            )
        except Exception:
            return Response([], status=status.HTTP_200_OK) 