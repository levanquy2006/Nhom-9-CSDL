import re
from decimal import Decimal
from django.db import connection, transaction
from django.db.models import Sum
from django.utils import timezone

from courses.models import HocKy, LopHocPhan
from .models import DangKyHocPhan, HocPhi

DON_GIA_TIN_CHI_MAC_DINH = Decimal('500000.00')


class RegistrationError(Exception):
    """Lỗi nghiệp vụ khi đăng ký, hủy hoặc chuyển lớp học phần."""
    pass


def parse_lich_hoc(lich_hoc_str):
    """
    Phân tích chuỗi lịch học dạng: 'Thứ 2 - Tiết 1-3' (hoặc nhiều buổi ngăn bởi ';').
    Trả về danh sách tuple: [(thu, tiet_bd, tiet_kt), ...]
    """
    if not lich_hoc_str:
        return []
    ket_qua = []
    pattern = re.compile(
        r'Thứ\s*(\d+|CN)\s*[-–]\s*Tiết\s*(\d+)\s*[-–]\s*(\d+)',
        re.IGNORECASE
    )
    for match in pattern.finditer(lich_hoc_str):
        thu = match.group(1).upper()
        tiet_bd = int(match.group(2))
        tiet_kt = int(match.group(3))
        ket_qua.append((thu, tiet_bd, tiet_kt))
    return ket_qua


def co_trung_lich(lich_1, lich_2):
    """Kiểm tra 2 chuỗi lịch học có giao nhau về thứ và tiết học hay không."""
    slots_1 = parse_lich_hoc(lich_1)
    slots_2 = parse_lich_hoc(lich_2)
    for thu1, bd1, kt1 in slots_1:
        for thu2, bd2, kt2 in slots_2:
            if thu1 == thu2 and bd1 <= kt2 and bd2 <= kt1:
                return True
    return False


def kiem_tra_trung_lich_va_mon(sinh_vien, lop_hp_moi, loai_tru_ma_lop_hp=None):
    """
    Kiểm tra trong cùng học kỳ & năm học:
    1. Không đăng ký 2 lớp học phần của cùng 1 môn học.
    2. Không trùng lịch học với các lớp đã đăng ký.
    """
    cac_dk_hien_tai = DangKyHocPhan.objects.select_related(
        'lop_hoc_phan',
        'lop_hoc_phan__mon_hoc'
    ).filter(
        sinh_vien=sinh_vien,
        trang_thai='Đã đăng ký',
        lop_hoc_phan__hoc_ky=lop_hp_moi.hoc_ky,
        lop_hoc_phan__nam_hoc=lop_hp_moi.nam_hoc,
    )
    if loai_tru_ma_lop_hp:
        cac_dk_hien_tai = cac_dk_hien_tai.exclude(
            lop_hoc_phan__ma_lop_hp=loai_tru_ma_lop_hp
        )

    for dk in cac_dk_hien_tai:
        lop_da_dk = dk.lop_hoc_phan
        if lop_da_dk.mon_hoc_id == lop_hp_moi.mon_hoc_id:
            raise RegistrationError(
                f'Bạn đã đăng ký môn {lop_da_dk.mon_hoc.ten_mon_hoc} '
                f'(lớp {lop_da_dk.ma_lop_hp}) trong học kỳ này.'
            )
        if co_trung_lich(lop_da_dk.lich_hoc, lop_hp_moi.lich_hoc):
            raise RegistrationError(
                f'Trùng lịch học với lớp {lop_da_dk.ma_lop_hp} '
                f'({lop_da_dk.lich_hoc}).'
            )


