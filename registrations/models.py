
from django.db import models
from students.models import SinhVien
from courses.models import LopHocPhan


class DangKyHocPhan(models.Model):

    ma_dang_ky = models.BigAutoField(
        primary_key=True,
        db_column='MaDangKy'
    )

    sinh_vien = models.ForeignKey(
        SinhVien,
        on_delete=models.PROTECT,
        db_column='MaSV',
        related_name='cac_dang_ky_hoc_phan'
    )

    lop_hoc_phan = models.ForeignKey(
        LopHocPhan,
        on_delete=models.PROTECT,
        db_column='MaLopHP',
        related_name='cac_sinh_vien_dang_ky'
    )

    ngay_dang_ky = models.DateTimeField(
        auto_now_add=True,
        db_column='NgayDangKy'
    )

    trang_thai = models.CharField(
        max_length=30,
        default='Đã đăng ký',
        choices=[
            ('Đã đăng ký', 'Đã đăng ký'),
            ('Đã hủy', 'Đã hủy'),
        ],
        db_column='TrangThai'
    )

    class Meta:
        db_table = 'DangKyHocPhan'
        verbose_name = 'Đăng ký học phần'
        verbose_name_plural = 'Danh sách đăng ký học phần'
        ordering = ['-ngay_dang_ky']
        constraints = [
            models.UniqueConstraint(
                fields=['sinh_vien', 'lop_hoc_phan'],
                name='unique_sinhvien_lophocphan'
            )
        ]

    def __str__(self):
        return f'{self.sinh_vien.ma_sv} - {self.lop_hoc_phan.ma_lop_hp}'


# MODEL KẾT QUẢ HỌC TẬP
class KetQuaHocTap(models.Model):
    ma_ket_qua = models.BigAutoField(
        primary_key=True,
        db_column='MaKetQua'
    )
    sinh_vien = models.ForeignKey(
        SinhVien,
        on_delete=models.DO_NOTHING,
        db_column='MaSV'
    )
    lop_hoc_phan = models.ForeignKey(
        LopHocPhan,
        on_delete=models.DO_NOTHING,
        db_column='MaLopHP'
    )
    diem_chuyen_can = models.DecimalField(
        max_digits=4, decimal_places=2,
        null=True, blank=True, db_column='DiemChuyenCan'
    )
    diem_giua_ky = models.DecimalField(
        max_digits=4, decimal_places=2,
        null=True, blank=True, db_column='DiemGiuaKy'
    )
    diem_cuoi_ky = models.DecimalField(
        max_digits=4, decimal_places=2,
        null=True, blank=True, db_column='DiemCuoiKy'
    )
    diem_tong_ket = models.DecimalField(
        max_digits=4, decimal_places=2,
        null=True, blank=True, db_column='DiemTongKet'
    )
    ket_qua = models.CharField(
        max_length=30, null=True, blank=True, db_column='KetQua'
    )

    class Meta:
        managed = False
        db_table = 'KetQuaHocTap'
        unique_together = (('sinh_vien', 'lop_hoc_phan'),)
        verbose_name = 'Kết quả học tập'
        verbose_name_plural = 'Danh sách kết quả học tập'

    def __str__(self):
        return f'{self.sinh_vien.ma_sv} - {self.lop_hoc_phan.ma_lop_hp}'


# MODEL HỌC PHÍ
class HocPhi(models.Model):
    ma_hoc_phi = models.BigAutoField(
        primary_key=True,
        db_column='MaHocPhi'
    )
    sinh_vien = models.ForeignKey(
        SinhVien,
        on_delete=models.DO_NOTHING,
        db_column='MaSV'
    )
    hoc_ky = models.ForeignKey(
        'courses.HocKy',
        on_delete=models.DO_NOTHING,
        db_column='MaHocKy'
    )
    tong_tin_chi = models.SmallIntegerField(db_column='TongTinChi')
    don_gia_tin_chi = models.DecimalField(
        max_digits=18, decimal_places=2, db_column='DonGiaTinChi'
    )
    tong_tien = models.DecimalField(
        max_digits=18, decimal_places=2, db_column='TongTien'
    )
    so_tien_da_dong = models.DecimalField(
        max_digits=18, decimal_places=2, db_column='SoTienDaDong'
    )
    so_tien_con_no = models.DecimalField(
        max_digits=19, decimal_places=2,
        null=True, blank=True, db_column='SoTienConNo'
    )
    ngay_lap = models.DateField(db_column='NgayLap')
    han_dong = models.DateField(
        null=True, blank=True, db_column='HanDong'
    )
    trang_thai = models.CharField(max_length=30, db_column='TrangThai')

    class Meta:
        managed = False
        db_table = 'HocPhi'
        verbose_name = 'Học phí'
        verbose_name_plural = 'Danh sách học phí'

    def __str__(self):
        return f'{self.sinh_vien.ma_sv} - {self.tong_tien}'

