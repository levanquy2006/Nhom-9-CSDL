
from django.urls import path
from . import views

urlpatterns = [
    path(
        'dang-ky/<str:ma_lop_hp>/',
        views.dang_ky_hoc_phan,
        name='dang_ky_hoc_phan'
    ),
    path(
        'cua-toi/',
        views.dang_ky_cua_toi,
        name='dang_ky_cua_toi'
    ),
    path(
        'huy/<int:ma_dang_ky>/',
        views.huy_dang_ky,
        name='huy_dang_ky'
    ),
    path(
    'quan-ly/',
    views.quan_ly_dang_ky,
    name='quan_ly_dang_ky'
),
path(
    'admin-huy/<int:ma_dang_ky>/',
    views.admin_huy_dang_ky,
    name='admin_huy_dang_ky'
),
path(
    'ket-qua/',
    views.quan_ly_ket_qua,
    name='quan_ly_ket_qua'
),

path(
    'ket-qua/sua/<int:ma_ket_qua>/',
    views.sua_ket_qua,
    name='sua_ket_qua'
),
path(
    'quan-ly-hoc-phi/',
    views.quan_ly_hoc_phi,
    name='quan_ly_hoc_phi'
),

path(
    'cap-nhat-hoc-phi/<int:ma_hoc_phi>/',
    views.cap_nhat_hoc_phi,
    name='cap_nhat_hoc_phi'
),
]
