from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import GpsPosition
from .serializers import GpsPositionSerializer

class GpsPositionViewSet(viewsets.ReadOnlyModelViewSet):
    queryset         = GpsPosition.objects.all().order_by("-timestamp")
    serializer_class = GpsPositionSerializer

    @action(detail=False, methods=["get"], url_path="live")
    def live(self, request):
        """Retourne la dernière position de tous les véhicules"""
        from vehicles.models import GpsTracker
        results = []
        for tracker in GpsTracker.objects.filter(is_online=True):
            pos = tracker.positions.first()
            if pos:
                results.append(GpsPositionSerializer(pos).data)
        return Response(results)