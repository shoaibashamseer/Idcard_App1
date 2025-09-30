
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin # Import UserAdmin
from .models import School, Class, Division, Student, CustomerUser, FormLink

# Register our custom CustomerUser with the admin site
# This allows it to be managed like a regular Django user in the admin
@admin.register(CustomerUser)
class CustomerUserAdmin(UserAdmin):
    pass # Using default UserAdmin features for now

admin.site.register(School)
admin.site.register(Class)
admin.site.register(Division)
admin.site.register(Student)
admin.site.register(FormLink)