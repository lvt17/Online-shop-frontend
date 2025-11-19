-- =================================================================
-- SAO LƯU TOÀN BỘ CƠ SỞ DỮ LIỆU LK_DienTu
-- Sử dụng trong bước "Step" của SQL Server Agent Job
-- =================================================================


-- Khai báo các biến
DECLARE @DBName SYSNAME;
DECLARE @BackupPath NVARCHAR(256);
DECLARE @BackupFile NVARCHAR(256);

-- 1. Tên cơ sở dữ liệu cần sao lưu
SET @DBName = N'LK_DienTu';

-- 2. ĐƯỜNG DẪN LƯU TRỮ (BẮT BUỘC PHẢI TỒN TẠI VÀ SQL SERVER CÓ QUYỀN GHI)
SET @BackupPath = N'/Users/mymac/Downloads/Do_An';

-- 3. Tạo tên file backup động theo định dạng: DBName_YYYYMMDD_HHMMSS.bak
SET @BackupFile = @BackupPath + @DBName + N'_' +
                  REPLACE(CONVERT(NVARCHAR(10), GETDATE(), 112), ' ', '') + N'_' + -- Định dạng YYYYMMDD
                  REPLACE(CONVERT(NVARCHAR(8), GETDATE(), 108), ':', '') + N'.bak'; -- Định dạng HHMMSS

-- Lệnh sao lưu cơ sở dữ liệu
BACKUP DATABASE @DBName
TO DISK = @BackupFile
WITH INIT,          -- Dùng INIT để đảm bảo file backup chỉ chứa một bản sao lưu (phù hợp với việc tạo file tên động)
     NAME = N'Full Backup for LK_DienTu', -- Đặt tên cho Backup Set (để dễ dàng xác định khi Restore)
     STATS = 10;      -- Hiển thị tiến trình sao lưu 10% một lần (hữu ích để kiểm tra)
GO

-- =================================================================
-- Mua bán linh kiện điện tử
-- Nhóm 12 - Hệ quản trị cơ sở dữ liệu
-- =================================================================

CREATE DATABASE LK_DienTu;
GO

USE LK_DienTu;
GO

---------------------------------------------------
-- I. TẠO CẤU TRÚC BẢNG VÀ RÀNG BUỘC (10 BẢNG)
---------------------------------------------------

-- 1. KHÁCH HÀNG
CREATE TABLE LK_KhachHang (
    MaKH INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE,
    SDT VARCHAR(15),
    DiaChi NVARCHAR(255),
    MatKhau NVARCHAR(50) NOT NULL,
    NgayDangKy DATE DEFAULT GETDATE()
);
GO

-- 2. NHÂN VIÊN
CREATE TABLE LK_NhanVien (
    MaNV INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE,
    SDT VARCHAR(15),
    VaiTro NVARCHAR(50) CHECK (VaiTro IN (N'Admin', N'Nhân viên')), -- CHECK
    MatKhau NVARCHAR(255) NOT NULL
);
GO

ALTER TABLE LK_NhanVien
ADD ChucVu NVARCHAR(50);

ALTER TABLE LK_NhanVien
ADD CONSTRAINT CK_LK_NhanVien_ChucVu
CHECK (ChucVu IN (N'Giám đốc', N'Bán hàng', N'Kho', N'Thu ngân', N'Kinh doanh'));

UPDATE LK_NhanVien SET ChucVu = N'Giám đốc' WHERE VaiTro = N'Admin';

-- 3. NHÀ CUNG CẤP
CREATE TABLE LK_NhaCungCap (
    MaNCC INT IDENTITY(1,1) PRIMARY KEY,
    TenNCC NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255),
    SDT VARCHAR(15),
    Email NVARCHAR(100)
);
GO

-- 4. LOẠI SẢN PHẨM
CREATE TABLE LK_LoaiSanPham (
    MaLoai INT IDENTITY(1,1) PRIMARY KEY,
    TenLoai NVARCHAR(100) NOT NULL UNIQUE,
    MoTa NVARCHAR(255)
);
GO

-- 5. SẢN PHẨM
CREATE TABLE LK_SanPham (
    MaSP INT IDENTITY(1,1) PRIMARY KEY,
    TenSP NVARCHAR(100) NOT NULL,
    MaLoai INT FOREIGN KEY REFERENCES LK_LoaiSanPham(MaLoai),
    MaNCC INT FOREIGN KEY REFERENCES LK_NhaCungCap(MaNCC),
    GiaBan DECIMAL(18,2) CHECK (GiaBan >= 0), -- CHECK
    MoTa NVARCHAR(255),
    Anh NVARCHAR(100),
    SoLuongTon INT DEFAULT 0 CHECK (SoLuongTon >= 0) -- CHECK
);
GO

