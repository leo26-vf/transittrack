from django.contrib import admin
from .models import UserProfile, Entreprise

@admin.register(Entreprise)
class EntrepriseAdmin(admin.ModelAdmin):
    list_display  = ["nom", "telephone", "email", "is_active"]
    search_fields = ["nom", "email"]
    list_filter   = ["is_active"]

@admin.register(UserProfile)
class UserProfileAdmin(admin.ModelAdmin):
    list_display  = ["user", "role", "entreprise", "created_at"]
    list_filter   = ["role", "entreprise"]
    search_fields = ["user__username"]