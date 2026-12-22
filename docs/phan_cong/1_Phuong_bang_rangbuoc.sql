/* FILE 1/5 - PHU TRACH: Phung Hai Phuong: 12 bang, khoa, rang buoc
   Chay theo thu tu 1 -> 5. */
IF DB_ID(N'DangKyHocPhanDB') IS NULL
    CREATE DATABASE DangKyHocPhanDB;
GO

USE DangKyHocPhanDB;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    /* =====================================================
       1. KHOA
       ===================================================== */
    IF OBJECT_ID('dbo.Khoa', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Khoa (
            MaKhoa NVARCHAR(10) PRIMARY KEY,
            TenKhoa NVARCHAR(100) NOT NULL,
            MoTa NVARCHAR(255) NULL
        );
    END;

    /* =====================================================
       2. NGANH
       ===================================================== */
    IF OBJECT_ID('dbo.Nganh', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Nganh (
            MaNganh NVARCHAR(10) PRIMARY KEY,
            TenNganh NVARCHAR(100) NOT NULL,
            MaKhoa NVARCHAR(10) NOT NULL,

            CONSTRAINT FK_Nganh_Khoa
                FOREIGN KEY (MaKhoa)
                REFERENCES dbo.Khoa(MaKhoa)
        );
    END;

    /* =====================================================
       3. LOP HANH CHINH
       ===================================================== */
    IF OBJECT_ID('dbo.LopHanhChinh', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.LopHanhChinh (
            MaLop NVARCHAR(20) PRIMARY KEY,
            TenLop NVARCHAR(100) NOT NULL,
            MaNganh NVARCHAR(10) NOT NULL,
            KhoaHoc NVARCHAR(20) NULL,

            CONSTRAINT FK_LopHanhChinh_Nganh
                FOREIGN KEY (MaNganh)
                REFERENCES dbo.Nganh(MaNganh)
        );
    END;

    /* =====================================================
       4. SINH VIEN
       ===================================================== */
    IF OBJECT_ID('dbo.SinhVien', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.SinhVien (
            MaSV NVARCHAR(20) PRIMARY KEY,
            HoTen NVARCHAR(100) NOT NULL,
            NgaySinh DATE NULL,
            GioiTinh NVARCHAR(10) NOT NULL,
            Email NVARCHAR(254) NULL,
            SoDienThoai NVARCHAR(15) NULL,
            MaLop NVARCHAR(20) NOT NULL,
            TrangThai NVARCHAR(20) NOT NULL,
            NgayTao DATETIME2 NOT NULL
                DEFAULT SYSDATETIME(),

            CONSTRAINT FK_SinhVien_LopHanhChinh
                FOREIGN KEY (MaLop)
                REFERENCES dbo.LopHanhChinh(MaLop),

            CONSTRAINT CK_SinhVien_TrangThai
                CHECK (TrangThai IN (
                    N'DangHoc',
                    N'BaoLuu',
                    N'TotNghiep',
                    N'ThoiHoc'
                ))
        );
    END;

    /* =====================================================
       5. GIANG VIEN
       ===================================================== */
    IF OBJECT_ID('dbo.GiangVien', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.GiangVien (
            MaGV NVARCHAR(20) PRIMARY KEY,
            HoTen NVARCHAR(100) NOT NULL,
            NgaySinh DATE NULL,
            GioiTinh NVARCHAR(10) NULL,
            Email NVARCHAR(254) NULL,
            SoDienThoai NVARCHAR(15) NULL,
            HocVi NVARCHAR(50) NULL,
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Đang công tác'
        );
    END;

    /* =====================================================
       6. MON HOC
       ===================================================== */
    IF OBJECT_ID('dbo.MonHoc', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.MonHoc (
            MaMonHoc NVARCHAR(20) PRIMARY KEY,
            TenMonHoc NVARCHAR(150) NOT NULL,
            SoTinChi SMALLINT NOT NULL,
            MoTa NVARCHAR(500) NULL,
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Đang hoạt động',

            CONSTRAINT CK_MonHoc_SoTinChi
                CHECK (SoTinChi BETWEEN 1 AND 10)
        );
    END;

    /* =====================================================
       7. HOC KY
       ===================================================== */
    IF OBJECT_ID('dbo.HocKy', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.HocKy (
            MaHocKy NVARCHAR(20) PRIMARY KEY,
            HocKy NVARCHAR(10) NOT NULL,
            NamHoc NVARCHAR(9) NOT NULL,
            NgayBatDau DATE NULL,
            NgayKetThuc DATE NULL,
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Chưa bắt đầu',

            CONSTRAINT UQ_HocKy_NamHoc
                UNIQUE (HocKy, NamHoc),

            CONSTRAINT CK_HocKy_HocKy
                CHECK (HocKy IN (N'1', N'2', N'3'))
        );
    END;

    /* =====================================================
       8. LOP HOC PHAN
       ===================================================== */
    IF OBJECT_ID('dbo.LopHocPhan', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.LopHocPhan (
            MaLopHP NVARCHAR(20) PRIMARY KEY,
            MaMonHoc NVARCHAR(20) NOT NULL,
            HocKy NVARCHAR(10) NOT NULL,
            NamHoc NVARCHAR(9) NOT NULL,
            GiangVien NVARCHAR(100) NOT NULL,
            LichHoc NVARCHAR(255) NOT NULL,
            PhongHoc NVARCHAR(30) NOT NULL,
            SiSoToiDa SMALLINT NOT NULL,
            SiSoHienTai SMALLINT NOT NULL DEFAULT 0,
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Đang mở',

            CONSTRAINT FK_LopHocPhan_MonHoc
                FOREIGN KEY (MaMonHoc)
                REFERENCES dbo.MonHoc(MaMonHoc),

            CONSTRAINT CK_LopHocPhan_SiSo
                CHECK (
                    SiSoToiDa BETWEEN 1 AND 200
                    AND SiSoHienTai >= 0
                    AND SiSoHienTai <= SiSoToiDa
                ),

            CONSTRAINT CK_LopHocPhan_TrangThai
                CHECK (TrangThai IN (
                    N'Đang mở',
                    N'Đã đóng',
                    N'Đã kết thúc'
                ))
        );
    END;

    /* =====================================================
       9. DANG KY HOC PHAN
       ===================================================== */
    IF OBJECT_ID('dbo.DangKyHocPhan', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.DangKyHocPhan (
            MaDangKy BIGINT IDENTITY(1,1) PRIMARY KEY,
            MaSV NVARCHAR(20) NOT NULL,
            MaLopHP NVARCHAR(20) NOT NULL,
            NgayDangKy DATETIME2 NOT NULL
                DEFAULT SYSDATETIME(),
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Đã đăng ký',

            CONSTRAINT FK_DangKyHocPhan_SinhVien
                FOREIGN KEY (MaSV)
                REFERENCES dbo.SinhVien(MaSV),

            CONSTRAINT FK_DangKyHocPhan_LopHocPhan
                FOREIGN KEY (MaLopHP)
                REFERENCES dbo.LopHocPhan(MaLopHP),

            CONSTRAINT unique_sinhvien_lophocphan
                UNIQUE (MaSV, MaLopHP),

            CONSTRAINT CK_DangKyHocPhan_TrangThai
                CHECK (TrangThai IN (
                    N'Đã đăng ký',
                    N'Đã hủy'
                ))
        );
    END;

    /* =====================================================
       10. KET QUA HOC TAP
       ===================================================== */
    IF OBJECT_ID('dbo.KetQuaHocTap', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.KetQuaHocTap (
            MaKetQua BIGINT IDENTITY(1,1) PRIMARY KEY,
            MaSV NVARCHAR(20) NOT NULL,
            MaLopHP NVARCHAR(20) NOT NULL,
            DiemChuyenCan DECIMAL(4,2) NULL,
            DiemGiuaKy DECIMAL(4,2) NULL,
            DiemCuoiKy DECIMAL(4,2) NULL,
            DiemTongKet DECIMAL(4,2) NULL,
            KetQua NVARCHAR(30) NULL,

            CONSTRAINT FK_KetQuaHocTap_SinhVien
                FOREIGN KEY (MaSV)
                REFERENCES dbo.SinhVien(MaSV),

            CONSTRAINT FK_KetQuaHocTap_LopHocPhan
                FOREIGN KEY (MaLopHP)
                REFERENCES dbo.LopHocPhan(MaLopHP),

            CONSTRAINT UQ_KetQuaHocTap_SV_LHP
                UNIQUE (MaSV, MaLopHP),

            CONSTRAINT CK_KetQuaHocTap_Diem
                CHECK (
                    (DiemChuyenCan IS NULL OR DiemChuyenCan BETWEEN 0 AND 10)
                    AND (DiemGiuaKy IS NULL OR DiemGiuaKy BETWEEN 0 AND 10)
                    AND (DiemCuoiKy IS NULL OR DiemCuoiKy BETWEEN 0 AND 10)
                    AND (DiemTongKet IS NULL OR DiemTongKet BETWEEN 0 AND 10)
                )
        );
    END;

    /* =====================================================
       11. HOC PHI
       ===================================================== */
    IF OBJECT_ID('dbo.HocPhi', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.HocPhi (
            MaHocPhi BIGINT IDENTITY(1,1) PRIMARY KEY,
            MaSV NVARCHAR(20) NOT NULL,
            MaHocKy NVARCHAR(20) NOT NULL,
            TongTinChi SMALLINT NOT NULL,
            DonGiaTinChi DECIMAL(18,2) NOT NULL,
            TongTien DECIMAL(18,2) NOT NULL,
            SoTienDaDong DECIMAL(18,2) NOT NULL DEFAULT 0,
            SoTienConNo AS (TongTien - SoTienDaDong),
            NgayLap DATE NOT NULL DEFAULT CONVERT(DATE, GETDATE()),
            HanDong DATE NULL,
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Chưa thanh toán',

            CONSTRAINT FK_HocPhi_SinhVien
                FOREIGN KEY (MaSV)
                REFERENCES dbo.SinhVien(MaSV),

            CONSTRAINT FK_HocPhi_HocKy
                FOREIGN KEY (MaHocKy)
                REFERENCES dbo.HocKy(MaHocKy),

            CONSTRAINT CK_HocPhi_Tien
                CHECK (
                    TongTinChi >= 0
                    AND DonGiaTinChi >= 0
                    AND TongTien >= 0
                    AND SoTienDaDong >= 0
                    AND SoTienDaDong <= TongTien
                )
        );
    END;

    /* =====================================================
       12. THONG BAO
       ===================================================== */
    IF OBJECT_ID('dbo.ThongBao', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.ThongBao (
            MaThongBao BIGINT IDENTITY(1,1) PRIMARY KEY,
            TieuDe NVARCHAR(200) NOT NULL,
            NoiDung NVARCHAR(MAX) NOT NULL,
            NgayTao DATETIME2 NOT NULL
                DEFAULT SYSDATETIME(),
            NguoiTao NVARCHAR(100) NULL,
            DoiTuongNhan NVARCHAR(50) NOT NULL
                DEFAULT N'Tất cả',
            TrangThai NVARCHAR(30) NOT NULL
                DEFAULT N'Đang hiển thị'
        );
    END;
    PRINT N'Đã tạo 12 bảng.';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* KIỂM TRA DANH SÁCH 12 BẢNG */
SELECT TABLE_NAME AS TenBang
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
AND TABLE_NAME IN (
    'Khoa', 'Nganh', 'LopHanhChinh', 'SinhVien',
    'GiangVien', 'MonHoc', 'HocKy', 'LopHocPhan',
    'DangKyHocPhan', 'KetQuaHocTap', 'HocPhi', 'ThongBao'
)
ORDER BY TABLE_NAME;
GO

-- A1. Ket qua hoc tap chi duoc ton tai cho cap (MaSV, MaLopHP) da dang ky
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys
               WHERE name = 'FK_KetQuaHocTap_DangKyHocPhan')
BEGIN
    ALTER TABLE dbo.KetQuaHocTap
    ADD CONSTRAINT FK_KetQuaHocTap_DangKyHocPhan
        FOREIGN KEY (MaSV, MaLopHP)
        REFERENCES dbo.DangKyHocPhan (MaSV, MaLopHP);
END;
GO

-- A2. Moi sinh vien chi co mot khoan hoc phi moi hoc ky
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints
               WHERE name = 'UQ_HocPhi_SV_HocKy')
BEGIN
    ALTER TABLE dbo.HocPhi
    ADD CONSTRAINT UQ_HocPhi_SV_HocKy UNIQUE (MaSV, MaHocKy);
END;
GO

-- A2b. Lop hoc phan phai thuoc mot hoc ky co that
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_LopHocPhan_HocKy')
    ALTER TABLE dbo.LopHocPhan
    ADD CONSTRAINT FK_LopHocPhan_HocKy
        FOREIGN KEY (HocKy, NamHoc) REFERENCES dbo.HocKy (HocKy, NamHoc);
GO
