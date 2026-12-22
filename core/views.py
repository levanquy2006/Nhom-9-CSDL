from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db import IntegrityError
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone

from core.decorators import admin_required
from courses.models import LopHocPhan, MonHoc
from registrations.models import DangKyHocPhan
from students.models import SinhVien
from .forms import ThongBaoForm
from .models import ThongBao


@login_required(login_url='login')
def home(request):
    context = {
        'tong_sinh_vien': SinhVien.objects.count(),
        'tong_mon_hoc': MonHoc.objects.count(),
        'tong_lop_hoc_phan': LopHocPhan.objects.count(),
        'tong_luot_dang_ky': DangKyHocPhan.objects.filter(
            trang_thai='Đã đăng ký'
        ).count(),
        'lop_hoc_phan_moi': LopHocPhan.objects.select_related(
            'mon_hoc',
            'ma_gv',
        ).order_by('ma_lop_hp')[:5],
    }

    return render(request, 'core/home.html', context)


# =====================================================
# SINH VIÊN XEM DANH SÁCH THÔNG BÁO
# =====================================================

@login_required(login_url='login')
def thong_bao_list(request):
    danh_sach = ThongBao.objects.filter(
        trang_thai='Đang hiển thị'
    ).filter(
        Q(doi_tuong_nhan='Sinh viên') |
        Q(doi_tuong_nhan='Tất cả')
    ).order_by('-ngay_tao')

    return render(
        request,
        'core/thong_bao_list.html',
        {
            'danh_sach': danh_sach,
        }
    )


# =====================================================
# SINH VIÊN XEM CHI TIẾT THÔNG BÁO
# =====================================================

@login_required(login_url='login')
def thong_bao_chi_tiet(request, ma_thong_bao):
    thong_bao = get_object_or_404(
        ThongBao.objects.filter(
            trang_thai='Đang hiển thị'
        ).filter(
            Q(doi_tuong_nhan='Sinh viên') |
            Q(doi_tuong_nhan='Tất cả')
        ),
        pk=ma_thong_bao
    )

    return render(
        request,
        'core/thong_bao_chi_tiet.html',
        {
            'thong_bao': thong_bao,
        }
    )


# =====================================================
# ADMIN QUẢN LÝ DANH SÁCH THÔNG BÁO
# =====================================================

@admin_required
def quan_ly_thong_bao(request):
    tu_khoa = request.GET.get('q', '').strip()

    danh_sach = ThongBao.objects.all().order_by('-ngay_tao')

    if tu_khoa:
        danh_sach = danh_sach.filter(
            Q(tieu_de__icontains=tu_khoa) |
            Q(noi_dung__icontains=tu_khoa) |
            Q(doi_tuong_nhan__icontains=tu_khoa)
        )

    return render(
        request,
        'core/quan_ly_thong_bao.html',
        {
            'danh_sach': list(danh_sach),
            'tu_khoa': tu_khoa,
        }
    )


# =====================================================
# ADMIN THÊM THÔNG BÁO
# =====================================================

@admin_required
def them_thong_bao(request):
    form = ThongBaoForm(request.POST or None)

    if request.method == 'POST' and form.is_valid():
        thong_bao = form.save(commit=False)

        if not thong_bao.ngay_tao:
            thong_bao.ngay_tao = timezone.now()

        if not thong_bao.nguoi_tao:
            thong_bao.nguoi_tao = (
                request.user.get_full_name() or request.user.username
            )

        try:
            thong_bao.save()
            messages.success(
                request,
                'Thêm thông báo thành công!'
            )
            return redirect('quan_ly_thong_bao')
        except IntegrityError:
            messages.error(
                request,
                'Không thể lưu thông báo. Vui lòng kiểm tra dữ liệu.'
            )

    return render(
        request,
        'core/thong_bao_form.html',
        {
            'form': form,
            'tieu_de': 'THÊM THÔNG BÁO',
        }
    )


# =====================================================
# ADMIN SỬA THÔNG BÁO
# =====================================================

@admin_required
def sua_thong_bao(request, ma_thong_bao):
    thong_bao = get_object_or_404(
        ThongBao,
        pk=ma_thong_bao
    )

    form = ThongBaoForm(
        request.POST or None,
        instance=thong_bao
    )

    if request.method == 'POST' and form.is_valid():
        try:
            form.save()
            messages.success(
                request,
                'Cập nhật thông báo thành công!'
            )
            return redirect('quan_ly_thong_bao')
        except IntegrityError:
            messages.error(
                request,
                'Không thể cập nhật thông báo. Vui lòng kiểm tra dữ liệu.'
            )

    return render(
        request,
        'core/thong_bao_form.html',
        {
            'form': form,
            'tieu_de': 'CẬP NHẬT THÔNG BÁO',
        }
    )


# =====================================================
# ADMIN XÓA THÔNG BÁO
# =====================================================

@admin_required
def xoa_thong_bao(request, ma_thong_bao):
    if request.method == 'POST':
        thong_bao = get_object_or_404(
            ThongBao,
            pk=ma_thong_bao
        )

        try:
            thong_bao.delete()
            messages.success(
                request,
                'Xóa thông báo thành công!'
            )
        except IntegrityError:
            messages.error(
                request,
                'Không thể xóa thông báo này.'
            )

    return redirect('quan_ly_thong_bao')