# cv_core/serializers.py
from rest_framework import serializers
from .models import CV, Experience, Education, Skill, Project, Certification, Template
from django.contrib.auth import get_user_model
User = get_user_model()

class ExperienceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Experience
        exclude = ()

class EducationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Education
        exclude = ()

class SkillSerializer(serializers.ModelSerializer):
    class Meta:
        model = Skill
        exclude = ()

class ProjectSerializer(serializers.ModelSerializer):
    class Meta:
        model = Project
        exclude = ()

class CertificationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Certification
        exclude = ()

class CVSerializer(serializers.ModelSerializer):
    experiences = ExperienceSerializer(many=True, required=False)
    educations = EducationSerializer(many=True, required=False)
    skills = SkillSerializer(many=True, required=False)
    projects = ProjectSerializer(many=True, required=False)
    certifications = CertificationSerializer(many=True, required=False)
    class Meta:
        model = CV
        fields = '__all__'

    def create(self, validated_data):
        # nested create: pop nested items if present
        exp_data = validated_data.pop('experiences', [])
        edu_data = validated_data.pop('educations', [])
        skill_data = validated_data.pop('skills', [])
        proj_data = validated_data.pop('projects', [])
        cert_data = validated_data.pop('certifications', [])
        cv = CV.objects.create(**validated_data)
        for e in exp_data:
            Experience.objects.create(cv=cv, **e)
        for ed in edu_data:
            Education.objects.create(cv=cv, **ed)
        for s in skill_data:
            Skill.objects.create(cv=cv, **s)
        for p in proj_data:
            Project.objects.create(cv=cv, **p)
        for c in cert_data:
            Certification.objects.create(cv=cv, **c)
        return cv

    def update(self, instance, validated_data):
        # handle nested update simply: remove all and recreate (simpler for MVP)
        exp_data = validated_data.pop('experiences', None)
        edu_data = validated_data.pop('educations', None)
        skill_data = validated_data.pop('skills', None)
        proj_data = validated_data.pop('projects', None)
        cert_data = validated_data.pop('certifications', None)
        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        instance.save()
        if exp_data is not None:
            instance.experiences.all().delete()
            for e in exp_data:
                Experience.objects.create(cv=instance, **e)
        if edu_data is not None:
            instance.educations.all().delete()
            for ed in edu_data:
                Education.objects.create(cv=instance, **ed)
        if skill_data is not None:
            instance.skills.all().delete()
            for s in skill_data:
                Skill.objects.create(cv=instance, **s)
        if proj_data is not None:
            instance.projects.all().delete()
            for p in proj_data:
                Project.objects.create(cv=instance, **p)
        if cert_data is not None:
            instance.certifications.all().delete()
            for c in cert_data:
                Certification.objects.create(cv=instance, **c)
        return instance

class TemplateSerializer(serializers.ModelSerializer):
    class Meta:
        model = Template
        fields = '__all__'
