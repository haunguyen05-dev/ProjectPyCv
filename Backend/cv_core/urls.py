# cv_core/urls.py
from rest_framework.routers import DefaultRouter
from .views import CVViewSet, TemplateViewSet

router = DefaultRouter()
router.register(r'cvs', CVViewSet, basename='cv')
router.register(r'templates', TemplateViewSet, basename='template')

urlpatterns = router.urls