-- 6. PHIẾU NHẬP
CREATE TABLE LK_PhieuNhap (
    MaPN INT IDENTITY(1,1) PRIMARY KEY,
    MaNV INT FOREIGN KEY REFERENCES LK_NhanVien(MaNV),
    MaNCC INT FOREIGN KEY REFERENCES LK_NhaCungCap(MaNCC),
    NgayNhap DATETIME DEFAULT GETDATE(),
    TongTien DECIMAL(18,2) CHECK (TongTien >= 0) -- CHECK
);
GO

-- 7. CHI TIẾT PHIẾU NHẬP
CREATE TABLE LK_ChiTietPhieuNhap (
    MaPN INT FOREIGN KEY REFERENCES LK_PhieuNhap(MaPN),
    MaSP INT FOREIGN KEY REFERENCES LK_SanPham(MaSP),
    SoLuong INT CHECK (SoLuong > 0), -- CHECK
    DonGia DECIMAL(18,2) CHECK (DonGia >= 0), -- CHECK
    PRIMARY KEY (MaPN, MaSP)
);
GO

-- 8. HÓA ĐƠN
CREATE TABLE LK_HoaDon (
    MaHD INT IDENTITY(1,1) PRIMARY KEY,
    MaKH INT FOREIGN KEY REFERENCES LK_KhachHang(MaKH),
    MaNV INT FOREIGN KEY REFERENCES LK_NhanVien(MaNV),
    NgayLap DATETIME DEFAULT GETDATE(),
    TrangThai NVARCHAR(50) CHECK (TrangThai IN (N'Mới', N'Đã giao', N'Đã hủy')), -- CHECK
    TongTien DECIMAL(18,2) CHECK (TongTien >= 0) -- CHECK
);
GO

-- 9. CHI TIẾT HÓA ĐƠN
CREATE TABLE LK_ChiTietHoaDon (
    MaHD INT FOREIGN KEY REFERENCES LK_HoaDon(MaHD),
    MaSP INT FOREIGN KEY REFERENCES LK_SanPham(MaSP),
    SoLuong INT CHECK (SoLuong > 0), -- CHECK
    DonGia DECIMAL(18,2) CHECK (DonGia >= 0), -- CHECK
    PRIMARY KEY (MaHD, MaSP)
);
GO

-- 10. KHO (Quản lý tồn kho)
CREATE TABLE LK_Kho (
    MaSP INT FOREIGN KEY REFERENCES LK_SanPham(MaSP),
    SoLuongTon INT DEFAULT 0 CHECK (SoLuongTon >= 0), -- CHECK
    NgayCapNhat DATETIME DEFAULT GETDATE(),
    PRIMARY KEY (MaSP)
);
GO

---------------------------------------------------
-- II. TẠO TRIGGER (Cập nhật tồn kho tự động)
---------------------------------------------------

-- TRIGGER CẬP NHẬT KHO SAU KHI NHẬP HÀNG (Tăng tồn kho)
CREATE TRIGGER TRG_CapNhatKho_SauNhap
ON LK_ChiTietPhieuNhap
AFTER INSERT
AS
BEGIN
    -- Thêm sản phẩm mới vào LK_Kho nếu chưa tồn tại
    INSERT INTO LK_Kho (MaSP, SoLuongTon)
    SELECT i.MaSP, 0 
    FROM inserted i
    WHERE NOT EXISTS (SELECT 1 FROM LK_Kho WHERE MaSP = i.MaSP);

    -- Cập nhật số lượng tồn kho (cộng thêm)
    UPDATE LK_Kho
    SET SoLuongTon = LK_Kho.SoLuongTon + i.SoLuong,
        NgayCapNhat = GETDATE()
    FROM LK_Kho
    INNER JOIN inserted i ON LK_Kho.MaSP = i.MaSP;
END;
GO

-- TRIGGER CẬP NHẬT KHO SAU KHI BÁN HÀNG (Giảm tồn kho)
CREATE TRIGGER TRG_CapNhatKho_SauBan
ON LK_ChiTietHoaDon
AFTER INSERT
AS
BEGIN
    UPDATE LK_Kho
    SET SoLuongTon = LK_Kho.SoLuongTon - i.SoLuong,
        NgayCapNhat = GETDATE()
    FROM LK_Kho
    INNER JOIN inserted i ON LK_Kho.MaSP = i.MaSP;
END;
GO

