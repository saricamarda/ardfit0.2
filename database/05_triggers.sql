
USE ArdFitDB;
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

PRINT N'Trigger''lar hazır.';
GO
