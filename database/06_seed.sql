
USE FitDB;
GO
SET NOCOUNT ON;
GO


IF NOT EXISTS (SELECT 1 FROM dbo.UyelikPlanlari)
BEGIN
    INSERT INTO dbo.UyelikPlanlari (PlanAdi, SureAy, Fiyat, Aciklama, Aktif) VALUES
        (N'Aylık',     1,  1200.00, N'Esnek başlangıç; tüm salon alanları ve grup dersleri.', 1),
        (N'3 Aylık',   3,  3200.00, N'Popüler seçim; 3 ay boyunca sınırsız kullanım.', 1),
        (N'6 Aylık',   6,  5800.00, N'Düzenli antrenman yapanlar için ideal paket.', 1),
        (N'Yıllık',   12,  9900.00, N'En avantajlı paket; 12 ay sınırsız üyelik.', 1);
END
GO


IF NOT EXISTS (SELECT 1 FROM dbo.Egitmenler)
BEGIN
    INSERT INTO dbo.Egitmenler (Ad, Soyad, Uzmanlik, Telefon, Maas, IseGirisTarihi, Aktif) VALUES
        (N'Arda',  N'Tunç',  N'Kuvvet & Kondisyon', N'05002000001', 42000.00, '2021-03-01', 1),
        (N'Melis', N'Doğan', N'Yoga & Pilates',      N'05002000002', 38000.00, '2022-06-15', 1),
        (N'Kerem', N'Aksoy', N'CrossFit',            N'05002000003', 40000.00, '2020-09-10', 1),
        (N'Sinan', N'Bulut', N'Boks',                N'05002000004', 36000.00, '2023-01-20', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler)
