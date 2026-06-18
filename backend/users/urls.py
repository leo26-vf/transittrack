from django.urls import path
from .views import (
    register, me, user_list,
    delete_user, entreprise_list,
)

urlpatterns = [
    path('register/',             register,        name='register'),
    path('me/',                   me,              name='me'),
    path('list/',                 user_list,       name='user_list'),
    path('<int:user_id>/delete/', delete_user,     name='delete_user'),
    path('entreprises/',          entreprise_list, name='entreprises'),
]