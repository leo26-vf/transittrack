from django.db import models
from django.contrib.auth.models import User

class UserProfile(models.Model):
    ROLES = [
        ("super_admin",  "Super Admin"),
        ("admin",        "Admin Entreprise"),
        ("gestionnaire", "Gestionnaire Flotte"),
        ("conducteur",   "Conducteur"),
        ("client",       "Client"),
    ]

    user       = models.OneToOneField(
                     User, on_delete=models.CASCADE,
                     related_name="profile")
    role       = models.CharField(
                     max_length=20,
                     choices=ROLES,
                     default="client")
    entreprise = models.CharField(max_length=200, blank=True)
    telephone  = models.CharField(max_length=20, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.user.username} — {self.role}"