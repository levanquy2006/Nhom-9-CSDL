
from django.urls import path

from . import views

urlpatterns = [
    # Khoa
    path('khoa/', views.khoa_list, name='khoa_list'),
    path('khoa/them/', views.khoa_add, name='khoa_add'),
    path('khoa/sua/<str:ma_khoa>/', views.khoa_edit, name='khoa_edit'),
    path('khoa/xoa/<str:ma_khoa>/', views.khoa_delete, name='khoa_delete'),

    # Nganh
    path('nganh/', views.nganh_list, name='nganh_list'),
    path('nganh/them/', views.nganh_add, name='nganh_add'),
    path('nganh/sua/<str:ma_nganh>/', views.nganh_edit, name='nganh_edit'),
    path('nganh/xoa/<str:ma_nganh>/', views.nganh_delete, name='nganh_delete'),

    # Lop hanh chinh
    path('lop/', views.lop_list, name='lop_list'),
    path('lop/them/', views.lop_add, name='lop_add'),
    path('lop/sua/<str:ma_lop>/', views.lop_edit, name='lop_edit'),
    path('lop/xoa/<str:ma_lop>/', views.lop_delete, name='lop_delete'),

    # Sinh vien
    path('sinh-vien/', views.sinhvien_list, name='sinhvien_list'),
    path('sinh-vien/them/', views.sinhvien_add, name='sinhvien_add'),
    path('sinh-vien/sua/<str:ma_sv>/', views.sinhvien_edit, name='sinhvien_edit'),
    path('sinh-vien/xoa/<str:ma_sv>/', views.sinhvien_delete, name='sinhvien_delete'),
]
