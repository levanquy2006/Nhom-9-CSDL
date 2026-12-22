/* =====================================================================
   DANG KY HOC PHAN - SCRIPT HOAN CHINH (chay mot lan tu tren xuong)
   PHAN 1: tao database, 12 bang, du lieu mau        (TV1: bang, TV2: du lieu)
   PHAN 2: rang buoc, function, view, procedure, trigger, phan quyen, kiem thu
   Yeu cau SQL Server 2016 SP1 tro len.
   ===================================================================== */
IF DB_ID(N'DangKyHocPhanDB') IS NULL
    CREATE DATABASE DangKyHocPhanDB;
GO
USE DangKyHocPhanDB;
GO

/* ############################ PHAN 1 ############################ */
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

    /* =====================================================
       DU LIEU
       ===================================================== */

    /* 1. KHOA */
    INSERT INTO dbo.Khoa (MaKhoa, TenKhoa, MoTa)
    SELECT v.MaKhoa, v.TenKhoa, v.MoTa
    FROM (VALUES
        (N'K01', N'Công nghệ thông tin', N'Đào tạo công nghệ thông tin'),
        (N'K02', N'Cơ khí', N'Đào tạo cơ khí'),
        (N'K03', N'Điện - Điện tử', N'Đào tạo điện điện tử'),
        (N'K04', N'Kinh tế vận tải', N'Đào tạo kinh tế'),
        (N'K05', N'Công trình', N'Đào tạo công trình'),
        (N'K06', N'Vận tải', N'Đào tạo vận tải'),
        (N'K07', N'Quản trị kinh doanh', N'Đào tạo quản trị'),
        (N'K08', N'Ngoại ngữ', N'Đào tạo ngoại ngữ'),
        (N'K09', N'Luật', N'Đào tạo luật'),
        (N'K10', N'Khoa học cơ bản', N'Đào tạo khoa học cơ bản')
    ) AS v(MaKhoa, TenKhoa, MoTa)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Khoa k WHERE k.MaKhoa = v.MaKhoa
    );

    /* 2. NGANH */
    INSERT INTO dbo.Nganh (MaNganh, TenNganh, MaKhoa)
    SELECT v.MaNganh, v.TenNganh, v.MaKhoa
    FROM (VALUES
        (N'7480201', N'Công nghệ thông tin', N'K01'),
        (N'N02', N'Công nghệ kỹ thuật cơ khí', N'K02'),
        (N'N03', N'Công nghệ kỹ thuật điện', N'K03'),
        (N'N04', N'Kinh tế vận tải', N'K04'),
        (N'N05', N'Kỹ thuật xây dựng', N'K05'),
        (N'N06', N'Khai thác vận tải', N'K06'),
        (N'N07', N'Quản trị kinh doanh', N'K07'),
        (N'N08', N'Ngôn ngữ Anh', N'K08'),
        (N'N09', N'Luật kinh tế', N'K09'),
        (N'N10', N'Toán ứng dụng', N'K10')
    ) AS v(MaNganh, TenNganh, MaKhoa)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Nganh n WHERE n.MaNganh = v.MaNganh
    );

    /* 3. LOP HANH CHINH */
    INSERT INTO dbo.LopHanhChinh (MaLop, TenLop, MaNganh, KhoaHoc)
    SELECT v.MaLop, v.TenLop, v.MaNganh, v.KhoaHoc
    FROM (VALUES
        (N'75DCHT22', N'75DCHT22', N'7480201', N'2022'),
        (N'L02', N'Lớp cơ khí 02', N'N02', N'2022'),
        (N'L03', N'Lớp điện 03', N'N03', N'2022'),
        (N'L04', N'Lớp kinh tế 04', N'N04', N'2022'),
        (N'L05', N'Lớp xây dựng 05', N'N05', N'2022'),
        (N'L06', N'Lớp vận tải 06', N'N06', N'2022'),
        (N'L07', N'Lớp quản trị 07', N'N07', N'2022'),
        (N'L08', N'Lớp ngoại ngữ 08', N'N08', N'2022'),
        (N'L09', N'Lớp luật 09', N'N09', N'2022'),
        (N'L10', N'Lớp toán 10', N'N10', N'2022')
    ) AS v(MaLop, TenLop, MaNganh, KhoaHoc)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.LopHanhChinh l WHERE l.MaLop = v.MaLop
    );

    /* 4. SINH VIEN */
    INSERT INTO dbo.SinhVien
        (MaSV, HoTen, NgaySinh, GioiTinh, Email,
         SoDienThoai, MaLop, TrangThai)
    SELECT v.MaSV, v.HoTen, v.NgaySinh, v.GioiTinh,
           v.Email, v.SoDienThoai, v.MaLop, N'DangHoc'
    FROM (VALUES
        (N'TESTSV01', N'Nguyễn Văn An', '2004-01-10', N'Nam', N'test01@example.com', N'0900000001', N'75DCHT22'),
        (N'TESTSV02', N'Trần Thị Bình', '2004-02-12', N'Nữ', N'test02@example.com', N'0900000002', N'75DCHT22'),
        (N'TESTSV03', N'Lê Văn Cường', '2004-03-15', N'Nam', N'test03@example.com', N'0900000003', N'75DCHT22'),
        (N'TESTSV04', N'Phạm Thị Dung', '2004-04-18', N'Nữ', N'test04@example.com', N'0900000004', N'75DCHT22'),
        (N'TESTSV05', N'Hoàng Văn Em', '2004-05-20', N'Nam', N'test05@example.com', N'0900000005', N'75DCHT22'),
        (N'TESTSV06', N'Đỗ Thị Hà', '2004-06-22', N'Nữ', N'test06@example.com', N'0900000006', N'75DCHT22'),
        (N'TESTSV07', N'Vũ Văn Hùng', '2004-07-24', N'Nam', N'test07@example.com', N'0900000007', N'75DCHT22'),
        (N'TESTSV08', N'Bùi Thị Lan', '2004-08-26', N'Nữ', N'test08@example.com', N'0900000008', N'75DCHT22'),
        (N'TESTSV09', N'Đặng Văn Minh', '2004-09-28', N'Nam', N'test09@example.com', N'0900000009', N'75DCHT22'),
        (N'TESTSV10', N'Ngô Thị Mai', '2004-10-30', N'Nữ', N'test10@example.com', N'0900000010', N'75DCHT22')
    ) AS v(MaSV, HoTen, NgaySinh, GioiTinh, Email, SoDienThoai, MaLop)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.SinhVien s WHERE s.MaSV = v.MaSV
    );

    /* 5. GIANG VIEN */
    INSERT INTO dbo.GiangVien
        (MaGV, HoTen, GioiTinh, Email, SoDienThoai, HocVi)
    SELECT v.MaGV, v.HoTen, v.GioiTinh, v.Email, v.SoDienThoai, v.HocVi
    FROM (VALUES
        (N'GV01', N'Nguyễn Văn Nam', N'Nam', N'gv01@example.com', N'0910000001', N'Thạc sĩ'),
        (N'GV02', N'Trần Thị Hoa', N'Nữ', N'gv02@example.com', N'0910000002', N'Thạc sĩ'),
        (N'GV03', N'Lê Văn Sơn', N'Nam', N'gv03@example.com', N'0910000003', N'Tiến sĩ'),
        (N'GV04', N'Phạm Thị Hương', N'Nữ', N'gv04@example.com', N'0910000004', N'Thạc sĩ'),
        (N'GV05', N'Hoàng Văn Long', N'Nam', N'gv05@example.com', N'0910000005', N'Tiến sĩ'),
        (N'GV06', N'Đỗ Thị Mai', N'Nữ', N'gv06@example.com', N'0910000006', N'Thạc sĩ'),
        (N'GV07', N'Vũ Văn Hải', N'Nam', N'gv07@example.com', N'0910000007', N'Thạc sĩ'),
        (N'GV08', N'Bùi Thị Thu', N'Nữ', N'gv08@example.com', N'0910000008', N'Tiến sĩ'),
        (N'GV09', N'Đặng Văn Phúc', N'Nam', N'gv09@example.com', N'0910000009', N'Thạc sĩ'),
        (N'GV10', N'Ngô Thị Hạnh', N'Nữ', N'gv10@example.com', N'0910000010', N'Thạc sĩ')
    ) AS v(MaGV, HoTen, GioiTinh, Email, SoDienThoai, HocVi)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.GiangVien g WHERE g.MaGV = v.MaGV
    );

    /* 6. MON HOC */
    INSERT INTO dbo.MonHoc
        (MaMonHoc, TenMonHoc, SoTinChi, MoTa, TrangThai)
    SELECT v.MaMonHoc, v.TenMonHoc, v.SoTinChi, v.MoTa, N'Đang hoạt động'
    FROM (VALUES
        (N'MH01', N'Cơ sở dữ liệu', 3, N'Môn học về cơ sở dữ liệu'),
        (N'MH02', N'Lập trình Python', 3, N'Lập trình Python cơ bản'),
        (N'MH03', N'Lập trình Java', 3, N'Lập trình Java'),
        (N'MH04', N'Cấu trúc dữ liệu và giải thuật', 3, N'Cấu trúc dữ liệu'),
        (N'MH05', N'Mạng máy tính', 3, N'Kiến thức mạng máy tính'),
        (N'MH06', N'Hệ điều hành', 3, N'Nguyên lý hệ điều hành'),
        (N'MH07', N'Phân tích thiết kế hệ thống', 3, N'Phân tích hệ thống'),
        (N'MH08', N'An toàn bảo mật thông tin', 3, N'Bảo mật hệ thống'),
        (N'MH09', N'Lập trình web', 3, N'Phát triển ứng dụng web'),
        (N'MH10', N'Công nghệ phần mềm', 3, N'Quy trình phần mềm')
    ) AS v(MaMonHoc, TenMonHoc, SoTinChi, MoTa)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.MonHoc m WHERE m.MaMonHoc = v.MaMonHoc
    );

    /* 7. HOC KY */
    INSERT INTO dbo.HocKy
        (MaHocKy, HocKy, NamHoc, NgayBatDau, NgayKetThuc, TrangThai)
    SELECT v.MaHocKy, v.HocKy, v.NamHoc,
           v.NgayBatDau, v.NgayKetThuc, v.TrangThai
    FROM (VALUES
        (N'HK1_2022', N'1', N'2022-2023', '2022-09-01', '2023-01-15', N'Đã kết thúc'),
        (N'HK2_2022', N'2', N'2022-2023', '2023-02-01', '2023-06-15', N'Đã kết thúc'),
        (N'HK1_2023', N'1', N'2023-2024', '2023-09-01', '2024-01-15', N'Đã kết thúc'),
        (N'HK2_2023', N'2', N'2023-2024', '2024-02-01', '2024-06-15', N'Đã kết thúc'),
        (N'HK1_2024', N'1', N'2024-2025', '2024-09-01', '2025-01-15', N'Đã kết thúc'),
        (N'HK2_2024', N'2', N'2024-2025', '2025-02-01', '2025-06-15', N'Đã kết thúc'),
        (N'HK1_2025', N'1', N'2025-2026', '2025-09-01', '2026-01-15', N'Đã kết thúc'),
        (N'HK2_2025', N'2', N'2025-2026', '2026-02-01', '2026-06-15', N'Đã kết thúc'),
        (N'HK1_2026', N'1', N'2026-2027', '2026-09-01', '2027-01-15', N'Đang diễn ra'),
        (N'HK2_2026', N'2', N'2026-2027', '2027-02-01', '2027-06-15', N'Chưa bắt đầu')
    ) AS v(MaHocKy, HocKy, NamHoc, NgayBatDau, NgayKetThuc, TrangThai)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.HocKy h WHERE h.MaHocKy = v.MaHocKy
    );

    /* 8. LOP HOC PHAN */
    INSERT INTO dbo.LopHocPhan
        (MaLopHP, MaMonHoc, HocKy, NamHoc, GiangVien,
         LichHoc, PhongHoc, SiSoToiDa, SiSoHienTai, TrangThai)
    SELECT v.MaLopHP, v.MaMonHoc, v.HocKy, v.NamHoc,
           v.GiangVien, v.LichHoc, v.PhongHoc,
           v.SiSoToiDa, 0, N'Đang mở'
    FROM (VALUES
        (N'LHP01', N'MH01', N'1', N'2026-2027', N'Nguyễn Văn Nam', N'Thứ 2 - Tiết 1-3', N'A101', 60),
        (N'LHP02', N'MH02', N'1', N'2026-2027', N'Trần Thị Hoa', N'Thứ 3 - Tiết 1-3', N'A102', 60),
        (N'LHP03', N'MH03', N'1', N'2026-2027', N'Lê Văn Sơn', N'Thứ 4 - Tiết 1-3', N'A103', 60),
        (N'LHP04', N'MH04', N'1', N'2026-2027', N'Phạm Thị Hương', N'Thứ 5 - Tiết 1-3', N'A104', 60),
        (N'LHP05', N'MH05', N'1', N'2026-2027', N'Hoàng Văn Long', N'Thứ 6 - Tiết 1-3', N'A105', 60),
        (N'LHP06', N'MH06', N'1', N'2026-2027', N'Đỗ Thị Mai', N'Thứ 2 - Tiết 4-6', N'B101', 60),
        (N'LHP07', N'MH07', N'1', N'2026-2027', N'Vũ Văn Hải', N'Thứ 3 - Tiết 4-6', N'B102', 60),
        (N'LHP08', N'MH08', N'1', N'2026-2027', N'Bùi Thị Thu', N'Thứ 4 - Tiết 4-6', N'B103', 60),
        (N'LHP09', N'MH09', N'1', N'2026-2027', N'Đặng Văn Phúc', N'Thứ 5 - Tiết 4-6', N'B104', 60),
        (N'LHP10', N'MH10', N'1', N'2026-2027', N'Ngô Thị Hạnh', N'Thứ 6 - Tiết 4-6', N'B105', 60)
    ) AS v(MaLopHP, MaMonHoc, HocKy, NamHoc, GiangVien, LichHoc, PhongHoc, SiSoToiDa)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.LopHocPhan l WHERE l.MaLopHP = v.MaLopHP
    );

    /* 9. DANG KY HOC PHAN */
    INSERT INTO dbo.DangKyHocPhan (MaSV, MaLopHP, TrangThai)
    SELECT v.MaSV, v.MaLopHP, N'Đã đăng ký'
    FROM (VALUES
        (N'TESTSV01', N'LHP01'),
        (N'TESTSV02', N'LHP02'),
        (N'TESTSV03', N'LHP03'),
        (N'TESTSV04', N'LHP04'),
        (N'TESTSV05', N'LHP05'),
        (N'TESTSV06', N'LHP06'),
        (N'TESTSV07', N'LHP07'),
        (N'TESTSV08', N'LHP08'),
        (N'TESTSV09', N'LHP09'),
        (N'TESTSV10', N'LHP10')
    ) AS v(MaSV, MaLopHP)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.DangKyHocPhan d
        WHERE d.MaSV = v.MaSV AND d.MaLopHP = v.MaLopHP
    );

    /* 10. KET QUA HOC TAP */
    INSERT INTO dbo.KetQuaHocTap
        (MaSV, MaLopHP, DiemChuyenCan, DiemGiuaKy,
         DiemCuoiKy, DiemTongKet, KetQua)
    SELECT v.MaSV, v.MaLopHP, v.DiemChuyenCan,
           v.DiemGiuaKy, v.DiemCuoiKy, v.DiemTongKet, v.KetQua
    FROM (VALUES
        (N'TESTSV01', N'LHP01', 9.0, 8.0, 8.5, 8.5, N'Đạt'),
        (N'TESTSV02', N'LHP02', 8.0, 7.5, 8.0, 7.9, N'Đạt'),
        (N'TESTSV03', N'LHP03', 7.0, 7.0, 7.5, 7.2, N'Đạt'),
        (N'TESTSV04', N'LHP04', 9.0, 9.0, 9.5, 9.3, N'Đạt'),
        (N'TESTSV05', N'LHP05', 8.0, 8.0, 8.0, 8.0, N'Đạt'),
        (N'TESTSV06', N'LHP06', 7.0, 6.5, 7.0, 6.9, N'Đạt'),
        (N'TESTSV07', N'LHP07', 8.5, 8.0, 8.5, 8.4, N'Đạt'),
        (N'TESTSV08', N'LHP08', 9.0, 8.5, 9.0, 8.9, N'Đạt'),
        (N'TESTSV09', N'LHP09', 7.5, 7.0, 7.5, 7.4, N'Đạt'),
        (N'TESTSV10', N'LHP10', 8.0, 8.0, 8.5, 8.3, N'Đạt')
    ) AS v(MaSV, MaLopHP, DiemChuyenCan, DiemGiuaKy, DiemCuoiKy, DiemTongKet, KetQua)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.KetQuaHocTap k
        WHERE k.MaSV = v.MaSV AND k.MaLopHP = v.MaLopHP
    );

    /* 11. HOC PHI */
    INSERT INTO dbo.HocPhi
        (MaSV, MaHocKy, TongTinChi, DonGiaTinChi,
         TongTien, SoTienDaDong, HanDong, TrangThai)
    SELECT v.MaSV, v.MaHocKy, v.TongTinChi, v.DonGiaTinChi,
           v.TongTien, v.SoTienDaDong, v.HanDong, v.TrangThai
    FROM (VALUES
        (N'TESTSV01', N'HK1_2026', 15, 500000, 7500000, 7500000, '2026-12-30', N'Đã thanh toán'),
        (N'TESTSV02', N'HK1_2026', 15, 500000, 7500000, 5000000, '2026-12-30', N'Đang thanh toán'),
        (N'TESTSV03', N'HK1_2026', 15, 500000, 7500000, 0, '2026-12-30', N'Chưa thanh toán'),
        (N'TESTSV04', N'HK1_2026', 15, 500000, 7500000, 7500000, '2026-12-30', N'Đã thanh toán'),
        (N'TESTSV05', N'HK1_2026', 15, 500000, 7500000, 3000000, '2026-12-30', N'Đang thanh toán'),
        (N'TESTSV06', N'HK1_2026', 15, 500000, 7500000, 0, '2026-12-30', N'Chưa thanh toán'),
        (N'TESTSV07', N'HK1_2026', 15, 500000, 7500000, 7500000, '2026-12-30', N'Đã thanh toán'),
        (N'TESTSV08', N'HK1_2026', 15, 500000, 7500000, 4000000, '2026-12-30', N'Đang thanh toán'),
        (N'TESTSV09', N'HK1_2026', 15, 500000, 7500000, 0, '2026-12-30', N'Chưa thanh toán'),
        (N'TESTSV10', N'HK1_2026', 15, 500000, 7500000, 7500000, '2026-12-30', N'Đã thanh toán')
    ) AS v(MaSV, MaHocKy, TongTinChi, DonGiaTinChi, TongTien, SoTienDaDong, HanDong, TrangThai)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.HocPhi h
        WHERE h.MaSV = v.MaSV AND h.MaHocKy = v.MaHocKy
    );

    /* 12. THONG BAO */
    INSERT INTO dbo.ThongBao
        (TieuDe, NoiDung, NguoiTao, DoiTuongNhan, TrangThai)
    SELECT v.TieuDe, v.NoiDung, v.NguoiTao, v.DoiTuongNhan, N'Đang hiển thị'
    FROM (VALUES
        (N'Thông báo đăng ký học phần', N'Sinh viên kiểm tra lịch đăng ký học phần.', N'Admin', N'Sinh viên'),
        (N'Thông báo học phí', N'Sinh viên kiểm tra học phí học kỳ.', N'Admin', N'Sinh viên'),
        (N'Lịch học học kỳ mới', N'Lịch học đã được cập nhật.', N'Admin', N'Sinh viên'),
        (N'Thông báo lịch thi', N'Lịch thi sẽ được cập nhật trên hệ thống.', N'Admin', N'Sinh viên'),
        (N'Thông báo điểm', N'Sinh viên kiểm tra kết quả học tập.', N'Admin', N'Sinh viên'),
        (N'Thông báo bảo trì', N'Hệ thống có thể tạm ngừng để bảo trì.', N'Admin', N'Tất cả'),
        (N'Thông báo nghỉ lễ', N'Lịch nghỉ lễ theo thông báo của nhà trường.', N'Admin', N'Tất cả'),
        (N'Thông báo bổ sung học phần', N'Sinh viên theo dõi các lớp học phần bổ sung.', N'Admin', N'Sinh viên'),
        (N'Thông báo cập nhật thông tin', N'Sinh viên kiểm tra và cập nhật thông tin cá nhân.', N'Admin', N'Sinh viên'),
        (N'Thông báo học kỳ', N'Chúc các bạn có học kỳ mới hiệu quả.', N'Admin', N'Tất cả')
    ) AS v(TieuDe, NoiDung, NguoiTao, DoiTuongNhan)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.ThongBao t WHERE t.TieuDe = v.TieuDe
    );

    PRINT N'Đã thêm dữ liệu mẫu thành công.';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT N'Có lỗi xảy ra: ' + ERROR_MESSAGE();
    THROW;
