# cv_core/models.py
from django.db import models
from django.conf import settings
from django.utils import timezone
import uuid

User = settings.AUTH_USER_MODEL

class Template(models.Model):
    name = models.CharField(max_length=200)
    author = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL)
    thumbnail = models.URLField(blank=True)
    template_json = models.JSONField(default=dict)
    is_public = models.BooleanField(default=True)
    created_at = models.DateTimeField(default=timezone.now)

    def __str__(self):
        return self.name

class CV(models.Model):
    VIS_CHOICES = [
        ('public','Public'),
        ('private','Private'),
        ('unlisted','Unlisted')
    ]
    user = models.ForeignKey(settings.AUTH_USER_MODEL, related_name='cvs', on_delete=models.CASCADE)
    title = models.CharField(max_length=200)
    slug = models.SlugField(unique=True)
    visibility = models.CharField(max_length=20, choices=VIS_CHOICES, default='private')
    template = models.ForeignKey(Template, null=True, blank=True, on_delete=models.SET_NULL)
    layout = models.JSONField(default=dict, blank=True)
    metadata = models.JSONField(default=dict, blank=True)
    created_at = models.DateTimeField(default=timezone.now)
    updated_at = models.DateTimeField(auto_now=True)
    def __str__(self):
        return f"{self.title} - {self.user}"

class Experience(models.Model):
    cv = models.ForeignKey(CV, related_name='experiences', on_delete=models.CASCADE)
    title = models.CharField(max_length=255)
    company = models.CharField(max_length=255, blank=True)
    start_date = models.DateField(null=True, blank=True)
    end_date = models.DateField(null=True, blank=True)
    is_current = models.BooleanField(default=False)
    location = models.CharField(max_length=200, blank=True)
    description = models.TextField(blank=True)
    order_index = models.IntegerField(default=0)

class Education(models.Model):
    cv = models.ForeignKey(CV, related_name='educations', on_delete=models.CASCADE)
    school = models.CharField(max_length=255)
    degree = models.CharField(max_length=255, blank=True)
    field_of_study = models.CharField(max_length=255, blank=True)
    start_year = models.IntegerField(null=True, blank=True)
    end_year = models.IntegerField(null=True, blank=True)
    description = models.TextField(blank=True)
    order_index = models.IntegerField(default=0)

class Skill(models.Model):
    cv = models.ForeignKey(CV, related_name='skills', on_delete=models.CASCADE)
    name = models.CharField(max_length=150)
    level = models.CharField(max_length=50, default='Intermediate')
    endorsements = models.IntegerField(default=0)
    order_index = models.IntegerField(default=0)

class Project(models.Model):
    cv = models.ForeignKey(CV, related_name='projects', on_delete=models.CASCADE)
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True)
    link = models.URLField(blank=True)
    tech_stack = models.JSONField(default=list, blank=True)
    start_date = models.DateField(null=True, blank=True)
    end_date = models.DateField(null=True, blank=True)
    order_index = models.IntegerField(default=0)

class Certification(models.Model):
    cv = models.ForeignKey(CV, related_name='certifications', on_delete=models.CASCADE)
    title = models.CharField(max_length=255)
    issuer = models.CharField(max_length=255, blank=True)
    date_obtained = models.DateField(null=True, blank=True)
    credential_id = models.CharField(max_length=255, blank=True)
    url = models.URLField(blank=True)
