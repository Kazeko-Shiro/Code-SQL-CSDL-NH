-- 1. Bảng Chi Nhánh
CREATE TABLE ChiNhanh (
    MaCN VARCHAR(20) PRIMARY KEY,
    TenCN NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL
);
GO

-- 2. Bảng Khách Hàng
CREATE TABLE KhachHang (
    MaKH VARCHAR(20) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    CCCD VARCHAR(20) UNIQUE NOT NULL,
    NgaySinh DATE NOT NULL,
    SoDienThoai VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100) UNIQUE,
    DiaChi NVARCHAR(255)
);
GO

-- 3. Bảng Nhân Viên
CREATE TABLE NhanVien (
    MaNV VARCHAR(20) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    ChucVu NVARCHAR(50),
    MaCN VARCHAR(20) NOT NULL,
    CONSTRAINT FK_NhanVien_ChiNhanh FOREIGN KEY (MaCN) REFERENCES ChiNhanh(MaCN)
);
GO

-- 4. Bảng Tài Khoản
CREATE TABLE TaiKhoan (
    SoTaiKhoan VARCHAR(20) PRIMARY KEY,
    MaKH VARCHAR(20) NOT NULL,
    MaCN VARCHAR(20) NOT NULL,
    SoDu DECIMAL(18, 2) NOT NULL CONSTRAINT CHK_SoDu CHECK (SoDu >= 0),
    NgayMo DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_TaiKhoan_KhachHang FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH),
    CONSTRAINT FK_TaiKhoan_ChiNhanh FOREIGN KEY (MaCN) REFERENCES ChiNhanh(MaCN)
);
GO

-- 5. Bảng Sổ Tiết Kiệm
CREATE TABLE SoTietKiem (
    MaSo VARCHAR(20) PRIMARY KEY,
    SoTaiKhoan VARCHAR(20) NOT NULL,
    KyHanThang INT NOT NULL CONSTRAINT CHK_KyHan CHECK (KyHanThang > 0),
    SoTienGui DECIMAL(18, 2) NOT NULL CONSTRAINT CHK_SoTienGui CHECK (SoTienGui > 0),
    LaiSuatApDung DECIMAL(5, 2) NOT NULL,
    NgayGui DATE NOT NULL DEFAULT GETDATE(),
    NgayDaoHan DATE NOT NULL,
    CONSTRAINT FK_SoTietKiem_TaiKhoan FOREIGN KEY (SoTaiKhoan) REFERENCES TaiKhoan(SoTaiKhoan)
);
GO

-- 6. Bảng Giao Dịch
CREATE TABLE GiaoDich (
    MaGD INT IDENTITY(1,1) PRIMARY KEY, 
    SoTaiKhoan VARCHAR(20) NOT NULL,
    TaiKhoanDoiUng VARCHAR(20), 
    MaNV VARCHAR(20), 
    LoaiGD NVARCHAR(50) NOT NULL, 
    SoTien DECIMAL(18, 2) NOT NULL CONSTRAINT CHK_SoTienGD CHECK (SoTien > 0),
    NgayGD DATETIME NOT NULL DEFAULT GETDATE(),
    NoiDung NVARCHAR(255),
    CONSTRAINT FK_GiaoDich_TaiKhoan FOREIGN KEY (SoTaiKhoan) REFERENCES TaiKhoan(SoTaiKhoan),
    CONSTRAINT FK_GiaoDich_NhanVien FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);
GO

USE QuanLyNganHang_BaiTap;
GO

ALTER TABLE KhachHang 
ADD MatKhau VARCHAR(255) NOT NULL DEFAULT '123456';
GO

ALTER TABLE NhanVien 
ADD MatKhau VARCHAR(255) NOT NULL DEFAULT '123456';
GO

-- TẠO TRIGGER TỰ ĐỘNG CẬP NHẬT SỐ DƯ
CREATE TRIGGER trg_CapNhatSoDu
ON GiaoDich
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Xử lý: RÚT TIỀN 
    UPDATE TaiKhoan
    SET SoDu = SoDu - i.SoTien
    FROM TaiKhoan t
    INNER JOIN inserted i ON t.SoTaiKhoan = i.SoTaiKhoan
    WHERE i.LoaiGD = N'Rút tiền';

    -- Xử lý: NẠP TIỀN 
    UPDATE TaiKhoan
    SET SoDu = SoDu + i.SoTien
    FROM TaiKhoan t
    INNER JOIN inserted i ON t.SoTaiKhoan = i.SoTaiKhoan
    WHERE i.LoaiGD = N'Nạp tiền';

    -- Xử lý: CHUYỂN KHOẢN (Trừ người gửi)
    UPDATE TaiKhoan
    SET SoDu = SoDu - i.SoTien
    FROM TaiKhoan t
    INNER JOIN inserted i ON t.SoTaiKhoan = i.SoTaiKhoan
    WHERE i.LoaiGD = N'Chuyển khoản';

    -- Xử lý: CHUYỂN KHOẢN (Cộng người nhận)
    UPDATE TaiKhoan
    SET SoDu = SoDu + i.SoTien
    FROM TaiKhoan t
    INNER JOIN inserted i ON t.SoTaiKhoan = i.TaiKhoanDoiUng
    WHERE i.LoaiGD = N'Chuyển khoản' AND i.TaiKhoanDoiUng IS NOT NULL;
END;
GO

-- CHÈN DỮ LIỆU MẪU (MOCK DATA)

INSERT INTO ChiNhanh VALUES 
('CN01', N'Hội sở chính', N'Hà Nội', '0241234567'),
('CN02', N'Chi nhánh Tân Bình', N'TP.HCM', '0281234567');