END CATCH;



/* =====================================================
   KIỂM TRA SỐ LƯỢNG BẢN GHI CỦA 12 BẢNG
   ===================================================== */
SELECT N'Khoa' AS TenBang, COUNT(*) AS SoLuong FROM dbo.Khoa
UNION ALL
SELECT N'Nganh', COUNT(*) FROM dbo.Nganh
UNION ALL
SELECT N'LopHanhChinh', COUNT(*) FROM dbo.LopHanhChinh
UNION ALL
SELECT N'SinhVien', COUNT(*) FROM dbo.SinhVien
UNION ALL
SELECT N'GiangVien', COUNT(*) FROM dbo.GiangVien
UNION ALL
SELECT N'MonHoc', COUNT(*) FROM dbo.MonHoc
UNION ALL
SELECT N'HocKy', COUNT(*) FROM dbo.HocKy
UNION ALL
SELECT N'LopHocPhan', COUNT(*) FROM dbo.LopHocPhan
UNION ALL
SELECT N'DangKyHocPhan', COUNT(*) FROM dbo.DangKyHocPhan
UNION ALL
SELECT N'KetQuaHocTap', COUNT(*) FROM dbo.KetQuaHocTap
UNION ALL
SELECT N'HocPhi', COUNT(*) FROM dbo.HocPhi
UNION ALL
SELECT N'ThongBao', COUNT(*) FROM dbo.ThongBao;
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

