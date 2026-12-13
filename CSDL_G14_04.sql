-- Chay toan bo file bang SQL Server (SSMS hoac VS Code MSSQL).
USE master;
GO
IF DB_ID(N'CSDL_G14_04') IS NULL
    EXEC(N'CREATE DATABASE [CSDL_G14_04]');
GO
USE [CSDL_G14_04];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF OBJECT_ID(N'dbo.NhanSu', N'U') IS NOT NULL
    THROW 50000, N'Database CSDL_G14_04 da ton tai bang dbo.NhanSu. Vui long xoa DB cu truoc khi chay lai script.', 1;
GO

-- ============================================================================
-- PHAN 1: KHOI TAO CAU TRUC 14 BANG & RANG BUOC (THEO G14_04_script)
-- ============================================================================
BEGIN TRANSACTION;

CREATE TABLE dbo.PhongThiNghiem (
    MaPhong INT IDENTITY(1,1) PRIMARY KEY,
    TenPhong NVARCHAR(150) NOT NULL UNIQUE,
    ViTri NVARCHAR(200) NOT NULL,
    MoTa NVARCHAR(500) NULL
);

CREATE TABLE dbo.NhanSu (
    MaNhanSu INT IDENTITY(1,1) PRIMARY KEY,
    MaDinhDanh VARCHAR(20) NOT NULL CONSTRAINT UQ__NhanSu__MaDinhDanh UNIQUE,
    Ho NVARCHAR(30) NOT NULL,
    Ten NVARCHAR(30) NOT NULL,
    Email VARCHAR(100) NOT NULL CONSTRAINT UQ__NhanSu__email UNIQUE,
    SoDienThoai VARCHAR(15) NULL,
    LoaiNhanSu VARCHAR(20) NOT NULL CONSTRAINT CK__NhanSu__LoaiNhanSu CHECK (LoaiNhanSu IN ('SinhVien', 'GiangVien', 'KyThuatVien')),
    DonVi_KhoaBM NVARCHAR(50) NOT NULL,
    DangHoatDong BIT NOT NULL DEFAULT (1),
    NgayHetHan DATE NULL
);

CREATE TABLE dbo.ChungChi (
    MaChungChi INT IDENTITY(1,1) PRIMARY KEY,
    TenChungChi NVARCHAR(150) NOT NULL UNIQUE,
    MoTa NVARCHAR(500) NULL
);

CREATE TABLE dbo.NhanSu_ChungChi (
    MaNhanSu INT NOT NULL REFERENCES dbo.NhanSu(MaNhanSu),
    MaChungChi INT NOT NULL REFERENCES dbo.ChungChi(MaChungChi),
    NgayCap DATE NOT NULL,
    NgayHetHan DATE NOT NULL,
    BiThuHoi BIT NOT NULL DEFAULT (0),
    PRIMARY KEY (MaNhanSu, MaChungChi, NgayCap),
    CHECK (NgayHetHan >= NgayCap)
);

CREATE TABLE dbo.QuyenTruyCap (
    MaQuyen INT IDENTITY(1,1) PRIMARY KEY,
    MaNhanSu INT NOT NULL REFERENCES dbo.NhanSu(MaNhanSu),
    MaPhong INT NOT NULL REFERENCES dbo.PhongThiNghiem(MaPhong),
    TuNgay DATETIME2(7) NOT NULL,
    DenNgay DATETIME2(7) NOT NULL,
    BiThuHoi BIT NOT NULL DEFAULT (0),
    CHECK (DenNgay > TuNgay)
);

CREATE TABLE dbo.NhatKyRaVao (
    MaNhatKy INT IDENTITY(1,1) PRIMARY KEY,
    MaQuyen INT NOT NULL REFERENCES dbo.QuyenTruyCap(MaQuyen),
    ThoiGianVao DATETIME2(7) NOT NULL,
    ThoiGianRa DATETIME2(7) NULL,
    CHECK (ThoiGianRa >= ThoiGianVao)
);

CREATE TABLE dbo.KhoanTaiTro (
    MaTaiTro INT IDENTITY(1,1) PRIMARY KEY,
    TenKhoanTaiTro NVARCHAR(200) NOT NULL,
    DonViTaiTro NVARCHAR(200) NOT NULL,
    TongKinhPhi DECIMAL(18,2) NOT NULL CHECK (TongKinhPhi > 0),
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    CHECK (NgayKetThuc >= NgayBatDau)
);

