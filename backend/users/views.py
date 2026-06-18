from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from django.contrib.auth.models import User
from .models import UserProfile, Entreprise
from .serializers import UserSerializer, EntrepriseSerializer


# ── Liste entreprises ────────────────────────────────────
@api_view(['GET'])
@permission_classes([AllowAny])
def entreprise_list(request):
    """Retourne la liste des entreprises actives"""
    entreprises = Entreprise.objects.filter(is_active=True)
    serializer  = EntrepriseSerializer(entreprises, many=True)
    return Response(serializer.data)


# ── Inscription ──────────────────────────────────────────
@api_view(['POST'])
@permission_classes([AllowAny])
def register(request):
    data = request.data

    if User.objects.filter(
            username=data.get('username')).exists():
        return Response(
            {"error": "Ce nom d'utilisateur existe déjà"},
            status=status.HTTP_400_BAD_REQUEST)

    if data.get('email') and \
       User.objects.filter(
           email=data.get('email')).exists():
        return Response(
            {"error": "Cet email est déjà utilisé"},
            status=status.HTTP_400_BAD_REQUEST)

    if len(data.get('password', '')) < 6:
        return Response(
            {"error": "Mot de passe trop court"},
            status=status.HTTP_400_BAD_REQUEST)

    user = User.objects.create_user(
        username   = data.get('username'),
        email      = data.get('email', ''),
        password   = data.get('password'),
        first_name = data.get('nom', ''),
    )

    # Récupérer l'entreprise choisie
    entreprise = None
    entreprise_id = data.get('entreprise_id')
    if entreprise_id:
        try:
            entreprise = Entreprise.objects.get(
                id=entreprise_id)
        except Entreprise.DoesNotExist:
            pass

    UserProfile.objects.create(
        user       = user,
        role       = data.get('role', 'client'),
        entreprise = entreprise,
        telephone  = data.get('telephone', ''),
    )

    return Response({
        "message":    "Compte créé avec succès !",
        "username":   user.username,
        "role":       data.get('role', 'client'),
        "entreprise": entreprise.nom if entreprise else None,
    }, status=status.HTTP_201_CREATED)


# ── Me ───────────────────────────────────────────────────
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def me(request):
    serializer = UserSerializer(request.user)
    return Response(serializer.data)


# ── Liste utilisateurs ───────────────────────────────────
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def user_list(request):
    users      = User.objects.all().order_by('-date_joined')
    serializer = UserSerializer(users, many=True)
    return Response(serializer.data)


# ── Supprimer utilisateur ────────────────────────────────
@api_view(['DELETE'])
@permission_classes([IsAuthenticated])
def delete_user(request, user_id):
    try:
        if request.user.id == user_id:
            return Response(
                {"error": "Impossible de supprimer votre propre compte"},
                status=status.HTTP_400_BAD_REQUEST)
        user     = User.objects.get(id=user_id)
        username = user.username
        user.delete()
        return Response(
            {"message": f"{username} supprimé"},
            status=status.HTTP_200_OK)
    except User.DoesNotExist:
        return Response(
            {"error": "Utilisateur introuvable"},
            status=status.HTTP_404_NOT_FOUND)