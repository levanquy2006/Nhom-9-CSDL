from django.shortcuts import render, redirect, get_object_or_404
from django.contrib import messages
from django.db.models import Q
from django.db import IntegrityError, transaction

from core.decorators import admin_required
from .models import Khoa, Nganh, LopHanhChinh, SinhVien

from .forms import (
    KhoaForm,
    NganhForm,
    LopHanhChinhForm,
    SinhVienForm,
)

TRANG_THAI_SV_HOP_LE = {'DangHoc', 'BaoLuu', 'TotNghiep', 'ThoiHoc'}

# =====================================
# QUAN LY KHOA
# =====================================

@admin_required
def khoa_list(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = Khoa.objects.all().order_by('ma_khoa')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(ma_khoa__icontains=tu_khoa) |
            Q(ten_khoa__icontains=tu_khoa)
        )

    return render(request, 'students/khoa_list.html', {
        'danh_sach': danh_sach,
        'tu_khoa': tu_khoa,
    })


@admin_required
def khoa_add(request):
    if request.method == 'POST':
        form = KhoaForm(request.POST)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Thêm khoa thành công!')
                return redirect('khoa_list')
            except IntegrityError:
                form.add_error(
                    'ma_khoa',
                    'Mã khoa đã tồn tại hoặc dữ liệu không hợp lệ.'
                )
    else:
        form = KhoaForm()

    return render(request, 'students/khoa_form.html', {
        'form': form,
        'tieu_de': 'Thêm khoa',
    })


@admin_required
def khoa_edit(request, ma_khoa):
    khoa = get_object_or_404(Khoa, pk=ma_khoa)

    if request.method == 'POST':
        form = KhoaForm(request.POST, instance=khoa)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Cập nhật khoa thành công!')
                return redirect('khoa_list')
            except IntegrityError:
                messages.error(request, 'Không thể cập nhật dữ liệu khoa.')
    else:
        form = KhoaForm(instance=khoa)

    return render(request, 'students/khoa_form.html', {
        'form': form,
        'tieu_de': 'Sửa thông tin khoa',
    })


@admin_required
def khoa_delete(request, ma_khoa):
    if request.method != 'POST':
        messages.error(request, 'Phương thức yêu cầu không hợp lệ.')
        return redirect('khoa_list')

    khoa = get_object_or_404(Khoa, pk=ma_khoa)

    try:
        with transaction.atomic():
            khoa.delete()

        messages.success(request, 'Xóa khoa thành công!')

    except IntegrityError:
        messages.error(
            request,
            'Không thể xóa khoa vì vẫn còn ngành thuộc khoa này.'
        )

    return redirect('khoa_list')


# =====================================
# QUAN LY NGANH
# =====================================

@admin_required
def nganh_list(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = Nganh.objects.select_related(
        'ma_khoa'
    ).all().order_by('ma_nganh')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(ma_nganh__icontains=tu_khoa) |
            Q(ten_nganh__icontains=tu_khoa) |
            Q(ma_khoa__ten_khoa__icontains=tu_khoa)
        )

    return render(request, 'students/nganh_list.html', {
        'danh_sach': danh_sach,
        'tu_khoa': tu_khoa,
    })


@admin_required
def nganh_add(request):
    if request.method == 'POST':
        form = NganhForm(request.POST)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Thêm ngành thành công!')
                return redirect('nganh_list')
            except IntegrityError:
                form.add_error(
                    'ma_nganh',
                    'Mã ngành đã tồn tại hoặc dữ liệu không hợp lệ.'
                )
    else:
        form = NganhForm()

    return render(request, 'students/nganh_form.html', {
        'form': form,
        'tieu_de': 'Thêm ngành',
    })


@admin_required
def nganh_edit(request, ma_nganh):
    nganh = get_object_or_404(Nganh, pk=ma_nganh)

    if request.method == 'POST':
        form = NganhForm(request.POST, instance=nganh)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Cập nhật ngành thành công!')
                return redirect('nganh_list')
            except IntegrityError:
                messages.error(request, 'Không thể cập nhật dữ liệu ngành.')
    else:
        form = NganhForm(instance=nganh)

    return render(request, 'students/nganh_form.html', {
        'form': form,
        'tieu_de': 'Sửa thông tin ngành',
    })


@admin_required
def nganh_delete(request, ma_nganh):
    if request.method != 'POST':
        messages.error(request, 'Phương thức yêu cầu không hợp lệ.')
        return redirect('nganh_list')

    nganh = get_object_or_404(Nganh, pk=ma_nganh)

    try:
        with transaction.atomic():
            nganh.delete()

        messages.success(request, 'Xóa ngành thành công!')

    except IntegrityError:
        messages.error(
            request,
            'Không thể xóa ngành vì vẫn còn lớp thuộc ngành này.'
        )

    return redirect('nganh_list')


# =====================================
# QUAN LY LOP HANH CHINH
# =====================================

