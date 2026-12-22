
USE FitDB;
GO
SET NOCOUNT ON;
GO


IF OBJECT_ID(N'dbo.Uyeler', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Uyeler
    (
        UyeID       INT IDENTITY(1,1) NOT NULL,
        Ad          NVARCHAR(50)      NOT NULL,
        Soyad       NVARCHAR(50)      NOT NULL,
        Telefon     NVARCHAR(20)      NOT NULL,
        Email       NVARCHAR(120)     NULL,
        DogumTarihi DATE              NULL,
        Cinsiyet    NVARCHAR(15)      NOT NULL CONSTRAINT DF_Uyeler_Cinsiyet DEFAULT N'Belirtilmedi',
        KayitTarihi DATETIME2(0)      NOT NULL CONSTRAINT DF_Uyeler_KayitTarihi DEFAULT SYSDATETIME(),
        Aktif       BIT               NOT NULL CONSTRAINT DF_Uyeler_Aktif DEFAULT 1,
        CONSTRAINT PK_Uyeler PRIMARY KEY CLUSTERED (UyeID),
        CONSTRAINT UQ_Uyeler_Telefon UNIQUE (Telefon),
        CONSTRAINT CK_Uyeler_Cinsiyet CHECK (Cinsiyet IN (N'Kadın', N'Erkek', N'Belirtilmedi'))
    );
END
GO


IF OBJECT_ID(N'dbo.UyelikPlanlari', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.UyelikPlanlari
    (
        PlanID    INT IDENTITY(1,1) NOT NULL,
        PlanAdi   NVARCHAR(60)      NOT NULL,
        SureAy    TINYINT           NOT NULL,
        Fiyat     DECIMAL(10,2)     NOT NULL,
        Aciklama  NVARCHAR(250)     NULL,
        Aktif     BIT               NOT NULL CONSTRAINT DF_Planlar_Aktif DEFAULT 1,
        CONSTRAINT PK_UyelikPlanlari PRIMARY KEY CLUSTERED (PlanID),
        CONSTRAINT UQ_Planlar_PlanAdi UNIQUE (PlanAdi),
        CONSTRAINT CK_Planlar_SureAy CHECK (SureAy BETWEEN 1 AND 36),
        CONSTRAINT CK_Planlar_Fiyat CHECK (Fiyat >= 0)
    );
END
GO


IF OBJECT_ID(N'dbo.Egitmenler', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Egitmenler
    (
        EgitmenID     INT IDENTITY(1,1) NOT NULL,
        Ad            NVARCHAR(50)      NOT NULL,
        Soyad         NVARCHAR(50)      NOT NULL,
        Uzmanlik      NVARCHAR(80)      NOT NULL,
        Telefon       NVARCHAR(20)      NULL,
        Maas          DECIMAL(10,2)     NOT NULL,
        IseGirisTarihi DATE             NOT NULL,
        Aktif         BIT               NOT NULL CONSTRAINT DF_Egitmenler_Aktif DEFAULT 1,
        CONSTRAINT PK_Egitmenler PRIMARY KEY CLUSTERED (EgitmenID),
        CONSTRAINT CK_Egitmenler_Maas CHECK (Maas >= 0)
    );
END
GO


IF OBJECT_ID(N'dbo.Dersler', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Dersler
    (
        DersID         INT IDENTITY(1,1) NOT NULL,
        DersAdi        NVARCHAR(80)      NOT NULL,
        EgitmenID      INT               NOT NULL,
        Salon          NVARCHAR(40)      NOT NULL,
        Kapasite       INT               NOT NULL,
        Gun            NVARCHAR(15)      NOT NULL,
        BaslangicSaati TIME(0)           NOT NULL,
        SureDk         INT               NOT NULL,
        Aktif          BIT               NOT NULL CONSTRAINT DF_Dersler_Aktif DEFAULT 1,
        CONSTRAINT PK_Dersler PRIMARY KEY CLUSTERED (DersID),
        CONSTRAINT FK_Dersler_Egitmenler FOREIGN KEY (EgitmenID)
            REFERENCES dbo.Egitmenler (EgitmenID),
        CONSTRAINT CK_Dersler_Kapasite CHECK (Kapasite BETWEEN 1 AND 100),
        CONSTRAINT CK_Dersler_Sure CHECK (SureDk BETWEEN 15 AND 180),
        CONSTRAINT CK_Dersler_Gun CHECK (Gun IN
            (N'Pazartesi', N'Salı', N'Çarşamba', N'Perşembe', N'Cuma', N'Cumartesi', N'Pazar'))
    );
END
GO


IF OBJECT_ID(N'dbo.Uyelikler', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Uyelikler
    (
        UyelikID        INT IDENTITY(1,1) NOT NULL,
        UyeID           INT               NOT NULL,
        PlanID          INT               NOT NULL,
        BaslangicTarihi DATE              NOT NULL,
        BitisTarihi     DATE              NOT NULL,
        Durum           NVARCHAR(20)      NOT NULL CONSTRAINT DF_Uyelikler_Durum DEFAULT N'Aktif',
        OlusturmaTarihi DATETIME2(0)      NOT NULL CONSTRAINT DF_Uyelikler_Olusturma DEFAULT SYSDATETIME(),
        CONSTRAINT PK_Uyelikler PRIMARY KEY CLUSTERED (UyelikID),
        CONSTRAINT FK_Uyelikler_Uyeler FOREIGN KEY (UyeID)
            REFERENCES dbo.Uyeler (UyeID) ON DELETE CASCADE,
        CONSTRAINT FK_Uyelikler_Planlar FOREIGN KEY (PlanID)
            REFERENCES dbo.UyelikPlanlari (PlanID),
        CONSTRAINT CK_Uyelikler_Tarih CHECK (BitisTarihi >= BaslangicTarihi),
        CONSTRAINT CK_Uyelikler_Durum CHECK (Durum IN
            (N'Aktif', N'Beklemede', N'İptal', N'Süresi Doldu'))
    );
END
GO


IF OBJECT_ID(N'dbo.Odemeler', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Odemeler
    (
        OdemeID      INT IDENTITY(1,1) NOT NULL,
        UyelikID     INT               NOT NULL,
        Tutar        DECIMAL(10,2)     NOT NULL,
        OdemeTarihi  DATETIME2(0)      NOT NULL CONSTRAINT DF_Odemeler_Tarih DEFAULT SYSDATETIME(),
        OdemeYontemi NVARCHAR(20)      NOT NULL,
        Aciklama     NVARCHAR(250)     NULL,
        CONSTRAINT PK_Odemeler PRIMARY KEY CLUSTERED (OdemeID),
        CONSTRAINT FK_Odemeler_Uyelikler FOREIGN KEY (UyelikID)
            REFERENCES dbo.Uyelikler (UyelikID) ON DELETE CASCADE,
        CONSTRAINT CK_Odemeler_Tutar CHECK (Tutar > 0),
        CONSTRAINT CK_Odemeler_Yontem CHECK (OdemeYontemi IN
            (N'Nakit', N'Kredi Kartı', N'Havale', N'Online'))
    );
END
GO


IF OBJECT_ID(N'dbo.DersKayitlari', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DersKayitlari
    (
        KayitID     INT IDENTITY(1,1) NOT NULL,
        UyeID       INT               NOT NULL,
        DersID      INT               NOT NULL,
        KayitTarihi DATETIME2(0)      NOT NULL CONSTRAINT DF_Kayitlar_Tarih DEFAULT SYSDATETIME(),
        CONSTRAINT PK_DersKayitlari PRIMARY KEY CLUSTERED (KayitID),
        CONSTRAINT FK_Kayitlar_Uyeler FOREIGN KEY (UyeID)
            REFERENCES dbo.Uyeler (UyeID) ON DELETE CASCADE,
        CONSTRAINT FK_Kayitlar_Dersler FOREIGN KEY (DersID)
            REFERENCES dbo.Dersler (DersID) ON DELETE CASCADE,
        CONSTRAINT UQ_Kayitlar_UyeDers UNIQUE (UyeID, DersID)
    );
END
GO


IF OBJECT_ID(N'dbo.DenetimKaydi', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DenetimKaydi
    (
        DenetimID INT IDENTITY(1,1) NOT NULL,
        TabloAdi  NVARCHAR(50)      NOT NULL,
        Islem     NVARCHAR(20)      NOT NULL,
        KayitID   INT               NULL,
        Aciklama  NVARCHAR(400)     NULL,
        Kullanici NVARCHAR(100)     NOT NULL CONSTRAINT DF_Denetim_Kullanici DEFAULT SUSER_SNAME(),
        Tarih     DATETIME2(0)      NOT NULL CONSTRAINT DF_Denetim_Tarih DEFAULT SYSDATETIME(),
        CONSTRAINT PK_DenetimKaydi PRIMARY KEY CLUSTERED (DenetimID)
    );
END
GO

IF OBJECT_ID(N'dbo.Supplementler', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Supplementler
    (
        SupplementID INT IDENTITY(1,1) NOT NULL,
        Ad           NVARCHAR(80)      NOT NULL,
        Marka        NVARCHAR(50)      NOT NULL,
        Kategori     NVARCHAR(30)      NOT NULL,
        Miktar       INT               NOT NULL,
        Fiyat        DECIMAL(10,2)     NOT NULL,
        Stok         INT               NOT NULL CONSTRAINT DF_Supplementler_Stok DEFAULT 0,
        Aktif        BIT               NOT NULL CONSTRAINT DF_Supplementler_Aktif DEFAULT 1,
        CONSTRAINT PK_Supplementler PRIMARY KEY CLUSTERED (SupplementID),
        CONSTRAINT UQ_Supplementler_AdMarka UNIQUE (Ad, Marka),
        CONSTRAINT CK_Supplementler_Kategori CHECK (Kategori IN
            (N'Protein', N'Kreatin', N'Amino Asit', N'Vitamin', N'Pre-Workout', N'Yağ Yakıcı', N'Enerji Barı')),
        CONSTRAINT CK_Supplementler_Miktar CHECK (Miktar BETWEEN 10 AND 10000),
        CONSTRAINT CK_Supplementler_Fiyat CHECK (Fiyat > 0),
        CONSTRAINT CK_Supplementler_Stok CHECK (Stok >= 0)
    );
END
GO

IF OBJECT_ID(N'dbo.SupplementSatislari', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SupplementSatislari
    (
        SatisID      INT IDENTITY(1,1) NOT NULL,
        SupplementID INT               NOT NULL,
        UyeID        INT               NOT NULL,
        Adet         INT               NOT NULL,
        BirimFiyat   DECIMAL(10,2)     NOT NULL,
        ToplamTutar  DECIMAL(10,2)     NOT NULL,
        SatisTarihi  DATETIME2(0)      NOT NULL CONSTRAINT DF_SupplementSatis_Tarih DEFAULT SYSDATETIME(),
        CONSTRAINT PK_SupplementSatislari PRIMARY KEY CLUSTERED (SatisID),
        CONSTRAINT FK_SupplementSatis_Supplementler FOREIGN KEY (SupplementID)
            REFERENCES dbo.Supplementler (SupplementID),
        CONSTRAINT FK_SupplementSatis_Uyeler FOREIGN KEY (UyeID)
            REFERENCES dbo.Uyeler (UyeID) ON DELETE CASCADE,
        CONSTRAINT CK_SupplementSatis_Adet CHECK (Adet BETWEEN 1 AND 100),
        CONSTRAINT CK_SupplementSatis_BirimFiyat CHECK (BirimFiyat > 0),
        CONSTRAINT CK_SupplementSatis_Toplam CHECK (ToplamTutar > 0)
    );
END
GO

PRINT N'Tablolar hazır.';
GO
