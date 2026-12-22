
from django import forms
from .models import MonHoc, LopHocPhan, GiangVien


# =====================================================
# FORM MÔN HỌC
# =====================================================
class MonHocForm(forms.ModelForm):
    class Meta:
        model = MonHoc

        fields = [
            'ma_mon_hoc',
            'ten_mon_hoc',
            'so_tin_chi',
            'mo_ta',
            'trang_thai',
        ]

        labels = {
            'ma_mon_hoc': 'Mã môn học',
            'ten_mon_hoc': 'Tên môn học',
            'so_tin_chi': 'Số tín chỉ',
            'mo_ta': 'Mô tả',
            'trang_thai': 'Trạng thái',
        }

        widgets = {
            'ma_mon_hoc': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập mã môn học'
            }),
            'ten_mon_hoc': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập tên môn học'
            }),
            'so_tin_chi': forms.NumberInput(attrs={
                'class': 'form-control',
                'min': 1,
                'max': 10
            }),
            'mo_ta': forms.Textarea(attrs={
                'class': 'form-control',
                'rows': 3,
                'placeholder': 'Nhập mô tả môn học'
            }),
            'trang_thai': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Ví dụ: Đang hoạt động'
            }),
        }


# =====================================================
# FORM LỚP HỌC PHẦN
# =====================================================
class LopHocPhanForm(forms.ModelForm):
    class Meta:
        model = LopHocPhan

        fields = [
            'ma_lop_hp',
            'mon_hoc',
            'hoc_ky',
            'nam_hoc',
            'giang_vien',
            'lich_hoc',
            'phong_hoc',
            'si_so_toi_da',
            'trang_thai',
        ]

        labels = {
            'ma_lop_hp': 'Mã lớp học phần',
            'mon_hoc': 'Môn học',
            'hoc_ky': 'Học kỳ',
            'nam_hoc': 'Năm học',
            'giang_vien': 'Giảng viên phụ trách',
            'lich_hoc': 'Lịch học',
            'phong_hoc': 'Phòng học',
            'si_so_toi_da': 'Sĩ số tối đa',
            'trang_thai': 'Trạng thái',
        }

        widgets = {
            'ma_lop_hp': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập mã lớp học phần'
            }),
            'mon_hoc': forms.Select(attrs={
                'class': 'form-select'
            }),
            'hoc_ky': forms.Select(attrs={
                'class': 'form-select'
            }),
            'nam_hoc': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Ví dụ: 2026-2027'
            }),
            'giang_vien': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập tên giảng viên'
            }),
            'lich_hoc': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Ví dụ: Thứ 2, tiết 1-3'
            }),
            'phong_hoc': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập phòng học'
            }),
            'si_so_toi_da': forms.NumberInput(attrs={
                'class': 'form-control',
                'min': 1,
                'max': 200
            }),
            'trang_thai': forms.Select(attrs={
                'class': 'form-select'
            }),
        }


# =====================================================
# FORM GIẢNG VIÊN
# =====================================================
class GiangVienForm(forms.ModelForm):
    class Meta:
        model = GiangVien

        fields = [
            'ma_gv',
            'ho_ten',
            'ngay_sinh',
            'gioi_tinh',
            'email',
            'so_dien_thoai',
            'hoc_vi',
            'trang_thai',
        ]

        labels = {
            'ma_gv': 'Mã giảng viên',
            'ho_ten': 'Họ và tên',
            'ngay_sinh': 'Ngày sinh',
            'gioi_tinh': 'Giới tính',
            'email': 'Email',
            'so_dien_thoai': 'Số điện thoại',
            'hoc_vi': 'Học vị',
            'trang_thai': 'Trạng thái',
        }

        widgets = {
            'ma_gv': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Ví dụ: GV11'
            }),
            'ho_ten': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập họ và tên giảng viên'
            }),
            'ngay_sinh': forms.DateInput(attrs={
                'class': 'form-control',
                'type': 'date'
            }),
            'gioi_tinh': forms.Select(
                choices=[
                    ('', '-- Chọn giới tính --'),
                    ('Nam', 'Nam'),
                    ('Nữ', 'Nữ'),
                ],
                attrs={'class': 'form-select'}
            ),
            'email': forms.EmailInput(attrs={
                'class': 'form-control',
                'placeholder': 'example@email.com'
            }),
            'so_dien_thoai': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập số điện thoại'
            }),
            'hoc_vi': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Ví dụ: Thạc sĩ, Tiến sĩ'
            }),
            'trang_thai': forms.Select(
                choices=[
                    ('Đang công tác', 'Đang công tác'),
                    ('Nghỉ việc', 'Nghỉ việc'),
                ],
                attrs={'class': 'form-select'}
            ),
        }