---------------------------------------------------
-- III. NHẬP DỮ LIỆU MẪU (CHI TIẾT TỪNG BẢNG)
---------------------------------------------------

-- 4. LK_LoaiSanPham (12 mẫu)
PRINT N'-- Bắt đầu chèn dữ liệu LK_LoaiSanPham --'
INSERT INTO LK_LoaiSanPham (TenLoai, MoTa) VALUES
 (N'Vi điều khiển',N'Arduino, AVR, STM32'), (N'Cảm biến',N'Nhiệt độ, Độ ẩm, Chuyển động, Khí'),
 (N'Điện trở',N'Carbon, Kim loại'), (N'Tụ điện',N'Ceramic, Điện phân'),
 (N'LED',N'LED đơn, LED dải'), (N'Module',N'Nguồn, Relay, RF, Màn hình'),
 (N'Nguồn',N'Adapter, Buck, Boost'), (N'Dây cáp',N'JST, Dupont, USB, Type-C'),
 (N'Công cụ',N'Hàn, Đồng hồ đo'), (N'IC',N'Logic, Driver, OpAmp'),
 (N'Board phát triển',N'Arduino, ESP32/8266'), (N'Raspberry Pi',N'Bo mạch và phụ kiện');
GO

select N'-- Dữ liệu Loại Sản Phẩm --'
select * from LK_LoaiSanPham

-- 3. LK_NhaCungCap (4 mẫu)
PRINT N'-- Bắt đầu chèn dữ liệu LK_NhaCungCap --'
INSERT INTO LK_NhaCungCap (TenNCC, DiaChi, SDT, Email) VALUES
 (N'ABC Tech',N'Quận 1, TP.HCM', '0281234567', 'abctech@email.com'),
 (N'LKD Việt',N'Cầu Giấy, Hà Nội', '02422223333', 'lkdviet@email.com'),
 (N'Điện Tử Minh Khang',N'Tân Bình, TP.HCM', '02877778888', 'minhkhang@email.com'),
 (N'Nam Phong Electronics',N'Hải Châu, Đà Nẵng', '02363888888', 'namphong@email.com');
GO

select N'-- Dữ liệu Nhà Cung Cấp --'
select * from LK_NhaCungCap

-- 2. LK_NhanVien (2 mẫu)
PRINT N'-- Bắt đầu chèn dữ liệu LK_NhanVien --'
INSERT INTO LK_NhanVien (HoTen, Email, SDT, VaiTro, MatKhau, ChucVu) VALUES
(N'Quản trị viên', 'admin@example.com', '0900000000', N'Admin', 'pass123', N'Giám đốc'),
(N'Nguyễn Văn A',    'a@example.com', '0911111111', N'Nhân viên', 'pass123', N'Bán hàng'),
(N'Nguyễn Thị B',    'b@example.com', '0922222222', N'Nhân viên', 'pass123', N'Kho'),
(N'Trần Văn C',      'c@example.com', '0933333333', N'Nhân viên', 'pass123', N'Thu ngân'),
(N'Lê Thị D',        'd@example.com', '0944444444', N'Nhân viên', 'pass123', N'Kinh doanh');

GO
select N'-- Dữ liệu Nhân Viên --'
select * from LK_NhanVien

-- 1. LK_KhachHang (3 mẫu)
PRINT N'-- Bắt đầu chèn dữ liệu LK_KhachHang --'
INSERT INTO LK_KhachHang (HoTen, Email, SDT, DiaChi, MatKhau) VALUES
 (N'Trần Thị B','b@example.com','0922222222',N'45 Lý Thường Kiệt, Quận 10, TP.HCM', 'pass123'),
 (N'Lê Minh C','c@example.com','0933333333',N'88 Cầu Giấy, Cầu Giấy, Hà Nội', 'pass123'),
 (N'Phạm Thu D','d@example.com','0944444444',N'120 Hoàng Diệu, Hải Châu, Đà Nẵng', 'pass123');
GO

select N'-- Dữ liệu Khách hàng --'
select * from LK_KhachHang

-- 5. LK_SanPham (67 mẫu - đảm bảo đủ 60+)
PRINT N'-- Bắt đầu chèn dữ liệu LK_SanPham (67 mẫu) --'
INSERT INTO LK_SanPham (TenSP, MaLoai, MaNCC, GiaBan, MoTa, Anh, SoLuongTon) VALUES
-- Board phát triển (MaLoai=11, MaSP 1-4)
 (N'Arduino Uno R3',11,1,150000,N'Bo mạch Arduino Uno R3',N'arduino_uno.jpg',120),
 (N'Arduino Nano V3',11,1,120000,N'Bo mạch Arduino Nano V3',N'nano.jpg',180),
 (N'ESP32 DevKit',11,1,180000,N'Wi-Fi + BLE',N'esp32.jpg',150),
 (N'ESP8266 NodeMCU',11,1,95000,N'Wi-Fi dev board',N'esp8266.jpg',240),
