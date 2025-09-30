from rest_framework import viewsets, status
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.decorators import api_view, permission_classes
from rest_framework_simplejwt.tokens import RefreshToken # For JWT authentication
from django.contrib.auth import authenticate # For user authentication
from django.shortcuts import get_object_or_404
from rest_framework.exceptions import PermissionDenied
from django.db import IntegrityError
from django.views.generic import TemplateView
from .models import School, Class, Division, Student
from .serializers import SchoolSerializer, ClassSerializer, DivisionSerializer, StudentSerializer, StaffLoginSerializer
from django.contrib.auth.models import User # Django's default User model for staff login (IMPORTANT: We are using default Django User for Staff, and CustomUser for Customers)

# --- Staff Side ViewSets (Require Authentication) ---

class SchoolViewSet(viewsets.ModelViewSet):
    queryset = School.objects.all().order_by('name')
    serializer_class = SchoolSerializer
    permission_classes = [IsAuthenticated] # Only authenticated staff can access these

class ClassViewSet(viewsets.ModelViewSet):
    queryset = Class.objects.all().order_by('school__name', 'name')
    serializer_class = ClassSerializer
    permission_classes = [IsAuthenticated]

    # Optional: Filter classes by school if requested (e.g., /api/classes/?school=1)
    def get_queryset(self):
        queryset = super().get_queryset()
        school_id = self.request.query_params.get('school')
        if school_id:
            queryset = queryset.filter(school_id=school_id)
        return queryset

class DivisionViewSet(viewsets.ModelViewSet):
    queryset = Division.objects.all().order_by('school__name', 'class_obj__name', 'name')
    serializer_class = DivisionSerializer
    permission_classes = [IsAuthenticated]

    # Optional: Filter divisions by school or class
    def get_queryset(self):
        queryset = super().get_queryset()
        school_id = self.request.query_params.get('school')
        class_id = self.request.query_params.get('class')
        if school_id:
            queryset = queryset.filter(school_id=school_id)
        if class_id:
            queryset = queryset.filter(class_obj_id=class_id)
        return queryset


class StudentViewSet(viewsets.ModelViewSet):
    queryset = Student.objects.all().order_by('name')
    serializer_class = StudentSerializer
    permission_classes = [IsAuthenticated]

    # Optional: Filter students by school, class, or division
    def get_queryset(self):
        queryset = super().get_queryset()
        school_id = self.request.query_params.get('school')
        class_id = self.request.query_params.get('class')
        division_id = self.request.query_params.get('division')

        if school_id:
            queryset = queryset.filter(school_id=school_id)
        if class_id:
            queryset = queryset.filter(class_obj_id=class_id)
        if division_id:
            queryset = queryset.filter(division_id=division_id)
        return queryset

# --- Staff Login Endpoint ---
@api_view(['POST'])
@permission_classes([AllowAny])
def staff_login(request):
    serializer = StaffLoginSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    username = serializer.validated_data['username']
    password = serializer.validated_data['password']

    # Authenticate using Django's default User model
    user = authenticate(username=username, password=password)

    if user is not None and user.is_staff: # Ensure the user is staff
        refresh = RefreshToken.for_user(user)
        return Response({
            'access': str(refresh.access_token),
            'refresh': str(refresh),
        }, status=status.HTTP_200_OK)
    else:
        return Response({'detail': 'Invalid credentials or not a staff user.'}, status=status.HTTP_401_UNAUTHORIZED)


# ... (existing imports, SchoolViewSet, ClassViewSet, etc.) ...

from .serializers import (
    SchoolSerializer, ClassSerializer, DivisionSerializer, StudentSerializer, StaffLoginSerializer,
    CustomerUserCreateSerializer, FormLinkSerializer, CustomerLoginSerializer, CustomerStudentSubmissionSerializer
)
from .models import School, Class, Division, Student, CustomerUser, FormLink


# --- Staff Side: API for Creating Customer Users and Links ---

