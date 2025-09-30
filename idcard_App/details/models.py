
from django.db import models
from django.contrib.auth.models import AbstractUser
import uuid # For unique link generation

# 1. Custom User Model for Customers
class CustomerUser(AbstractUser):
    # We can add specific fields for customers if needed, e.g., phone_number, school_associated
    # For now, just inheriting AbstractUser is enough for username/password.
    pass

# 2. School Model
class School(models.Model):
    name = models.CharField(max_length=255, unique=True)
    address = models.TextField(blank=True, null=True)
    contact_person = models.CharField(max_length=255, blank=True, null=True)
    phone_number = models.CharField(max_length=20, blank=True, null=True)
    email = models.EmailField(blank=True, null=True)

    def __str__(self):
        return self.name

# 3. Class Model
# Note: A class can exist across multiple schools, but here we link it to a specific school
# This design assumes a Class "10" at School A is distinct from Class "10" at School B
class Class(models.Model):
    school = models.ForeignKey(School, on_delete=models.CASCADE, related_name='classes')
    name = models.CharField(max_length=50) # e.g., "LKG", "1", "12"

    class Meta:
        unique_together = ('school', 'name') # A school cannot have two classes with the same name

    def __str__(self):
        return f"{self.school.name} - Class {self.name}"

# 4. Division Model
class Division(models.Model):
    school = models.ForeignKey(School, on_delete=models.CASCADE, related_name='divisions')
    class_obj = models.ForeignKey(Class, on_delete=models.CASCADE, related_name='divisions_in_class')
    name = models.CharField(max_length=50) # e.g., "A", "B", "C"

    class Meta:
        unique_together = ('school', 'class_obj', 'name') # Unique division within a class within a school

    def __str__(self):
        return f"{self.school.name} - {self.class_obj.name} - Division {self.name}"

# 5. Student Model
def student_photo_upload_path(instance, filename):
    # File will be uploaded to MEDIA_ROOT/student_photos/school_name/class_name/student_name/filename
    return f'student_photos/{instance.school.name}/{instance.class_obj.name}/{instance.name}_{uuid.uuid4().hex[:8]}/{filename}'

class Student(models.Model):
    school = models.ForeignKey(School, on_delete=models.CASCADE, related_name='students')
    class_obj = models.ForeignKey(Class, on_delete=models.CASCADE, related_name='students_in_class')
    division = models.ForeignKey(Division, on_delete=models.SET_NULL, null=True, blank=True, related_name='students_in_division')

    # Basic Info
    name = models.CharField(max_length=255)
    dob = models.DateField(blank=True, null=True)
    gender = models.CharField(max_length=10, choices=[('Male', 'Male'), ('Female', 'Female'), ('Other', 'Other')], blank=True, null=True)
    blood_group = models.CharField(max_length=5, blank=True, null=True)
    address = models.TextField(blank=True, null=True)

    # Parent/Contact Info
    parent_name = models.CharField(max_length=255, blank=True, null=True)
    parent_phone = models.CharField(max_length=20, blank=True, null=True)
    parent_email = models.EmailField(blank=True, null=True)

    # Photo
    photo = models.ImageField(upload_to=student_photo_upload_path, blank=True, null=True)

    # Link to customer user who submitted/is associated with this student
    # This will be useful for the customer's dashboard
    submitted_by_customer = models.ForeignKey(CustomerUser, on_delete=models.SET_NULL, null=True, blank=True, related_name='submitted_students')

    # This field will track if the customer has "final submitted" this particular student's data
    # If you meant a final submission for a group of forms, we might need a different mechanism later.
    is_final_submitted = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['school', 'class_obj', 'division', 'name']
        # You might want to add unique_together for name, dob, school, class_obj if students must be unique
        # unique_together = ('school', 'class_obj', 'name', 'dob') # Example if students must be unique within a class

    def __str__(self):
        return f"{self.name} - {self.school.name} ({self.class_obj.name}{' ' + self.division.name if self.division else ''})"

# 6. FormLink Model (for customer access)
class FormLink(models.Model):
    # A unique token for the link itself
    link_id = models.UUIDField(default=uuid.uuid4, unique=True, editable=False)

    # This link is specifically for a customer to log in and submit forms.
    # It's tied to a CustomerUser
    customer = models.OneToOneField(CustomerUser, on_delete=models.CASCADE, related_name='form_link')

    # You might also want to associate it with a specific school if a link is school-specific
    # school = models.ForeignKey(School, on_delete=models.CASCADE, null=True, blank=True)

    is_active = models.BooleanField(default=True) # Can be deactivated by staff after use
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Link for {self.customer.username} (ID: {self.link_id})"

    # Helper method to generate the full URL (for staff to share)
    def get_full_url(self, request):
        # Replace with your actual domain or dynamic host from request
        # For local testing, this will be http://127.0.0.1:8000
        # For production, it would be your actual domain
        host = request.build_absolute_uri('/').rstrip('/')
        return f"{host}/customer-form/{self.link_id}/"