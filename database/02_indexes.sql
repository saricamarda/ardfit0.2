
USE FitDB;
GO
SET NOCOUNT ON;
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Uyeler_AdSoyad' AND object_id = OBJECT_ID(N'dbo.Uyeler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Uyeler_AdSoyad
        ON dbo.Uyeler (Soyad, Ad)
        INCLUDE (Telefon, Email, Aktif);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Odemeler_OdemeTarihi' AND object_id = OBJECT_ID(N'dbo.Odemeler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Odemeler_OdemeTarihi
        ON dbo.Odemeler (OdemeTarihi)
        INCLUDE (UyelikID, Tutar, OdemeYontemi);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Uyelikler_BitisTarihi' AND object_id = OBJECT_ID(N'dbo.Uyelikler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Uyelikler_BitisTarihi
        ON dbo.Uyelikler (BitisTarihi)
        INCLUDE (UyeID, PlanID, Durum);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Uyelikler_UyeID' AND object_id = OBJECT_ID(N'dbo.Uyelikler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Uyelikler_UyeID
        ON dbo.Uyelikler (UyeID)
        INCLUDE (PlanID, BaslangicTarihi, BitisTarihi, Durum);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dersler_EgitmenID' AND object_id = OBJECT_ID(N'dbo.Dersler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Dersler_EgitmenID
        ON dbo.Dersler (EgitmenID)
        INCLUDE (DersAdi, Gun, BaslangicSaati, Aktif);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Kayitlar_DersID' AND object_id = OBJECT_ID(N'dbo.DersKayitlari'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Kayitlar_DersID
        ON dbo.DersKayitlari (DersID)
        INCLUDE (UyeID, KayitTarihi);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Kayitlar_UyeID' AND object_id = OBJECT_ID(N'dbo.DersKayitlari'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Kayitlar_UyeID
        ON dbo.DersKayitlari (UyeID)
        INCLUDE (DersID, KayitTarihi);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Odemeler_UyelikID' AND object_id = OBJECT_ID(N'dbo.Odemeler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Odemeler_UyelikID
        ON dbo.Odemeler (UyelikID)
        INCLUDE (Tutar, OdemeTarihi);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Denetim_Tarih' AND object_id = OBJECT_ID(N'dbo.DenetimKaydi'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Denetim_Tarih
        ON dbo.DenetimKaydi (Tarih DESC)
        INCLUDE (TabloAdi, Islem, KayitID);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Supplementler_AdMarka' AND object_id = OBJECT_ID(N'dbo.Supplementler'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_Supplementler_AdMarka
        ON dbo.Supplementler (Ad, Marka)
        INCLUDE (Kategori, Miktar, Fiyat, Stok, Aktif);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplementSatis_Tarih' AND object_id = OBJECT_ID(N'dbo.SupplementSatislari'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_SupplementSatis_Tarih
        ON dbo.SupplementSatislari (SatisTarihi DESC)
        INCLUDE (SupplementID, UyeID, Adet, ToplamTutar);
END
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplementSatis_UyeID' AND object_id = OBJECT_ID(N'dbo.SupplementSatislari'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_SupplementSatis_UyeID
        ON dbo.SupplementSatislari (UyeID)
        INCLUDE (SupplementID, Adet, ToplamTutar, SatisTarihi);
END
GO

PRINT N'Index''ler hazır.';
GO
