from django import forms
from .models import Khoa, Nganh, LopHanhChinh, SinhVien


# CSS chung cho cac o nhap lieu
def style_form_fields(form):
    for field in form.fields.values():
        if isinstance(field.widget, forms.Select):
            field.widget.attrs.update({
                'class': 'form-select'
            })
        else:
            field.widget.attrs.update({
                'class': 'form-control'
            })


# =====================================
# FORM QUAN LY KHOA
# =====================================
class KhoaForm(forms.ModelForm):

    class Meta:
        model = Khoa
        fields = ['ma_khoa', 'ten_khoa', 'mo_ta']

        labels = {
            'ma_khoa': 'Mã khoa',
            'ten_khoa': 'Tên khoa',
            'mo_ta': 'Mô tả',
        }

        widgets = {
            'ma_khoa': forms.TextInput(attrs={
                'placeholder': 'Nhập mã khoa'
            }),
            'ten_khoa': forms.TextInput(attrs={
                'placeholder': 'Nhập tên khoa'
            }),
            'mo_ta': forms.Textarea(attrs={
                'rows': 3,
                'placeholder': 'Nhập mô tả'
            }),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        style_form_fields(self)


# =====================================
# FORM QUAN LY NGANH
# =====================================
class NganhForm(forms.ModelForm):

    class Meta:
        model = Nganh
        fields = ['ma_nganh', 'ten_nganh', 'ma_khoa']

        labels = {
            'ma_nganh': 'Mã ngành',
            'ten_nganh': 'Tên ngành',
            'ma_khoa': 'Khoa',
        }

        widgets = {
            'ma_nganh': forms.TextInput(attrs={
                'placeholder': 'Nhập mã ngành'
            }),
            'ten_nganh': forms.TextInput(attrs={
                'placeholder': 'Nhập tên ngành'
            }),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        style_form_fields(self)
        self.fields['ma_khoa'].empty_label = '-- Chọn khoa --'


# =====================================
# FORM QUAN LY LOP HANH CHINH
# =====================================
class LopHanhChinhForm(forms.ModelForm):

    class Meta:
        model = LopHanhChinh
        fields = ['ma_lop', 'ten_lop', 'ma_nganh', 'khoa_hoc']

        labels = {
            'ma_lop': 'Mã lớp',
            'ten_lop': 'Tên lớp',
            'ma_nganh': 'Ngành',
            'khoa_hoc': 'Khóa học',
        }

        widgets = {
            'ma_lop': forms.TextInput(attrs={
                'placeholder': 'Nhập mã lớp'
            }),
            'ten_lop': forms.TextInput(attrs={
                'placeholder': 'Nhập tên lớp'
            }),
            'khoa_hoc': forms.TextInput(attrs={
                'placeholder': 'Ví dụ: K66'
            }),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        style_form_fields(self)
        self.fields['ma_nganh'].empty_label = '-- Chọn ngành --'


class SinhVienForm(forms.ModelForm):
    class Meta:
        model = SinhVien
        fields = [
            'ma_sv',
            'ho_ten',
            'ngay_sinh',
            'gioi_tinh',
            'email',
            'so_dien_thoai',
            'ma_lop',
            'trang_thai',
        ]

        labels = {
            'ma_sv': 'Mã sinh viên',
            'ho_ten': 'Họ và tên',
            'ngay_sinh': 'Ngày sinh',
            'gioi_tinh': 'Giới tính',
            'email': 'Email',
            'so_dien_thoai': 'Số điện thoại',
            'ma_lop': 'Lớp hành chính',
            'trang_thai': 'Trạng thái',
        }

        widgets = {
            'ma_sv': forms.TextInput(attrs={
                'placeholder': 'Nhập mã sinh viên'
            }),
            'ho_ten': forms.TextInput(attrs={
                'placeholder': 'Nhập họ và tên'
            }),
            'ngay_sinh': forms.DateInput(attrs={
                'type': 'date'
            }),
            'gioi_tinh': forms.Select(choices=[
                ('Nam', 'Nam'),
                ('Nữ', 'Nữ'),
                ('Khác', 'Khác'),
            ]),
            'email': forms.EmailInput(attrs={
                'placeholder': 'Nhập email'
            }),
            'so_dien_thoai': forms.TextInput(attrs={
                'placeholder': 'Nhập số điện thoại'
            }),
            'ma_lop': forms.Select(),
            'trang_thai': forms.Select(choices=[
                ('DangHoc', 'Đang học'),
                ('BaoLuu', 'Bảo lưu'),
                ('TotNghiep', 'Đã tốt nghiệp'),
                ('ThoiHoc', 'Đã thôi học'),
            ]),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields['ma_lop'].queryset = LopHanhChinh.objects.all()
        self.fields['ma_lop'].empty_label = '-- Chọn lớp hành chính --'
        style_form_fields(self)
