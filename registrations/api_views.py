import json
from django.db.models import Q
from django.http import JsonResponse
from django.views.decorators.http import require_GET, require_POST

from courses.models import LopHocPhan
from students.models import SinhVien
from .models import DangKyHocPhan, HocPhi
from .services import (
    RegistrationError,
    thuc_hien_chuyen_lop,
    thuc_hien_dang_ky,
    thuc_hien_huy_dang_ky,
)


def _get_current_student(request):
    if not request.user.is_authenticated:
        return None, JsonResponse({'error': 'Chưa đăng nhập.'}, status=401)
    sv = SinhVien.objects.filter(ma_sv=request.user.username).first()
    if not sv:
        return None, JsonResponse({'error': 'Không tìm thấy hồ sơ sinh viên.'}, status=403)
    return sv, None


def _parse_json_body(request):
    try:
        return json.loads(request.body.decode('utf-8') or '{}'), None
    except json.JSONDecodeError:
        return None, JsonResponse({'error': 'Dữ liệu JSON không hợp lệ.'}, status=400)


@require_GET
def api_lop_hoc_phan(request):
    if not request.user.is_authenticated:
        return JsonResponse({'error': 'Chưa đăng nhập.'}, status=401)

    q = request.GET.get('q', '').strip()
    hoc_ky = request.GET.get('hoc_ky', '').strip()

    qs = LopHocPhan.objects.select_related('mon_hoc').filter(trang_thai='Đang mở')
    if q:
        qs = qs.filter(
            Q(ma_lop_hp__icontains=q) |
            Q(mon_hoc__ma_mon_hoc__icontains=q) |
            Q(mon_hoc__ten_mon_hoc__icontains=q) |
            Q(giang_vien__icontains=q)
        )
    if hoc_ky:
        qs = qs.filter(hoc_ky=hoc_ky)

    data = [
        {
            'ma_lop_hp': l.ma_lop_hp,
            'ma_mon_hoc': l.mon_hoc.ma_mon_hoc,
            'ten_mon_hoc': l.mon_hoc.ten_mon_hoc,
            'so_tin_chi': l.mon_hoc.so_tin_chi,
            'hoc_ky': l.hoc_ky,
            'nam_hoc': l.nam_hoc,
            'giang_vien': l.giang_vien,
            'lich_hoc': l.lich_hoc,
            'phong_hoc': l.phong_hoc,
            'si_so_hien_tai': l.si_so_hien_tai,
            'si_so_toi_da': l.si_so_toi_da,
            'trang_thai': l.trang_thai,
        }
        for l in qs
    ]
    return JsonResponse({'count': len(data), 'results': data})


@require_GET
def api_dang_ky_cua_toi(request):
    sv, err = _get_current_student(request)
    if err:
        return err

    qs = DangKyHocPhan.objects.select_related(
        'lop_hoc_phan', 'lop_hoc_phan__mon_hoc'
    ).filter(sinh_vien=sv).order_by('-ngay_dang_ky')

    data = [
        {
            'ma_dang_ky': dk.ma_dang_ky,
            'ma_lop_hp': dk.lop_hoc_phan.ma_lop_hp,
            'ten_mon_hoc': dk.lop_hoc_phan.mon_hoc.ten_mon_hoc,
            'so_tin_chi': dk.lop_hoc_phan.mon_hoc.so_tin_chi,
            'lich_hoc': dk.lop_hoc_phan.lich_hoc,
            'phong_hoc': dk.lop_hoc_phan.phong_hoc,
            'ngay_dang_ky': dk.ngay_dang_ky.isoformat() if dk.ngay_dang_ky else None,
            'trang_thai': dk.trang_thai,
        }
        for dk in qs
    ]
    return JsonResponse({'ma_sv': sv.ma_sv, 'count': len(data), 'results': data})


@require_POST
def api_dang_ky(request):
    sv, err = _get_current_student(request)
    if err:
        return err
    body, err = _parse_json_body(request)
    if err:
        return err

    ma_lop_hp = (body.get('ma_lop_hp') or '').strip()
    if not ma_lop_hp:
        return JsonResponse({'error': 'Thiếu tham số ma_lop_hp.'}, status=400)

    try:
        dk = thuc_hien_dang_ky(sv, ma_lop_hp)
        return JsonResponse({
            'message': 'Đăng ký học phần thành công.',
            'ma_dang_ky': dk.ma_dang_ky,
            'ma_lop_hp': dk.lop_hoc_phan_id,
            'trang_thai': dk.trang_thai,
        }, status=201)
    except RegistrationError as e:
        return JsonResponse({'error': str(e)}, status=400)


@require_POST
def api_huy_dang_ky(request):
    sv, err = _get_current_student(request)
    if err:
        return err
    body, err = _parse_json_body(request)
    if err:
        return err

    ma_dang_ky = body.get('ma_dang_ky')
    if not ma_dang_ky:
        return JsonResponse({'error': 'Thiếu tham số ma_dang_ky.'}, status=400)

    try:
        dk = thuc_hien_huy_dang_ky(ma_dang_ky, sinh_vien=sv)
        return JsonResponse({
            'message': 'Hủy đăng ký học phần thành công.',
            'ma_dang_ky': dk.ma_dang_ky,
            'trang_thai': dk.trang_thai,
        })
    except RegistrationError as e:
        return JsonResponse({'error': str(e)}, status=400)


@require_POST
def api_chuyen_lop(request):
    sv, err = _get_current_student(request)
    if err:
        return err
    body, err = _parse_json_body(request)
    if err:
        return err

    ma_dang_ky = body.get('ma_dang_ky')
    ma_lop_hp_moi = (body.get('ma_lop_hp_moi') or '').strip()
    if not ma_dang_ky or not ma_lop_hp_moi:
        return JsonResponse(
            {'error': 'Thiếu tham số ma_dang_ky hoặc ma_lop_hp_moi.'},
            status=400
        )

    try:
        dk_moi = thuc_hien_chuyen_lop(sv, ma_dang_ky, ma_lop_hp_moi)
        return JsonResponse({
            'message': 'Chuyển lớp học phần thành công.',
            'ma_dang_ky_moi': dk_moi.ma_dang_ky,
            'ma_lop_hp_moi': dk_moi.lop_hoc_phan_id,
            'trang_thai': dk_moi.trang_thai,
        })
    except RegistrationError as e:
        return JsonResponse({'error': str(e)}, status=400)


@require_GET
def api_hoc_phi(request):
    sv, err = _get_current_student(request)
    if err:
        return err

    qs = HocPhi.objects.select_related('hoc_ky').filter(sinh_vien=sv)
    data = [
        {
            'ma_hoc_phi': hp.ma_hoc_phi,
            'ma_hoc_ky': hp.hoc_ky.ma_hoc_ky,
            'hoc_ky': hp.hoc_ky.hoc_ky,
            'nam_hoc': hp.hoc_ky.nam_hoc,
            'tong_tin_chi': hp.tong_tin_chi,
            'don_gia_tin_chi': float(hp.don_gia_tin_chi),
            'tong_tien': float(hp.tong_tien),
            'so_tien_da_dong': float(hp.so_tien_da_dong),
            'so_tien_con_no': float(hp.so_tien_con_no or 0),
            'trang_thai': hp.trang_thai,
        }
        for hp in qs
    ]
    return JsonResponse({'ma_sv': sv.ma_sv, 'count': len(data), 'results': data})