UPDATE GiangVien
SET NgaySinh = CASE MaGV
    WHEN 'GV01' THEN '1985-03-15'
    WHEN 'GV02' THEN '1988-07-20'
    WHEN 'GV03' THEN '1982-11-05'
    WHEN 'GV04' THEN '1990-01-12'
    WHEN 'GV05' THEN '1987-09-25'
    WHEN 'GV06' THEN '1984-04-18'
    WHEN 'GV07' THEN '1991-06-30'
    WHEN 'GV08' THEN '1986-12-10'
    WHEN 'GV09' THEN '1989-02-22'
    WHEN 'GV10' THEN '1983-08-14'
END
WHERE MaGV IN (
    'GV01', 'GV02', 'GV03', 'GV04', 'GV05',
    'GV06', 'GV07', 'GV08', 'GV09', 'GV10'
);
GO


/* ############################ PHAN 2 ############################ */
/* =====================================================================
   A. RANG BUOC VA INDEX BO SUNG
   ===================================================================== */

-- >>> PHU TRACH: TV1
-- A0. Bang bo sung
-- Tham so he thong: nguoi goi procedure khong tu doi duoc
IF OBJECT_ID('dbo.ThamSoHeThong', 'U') IS NULL
    CREATE TABLE dbo.ThamSoHeThong (
        TenThamSo NVARCHAR(50)  NOT NULL CONSTRAINT PK_ThamSoHeThong PRIMARY KEY,
        GiaTri    DECIMAL(18,2) NOT NULL
    );
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ThamSoHeThong WHERE TenThamSo = N'TinChiToiDa')
    INSERT INTO dbo.ThamSoHeThong VALUES (N'TinChiToiDa', 25);
IF NOT EXISTS (SELECT 1 FROM dbo.ThamSoHeThong WHERE TenThamSo = N'DonGiaTinChi')
    INSERT INTO dbo.ThamSoHeThong VALUES (N'DonGiaTinChi', 500000);
GO

-- Gan lop hoc phan voi bang GiangVien (truoc day chi luu ho ten)
IF COL_LENGTH('dbo.LopHocPhan', 'MaGV') IS NULL
    ALTER TABLE dbo.LopHocPhan ADD MaGV NVARCHAR(20) NULL
        CONSTRAINT FK_LopHocPhan_GiangVien REFERENCES dbo.GiangVien (MaGV);
GO
UPDATE l
SET MaGV = g.MaGV
FROM dbo.LopHocPhan l
JOIN dbo.GiangVien g ON g.HoTen = l.GiangVien
WHERE l.MaGV IS NULL
  AND (SELECT COUNT(*) FROM dbo.GiangVien x WHERE x.HoTen = l.GiangVien) = 1;