CREATE TABLE dbo.DuAnNghienCuu (
    MaDuAn INT IDENTITY(1,1) PRIMARY KEY,
    TenDuAn NVARCHAR(200) NOT NULL,
    MaChuNhiem INT NOT NULL REFERENCES dbo.NhanSu(MaNhanSu),
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NULL,
    TrangThai VARCHAR(20) NOT NULL CHECK (TrangThai IN ('ChuaBatDau', 'DangThucHien', 'HoanThanh', 'TamDung')),
    CHECK (NgayKetThuc >= NgayBatDau)
);

CREATE TABLE dbo.TaiTro_DuAn (
    MaTaiTro INT NOT NULL REFERENCES dbo.KhoanTaiTro(MaTaiTro),
    MaDuAn INT NOT NULL REFERENCES dbo.DuAnNghienCuu(MaDuAn),
    SoTienPhanBo DECIMAL(18,2) NOT NULL CHECK (SoTienPhanBo > 0),
    PRIMARY KEY (MaTaiTro, MaDuAn)
);

CREATE TABLE dbo.ThanhVienDuAn (
    MaDuAn INT NOT NULL REFERENCES dbo.DuAnNghienCuu(MaDuAn),
    MaNhanSu INT NOT NULL REFERENCES dbo.NhanSu(MaNhanSu),
    NgayThamGia DATE NOT NULL,
    VaiTro VARCHAR(20) NOT NULL CHECK (VaiTro IN ('NghienCuuVien', 'TroLy', 'KyThuat')),
    PRIMARY KEY (MaDuAn, MaNhanSu)
);

CREATE TABLE dbo.ThietBi (
    MaThietBi INT IDENTITY(1,1) PRIMARY KEY,
    TenThietBi NVARCHAR(150) NOT NULL,
    MaPhong INT NOT NULL REFERENCES dbo.PhongThiNghiem(MaPhong),
    NgayDuaVaoSuDung DATE NOT NULL,
    TinhTrang VARCHAR(20) NOT NULL CHECK (TinhTrang IN ('SuDungDuoc', 'BaoTri', 'NgungSuDung'))
);

CREATE TABLE dbo.MuonTraThietBi (
    MaLuotMuon INT IDENTITY(1,1) PRIMARY KEY,
    MaThietBi INT NOT NULL REFERENCES dbo.ThietBi(MaThietBi),
    MaNhanSu INT NOT NULL REFERENCES dbo.NhanSu(MaNhanSu),
    ThoiGianMuon DATETIME2(7) NOT NULL,
    HanTra DATETIME2(7) NOT NULL,
    ThoiGianTra DATETIME2(7) NULL,
    CHECK (HanTra > ThoiGianMuon),
    CHECK (ThoiGianTra >= ThoiGianMuon)
);

CREATE UNIQUE NONCLUSTERED INDEX UX_MuonTraThietBi_DangMuon
    ON dbo.MuonTraThietBi(MaThietBi) WHERE ThoiGianTra IS NULL;

CREATE TABLE dbo.HoaChat (
    MaHoaChat INT IDENTITY(1,1) PRIMARY KEY,
    TenHoaChat NVARCHAR(150) NOT NULL,
    MaPhong INT NOT NULL REFERENCES dbo.PhongThiNghiem(MaPhong),
    DonViTinh VARCHAR(3) NOT NULL CHECK (DonViTinh IN ('g', 'ml', 'mol')),
    SoLuongTon DECIMAL(18,3) NOT NULL CHECK (SoLuongTon >= 0),
    NguongToiThieu DECIMAL(18,3) NOT NULL CHECK (NguongToiThieu >= 0),
    LaNguyHiem BIT NOT NULL,
    DieuKienBaoQuan NVARCHAR(300) NOT NULL,
    MaChungChiBatBuoc INT NULL REFERENCES dbo.ChungChi(MaChungChi),
    UNIQUE (MaPhong, TenHoaChat),
    CHECK (LaNguyHiem = 0 OR MaChungChiBatBuoc IS NOT NULL)
);

CREATE TABLE dbo.XuatHoaChat (
    MaLuotXuat INT IDENTITY(1,1) PRIMARY KEY,
    MaHoaChat INT NOT NULL REFERENCES dbo.HoaChat(MaHoaChat),
    MaNhanSu INT NOT NULL REFERENCES dbo.NhanSu(MaNhanSu),
    ThoiGianXuat DATETIME2(7) NOT NULL,
    SoLuongXuat DECIMAL(18,3) NOT NULL CHECK (SoLuongXuat > 0),
    MucDich NVARCHAR(300) NOT NULL
);

