
from django.db import models


# 1. MODEL KHOA
class Khoa(models.Model):
    ma_khoa = models.CharField(
        primary_key=True,
        max_length=10,
        db_column='MaKhoa'
    )

    ten_khoa = models.CharField(
        max_length=100,
        db_column='TenKhoa'
    )

    mo_ta = models.CharField(
        max_length=255,
        null=True,
        blank=True,
        db_column='MoTa'
    )

    class Meta:
        managed = False
        db_table = 'Khoa'
        verbose_name = 'Khoa'
        verbose_name_plural = 'Danh sách khoa'

    def __str__(self):
        return self.ten_khoa


# 2. MODEL NGANH
class Nganh(models.Model):
    ma_nganh = models.CharField(
        primary_key=True,
        max_length=10,
        db_column='MaNganh'
    )

    ten_nganh = models.CharField(
        max_length=100,
        db_column='TenNganh'
    )

    ma_khoa = models.ForeignKey(
        Khoa,
        on_delete=models.DO_NOTHING,
        db_column='MaKhoa'
    )

    class Meta:
        managed = False
        db_table = 'Nganh'
        verbose_name = 'Ngành'
        verbose_name_plural = 'Danh sách ngành'

    def __str__(self):
        return self.ten_nganh


# 3. MODEL LOP HANH CHINH
class LopHanhChinh(models.Model):
    ma_lop = models.CharField(
        primary_key=True,
        max_length=20,
        db_column='MaLop'
    )

    ten_lop = models.CharField(
        max_length=100,
        db_column='TenLop'
    )

    ma_nganh = models.ForeignKey(
        Nganh,
        on_delete=models.DO_NOTHING,
        db_column='MaNganh'
    )

    khoa_hoc = models.CharField(
        max_length=20,
        null=True,
        blank=True,
        db_column='KhoaHoc'
    )

    class Meta:
        managed = False
        db_table = 'LopHanhChinh'
        verbose_name = 'Lớp hành chính'
        verbose_name_plural = 'Danh sách lớp hành chính'

    def __str__(self):
        return self.ten_lop


# 4. MODEL SINH VIEN
class SinhVien(models.Model):
    ma_sv = models.CharField(
        primary_key=True,
        max_length=20,
        db_column='MaSV'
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
        db_column='GioiTinh'
    )

    email = models.CharField(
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

    ma_lop = models.ForeignKey(
        LopHanhChinh,
        on_delete=models.DO_NOTHING,
        db_column='MaLop'
    )

    trang_thai = models.CharField(
        max_length=20,
        db_column='TrangThai'
    )

    ngay_tao = models.DateTimeField(
        db_column='NgayTao'
    )

    class Meta:
        managed = False
        db_table = 'SinhVien'
        verbose_name = 'Sinh viên'
        verbose_name_plural = 'Danh sách sinh viên'

    def __str__(self):
        return f'{self.ma_sv} - {self.ho_ten}'
