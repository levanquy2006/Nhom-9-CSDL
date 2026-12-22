from decimal import Decimal, ROUND_HALF_UP

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db import IntegrityError, transaction
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone

from core.decorators import admin_required
from courses.models import LopHocPhan
from students.models import SinhVien
from .forms import HocPhiForm, KetQuaHocTapForm
from .models import DangKyHocPhan, HocPhi, KetQuaHocTap


@login_required(login_url='login')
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
        with transaction.atomic():
            lop_hp = get_object_or_404(
                LopHocPhan.objects.select_for_update(),
                pk=ma_lop_hp
            )

            if lop_hp.trang_thai != 'Đang mở':
                messages.error(request, 'Lớp học phần hiện không mở đăng ký.')
                return redirect('lop_hoc_phan_dang_ky')

            dang_ky = DangKyHocPhan.objects.select_for_update().filter(
                sinh_vien=sinh_vien,
                lop_hoc_phan=lop_hp
            ).first()

            if dang_ky and dang_ky.trang_thai == 'Đã đăng ký':
                messages.warning(request, 'Bạn đã đăng ký lớp học phần này rồi.')
                return redirect('lop_hoc_phan_dang_ky')

            if lop_hp.si_so_hien_tai >= lop_hp.si_so_toi_da:
                messages.error(request, 'Lớp học phần đã đủ sĩ số.')
                return redirect('lop_hoc_phan_dang_ky')

            if dang_ky:
                dang_ky.trang_thai = 'Đã đăng ký'
                dang_ky.ngay_dang_ky = timezone.now()
                dang_ky.save(update_fields=['trang_thai', 'ngay_dang_ky'])
            else:
                DangKyHocPhan.objects.create(
                    sinh_vien=sinh_vien,
                    lop_hoc_phan=lop_hp,
                    trang_thai='Đã đăng ký'
                )
    except IntegrityError:
        messages.error(
            request,
            'Không thể đăng ký lớp học phần do vi phạm ràng buộc sĩ số hoặc dữ liệu.'
        )
        return redirect('lop_hoc_phan_dang_ky')

    messages.success(request, 'Đăng ký học phần thành công!')
    return redirect('dang_ky_cua_toi')


@login_required(login_url='login')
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


@login_required(login_url='login')
def huy_dang_ky(request, ma_dang_ky):
    if request.method != 'POST':
        return redirect('dang_ky_cua_toi')

    try:
        sinh_vien = SinhVien.objects.get(ma_sv=request.user.username)
    except SinhVien.DoesNotExist:
        messages.error(request, 'Không tìm thấy hồ sơ sinh viên.')
        return redirect('lop_hoc_phan_dang_ky')

    try:
        with transaction.atomic():
            dang_ky = get_object_or_404(
                DangKyHocPhan.objects.select_for_update().select_related(
                    'lop_hoc_phan'
                ),
                pk=ma_dang_ky,
                sinh_vien=sinh_vien
            )

            if dang_ky.trang_thai == 'Đã hủy':
                messages.warning(request, 'Đăng ký này đã được hủy trước đó.')
                return redirect('dang_ky_cua_toi')

            dang_ky.trang_thai = 'Đã hủy'
            dang_ky.save(update_fields=['trang_thai'])
    except IntegrityError:
        messages.error(request, 'Không thể hủy đăng ký học phần này.')
        return redirect('dang_ky_cua_toi')

    messages.success(request, 'Hủy đăng ký học phần thành công!')
    return redirect('dang_ky_cua_toi')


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
        with transaction.atomic():
            dang_ky = get_object_or_404(
                DangKyHocPhan.objects.select_for_update(),
                pk=ma_dang_ky
            )

            if dang_ky.trang_thai == 'Đã hủy':
                messages.warning(request, 'Đăng ký này đã được hủy trước đó.')
                return redirect('quan_ly_dang_ky')

            dang_ky.trang_thai = 'Đã hủy'
            dang_ky.save(update_fields=['trang_thai'])
    except IntegrityError:
        messages.error(request, 'Không thể hủy đăng ký này.')
        return redirect('quan_ly_dang_ky')

    messages.success(request, 'Đã hủy đăng ký học phần thành công!')
    return redirect('quan_ly_dang_ky')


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

    form = KetQuaHocTapForm(request.POST or None, instance=ket_qua)

    if request.method == 'POST' and form.is_valid():
        ket_qua_moi = form.save(commit=False)

        cc = ket_qua_moi.diem_chuyen_can
        gk = ket_qua_moi.diem_giua_ky
        ck = ket_qua_moi.diem_cuoi_ky

        if cc is not None and gk is not None and ck is not None:
            tong_ket = (
                cc * Decimal('0.1')
                + gk * Decimal('0.3')
                + ck * Decimal('0.6')
            )
            ket_qua_moi.diem_tong_ket = tong_ket.quantize(
                Decimal('0.01'),
                rounding=ROUND_HALF_UP
            )
            ket_qua_moi.ket_qua = (
                'Đạt' if ket_qua_moi.diem_tong_ket >= Decimal('4.0') else 'Không đạt'
            )
        else:
            ket_qua_moi.diem_tong_ket = None
            ket_qua_moi.ket_qua = 'Chưa đủ điểm'

        try:
            ket_qua_moi.save()
            messages.success(
                request,
                'Cập nhật điểm và tính kết quả học tập thành công!'
            )
            return redirect('quan_ly_ket_qua')
        except IntegrityError:
            messages.error(
                request,
                'Không thể lưu điểm. Kiểm tra lại dữ liệu đăng ký hoặc khoảng điểm.'
            )

    return render(
        request,
        'registrations/sua_ket_qua.html',
        {
            'form': form,
            'ket_qua': ket_qua,
        }
    )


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
            form = HocPhiForm(request.POST, instance=hoc_phi)

            if form.is_valid():
                so_tien_da_dong = form.cleaned_data['so_tien_da_dong']
                hoc_phi.so_tien_da_dong = so_tien_da_dong

                if so_tien_da_dong == 0:
                    hoc_phi.trang_thai = 'Chưa thanh toán'
                elif so_tien_da_dong < hoc_phi.tong_tien:
                    hoc_phi.trang_thai = 'Đang thanh toán'
                else:
                    hoc_phi.trang_thai = 'Đã thanh toán'

                try:
                    hoc_phi.save(update_fields=['so_tien_da_dong', 'trang_thai'])
                    messages.success(request, 'Cập nhật học phí thành công!')
                    return redirect('quan_ly_hoc_phi')
                except IntegrityError:
                    messages.error(
                        request,
                        'Không thể cập nhật học phí do vi phạm ràng buộc số tiền.'
                    )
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