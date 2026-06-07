from django.urls import path
from .views import register, me, user_list

urlpatterns = [
    path('register/', register, name='register'),
    path('me/',       me,       name='me'),
    path('list/',     user_list, name='user_list'),
]

