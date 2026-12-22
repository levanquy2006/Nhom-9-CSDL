
from django.contrib import admin
from django.urls import path, include
from core import views

urlpatterns = [
    path('admin/', admin.site.urls),
    path('', include('accounts.urls')),
    path('', views.home, name='home'),

    # Quan ly Khoa - Nganh - Lop hanh chinh
    path('students/', include('students.urls')),
    path('courses/', include('courses.urls')),
    path('registrations/', include('registrations.urls')),
    path('core/', include('core.urls')),
]
