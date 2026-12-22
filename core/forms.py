
from django import forms
from .models import ThongBao


class ThongBaoForm(forms.ModelForm):

    doi_tuong_nhan = forms.ChoiceField(
        choices=[
            ('Sinh viên', 'Sinh viên'),
            ('Tất cả', 'Tất cả'),
        ],
        label='Đối tượng nhận',
        widget=forms.Select(attrs={
            'class': 'form-select'
        })
    )

    trang_thai = forms.ChoiceField(
        choices=[
            ('Đang hiển thị', 'Đang hiển thị'),
            ('Đã ẩn', 'Đã ẩn'),
        ],
        label='Trạng thái',
        widget=forms.Select(attrs={
            'class': 'form-select'
        })
    )

    class Meta:
        model = ThongBao

        fields = [
            'tieu_de',
            'noi_dung',
            'doi_tuong_nhan',
            'trang_thai',
        ]

        labels = {
            'tieu_de': 'Tiêu đề thông báo',
            'noi_dung': 'Nội dung thông báo',
        }

        widgets = {
            'tieu_de': forms.TextInput(attrs={
                'class': 'form-control',
                'placeholder': 'Nhập tiêu đề thông báo'
            }),

            'noi_dung': forms.Textarea(attrs={
                'class': 'form-control',
                'rows': 5,
                'placeholder': 'Nhập nội dung thông báo'
            }),
        }
