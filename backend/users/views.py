from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from django.contrib.auth.models import User

@api_view(['POST'])
@permission_classes([AllowAny])
def register(request):
    data = request.data

    # Vérifications
    if User.objects.filter(username=data.get('username')).exists():
        return Response(
            {"error": "Ce nom d'utilisateur existe déjà"},
            status=status.HTTP_400_BAD_REQUEST
        )

    if User.objects.filter(email=data.get('email', '')).exists():
        return Response(
            {"error": "Cet email est déjà utilisé"},
            status=status.HTTP_400_BAD_REQUEST
        )

    if len(data.get('password', '')) < 6:
        return Response(
            {"error": "Mot de passe trop court — minimum 6 caractères"},
            status=status.HTTP_400_BAD_REQUEST
        )

    # Créer l'utilisateur
    user = User.objects.create_user(
        username  = data.get('username'),
        email     = data.get('email', ''),
        password  = data.get('password'),
        first_name = data.get('nom', ''),
    )

    return Response({
        "message": "Compte créé avec succès !",
        "username": user.username,
        "email": user.email,
    }, status=status.HTTP_201_CREATED)