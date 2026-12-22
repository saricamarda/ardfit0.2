
USE FitDB;
GO
SET NOCOUNT ON;
GO


CREATE OR ALTER VIEW dbo.vw_UyeDetay
AS
SELECT  m.UyeID,
        m.Ad + N' ' + m.Soyad AS AdSoyad,
        m.Telefon,
        m.Email,
        p.PlanAdi,
        u.BaslangicTarihi,
        u.BitisTarihi,
        u.Durum,
        ISNULL((SELECT SUM(o.Tutar)
                FROM dbo.Odemeler o
                INNER JOIN dbo.Uyelikler ux ON ux.UyelikID = o.UyelikID
                WHERE ux.UyeID = m.UyeID), 0) AS ToplamOdeme
FROM dbo.Uyeler m
OUTER APPLY (
    SELECT TOP (1) x.*
    FROM dbo.Uyelikler x
    WHERE x.UyeID = m.UyeID
    ORDER BY CASE WHEN x.Durum = N'Aktif' THEN 0 ELSE 1 END, x.BitisTarihi DESC
) u
LEFT JOIN dbo.UyelikPlanlari p ON p.PlanID = u.PlanID;
GO


CREATE OR ALTER VIEW dbo.vw_AylikGelir
AS
SELECT  YEAR(o.OdemeTarihi)  AS Yil,
        MONTH(o.OdemeTarihi) AS Ay,
        COUNT(*)             AS OdemeSayisi,
        SUM(o.Tutar)         AS ToplamGelir
FROM dbo.Odemeler o
WHERE o.OdemeTarihi >= DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1))
GROUP BY YEAR(o.OdemeTarihi), MONTH(o.OdemeTarihi);
GO


CREATE OR ALTER VIEW dbo.vw_EnCokOdeyenUyeler
AS
SELECT  m.UyeID,
        m.Ad + N' ' + m.Soyad AS UyeAdSoyad,
        m.Telefon,
        COUNT(o.OdemeID) AS OdemeSayisi,
        SUM(o.Tutar)     AS ToplamOdeme
FROM dbo.Uyeler m
INNER JOIN dbo.Uyelikler u ON u.UyeID = m.UyeID
INNER JOIN dbo.Odemeler o ON o.UyelikID = u.UyelikID
GROUP BY m.UyeID, m.Ad, m.Soyad, m.Telefon;
GO


CREATE OR ALTER VIEW dbo.vw_EnPahaliPlan
AS
SELECT TOP (1)
        p.PlanID,
        p.PlanAdi,
        p.SureAy,
        p.Fiyat,
        (SELECT COUNT(*) FROM dbo.Uyelikler u WHERE u.PlanID = p.PlanID) AS UyeSayisi
FROM dbo.UyelikPlanlari p
ORDER BY p.Fiyat DESC;
GO


CREATE OR ALTER VIEW dbo.vw_PopulerDersler
AS
SELECT  d.DersID,
        d.DersAdi,
        e.Ad + N' ' + e.Soyad AS Egitmen,
        d.Gun,
        d.BaslangicSaati,
        d.Kapasite,
        COUNT(k.KayitID) AS Kayitli,
        CAST(CASE WHEN d.Kapasite = 0 THEN 0
                  ELSE COUNT(k.KayitID) * 100.0 / d.Kapasite END AS DECIMAL(5,1)) AS DolulukYuzde
FROM dbo.Dersler d
INNER JOIN dbo.Egitmenler e ON e.EgitmenID = d.EgitmenID
LEFT JOIN dbo.DersKayitlari k ON k.DersID = d.DersID
GROUP BY d.DersID, d.DersAdi, e.Ad, e.Soyad, d.Gun, d.BaslangicSaati, d.Kapasite;
GO


CREATE OR ALTER VIEW dbo.vw_SuresiYaklasanUyelikler
AS
SELECT  u.UyelikID,
        m.Ad + N' ' + m.Soyad AS UyeAdSoyad,
        m.Telefon,
        p.PlanAdi,
        u.BitisTarihi,
        DATEDIFF(DAY, CAST(GETDATE() AS DATE), u.BitisTarihi) AS KalanGun
FROM dbo.Uyelikler u
INNER JOIN dbo.Uyeler m ON m.UyeID = u.UyeID
INNER JOIN dbo.UyelikPlanlari p ON p.PlanID = u.PlanID
WHERE u.Durum = N'Aktif'
  AND u.BitisTarihi >= CAST(GETDATE() AS DATE)
  AND u.BitisTarihi <= DATEADD(DAY, 15, CAST(GETDATE() AS DATE));
GO


CREATE OR ALTER VIEW dbo.vw_EgitmenDersYuku
AS
SELECT  e.EgitmenID,
        e.Ad + N' ' + e.Soyad AS EgitmenAdSoyad,
        e.Uzmanlik,
        COUNT(DISTINCT d.DersID) AS DersSayisi,
        COUNT(k.KayitID)         AS ToplamKayit
FROM dbo.Egitmenler e
LEFT JOIN dbo.Dersler d ON d.EgitmenID = e.EgitmenID
LEFT JOIN dbo.DersKayitlari k ON k.DersID = d.DersID
GROUP BY e.EgitmenID, e.Ad, e.Soyad, e.Uzmanlik;
GO

CREATE OR ALTER VIEW dbo.vw_MagazaSatisOzet
AS
SELECT  YEAR(x.SatisTarihi)  AS Yil,
        MONTH(x.SatisTarihi) AS Ay,
        COUNT(*)             AS SatisSayisi,
        SUM(x.ToplamTutar)   AS ToplamGelir
FROM dbo.SupplementSatislari x
WHERE x.SatisTarihi >= DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1))
GROUP BY YEAR(x.SatisTarihi), MONTH(x.SatisTarihi);
GO


CREATE OR ALTER VIEW dbo.vw_EnCokSatanSupplementler
AS
SELECT  s.SupplementID,
        s.Ad + N' · ' + s.Marka AS Urun,
        s.Kategori,
        COUNT(x.SatisID)        AS SatisSayisi,
        ISNULL(SUM(x.Adet), 0)  AS SatilanAdet,
        ISNULL(SUM(x.ToplamTutar), 0) AS ToplamGelir,
        s.Stok
FROM dbo.Supplementler s
LEFT JOIN dbo.SupplementSatislari x ON x.SupplementID = s.SupplementID
GROUP BY s.SupplementID, s.Ad, s.Marka, s.Kategori, s.Stok;
GO

PRINT N'View''lar hazır.';
GO
