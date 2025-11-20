from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('api/', include('cv_core.urls')),
    path('api-auth/', include('rest_framework.urls')),
]