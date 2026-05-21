from django.contrib import admin
from .models import GpsPosition

@admin.register(GpsPosition)
class GpsPositionAdmin(admin.ModelAdmin):
    list_display  = ["tracker", "latitude", "longitude", "speed", "timestamp"]
    list_filter   = ["tracker"]
    ordering      = ["-timestamp"] 