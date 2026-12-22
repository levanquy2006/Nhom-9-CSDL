from django.core.validators import MaxValueValidator, MinValueValidator
from django.db import models


# =====================================================
# MODEL MÔN HỌC
# =====================================================
class MonHoc(models.Model):
    ma_mon_hoc = models.CharField(
        primary_key=True,
        max_length=20,
        db_column='MaMonHoc'
    )

    ten_mon_hoc = models.CharField(
        max_length=150,
        db_column='TenMonHoc'
    )

    so_tin_chi = models.PositiveSmallIntegerField(
        validators=[
            MinValueValidator(1),
            MaxValueValidator(10)
        ],
        db_column='SoTinChi'
    )

    mo_ta = models.CharField(
        max_length=500,
        null=True,
        blank=True,
        db_column='MoTa'
    )

    trang_thai = models.CharField(
        max_length=30,
        default='Đang hoạt động',
        db_column='TrangThai'
    )

    class Meta:
        db_table = 'MonHoc'
        verbose_name = 'Môn học'
        verbose_name_plural = 'Danh sách môn học'
        ordering = ['ma_mon_hoc']

    def __str__(self):
        return f'{self.ma_mon_hoc} - {self.ten_mon_hoc}'


# =====================================================
# MODEL GIẢNG VIÊN
# =====================================================
class GiangVien(models.Model):
    ma_gv = models.CharField(
        primary_key=True,
        max_length=20,
        db_column='MaGV'
    )

    ho_ten = models.CharField(
        max_length=100,
        db_column='HoTen'
    )

    ngay_sinh = models.DateField(
        null=True,
        blank=True,
        db_column='NgaySinh'
    )

    gioi_tinh = models.CharField(
        max_length=10,
        null=True,
        blank=True,
        db_column='GioiTinh'
    )

    email = models.EmailField(
        max_length=254,
        null=True,
        blank=True,
        db_column='Email'
    )

    so_dien_thoai = models.CharField(
        max_length=15,
        null=True,
        blank=True,
        db_column='SoDienThoai'
    )

    hoc_vi = models.CharField(
        max_length=50,
        null=True,
        blank=True,
        db_column='HocVi'
    )

    trang_thai = models.CharField(
        max_length=30,
        db_column='TrangThai'
    )

    class Meta:
        managed = False
        db_table = 'GiangVien'
        ordering = ['ma_gv']
        verbose_name = 'Giang vien'
        verbose_name_plural = 'Danh sach giang vien'

    def __str__(self):
        return f'{self.ma_gv} - {self.ho_ten}'


# =====================================================
# MODEL LỚP HỌC PHẦN
# =====================================================
class LopHocPhan(models.Model):
    ma_lop_hp = models.CharField(
        primary_key=True,
        max_length=20,
        db_column='MaLopHP'
    )

    mon_hoc = models.ForeignKey(
        MonHoc,
        on_delete=models.PROTECT,
        db_column='MaMonHoc',
        related_name='cac_lop_hoc_phan'
    )

    hoc_ky = models.CharField(
        max_length=10,
        choices=[
            ('1', 'Học kỳ 1'),
            ('2', 'Học kỳ 2'),
            ('3', 'Học kỳ hè'),
        ],
        db_column='HocKy'
    )

    nam_hoc = models.CharField(
        max_length=9,
        db_column='NamHoc'
    )

    giang_vien = models.CharField(
        max_length=100,
        db_column='GiangVien'
    )

    ma_gv = models.ForeignKey(
        GiangVien,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        db_column='MaGV',
        related_name='cac_lop_phu_trach'
    )

    lich_hoc = models.CharField(
        max_length=255,
        db_column='LichHoc'
    )

    phong_hoc = models.CharField(
        max_length=30,
        db_column='PhongHoc'
    )

    si_so_toi_da = models.PositiveSmallIntegerField(
        validators=[
            MinValueValidator(1),
            MaxValueValidator(200)
        ],
        db_column='SiSoToiDa'
    )

    si_so_hien_tai = models.PositiveSmallIntegerField(
        default=0,
        db_column='SiSoHienTai'
    )

    trang_thai = models.CharField(
        max_length=30,
        default='Đang mở',
        choices=[
            ('Đang mở', 'Đang mở'),
            ('Đã đóng', 'Đã đóng'),
            ('Đã kết thúc', 'Đã kết thúc'),
        ],
        db_column='TrangThai'
    )

    class Meta:
        db_table = 'LopHocPhan'
        verbose_name = 'Lớp học phần'
        verbose_name_plural = 'Danh sách lớp học phần'
        ordering = ['ma_lop_hp']

    def __str__(self):
        return f'{self.ma_lop_hp} - {self.mon_hoc.ten_mon_hoc}'


# =====================================================
# MODEL HỌC KỲ
# =====================================================
class HocKy(models.Model):
    ma_hoc_ky = models.CharField(
        primary_key=True,
        max_length=20,
        db_column='MaHocKy'
    )

    hoc_ky = models.CharField(
        max_length=10,
        db_column='HocKy'
    )

    nam_hoc = models.CharField(
        max_length=9,
        db_column='NamHoc'
    )

    ngay_bat_dau = models.DateField(
        null=True,
        blank=True,
        db_column='NgayBatDau'
    )

    ngay_ket_thuc = models.DateField(
        null=True,
        blank=True,
        db_column='NgayKetThuc'
    )

    trang_thai = models.CharField(
        max_length=30,
        db_column='TrangThai'
    )

    class Meta:
        managed = False
        db_table = 'HocKy'
        unique_together = (('hoc_ky', 'nam_hoc'),)
        verbose_name = 'Học kỳ'
        verbose_name_plural = 'Danh sách học kỳ'

    def __str__(self):
        return f'{self.hoc_ky} - {self.nam_hoc}'