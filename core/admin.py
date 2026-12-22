
from django.contrib import admin
from .models import ThongBao


@admin.register(ThongBao)
class ThongBaoAdmin(admin.ModelAdmin):
    list_display = (
        'ma_thong_bao',
        'tieu_de',
        'ngay_tao',
        'nguoi_tao',
        'doi_tuong_nhan',
        'trang_thai',
    )

    search_fields = ('tieu_de', 'noi_dung')
    list_filter = ('trang_thai', 'doi_tuong_nhan')
