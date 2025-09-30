# printing_shop/serializers.py
from rest_framework import serializers
from .models import School, Class, Division, Student, CustomerUser, FormLink

# --- Staff Side Serializers ---

class SchoolSerializer(serializers.ModelSerializer):
    class Meta:
        model = School
        fields = '__all__' # Include all fields from the School model

class ClassSerializer(serializers.ModelSerializer):
    school_name = serializers.CharField(source='school.name', read_only=True) # To show school name
    class Meta:
        model = Class
        fields = '__all__'

class DivisionSerializer(serializers.ModelSerializer):
    school_name = serializers.CharField(source='school.name', read_only=True)
    class_name = serializers.CharField(source='class_obj.name', read_only=True)
    class Meta:
        model = Division
        fields = '__all__'

class StudentSerializer(serializers.ModelSerializer):
    school_name = serializers.CharField(source='school.name', read_only=True)
    class_name = serializers.CharField(source='class_obj.name', read_only=True)
    division_name = serializers.CharField(source='division.name', read_only=True)
    # For photo field, use URL if you want the full URL in response
    photo = serializers.ImageField(required=False, allow_null=True)


    class Meta:
        model = Student
        fields = '__all__' # Include all fields from the Student model

# Serializer for staff login (will not use for customer login directly here)
class StaffLoginSerializer(serializers.Serializer):
    username = serializers.CharField()
    password = serializers.CharField(write_only=True) # write_only hides it from output

# --- Customer Side Serializers ---

class CustomerUserCreateSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True)

    class Meta:
        model = CustomerUser
        fields = ['username', 'password'] # Only allow staff to create username/password

    def create(self, validated_data):
        user = CustomerUser.objects.create_user(**validated_data)
        return user

class FormLinkSerializer(serializers.ModelSerializer):
    customer_username = serializers.CharField(source='customer.username', read_only=True)
    # You can add the full URL here, but it's often generated in the view for dynamic host
    # full_link = serializers.SerializerMethodField()

    class Meta:
        model = FormLink
        fields = ['id', 'link_id', 'customer', 'customer_username', 'is_active', 'created_at']
        read_only_fields = ['link_id', 'created_at'] # These are auto-generated

    # def get_full_link(self, obj):
    #     # This would require request context, better to handle in view
    #     return f"/customer-form/{obj.link_id}/" # Placeholder, actual URL will vary

class CustomerLoginSerializer(serializers.Serializer):
    username = serializers.CharField()
    password = serializers.CharField(write_only=True)

# Serializer for customer-submitted student data
# Note: This serializer needs to enforce the customer link.
# It will automatically link to the logged-in customer.
class CustomerStudentSubmissionSerializer(serializers.ModelSerializer):
    # These fields should be pre-filled or restricted based on the link context
    school = serializers.PrimaryKeyRelatedField(queryset=School.objects.all())
    class_obj = serializers.PrimaryKeyRelatedField(queryset=Class.objects.all())
    division = serializers.PrimaryKeyRelatedField(queryset=Division.objects.all(), required=False, allow_null=True)

    photo = serializers.ImageField(required=False, allow_null=True)

    class Meta:
        model = Student
        exclude = ['submitted_by_customer', 'is_final_submitted', 'created_at', 'updated_at'] # Customer doesn't set these directly

    def create(self, validated_data):
        # The submitted_by_customer will be set in the view based on the authenticated customer
        return Student.objects.create(**validated_data)

    def update(self, instance, validated_data):
        # Similarly, when updating, ensure the customer can only update their own submitted forms
        return super().update(instance, validated_data)
