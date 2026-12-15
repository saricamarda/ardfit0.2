
USE ArdFitDB;
GO
SET NOCOUNT ON;
GO


CREATE OR ALTER PROCEDURE dbo.sp_Uye_Ekle
    @Ad         NVARCHAR(50),
    @Soyad      NVARCHAR(50),
    @Telefon    NVARCHAR(20),
    @Email      NVARCHAR(120) = NULL,
    @DogumTarihi DATE         = NULL,
    @Cinsiyet   NVARCHAR(15)  = N'Belirtilmedi',
    @Aktif      BIT           = 1
AS
BEGIN
    SET NOCOUNT ON;

    IF LTRIM(RTRIM(ISNULL(@Ad, N''))) = N'' OR LTRIM(RTRIM(ISNULL(@Soyad, N''))) = N''
        THROW 50001, N'Ad ve soyad alanları zorunludur.', 1;
    IF LTRIM(RTRIM(ISNULL(@Telefon, N''))) = N''
        THROW 50002, N'Telefon numarası zorunludur.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Uyeler WHERE Telefon = @Telefon)
        THROW 50003, N'Bu telefon numarası zaten kayıtlı.', 1;

    INSERT INTO dbo.Uyeler (Ad, Soyad, Telefon, Email, DogumTarihi, Cinsiyet, Aktif)
    VALUES (@Ad, @Soyad, @Telefon, NULLIF(@Email, N''), @DogumTarihi, @Cinsiyet, @Aktif);

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uye_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  UyeID,
            Ad,
            Soyad,
            Ad + N' ' + Soyad AS AdSoyad,
            Telefon,
            Email,
            DogumTarihi,
            Cinsiyet,
            KayitTarihi,
            Aktif
    FROM dbo.Uyeler
    WHERE ISNULL(@Arama, N'') = N''
       OR Ad      LIKE N'%' + @Arama + N'%'
       OR Soyad   LIKE N'%' + @Arama + N'%'
       OR Telefon LIKE N'%' + @Arama + N'%'
       OR Email   LIKE N'%' + @Arama + N'%'
    ORDER BY Ad, Soyad;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uye_Getir
    @UyeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Uyeler WHERE UyeID = @UyeID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uye_Guncelle
    @UyeID      INT,
    @Ad         NVARCHAR(50),
    @Soyad      NVARCHAR(50),
    @Telefon    NVARCHAR(20),
    @Email      NVARCHAR(120) = NULL,
    @DogumTarihi DATE         = NULL,
    @Cinsiyet   NVARCHAR(15)  = N'Belirtilmedi',
    @Aktif      BIT           = 1
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @UyeID)
        THROW 50004, N'Güncellenecek üye bulunamadı.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Uyeler WHERE Telefon = @Telefon AND UyeID <> @UyeID)
        THROW 50003, N'Bu telefon numarası başka bir üyede kayıtlı.', 1;

    UPDATE dbo.Uyeler
       SET Ad = @Ad, Soyad = @Soyad, Telefon = @Telefon,
           Email = NULLIF(@Email, N''), DogumTarihi = @DogumTarihi,
           Cinsiyet = @Cinsiyet, Aktif = @Aktif
     WHERE UyeID = @UyeID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uye_Sil
    @UyeID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @UyeID)
        THROW 50004, N'Silinecek üye bulunamadı.', 1;

    DELETE FROM dbo.Uyeler WHERE UyeID = @UyeID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uye_Kombo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UyeID,
           Ad + N' ' + Soyad + CASE WHEN Aktif = 0 THEN N' (Pasif)' ELSE N'' END AS AdSoyad
    FROM dbo.Uyeler
    ORDER BY Ad, Soyad;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Plan_Ekle
    @PlanAdi  NVARCHAR(60),
    @SureAy   TINYINT,
    @Fiyat    DECIMAL(10,2),
    @Aciklama NVARCHAR(250) = NULL,
    @Aktif    BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF LTRIM(RTRIM(ISNULL(@PlanAdi, N''))) = N''
        THROW 50010, N'Plan adı zorunludur.', 1;
    IF EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanAdi = @PlanAdi)
        THROW 50011, N'Bu isimde bir plan zaten var.', 1;

    INSERT INTO dbo.UyelikPlanlari (PlanAdi, SureAy, Fiyat, Aciklama, Aktif)
    VALUES (@PlanAdi, @SureAy, @Fiyat, NULLIF(@Aciklama, N''), @Aktif);

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Plan_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PlanID, PlanAdi, SureAy, Fiyat, Aciklama, Aktif
    FROM dbo.UyelikPlanlari
    WHERE ISNULL(@Arama, N'') = N''
       OR PlanAdi LIKE N'%' + @Arama + N'%'
    ORDER BY Fiyat;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Plan_Getir
    @PlanID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.UyelikPlanlari WHERE PlanID = @PlanID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Plan_Guncelle
    @PlanID   INT,
    @PlanAdi  NVARCHAR(60),
    @SureAy   TINYINT,
    @Fiyat    DECIMAL(10,2),
    @Aciklama NVARCHAR(250) = NULL,
    @Aktif    BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanID = @PlanID)
        THROW 50012, N'Güncellenecek plan bulunamadı.', 1;
    IF EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanAdi = @PlanAdi AND PlanID <> @PlanID)
        THROW 50011, N'Bu isimde başka bir plan var.', 1;

    UPDATE dbo.UyelikPlanlari
       SET PlanAdi = @PlanAdi, SureAy = @SureAy, Fiyat = @Fiyat,
           Aciklama = NULLIF(@Aciklama, N''), Aktif = @Aktif
     WHERE PlanID = @PlanID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Plan_Sil
    @PlanID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanID = @PlanID)
        THROW 50012, N'Silinecek plan bulunamadı.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE PlanID = @PlanID)
        THROW 50013, N'Bu plana bağlı üyelikler var. Önce üyelikleri silin.', 1;

    DELETE FROM dbo.UyelikPlanlari WHERE PlanID = @PlanID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Plan_Kombo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PlanID,
           PlanAdi + N' · ' + CONVERT(NVARCHAR(10), SureAy) + N' ay · ' +
           CONVERT(NVARCHAR(20), CAST(Fiyat AS DECIMAL(10,0))) + N' ₺' +
           CASE WHEN Aktif = 0 THEN N' (Pasif)' ELSE N'' END AS Etiket
    FROM dbo.UyelikPlanlari
    ORDER BY Fiyat;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Egitmen_Ekle
    @Ad       NVARCHAR(50),
    @Soyad    NVARCHAR(50),
    @Uzmanlik NVARCHAR(80),
    @Telefon  NVARCHAR(20)  = NULL,
    @Maas     DECIMAL(10,2),
    @IseGirisTarihi DATE,
    @Aktif    BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF LTRIM(RTRIM(ISNULL(@Ad, N''))) = N'' OR LTRIM(RTRIM(ISNULL(@Soyad, N''))) = N''
        THROW 50020, N'Eğitmen adı ve soyadı zorunludur.', 1;

    INSERT INTO dbo.Egitmenler (Ad, Soyad, Uzmanlik, Telefon, Maas, IseGirisTarihi, Aktif)
    VALUES (@Ad, @Soyad, @Uzmanlik, NULLIF(@Telefon, N''), @Maas, @IseGirisTarihi, @Aktif);

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Egitmen_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT EgitmenID, Ad, Soyad, Ad + N' ' + Soyad AS AdSoyad,
           Uzmanlik, Telefon, Maas, IseGirisTarihi, Aktif
    FROM dbo.Egitmenler
    WHERE ISNULL(@Arama, N'') = N''
       OR Ad LIKE N'%' + @Arama + N'%'
       OR Soyad LIKE N'%' + @Arama + N'%'
       OR Uzmanlik LIKE N'%' + @Arama + N'%'
    ORDER BY Ad, Soyad;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Egitmen_Getir
    @EgitmenID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Egitmenler WHERE EgitmenID = @EgitmenID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Egitmen_Guncelle
    @EgitmenID INT,
    @Ad        NVARCHAR(50),
    @Soyad     NVARCHAR(50),
    @Uzmanlik  NVARCHAR(80),
    @Telefon   NVARCHAR(20) = NULL,
    @Maas      DECIMAL(10,2),
    @IseGirisTarihi DATE,
    @Aktif     BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Egitmenler WHERE EgitmenID = @EgitmenID)
        THROW 50021, N'Güncellenecek eğitmen bulunamadı.', 1;

    UPDATE dbo.Egitmenler
       SET Ad = @Ad, Soyad = @Soyad, Uzmanlik = @Uzmanlik,
           Telefon = NULLIF(@Telefon, N''), Maas = @Maas,
           IseGirisTarihi = @IseGirisTarihi, Aktif = @Aktif
     WHERE EgitmenID = @EgitmenID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Egitmen_Sil
    @EgitmenID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Egitmenler WHERE EgitmenID = @EgitmenID)
        THROW 50021, N'Silinecek eğitmen bulunamadı.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Dersler WHERE EgitmenID = @EgitmenID)
        THROW 50022, N'Bu eğitmene atanmış dersler var. Önce dersleri silin veya eğitmeni pasife alın.', 1;

    DELETE FROM dbo.Egitmenler WHERE EgitmenID = @EgitmenID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Egitmen_Kombo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT EgitmenID,
           Ad + N' ' + Soyad + N' · ' + Uzmanlik +
           CASE WHEN Aktif = 0 THEN N' (Pasif)' ELSE N'' END AS Etiket
    FROM dbo.Egitmenler
    ORDER BY Ad, Soyad;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Ders_Ekle
    @DersAdi        NVARCHAR(80),
    @EgitmenID      INT,
    @Salon          NVARCHAR(40),
    @Kapasite       INT,
    @Gun            NVARCHAR(15),
    @BaslangicSaati TIME(0),
    @SureDk         INT,
    @Aktif          BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF LTRIM(RTRIM(ISNULL(@DersAdi, N''))) = N''
        THROW 50030, N'Ders adı zorunludur.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Egitmenler WHERE EgitmenID = @EgitmenID)
        THROW 50031, N'Seçilen eğitmen bulunamadı.', 1;

    INSERT INTO dbo.Dersler (DersAdi, EgitmenID, Salon, Kapasite, Gun, BaslangicSaati, SureDk, Aktif)
    VALUES (@DersAdi, @EgitmenID, @Salon, @Kapasite, @Gun, @BaslangicSaati, @SureDk, @Aktif);

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Ders_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  d.DersID, d.DersAdi, d.EgitmenID,
            e.Ad + N' ' + e.Soyad AS EgitmenAdSoyad,
            d.Salon, d.Kapasite, d.Gun, d.BaslangicSaati, d.SureDk, d.Aktif,
            (SELECT COUNT(*) FROM dbo.DersKayitlari k WHERE k.DersID = d.DersID) AS Kayitli
    FROM dbo.Dersler d
    INNER JOIN dbo.Egitmenler e ON e.EgitmenID = d.EgitmenID
    WHERE ISNULL(@Arama, N'') = N''
       OR d.DersAdi LIKE N'%' + @Arama + N'%'
       OR e.Ad LIKE N'%' + @Arama + N'%'
       OR e.Soyad LIKE N'%' + @Arama + N'%'
    ORDER BY d.Gun, d.BaslangicSaati;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Ders_Getir
    @DersID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Dersler WHERE DersID = @DersID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Ders_Guncelle
    @DersID         INT,
    @DersAdi        NVARCHAR(80),
    @EgitmenID      INT,
    @Salon          NVARCHAR(40),
    @Kapasite       INT,
    @Gun            NVARCHAR(15),
    @BaslangicSaati TIME(0),
    @SureDk         INT,
    @Aktif          BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @DersID)
        THROW 50032, N'Güncellenecek ders bulunamadı.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Egitmenler WHERE EgitmenID = @EgitmenID)
        THROW 50031, N'Seçilen eğitmen bulunamadı.', 1;

    UPDATE dbo.Dersler
       SET DersAdi = @DersAdi, EgitmenID = @EgitmenID, Salon = @Salon,
           Kapasite = @Kapasite, Gun = @Gun, BaslangicSaati = @BaslangicSaati,
           SureDk = @SureDk, Aktif = @Aktif
     WHERE DersID = @DersID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Ders_Sil
    @DersID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @DersID)
        THROW 50032, N'Silinecek ders bulunamadı.', 1;

    
    DELETE FROM dbo.Dersler WHERE DersID = @DersID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Ders_Kombo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DersID,
           DersAdi + N' · ' + Gun + N' ' + CONVERT(NVARCHAR(5), BaslangicSaati, 108) +
           CASE WHEN Aktif = 0 THEN N' (Pasif)' ELSE N'' END AS Etiket
    FROM dbo.Dersler
    ORDER BY Gun, BaslangicSaati;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Uyelik_Ekle
    @UyeID           INT,
    @PlanID          INT,
    @BaslangicTarihi DATE = NULL,
    @Durum           NVARCHAR(20) = N'Aktif'
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @UyeID)
        THROW 50040, N'Seçilen üye bulunamadı.', 1;

    DECLARE @SureAy TINYINT;
    SELECT @SureAy = SureAy FROM dbo.UyelikPlanlari WHERE PlanID = @PlanID AND Aktif = 1;
    IF @SureAy IS NULL
        THROW 50041, N'Seçilen üyelik planı aktif değil.', 1;

    IF @BaslangicTarihi IS NULL
        SET @BaslangicTarihi = CAST(GETDATE() AS DATE);

    DECLARE @BitisTarihi DATE = DATEADD(MONTH, @SureAy, @BaslangicTarihi);

    IF @Durum = N'Aktif' AND @BitisTarihi < CAST(GETDATE() AS DATE)
        SET @Durum = N'Süresi Doldu';

    INSERT INTO dbo.Uyelikler (UyeID, PlanID, BaslangicTarihi, BitisTarihi, Durum)
    VALUES (@UyeID, @PlanID, @BaslangicTarihi, @BitisTarihi, @Durum);

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uyelik_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  u.UyelikID, u.UyeID,
            m.Ad + N' ' + m.Soyad AS UyeAdSoyad,
            u.PlanID, p.PlanAdi,
            u.BaslangicTarihi, u.BitisTarihi, u.Durum,
            DATEDIFF(DAY, CAST(GETDATE() AS DATE), u.BitisTarihi) AS KalanGun
    FROM dbo.Uyelikler u
    INNER JOIN dbo.Uyeler m ON m.UyeID = u.UyeID
    INNER JOIN dbo.UyelikPlanlari p ON p.PlanID = u.PlanID
    WHERE ISNULL(@Arama, N'') = N''
       OR m.Ad LIKE N'%' + @Arama + N'%'
       OR m.Soyad LIKE N'%' + @Arama + N'%'
       OR p.PlanAdi LIKE N'%' + @Arama + N'%'
       OR u.Durum LIKE N'%' + @Arama + N'%'
    ORDER BY u.BitisTarihi DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uyelik_Getir
    @UyelikID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Uyelikler WHERE UyelikID = @UyelikID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uyelik_Guncelle
    @UyelikID        INT,
    @UyeID           INT,
    @PlanID          INT,
    @BaslangicTarihi DATE,
    @Durum           NVARCHAR(20) = N'Aktif'
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @UyelikID)
        THROW 50042, N'Güncellenecek üyelik bulunamadı.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @UyeID)
        THROW 50040, N'Seçilen üye bulunamadı.', 1;

    DECLARE @SureAy TINYINT;
    SELECT @SureAy = SureAy FROM dbo.UyelikPlanlari WHERE PlanID = @PlanID AND Aktif = 1;
    IF @SureAy IS NULL
        THROW 50041, N'Seçilen üyelik planı aktif değil.', 1;

    DECLARE @BitisTarihi DATE = DATEADD(MONTH, @SureAy, @BaslangicTarihi);

    UPDATE dbo.Uyelikler
       SET UyeID = @UyeID, PlanID = @PlanID,
           BaslangicTarihi = @BaslangicTarihi,
           BitisTarihi = @BitisTarihi, Durum = @Durum
     WHERE UyelikID = @UyelikID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uyelik_Sil
    @UyelikID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @UyelikID)
        THROW 50042, N'Silinecek üyelik bulunamadı.', 1;

    DELETE FROM dbo.Uyelikler WHERE UyelikID = @UyelikID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Uyelik_Kombo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UyelikID,
           m.Ad + N' ' + m.Soyad + N' · ' + p.PlanAdi + N' · ' +
           CONVERT(NVARCHAR(10), u.BitisTarihi, 104) AS Etiket
    FROM dbo.Uyelikler u
    INNER JOIN dbo.Uyeler m ON m.UyeID = u.UyeID
    INNER JOIN dbo.UyelikPlanlari p ON p.PlanID = u.PlanID
    ORDER BY m.Ad, m.Soyad, u.BitisTarihi DESC;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Odeme_Ekle
    @UyelikID     INT,
    @Tutar        DECIMAL(10,2),
    @OdemeTarihi  DATETIME2(0) = NULL,
    @OdemeYontemi NVARCHAR(20),
    @Aciklama     NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @UyelikID)
        THROW 50050, N'Seçilen üyelik bulunamadı.', 1;
    IF @Tutar <= 0
        THROW 50051, N'Ödeme tutarı sıfırdan büyük olmalıdır.', 1;
    IF @OdemeTarihi IS NULL
        SET @OdemeTarihi = SYSDATETIME();

    INSERT INTO dbo.Odemeler (UyelikID, Tutar, OdemeTarihi, OdemeYontemi, Aciklama)
    VALUES (@UyelikID, @Tutar, @OdemeTarihi, @OdemeYontemi, NULLIF(@Aciklama, N''));

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Odeme_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  o.OdemeID, o.UyelikID,
            m.Ad + N' ' + m.Soyad AS UyeAdSoyad,
            p.PlanAdi,
            o.Tutar, o.OdemeTarihi, o.OdemeYontemi, o.Aciklama
    FROM dbo.Odemeler o
    INNER JOIN dbo.Uyelikler u ON u.UyelikID = o.UyelikID
    INNER JOIN dbo.Uyeler m ON m.UyeID = u.UyeID
    INNER JOIN dbo.UyelikPlanlari p ON p.PlanID = u.PlanID
    WHERE ISNULL(@Arama, N'') = N''
       OR m.Ad LIKE N'%' + @Arama + N'%'
       OR m.Soyad LIKE N'%' + @Arama + N'%'
       OR o.OdemeYontemi LIKE N'%' + @Arama + N'%'
       OR p.PlanAdi LIKE N'%' + @Arama + N'%'
    ORDER BY o.OdemeTarihi DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Odeme_Getir
    @OdemeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Odemeler WHERE OdemeID = @OdemeID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Odeme_Guncelle
    @OdemeID      INT,
    @UyelikID     INT,
    @Tutar        DECIMAL(10,2),
    @OdemeTarihi  DATETIME2(0),
    @OdemeYontemi NVARCHAR(20),
    @Aciklama     NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @OdemeID)
        THROW 50052, N'Güncellenecek ödeme bulunamadı.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @UyelikID)
        THROW 50050, N'Seçilen üyelik bulunamadı.', 1;
    IF @Tutar <= 0
        THROW 50051, N'Ödeme tutarı sıfırdan büyük olmalıdır.', 1;

    UPDATE dbo.Odemeler
       SET UyelikID = @UyelikID, Tutar = @Tutar, OdemeTarihi = @OdemeTarihi,
           OdemeYontemi = @OdemeYontemi, Aciklama = NULLIF(@Aciklama, N'')
     WHERE OdemeID = @OdemeID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Odeme_Sil
    @OdemeID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @OdemeID)
        THROW 50052, N'Silinecek ödeme bulunamadı.', 1;

    DELETE FROM dbo.Odemeler WHERE OdemeID = @OdemeID;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Kayit_Ekle
    @UyeID  INT,
    @DersID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @UyeID)
        THROW 50060, N'Seçilen üye bulunamadı.', 1;

    DECLARE @Kapasite INT;
    SELECT @Kapasite = Kapasite FROM dbo.Dersler WHERE DersID = @DersID AND Aktif = 1;
    IF @Kapasite IS NULL
        THROW 50061, N'Seçilen ders aktif değil.', 1;

    IF EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE UyeID = @UyeID AND DersID = @DersID)
        THROW 50062, N'Üye bu derse zaten kayıtlı.', 1;

    IF (SELECT COUNT(*) FROM dbo.DersKayitlari WHERE DersID = @DersID) >= @Kapasite
        THROW 50063, N'Ders kapasitesi dolu.', 1;

    INSERT INTO dbo.DersKayitlari (UyeID, DersID)
    VALUES (@UyeID, @DersID);

    SELECT SCOPE_IDENTITY() AS YeniID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Kayit_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  k.KayitID, k.UyeID,
            m.Ad + N' ' + m.Soyad AS UyeAdSoyad,
            k.DersID, d.DersAdi, d.Gun, d.BaslangicSaati,
            k.KayitTarihi
    FROM dbo.DersKayitlari k
    INNER JOIN dbo.Uyeler m ON m.UyeID = k.UyeID
    INNER JOIN dbo.Dersler d ON d.DersID = k.DersID
    WHERE ISNULL(@Arama, N'') = N''
       OR m.Ad LIKE N'%' + @Arama + N'%'
       OR m.Soyad LIKE N'%' + @Arama + N'%'
       OR d.DersAdi LIKE N'%' + @Arama + N'%'
    ORDER BY k.KayitTarihi DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Kayit_Getir
    @KayitID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.DersKayitlari WHERE KayitID = @KayitID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Kayit_Guncelle
    @KayitID INT,
    @UyeID   INT,
    @DersID  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE KayitID = @KayitID)
        THROW 50064, N'Güncellenecek kayıt bulunamadı.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @UyeID)
        THROW 50060, N'Seçilen üye bulunamadı.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @DersID AND Aktif = 1)
        THROW 50061, N'Seçilen ders aktif değil.', 1;
    IF EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE UyeID = @UyeID AND DersID = @DersID AND KayitID <> @KayitID)
        THROW 50062, N'Üye bu derse zaten kayıtlı.', 1;

    DECLARE @Kapasite INT = (SELECT Kapasite FROM dbo.Dersler WHERE DersID = @DersID);
    IF (SELECT COUNT(*) FROM dbo.DersKayitlari WHERE DersID = @DersID AND KayitID <> @KayitID) >= @Kapasite
        THROW 50063, N'Ders kapasitesi dolu.', 1;

    UPDATE dbo.DersKayitlari
       SET UyeID = @UyeID, DersID = @DersID
     WHERE KayitID = @KayitID;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Kayit_Sil
    @KayitID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE KayitID = @KayitID)
        THROW 50064, N'Silinecek kayıt bulunamadı.', 1;

    DELETE FROM dbo.DersKayitlari WHERE KayitID = @KayitID;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Denetim_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (300) DenetimID, TabloAdi, Islem, KayitID, Aciklama, Kullanici, Tarih
    FROM dbo.DenetimKaydi
    WHERE ISNULL(@Arama, N'') = N''
       OR TabloAdi LIKE N'%' + @Arama + N'%'
       OR Islem LIKE N'%' + @Arama + N'%'
       OR Aciklama LIKE N'%' + @Arama + N'%'
    ORDER BY DenetimID DESC;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_Istatistik_Ozet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM dbo.Uyeler WHERE Aktif = 1) AS ToplamUye,
        (SELECT COUNT(*) FROM dbo.Uyelikler
          WHERE Durum = N'Aktif' AND BitisTarihi >= CAST(GETDATE() AS DATE)) AS AktifUyelik,
        (SELECT ISNULL(SUM(Tutar), 0) FROM dbo.Odemeler
          WHERE OdemeTarihi >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)) AS AylikGelir,
        (SELECT COUNT(*) FROM dbo.Uyelikler
          WHERE Durum = N'Aktif'
            AND BitisTarihi BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 15, CAST(GETDATE() AS DATE))) AS YaklasanBitis,
        (SELECT COUNT(*) FROM dbo.Dersler WHERE Aktif = 1) AS AktifDers,
        (SELECT COUNT(*) FROM dbo.Egitmenler WHERE Aktif = 1) AS AktifEgitmen;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_SonOdemeler
    @Top INT = 8
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Top)
           o.OdemeID,
           m.Ad + N' ' + m.Soyad AS Uye,
           p.PlanAdi,
           o.Tutar,
           o.OdemeTarihi,
           o.OdemeYontemi
    FROM dbo.Odemeler o
    INNER JOIN dbo.Uyelikler u ON u.UyelikID = o.UyelikID
    INNER JOIN dbo.Uyeler m ON m.UyeID = u.UyeID
    INNER JOIN dbo.UyelikPlanlari p ON p.PlanID = u.PlanID
    ORDER BY o.OdemeTarihi DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_AylikGelir
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Yil, Ay, OdemeSayisi, ToplamGelir
    FROM dbo.vw_AylikGelir
    ORDER BY Yil, Ay;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_EnCokOdeyenUyeler
    @Top INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Top) UyeID, UyeAdSoyad, Telefon, OdemeSayisi, ToplamOdeme
    FROM dbo.vw_EnCokOdeyenUyeler
    ORDER BY ToplamOdeme DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_EnPahaliPlan
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (1) PlanID, PlanAdi, SureAy, Fiyat, UyeSayisi
    FROM dbo.vw_EnPahaliPlan;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_PopulerDersler
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DersID, DersAdi, Egitmen, Gun, BaslangicSaati, Kapasite, Kayitli, DolulukYuzde
    FROM dbo.vw_PopulerDersler
    ORDER BY Kayitli DESC, DersAdi;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_SuresiYaklasanlar
    @Gun INT = 15
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UyelikID, UyeAdSoyad, Telefon, PlanAdi, BitisTarihi, KalanGun
    FROM dbo.vw_SuresiYaklasanUyelikler
    WHERE KalanGun BETWEEN 0 AND @Gun
    ORDER BY KalanGun;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_EgitmenYuku
AS
BEGIN
    SET NOCOUNT ON;
    SELECT EgitmenID, EgitmenAdSoyad, Uzmanlik, DersSayisi, ToplamKayit
    FROM dbo.vw_EgitmenDersYuku
    ORDER BY DersSayisi DESC, EgitmenAdSoyad;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_UyeDetay
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UyeID, AdSoyad, Telefon, Email, PlanAdi, BaslangicTarihi,
           BitisTarihi, Durum, ToplamOdeme
    FROM dbo.vw_UyeDetay
    ORDER BY AdSoyad;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Saglik_Kontrol
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 1 AS Durum, DB_NAME() AS Veritabani, SUSER_SNAME() AS Kullanici;
END
GO

PRINT N'Stored procedure''ler hazır.';
GO