GO

-- Anh xa database user -> sinh vien hoac giang vien
IF OBJECT_ID('dbo.NguoiDungDB', 'U') IS NULL
    CREATE TABLE dbo.NguoiDungDB (
        TenUser      SYSNAME       NOT NULL CONSTRAINT PK_NguoiDungDB PRIMARY KEY,
        MaSV         NVARCHAR(20)  NULL
            CONSTRAINT FK_NguoiDungDB_SinhVien REFERENCES dbo.SinhVien (MaSV),
        MaGV         NVARCHAR(20)  NULL
            CONSTRAINT FK_NguoiDungDB_GiangVien REFERENCES dbo.GiangVien (MaGV),
        CONSTRAINT CK_NguoiDungDB_Loai CHECK
            ((MaSV IS NOT NULL AND MaGV IS NULL)
          OR (MaSV IS NULL AND MaGV IS NOT NULL))
    );
GO

-- Lich su tung lan thu hoc phi
IF OBJECT_ID('dbo.NhatKyThanhToan', 'U') IS NULL
    CREATE TABLE dbo.NhatKyThanhToan (
        MaGiaoDich    BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_NhatKyThanhToan PRIMARY KEY,
        MaHocPhi      BIGINT        NOT NULL
            CONSTRAINT FK_NhatKyThanhToan_HocPhi REFERENCES dbo.HocPhi (MaHocPhi),
        SoTien        DECIMAL(18,2) NOT NULL
            CONSTRAINT CK_NhatKyThanhToan_SoTien CHECK (SoTien > 0),
        NgayThanhToan DATETIME2     NOT NULL
            CONSTRAINT DF_NhatKyThanhToan_Ngay DEFAULT SYSDATETIME(),
        NguoiGhiNhan  SYSNAME       NOT NULL
            CONSTRAINT DF_NhatKyThanhToan_Nguoi DEFAULT USER_NAME()
    );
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

-- A3. Index phuc vu truy van thuong gap
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_DangKyHocPhan_MaLopHP'
                 AND object_id = OBJECT_ID('dbo.DangKyHocPhan'))
    CREATE INDEX IX_DangKyHocPhan_MaLopHP
        ON dbo.DangKyHocPhan (MaLopHP) INCLUDE (MaSV, TrangThai);

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_LopHocPhan_HocKy_NamHoc'
                 AND object_id = OBJECT_ID('dbo.LopHocPhan'))
    CREATE INDEX IX_LopHocPhan_HocKy_NamHoc
        ON dbo.LopHocPhan (HocKy, NamHoc) INCLUDE (MaMonHoc, TrangThai);

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_SinhVien_MaLop'
                 AND object_id = OBJECT_ID('dbo.SinhVien'))
    CREATE INDEX IX_SinhVien_MaLop ON dbo.SinhVien (MaLop);

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_HocPhi_MaHocKy'
                 AND object_id = OBJECT_ID('dbo.HocPhi'))
    CREATE INDEX IX_HocPhi_MaHocKy ON dbo.HocPhi (MaHocKy);
GO


/* =====================================================================
   B. FUNCTION
   ===================================================================== */

-- >>> PHU TRACH: TV4
-- B1. Diem tong ket = 10% chuyen can + 30% giua ky + 60% cuoi ky
--     (doi he so tai day neu nhom chot cong thuc khac)
CREATE OR ALTER FUNCTION dbo.fn_TinhDiemTongKet
(
    @DiemChuyenCan DECIMAL(4,2),
    @DiemGiuaKy    DECIMAL(4,2),
    @DiemCuoiKy    DECIMAL(4,2)
)
RETURNS DECIMAL(4,2)
AS
BEGIN
    IF @DiemChuyenCan IS NULL OR @DiemGiuaKy IS NULL OR @DiemCuoiKy IS NULL
        RETURN NULL;

    RETURN CAST(ROUND(@DiemChuyenCan * 0.1
                    + @DiemGiuaKy    * 0.3
                    + @DiemCuoiKy    * 0.6, 2) AS DECIMAL(4,2));
END;
GO

-- B2. Quy doi diem he 10 sang he 4
CREATE OR ALTER FUNCTION dbo.fn_DiemHe4 (@Diem DECIMAL(4,2))
RETURNS DECIMAL(3,1)
AS
BEGIN
    RETURN CASE
        WHEN @Diem IS NULL THEN NULL
        WHEN @Diem >= 8.5  THEN 4.0
        WHEN @Diem >= 8.0  THEN 3.5
        WHEN @Diem >= 7.0  THEN 3.0
        WHEN @Diem >= 6.5  THEN 2.5
        WHEN @Diem >= 5.5  THEN 2.0
        WHEN @Diem >= 5.0  THEN 1.5
        WHEN @Diem >= 4.0  THEN 1.0
        ELSE 0.0
    END;
END;
GO

-- B3. GPA he 4 cua mot sinh vien
--     Mon hoc lai chi tinh lan diem cao nhat. Chua co diem nao thi tra ve NULL.
CREATE OR ALTER FUNCTION dbo.fn_TinhGPA (@MaSV NVARCHAR(20))
RETURNS DECIMAL(4,2)
AS
BEGIN
    DECLARE @GPA DECIMAL(4,2);

    SELECT @GPA = CAST(SUM(x.DiemHe4 * x.SoTinChi)
                       / NULLIF(SUM(x.SoTinChi), 0) AS DECIMAL(4,2))
    FROM (SELECT l.MaMonHoc, m.SoTinChi,
                 MAX(dbo.fn_DiemHe4(k.DiemTongKet)) AS DiemHe4
          FROM dbo.KetQuaHocTap k
          JOIN dbo.LopHocPhan l ON l.MaLopHP = k.MaLopHP
          JOIN dbo.MonHoc m     ON m.MaMonHoc = l.MaMonHoc
          WHERE k.MaSV = @MaSV AND k.DiemTongKet IS NOT NULL
          GROUP BY l.MaMonHoc, m.SoTinChi) AS x;

    RETURN @GPA;
END;
GO


-- >>> PHU TRACH: TV3
-- B4. Hai lich dang "Thu 2 - Tiet 1-3" co trung nhau khong (cung thu, giao tiet)
--     Chuoi khong dung mau thi chi coi la trung khi giong het nhau.
CREATE OR ALTER FUNCTION dbo.fn_TrungLich (@A NVARCHAR(255), @B NVARCHAR(255))
RETURNS BIT
AS
BEGIN
    IF @A = @B RETURN 1;

    DECLARE @Moc NVARCHAR(10) = N' - Tiết ';
    DECLARE @pA INT = CHARINDEX(@Moc, @A), @pB INT = CHARINDEX(@Moc, @B);
    IF @pA = 0 OR @pB = 0 RETURN 0;
    IF LEFT(@A, @pA - 1) <> LEFT(@B, @pB - 1) RETURN 0;

    DECLARE @tA NVARCHAR(255) = SUBSTRING(@A, CHARINDEX(N'Tiết ', @A) + 5, 255);
    DECLARE @tB NVARCHAR(255) = SUBSTRING(@B, CHARINDEX(N'Tiết ', @B) + 5, 255);
    DECLARE @gA INT = CHARINDEX(N'-', @tA), @gB INT = CHARINDEX(N'-', @tB);
    IF @gA = 0 OR @gB = 0 RETURN 0;

    DECLARE @dauA INT  = TRY_CAST(LEFT(@tA, @gA - 1) AS INT),
            @cuoiA INT = TRY_CAST(SUBSTRING(@tA, @gA + 1, 255) AS INT),
            @dauB INT  = TRY_CAST(LEFT(@tB, @gB - 1) AS INT),
            @cuoiB INT = TRY_CAST(SUBSTRING(@tB, @gB + 1, 255) AS INT);

    IF @dauA <= @cuoiB AND @dauB <= @cuoiA RETURN 1;
    RETURN 0;
END;
GO


/* =====================================================================
   C. VIEW
   ===================================================================== */

-- >>> PHU TRACH: TV2
-- C1. Lop hoc phan va so cho con lai (sinh vien xem khi dang ky)
CREATE OR ALTER VIEW dbo.vw_LopHocPhanConCho
AS
SELECT  l.MaLopHP,
        l.MaMonHoc,
        m.TenMonHoc,
        m.SoTinChi,
        l.HocKy,
        l.NamHoc,
        l.GiangVien,
        l.LichHoc,
        l.PhongHoc,
        l.SiSoToiDa,
        l.SiSoHienTai,
        CAST(l.SiSoToiDa - l.SiSoHienTai AS SMALLINT) AS ConLai,
        l.TrangThai
