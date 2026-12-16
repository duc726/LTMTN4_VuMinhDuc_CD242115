USE QLSinhVienCNTT;
GO

-- 1. Thêm lớp (nếu chưa có)
INSERT INTO Lop (MaLop, TenLop)
SELECT v.MaLop, v.TenLop
FROM (VALUES
    ('LTMT01', N'LTMT 1'),
    ('LTMT02', N'LTMT 2'),
    ('LTMT03', N'LTMT 3'),
    ('LTMT04', N'LTMT 4')
) AS v(MaLop, TenLop)
WHERE NOT EXISTS (SELECT 1 FROM Lop l WHERE l.MaLop = v.MaLop);
GO

-- 2. Thêm sinh viên (nếu chưa có MaSV, Email, SDT)
INSERT INTO SinhVien (MaSV, HoTen, NgaySinh, GioiTinh, DiaChi, Email, SDT, MaLop)
SELECT v.MaSV, v.HoTen, v.NgaySinh, v.GioiTinh, v.DiaChi, v.Email, v.SDT, v.MaLop
FROM (VALUES
    ('SV001', N'Nguyễn Văn An', '2005-01-15', N'Nam', N'Hà Nội', 'an.nv@gmail.com', '0912345601', 'LTMT01'),
    ('SV002', N'Trần Thị Bình', '2005-03-20', N'Nữ', N'Hà Nội', 'binh.tt@gmail.com', '0912345602', 'LTMT01'),
    ('SV003', N'Trịnh Minh Khoa', '2005-06-18', N'Nam', N'Hải Phòng', 'khoa.tm@gmail.com', '0912345603', 'LTMT01'),
    ('SV004', N'Lê Văn Cường', '2005-05-10', N'Nam', N'Bắc Ninh', 'cuong.lv@gmail.com', '0912345604', 'LTMT02'),
    ('SV005', N'Phạm Thị Dung', '2005-07-12', N'Nữ', N'Hưng Yên', 'dung.pt@gmail.com', '0912345605', 'LTMT02'),
    ('SV006', N'Phan Văn Nam', '2005-10-12', N'Nam', N'Bắc Giang', 'nam.pv@gmail.com', '0912345606', 'LTMT02'),
    ('SV007', N'Hoàng Văn Đức', '2005-09-25', N'Nam', N'Hà Nội', 'duc.hv@gmail.com', '0912345607', 'LTMT03'),
    ('SV008', N'Vũ Thị Hoa', '2005-11-18', N'Nữ', N'Hải Dương', 'hoa.vt@gmail.com', '0912345608', 'LTMT03'),
    ('SV009', N'Đỗ Thị Oanh', '2005-12-02', N'Nữ', N'Thái Bình', 'oanh.dt@gmail.com', '0912345609', 'LTMT03'),
    ('SV010', N'Đặng Văn Hùng', '2005-02-14', N'Nam', N'Hà Nam', 'hung.dv@gmail.com', '0912345610', 'LTMT04'),
    ('SV011', N'Bùi Thị Lan', '2005-04-22', N'Nữ', N'Nam Định', 'lan.bt@gmail.com', '0912345611', 'LTMT04'),
    ('SV012', N'Lý Thị Quỳnh', '2005-01-29', N'Nữ', N'Ninh Bình', 'quynh.lt@gmail.com', '0912345612', 'LTMT04')
) AS v(MaSV, HoTen, NgaySinh, GioiTinh, DiaChi, Email, SDT, MaLop)
WHERE NOT EXISTS (
    SELECT 1 FROM SinhVien sv
    WHERE sv.MaSV = v.MaSV OR sv.Email = v.Email OR sv.SDT = v.SDT
);
GO

-- 3. Thêm môn học (nếu chưa có)
INSERT INTO MonHoc (MaMH, TenMH, SoTinChi)
SELECT v.MaMH, v.TenMH, v.SoTinChi
FROM (VALUES
    ('MH01', N'Cơ sở dữ liệu', 3),
    ('MH02', N'Lập trình C#', 3),
    ('MH03', N'Cấu trúc dữ liệu và giải thuật', 4),
    ('MH04', N'Lập trình Web', 3),
    ('MH05', N'Hệ điều hành', 3),
    ('MH06', N'Phân tích và thiết kế hệ thống', 3)
) AS v(MaMH, TenMH, SoTinChi)
WHERE NOT EXISTS (SELECT 1 FROM MonHoc mh WHERE mh.MaMH = v.MaMH);
GO

-- 4. Thêm điểm (nếu chưa có)
INSERT INTO Diem (MaSV, MaMH, DiemGiuaKyLT, DiemGiuakyTH, DiemCuoiKiLT, DiemCuoiKiTH)
SELECT v.MaSV, v.MaMH, v.DiemGiuaKyLT, v.DiemGiuakyTH, v.DiemCuoiKiLT, v.DiemCuoiKiTH
FROM (VALUES
    ('SV001', 'MH01', 8.0, 8.5, 9.0, 9.0),
    ('SV001', 'MH02', 7.5, 8.0, 8.0, 8.5),
    ('SV002', 'MH01', 9.0, 9.0, 8.5, 9.0),
    ('SV002', 'MH03', 8.0, 7.5, 8.0, 8.5),
    ('SV003', 'MH04', 8.5, 9.0, 8.5, 9.0),
    ('SV004', 'MH02', 7.0, 8.0, 7.5, 8.0),
    ('SV004', 'MH04', 8.5, 9.0, 9.0, 9.0),
    ('SV005', 'MH01', 8.0, 8.0, 8.5, 9.0),
    ('SV005', 'MH05', 7.5, 8.0, 8.0, 8.0),
    ('SV006', 'MH03', 5.5, 6.0, 5.5, 6.0),
    ('SV007', 'MH03', 9.0, 9.0, 9.0, 9.5),
    ('SV007', 'MH04', 8.0, 8.5, 8.5, 9.0),
    ('SV008', 'MH02', 8.5, 9.0, 9.0, 9.0),
    ('SV008', 'MH05', 7.0, 7.5, 8.0, 8.0),
    ('SV009', 'MH06', 4.0, 4.5, 4.0, 4.5),
    ('SV010', 'MH01', 6.5, 7.0, 7.5, 8.0),
    ('SV010', 'MH04', 8.0, 8.0, 8.5, 8.5),
    ('SV011', 'MH03', 9.0, 8.5, 9.0, 9.0),
    ('SV011', 'MH05', 8.0, 8.0, 8.5, 9.0),
    ('SV012', 'MH06', 9.0, 9.5, 9.0, 9.5)
) AS v(MaSV, MaMH, DiemGiuaKyLT, DiemGiuakyTH, DiemCuoiKiLT, DiemCuoiKiTH)
WHERE NOT EXISTS (
    SELECT 1 FROM Diem d WHERE d.MaSV = v.MaSV AND d.MaMH = v.MaMH
);
GO


SELECT COUNT(*) AS TongLop FROM Lop;
SELECT COUNT(*) AS TongSinhVien FROM SinhVien;
SELECT COUNT(*) AS TongMonHoc FROM MonHoc;
SELECT COUNT(*) AS TongBanGhiDiem FROM Diem;
GO