@admin_required
def lop_list(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = LopHanhChinh.objects.select_related(
        'ma_nganh',
        'ma_nganh__ma_khoa'
    ).all().order_by('ma_lop')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(ma_lop__icontains=tu_khoa) |
            Q(ten_lop__icontains=tu_khoa) |
            Q(ma_nganh__ten_nganh__icontains=tu_khoa) |
            Q(ma_nganh__ma_khoa__ten_khoa__icontains=tu_khoa)
        )

    return render(request, 'students/lop_list.html', {
        'danh_sach': danh_sach,
        'tu_khoa': tu_khoa,
    })


@admin_required
def lop_add(request):
    if request.method == 'POST':
        form = LopHanhChinhForm(request.POST)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Thêm lớp thành công!')
                return redirect('lop_list')
            except IntegrityError:
                form.add_error(
                    'ma_lop',
                    'Mã lớp đã tồn tại hoặc dữ liệu không hợp lệ.'
                )
    else:
        form = LopHanhChinhForm()

    return render(request, 'students/lop_form.html', {
        'form': form,
        'tieu_de': 'Thêm lớp hành chính',
    })


@admin_required
def lop_edit(request, ma_lop):
    lop = get_object_or_404(LopHanhChinh, pk=ma_lop)

    if request.method == 'POST':
        form = LopHanhChinhForm(request.POST, instance=lop)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Cập nhật lớp thành công!')
                return redirect('lop_list')
            except IntegrityError:
                messages.error(request, 'Không thể cập nhật dữ liệu lớp.')
    else:
        form = LopHanhChinhForm(instance=lop)

    return render(request, 'students/lop_form.html', {
        'form': form,
        'tieu_de': 'Sửa thông tin lớp',
    })


@admin_required
def lop_delete(request, ma_lop):
    if request.method != 'POST':
        messages.error(request, 'Phương thức yêu cầu không hợp lệ.')
        return redirect('lop_list')

    lop = get_object_or_404(LopHanhChinh, pk=ma_lop)

    try:
        with transaction.atomic():
            lop.delete()

        messages.success(request, 'Xóa lớp thành công!')

    except IntegrityError:
        messages.error(
            request,
            'Không thể xóa lớp vì vẫn còn sinh viên thuộc lớp này.'
        )

    return redirect('lop_list')


# =========================
# QUẢN LÝ SINH VIÊN
# =========================

@admin_required
def sinhvien_list(request):
    tu_khoa = request.GET.get('q', '').strip()
    trang_thai = request.GET.get('trang_thai', '').strip()

    sinhviens = SinhVien.objects.select_related(
        'ma_lop',
        'ma_lop__ma_nganh',
        'ma_lop__ma_nganh__ma_khoa'
    ).all().order_by('ma_sv')

    if tu_khoa:
        sinhviens = sinhviens.filter(
            Q(ma_sv__icontains=tu_khoa) |
            Q(ho_ten__icontains=tu_khoa) |
            Q(email__icontains=tu_khoa) |
            Q(so_dien_thoai__icontains=tu_khoa) |
            Q(ma_lop__ten_lop__icontains=tu_khoa) |
            Q(trang_thai__icontains=tu_khoa)
        )

    if trang_thai in TRANG_THAI_SV_HOP_LE:
        sinhviens = sinhviens.filter(trang_thai=trang_thai)

    return render(request, 'students/sinhvien_list.html', {
        'sinhviens': sinhviens,
        'tu_khoa': tu_khoa,
        'trang_thai_dang_chon': trang_thai,
    })


@admin_required
def sinhvien_add(request):
    if request.method == 'POST':
        form = SinhVienForm(request.POST)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Thêm sinh viên thành công!')
                return redirect('sinhvien_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Không thể thêm sinh viên. Kiểm tra mã SV, trạng thái (DangHoc/BaoLuu/TotNghiep/ThoiHoc) hoặc ràng buộc dữ liệu.'
                )
    else:
        form = SinhVienForm()

    return render(request, 'students/sinhvien_form.html', {
        'form': form,
        'tieu_de': 'Thêm sinh viên',
    })


@admin_required
def sinhvien_edit(request, ma_sv):
    sinhvien = get_object_or_404(SinhVien, ma_sv=ma_sv)

    if request.method == 'POST':
        form = SinhVienForm(request.POST, instance=sinhvien)

        if form.is_valid():
            try:
                form.save()
                messages.success(request, 'Cập nhật sinh viên thành công!')
                return redirect('sinhvien_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Không thể cập nhật sinh viên. Vui lòng kiểm tra lại dữ liệu.'
                )
    else:
        form = SinhVienForm(instance=sinhvien)

    return render(request, 'students/sinhvien_form.html', {
        'form': form,
        'tieu_de': 'Cập nhật sinh viên',
    })


@admin_required
def sinhvien_delete(request, ma_sv):
    if request.method == 'POST':
        sinhvien = get_object_or_404(SinhVien, ma_sv=ma_sv)

        try:
            with transaction.atomic():
                sinhvien.delete()

            messages.success(request, 'Xóa sinh viên thành công!')

        except IntegrityError:
            messages.error(
                request,
                'Không thể xóa sinh viên vì sinh viên đang có dữ liệu liên quan.'
            )

    return redirect('sinhvien_list')