COMMIT TRANSACTION;

-- ============================================================================
-- PHAN 2: TRIGGER NGHIEP VU THEO kehoach.md
-- ============================================================================
GO

-- Xuat hoa chat: validate toan bo batch, sau do tru ton trong cung transaction.
CREATE OR ALTER TRIGGER dbo.TR_XuatHoaChat_Insert
ON dbo.XuatHoaChat
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN dbo.NhanSu ns ON ns.MaNhanSu = i.MaNhanSu
        WHERE ns.MaNhanSu IS NULL OR ns.DangHoatDong = 0
    )
        THROW 51001, N'Nguoi nhan hoa chat khong ton tai hoac da ngung hoat dong.', 1;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.HoaChat hc ON hc.MaHoaChat = i.MaHoaChat
        WHERE hc.MaChungChiBatBuoc IS NOT NULL
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.NhanSu_ChungChi nsc
              WHERE nsc.MaNhanSu = i.MaNhanSu
                AND nsc.MaChungChi = hc.MaChungChiBatBuoc
                AND nsc.BiThuHoi = 0
                AND nsc.NgayCap <= CONVERT(date, i.ThoiGianXuat)
                AND nsc.NgayHetHan >= CONVERT(date, i.ThoiGianXuat)
          )
    )
        THROW 51002, N'Nguoi nhan khong co chung chi hop le tai thoi diem xuat.', 1;

    DECLARE @TongTheoHoaChat TABLE (
        MaHoaChat INT PRIMARY KEY,
        TongXuat DECIMAL(38,3) NOT NULL
    );

    INSERT INTO @TongTheoHoaChat (MaHoaChat, TongXuat)
    SELECT MaHoaChat, SUM(SoLuongXuat)
    FROM inserted
    GROUP BY MaHoaChat;

    -- UPDATE giu khoa tren cac dong hoa chat den het transaction, ngan xuat dong thoi qua ton.
    UPDATE hc WITH (UPDLOCK, HOLDLOCK)
       SET hc.SoLuongTon = hc.SoLuongTon - t.TongXuat
    FROM dbo.HoaChat hc
    JOIN @TongTheoHoaChat t ON t.MaHoaChat = hc.MaHoaChat
    WHERE hc.SoLuongTon >= t.TongXuat;

    IF @@ROWCOUNT <> (SELECT COUNT(*) FROM @TongTheoHoaChat)
        THROW 51003, N'Ton kho hoa chat khong du cho tong luong xuat.', 1;
END;
GO

-- Khong cho sua/xoa lich su xuat truc tiep; trigger INSERT o tren van duoc phep.
CREATE OR ALTER TRIGGER dbo.TR_XuatHoaChat_BlockHistoryEdit
ON dbo.XuatHoaChat
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted) OR EXISTS (SELECT 1 FROM deleted)
        THROW 51004, N'Lich su xuat hoa chat khong duoc sua hoac xoa truc tiep.', 1;
END;
GO

-- Nhat ky: chi kiem tra quyen/nhan su khi them hoac thay doi thong tin luc vao.
-- Cap nhat rieng ThoiGianRa van duoc chap nhan sau khi quyen het han.
CREATE OR ALTER TRIGGER dbo.TR_NhatKyRaVao_Validate
ON dbo.NhatKyRaVao
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN deleted d ON d.MaNhatKy = i.MaNhatKy
        WHERE d.MaNhatKy IS NULL
           OR d.MaQuyen <> i.MaQuyen
           OR d.ThoiGianVao <> i.ThoiGianVao
    )
    AND EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN deleted d ON d.MaNhatKy = i.MaNhatKy
        JOIN dbo.QuyenTruyCap q ON q.MaQuyen = i.MaQuyen
        JOIN dbo.NhanSu ns ON ns.MaNhanSu = q.MaNhanSu
        WHERE (d.MaNhatKy IS NULL OR d.MaQuyen <> i.MaQuyen OR d.ThoiGianVao <> i.ThoiGianVao)
          AND (ns.DangHoatDong = 0 OR q.BiThuHoi = 1
               OR i.ThoiGianVao < q.TuNgay OR i.ThoiGianVao >= q.DenNgay)
    )
        THROW 51010, N'Nhat ky vao khong hop le: nhan su hoac quyen truy cap khong hop le tai thoi diem vao.', 1;
END;
GO

