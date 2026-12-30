from functools import wraps
from django.contrib import messages
from django.contrib.auth.decorators import user_passes_test
from django.shortcuts import redirect

from students.models import SinhVien


def admin_required(view_func):
    return user_passes_test(
        lambda user: user.is_authenticated and user.is_staff,
        login_url='login'
    )(view_func)


def role_required(*group_names):
    """Cho phép superuser hoặc tài khoản thuộc một trong các nhóm quyền (Django Group)."""
    def check_role(user):
        if not user.is_authenticated:
            return False
        if user.is_superuser:
            return True
        return user.groups.filter(name__in=group_names).exists()

    return user_passes_test(check_role, login_url='login')


def student_required(view_func):
    """Chỉ cho phép tài khoản đã đăng nhập và có hồ sơ trong bảng SinhVien."""
    @wraps(view_func)
    def _wrapped(request, *args, **kwargs):
        if not request.user.is_authenticated:
            return redirect('login')
        if not SinhVien.objects.filter(ma_sv=request.user.username).exists():
            messages.error(request, 'Tài khoản này không có hồ sơ sinh viên.')
            return redirect('home')
        return view_func(request, *args, **kwargs)

    return _wrapped