@api_view(['POST'])
@permission_classes([IsAuthenticated]) # Only staff can create customer users and links
def create_customer_user_and_link(request):
    """
    API for staff to create a CustomerUser and generate a unique FormLink for them.
    Input: { "username": "...", "password": "..." }
    Output: CustomerUser details and the generated link URL.
    """
    serializer = CustomerUserCreateSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    username = serializer.validated_data['username']
    password = serializer.validated_data['password']

    try:
        # Create the CustomerUser
        customer_user = CustomerUser.objects.create_user(username=username, password=password)

        # Create the FormLink associated with this customer
        form_link = FormLink.objects.create(customer=customer_user)

        # Generate the full URL for the staff to share
        full_link_url = form_link.get_full_url(request)

        return Response({
            'customer_id': customer_user.id,
            'username': customer_user.username,
            'link_id': form_link.link_id,
            'shareable_link': full_link_url,
            'password': password # IMPORTANT: For staff to provide to customer ONCE
        }, status=status.HTTP_201_CREATED)
    except IntegrityError:
        return Response({'detail': 'Username already exists.'}, status=status.HTTP_400_BAD_REQUEST)
    except Exception as e:
        return Response({'detail': str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

# --- Customer Side: Login and Form Submission ---

@api_view(['POST'])
@permission_classes([AllowAny]) # Allow anyone to hit this endpoint
def customer_login(request, link_id):
    """
    Customer login endpoint, accessed via a unique link ID.
    Checks if the link_id is valid and active, then authenticates the customer.
    """
    try:
        form_link = get_object_or_404(FormLink, link_id=link_id, is_active=True)
    except Exception:
        return Response({'detail': 'Invalid or inactive link.'}, status=status.HTTP_404_NOT_FOUND)

    serializer = CustomerLoginSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    username = serializer.validated_data['username']
    password = serializer.validated_data['password']

    # Authenticate using our custom CustomerUser model
    user = authenticate(username=username, password=password)

    # Ensure the authenticated user is the one associated with the link
    if user is not None and user == form_link.customer and not user.is_staff:
        refresh = RefreshToken.for_user(user)
        return Response({
            'access': str(refresh.access_token),
            'refresh': str(refresh),
        }, status=status.HTTP_200_OK)
    else:
        return Response({'detail': 'Invalid credentials or link mismatch.'}, status=status.HTTP_401_UNAUTHORIZED)


class CustomerStudentFormViewSet(viewsets.ModelViewSet):
    """
    API for customers to view their submitted student forms and submit new ones.
    A customer can only see/edit forms they submitted.
    """
    serializer_class = CustomerStudentSubmissionSerializer
    permission_classes = [IsAuthenticated] # Requires customer to be logged in

    def get_queryset(self):
        # Ensure only forms submitted by the logged-in customer are shown
        if self.request.user.is_authenticated and not self.request.user.is_staff:
            # Assuming the customer logs in as CustomerUser
            return Student.objects.filter(submitted_by_customer=self.request.user).order_by('name')
        raise PermissionDenied("You do not have permission to access this.")

    def perform_create(self, serializer):
        # Automatically link the student data to the authenticated customer user
        if self.request.user.is_authenticated and not self.request.user.is_staff:
            serializer.save(submitted_by_customer=self.request.user)
        else:
            raise PermissionDenied("Only authenticated customers can submit forms.")

    def perform_update(self, serializer):
        # Ensure customer can only update their own data
        if self.request.user.is_authenticated and not self.request.user.is_staff and \
           serializer.instance.submitted_by_customer == self.request.user:
            serializer.save()
        else:
            raise PermissionDenied("You do not have permission to update this form.")

    def perform_destroy(self, instance):
        # Ensure customer can only delete their own data
        if self.request.user.is_authenticated and not self.request.user.is_staff and \
           instance.submitted_by_customer == self.request.user:
            instance.delete()
        else:
            raise PermissionDenied("You do not have permission to delete this form.")



# New view for the customer entry point (where the shareable link points)
class CustomerEntryPointView(TemplateView):
    template_name = 'details/customer_entry.html'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['link_id'] = self.kwargs['link_id'] # Pass link_id from URL to template
        return context