-- Raspberry Pi (MaLoai=12, MaSP 5-6)
 (N'Raspberry Pi 4B 4GB',12,2,1800000,N'SBC 4GB RAM',N'rpi4_4gb.jpg',25),
 (N'Raspberry Pi 5 8GB',12,2,3200000,N'SBC thế hệ mới',N'rpi5_8gb.jpg',15),
-- Cảm biến (MaLoai=2, MaSP 7-14)
 (N'Cảm biến nhiệt độ DS18B20',2,1,35000,N'DS18B20 chống nước',N'ds18b20.jpg',400),
 (N'Cảm biến độ ẩm DHT22',2,1,55000,N'Cảm biến nhiệt ẩm',N'dht22.jpg',320),
 (N'Cảm biến khí gas MQ-2',2,1,42000,N'Phát hiện khí dễ cháy',N'mq2.jpg',260),
 (N'Cảm biến hồng ngoại PIR HC-SR501',2,3,38000,N'Phát hiện chuyển động',N'pir.jpg',300),
 (N'Cảm biến siêu âm HC-SR04',2,3,28000,N'Đo khoảng cách',N'hcsr04.jpg',380),
 (N'Cảm biến ánh sáng BH1750',2,3,52000,N'Cảm biến lux I2C',N'bh1750.jpg',200),
 (N'Nhiệt điện trở NTC 10K',2,3,3500,N'NTC 10K',N'ntc10k.jpg',4000),
 (N'Cảm biến vân tay R307',2,4,285000,N'Vân tay UART',N'r307.jpg',60),
-- Điện trở (MaLoai=3, MaSP 15-17)
 (N'Điện trở 1/4W 220Ω (gói 100)',3,1,5000,N'Gói 100 con',N'r220.jpg',6000),
 (N'Điện trở 1/4W 1K (gói 100)',3,1,5000,N'Gói 100 con',N'r1k.jpg',6000),
 (N'Điện trở 1/4W 10K (gói 100)',3,1,5000,N'Gói 100 con',N'r10k.jpg',6000),
-- Tụ điện (MaLoai=4, MaSP 18-19)
 (N'Tụ 104 50V (gói 100)',4,1,8000,N'Ceramic 100nF',N'c104.jpg',5000),
 (N'Tụ điện phân 100uF 25V (gói 50)',4,1,18000,N'Electrolytic 100uF',N'c100u.jpg',3000),
-- LED (MaLoai=5, MaSP 20-24)
 (N'LED 5mm Đỏ (gói 100)',5,1,12000,N'LED đỏ 5mm',N'led5mm_red.jpg',4000),
 (N'LED 5mm Xanh lá (gói 100)',5,1,12000,N'LED xanh lá 5mm',N'led5mm_green.jpg',3800),
 (N'LED 5mm Xanh dương (gói 100)',5,1,12000,N'LED xanh dương 5mm',N'led5mm_blue.jpg',3600),
 (N'Dải LED 5050 5m',5,2,120000,N'Dải đèn 5050',N'led5050.jpg',90),
 (N'Dải LED 3528 5m',5,2,90000,N'Dải đèn 3528',N'led3528.jpg',110),