-- Muon thiet bi: chi validate nguoi/thiet bi khi tao hoac doi thong tin muon.
-- Cap nhat ThoiGianTra duoc phep ke ca khi nhan su da nghi hoac thiet bi dang bao tri.
CREATE OR ALTER TRIGGER dbo.TR_MuonTraThietBi_Validate
ON dbo.MuonTraThietBi
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN deleted d ON d.MaLuotMuon = i.MaLuotMuon
        JOIN dbo.NhanSu ns ON ns.MaNhanSu = i.MaNhanSu
        JOIN dbo.ThietBi tb ON tb.MaThietBi = i.MaThietBi
        WHERE (d.MaLuotMuon IS NULL OR d.MaThietBi <> i.MaThietBi
               OR d.MaNhanSu <> i.MaNhanSu OR d.ThoiGianMuon <> i.ThoiGianMuon
               OR d.HanTra <> i.HanTra)
          AND (ns.DangHoatDong = 0 OR tb.TinhTrang <> 'SuDungDuoc')
    )
        THROW 51020, N'Chi nhan su dang hoat dong duoc muon thiet bi dang su dung duoc.', 1;
END;
GO

-- Chu nhiem phai la giang vien va khong duoc dong thoi nam trong danh sach thanh vien.
CREATE OR ALTER TRIGGER dbo.TR_DuAnNghienCuu_Validate
ON dbo.DuAnNghienCuu
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.NhanSu ns ON ns.MaNhanSu = i.MaChuNhiem
        WHERE ns.LoaiNhanSu <> 'GiangVien'
    )
        THROW 51030, N'Chu nhiem du an phai la giang vien.', 1;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.ThanhVienDuAn tv ON tv.MaDuAn = i.MaDuAn AND tv.MaNhanSu = i.MaChuNhiem
    )
        THROW 51031, N'Chu nhiem du an khong duoc dong thoi la thanh vien du an.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_NhanSu_ProjectRole_Validate
ON dbo.NhanSu
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(LoaiNhanSu) AND EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.DuAnNghienCuu da ON da.MaChuNhiem = i.MaNhanSu
        WHERE i.LoaiNhanSu <> 'GiangVien'
    )
        THROW 51032, N'Nhan su dang la chu nhiem du an phai tiep tuc co loai GiangVien.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_ThanhVienDuAn_Validate
ON dbo.ThanhVienDuAn
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted tv
        JOIN dbo.DuAnNghienCuu da ON da.MaDuAn = tv.MaDuAn AND da.MaChuNhiem = tv.MaNhanSu
    )
        THROW 51033, N'Chu nhiem du an khong duoc them vao bang thanh vien.', 1;
END;
GO

-- Phan bo: khoa dong tai tro truoc khi tinh tong, de cac giao dich dong thoi khong vuot kinh phi.
CREATE OR ALTER TRIGGER dbo.TR_TaiTro_DuAn_Validate
ON dbo.TaiTro_DuAn
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TaiTroBiAnhHuong TABLE (MaTaiTro INT PRIMARY KEY);
    INSERT INTO @TaiTroBiAnhHuong (MaTaiTro)
    SELECT MaTaiTro FROM inserted
    UNION
    SELECT MaTaiTro FROM deleted;

    DECLARE @Khoa INT;
    SELECT @Khoa = COUNT(*)
    FROM dbo.KhoanTaiTro kt WITH (UPDLOCK, HOLDLOCK)
    JOIN @TaiTroBiAnhHuong a ON a.MaTaiTro = kt.MaTaiTro;

    IF EXISTS (
        SELECT 1
        FROM @TaiTroBiAnhHuong a
        JOIN dbo.KhoanTaiTro kt ON kt.MaTaiTro = a.MaTaiTro
        CROSS APPLY (
            SELECT COALESCE(SUM(td.SoTienPhanBo), 0) AS TongPhanBo
            FROM dbo.TaiTro_DuAn td
            WHERE td.MaTaiTro = a.MaTaiTro
        ) s
        WHERE s.TongPhanBo > kt.TongKinhPhi
    )
        THROW 51040, N'Tong phan bo cua khoan tai tro vuot qua tong kinh phi.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_KhoanTaiTro_ValidateReducedBudget
ON dbo.KhoanTaiTro
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        CROSS APPLY (
            SELECT COALESCE(SUM(td.SoTienPhanBo), 0) AS TongPhanBo
            FROM dbo.TaiTro_DuAn td
            WHERE td.MaTaiTro = i.MaTaiTro
        ) s
        WHERE s.TongPhanBo > i.TongKinhPhi
    )
        THROW 51041, N'Khong the giam tong kinh phi thap hon so tien da phan bo.', 1;
END;
GO
