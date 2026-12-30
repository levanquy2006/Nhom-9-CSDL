from decimal import Decimal, ROUND_HALF_UP

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db import transaction
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render

from core.decorators import admin_required
from courses.models import LopHocPhan
from students.models import SinhVien

from .forms import HocPhiForm, KetQuaHocTapForm
from .models import DangKyHocPhan, HocPhi, KetQuaHocTap
from .services import (
    RegistrationError,
    thuc_hien_chuyen_lop,
    thuc_hien_dang_ky,
    thuc_hien_huy_dang_ky,
)


@login_required
def dang_ky_hoc_phan(request, ma_lop_hp):
    if request.method != 'POST':
        return redirect('lop_hoc_phan_dang_ky')

    try:
        sinh_vien = SinhVien.objects.get(ma_sv=request.user.username)
    except SinhVien.DoesNotExist:
        messages.error(
            request,
            'Không tìm thấy hồ sơ sinh viên tương ứng với tài khoản đăng nhập.'
        )
        return redirect('lop_hoc_phan_dang_ky')

    try:
        thuc_hien_dang_ky(sinh_vien, ma_lop_hp)
    except RegistrationError as e:
        messages.error(request, str(e))
        return redirect('lop_hoc_phan_dang_ky')

    messages.success(request, 'Đăng ký học phần thành công!')
    return redirect('dang_ky_cua_toi')


@login_required
def dang_ky_cua_toi(request):
    try:
        sinh_vien = SinhVien.objects.get(ma_sv=request.user.username)
    except SinhVien.DoesNotExist:
        messages.error(
            request,
            'Không tìm thấy hồ sơ sinh viên tương ứng với tài khoản đăng nhập.'
        )
        return redirect('lop_hoc_phan_dang_ky')

    danh_sach = DangKyHocPhan.objects.filter(
        sinh_vien=sinh_vien
    ).select_related(
        'lop_hoc_phan',
        'lop_hoc_phan__mon_hoc'
    ).order_by('-ngay_dang_ky')

    return render(request, 'registrations/dang_ky_cua_toi.html', {
        'sinh_vien': sinh_vien,
        'danh_sach': danh_sach,
    })


@login_required
def huy_dang_ky(request, ma_dang_ky):
    if request.method != 'POST':
        return redirect('dang_ky_cua_toi')

    try:
        sinh_vien = SinhVien.objects.get(ma_sv=request.user.username)
    except SinhVien.DoesNotExist:
        messages.error(request, 'Không tìm thấy hồ sơ sinh viên.')
        return redirect('lop_hoc_phan_dang_ky')

    try:
        thuc_hien_huy_dang_ky(ma_dang_ky, sinh_vien=sinh_vien)
    except RegistrationError as e:
        messages.warning(request, str(e))
        return redirect('dang_ky_cua_toi')

    messages.success(request, 'Hủy đăng ký học phần thành công!')
    return redirect('dang_ky_cua_toi')


@login_required
def chuyen_lop_hoc_phan(request, ma_dang_ky):
    try:
        sinh_vien = SinhVien.objects.get(ma_sv=request.user.username)
    except SinhVien.DoesNotExist:
        messages.error(request, 'Không tìm thấy hồ sơ sinh viên.')
        return redirect('dang_ky_cua_toi')

    dk_cu = get_object_or_404(
        DangKyHocPhan.objects.select_related(
            'lop_hoc_phan',
            'lop_hoc_phan__mon_hoc'
        ),
        pk=ma_dang_ky,
        sinh_vien=sinh_vien,
        trang_thai='Đã đăng ký'
    )

    if request.method == 'POST':
        ma_lop_hp_moi = request.POST.get('ma_lop_hp_moi', '').strip()
        try:
            thuc_hien_chuyen_lop(sinh_vien, ma_dang_ky, ma_lop_hp_moi)
            messages.success(request, f'Chuyển sang lớp {ma_lop_hp_moi} thành công!')
            return redirect('dang_ky_cua_toi')
        except RegistrationError as e:
            messages.error(request, str(e))

    cac_lop_cung_mon = LopHocPhan.objects.select_related('mon_hoc').filter(
        mon_hoc=dk_cu.lop_hoc_phan.mon_hoc,
        hoc_ky=dk_cu.lop_hoc_phan.hoc_ky,
        nam_hoc=dk_cu.lop_hoc_phan.nam_hoc,
        trang_thai='Đang mở',
    ).exclude(pk=dk_cu.lop_hoc_phan_id)

    return render(request, 'registrations/chuyen_lop.html', {
        'dk_cu': dk_cu,
        'cac_lop_cung_mon': cac_lop_cung_mon,
    })


@admin_required
def quan_ly_dang_ky(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = DangKyHocPhan.objects.select_related(
        'sinh_vien',
        'lop_hoc_phan',
        'lop_hoc_phan__mon_hoc'
    ).all()

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(sinh_vien__ma_sv__icontains=tu_khoa) |
            Q(sinh_vien__ho_ten__icontains=tu_khoa) |
            Q(lop_hoc_phan__ma_lop_hp__icontains=tu_khoa) |
            Q(lop_hoc_phan__mon_hoc__ten_mon_hoc__icontains=tu_khoa)
        )

    return render(
        request,
        'registrations/quan_ly_dang_ky.html',
        {
            'danh_sach': danh_sach,
            'tu_khoa': tu_khoa,
        }
    )