-- Module (MaLoai=6, MaSP 25-41)
 (N'Module Relay 1 kênh 5V',6,1,25000,N'Relay 1CH',N'relay1.jpg',800),
 (N'Module Relay 4 kênh 5V',6,3,85000,N'Relay 4CH',N'relay4.jpg',300),
 (N'Module Buck LM2596',6,1,28000,N'Buck 3A',N'lm2596.jpg',700),
 (N'Module Boost MT3608',6,3,22000,N'Boost 2A',N'mt3608.jpg',700),
 (N'Module màn hình LCD 1602 I2C',6,1,70000,N'LCD 16x2 I2C',N'lcd1602.jpg',260),
 (N'OLED 0.96'' I2C',6,3,95000,N'OLED 128x64',N'oled096.jpg',220),
 (N'Quạt 4010 12V',6,2,30000,N'Quạt tản nhiệt 40×40×10',N'fan4010.jpg',340),
 (N'Quạt 5015 24V',6,2,45000,N'Quạt 50×50×15',N'fan5015.jpg',220),
 (N'Kit xe 2 bánh + động cơ',6,3,190000,N'Khung xe robot',N'car2wheel.jpg',90),
 (N'Động cơ giảm tốc TT',6,3,38000,N'Motor TT',N'motor_tt.jpg',420),
 (N'Khoá điện từ 12V',6,4,120000,N'Khoá từ cửa',N'maglock.jpg',70),
 (N'Còi buzzer 5V',6,1,9000,N'Buzzer thụ động',N'buzzer.jpg',1500),
 (N'Module đọc thẻ RFID RC522',6,3,78000,N'RFID 13.56MHz',N'rc522.jpg',260),
 (N'Mô-đun GPS NEO-6M',6,4,210000,N'GPS UART',N'neo6m.jpg',50),
 (N'Mô-đun Bluetooth HC-05',6,3,95000,N'Bluetooth Serial',N'hc05.jpg',160),
 (N'Mô-đun Wi-Fi ESP-01',6,3,65000,N'ESP8266 ESP-01',N'esp01.jpg',260),
 (N'Module cầu H L298N',6,1,79000,N'Mô-đun cầu H',N'l298n_mod.jpg',260),
-- Nguồn (MaLoai=7, MaSP 42-47)
 (N'Nguồn Adapter 5V-2A',7,2,65000,N'Adapter 5V',N'adp5v2a.jpg',200),
 (N'Nguồn Adapter 12V-2A',7,2,75000,N'Adapter 12V',N'adp12v2a.jpg',180),
 (N'Nguồn tổ ong 12V-10A',7,4,240000,N'Nguồn công suất',N'smps12v10a.jpg',60),
 (N'Bộ nguồn đa năng 0-30V 5A',7,4,1450000,N'Nguồn bench',N'bench30v5a.jpg',20),
 (N'Nguồn pin 18650 3.7V 2600mAh',7,4,65000,N'Pin 18650',N'18650.jpg',300),
 (N'Khay pin 18650 x2',7,4,18000,N'Khay pin đôi',N'18650_holder2.jpg',500),
-- Dây cáp (MaLoai=8, MaSP 48-53)
 (N'Cáp USB Type-C',8,2,35000,N'Cáp sạc dữ liệu',N'usb_c.jpg',600),
 (N'Cáp Micro-USB',8,2,25000,N'Cáp sạc',N'micro_usb.jpg',600),
 (N'Dây nhảy Dupont 40 sợi (Đ-Đ)',8,1,25000,N'Dupont M-M',N'dupont_mm.jpg',700),
 (N'Dây nhảy Dupont 40 sợi (Đ-C)',8,1,25000,N'Dupont M-F',N'dupont_mf.jpg',700),
 (N'Header 40 chân',8,1,12000,N'Header 2.54mm',N'header40.jpg',1000),
 (N'Khung in thử nghiệm 7×9cm',8,1,15000,N'PCB thử nghiệm',N'proto79.jpg',900),
-- Công cụ (MaLoai=9, MaSP 54-60)
 (N'Mỏ hàn 60W',9,4,95000,N'Mỏ hàn điện',N'solder60w.jpg',140),
 (N'Bộ nhựa thông + thiếc hàn',9,4,65000,N'Combo hàn',N'solderkit.jpg',160),
 (N'Đồng hồ vạn năng DT830B',9,4,120000,N'Multimeter cơ bản',N'dt830b.jpg',120),
 (N'Kềm cắt mini',9,4,55000,N'Kềm cắt linh kiện',N'plier.jpg',180),
 (N'Breadboard 830 lỗ',9,1,45000,N'Breadboard lớn',N'bread830.jpg',220),
 (N'Bộ tua vít 31 chi tiết',9,2,90000,N'Dụng cụ sửa điện tử',N'toolkit31.jpg',120),
 (N'Khay linh kiện 20 ngăn',9,4,65000,N'Hộp linh kiện',N'box20.jpg',140),
-- IC (MaLoai=10, MaSP 61-65)
 (N'IC 74HC595',10,1,6000,N'Shift register',N'74hc595.jpg',3000),
 (N'IC L298N',10,1,35000,N'Driver động cơ',N'l298n.jpg',900),
 (N'IC NE555',10,1,8000,N'Timer 555',N'ne555.jpg',2500),
 (N'LM358',10,1,7000,N'OpAmp đôi',N'lm358.jpg',2000),
 (N'IC DS3231 RTC',10,3,65000,N'DS3231 I2C',N'ds3231.jpg',220),
