from django.db import models

class Vehicle(models.Model):
    immatriculation = models.CharField(max_length=20, unique=True)
    marque          = models.CharField(max_length=100)
    modele          = models.CharField(max_length=100)
    chauffeur       = models.CharField(max_length=200, blank=True)
    is_active       = models.BooleanField(default=True)
    created_at      = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.immatriculation} — {self.marque} {self.modele}"

class GpsTracker(models.Model):
    imei      = models.CharField(max_length=50, unique=True)
    vehicle   = models.OneToOneField(
                    Vehicle, on_delete=models.SET_NULL,
                    null=True, blank=True, related_name="tracker")
    is_online = models.BooleanField(default=False)
    battery   = models.IntegerField(default=0)
    signal    = models.IntegerField(default=0)
    last_seen = models.DateTimeField(null=True, blank=True)

    def __str__(self):
        return f"Tracker {self.imei}"