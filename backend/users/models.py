from django.db import models
from django.contrib.auth.models import User


class Entreprise(models.Model):
    nom       = models.CharField(max_length=200)
    adresse   = models.CharField(max_length=300, blank=True)
    telephone = models.CharField(max_length=20, blank=True)
    email     = models.EmailField(blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.nom

    class Meta:
        ordering = ['nom']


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
    entreprise = models.ForeignKey(
                     Entreprise,
                     on_delete=models.SET_NULL,
                     null=True, blank=True,
                     related_name="membres")
    telephone  = models.CharField(
                     max_length=20, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.user.username} — {self.role}"