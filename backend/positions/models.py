from django.db import models
from vehicles.models import GpsTracker

class GpsPosition(models.Model):
    tracker    = models.ForeignKey(
                     GpsTracker, on_delete=models.CASCADE,
                     related_name="positions")
    latitude   = models.FloatField()
    longitude  = models.FloatField()
    speed      = models.FloatField(default=0)
    timestamp  = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True) 

    class Meta:
        ordering = ["-timestamp"]

    def __str__(self):
        return f"{self.tracker.imei} @ {self.timestamp}" 