@admin_required
def admin_huy_dang_ky(request, ma_dang_ky):
    if request.method != 'POST':
        return redirect('quan_ly_dang_ky')

    try:
        thuc_hien_huy_dang_ky(ma_dang_ky)
    except RegistrationError as e:
        messages.warning(request, str(e))
        return redirect('quan_ly_dang_ky')

    messages.success(request, 'Đã hủy đăng ký học phần thành công!')
    return redirect('quan_ly_dang_ky')


# ==========================================
# QUẢN LÝ KẾT QUẢ HỌC TẬP - ADMIN
# ==========================================

@admin_required
def quan_ly_ket_qua(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = KetQuaHocTap.objects.select_related(
        'sinh_vien',
        'lop_hoc_phan',
        'lop_hoc_phan__mon_hoc'
    ).all()

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(sinh_vien__ma_sv__icontains=tu_khoa) |
            Q(sinh_vien__ho_ten__icontains=tu_khoa) |
            Q(lop_hoc_phan__ma_lop_hp__icontains=tu_khoa) |
            Q(lop_hoc_phan__mon_hoc__ten_mon_hoc__icontains=tu_khoa)
        )

    return render(
        request,
        'registrations/quan_ly_ket_qua.html',
        {
            'danh_sach': danh_sach,
            'tu_khoa': tu_khoa,
        }
    )


@admin_required
def sua_ket_qua(request, ma_ket_qua):
    ket_qua = get_object_or_404(
        KetQuaHocTap.objects.select_related(
            'sinh_vien',
            'lop_hoc_phan',
            'lop_hoc_phan__mon_hoc'
        ),
        pk=ma_ket_qua
    )

    form = KetQuaHocTapForm(
        request.POST or None,
        instance=ket_qua
    )

    if request.method == 'POST' and form.is_valid():
        ket_qua_moi = form.save(commit=False)

        cc = ket_qua_moi.diem_chuyen_can
        gk = ket_qua_moi.diem_giua_ky
        ck = ket_qua_moi.diem_cuoi_ky

        if cc is not None and gk is not None and ck is not None:
            tong_ket = (
                cc * Decimal('0.2')
                + gk * Decimal('0.3')
                + ck * Decimal('0.5')
            )

            ket_qua_moi.diem_tong_ket = tong_ket.quantize(
                Decimal('0.1'),
                rounding=ROUND_HALF_UP
            )

            if ket_qua_moi.diem_tong_ket >= Decimal('5.0'):
                ket_qua_moi.ket_qua = 'Đạt'
            else:
                ket_qua_moi.ket_qua = 'Không đạt'
        else:
            ket_qua_moi.diem_tong_ket = None
            ket_qua_moi.ket_qua = 'Chưa đủ điểm'

        ket_qua_moi.save()

        messages.success(
            request,
            'Cập nhật điểm và tính kết quả học tập thành công!'
        )

        return redirect('quan_ly_ket_qua')

    return render(
        request,
        'registrations/sua_ket_qua.html',
        {
            'form': form,
            'ket_qua': ket_qua,
        }
    )


# ==========================================
# QUẢN LÝ HỌC PHÍ - ADMIN
# ==========================================

@admin_required
def quan_ly_hoc_phi(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = HocPhi.objects.select_related(
        'sinh_vien',
        'hoc_ky'
    ).all()

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(sinh_vien__ma_sv__icontains=tu_khoa) |
            Q(sinh_vien__ho_ten__icontains=tu_khoa) |
            Q(hoc_ky__ma_hoc_ky__icontains=tu_khoa) |
            Q(hoc_ky__nam_hoc__icontains=tu_khoa)
        )

    return render(
        request,
        'registrations/quan_ly_hoc_phi.html',
        {
            'danh_sach': danh_sach,
            'tu_khoa': tu_khoa,
        }
    )


@admin_required
def cap_nhat_hoc_phi(request, ma_hoc_phi):
    with transaction.atomic():
        hoc_phi = get_object_or_404(
            HocPhi.objects.select_for_update().select_related(
                'sinh_vien',
                'hoc_ky'
            ),
            pk=ma_hoc_phi
        )

        if request.method == 'POST':
            form = HocPhiForm(
                request.POST,
                instance=hoc_phi
            )

            if form.is_valid():
                so_tien_da_dong = form.cleaned_data['so_tien_da_dong']
                hoc_phi.so_tien_da_dong = so_tien_da_dong

                if so_tien_da_dong == 0:
                    hoc_phi.trang_thai = 'Chưa thanh toán'
                elif so_tien_da_dong < hoc_phi.tong_tien:
                    hoc_phi.trang_thai = 'Đang thanh toán'
                else:
                    hoc_phi.trang_thai = 'Đã thanh toán'

                # Không cập nhật so_tien_con_no vì SQL Server tự tính (Computed Column)
                hoc_phi.save(
                    update_fields=[
                        'so_tien_da_dong',
                        'trang_thai'
                    ]
                )

                messages.success(
                    request,
                    'Cập nhật học phí thành công!'
                )

                return redirect('quan_ly_hoc_phi')
        else:
            form = HocPhiForm(instance=hoc_phi)

    return render(
        request,
        'registrations/cap_nhat_hoc_phi.html',
        {
            'form': form,
            'hoc_phi': hoc_phi,
        }
    )
