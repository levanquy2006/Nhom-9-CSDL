
from students.models import SinhVien


def thong_tin_nguoi_dung(request):
    if not request.user.is_authenticated:
        return {}

    user = request.user

    # Nếu là Admin
    if user.is_staff:
        ho_ten = user.get_full_name() or user.username
        vai_tro = 'ADMIN'

    # Nếu là Sinh viên
    else:
        sinh_vien = SinhVien.objects.filter(
            ma_sv=user.username
        ).first()

        ho_ten = sinh_vien.ho_ten if sinh_vien else user.username
        vai_tro = 'SINH VIÊN'

    return {
        'ten_hien_thi': ho_ten,
        'vai_tro_hien_thi': vai_tro,
    }