FROM dbo.LopHocPhan l
JOIN dbo.MonHoc m ON m.MaMonHoc = l.MaMonHoc;
GO

-- C2. Bang diem sinh vien (kem diem he 4)
CREATE OR ALTER VIEW dbo.vw_BangDiem
AS
SELECT  s.MaSV,
        s.HoTen,
        l.HocKy,
        l.NamHoc,
        k.MaLopHP,
        m.TenMonHoc,
        m.SoTinChi,
        k.DiemChuyenCan,
        k.DiemGiuaKy,
        k.DiemCuoiKy,
        k.DiemTongKet,
        dbo.fn_DiemHe4(k.DiemTongKet) AS DiemHe4,
        k.KetQua
FROM dbo.KetQuaHocTap k
JOIN dbo.SinhVien s   ON s.MaSV = k.MaSV
JOIN dbo.LopHocPhan l ON l.MaLopHP = k.MaLopHP
JOIN dbo.MonHoc m     ON m.MaMonHoc = l.MaMonHoc;
GO

-- C3. Cong no hoc phi (chi nhung khoan con no)
CREATE OR ALTER VIEW dbo.vw_CongNo
AS
SELECT  h.MaHocPhi,
        h.MaSV,
        s.HoTen,
        h.MaHocKy,
        h.TongTinChi,
        h.TongTien,
        h.SoTienDaDong,
        h.SoTienConNo,
        h.HanDong,
        h.TrangThai
FROM dbo.HocPhi h
JOIN dbo.SinhVien s ON s.MaSV = h.MaSV
WHERE h.SoTienConNo > 0;
GO

-- C4. Danh sach sinh vien da dang ky tung lop hoc phan (giang vien xem)
CREATE OR ALTER VIEW dbo.vw_DanhSachLop
AS
SELECT  d.MaLopHP,
        m.TenMonHoc,
        l.GiangVien,
        l.MaGV,
        d.MaSV,
        s.HoTen,
        s.MaLop,
        d.NgayDangKy
FROM dbo.DangKyHocPhan d
JOIN dbo.SinhVien s   ON s.MaSV = d.MaSV
JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
JOIN dbo.MonHoc m     ON m.MaMonHoc = l.MaMonHoc
WHERE d.TrangThai = N'Đã đăng ký';
GO


-- C5. Sinh vien chi xem du lieu cua chinh minh
CREATE OR ALTER VIEW dbo.vw_BangDiemCuaToi
AS
SELECT v.* FROM dbo.vw_BangDiem v
JOIN dbo.NguoiDungDB n ON n.MaSV = v.MaSV
WHERE n.TenUser = USER_NAME();
GO

CREATE OR ALTER VIEW dbo.vw_CongNoCuaToi
AS
SELECT v.* FROM dbo.vw_CongNo v
JOIN dbo.NguoiDungDB n ON n.MaSV = v.MaSV
WHERE n.TenUser = USER_NAME();
GO

-- C6. Giang vien chi xem cac lop minh day
CREATE OR ALTER VIEW dbo.vw_DanhSachLopCuaToi
AS
SELECT v.* FROM dbo.vw_DanhSachLop v
JOIN dbo.NguoiDungDB n ON n.MaGV = v.MaGV
WHERE n.TenUser = USER_NAME();
GO

CREATE OR ALTER VIEW dbo.vw_BangDiemLopCuaToi
AS
SELECT v.* FROM dbo.vw_BangDiem v
JOIN dbo.LopHocPhan l  ON l.MaLopHP = v.MaLopHP
JOIN dbo.NguoiDungDB n ON n.MaGV = l.MaGV
WHERE n.TenUser = USER_NAME();
GO


-- C7. Thong bao theo doi tuong nhan
CREATE OR ALTER VIEW dbo.vw_ThongBaoSinhVien
AS
SELECT MaThongBao, TieuDe, NoiDung, NgayTao, NguoiTao
FROM dbo.ThongBao
WHERE TrangThai = N'Đang hiển thị' AND DoiTuongNhan IN (N'Sinh viên', N'Tất cả');
GO

CREATE OR ALTER VIEW dbo.vw_ThongBaoGiangVien
AS
SELECT MaThongBao, TieuDe, NoiDung, NgayTao, NguoiTao
FROM dbo.ThongBao
WHERE TrangThai = N'Đang hiển thị' AND DoiTuongNhan IN (N'Giảng viên', N'Tất cả');
GO


/* =====================================================================
   D. STORED PROCEDURE
   ===================================================================== */

-- >>> PHU TRACH: TV3
-- D1. Dang ky hoc phan
--     Kiem tra: sinh vien dang hoc, lop dang mo, hoc ky chua ket thuc,
--     chua dang ky lop nay, chua dang ky lop khac cua cung mon trong hoc ky,
--     con cho, khong trung lich, khong vuot so tin chi toi da.
CREATE OR ALTER PROCEDURE dbo.sp_DangKyHocPhan
    @MaSV        NVARCHAR(20),
    @MaLopHP     NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- sinh vien chi duoc dang ky cho chinh minh
    IF IS_ROLEMEMBER('role_SinhVien') = 1
       AND NOT EXISTS (SELECT 1 FROM dbo.NguoiDungDB
                       WHERE TenUser = USER_NAME() AND MaSV = @MaSV)
        THROW 50021, N'Bạn chỉ được đăng ký cho chính mình.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TinChiToiDa INT =
            (SELECT GiaTri FROM dbo.ThamSoHeThong WHERE TenThamSo = N'TinChiToiDa');

        -- khoa dong sinh vien: hai phien cung luc khong the cung vuot tin chi / trung lich
        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien WITH (UPDLOCK, HOLDLOCK)
                       WHERE MaSV = @MaSV AND TrangThai = N'DangHoc')
            THROW 50001, N'Sinh viên không tồn tại hoặc không ở trạng thái đang học.', 1;

        DECLARE @MaMon NVARCHAR(20), @HocKy NVARCHAR(10), @NamHoc NVARCHAR(9),
                @TrangThai NVARCHAR(30), @SiSoToiDa SMALLINT,
                @SiSoHienTai SMALLINT, @LichHoc NVARCHAR(255);

        -- khoa dong lop de tranh hai nguoi dang ky cung luc vao cho cuoi
        SELECT @MaMon = MaMonHoc, @HocKy = HocKy, @NamHoc = NamHoc,
               @TrangThai = TrangThai, @SiSoToiDa = SiSoToiDa,
               @SiSoHienTai = SiSoHienTai, @LichHoc = LichHoc
        FROM dbo.LopHocPhan WITH (UPDLOCK, HOLDLOCK)
        WHERE MaLopHP = @MaLopHP;

        IF @MaMon IS NULL
            THROW 50002, N'Lớp học phần không tồn tại.', 1;

        IF @TrangThai <> N'Đang mở'
            THROW 50003, N'Lớp học phần không ở trạng thái đang mở.', 1;

        IF EXISTS (SELECT 1 FROM dbo.HocKy
                   WHERE HocKy = @HocKy AND NamHoc = @NamHoc
                     AND TrangThai = N'Đã kết thúc')
            THROW 50004, N'Học kỳ của lớp học phần này đã kết thúc.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.MonHoc
                       WHERE MaMonHoc = @MaMon AND TrangThai = N'Đang hoạt động')
            THROW 50010, N'Môn học đã ngừng hoạt động.', 1;

        IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan
                   WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP
                     AND TrangThai = N'Đã đăng ký')
            THROW 50005, N'Sinh viên đã đăng ký lớp học phần này.', 1;

        IF EXISTS (SELECT 1
                   FROM dbo.DangKyHocPhan d
                   JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
                   WHERE d.MaSV = @MaSV AND d.TrangThai = N'Đã đăng ký'
                     AND l.MaMonHoc = @MaMon
                     AND l.HocKy = @HocKy AND l.NamHoc = @NamHoc)
            THROW 50006, N'Sinh viên đã đăng ký một lớp khác của môn này trong học kỳ.', 1;

        IF @SiSoHienTai >= @SiSoToiDa
            THROW 50007, N'Lớp học phần đã đủ sĩ số.', 1;

        -- trung lich: cung thu va giao tiet
        IF EXISTS (SELECT 1
                   FROM dbo.DangKyHocPhan d
                   JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
                   WHERE d.MaSV = @MaSV AND d.TrangThai = N'Đã đăng ký'
                     AND l.HocKy = @HocKy AND l.NamHoc = @NamHoc
                     AND dbo.fn_TrungLich(l.LichHoc, @LichHoc) = 1)
            THROW 50008, N'Lịch học trùng với một lớp học phần đã đăng ký.', 1;

        DECLARE @TinChiHienTai INT, @TinChiMon INT;

        SELECT @TinChiHienTai = ISNULL(SUM(m.SoTinChi), 0)
        FROM dbo.DangKyHocPhan d
        JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
        JOIN dbo.MonHoc m     ON m.MaMonHoc = l.MaMonHoc
        WHERE d.MaSV = @MaSV AND d.TrangThai = N'Đã đăng ký'
          AND l.HocKy = @HocKy AND l.NamHoc = @NamHoc;

        SELECT @TinChiMon = SoTinChi FROM dbo.MonHoc WHERE MaMonHoc = @MaMon;

        IF @TinChiHienTai + @TinChiMon > @TinChiToiDa
            THROW 50009, N'Vượt quá số tín chỉ tối đa cho phép trong học kỳ.', 1;

        IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan
                   WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP)
            UPDATE dbo.DangKyHocPhan
            SET TrangThai = N'Đã đăng ký', NgayDangKy = SYSDATETIME()
            WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP;      -- dang ky lai sau khi huy
        ELSE
            INSERT INTO dbo.DangKyHocPhan (MaSV, MaLopHP, TrangThai)
            VALUES (@MaSV, @MaLopHP, N'Đã đăng ký');

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- D2. Huy dang ky (khong cho huy khi lop / hoc ky da ket thuc hoac da co diem)
CREATE OR ALTER PROCEDURE dbo.sp_HuyDangKy
    @MaSV    NVARCHAR(20),
    @MaLopHP NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF IS_ROLEMEMBER('role_SinhVien') = 1
       AND NOT EXISTS (SELECT 1 FROM dbo.NguoiDungDB
                       WHERE TenUser = USER_NAME() AND MaSV = @MaSV)
        THROW 50021, N'Bạn chỉ được hủy đăng ký của chính mình.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.DangKyHocPhan WITH (UPDLOCK, HOLDLOCK)
                       WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP
                         AND TrangThai = N'Đã đăng ký')
            THROW 50011, N'Không tìm thấy đăng ký đang hiệu lực để hủy.', 1;

        IF EXISTS (SELECT 1 FROM dbo.LopHocPhan l
                   LEFT JOIN dbo.HocKy h ON h.HocKy = l.HocKy AND h.NamHoc = l.NamHoc
                   WHERE l.MaLopHP = @MaLopHP
                     AND (l.TrangThai = N'Đã kết thúc' OR h.TrangThai = N'Đã kết thúc'))
            THROW 50012, N'Lớp học phần hoặc học kỳ đã kết thúc, không thể hủy đăng ký.', 1;

        IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap
                   WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP
                     AND (DiemChuyenCan IS NOT NULL OR DiemGiuaKy IS NOT NULL
                          OR DiemCuoiKy IS NOT NULL OR DiemTongKet IS NOT NULL))
            THROW 50013, N'Đã có điểm, không thể hủy đăng ký.', 1;

        UPDATE dbo.DangKyHocPhan
        SET TrangThai = N'Đã hủy'
        WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- >>> PHU TRACH: TV4
