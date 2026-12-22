
from django.db import models


class ThongBao(models.Model):
    ma_thong_bao = models.BigAutoField(
        primary_key=True,
        db_column='MaThongBao'
    )

    tieu_de = models.CharField(
        max_length=200,
        db_column='TieuDe'
    )

    noi_dung = models.TextField(
        db_column='NoiDung'
    )

    ngay_tao = models.DateTimeField(
        db_column='NgayTao'
    )

    nguoi_tao = models.CharField(
        max_length=100,
        null=True,
        blank=True,
        db_column='NguoiTao'
    )

    doi_tuong_nhan = models.CharField(
        max_length=50,
        db_column='DoiTuongNhan'
    )

    trang_thai = models.CharField(
        max_length=30,
        db_column='TrangThai'
    )

    class Meta:
        managed = False
        db_table = 'ThongBao'
        verbose_name = 'Thông báo'
        verbose_name_plural = 'Danh sách thông báo'

    def __str__(self):
        return self.tieu_de
