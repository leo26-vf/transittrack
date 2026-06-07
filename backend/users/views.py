from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from django.contrib.auth.models import User
from .models import UserProfile
from .serializers import UserSerializer

@api_view(['POST'])
@permission_classes([AllowAny])
def register(request):
    data = request.data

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
            {"error": "Mot de passe trop court"},
            status=status.HTTP_400_BAD_REQUEST
        )

    user = User.objects.create_user(
        username   = data.get('username'),
        email      = data.get('email', ''),
        password   = data.get('password'),
        first_name = data.get('nom', ''),
    )

    # Créer le profil avec rôle
    UserProfile.objects.create(
        user       = user,
        role       = data.get('role', 'client'),
        entreprise = data.get('entreprise', ''),
    )

    return Response({
        "message":  "Compte créé avec succès !",
        "username": user.username,
        "role":     data.get('role', 'client'),
    }, status=status.HTTP_201_CREATED)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def me(request):
    """Retourne les infos de l'utilisateur connecté avec son rôle"""
    serializer = UserSerializer(request.user)
    return Response(serializer.data)

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def user_list(request):
    """Liste tous les utilisateurs"""
    users = User.objects.all().order_by('-date_joined')
    serializer = UserSerializer(users, many=True)
    return Response(serializer.data)