def dong_bo_hoc_phi(sinh_vien, hoc_ky_str, nam_hoc_str):
    """
    Tự động tính lại tổng tín chỉ và tổng tiền học phí của sinh viên
    trong học kỳ tương ứng sau khi đăng ký / hủy / chuyển lớp.
    Lưu ý: Không ghi cột SoTienConNo vì SQL Server tự tính (Computed Column).
    """
    hoc_ky_obj = HocKy.objects.filter(
        hoc_ky=hoc_ky_str,
        nam_hoc=nam_hoc_str
    ).first()
    if not hoc_ky_obj:
        return None

    tong_tin_chi = DangKyHocPhan.objects.filter(
        sinh_vien=sinh_vien,
        trang_thai='Đã đăng ký',
        lop_hoc_phan__hoc_ky=hoc_ky_str,
        lop_hoc_phan__nam_hoc=nam_hoc_str,
    ).aggregate(
        tong=Sum('lop_hoc_phan__mon_hoc__so_tin_chi')
    )['tong'] or 0

    hoc_phi = HocPhi.objects.select_for_update().filter(
        sinh_vien=sinh_vien,
        hoc_ky=hoc_ky_obj
    ).first()

    if hoc_phi:
        don_gia = hoc_phi.don_gia_tin_chi
        tong_tien_moi = Decimal(tong_tin_chi) * don_gia

        # Đảm bảo thỏa ràng buộc CHECK (SoTienDaDong <= TongTien) của SQL Server
        so_tien_da_dong = min(hoc_phi.so_tien_da_dong, tong_tien_moi)

        if tong_tien_moi == 0:
            trang_thai = 'Chưa thanh toán'
        elif so_tien_da_dong >= tong_tien_moi:
            trang_thai = 'Đã thanh toán'
        elif so_tien_da_dong == 0:
            trang_thai = 'Chưa thanh toán'
        else:
            trang_thai = 'Đang thanh toán'

        hoc_phi.tong_tin_chi = tong_tin_chi
        hoc_phi.tong_tien = tong_tien_moi
        hoc_phi.so_tien_da_dong = so_tien_da_dong
        hoc_phi.trang_thai = trang_thai
        hoc_phi.save(update_fields=[
            'tong_tin_chi', 'tong_tien', 'so_tien_da_dong', 'trang_thai'
        ])
        return hoc_phi

    if tong_tin_chi > 0:
        tong_tien_moi = Decimal(tong_tin_chi) * DON_GIA_TIN_CHI_MAC_DINH
        with connection.cursor() as cursor:
            cursor.execute(
                """
                INSERT INTO dbo.HocPhi
                    (MaSV, MaHocKy, TongTinChi, DonGiaTinChi,
                     TongTien, SoTienDaDong, NgayLap, TrangThai)
                VALUES (%s, %s, %s, %s, %s, %s, CONVERT(DATE, GETDATE()), %s)
                """,
                [
                    sinh_vien.ma_sv,
                    hoc_ky_obj.ma_hoc_ky,
                    tong_tin_chi,
                    DON_GIA_TIN_CHI_MAC_DINH,
                    tong_tien_moi,
                    Decimal('0.00'),
                    'Chưa thanh toán',
                ],
            )
        return HocPhi.objects.filter(
            sinh_vien=sinh_vien,
            hoc_ky=hoc_ky_obj
        ).first()

    return None


def thuc_hien_dang_ky(sinh_vien, ma_lop_hp):
    """Đăng ký học phần (khóa dòng, kiểm tra sĩ số, trùng môn, trùng lịch, đồng bộ học phí)."""
    with transaction.atomic():
        lop_hp = LopHocPhan.objects.select_for_update().select_related('mon_hoc').filter(
            pk=ma_lop_hp
        ).first()
        if not lop_hp:
            raise RegistrationError('Không tìm thấy lớp học phần.')

        if lop_hp.trang_thai != 'Đang mở':
            raise RegistrationError('Lớp học phần hiện không mở đăng ký.')

        dang_ky = DangKyHocPhan.objects.select_for_update().filter(
            sinh_vien=sinh_vien,
            lop_hoc_phan=lop_hp
        ).first()

        if dang_ky and dang_ky.trang_thai == 'Đã đăng ký':
            raise RegistrationError('Bạn đã đăng ký lớp học phần này rồi.')

        kiem_tra_trung_lich_va_mon(sinh_vien, lop_hp)

        if lop_hp.si_so_hien_tai >= lop_hp.si_so_toi_da:
            raise RegistrationError('Lớp học phần đã đủ sĩ số.')

        if dang_ky:
            dang_ky.trang_thai = 'Đã đăng ký'
            dang_ky.ngay_dang_ky = timezone.now()
            dang_ky.save(update_fields=['trang_thai', 'ngay_dang_ky'])
        else:
            dang_ky = DangKyHocPhan.objects.create(
                sinh_vien=sinh_vien,
                lop_hoc_phan=lop_hp,
                trang_thai='Đã đăng ký'
            )

        lop_hp.si_so_hien_tai += 1
        lop_hp.save(update_fields=['si_so_hien_tai'])

        dong_bo_hoc_phi(sinh_vien, lop_hp.hoc_ky, lop_hp.nam_hoc)
        return dang_ky