-- Raspberry Pi (MaLoai=12, MaSP 66-67)
 (N'Camera Raspberry Pi V2',12,2,450000,N'Camera cho RPi',N'picam_v2.jpg',35),
 (N'Nguồn PoE HAT cho RPi',12,2,390000,N'HAT cấp nguồn PoE',N'poe_hat.jpg',18);
GO

select N'-- Dữ liệu Sản Phẩm --'
select * from LK_SanPham

-- 10. LK_Kho (Chèn tồn kho ban đầu)
PRINT N'-- Bắt đầu chèn dữ liệu LK_Kho --'
INSERT INTO LK_Kho (MaSP, SoLuongTon)
SELECT MaSP, SoLuongTon
FROM LK_SanPham;
GO

SELECT N'Dữ liệu LK_Kho ban đầu:'
SELECT * FROM LK_Kho

---------------------------------------------------
-- IV. DỮ LIỆU GIAO DỊCH (Phiếu Nhập & Hóa Đơn)
---------------------------------------------------

-- Giao dịch Nhập 1:
PRINT N'-- Bắt đầu chèn dữ liệu PHIẾU NHẬP 1 và CHI TIẾT --'
-- 6. LK_PhieuNhap
INSERT INTO LK_PhieuNhap (MaNV, MaNCC, TongTien) VALUES (1, 1, 3130000.00); -- MaNV=1, MaNCC=1
DECLARE @MaPN1 INT = SCOPE_IDENTITY();

select * from LK_PhieuNhap

-- 7. LK_ChiTietPhieuNhap (Kích hoạt Trigger TRG_CapNhatKho_SauNhap)
INSERT INTO LK_ChiTietPhieuNhap (MaPN, MaSP, SoLuong, DonGia) VALUES
(@MaPN1, 1, 10, 140000.00), -- MaSP 1: Tồn kho tăng 10
(@MaPN1, 3, 5, 170000.00); -- MaSP 3: Tồn kho tăng 5
GO

SELECT N'Dữ liệu Phiếu Nhập & Chi Tiết:'
SELECT * FROM LK_PhieuNhap
SELECT * FROM LK_ChiTietPhieuNhap
SELECT N'Kiểm tra tồn kho sau khi nhập:'
SELECT MaSP, SoLuongTon FROM LK_Kho WHERE MaSP IN (1, 3) -- Kiểm tra MaSP 1 và 3

-- Giao dịch Bán 1: MaHD 1
PRINT N'-- Bắt đầu chèn HÓA ĐƠN 1 và CHI TIẾT --'
-- 8. LK_HoaDon
INSERT INTO LK_HoaDon (MaKH, MaNV, TrangThai, TongTien) VALUES (1, 2, N'Đã giao', 185000.00);
DECLARE @MaHD1 INT = SCOPE_IDENTITY();

-- 9. LK_ChiTietHoaDon (Kích hoạt Trigger TRG_CapNhatKho_SauBan)
INSERT INTO LK_ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGia) VALUES
(@MaHD1, 1, 1, 150000.00), -- MaSP 1: Tồn kho giảm 1
(@MaHD1, 7, 1, 35000.00); -- MaSP 7: Tồn kho giảm 1
GO -- Kết thúc Batch 1

-- Giao dịch Bán 2: MaHD 2
PRINT N'-- Bắt đầu chèn HÓA ĐƠN 2 và CHI TIẾT --'
-- 8. LK_HoaDon
INSERT INTO LK_HoaDon (MaKH, MaNV, TrangThai, TongTien) VALUES (2, 2, N'Mới', 1800000.00);
DECLARE @MaHD2 INT = SCOPE_IDENTITY();

SELECT * FROM LK_HoaDon

-- 9. LK_ChiTietHoaDon (Kích hoạt Trigger TRG_CapNhatKho_SauBan)
INSERT INTO LK_ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGia) VALUES
(@MaHD2, 5, 1, 1800000.00); -- MaSP 5: Tồn kho giảm 1
GO -- Kết thúc Batch 2

SELECT N'Dữ liệu Hóa Đơn & Chi Tiết:'
SELECT * FROM LK_HoaDon
SELECT * FROM LK_ChiTietHoaDon
SELECT N'Kiểm tra tồn kho sau khi bán:'
SELECT MaSP, SoLuongTon FROM LK_Kho WHERE MaSP IN (1, 7, 5) -- Kiểm tra MaSP 1, 7, 5


--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------
-- Transaction – Cập nhật Hóa đơn và Tồn kho (bán hàng)
CREATE TYPE ChiTietHoaDonType AS TABLE (
    MaSP INT,
    SoLuong INT,
    DonGia DECIMAL(18,2)
);
GO

