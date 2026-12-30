/* FILE 5/5 - PHU TRACH: Le Hong Son: dang ky, huy, phan quyen, kiem thu
   Chay theo thu tu 1 -> 5. */
USE DangKyHocPhanDB;
GO

/* =====================================================================
   D. STORED PROCEDURE
   ===================================================================== */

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

/* =====================================================================
   G. PHAN QUYEN THEO VAI TRO (role trong database)
   Gan nguoi dung vao role bang: ALTER ROLE role_SinhVien ADD MEMBER <user>;
   ===================================================================== */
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
   I. KICH BAN KIEM THU (moi test nam trong transaction va tu ROLLBACK)
   ===================================================================== */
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
