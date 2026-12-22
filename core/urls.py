
from django.urls import path
from . import views

urlpatterns = [

    # SINH VIÊN XEM THÔNG BÁO
    path(
        'thong-bao/',
        views.thong_bao_list,
        name='thong_bao_list'
    ),

    path(
        'thong-bao/<int:ma_thong_bao>/',
        views.thong_bao_chi_tiet,
        name='thong_bao_chi_tiet'
    ),

    # ADMIN QUẢN LÝ THÔNG BÁO
    path(
        'quan-ly-thong-bao/',
        views.quan_ly_thong_bao,
        name='quan_ly_thong_bao'
    ),

    path(
        'quan-ly-thong-bao/them/',
        views.them_thong_bao,
        name='them_thong_bao'
    ),

    path(
        'quan-ly-thong-bao/sua/<int:ma_thong_bao>/',
        views.sua_thong_bao,
        name='sua_thong_bao'
    ),

    path(
        'quan-ly-thong-bao/xoa/<int:ma_thong_bao>/',
        views.xoa_thong_bao,
        name='xoa_thong_bao'
    ),
]
