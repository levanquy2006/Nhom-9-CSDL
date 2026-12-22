from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db import IntegrityError, transaction
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render

from core.decorators import admin_required
from .forms import GiangVienForm, LopHocPhanForm, MonHocForm
from .models import GiangVien, LopHocPhan, MonHoc


def _gan_ma_gv_tu_ten(lop_hp):
    if getattr(lop_hp, 'ma_gv_id', None) or not lop_hp.giang_vien:
        return
    matches = list(GiangVien.objects.filter(ho_ten=lop_hp.giang_vien.strip())[:2])
    if len(matches) == 1:
        lop_hp.ma_gv = matches[0]


# ==========================
# QUẢN LÝ MÔN HỌC - ADMIN
# ==========================

@admin_required
def monhoc_list(request):
    tu_khoa = request.GET.get('q', '').strip()

    monhocs = MonHoc.objects.all().order_by('ma_mon_hoc')

    if tu_khoa:
        monhocs = monhocs.filter(
            Q(ma_mon_hoc__icontains=tu_khoa) |
            Q(ten_mon_hoc__icontains=tu_khoa) |
            Q(trang_thai__icontains=tu_khoa)
        )

    return render(request, 'courses/monhoc_list.html', {
        'monhocs': monhocs,
        'tu_khoa': tu_khoa,
    })


@admin_required
def monhoc_add(request):
    if request.method == 'POST':
        form = MonHocForm(request.POST)

        if form.is_valid():
            try:
                with transaction.atomic():
                    form.save()
                messages.success(request, 'Thêm môn học thành công!')
                return redirect('monhoc_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Mã môn học đã tồn tại hoặc dữ liệu không hợp lệ.'
                )
    else:
        form = MonHocForm()

    return render(request, 'courses/monhoc_form.html', {
        'form': form,
        'tieu_de': 'THÊM MÔN HỌC',
    })


@admin_required
def monhoc_edit(request, ma_mon_hoc):
    monhoc = get_object_or_404(MonHoc, ma_mon_hoc=ma_mon_hoc)

    if request.method == 'POST':
        form = MonHocForm(request.POST, instance=monhoc)

        if form.is_valid():
            try:
                with transaction.atomic():
                    form.save()
                messages.success(
                    request,
                    'Cập nhật môn học thành công!'
                )
                return redirect('monhoc_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Không thể cập nhật môn học. Vui lòng kiểm tra dữ liệu.'
                )
    else:
        form = MonHocForm(instance=monhoc)

    return render(request, 'courses/monhoc_form.html', {
        'form': form,
        'tieu_de': 'CẬP NHẬT MÔN HỌC',
    })


@admin_required
def monhoc_delete(request, ma_mon_hoc):
    if request.method == 'POST':
        monhoc = get_object_or_404(MonHoc, ma_mon_hoc=ma_mon_hoc)

        try:
            with transaction.atomic():
                monhoc.delete()
            messages.success(request, 'Xóa môn học thành công!')
        except IntegrityError:
            messages.error(
                request,
                'Không thể xóa môn học vì đang có lớp học phần sử dụng môn học này.'
            )

    return redirect('monhoc_list')


# ================================
# QUẢN LÝ LỚP HỌC PHẦN - ADMIN
# ================================

@admin_required
def lophocphan_list(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = LopHocPhan.objects.select_related('mon_hoc', 'ma_gv').order_by('ma_lop_hp')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(ma_lop_hp__icontains=tu_khoa) |
            Q(mon_hoc__ma_mon_hoc__icontains=tu_khoa) |
            Q(mon_hoc__ten_mon_hoc__icontains=tu_khoa) |
            Q(giang_vien__icontains=tu_khoa) |
            Q(ma_gv__ho_ten__icontains=tu_khoa) |
            Q(nam_hoc__icontains=tu_khoa)
        )

    hoc_ky = request.GET.get('hoc_ky', '').strip()
    if hoc_ky:
        danh_sach = danh_sach.filter(hoc_ky=hoc_ky)

    return render(request, 'courses/lophocphan_list.html', {
        'danh_sach': danh_sach,
        'tu_khoa': tu_khoa,
        'hoc_ky_dang_chon': hoc_ky,
    })


@admin_required
def lophocphan_add(request):
    if request.method == 'POST':
        form = LopHocPhanForm(request.POST)

        if form.is_valid():
            lop_hp = form.save(commit=False)
            lop_hp.si_so_hien_tai = 0
            _gan_ma_gv_tu_ten(lop_hp)
            try:
                with transaction.atomic():
                    lop_hp.save()
                messages.success(request, 'Thêm lớp học phần thành công!')
                return redirect('lophocphan_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Không thể thêm lớp học phần. Kiểm tra mã lớp, học kỳ/năm học hoặc ràng buộc dữ liệu.'
                )
    else:
        form = LopHocPhanForm()

    return render(request, 'courses/lophocphan_form.html', {
        'form': form,
        'tieu_de': 'Thêm lớp học phần',
    })


