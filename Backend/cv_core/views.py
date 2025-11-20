# cv_core/views.py
from rest_framework import viewsets, permissions
from .models import CV, Template
from .serializers import CVSerializer, TemplateSerializer
from rest_framework.decorators import action
from rest_framework.response import Response
from django.shortcuts import get_object_or_404

class CVViewSet(viewsets.ModelViewSet):
    queryset = CV.objects.all().select_related('user','template')
    serializer_class = CVSerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]

    def get_queryset(self):
        qs = super().get_queryset()
        # If anonymous -> only public and unlisted (unlisted only accessible by token endpoint)
        user = self.request.user if self.request.user.is_authenticated else None
        if user:
            return qs.filter(models.Q(visibility='public') | models.Q(user=user) | models.Q(visibility='unlisted'))
        return qs.filter(visibility='public')

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

    @action(detail=True, methods=['post'], permission_classes=[permissions.IsAuthenticated])
    def duplicate(self, request, pk=None):
        # duplicate CV to current user's account
        original = self.get_object()
        data = CVSerializer(original).data
        data.pop('id', None)
        data['slug'] = f"{original.slug}-copy-{request.user.id}"
        data['user'] = request.user.id
        serializer = CVSerializer(data=data)
        serializer.is_valid(raise_exception=True)
        new_cv = serializer.save()
        return Response(CVSerializer(new_cv).data)

class TemplateViewSet(viewsets.ModelViewSet):
    queryset = Template.objects.filter(is_public=True)
    serializer_class = TemplateSerializer
    permission_classes = [permissions.AllowAny]


# cv_core/views.py (add)
from .models import CV
from rest_framework.views import APIView
from django.shortcuts import get_object_or_404
from .models import CV
from rest_framework.response import Response

class SharedCVView(APIView):
    permission_classes = [permissions.AllowAny]
    def get(self, request, token):
        from .models import SharedCV  # if you defined separate model for shared tokens
        shared = get_object_or_404(SharedCV, token=token)
        cv = shared.cv
        serializer = CVSerializer(cv)
        return Response(serializer.data)