CREATE PROCEDURE sp_TaoHoaDon
    @MaKH INT,
    @MaNV INT,
    @TrangThai NVARCHAR(50),
    @TongTien DECIMAL(18,2),
    @ChiTiet ChiTietHoaDonType READONLY  
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Thêm hóa đơn
        INSERT INTO LK_HoaDon (MaKH, MaNV, TrangThai, TongTien)
        VALUES (@MaKH, @MaNV, @TrangThai, @TongTien);

        DECLARE @MaHD INT = SCOPE_IDENTITY();

        -- 2. Thêm chi tiết hóa đơn
        INSERT INTO LK_ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGia)
        SELECT @MaHD, MaSP, SoLuong, DonGia FROM @ChiTiet;

        -- 3. Cập nhật tồn kho
        UPDATE k
        SET k.SoLuongTon = k.SoLuongTon - c.SoLuong,
            k.NgayCapNhat = GETDATE()
        FROM LK_Kho k
        INNER JOIN @ChiTiet c ON k.MaSP = c.MaSP;

        COMMIT TRANSACTION;
        PRINT N'Tạo hóa đơn thành công.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi trong quá trình tạo hóa đơn: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Tạo biến bảng để chứa chi tiết hóa đơn
DECLARE @CT ChiTietHoaDonType;
INSERT INTO @CT (MaSP, SoLuong, DonGia)
VALUES (1, 2, 150000.00), (7, 1, 35000.00);

EXEC sp_TaoHoaDon
    @MaKH = 3,
    @MaNV = 2,
    @TrangThai = N'Đã giao',
    @TongTien = 335000.00,
    @ChiTiet = @CT;

    select * from LK_HoaDon