@admin_required
def lophocphan_edit(request, ma_lop_hp):
    lop_hp = get_object_or_404(LopHocPhan, ma_lop_hp=ma_lop_hp)

    if request.method == 'POST':
        form = LopHocPhanForm(request.POST, instance=lop_hp)

        if form.is_valid():
            updated_lop = form.save(commit=False)
            updated_lop.si_so_hien_tai = lop_hp.si_so_hien_tai
            _gan_ma_gv_tu_ten(updated_lop)
            try:
                with transaction.atomic():
                    updated_lop.save()
                messages.success(request, 'Cập nhật lớp học phần thành công!')
                return redirect('lophocphan_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Không thể cập nhật lớp học phần. Vui lòng kiểm tra dữ liệu.'
                )
    else:
        form = LopHocPhanForm(instance=lop_hp)

    return render(request, 'courses/lophocphan_form.html', {
        'form': form,
        'tieu_de': 'Cập nhật lớp học phần',
    })


@admin_required
def lophocphan_delete(request, ma_lop_hp):
    if request.method != 'POST':
        messages.error(request, 'Phương thức yêu cầu không hợp lệ.')
        return redirect('lophocphan_list')

    lop_hp = get_object_or_404(LopHocPhan, ma_lop_hp=ma_lop_hp)

    try:
        with transaction.atomic():
            lop_hp.delete()
        messages.success(request, 'Xóa lớp học phần thành công!')
    except IntegrityError:
        messages.error(
            request,
            'Không thể xóa lớp học phần vì đã có sinh viên đăng ký hoặc dữ liệu liên quan.'
        )

    return redirect('lophocphan_list')


# ================================
# TRA CỨU LỚP HỌC PHẦN - DÙNG CHUNG
# ================================

@login_required
def lop_hoc_phan_dang_ky(request):
    tu_khoa = request.GET.get('q', '').strip()
    hoc_ky = request.GET.get('hoc_ky', '').strip()

    danh_sach = LopHocPhan.objects.select_related('mon_hoc', 'ma_gv').order_by('ma_lop_hp')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(ma_lop_hp__icontains=tu_khoa) |
            Q(mon_hoc__ma_mon_hoc__icontains=tu_khoa) |
            Q(mon_hoc__ten_mon_hoc__icontains=tu_khoa) |
            Q(giang_vien__icontains=tu_khoa) |
            Q(ma_gv__ho_ten__icontains=tu_khoa) |
            Q(phong_hoc__icontains=tu_khoa)
        )

    if hoc_ky:
        danh_sach = danh_sach.filter(hoc_ky=hoc_ky)

    return render(request, 'courses/lop_hoc_phan_dang_ky.html', {
        'danh_sach': danh_sach,
        'tu_khoa': tu_khoa,
        'hoc_ky_dang_chon': hoc_ky,
    })


# ================================
# QUẢN LÝ GIẢNG VIÊN - ADMIN
# ================================

@admin_required
def giangvien_list(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = GiangVien.objects.all().order_by('ma_gv')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(ma_gv__icontains=tu_khoa) |
            Q(ho_ten__icontains=tu_khoa) |
            Q(email__icontains=tu_khoa)
        )

    return render(request, 'courses/giangvien_list.html', {
        'danh_sach': danh_sach,
        'tu_khoa': tu_khoa,
    })


@admin_required
def giangvien_add(request):
    if request.method == 'POST':
        form = GiangVienForm(request.POST)

        if form.is_valid():
            try:
                with transaction.atomic():
                    form.save()
                messages.success(request, 'Thêm giảng viên thành công!')
                return redirect('giangvien_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Mã giảng viên đã tồn tại hoặc dữ liệu không hợp lệ.'
                )
    else:
        form = GiangVienForm()

    return render(request, 'courses/giangvien_form.html', {
        'form': form,
        'tieu_de': 'THÊM GIẢNG VIÊN',
    })


@admin_required
def giangvien_edit(request, ma_gv):
    gv = get_object_or_404(GiangVien, ma_gv=ma_gv)

    if request.method == 'POST':
        form = GiangVienForm(request.POST, instance=gv)

        if form.is_valid():
            try:
                with transaction.atomic():
                    form.save()
                messages.success(request, 'Cập nhật giảng viên thành công!')
                return redirect('giangvien_list')
            except IntegrityError:
                messages.error(
                    request,
                    'Không thể cập nhật giảng viên. Vui lòng kiểm tra dữ liệu.'
                )
    else:
        form = GiangVienForm(instance=gv)

    return render(request, 'courses/giangvien_form.html', {
        'form': form,
        'tieu_de': 'CẬP NHẬT GIẢNG VIÊN',
    })


@admin_required
def giangvien_delete(request, ma_gv):
    if request.method != 'POST':
        messages.error(request, 'Phương thức yêu cầu không hợp lệ.')
        return redirect('giangvien_list')

    gv = get_object_or_404(GiangVien, ma_gv=ma_gv)

    try:
        with transaction.atomic():
            gv.delete()
        messages.success(request, 'Xóa giảng viên thành công!')
    except IntegrityError:
        messages.error(
            request,
            'Không thể xóa giảng viên vì đang phụ trách lớp học phần.'
        )

    return redirect('giangvien_list')