BEGIN
    
    INSERT INTO dbo.Uyeler (Ad, Soyad, Telefon, Email, DogumTarihi, Cinsiyet, Aktif) VALUES
        (N'Ayşe',  N'Yılmaz',  N'05001000001', N'ayse.yilmaz@example.com',  '1994-03-12', N'Kadın',       1),
        (N'Mehmet',N'Demir',   N'05001000002', N'mehmet.demir@example.com', '1988-07-21', N'Erkek',       1),
        (N'Zeynep',N'Kaya',    N'05001000003', N'zeynep.kaya@example.com',  '1996-11-02', N'Kadın',       1),
        (N'Emre',  N'Çelik',   N'05001000004', N'emre.celik@example.com',   '1992-01-30', N'Erkek',       1),
        (N'Elif',  N'Şahin',   N'05001000005', N'elif.sahin@example.com',   '1999-05-18', N'Kadın',       1),
        (N'Burak', N'Aydın',   N'05001000006', N'burak.aydin@example.com',  '1990-09-09', N'Erkek',       1),
        (N'Selin', N'Koç',     N'05001000007', N'selin.koc@example.com',    '1997-12-25', N'Kadın',       1),
        (N'Mert',  N'Arslan',  N'05001000008', N'mert.arslan@example.com',  '1993-04-14', N'Erkek',       1),
        (N'Deniz', N'Yıldız',  N'05001000009', N'deniz.yildiz@example.com', '2000-08-08', N'Belirtilmedi',1),
        (N'Cansu', N'Öztürk',  N'05001000010', N'cansu.ozturk@example.com', '1995-06-03', N'Kadın',       1),
        (N'Arda',  N'Yalçın',  N'05001000011', N'arda.yalcin@example.com',  '1987-02-17', N'Erkek',       1),
        (N'Ece',   N'Aksu',    N'05001000012', N'ece.aksu@example.com',     '2001-10-11', N'Kadın',       1),
        (N'Kaan',  N'Erdem',   N'05001000013', N'kaan.erdem@example.com',   '1985-03-27', N'Erkek',       1),
        (N'Lara',  N'Şen',     N'05001000014', N'lara.sen@example.com',     '1998-09-23', N'Kadın',       1);

    
    IF NOT EXISTS (SELECT 1 FROM dbo.Dersler)
    BEGIN
        INSERT INTO dbo.Dersler (DersAdi, EgitmenID, Salon, Kapasite, Gun, BaslangicSaati, SureDk, Aktif)
        SELECT s.DersAdi, e.EgitmenID, s.Salon, s.Kapasite, s.Gun, s.Saat, s.Sure, 1
        FROM (VALUES
            (N'Full Body Antrenman', N'Arda',  N'Tunç',  N'Salon A', 15, N'Pazartesi', CAST('18:30' AS TIME(0)), 60),
            (N'Fonksiyonel Fit',     N'Arda',  N'Tunç',  N'Salon A', 12, N'Çarşamba', CAST('19:00' AS TIME(0)), 45),
            (N'Yoga & Esneklik',     N'Melis', N'Doğan', N'Stüdyo',  20, N'Salı',     CAST('10:00' AS TIME(0)), 60),
            (N'Pilates',             N'Melis', N'Doğan', N'Stüdyo',  15, N'Perşembe', CAST('11:00' AS TIME(0)), 50),
            (N'CrossFit',            N'Kerem', N'Aksoy', N'Box',     10, N'Cuma',     CAST('20:00' AS TIME(0)), 60),
            (N'Kardiyo Blok',        N'Kerem', N'Aksoy', N'Salon B', 18, N'Cumartesi',CAST('09:00' AS TIME(0)), 45),
            (N'Boks Kondisyon',      N'Sinan', N'Bulut', N'Ring',    12, N'Cumartesi',CAST('17:00' AS TIME(0)), 60),
            (N'Yoga & Esneklik',     N'Melis', N'Doğan', N'Stüdyo',  20, N'Pazar',    CAST('11:00' AS TIME(0)), 60)
        ) AS s (DersAdi, EAd, ESoyad, Salon, Kapasite, Gun, Saat, Sure)
        INNER JOIN dbo.Egitmenler e ON e.Ad = s.EAd AND e.Soyad = s.ESoyad;
    END

    
    DECLARE @UyelikSeed TABLE (Telefon NVARCHAR(20), PlanAdi NVARCHAR(60), GunOnce INT, Durum NVARCHAR(20));
    INSERT INTO @UyelikSeed (Telefon, PlanAdi, GunOnce, Durum) VALUES
        (N'05001000001', N'3 Aylık',  40, N'Aktif'),
        (N'05001000002', N'Aylık',    28, N'Aktif'),
        (N'05001000003', N'Yıllık',  120, N'Aktif'),
        (N'05001000004', N'Aylık',    25, N'Aktif'),
        (N'05001000005', N'6 Aylık', 100, N'Aktif'),
        (N'05001000006', N'3 Aylık',  80, N'Aktif'),
        (N'05001000007', N'Aylık',    33, N'Süresi Doldu'),
        (N'05001000008', N'6 Aylık',  20, N'Aktif'),
        (N'05001000009', N'Aylık',     5, N'Aktif'),
        (N'05001000010', N'3 Aylık',  60, N'Aktif'),
        (N'05001000011', N'Yıllık',  200, N'Aktif'),
        (N'05001000012', N'Aylık',     0, N'Aktif'),
        (N'05001000013', N'3 Aylık', 150, N'Süresi Doldu'),
        (N'05001000014', N'6 Aylık',  10, N'Beklemede');

    INSERT INTO dbo.Uyelikler (UyeID, PlanID, BaslangicTarihi, BitisTarihi, Durum)
    SELECT  m.UyeID,
            p.PlanID,
            DATEADD(DAY, -s.GunOnce, CAST(GETDATE() AS DATE)),
            DATEADD(MONTH, p.SureAy, DATEADD(DAY, -s.GunOnce, CAST(GETDATE() AS DATE))),
            s.Durum
    FROM @UyelikSeed s
    INNER JOIN dbo.Uyeler m ON m.Telefon = s.Telefon
    INNER JOIN dbo.UyelikPlanlari p ON p.PlanAdi = s.PlanAdi;

    
    DECLARE @OdemeSeed TABLE (Telefon NVARCHAR(20), PlanAdi NVARCHAR(60), GunOnce INT,
                              Tutar DECIMAL(10,2), Yontem NVARCHAR(20), Aciklama NVARCHAR(250));
    INSERT INTO @OdemeSeed (Telefon, PlanAdi, GunOnce, Tutar, Yontem, Aciklama) VALUES
        (N'05001000001', N'3 Aylık',  40, 3200.00, N'Kredi Kartı', N'3 aylık üyelik başlangıç ödemesi'),
        (N'05001000002', N'Aylık',    28, 1200.00, N'Nakit',       N'Aylık üyelik ödemesi'),
        (N'05001000003', N'Yıllık',  120, 9900.00, N'Havale',      N'Yıllık üyelik ödemesi'),
        (N'05001000004', N'Aylık',    25, 1200.00, N'Online',      N'Aylık üyelik ödemesi'),
        (N'05001000005', N'6 Aylık', 100, 5800.00, N'Kredi Kartı', N'6 aylık üyelik ödemesi'),
        (N'05001000006', N'3 Aylık',  80, 3200.00, N'Nakit',       N'3 aylık üyelik ödemesi'),
        (N'05001000007', N'Aylık',    33, 1200.00, N'Online',      N'Aylık üyelik ödemesi'),
        (N'05001000008', N'6 Aylık',  20, 5800.00, N'Kredi Kartı', N'6 aylık üyelik ödemesi'),
        (N'05001000009', N'Aylık',     5, 1200.00, N'Online',      N'Aylık üyelik ödemesi'),
        (N'05001000010', N'3 Aylık',  60, 3200.00, N'Havale',      N'3 aylık üyelik ödemesi'),
        (N'05001000011', N'Yıllık',  200, 9900.00, N'Havale',      N'Yıllık üyelik ödemesi'),
        (N'05001000012', N'Aylık',     0, 1200.00, N'Kredi Kartı', N'Aylık üyelik ödemesi'),
        (N'05001000013', N'3 Aylık', 150, 3200.00, N'Nakit',       N'3 aylık üyelik ödemesi'),
        (N'05001000001', N'3 Aylık',  15,  750.00, N'Kredi Kartı', N'Kişisel antrenman - 3 seans'),
        (N'05001000008', N'6 Aylık',   7,  900.00, N'Nakit',       N'Kişisel antrenman - 4 seans'),
        (N'05001000003', N'Yıllık',    2,  500.00, N'Online',      N'Ek ders paketi'),
        (N'05001000009', N'Aylık',     1,  350.00, N'Kredi Kartı', N'Ek hizmet paketi'),
        (N'05001000006', N'3 Aylık',  12,  600.00, N'Havale',      N'Beslenme danışmanlığı'),
        (N'05001000010', N'3 Aylık',  30,  750.00, N'Kredi Kartı', N'Kişisel antrenman - 3 seans');

    INSERT INTO dbo.Odemeler (UyelikID, Tutar, OdemeTarihi, OdemeYontemi, Aciklama)
    SELECT  u.UyelikID,
            s.Tutar,
            DATEADD(DAY, -s.GunOnce, SYSDATETIME()),
            s.Yontem,
            s.Aciklama
    FROM @OdemeSeed s
    INNER JOIN dbo.Uyeler m ON m.Telefon = s.Telefon
    INNER JOIN dbo.UyelikPlanlari p ON p.PlanAdi = s.PlanAdi
    INNER JOIN dbo.Uyelikler u ON u.UyeID = m.UyeID AND u.PlanID = p.PlanID;

    
    DECLARE @KayitSeed TABLE (Telefon NVARCHAR(20), DersAdi NVARCHAR(80), Gun NVARCHAR(15), GunOnce INT);
    INSERT INTO @KayitSeed (Telefon, DersAdi, Gun, GunOnce) VALUES
        (N'05001000001', N'Full Body Antrenman', N'Pazartesi', 30),
        (N'05001000001', N'Yoga & Esneklik',     N'Salı',      25),
        (N'05001000002', N'Fonksiyonel Fit',     N'Çarşamba',  20),
        (N'05001000002', N'Kardiyo Blok',        N'Cumartesi', 18),
        (N'05001000003', N'Yoga & Esneklik',     N'Salı',      60),
        (N'05001000003', N'Pilates',             N'Perşembe',  55),
        (N'05001000004', N'CrossFit',            N'Cuma',      22),
        (N'05001000004', N'Full Body Antrenman', N'Pazartesi', 15),
        (N'05001000005', N'Pilates',             N'Perşembe',  70),
        (N'05001000005', N'Yoga & Esneklik',     N'Pazar',     65),
        (N'05001000006', N'Boks Kondisyon',      N'Cumartesi', 45),
        (N'05001000006', N'Kardiyo Blok',        N'Cumartesi', 40),
        (N'05001000007', N'Yoga & Esneklik',     N'Salı',      30),
        (N'05001000008', N'CrossFit',            N'Cuma',      15),
        (N'05001000008', N'Full Body Antrenman', N'Pazartesi', 12),
        (N'05001000008', N'Fonksiyonel Fit',     N'Çarşamba',  10),
        (N'05001000009', N'Kardiyo Blok',        N'Cumartesi',  4),
        (N'05001000010', N'Pilates',             N'Perşembe',  35),
        (N'05001000010', N'Boks Kondisyon',      N'Cumartesi', 28),
        (N'05001000011', N'CrossFit',            N'Cuma',     120),
        (N'05001000012', N'Yoga & Esneklik',     N'Pazar',      0),
        (N'05001000013', N'Boks Kondisyon',      N'Cumartesi', 90),
        (N'05001000014', N'Pilates',             N'Perşembe',   8);

    INSERT INTO dbo.DersKayitlari (UyeID, DersID, KayitTarihi)
    SELECT  m.UyeID,
            d.DersID,
            DATEADD(DAY, -s.GunOnce, SYSDATETIME())
    FROM @KayitSeed s
    INNER JOIN dbo.Uyeler m ON m.Telefon = s.Telefon
    INNER JOIN dbo.Dersler d ON d.DersAdi = s.DersAdi AND d.Gun = s.Gun;

    
    IF NOT EXISTS (SELECT 1 FROM dbo.Supplementler)
    BEGIN
        INSERT INTO dbo.Supplementler (Ad, Marka, Kategori, Miktar, Fiyat, Stok, Aktif) VALUES
            (N'Whey Protein 2280 g',      N'Hardline',     N'Protein',     2280, 1899.00, 24, 1),
            (N'Whey Protein 900 g',       N'Bigjoy',       N'Protein',      900,  799.00, 35, 1),
            (N'Whey Isolate 1600 g',      N'Proteinocean', N'Protein',     1600, 1499.00, 12, 1),
            (N'Kreatin Monohidrat 300 g', N'Proteinocean', N'Kreatin',      300,  349.00, 40, 1),
            (N'BCAA 2:1:1 500 g',         N'SSN',          N'Amino Asit',   500,  549.00, 18, 1),
            (N'Pre-Workout 510 g',        N'HIQ',          N'Pre-Workout',  510,  699.00, 15, 1),
            (N'L-Carnitine 1000 ml',      N'Olimp',        N'Yağ Yakıcı',  1000,  459.00, 22, 1),
            (N'Multivitamin 120 Tablet',  N'Hardline',     N'Vitamin',      120,  289.00, 30, 1),
            (N'Protein Bar 12''li',       N'Bigjoy',       N'Enerji Barı',  720,  420.00, 26, 1),
            (N'Omega 3 200 Kapsül',       N'Nutrend',      N'Vitamin',      200,  379.00,  0, 1);

        
        DECLARE @SatisSeed TABLE (Telefon NVARCHAR(20), Urun NVARCHAR(80), Marka NVARCHAR(50), Adet INT, GunOnce INT);
        INSERT INTO @SatisSeed (Telefon, Urun, Marka, Adet, GunOnce) VALUES
            (N'05001000001', N'Whey Protein 2280 g',      N'Hardline',     1,  9),
            (N'05001000002', N'Kreatin Monohidrat 300 g', N'Proteinocean', 2, 12),
            (N'05001000002', N'Protein Bar 12''li',       N'Bigjoy',       1, 12),
            (N'05001000003', N'Whey Protein 900 g',       N'Bigjoy',       1, 20),
            (N'05001000004', N'Pre-Workout 510 g',        N'HIQ',          1,  6),
            (N'05001000004', N'BCAA 2:1:1 500 g',         N'SSN',          1,  6),
            (N'05001000005', N'L-Carnitine 1000 ml',      N'Olimp',        2, 15),
            (N'05001000006', N'Whey Isolate 1600 g',      N'Proteinocean', 1, 25),
            (N'05001000007', N'Multivitamin 120 Tablet',  N'Hardline',     1,  5),
            (N'05001000008', N'Whey Protein 2280 g',      N'Hardline',     2,  3),
            (N'05001000009', N'Kreatin Monohidrat 300 g', N'Proteinocean', 1,  2),
            (N'05001000010', N'Protein Bar 12''li',       N'Bigjoy',       3,  8),
            (N'05001000011', N'Whey Protein 900 g',       N'Bigjoy',       2, 14),
            (N'05001000012', N'BCAA 2:1:1 500 g',         N'SSN',          1,  1);

        
        INSERT INTO dbo.SupplementSatislari (SupplementID, UyeID, Adet, BirimFiyat, ToplamTutar, SatisTarihi)
        SELECT  s.SupplementID,
                m.UyeID,
                x.Adet,
                s.Fiyat,
                s.Fiyat * x.Adet,
                DATEADD(DAY, -x.GunOnce, SYSDATETIME())
        FROM @SatisSeed x
        INNER JOIN dbo.Uyeler m ON m.Telefon = x.Telefon
        INNER JOIN dbo.Supplementler s ON s.Ad = x.Urun AND s.Marka = x.Marka;
    END
END
GO

PRINT N'Demo verileri hazır.';
GO