-- D3. Nhap diem (tu tinh diem tong ket va ket qua Dat / Khong dat)
--     Tham so de trong (NULL) thi giu nguyen diem da nhap truoc do.
CREATE OR ALTER PROCEDURE dbo.sp_NhapDiem
    @MaSV          NVARCHAR(20),
    @MaLopHP       NVARCHAR(20),
    @DiemChuyenCan DECIMAL(4,2) = NULL,
    @DiemGiuaKy    DECIMAL(4,2) = NULL,
    @DiemCuoiKy    DECIMAL(4,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF IS_ROLEMEMBER('role_GiangVien') = 1
       AND NOT EXISTS (SELECT 1 FROM dbo.LopHocPhan l
                       JOIN dbo.NguoiDungDB n ON n.MaGV = l.MaGV
                       WHERE l.MaLopHP = @MaLopHP AND n.TenUser = USER_NAME())
        THROW 50022, N'Bạn chỉ được nhập điểm cho lớp mình giảng dạy.', 1;

    IF @DiemChuyenCan NOT BETWEEN 0 AND 10
       OR @DiemGiuaKy NOT BETWEEN 0 AND 10
       OR @DiemCuoiKy NOT BETWEEN 0 AND 10
        THROW 50023, N'Điểm phải nằm trong khoảng 0 đến 10.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.DangKyHocPhan WITH (UPDLOCK, HOLDLOCK)
                       WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP
                         AND TrangThai = N'Đã đăng ký')
            THROW 50014, N'Sinh viên chưa đăng ký lớp học phần này nên không nhập được điểm.', 1;

        SELECT @DiemChuyenCan = COALESCE(@DiemChuyenCan, DiemChuyenCan),
               @DiemGiuaKy    = COALESCE(@DiemGiuaKy, DiemGiuaKy),
               @DiemCuoiKy    = COALESCE(@DiemCuoiKy, DiemCuoiKy)
        FROM dbo.KetQuaHocTap WITH (UPDLOCK, HOLDLOCK)
        WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP;

        DECLARE @TongKet DECIMAL(4,2) =
            dbo.fn_TinhDiemTongKet(@DiemChuyenCan, @DiemGiuaKy, @DiemCuoiKy);
        DECLARE @KetQua NVARCHAR(30) =
            CASE WHEN @TongKet IS NULL THEN NULL
                 WHEN @TongKet >= 4 THEN N'Đạt'
                 ELSE N'Không đạt' END;

        UPDATE dbo.KetQuaHocTap
        SET DiemChuyenCan = @DiemChuyenCan,
            DiemGiuaKy    = @DiemGiuaKy,
            DiemCuoiKy    = @DiemCuoiKy,
            DiemTongKet   = @TongKet,
            KetQua        = @KetQua
        WHERE MaSV = @MaSV AND MaLopHP = @MaLopHP;

        IF @@ROWCOUNT = 0
            INSERT INTO dbo.KetQuaHocTap
                (MaSV, MaLopHP, DiemChuyenCan, DiemGiuaKy, DiemCuoiKy,
                 DiemTongKet, KetQua)
            VALUES
                (@MaSV, @MaLopHP, @DiemChuyenCan, @DiemGiuaKy, @DiemCuoiKy,
                 @TongKet, @KetQua);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- >>> PHU TRACH: TV5
