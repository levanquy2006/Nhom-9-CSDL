
from django import forms
from .models import KetQuaHocTap, HocPhi


class KetQuaHocTapForm(forms.ModelForm):

    class Meta:
        model = KetQuaHocTap

        fields = [
            'diem_chuyen_can',
            'diem_giua_ky',
            'diem_cuoi_ky',
        ]

        labels = {
            'diem_chuyen_can': 'Điểm chuyên cần',
            'diem_giua_ky': 'Điểm giữa kỳ',
            'diem_cuoi_ky': 'Điểm cuối kỳ',
        }

        widgets = {
            'diem_chuyen_can': forms.NumberInput(attrs={
                'class': 'form-control',
                'min': '0',
                'max': '10',
                'step': '0.01',
            }),

            'diem_giua_ky': forms.NumberInput(attrs={
                'class': 'form-control',
                'min': '0',
                'max': '10',
                'step': '0.01',
            }),

            'diem_cuoi_ky': forms.NumberInput(attrs={
                'class': 'form-control',
                'min': '0',
                'max': '10',
                'step': '0.01',
            }),
        }

    def clean(self):
        cleaned_data = super().clean()

        cac_truong_diem = [
            'diem_chuyen_can',
            'diem_giua_ky',
            'diem_cuoi_ky',
        ]

        for truong in cac_truong_diem:
            diem = cleaned_data.get(truong)

            if diem is not None and not (0 <= diem <= 10):
                self.add_error(
                    truong,
                    'Điểm phải nằm trong khoảng từ 0 đến 10.'
                )

        return cleaned_data

class HocPhiForm(forms.ModelForm):

    class Meta:
        model = HocPhi

        fields = ['so_tien_da_dong']

        labels = {
            'so_tien_da_dong': 'Số tiền đã đóng (VNĐ)',
        }

        widgets = {
            'so_tien_da_dong': forms.NumberInput(attrs={
                'class': 'form-control',
                'min': '0',
                'step': '1000',
                'placeholder': 'Nhập số tiền đã đóng'
            }),
        }

    def clean_so_tien_da_dong(self):
        so_tien = self.cleaned_data.get('so_tien_da_dong')

        if so_tien is not None:
            if so_tien < 0:
                raise forms.ValidationError(
                    'Số tiền đã đóng không được nhỏ hơn 0.'
                )

            if so_tien > self.instance.tong_tien:
                raise forms.ValidationError(
                    'Số tiền đã đóng không được vượt quá tổng học phí.'
                )

        return so_tien
