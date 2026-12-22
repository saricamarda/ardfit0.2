
USE FitDB;
GO
SET NOCOUNT ON;
GO


CREATE OR ALTER TRIGGER dbo.trg_Uyeler_Denetim
ON dbo.Uyeler
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Uyeler',
            CASE WHEN d.UyeID IS NULL THEN N'INSERT'
                 WHEN i.UyeID IS NULL THEN N'DELETE'
                 ELSE N'UPDATE' END,
            COALESCE(i.UyeID, d.UyeID),
            CONCAT(N'Üye: ',
                   COALESCE(i.Ad + N' ' + i.Soyad, d.Ad + N' ' + d.Soyad),
                   N' / Tel: ',
                   COALESCE(i.Telefon, d.Telefon))
    FROM inserted i
    FULL OUTER JOIN deleted d ON d.UyeID = i.UyeID;
END
GO


CREATE OR ALTER TRIGGER dbo.trg_Odemeler_Islem
ON dbo.Odemeler
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Odemeler',
            CASE WHEN d.OdemeID IS NULL THEN N'INSERT'
                 WHEN i.OdemeID IS NULL THEN N'DELETE'
                 ELSE N'UPDATE' END,
            COALESCE(i.OdemeID, d.OdemeID),
            CONCAT(N'Ödeme tutarı: ',
                   CONVERT(NVARCHAR(30), COALESCE(i.Tutar, d.Tutar)),
                   N' ₺ / Üyelik No: ',
                   COALESCE(i.UyelikID, d.UyelikID))
    FROM inserted i
    FULL OUTER JOIN deleted d ON d.OdemeID = i.OdemeID;

    
    UPDATE u
       SET u.Durum = N'Aktif'
    FROM dbo.Uyelikler u
    INNER JOIN inserted i ON i.UyelikID = u.UyelikID
    WHERE u.BitisTarihi >= CAST(GETDATE() AS DATE)
      AND u.Durum = N'Beklemede';
END
GO


CREATE OR ALTER TRIGGER dbo.trg_Dersler_Sil
ON dbo.Dersler
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    
    UPDATE d
       SET d.Aktif = 0
    FROM dbo.Dersler d
    INNER JOIN deleted del ON del.DersID = d.DersID
    WHERE EXISTS (SELECT 1 FROM dbo.DersKayitlari k WHERE k.DersID = del.DersID);

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Dersler', N'SOFT DELETE', del.DersID,
            N'Kayıtlı üyesi olduğu için pasife alındı: ' + del.DersAdi
    FROM deleted del
    WHERE EXISTS (SELECT 1 FROM dbo.DersKayitlari k WHERE k.DersID = del.DersID);

    
    DELETE d
    FROM dbo.Dersler d
    INNER JOIN deleted del ON del.DersID = d.DersID
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DersKayitlari k WHERE k.DersID = del.DersID);

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Dersler', N'DELETE', del.DersID,
            N'Ders silindi: ' + del.DersAdi
    FROM deleted del
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DersKayitlari k WHERE k.DersID = del.DersID);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_Supplementler_Denetim
ON dbo.Supplementler
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Supplementler',
            CASE WHEN d.SupplementID IS NULL THEN N'INSERT' ELSE N'UPDATE' END,
            i.SupplementID,
            CONCAT(N'Ürün: ', i.Ad, N' / ', i.Marka, N' / Fiyat: ',
                   CONVERT(NVARCHAR(30), i.Fiyat), N' ₺ / Stok: ', i.Stok)
    FROM inserted i
    LEFT JOIN deleted d ON d.SupplementID = i.SupplementID
    -- Yalnızca stok değişimi (satış trigger'ının stok düşüşü) ürün güncellemesi olarak loglanmaz
    WHERE d.SupplementID IS NULL
       OR i.Ad <> d.Ad OR i.Marka <> d.Marka OR i.Kategori <> d.Kategori
       OR i.Miktar <> d.Miktar OR i.Fiyat <> d.Fiyat OR i.Aktif <> d.Aktif;
END
GO


CREATE OR ALTER TRIGGER dbo.trg_Supplementler_Sil
ON dbo.Supplementler
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    
    UPDATE s
       SET s.Aktif = 0
    FROM dbo.Supplementler s
    INNER JOIN deleted del ON del.SupplementID = s.SupplementID
    WHERE EXISTS (SELECT 1 FROM dbo.SupplementSatislari x WHERE x.SupplementID = del.SupplementID);

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Supplementler', N'SOFT DELETE', del.SupplementID,
            N'Satışı olduğu için pasife alındı: ' + del.Ad + N' · ' + del.Marka
    FROM deleted del
    WHERE EXISTS (SELECT 1 FROM dbo.SupplementSatislari x WHERE x.SupplementID = del.SupplementID);

    
    DELETE s
    FROM dbo.Supplementler s
    INNER JOIN deleted del ON del.SupplementID = s.SupplementID
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SupplementSatislari x WHERE x.SupplementID = del.SupplementID);

    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'Supplementler', N'DELETE', del.SupplementID,
            N'Ürün silindi: ' + del.Ad + N' · ' + del.Marka
    FROM deleted del
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SupplementSatislari x WHERE x.SupplementID = del.SupplementID);
END
GO


CREATE OR ALTER TRIGGER dbo.trg_SupplementSatis_Stok
ON dbo.SupplementSatislari
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Çok satırlı ekleme/güncellemede aynı ürün için adetler önce toplanır
    UPDATE s
       SET s.Stok = s.Stok + d.Toplam
    FROM dbo.Supplementler s
    INNER JOIN (SELECT SupplementID, SUM(Adet) AS Toplam FROM deleted GROUP BY SupplementID) d
        ON d.SupplementID = s.SupplementID;

    UPDATE s
       SET s.Stok = s.Stok - i.Toplam
    FROM dbo.Supplementler s
    INNER JOIN (SELECT SupplementID, SUM(Adet) AS Toplam FROM inserted GROUP BY SupplementID) i
        ON i.SupplementID = s.SupplementID;

    
    IF EXISTS (SELECT 1 FROM dbo.Supplementler s
               INNER JOIN inserted i ON i.SupplementID = s.SupplementID
               WHERE s.Stok < 0)
        THROW 50130, N'Stok yetersiz: satış adedi mevcut stoktan fazla olamaz.', 1;

    
    INSERT INTO dbo.DenetimKaydi (TabloAdi, Islem, KayitID, Aciklama)
    SELECT  N'SupplementSatislari',
            CASE WHEN d.SatisID IS NULL THEN N'INSERT'
                 WHEN i.SatisID IS NULL THEN N'DELETE'
                 ELSE N'UPDATE' END,
            COALESCE(i.SatisID, d.SatisID),
            CONCAT(N'Mağaza satışı: ', COALESCE(i.Adet, d.Adet), N' adet × ',
                   CONVERT(NVARCHAR(30), COALESCE(i.BirimFiyat, d.BirimFiyat)), N' ₺ = ',
                   CONVERT(NVARCHAR(30), COALESCE(i.ToplamTutar, d.ToplamTutar)),
                   N' ₺ / Üye No: ', COALESCE(i.UyeID, d.UyeID))
    FROM inserted i
    FULL OUTER JOIN deleted d ON d.SatisID = i.SatisID;
END
GO

PRINT N'Trigger''lar hazır.';
GO
