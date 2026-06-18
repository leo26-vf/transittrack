from rest_framework import serializers
from django.contrib.auth.models import User
from .models import UserProfile, Entreprise


class EntrepriseSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Entreprise
        fields = ["id", "nom", "adresse",
                  "telephone", "email"]


class UserProfileSerializer(serializers.ModelSerializer):
    entreprise = EntrepriseSerializer(read_only=True)

    class Meta:
        model  = UserProfile
        fields = ["role", "entreprise", "telephone"]


class UserSerializer(serializers.ModelSerializer):
    profile = UserProfileSerializer(read_only=True)

    class Meta:
        model  = User
        fields = ["id", "username", "email",
                  "first_name", "last_name", "profile"]