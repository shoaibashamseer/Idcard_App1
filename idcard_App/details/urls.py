# details/urls.py
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    SchoolViewSet, ClassViewSet, DivisionViewSet, StudentViewSet, staff_login,
    create_customer_user_and_link, customer_login, CustomerStudentFormViewSet,  CustomerEntryPointView
)
router = DefaultRouter()
router.register(r'schools', SchoolViewSet)
router.register(r'classes', ClassViewSet)
router.register(r'divisions', DivisionViewSet)
router.register(r'students', StudentViewSet)

# Router for customer-facing student forms
router.register(r'customer-forms/students', CustomerStudentFormViewSet, basename='customer-student-form')

urlpatterns = [
    # Staff-side URLs
    path('api/staff-login/', staff_login, name='staff-login'),
    path('api/staff/create-customer-link/', create_customer_user_and_link, name='create-customer-link'),
    path('api/', include(router.urls)),  # Includes paths for Schools, Classes, etc.

    # Customer-side URLs (note the link_id in the path)
    path('api/customer-login/<uuid:link_id>/', customer_login, name='customer-login'),
    # Customer-facing forms are handled by the 'customer-student-form' basename above

    # Customer-facing entry point for the shareable link (a simple HTML page for now)
    path('customer-form/<uuid:link_id>/', CustomerEntryPointView.as_view(), name='customer-entry-point'),
]