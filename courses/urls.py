from django.urls import path
from . import views

urlpatterns = [
    path('tra-cuu-lop-hoc-phan/', views.lop_hoc_phan_dang_ky, name='lop_hoc_phan_dang_ky'),
    
    path('mon-hoc/', views.monhoc_list, name='monhoc_list'),
    path('mon-hoc/them/', views.monhoc_add, name='monhoc_add'),
    path('mon-hoc/sua/<str:ma_mon_hoc>/', views.monhoc_edit, name='monhoc_edit'),
    path('mon-hoc/xoa/<str:ma_mon_hoc>/', views.monhoc_delete, name='monhoc_delete'),

    path('lop-hoc-phan/', views.lophocphan_list, name='lophocphan_list'),
    path('lop-hoc-phan/them/', views.lophocphan_add, name='lophocphan_add'),
    path('lop-hoc-phan/sua/<str:ma_lop_hp>/', views.lophocphan_edit, name='lophocphan_edit'),
    path('lop-hoc-phan/xoa/<str:ma_lop_hp>/', views.lophocphan_delete, name='lophocphan_delete'),

    path('giang-vien/', views.giangvien_list, name='giangvien_list'),
    path('giang-vien/them/', views.giangvien_add, name='giangvien_add'),
    path('giang-vien/sua/<str:ma_gv>/', views.giangvien_edit, name='giangvien_edit'),
    path('giang-vien/xoa/<str:ma_gv>/', views.giangvien_delete, name='giangvien_delete'),
]