-- D4. Tinh hoc phi = tong tin chi cac mon da dang ky x don gia
CREATE OR ALTER PROCEDURE dbo.sp_TinhHocPhi
    @MaSV    NVARCHAR(20),
    @MaHocKy NVARCHAR(20),
    @DonGia  DECIMAL(18,2) = NULL   -- NULL: giu don gia cu, chua co thi lay tham so
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @HocKy NVARCHAR(10), @NamHoc NVARCHAR(9);
        SELECT @HocKy = HocKy, @NamHoc = NamHoc
        FROM dbo.HocKy WHERE MaHocKy = @MaHocKy;

        IF @HocKy IS NULL
            THROW 50015, N'Học kỳ không tồn tại.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien WHERE MaSV = @MaSV)
            THROW 50016, N'Sinh viên không tồn tại.', 1;

        DECLARE @TongTinChi INT;
        SELECT @TongTinChi = ISNULL(SUM(m.SoTinChi), 0)
        FROM dbo.DangKyHocPhan d
        JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
        JOIN dbo.MonHoc m     ON m.MaMonHoc = l.MaMonHoc
        WHERE d.MaSV = @MaSV AND d.TrangThai = N'Đã đăng ký'
          AND l.HocKy = @HocKy AND l.NamHoc = @NamHoc;

        IF @DonGia IS NULL
            SELECT @DonGia = DonGiaTinChi FROM dbo.HocPhi WITH (UPDLOCK, HOLDLOCK)
            WHERE MaSV = @MaSV AND MaHocKy = @MaHocKy;

        IF @DonGia IS NULL
            SELECT @DonGia = GiaTri FROM dbo.ThamSoHeThong
            WHERE TenThamSo = N'DonGiaTinChi';

        DECLARE @TongTien DECIMAL(18,2) = @TongTinChi * @DonGia;

        IF EXISTS (SELECT 1 FROM dbo.HocPhi
                   WHERE MaSV = @MaSV AND MaHocKy = @MaHocKy)
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.HocPhi
                       WHERE MaSV = @MaSV AND MaHocKy = @MaHocKy
                         AND SoTienDaDong > @TongTien)
                THROW 50017, N'Số tiền đã đóng lớn hơn học phí tính lại.', 1;

            UPDATE dbo.HocPhi
            SET TongTinChi   = @TongTinChi,
                DonGiaTinChi = @DonGia,
                TongTien     = @TongTien,
                TrangThai    = CASE
                                   WHEN SoTienDaDong >= @TongTien THEN N'Đã thanh toán'
                                   WHEN SoTienDaDong = 0 THEN N'Chưa thanh toán'
                                   ELSE N'Đang thanh toán' END
            WHERE MaSV = @MaSV AND MaHocKy = @MaHocKy;
        END
        ELSE IF @TongTinChi > 0
        BEGIN
            INSERT INTO dbo.HocPhi
                (MaSV, MaHocKy, TongTinChi, DonGiaTinChi, TongTien,
                 SoTienDaDong, HanDong, TrangThai)
            VALUES
                (@MaSV, @MaHocKy, @TongTinChi, @DonGia, @TongTien,
                 0, DATEADD(DAY, 30, CONVERT(DATE, GETDATE())),
                 N'Chưa thanh toán');
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- D5. Ghi nhan thanh toan hoc phi
CREATE OR ALTER PROCEDURE dbo.sp_ThanhToanHocPhi
    @MaHocPhi BIGINT,
    @SoTien   DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @SoTien IS NULL OR @SoTien <= 0
            THROW 50018, N'Số tiền thanh toán phải lớn hơn 0.', 1;

        DECLARE @TongTien DECIMAL(18,2), @DaDong DECIMAL(18,2);
        SELECT @TongTien = TongTien, @DaDong = SoTienDaDong
        FROM dbo.HocPhi WITH (UPDLOCK)
        WHERE MaHocPhi = @MaHocPhi;

        IF @TongTien IS NULL
            THROW 50019, N'Không tìm thấy khoản học phí.', 1;

        IF @DaDong + @SoTien > @TongTien
            THROW 50020, N'Số tiền thanh toán vượt quá số tiền còn nợ.', 1;

        UPDATE dbo.HocPhi
        SET SoTienDaDong = @DaDong + @SoTien,
            TrangThai    = CASE WHEN @DaDong + @SoTien >= @TongTien
                                THEN N'Đã thanh toán'
                                ELSE N'Đang thanh toán' END
        WHERE MaHocPhi = @MaHocPhi;

        INSERT INTO dbo.NhatKyThanhToan (MaHocPhi, SoTien)
        VALUES (@MaHocPhi, @SoTien);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO


-- D6. Tinh hoc phi cho toan bo sinh vien trong mot hoc ky
--     Loi cua mot sinh vien khong lam dung ca dot; danh sach loi duoc tra ve.
CREATE OR ALTER PROCEDURE dbo.sp_TinhHocPhiHocKy
    @MaHocKy NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.HocKy WHERE MaHocKy = @MaHocKy)
        THROW 50015, N'Học kỳ không tồn tại.', 1;

    DECLARE @Loi TABLE (MaSV NVARCHAR(20), ThongBao NVARCHAR(4000));
    DECLARE @MaSV NVARCHAR(20);

    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT d.MaSV
        FROM dbo.DangKyHocPhan d
        JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
        JOIN dbo.HocKy h      ON h.HocKy = l.HocKy AND h.NamHoc = l.NamHoc
        WHERE h.MaHocKy = @MaHocKy AND d.TrangThai = N'Đã đăng ký'
        UNION
        SELECT MaSV FROM dbo.HocPhi WHERE MaHocKy = @MaHocKy;

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaSV;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            EXEC dbo.sp_TinhHocPhi @MaSV = @MaSV, @MaHocKy = @MaHocKy;
        END TRY
        BEGIN CATCH
            INSERT INTO @Loi VALUES (@MaSV, ERROR_MESSAGE());
        END CATCH;
        FETCH NEXT FROM cur INTO @MaSV;
    END;
    CLOSE cur;
    DEALLOCATE cur;

    SELECT MaSV, ThongBao FROM @Loi;
END;
GO


/* =====================================================================
   E. TRIGGER: tu dong cap nhat si so hien tai
   ===================================================================== */
-- >>> PHU TRACH: TV3
CREATE OR ALTER TRIGGER dbo.trg_DangKyHocPhan_SiSo
ON dbo.DangKyHocPhan
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH DanhSach AS (
        SELECT MaLopHP FROM inserted
        UNION
        SELECT MaLopHP FROM deleted
    )
    UPDATE l
    SET SiSoHienTai = (SELECT COUNT(*)
                       FROM dbo.DangKyHocPhan d
                       WHERE d.MaLopHP = l.MaLopHP
                         AND d.TrangThai = N'Đã đăng ký')
    FROM dbo.LopHocPhan l
    JOIN DanhSach ds ON ds.MaLopHP = l.MaLopHP;
    -- Neu vuot SiSoToiDa, CK_LopHocPhan_SiSo se bao loi va huy thao tac.
END;
GO


/* =====================================================================
   F. SUA DU LIEU MAU CHO DUNG NGHIEP VU
   ===================================================================== */

-- >>> PHU TRACH: TV2
-- F1. Si so hien tai = so dang ky dang hieu luc
UPDATE l
SET SiSoHienTai = (SELECT COUNT(*) FROM dbo.DangKyHocPhan d
                   WHERE d.MaLopHP = l.MaLopHP AND d.TrangThai = N'Đã đăng ký')
FROM dbo.LopHocPhan l;
GO

-- F2. Diem tong ket va ket qua tinh lai theo cong thuc 10-30-60
UPDATE dbo.KetQuaHocTap
SET DiemTongKet = dbo.fn_TinhDiemTongKet(DiemChuyenCan, DiemGiuaKy, DiemCuoiKy),
    KetQua      = CASE WHEN dbo.fn_TinhDiemTongKet(DiemChuyenCan, DiemGiuaKy, DiemCuoiKy) >= 4
                       THEN N'Đạt' ELSE N'Không đạt' END
WHERE DiemChuyenCan IS NOT NULL
  AND DiemGiuaKy IS NOT NULL
  AND DiemCuoiKy IS NOT NULL;
GO

-- F3. Hoc phi mau tinh lai tu cac mon thuc te da dang ky
--     CHI CHAY MOT LAN: chay lai se ghi de so tien sinh vien da dong that.
IF NOT EXISTS (SELECT 1 FROM dbo.ThamSoHeThong WHERE TenThamSo = N'DaSuaHocPhiMau')
   AND NOT EXISTS (SELECT 1 FROM dbo.NhatKyThanhToan)
BEGIN
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    ;WITH TinChi AS (
    SELECT d.MaSV, hk.MaHocKy, SUM(m.SoTinChi) AS TC
    FROM dbo.DangKyHocPhan d
    JOIN dbo.LopHocPhan l ON l.MaLopHP = d.MaLopHP
    JOIN dbo.MonHoc m     ON m.MaMonHoc = l.MaMonHoc
    JOIN dbo.HocKy hk     ON hk.HocKy = l.HocKy AND hk.NamHoc = l.NamHoc
    WHERE d.TrangThai = N'Đã đăng ký'
    GROUP BY d.MaSV, hk.MaHocKy
)
UPDATE h
SET TongTinChi   = t.TC,
    TongTien     = t.TC * h.DonGiaTinChi,
    SoTienDaDong = CASE h.TrangThai
                       WHEN N'Đã thanh toán'  THEN t.TC * h.DonGiaTinChi
                       WHEN N'Đang thanh toán' THEN h.DonGiaTinChi    -- da dong 1 tin chi
                       ELSE 0 END
FROM dbo.HocPhi h
JOIN TinChi t ON t.MaSV = h.MaSV AND t.MaHocKy = h.MaHocKy;

    INSERT INTO dbo.ThamSoHeThong VALUES (N'DaSuaHocPhiMau', 1);
    COMMIT TRANSACTION;
END;
GO


/* =====================================================================
   G. PHAN QUYEN THEO VAI TRO (role trong database)
   Gan nguoi dung vao role bang: ALTER ROLE role_SinhVien ADD MEMBER <user>;
   ===================================================================== */
