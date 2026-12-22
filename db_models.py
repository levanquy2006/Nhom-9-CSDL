# This is an auto-generated Django model module.
# You'll have to do the following manually to clean this up:
#   * Rearrange models' order
#   * Make sure each model has one field with primary_key=True
#   * Make sure each ForeignKey and OneToOneField has `on_delete` set to the desired behavior
#   * Remove `managed = False` lines if you wish to allow Django to create, modify, and delete the table
# Feel free to rename the models, but don't rename db_table values or field names.
from django.db import models


class Giangvien(models.Model):
    magv = models.CharField(db_column='MaGV', primary_key=True, max_length=20, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    hoten = models.CharField(db_column='HoTen', max_length=100, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    ngaysinh = models.DateField(db_column='NgaySinh', blank=True, null=True)  # Field name made lowercase.
    gioitinh = models.CharField(db_column='GioiTinh', max_length=10, db_collation='SQL_Latin1_General_CP1_CI_AS', blank=True, null=True)  # Field name made lowercase.
    email = models.CharField(db_column='Email', max_length=254, db_collation='SQL_Latin1_General_CP1_CI_AS', blank=True, null=True)  # Field name made lowercase.
    sodienthoai = models.CharField(db_column='SoDienThoai', max_length=15, db_collation='SQL_Latin1_General_CP1_CI_AS', blank=True, null=True)  # Field name made lowercase.
    hocvi = models.CharField(db_column='HocVi', max_length=50, db_collation='SQL_Latin1_General_CP1_CI_AS', blank=True, null=True)  # Field name made lowercase.
    trangthai = models.CharField(db_column='TrangThai', max_length=30, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.

    class Meta:
        managed = False
        db_table = 'GiangVien'


class Hocky(models.Model):
    mahocky = models.CharField(db_column='MaHocKy', primary_key=True, max_length=20, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    hocky = models.CharField(db_column='HocKy', max_length=10, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    namhoc = models.CharField(db_column='NamHoc', max_length=9, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    ngaybatdau = models.DateField(db_column='NgayBatDau', blank=True, null=True)  # Field name made lowercase.
    ngayketthuc = models.DateField(db_column='NgayKetThuc', blank=True, null=True)  # Field name made lowercase.
    trangthai = models.CharField(db_column='TrangThai', max_length=30, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.

    class Meta:
        managed = False
        db_table = 'HocKy'
        unique_together = (('hocky', 'namhoc'),)


class Ketquahoctap(models.Model):
    maketqua = models.BigAutoField(db_column='MaKetQua', primary_key=True)  # Field name made lowercase.
    masv = models.ForeignKey('Sinhvien', models.DO_NOTHING, db_column='MaSV')  # Field name made lowercase.
    malophp = models.ForeignKey('Lophocphan', models.DO_NOTHING, db_column='MaLopHP')  # Field name made lowercase.
    diemchuyencan = models.DecimalField(db_column='DiemChuyenCan', max_digits=4, decimal_places=2, blank=True, null=True)  # Field name made lowercase.
    diemgiuaky = models.DecimalField(db_column='DiemGiuaKy', max_digits=4, decimal_places=2, blank=True, null=True)  # Field name made lowercase.
    diemcuoiky = models.DecimalField(db_column='DiemCuoiKy', max_digits=4, decimal_places=2, blank=True, null=True)  # Field name made lowercase.
    diemtongket = models.DecimalField(db_column='DiemTongKet', max_digits=4, decimal_places=2, blank=True, null=True)  # Field name made lowercase.
    ketqua = models.CharField(db_column='KetQua', max_length=30, db_collation='SQL_Latin1_General_CP1_CI_AS', blank=True, null=True)  # Field name made lowercase.

    class Meta:
        managed = False
        db_table = 'KetQuaHocTap'
        unique_together = (('masv', 'malophp'),)


class Hocphi(models.Model):
    mahocphi = models.BigAutoField(db_column='MaHocPhi', primary_key=True)  # Field name made lowercase.
    masv = models.ForeignKey('Sinhvien', models.DO_NOTHING, db_column='MaSV')  # Field name made lowercase.
    mahocky = models.ForeignKey(Hocky, models.DO_NOTHING, db_column='MaHocKy')  # Field name made lowercase.
    tongtinchi = models.SmallIntegerField(db_column='TongTinChi')  # Field name made lowercase.
    dongiatinchi = models.DecimalField(db_column='DonGiaTinChi', max_digits=18, decimal_places=2)  # Field name made lowercase.
    tongtien = models.DecimalField(db_column='TongTien', max_digits=18, decimal_places=2)  # Field name made lowercase.
    sotiendadong = models.DecimalField(db_column='SoTienDaDong', max_digits=18, decimal_places=2)  # Field name made lowercase.
    sotienconno = models.DecimalField(db_column='SoTienConNo', max_digits=19, decimal_places=2, blank=True, null=True)  # Field name made lowercase.
    ngaylap = models.DateField(db_column='NgayLap')  # Field name made lowercase.
    handong = models.DateField(db_column='HanDong', blank=True, null=True)  # Field name made lowercase.
    trangthai = models.CharField(db_column='TrangThai', max_length=30, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.

    class Meta:
        managed = False
        db_table = 'HocPhi'


class Thongbao(models.Model):
    mathongbao = models.BigAutoField(db_column='MaThongBao', primary_key=True)  # Field name made lowercase.
    tieude = models.CharField(db_column='TieuDe', max_length=200, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    noidung = models.TextField(db_column='NoiDung', db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    ngaytao = models.DateTimeField(db_column='NgayTao')  # Field name made lowercase.
    nguoitao = models.CharField(db_column='NguoiTao', max_length=100, db_collation='SQL_Latin1_General_CP1_CI_AS', blank=True, null=True)  # Field name made lowercase.
    doituongnhan = models.CharField(db_column='DoiTuongNhan', max_length=50, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.
    trangthai = models.CharField(db_column='TrangThai', max_length=30, db_collation='SQL_Latin1_General_CP1_CI_AS')  # Field name made lowercase.

    class Meta:
        managed = False
        db_table = 'ThongBao'
