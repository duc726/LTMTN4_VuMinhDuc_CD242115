USE QLSinhVienCNTT;
GO


CREATE OR ALTER FUNCTION dbo.fn_TinhGPA_SinhVien
(
    @MaSV VARCHAR(10)
)
RETURNS FLOAT
AS
BEGIN
    DECLARE @GPA FLOAT;

    SELECT @GPA = SUM(
        ((D.DiemGiuaKyLT + D.DiemGiuakyTH + D.DiemCuoiKiLT + D.DiemCuoiKiTH) / 4.0) * MH.SoTinChi
    ) * 1.0 / NULLIF(SUM(MH.SoTinChi), 0)
    FROM Diem D
    JOIN MonHoc MH ON D.MaMH = MH.MaMH
    WHERE D.MaSV = @MaSV;

    RETURN ROUND(ISNULL(@GPA, 0), 2);
END;
GO


CREATE OR ALTER FUNCTION dbo.fn_DemSoMonDaHoc
(
    @MaSV VARCHAR(10)
)
RETURNS INT
AS
BEGIN
    DECLARE @SoMon INT;

    SELECT @SoMon = COUNT(*)
    FROM Diem
    WHERE MaSV = @MaSV;

    RETURN ISNULL(@SoMon, 0);
END;
GO


CREATE OR ALTER PROCEDURE sp_NhapHoacCapNhatDiem
    @MaSV VARCHAR(10),
    @MaMH VARCHAR(10),
    @DiemGiuaKyLT FLOAT,
    @DiemGiuakyTH FLOAT,
    @DiemCuoiKiLT FLOAT,
    @DiemCuoiKiTH FLOAT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE MaSV = @MaSV)
    BEGIN
        RAISERROR(N'Mã sinh viên không tồn tại.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM MonHoc WHERE MaMH = @MaMH)
    BEGIN
        RAISERROR(N'Mã môn học không tồn tại.', 16, 1);
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Diem WHERE MaSV = @MaSV AND MaMH = @MaMH)
    BEGIN
        UPDATE Diem
        SET DiemGiuaKyLT = @DiemGiuaKyLT,
            DiemGiuakyTH = @DiemGiuakyTH,
            DiemCuoiKiLT = @DiemCuoiKiLT,
            DiemCuoiKiTH = @DiemCuoiKiTH
        WHERE MaSV = @MaSV AND MaMH = @MaMH;
    END
    ELSE
    BEGIN
        INSERT INTO Diem (MaSV, MaMH, DiemGiuaKyLT, DiemGiuakyTH, DiemCuoiKiLT, DiemCuoiKiTH)
        VALUES (@MaSV, @MaMH, @DiemGiuaKyLT, @DiemGiuakyTH, @DiemCuoiKiLT, @DiemCuoiKiTH);
    END
END;
GO


CREATE OR ALTER PROCEDURE sp_LayBangDiemTheoLop
    @MaLop VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        SV.MaSV,
        SV.HoTen,
        L.TenLop,
        dbo.fn_DemSoMonDaHoc(SV.MaSV) AS SoMonDaHoc,
        dbo.fn_TinhGPA_SinhVien(SV.MaSV) AS GPA,
        dbo.fn_XepLoai(dbo.fn_TinhGPA_SinhVien(SV.MaSV)) AS XepLoai
    FROM SinhVien SV
    JOIN Lop L ON SV.MaLop = L.MaLop
    WHERE SV.MaLop = @MaLop
    ORDER BY GPA DESC, SV.HoTen ASC;
END;
GO


CREATE OR ALTER VIEW vw_TongHopKetQuaHocTap
AS
SELECT
    SV.MaSV,
    SV.HoTen,
    SV.GioiTinh,
    L.MaLop,
    L.TenLop,
    dbo.fn_DemSoMonDaHoc(SV.MaSV) AS SoMonDaHoc,
    dbo.fn_TinhGPA_SinhVien(SV.MaSV) AS GPA,
    dbo.fn_XepLoai(dbo.fn_TinhGPA_SinhVien(SV.MaSV)) AS XepLoai
FROM SinhVien SV
JOIN Lop L ON SV.MaLop = L.MaLop;
GO


CREATE OR ALTER VIEW vw_ThongKeDiemTheoMon
AS
SELECT
    MH.MaMH,
    MH.TenMH,
    MH.SoTinChi,
    COUNT(D.MaSV) AS SoLuotChamDiem,
    ROUND(AVG((D.DiemGiuaKyLT + D.DiemGiuakyTH + D.DiemCuoiKiLT + D.DiemCuoiKiTH) / 4.0), 2) AS DiemTBMon
FROM MonHoc MH
LEFT JOIN Diem D ON MH.MaMH = D.MaMH
GROUP BY MH.MaMH, MH.TenMH, MH.SoTinChi;
GO


CREATE OR ALTER TRIGGER trg_ChuanHoaThongTinSinhVien
ON SinhVien
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL() > 1
        RETURN;

    UPDATE SV
    SET SV.HoTen = LTRIM(RTRIM(SV.HoTen)),
        SV.Email = LOWER(LTRIM(RTRIM(SV.Email))),
        SV.SDT = LTRIM(RTRIM(SV.SDT))
    FROM SinhVien SV
    JOIN inserted I ON SV.MaSV = I.MaSV;
END;
GO


CREATE OR ALTER TRIGGER trg_ChanXoaMonHocCoDiem
ON MonHoc
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted del
        JOIN Diem d ON del.MaMH = d.MaMH
    )
    BEGIN
        RAISERROR(N'Không thể xóa môn học vì đã có dữ liệu điểm sinh viên.', 16, 1);
        RETURN;
    END

    DELETE FROM MonHoc
    WHERE MaMH IN (SELECT MaMH FROM deleted);
END;
GO


SELECT * FROM vw_TongHopKetQuaHocTap;
SELECT * FROM vw_ThongKeDiemTheoMon;
EXEC sp_LayBangDiemTheoLop @MaLop = 'LTMT01';
GO