INSERT INTO KhachHang VALUES 
('KH01', N'Nguyễn Văn A', '001090123456', '1990-01-01', '0901111111', 'a@gmail.com', N'Hà Nội'),
('KH02', N'Trần Thị B', '002095654321', '1995-05-05', '0902222222', 'b@gmail.com', N'TP.HCM'),
('KH03', N'Lê Hoàng C', '003099888777', '1985-10-10', '0903333333', 'c@gmail.com', N'Đà Nẵng');

INSERT INTO NhanVien VALUES 
('NV01', N'Lê Thị Thu', N'Giao dịch viên', 'CN01'),
('NV02', N'Phạm Văn Dũng', N'Kiểm soát viên', 'CN02');

-- Cấp vốn ban đầu: A có 10 triệu, B có 20 triệu, C có 50 triệu
INSERT INTO TaiKhoan (SoTaiKhoan, MaKH, MaCN, SoDu) VALUES 
('TK_A', 'KH01', 'CN01', 10000000),
('TK_B', 'KH02', 'CN02', 20000000),
('TK_C', 'KH03', 'CN01', 50000000);

-- Khách C mở sổ tiết kiệm 30 triệu, kỳ hạn 6 tháng
INSERT INTO SoTietKiem (MaSo, SoTaiKhoan, KyHanThang, SoTienGui, LaiSuatApDung, NgayDaoHan) VALUES
('STK_001', 'TK_C', 6, 30000000, 5.5, '2026-09-27');

-- Khách C rút 30 triệu từ TK thanh toán để nộp vào sổ (Trigger sẽ trừ tiền TK_C)
INSERT INTO GiaoDich (SoTaiKhoan, TaiKhoanDoiUng, MaNV, LoaiGD, SoTien, NoiDung) VALUES 
('TK_C', NULL, 'NV01', N'Rút tiền', 30000000, N'Rút tiền mở sổ tiết kiệm STK_001');

-- Khách A chuyển khoản cho Khách B 2 triệu (Trigger sẽ tự tính toán)
INSERT INTO GiaoDich (SoTaiKhoan, TaiKhoanDoiUng, MaNV, LoaiGD, SoTien, NoiDung) VALUES 
('TK_A', 'TK_B', NULL, N'Chuyển khoản', 2000000, N'A thanh toán tiền hàng cho B');

-- Khách B ra quầy nạp thêm 5 triệu tiền mặt
INSERT INTO GiaoDich (SoTaiKhoan, TaiKhoanDoiUng, MaNV, LoaiGD, SoTien, NoiDung) VALUES 
('TK_B', NULL, 'NV02', N'Nạp tiền', 5000000, N'B nạp tiền mặt tại quầy');
GO

-- PHẦN 5: CÁC CÂU TRUY VẤN BÁO CÁO

PRINT N'1. DANH SÁCH KHÁCH HÀNG VÀ SỐ DƯ HIỆN TẠI (TÌM KHÁCH VIP)';
SELECT 
    KH.MaKH, 
    KH.HoTen, 
    TK.SoTaiKhoan, 
    FORMAT(TK.SoDu, 'N0') + ' VNĐ' AS SoDuHienTai,
    CN.TenCN
FROM KhachHang KH
JOIN TaiKhoan TK ON KH.MaKH = TK.MaKH
JOIN ChiNhanh CN ON TK.MaCN = CN.MaCN
ORDER BY TK.SoDu DESC;

PRINT N'2. SAO KÊ LỊCH SỬ GIAO DỊCH CỦA TÀI KHOẢN TK_B';
SELECT 
    GD.MaGD,
    GD.NgayGD,
    GD.LoaiGD,
    CASE 
        WHEN GD.SoTaiKhoan = 'TK_B' AND GD.LoaiGD IN (N'Rút tiền', N'Chuyển khoản') THEN '-' + FORMAT(GD.SoTien, 'N0')
        WHEN GD.TaiKhoanDoiUng = 'TK_B' OR GD.LoaiGD = N'Nạp tiền' THEN '+' + FORMAT(GD.SoTien, 'N0')
    END AS BienDongTien,
    GD.NoiDung
FROM GiaoDich GD
WHERE GD.SoTaiKhoan = 'TK_B' OR GD.TaiKhoanDoiUng = 'TK_B'
ORDER BY GD.NgayGD DESC;

PRINT N'3. THỐNG KÊ TỔNG LƯỢNG TIỀN GIAO DỊCH THEO LOẠI';
SELECT 
    LoaiGD,
    COUNT(MaGD) AS TongSoGiaoDich,
    FORMAT(SUM(SoTien), 'N0') + ' VNĐ' AS TongTienGiaoDich
FROM GiaoDich
GROUP BY LoaiGD;

PRINT N'4. TỔNG HỢP TÀI SẢN CỦA KHÁCH HÀNG LÊ HOÀNG C';
SELECT 
    KH.HoTen,
    FORMAT(TK.SoDu, 'N0') AS TienThanhToan,
    FORMAT(ISNULL(STK.SoTienGui, 0), 'N0') AS TienTietKiem,
    FORMAT(TK.SoDu + ISNULL(STK.SoTienGui, 0), 'N0') AS TongTaiSan
FROM KhachHang KH
JOIN TaiKhoan TK ON KH.MaKH = TK.MaKH
LEFT JOIN SoTietKiem STK ON TK.SoTaiKhoan = STK.SoTaiKhoan
WHERE KH.MaKH = 'KH03';
GO