def thuc_hien_huy_dang_ky(ma_dang_ky, sinh_vien=None):
    """Hủy/rút học phần (nếu truyền sinh_vien thì chỉ cho hủy đăng ký của chính sinh viên đó)."""
    with transaction.atomic():
        qs = DangKyHocPhan.objects.select_for_update().select_related('lop_hoc_phan', 'sinh_vien')
        if sinh_vien is not None:
            dang_ky = qs.filter(pk=ma_dang_ky, sinh_vien=sinh_vien).first()
        else:
            dang_ky = qs.filter(pk=ma_dang_ky).first()

        if not dang_ky:
            raise RegistrationError('Không tìm thấy lượt đăng ký học phần.')

        if dang_ky.trang_thai == 'Đã hủy':
            raise RegistrationError('Đăng ký này đã được hủy trước đó.')

        lop_hp = LopHocPhan.objects.select_for_update().get(pk=dang_ky.lop_hoc_phan_id)

        dang_ky.trang_thai = 'Đã hủy'
        dang_ky.save(update_fields=['trang_thai'])

        if lop_hp.si_so_hien_tai > 0:
            lop_hp.si_so_hien_tai -= 1
            lop_hp.save(update_fields=['si_so_hien_tai'])

        dong_bo_hoc_phi(dang_ky.sinh_vien, lop_hp.hoc_ky, lop_hp.nam_hoc)
        return dang_ky


def thuc_hien_chuyen_lop(sinh_vien, ma_dang_ky_cu, ma_lop_hp_moi):
    """
    Chuyển sinh viên từ lớp học phần cũ sang lớp học phần mới (cùng môn học & học kỳ)
    trong 1 transaction duy nhất để đảm bảo toàn vẹn dữ liệu.
    """
    with transaction.atomic():
        dk_cu = DangKyHocPhan.objects.select_for_update().select_related(
            'lop_hoc_phan', 'lop_hoc_phan__mon_hoc'
        ).filter(
            pk=ma_dang_ky_cu,
            sinh_vien=sinh_vien
        ).first()

        if not dk_cu or dk_cu.trang_thai != 'Đã đăng ký':
            raise RegistrationError('Lượt đăng ký cũ không tồn tại hoặc đã bị hủy.')

        ma_lop_cu = dk_cu.lop_hoc_phan_id
        if ma_lop_cu == ma_lop_hp_moi:
            raise RegistrationError('Lớp học phần mới phải khác lớp hiện tại.')

        # Khóa 2 lớp theo thứ tự mã lớp để tránh deadlock
        lop_ids = sorted([ma_lop_cu, ma_lop_hp_moi])
        lop_map = {
            l.ma_lop_hp: l
            for l in LopHocPhan.objects.select_for_update()
            .select_related('mon_hoc')
            .filter(pk__in=lop_ids)
        }

        lop_cu = lop_map.get(ma_lop_cu)
        lop_moi = lop_map.get(ma_lop_hp_moi)
        if not lop_moi:
            raise RegistrationError('Không tìm thấy lớp học phần muốn chuyển đến.')

        if lop_moi.trang_thai != 'Đang mở':
            raise RegistrationError('Lớp học phần muốn chuyển đến hiện không mở đăng ký.')

        if lop_moi.mon_hoc_id != lop_cu.mon_hoc_id:
            raise RegistrationError('Chỉ được chuyển giữa các lớp của cùng một môn học.')

        if lop_moi.hoc_ky != lop_cu.hoc_ky or lop_moi.nam_hoc != lop_cu.nam_hoc:
            raise RegistrationError('Chỉ được chuyển lớp trong cùng học kỳ và năm học.')

        if lop_moi.si_so_hien_tai >= lop_moi.si_so_toi_da:
            raise RegistrationError('Lớp học phần muốn chuyển đến đã đủ sĩ số.')

        kiem_tra_trung_lich_va_mon(sinh_vien, lop_moi, loai_tru_ma_lop_hp=ma_lop_cu)

        # 1. Hủy lớp cũ
        dk_cu.trang_thai = 'Đã hủy'
        dk_cu.save(update_fields=['trang_thai'])
        if lop_cu.si_so_hien_tai > 0:
            lop_cu.si_so_hien_tai -= 1
            lop_cu.save(update_fields=['si_so_hien_tai'])

        # 2. Đăng ký lớp mới (tái kích hoạt nếu từng hủy trước đó)
        dk_moi = DangKyHocPhan.objects.select_for_update().filter(
            sinh_vien=sinh_vien,
            lop_hoc_phan=lop_moi
        ).first()

        if dk_moi:
            dk_moi.trang_thai = 'Đã đăng ký'
            dk_moi.ngay_dang_ky = timezone.now()
            dk_moi.save(update_fields=['trang_thai', 'ngay_dang_ky'])
        else:
            dk_moi = DangKyHocPhan.objects.create(
                sinh_vien=sinh_vien,
                lop_hoc_phan=lop_moi,
                trang_thai='Đã đăng ký'
            )

        lop_moi.si_so_hien_tai += 1
        lop_moi.save(update_fields=['si_so_hien_tai'])

        dong_bo_hoc_phi(sinh_vien, lop_moi.hoc_ky, lop_moi.nam_hoc)
        return dk_moi