--------------------------------------------------------------------------------------
-- Function – Tính tổng tiền hóa đơn
CREATE FUNCTION fn_TongTienHoaDon(@MaHD INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Tong DECIMAL(18,2);
    SELECT @Tong = SUM(SoLuong * DonGia)
    FROM LK_ChiTietHoaDon
    WHERE MaHD = @MaHD;
    RETURN ISNULL(@Tong,0);
END;
GO

--------------------------------------------------------------------------------------
-- Trigger – Tự động cập nhật tổng tiền Hóa đơn
CREATE TRIGGER trg_CapNhatTongTienHoaDon
ON LK_ChiTietHoaDon
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE LK_HoaDon
    SET TongTien = dbo.fn_TongTienHoaDon(LK_HoaDon.MaHD)
    FROM LK_HoaDon
    WHERE LK_HoaDon.MaHD IN (SELECT DISTINCT MaHD FROM inserted UNION SELECT DISTINCT MaHD FROM deleted);
END;
GO

--------------------------------------------------------------------------------------
-- Cursor – Kiểm tra và in danh sách sản phẩm sắp hết hàng
CREATE PROCEDURE sp_KiemTraSanPhamSapHet
AS
BEGIN
    DECLARE @MaSP INT, @TenSP NVARCHAR(100), @SoLuongTon INT;

    DECLARE cur CURSOR FOR
        SELECT MaSP, TenSP, SoLuongTon FROM LK_SanPham WHERE SoLuongTon < 10;

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaSP, @TenSP, @SoLuongTon;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        PRINT N'SP: ' + @TenSP + N' - Tồn kho: ' + CAST(@SoLuongTon AS NVARCHAR(10));
        FETCH NEXT FROM cur INTO @MaSP, @TenSP, @SoLuongTon;
    END

    CLOSE cur;
    DEALLOCATE cur;
END;
GO

--------------------------------------------------------------------------------------
-- Procedure – Nhập hàng (tăng tồn kho + ghi phiếu nhập)
CREATE TYPE ChiTietNhapHangType AS TABLE (
    MaSP INT,
    SoLuong INT,
    DonGia DECIMAL(18,2)
);
GO


CREATE PROCEDURE sp_NhapHang
    @MaNCC INT,
    @MaNV INT,
    @ChiTiet ChiTietNhapHangType READONLY
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Ghi phiếu nhập
        INSERT INTO LK_PhieuNhap (MaNCC, MaNV, NgayNhap)
        VALUES (@MaNCC, @MaNV, GETDATE());

        DECLARE @MaPN INT = SCOPE_IDENTITY();

        -- 2. Ghi chi tiết phiếu nhập
        INSERT INTO LK_ChiTietPhieuNhap (MaPN, MaSP, SoLuong, DonGia)
        SELECT @MaPN, MaSP, SoLuong, DonGia FROM @ChiTiet;

        -- 3. Cập nhật tồn kho
        UPDATE k
        SET k.SoLuongTon = k.SoLuongTon + c.SoLuong,
            k.NgayCapNhat = GETDATE()
        FROM LK_Kho k
        INNER JOIN @ChiTiet c ON k.MaSP = c.MaSP;

        COMMIT TRANSACTION;
        PRINT N'Nhập hàng thành công.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi khi nhập hàng: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

--------------------------------------------------
-- QUẢN TRỊ NGƯỜI DÙNG
-- (Phân quyền, tạo login, user, role phù hợp)
--------------------------------------------------

-- A.Tạo các ROLE (nhóm người dùng) --
-- Nhóm Ban giám đốc
CREATE ROLE R_BanGiamDoc
GO
-- Nhóm Bộ phận thu ngân
CREATE ROLE R_ThuNgan
GO
-- Nhóm Bộ phận kinh doanh
CREATE ROLE R_KinhDoanh
GO
-- Nhóm Bộ phận kho
CREATE ROLE R_Kho
GO




-- B.Gán quyền cho từng nhóm  --
/* 1.Nhóm Ban giám đốc: được xem danh mục nhà sản xuất, nhà cung cấp, bảng giá */

GRANT CONTROL ON LK_HoaDon TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_ChiTietHoaDon TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_PhieuNhap TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_ChiTietPhieuNhap TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_NhanVien TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_KhachHang TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_Kho TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_SanPham TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_LoaiSanPham TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT CONTROL ON LK_NhaCungCap TO R_BanGiamDoc WITH GRANT OPTION;
GO
-- Thêm quyền thực thi Procedure cho Ban Giám Đốc
GRANT EXECUTE ON OBJECT::sp_TaoHoaDon TO R_BanGiamDoc WITH GRANT OPTION;
GO
GRANT EXECUTE ON OBJECT::sp_NhapHang TO R_BanGiamDoc WITH GRANT OPTION;
GO

/* 2.Nhóm Bộ phận thu ngân: được xem thông tin mặt hàng, bảng giá, thêm, cập nhật dữ liệu vào hóa đơn, chi tiết hóa đơn */
-- Xem mặt hàng
GRANT SELECT 
ON LK_SanPham 
TO R_ThuNgan;
GO

-- Thêm + cập nhật hóa đơn
GRANT INSERT, UPDATE 
ON LK_HoaDon 
TO R_ThuNgan;
GO

-- Thêm + cập nhật chi tiết hóa đơn
GRANT INSERT, UPDATE 
ON LK_ChiTietHoaDon 
TO R_ThuNgan;
GO

/* 3.Nhóm Bộ phận kinh doanh: được phép thêm, xóa, sửa thông tin khách hàng */
GRANT INSERT, DELETE, UPDATE 
ON LK_KhachHang 
TO R_KinhDoanh;
GO

/* 4.Nhóm Bộ phận kho: Thêm, xóa, sửa thông tin: mặt hàng, nhà cung cấp, lập phiếu nhập */
-- Mặt hàng
GRANT INSERT, DELETE, UPDATE 
ON LK_SanPham 
TO R_Kho
GO

-- Nhà cung cấp
GRANT INSERT, DELETE, UPDATE 
ON LK_NhaCungCap
TO R_Kho
GO


-- Lập phiếu nhập
GRANT INSERT, UPDATE
ON LK_PhieuNhap
TO R_Kho
GO

GRANT INSERT 
ON LK_ChiTietPhieuNhap 
TO R_Kho
GO

-- Quyền thực thi Procedure nhập hàng
GRANT EXECUTE 
ON OBJECT::sp_NhapHang 
TO R_Kho;
GO

-- C.Tạo LOGIN cho các nhân viên --
sp_addlogin 'Admin','ad@123'
go

sp_addlogin 'B','kho@123'
go

sp_addlogin 'C','tn@123'
go

sp_addlogin 'D','kd@123'
go

-- D.Tạo USER trong CSDL & Gán nhóm ROLE --
/* Nhóm Ban Giám Đốc*/
sp_adduser 'Admin','Admin'
go
sp_addrolemember 'R_BanGiamDoc','Admin'
go

/* Nhóm Bộ phận Thu Ngân*/
sp_adduser 'C','C'
go
sp_addrolemember 'R_ThuNgan','C'
go

/* Nhóm Bộ phận Kinh Doanh*/
sp_adduser 'D','D'
go
sp_addrolemember 'R_KinhDoanh','D'
go

/* Nhóm Bộ phận Kho*/ 
sp_adduser 'B','B'
go
sp_addrolemember 'R_Kho','B'
go