-- >>> PHU TRACH: TV2
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'role_SinhVien' AND type = 'R')
    CREATE ROLE role_SinhVien;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'role_GiangVien' AND type = 'R')
    CREATE ROLE role_GiangVien;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'role_TaiChinh' AND type = 'R')
    CREATE ROLE role_TaiChinh;
GO

-- go quyen rong cua phien ban cu (xem duoc du lieu cua moi nguoi)
REVOKE SELECT ON dbo.vw_BangDiem    FROM role_SinhVien;
REVOKE SELECT ON dbo.vw_BangDiem    FROM role_GiangVien;
REVOKE SELECT ON dbo.vw_DanhSachLop FROM role_GiangVien;

GRANT EXECUTE ON dbo.sp_DangKyHocPhan    TO role_SinhVien;
GRANT EXECUTE ON dbo.sp_HuyDangKy        TO role_SinhVien;
GRANT SELECT  ON dbo.vw_LopHocPhanConCho TO role_SinhVien;
GRANT SELECT  ON dbo.vw_BangDiemCuaToi   TO role_SinhVien;
GRANT SELECT  ON dbo.vw_CongNoCuaToi     TO role_SinhVien;

GRANT SELECT  ON dbo.vw_ThongBaoSinhVien  TO role_SinhVien;
GRANT SELECT  ON dbo.vw_ThongBaoGiangVien TO role_GiangVien;
GRANT EXECUTE ON dbo.sp_NhapDiem          TO role_GiangVien;
GRANT SELECT  ON dbo.vw_DanhSachLopCuaToi TO role_GiangVien;
GRANT SELECT  ON dbo.vw_BangDiemLopCuaToi TO role_GiangVien;

GRANT EXECUTE ON dbo.sp_TinhHocPhi      TO role_TaiChinh;
GRANT EXECUTE ON dbo.sp_TinhHocPhiHocKy TO role_TaiChinh;
GRANT EXECUTE ON dbo.sp_ThanhToanHocPhi TO role_TaiChinh;
GRANT SELECT  ON dbo.vw_CongNo          TO role_TaiChinh;
GRANT SELECT  ON dbo.NhatKyThanhToan    TO role_TaiChinh;
GO

/* Vi du tao tai khoan (bo comment va doi mat khau khi can demo):
   CREATE LOGIN sv_demo WITH PASSWORD = 'MatKhau@12345';
   CREATE USER  sv_demo FOR LOGIN sv_demo;
   ALTER ROLE role_SinhVien ADD MEMBER sv_demo;
   INSERT INTO dbo.NguoiDungDB (TenUser, MaSV) VALUES (N'sv_demo', N'TESTSV01');

   -- Giang vien (lop moi phai gan LopHocPhan.MaGV thi giang vien moi thay):
   -- INSERT INTO dbo.NguoiDungDB (TenUser, MaGV) VALUES (N'gv_demo', N'GV01');
*/


/* =====================================================================
   H. SAO LUU VA PHUC HOI (doi duong dan cho dung may, roi bo comment)
   ===================================================================== */
-- >>> PHU TRACH: TV5
/*
BACKUP DATABASE DangKyHocPhanDB
TO DISK = N'C:\Backup\DangKyHocPhanDB.bak'
WITH INIT, NAME = N'Full backup DangKyHocPhanDB';

-- Phuc hoi (chay khi can):
-- USE master;
-- RESTORE DATABASE DangKyHocPhanDB
-- FROM DISK = N'C:\Backup\DangKyHocPhanDB.bak'
-- WITH REPLACE;
*/


/* =====================================================================
   I. KICH BAN KIEM THU (moi test nam trong transaction va tu ROLLBACK)
   ===================================================================== */
-- >>> PHU TRACH: TV3 (test 1-3), TV4 (test 4-5), TV5 (test 6), TV2 (test 7)
PRINT N'===== TEST 1: dang ky thanh cong va tu cap nhat si so =====';
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_DangKyHocPhan @MaSV = N'TESTSV01', @MaLopHP = N'LHP02';
    SELECT MaLopHP, SiSoToiDa, SiSoHienTai FROM dbo.LopHocPhan WHERE MaLopHP = N'LHP02';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'LOI KHONG MONG DOI: ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'===== TEST 2: dang ky trung lop (phai bao loi) =====';
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_DangKyHocPhan @MaSV = N'TESTSV01', @MaLopHP = N'LHP01';
    PRINT N'SAI: dang ky trung ma khong bao loi';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CASE WHEN ERROR_NUMBER() IN (50003, 50004, 50005) THEN N'DUNG: ' ELSE N'SAI, loi khac: ' END
          + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'===== TEST 3: vuot si so (phai bao loi) =====';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.LopHocPhan SET SiSoToiDa = SiSoHienTai WHERE MaLopHP = N'LHP10';
    EXEC dbo.sp_DangKyHocPhan @MaSV = N'TESTSV01', @MaLopHP = N'LHP10';
    PRINT N'SAI: vuot si so ma khong bao loi';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CASE WHEN ERROR_NUMBER() = 50007 THEN N'DUNG: ' ELSE N'SAI, loi khac: ' END
          + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'===== TEST 4: huy dang ky khi da co diem (phai bao loi) =====';
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_HuyDangKy @MaSV = N'TESTSV01', @MaLopHP = N'LHP01';
    PRINT N'SAI: huy duoc du da co diem';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CASE WHEN ERROR_NUMBER() IN (50012, 50013) THEN N'DUNG: ' ELSE N'SAI, loi khac: ' END
          + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'===== TEST 5: nhap diem cho sinh vien chua dang ky (phai bao loi) =====';
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_NhapDiem @MaSV = N'TESTSV01', @MaLopHP = N'LHP05',
         @DiemChuyenCan = 8, @DiemGiuaKy = 8, @DiemCuoiKy = 8;
    PRINT N'SAI: nhap duoc diem khi chua dang ky';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CASE WHEN ERROR_NUMBER() = 50014 THEN N'DUNG: ' ELSE N'SAI, loi khac: ' END
          + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'===== TEST 6: tinh hoc phi va thanh toan =====';
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_DangKyHocPhan @MaSV = N'TESTSV03', @MaLopHP = N'LHP05';
    EXEC dbo.sp_TinhHocPhi @MaSV = N'TESTSV03', @MaHocKy = N'HK1_2026';
    SELECT MaHocPhi, MaSV, TongTinChi, TongTien, SoTienDaDong, SoTienConNo, TrangThai
    FROM dbo.HocPhi WHERE MaSV = N'TESTSV03' AND MaHocKy = N'HK1_2026';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'LOI KHONG MONG DOI: ' + ERROR_MESSAGE();
END CATCH;
GO


PRINT N'===== TEST 7: sinh vien dang ky ho nguoi khac (phai bao loi) =====';
CREATE USER test_sv_tam WITHOUT LOGIN;
ALTER ROLE role_SinhVien ADD MEMBER test_sv_tam;
GO
BEGIN TRY
    EXECUTE AS USER = 'test_sv_tam';
    EXEC dbo.sp_DangKyHocPhan @MaSV = N'TESTSV01', @MaLopHP = N'LHP02';
    PRINT N'SAI: dang ky ho duoc';
    REVERT;
END TRY
BEGIN CATCH
    REVERT;
    PRINT CASE WHEN ERROR_NUMBER() = 50021 THEN N'DUNG: ' ELSE N'SAI, loi khac: ' END
          + ERROR_MESSAGE();
END CATCH;
GO
DROP USER test_sv_tam;
GO


/* =====================================================================
   KIEM TRA NHANH SAU KHI CHAY
   ===================================================================== */
-- Si so khop so dang ky (cot Lech phai bang 0 o moi dong)
SELECT l.MaLopHP, l.SiSoHienTai,
       (SELECT COUNT(*) FROM dbo.DangKyHocPhan d
        WHERE d.MaLopHP = l.MaLopHP AND d.TrangThai = N'Đã đăng ký') AS SoDangKy,
       l.SiSoHienTai - (SELECT COUNT(*) FROM dbo.DangKyHocPhan d
        WHERE d.MaLopHP = l.MaLopHP AND d.TrangThai = N'Đã đăng ký') AS Lech
FROM dbo.LopHocPhan l;

-- GPA va bang diem
SELECT MaSV, HoTen, dbo.fn_TinhGPA(MaSV) AS GPA FROM dbo.SinhVien;
SELECT TOP 10 * FROM dbo.vw_BangDiem ORDER BY MaSV;

-- Cong no
SELECT * FROM dbo.vw_CongNo;
GO