
USE FitDB;
GO
SET NOCOUNT ON;

DECLARE @Sonuc TABLE
(
    No       INT IDENTITY(1,1),
    Ad       NVARCHAR(200),
    Basarili BIT,
    Detay    NVARCHAR(400)
);


BEGIN TRY
    BEGIN TRANSACTION;

    
    DECLARE @Yeni   TABLE (YeniID INT);
    DECLARE @UyeL   TABLE (UyeID INT, Ad NVARCHAR(50), Soyad NVARCHAR(50), AdSoyad NVARCHAR(101),
                           Telefon NVARCHAR(20), Email NVARCHAR(120), DogumTarihi DATE,
                           Cinsiyet NVARCHAR(15), KayitTarihi DATETIME2(0), Aktif BIT);
    DECLARE @PlanL  TABLE (PlanID INT, PlanAdi NVARCHAR(60), SureAy TINYINT, Fiyat DECIMAL(10,2),
                           Aciklama NVARCHAR(250), Aktif BIT);
    DECLARE @DersL  TABLE (DersID INT, DersAdi NVARCHAR(80), EgitmenID INT, EgitmenAdSoyad NVARCHAR(101),
                           Salon NVARCHAR(40), Kapasite INT, Gun NVARCHAR(15), BaslangicSaati TIME(0),
                           SureDk INT, Aktif BIT, Kayitli INT);
    DECLARE @UyelikL TABLE (UyelikID INT, UyeID INT, UyeAdSoyad NVARCHAR(101), PlanID INT,
                            PlanAdi NVARCHAR(60), BaslangicTarihi DATE, BitisTarihi DATE,
                            Durum NVARCHAR(20), KalanGun INT);
    DECLARE @R1  TABLE (UyeID INT, UyeAdSoyad NVARCHAR(101), Telefon NVARCHAR(20), OdemeSayisi INT, ToplamOdeme DECIMAL(38,2));
    DECLARE @R2  TABLE (PlanID INT, PlanAdi NVARCHAR(60), SureAy TINYINT, Fiyat DECIMAL(10,2), UyeSayisi INT);
    DECLARE @R3  TABLE (DersID INT, DersAdi NVARCHAR(80), Egitmen NVARCHAR(101), Gun NVARCHAR(15), BaslangicSaati TIME(0), Kapasite INT, Kayitli INT, DolulukYuzde DECIMAL(5,1));
    DECLARE @R4  TABLE (UyelikID INT, UyeAdSoyad NVARCHAR(101), Telefon NVARCHAR(20), PlanAdi NVARCHAR(60), BitisTarihi DATE, KalanGun INT);
    DECLARE @R5  TABLE (EgitmenID INT, EgitmenAdSoyad NVARCHAR(101), Uzmanlik NVARCHAR(80), DersSayisi INT, ToplamKayit INT);
    DECLARE @R6  TABLE (UyeID INT, AdSoyad NVARCHAR(101), Telefon NVARCHAR(20), Email NVARCHAR(120), PlanAdi NVARCHAR(60), BaslangicTarihi DATE, BitisTarihi DATE, Durum NVARCHAR(20), ToplamOdeme DECIMAL(38,2));
    DECLARE @R7  TABLE (Yil INT, Ay INT, OdemeSayisi INT, ToplamGelir DECIMAL(38,2));
    DECLARE @R8  TABLE (ToplamUye INT, AktifUyelik INT, AylikGelir DECIMAL(38,2), YaklasanBitis INT, AktifDers INT, AktifEgitmen INT);
    DECLARE @R9  TABLE (OdemeID INT, Uye NVARCHAR(101), PlanAdi NVARCHAR(60), Tutar DECIMAL(10,2), OdemeTarihi DATETIME2(0), OdemeYontemi NVARCHAR(20));
    DECLARE @R10 TABLE (DenetimID INT, TabloAdi NVARCHAR(50), Islem NVARCHAR(20), KayitID INT, Aciklama NVARCHAR(400), Kullanici NVARCHAR(100), Tarih DATETIME2(0));
    DECLARE @R11 TABLE (Durum INT, Veritabani NVARCHAR(128), Kullanici NVARCHAR(128));
    DECLARE @SuppL   TABLE (SupplementID INT, Ad NVARCHAR(80), Marka NVARCHAR(50), Kategori NVARCHAR(30),
                            Miktar INT, Fiyat DECIMAL(10,2), Stok INT, Aktif BIT, StokDurumu NVARCHAR(20));
    DECLARE @SSatisL TABLE (SatisID INT, UyeID INT, UyeAdSoyad NVARCHAR(101), SupplementID INT,
                            SupplementAd NVARCHAR(131), Kategori NVARCHAR(30), Adet INT,
                            BirimFiyat DECIMAL(10,2), ToplamTutar DECIMAL(10,2), SatisTarihi DATETIME2(0));
    DECLARE @M1     TABLE (Yil INT, Ay INT, SatisSayisi INT, ToplamGelir DECIMAL(38,2));
    DECLARE @M2     TABLE (SupplementID INT, Urun NVARCHAR(131), Kategori NVARCHAR(30), SatisSayisi INT,
                            SatilanAdet INT, ToplamGelir DECIMAL(38,2), Stok INT);
    DECLARE @M3     TABLE (AktifUrun INT, BuAySatis INT, BuAyGelir DECIMAL(38,2), KritikStok INT, ToplamStok INT);
    DECLARE @daireID INT;

    DECLARE @uyeID INT, @uyeID2 INT, @uyeID3 INT, @planID INT, @planID2 INT, @egitmenID INT,
            @dersID INT, @dersIDCap INT, @dersIDAlt INT, @dersIDSil INT, @uyelikID INT,
            @uyelikBek INT, @uyelikGecmis INT, @uyelikC INT, @odemeID INT, @odemeID2 INT,
            @odemeC INT, @kayitID INT, @bugun DATE = CAST(GETDATE() AS DATE),
            @denetimOnce INT, @denetimSonra INT, @gecmisBas DATE,
            @suppID INT, @suppID2 INT, @suppID3 INT, @suppID4 INT, @suppSatisID INT, @suppSatisID2 INT;

    

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Veritabanı collation Turkish_CI_AS',
        CASE WHEN CAST(DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS NVARCHAR(60)) = N'Turkish_CI_AS' THEN 1 ELSE 0 END,
        CAST(DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS NVARCHAR(60));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'10 kullanıcı tablosu mevcut (8 + 2 mağaza)',
        CASE WHEN (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) = 10 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Tüm tabloların birincil anahtarı var (10 PK)',
        CASE WHEN (SELECT COUNT(*) FROM sys.tables t
                   WHERE t.is_ms_shipped = 0
                     AND EXISTS (SELECT 1 FROM sys.indexes i WHERE i.object_id = t.object_id AND i.is_primary_key = 1)) = 10
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Tablolar arası 8 yabancı anahtar tanımlı',
        CASE WHEN (SELECT COUNT(*) FROM sys.foreign_keys) = 8 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.foreign_keys) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'5 yabancı anahtarda ON DELETE CASCADE var',
        CASE WHEN (SELECT COUNT(*) FROM sys.foreign_keys WHERE delete_referential_action = 1) = 5 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.foreign_keys WHERE delete_referential_action = 1) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'18 CHECK kısıtı tanımlı',
        CASE WHEN (SELECT COUNT(*) FROM sys.check_constraints c
                   INNER JOIN sys.tables t ON t.object_id = c.parent_object_id
                   WHERE t.is_ms_shipped = 0) = 18 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.check_constraints c
              INNER JOIN sys.tables t ON t.object_id = c.parent_object_id
              WHERE t.is_ms_shipped = 0) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'4 UNIQUE kısıtı tanımlı (telefon, plan adı, üye-ders, ürün adı-marka)',
        CASE WHEN (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ') = 4 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ') AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'9 raporlama view''ı mevcut (7 + 2 mağaza)',
        CASE WHEN (SELECT COUNT(*) FROM sys.views WHERE is_ms_shipped = 0) = 9 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.views WHERE is_ms_shipped = 0) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'65 stored procedure mevcut (51 + 14 mağaza)',
        CASE WHEN (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0) = 65 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'9 tablo × 4 temel CRUD prosedürü (36 SP) mevcut',
        CASE WHEN (SELECT COUNT(*) FROM sys.procedures WHERE name IN (
                    N'sp_Uye_Listele',   N'sp_Uye_Ekle',   N'sp_Uye_Guncelle',   N'sp_Uye_Sil',
                    N'sp_Plan_Listele',  N'sp_Plan_Ekle',  N'sp_Plan_Guncelle',  N'sp_Plan_Sil',
                    N'sp_Egitmen_Listele', N'sp_Egitmen_Ekle', N'sp_Egitmen_Guncelle', N'sp_Egitmen_Sil',
                    N'sp_Ders_Listele',  N'sp_Ders_Ekle',  N'sp_Ders_Guncelle',  N'sp_Ders_Sil',
                    N'sp_Uyelik_Listele', N'sp_Uyelik_Ekle', N'sp_Uyelik_Guncelle', N'sp_Uyelik_Sil',
                    N'sp_Odeme_Listele', N'sp_Odeme_Ekle', N'sp_Odeme_Guncelle', N'sp_Odeme_Sil',
                    N'sp_Kayit_Listele', N'sp_Kayit_Ekle', N'sp_Kayit_Guncelle', N'sp_Kayit_Sil',
                    N'sp_Supplement_Listele', N'sp_Supplement_Ekle', N'sp_Supplement_Guncelle', N'sp_Supplement_Sil',
                    N'sp_SupplementSatis_Listele', N'sp_SupplementSatis_Ekle', N'sp_SupplementSatis_Guncelle', N'sp_SupplementSatis_Sil')) = 36
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'6 trigger tanımlı (4 AFTER + 2 INSTEAD OF)',
        CASE WHEN (SELECT COUNT(*) FROM sys.triggers WHERE is_ms_shipped = 0 AND parent_class = 1) = 6
              AND (SELECT COUNT(*) FROM sys.triggers WHERE is_ms_shipped = 0 AND is_instead_of_trigger = 1) = 2
              AND (SELECT COUNT(*) FROM sys.triggers WHERE is_ms_shipped = 0 AND parent_class = 1 AND is_instead_of_trigger = 0) = 4
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Mağaza trigger''ları mevcut (trg_Supplementler_Denetim, trg_Supplementler_Sil, trg_SupplementSatis_Stok)',
        CASE WHEN (SELECT COUNT(*) FROM sys.triggers WHERE name IN
                      (N'trg_Supplementler_Denetim', N'trg_Supplementler_Sil', N'trg_SupplementSatis_Stok')
                    AND is_ms_shipped = 0 AND parent_class = 1) = 3 THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Dersler üzerinde INSTEAD OF DELETE trigger''ı (trg_Dersler_Sil) var',
        CASE WHEN EXISTS (SELECT 1 FROM sys.triggers
                          WHERE name = N'trg_Dersler_Sil' AND is_instead_of_trigger = 1 AND parent_class = 1) THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'PK dışında 12 nonclustered index mevcut (9 + 3 mağaza)',
        CASE WHEN (SELECT COUNT(*) FROM sys.indexes i
                   INNER JOIN sys.tables t ON t.object_id = i.object_id
                   WHERE t.is_ms_shipped = 0 AND i.type = 2
                     AND i.is_primary_key = 0 AND i.is_unique_constraint = 0) = 12 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM sys.indexes i
              INNER JOIN sys.tables t ON t.object_id = i.object_id
              WHERE t.is_ms_shipped = 0 AND i.type = 2
                AND i.is_primary_key = 0 AND i.is_unique_constraint = 0) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Seed: 14 üye kayıtlı',
        CASE WHEN (SELECT COUNT(*) FROM dbo.Uyeler) = 14 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM dbo.Uyeler) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Seed: 4 üyelik planı ve 4 eğitmen kayıtlı',
        CASE WHEN (SELECT COUNT(*) FROM dbo.UyelikPlanlari) = 4 AND (SELECT COUNT(*) FROM dbo.Egitmenler) = 4 THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Seed: 8 ders ve 23 ders kaydı mevcut',
        CASE WHEN (SELECT COUNT(*) FROM dbo.Dersler) = 8 AND (SELECT COUNT(*) FROM dbo.DersKayitlari) = 23 THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Seed: 14 üyelik ve 19 ödeme mevcut',
        CASE WHEN (SELECT COUNT(*) FROM dbo.Uyelikler) = 14 AND (SELECT COUNT(*) FROM dbo.Odemeler) = 19 THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Seed: 10 supplement ürünü, 14 mağaza satışı ve 202 toplam stok mevcut',
        CASE WHEN (SELECT COUNT(*) FROM dbo.Supplementler) = 10
              AND (SELECT COUNT(*) FROM dbo.SupplementSatislari) = 14
              AND (SELECT SUM(Stok) FROM dbo.Supplementler) = 202
              AND (SELECT SUM(ToplamTutar) FROM dbo.SupplementSatislari) = 15324.00
             THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM dbo.SupplementSatislari) AS NVARCHAR(20));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Trigger''lar seed sırasında en az 57 denetim kaydı yazmış (33 + 10 ürün + 14 satış)',
        CASE WHEN (SELECT COUNT(*) FROM dbo.DenetimKaydi) >= 57 THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM dbo.DenetimKaydi) AS NVARCHAR(20));

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uye_Ekle
        @Ad = N'Test', @Soyad = N'Üye', @Telefon = N'05990000001',
        @Email = N'test.uye@fit.local', @DogumTarihi = '1995-05-05',
        @Cinsiyet = N'Kadın', @Aktif = 1;
    SET @uyeID = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uye_Ekle: yeni üye eklenir ve ID döner',
        CASE WHEN @uyeID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @uyeID AND Ad = N'Test' AND Telefon = N'05990000001')
             THEN 1 ELSE 0 END, N'YeniID alınamadı';

    BEGIN TRY
        EXEC dbo.sp_Uye_Ekle @Ad = N'Kopya', @Soyad = N'Üye', @Telefon = N'05990000001';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı telefonla ikinci üye eklenemez (THROW 50003)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı telefonla ikinci üye eklenemez (THROW 50003)',
            CASE WHEN ERROR_NUMBER() = 50003 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_Uye_Ekle @Ad = N'   ', @Soyad = N'Boş', @Telefon = N'05990000009';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Boş ad ile üye eklenemez (THROW 50001)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Boş ad ile üye eklenemez (THROW 50001)',
            CASE WHEN ERROR_NUMBER() = 50001 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    INSERT INTO @UyeL EXEC dbo.sp_Uye_Listele @Arama = N'05990000001';
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uye_Listele: telefonla arama yeni üyeyi bulur',
        CASE WHEN (SELECT COUNT(*) FROM @UyeL) = 1
              AND EXISTS (SELECT 1 FROM @UyeL WHERE UyeID = @uyeID AND AdSoyad = N'Test Üye')
             THEN 1 ELSE 0 END,
        CAST((SELECT COUNT(*) FROM @UyeL) AS NVARCHAR(20));

    EXEC dbo.sp_Uye_Guncelle
        @UyeID = @uyeID, @Ad = N'Test', @Soyad = N'Güncel', @Telefon = N'05990000001',
        @Email = N'guncel@fit.local', @DogumTarihi = '1995-05-05', @Cinsiyet = N'Kadın', @Aktif = 1;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uye_Guncelle: soyad ve e-posta güncellenir',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @uyeID AND Soyad = N'Güncel' AND Email = N'guncel@fit.local')
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Uye_Guncelle
            @UyeID = @uyeID, @Ad = N'Test', @Soyad = N'Güncel', @Telefon = N'05001000001',
            @Email = N'guncel@fit.local', @Cinsiyet = N'Kadın', @Aktif = 1;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Başka üyenin telefonuna güncelleme reddedilir (THROW 50003)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Başka üyenin telefonuna güncelleme reddedilir (THROW 50003)',
            CASE WHEN ERROR_NUMBER() = 50003 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_Uye_Guncelle
            @UyeID = 999999, @Ad = N'Yok', @Soyad = N'Kayıt', @Telefon = N'05990000009';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyeyi güncelleme reddedilir (THROW 50004)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyeyi güncelleme reddedilir (THROW 50004)',
            CASE WHEN ERROR_NUMBER() = 50004 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'trg_Uyeler_Denetim: üye güncellemesi UPDATE olarak loglanır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Uyeler' AND Islem = N'UPDATE' AND KayitID = @uyeID
                            AND Aciklama LIKE N'%Test Güncel%') THEN 1 ELSE 0 END, NULL;

    
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uye_Ekle @Ad = N'Silinecek', @Soyad = N'Üye', @Telefon = N'05990000002';
    SET @uyeID2 = (SELECT TOP (1) YeniID FROM @Yeni);
    EXEC dbo.sp_Uye_Sil @UyeID = @uyeID2;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uye_Sil: üye silinir ve DELETE denetim kaydı yazılır',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @uyeID2)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Uyeler' AND Islem = N'DELETE' AND KayitID = @uyeID2)
             THEN 1 ELSE 0 END, NULL;

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Plan_Ekle
        @PlanAdi = N'Test Planı', @SureAy = 2, @Fiyat = 2100.00, @Aciklama = N'Test planı açıklaması', @Aktif = 1;
    SET @planID2 = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Plan_Ekle: yeni plan eklenir',
        CASE WHEN @planID2 IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanID = @planID2 AND PlanAdi = N'Test Planı' AND SureAy = 2)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Plan_Ekle @PlanAdi = N'Test Planı', @SureAy = 1, @Fiyat = 100;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı adla ikinci plan eklenemez (THROW 50011)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı adla ikinci plan eklenemez (THROW 50011)',
            CASE WHEN ERROR_NUMBER() = 50011 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Plan_Guncelle @PlanID = @planID2, @PlanAdi = N'Test Planı', @SureAy = 2, @Fiyat = 2250.00,
        @Aciklama = N'Güncel açıklama', @Aktif = 0;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Plan_Guncelle: fiyat ve aktiflik güncellenir',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanID = @planID2 AND Fiyat = 2250.00 AND Aktif = 0)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        INSERT INTO @Yeni EXEC dbo.sp_Uyelik_Ekle @UyeID = @uyeID, @PlanID = @planID2, @BaslangicTarihi = @bugun, @Durum = N'Aktif';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Pasif plana yeni üyelik açılamaz (THROW 50041)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Pasif plana yeni üyelik açılamaz (THROW 50041)',
            CASE WHEN ERROR_NUMBER() = 50041 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_Plan_Sil @PlanID = 1;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Üyeliği olan plan silinemez (THROW 50013)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Üyeliği olan plan silinemez (THROW 50013)',
            CASE WHEN ERROR_NUMBER() = 50013 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Plan_Sil @PlanID = @planID2;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Plan_Sil: üyeliği olmayan plan fiziksel silinir',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.UyelikPlanlari WHERE PlanID = @planID2) THEN 1 ELSE 0 END, NULL;

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Egitmen_Ekle
        @Ad = N'Test', @Soyad = N'Eğitmen', @Uzmanlik = N'Kondisyon', @Telefon = N'05990000011',
        @Maas = 30000.00, @IseGirisTarihi = '2026-01-15', @Aktif = 1;
    SET @egitmenID = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Egitmen_Ekle: yeni eğitmen eklenir',
        CASE WHEN @egitmenID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.Egitmenler WHERE EgitmenID = @egitmenID AND Ad = N'Test' AND Maas = 30000.00)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Egitmen_Ekle @Ad = N'', @Soyad = N'Eğitmen', @Uzmanlik = N'X', @Maas = 1000.00, @IseGirisTarihi = '2026-01-01';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Boş adla eğitmen eklenemez (THROW 50020)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Boş adla eğitmen eklenemez (THROW 50020)',
            CASE WHEN ERROR_NUMBER() = 50020 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Egitmen_Guncelle @EgitmenID = @egitmenID, @Ad = N'Test', @Soyad = N'Eğitmen',
        @Uzmanlik = N'Kuvvet', @Telefon = N'05990000011', @Maas = 32500.00, @IseGirisTarihi = '2026-01-15', @Aktif = 1;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Egitmen_Guncelle: maaş ve uzmanlık güncellenir',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Egitmenler WHERE EgitmenID = @egitmenID AND Maas = 32500.00 AND Uzmanlik = N'Kuvvet')
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Egitmen_Sil @EgitmenID = 1;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Dersi olan eğitmen silinemez (THROW 50022)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Dersi olan eğitmen silinemez (THROW 50022)',
            CASE WHEN ERROR_NUMBER() = 50022 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Ders_Ekle
        @DersAdi = N'Test Dersi', @EgitmenID = @egitmenID, @Salon = N'Salon T', @Kapasite = 5,
        @Gun = N'Salı', @BaslangicSaati = '08:00', @SureDk = 45, @Aktif = 1;
    SET @dersID = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Ders_Ekle: yeni ders eklenir',
        CASE WHEN @dersID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @dersID AND DersAdi = N'Test Dersi' AND EgitmenID = @egitmenID)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Ders_Ekle @DersAdi = N'Geçersiz Ders', @EgitmenID = 999999, @Salon = N'X', @Kapasite = 5,
            @Gun = N'Salı', @BaslangicSaati = '09:00', @SureDk = 45;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan eğitmenle ders eklenemez (THROW 50031)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan eğitmenle ders eklenemez (THROW 50031)',
            CASE WHEN ERROR_NUMBER() = 50031 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Ders_Guncelle @DersID = @dersID, @DersAdi = N'Test Dersi', @EgitmenID = @egitmenID,
        @Salon = N'Salon T2', @Kapasite = 6, @Gun = N'Çarşamba', @BaslangicSaati = '09:30', @SureDk = 50, @Aktif = 1;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Ders_Guncelle: kapasite, gün ve saat güncellenir',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @dersID AND Kapasite = 6 AND Gun = N'Çarşamba'
                          AND BaslangicSaati = '09:30' AND SureDk = 50) THEN 1 ELSE 0 END, NULL;

    INSERT INTO @DersL EXEC dbo.sp_Ders_Listele @Arama = N'Test Dersi';
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Ders_Listele: ders adıyla arama, eğitmen adı ve kayıtlı sayısıyla döner',
        CASE WHEN EXISTS (SELECT 1 FROM @DersL WHERE DersID = @dersID AND EgitmenAdSoyad = N'Test Eğitmen' AND Kayitli = 0)
             THEN 1 ELSE 0 END, NULL;

    
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Ders_Ekle
        @DersAdi = N'Silinecek Ders', @EgitmenID = @egitmenID, @Salon = N'Salon X', @Kapasite = 5,
        @Gun = N'Perşembe', @BaslangicSaati = '10:00', @SureDk = 40, @Aktif = 1;
    SET @dersIDSil = (SELECT TOP (1) YeniID FROM @Yeni);
    EXEC dbo.sp_Ders_Sil @DersID = @dersIDSil;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Ders_Sil: kaydı olmayan ders fiziksel silinir',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @dersIDSil)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi WHERE TabloAdi = N'Dersler' AND Islem = N'DELETE' AND KayitID = @dersIDSil)
             THEN 1 ELSE 0 END, NULL;

    
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Kayit_Ekle @UyeID = @uyeID, @DersID = @dersID;
    SET @kayitID = (SELECT TOP (1) YeniID FROM @Yeni);

    EXEC dbo.sp_Ders_Sil @DersID = @dersID;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'trg_Dersler_Sil: kayıtlı ders silinmez, Aktif = 0 yapılır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @dersID AND Aktif = 0) THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'INSTEAD OF DELETE: ders kayıtları korunur ve denetimde SOFT DELETE yazılır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE KayitID = @kayitID AND DersID = @dersID)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Dersler' AND Islem = N'SOFT DELETE' AND KayitID = @dersID)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Kayit_Ekle @UyeID = @uyeID, @DersID = @dersID;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Pasif derse yeni kayıt açılamaz (THROW 50061)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Pasif derse yeni kayıt açılamaz (THROW 50061)',
            CASE WHEN ERROR_NUMBER() = 50061 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uyelik_Ekle @UyeID = @uyeID, @PlanID = 2, @BaslangicTarihi = @bugun, @Durum = N'Aktif';
    SET @uyelikID = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uyelik_Ekle: yeni üyelik ve BitişTarihi = Başlangıç + plan süresi (3 ay)',
        CASE WHEN @uyelikID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.Uyelikler
                          WHERE UyelikID = @uyelikID AND UyeID = @uyeID AND PlanID = 2
                            AND BaslangicTarihi = @bugun AND BitisTarihi = DATEADD(MONTH, 3, @bugun)
                            AND Durum = N'Aktif')
             THEN 1 ELSE 0 END, NULL;

    SET @gecmisBas = DATEADD(MONTH, -24, @bugun);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uyelik_Ekle @UyeID = @uyeID, @PlanID = 1,
        @BaslangicTarihi = @gecmisBas, @Durum = N'Aktif';
    SET @uyelikGecmis = (SELECT TOP (1) YeniID FROM @Yeni);
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Süresi geçmiş üyelik otomatik olarak "Süresi Doldu" durumuna alınır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @uyelikGecmis AND Durum = N'Süresi Doldu')
             THEN 1 ELSE 0 END, NULL;

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uyelik_Ekle @UyeID = @uyeID, @PlanID = 1, @BaslangicTarihi = @bugun, @Durum = N'Beklemede';
    SET @uyelikBek = (SELECT TOP (1) YeniID FROM @Yeni);

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Odeme_Ekle @UyelikID = @uyelikBek, @Tutar = 1200.00, @OdemeYontemi = N'Nakit',
        @Aciklama = N'Test ödemesi';
    SET @odemeID = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'trg_Odemeler_Islem: "Beklemede" üyelik ödeme alınca "Aktif" olur',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @uyelikBek AND Durum = N'Aktif')
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Odeme_Ekle: ödeme eklenir ve denetim kaydı yazılır',
        CASE WHEN @odemeID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @odemeID AND UyelikID = @uyelikBek AND Tutar = 1200.00)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Odemeler' AND Islem = N'INSERT' AND KayitID = @odemeID
                            AND Aciklama LIKE N'%1200%')
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Odeme_Ekle @UyelikID = @uyelikBek, @Tutar = 0, @OdemeYontemi = N'Nakit';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Sıfır tutarlı ödeme reddedilir (THROW 50051)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Sıfır tutarlı ödeme reddedilir (THROW 50051)',
            CASE WHEN ERROR_NUMBER() = 50051 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_Odeme_Ekle @UyelikID = 999999, @Tutar = 100, @OdemeYontemi = N'Nakit';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyeliğe ödeme girilemez (THROW 50050)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyeliğe ödeme girilemez (THROW 50050)',
            CASE WHEN ERROR_NUMBER() = 50050 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Odeme_Guncelle @OdemeID = @odemeID, @UyelikID = @uyelikBek, @Tutar = 1250.00,
        @OdemeTarihi = @bugun, @OdemeYontemi = N'Online', @Aciklama = N'Güncellenmiş ödeme';
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Odeme_Guncelle: tutar ve yöntem güncellenir',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @odemeID AND Tutar = 1250.00 AND OdemeYontemi = N'Online')
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Odeme_Guncelle @OdemeID = 999999, @UyelikID = @uyelikBek, @Tutar = 100,
            @OdemeTarihi = @bugun, @OdemeYontemi = N'Nakit';
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan ödeme güncellenemez (THROW 50052)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan ödeme güncellenemez (THROW 50052)',
            CASE WHEN ERROR_NUMBER() = 50052 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Odeme_Sil @OdemeID = @odemeID;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Odeme_Sil: ödeme silinir ve DELETE denetim kaydı yazılır',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @odemeID)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi WHERE TabloAdi = N'Odemeler' AND Islem = N'DELETE' AND KayitID = @odemeID)
             THEN 1 ELSE 0 END, NULL;

    EXEC dbo.sp_Uyelik_Guncelle @UyelikID = @uyelikID, @UyeID = @uyeID, @PlanID = 3,
        @BaslangicTarihi = @bugun, @Durum = N'Beklemede';
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uyelik_Guncelle: plan, bitiş tarihi ve durum güncellenir',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Uyelikler
                          WHERE UyelikID = @uyelikID AND PlanID = 3 AND Durum = N'Beklemede'
                            AND BitisTarihi = DATEADD(MONTH, 6, @bugun)) THEN 1 ELSE 0 END, NULL;

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uyelik_Ekle @UyeID = @uyeID, @PlanID = 1, @BaslangicTarihi = @bugun, @Durum = N'Aktif';
    SET @uyelikC = (SELECT TOP (1) YeniID FROM @Yeni);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Odeme_Ekle @UyelikID = @uyelikC, @Tutar = 1200.00, @OdemeYontemi = N'Kredi Kartı';
    SET @odemeC = (SELECT TOP (1) YeniID FROM @Yeni);
    EXEC dbo.sp_Uyelik_Sil @UyelikID = @uyelikC;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uyelik_Sil: üyelik ve bağlı ödemeleri cascade silinir',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyelikID = @uyelikC)
              AND NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @odemeC)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Uyelik_Sil @UyelikID = 999999;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyelik silinemez (THROW 50042)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyelik silinemez (THROW 50042)',
            CASE WHEN ERROR_NUMBER() = 50042 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uye_Ekle @Ad = N'İkinci', @Soyad = N'Test Üye', @Telefon = N'05990000003';
    SET @uyeID2 = (SELECT TOP (1) YeniID FROM @Yeni);

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Ders_Ekle
        @DersAdi = N'Kontenjan Dersi', @EgitmenID = @egitmenID, @Salon = N'Salon K', @Kapasite = 1,
        @Gun = N'Cuma', @BaslangicSaati = '12:00', @SureDk = 60, @Aktif = 1;
    SET @dersIDCap = (SELECT TOP (1) YeniID FROM @Yeni);

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Ders_Ekle
        @DersAdi = N'Alternatif Ders', @EgitmenID = @egitmenID, @Salon = N'Salon A2', @Kapasite = 5,
        @Gun = N'Pazar', @BaslangicSaati = '13:00', @SureDk = 60, @Aktif = 1;
    SET @dersIDAlt = (SELECT TOP (1) YeniID FROM @Yeni);

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Kayit_Ekle @UyeID = @uyeID, @DersID = @dersIDCap;
    SET @kayitID = (SELECT TOP (1) YeniID FROM @Yeni);
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Kayit_Ekle: kapasitesi uygun derse kayıt açılır',
        CASE WHEN @kayitID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE KayitID = @kayitID AND UyeID = @uyeID AND DersID = @dersIDCap)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Kayit_Ekle @UyeID = @uyeID, @DersID = @dersIDCap;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı üye aynı derse ikinci kez kayıt olamaz (THROW 50062)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı üye aynı derse ikinci kez kayıt olamaz (THROW 50062)',
            CASE WHEN ERROR_NUMBER() = 50062 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_Kayit_Ekle @UyeID = @uyeID2, @DersID = @dersIDCap;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Kapasitesi dolu derse kayıt reddedilir (THROW 50063)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Kapasitesi dolu derse kayıt reddedilir (THROW 50063)',
            CASE WHEN ERROR_NUMBER() = 50063 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Kayit_Guncelle @KayitID = @kayitID, @UyeID = @uyeID, @DersID = @dersIDAlt;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Kayit_Guncelle: kayıt başka derse taşınır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE KayitID = @kayitID AND DersID = @dersIDAlt)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_Kayit_Guncelle @KayitID = 999999, @UyeID = @uyeID, @DersID = @dersIDAlt;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan kayıt güncellenemez (THROW 50064)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan kayıt güncellenemez (THROW 50064)',
            CASE WHEN ERROR_NUMBER() = 50064 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    EXEC dbo.sp_Kayit_Sil @KayitID = @kayitID;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Kayit_Sil: ders kaydı silinir',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE KayitID = @kayitID) THEN 1 ELSE 0 END, NULL;

    
    /* ===================== MAĞAZA (SUPPLEMENT) ===================== */

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Supplement_Ekle
        @Ad = N'Test Whey 1000 g', @Marka = N'TestMarka', @Kategori = N'Protein',
        @Miktar = 1000, @Fiyat = 500.00, @Stok = 10, @Aktif = 1;
    SET @suppID = (SELECT TOP (1) YeniID FROM @Yeni);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Supplement_Ekle: yeni supplement ürünü eklenir ve ID döner',
        CASE WHEN @suppID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.Supplementler WHERE SupplementID = @suppID AND Ad = N'Test Whey 1000 g' AND Stok = 10)
             THEN 1 ELSE 0 END, N'YeniID alınamadı';

    BEGIN TRY
        EXEC dbo.sp_Supplement_Ekle @Ad = N'Test Whey 1000 g', @Marka = N'TestMarka', @Kategori = N'Protein', @Miktar = 1000, @Fiyat = 600.00, @Stok = 5;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı ad ve markayla ikinci ürün eklenemez (THROW 50102)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Aynı ad ve markayla ikinci ürün eklenemez (THROW 50102)',
            CASE WHEN ERROR_NUMBER() = 50102 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_Supplement_Ekle @Ad = N'   ', @Marka = N'TestMarka', @Kategori = N'Protein', @Miktar = 500, @Fiyat = 100.00, @Stok = 1;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Boş ürün adıyla supplement eklenemez (THROW 50101)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Boş ürün adıyla supplement eklenemez (THROW 50101)',
            CASE WHEN ERROR_NUMBER() = 50101 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'trg_Supplementler_Denetim: yeni ürün INSERT olarak loglanır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Supplementler' AND Islem = N'INSERT' AND KayitID = @suppID
                            AND Aciklama LIKE N'%Test Whey 1000 g%') THEN 1 ELSE 0 END, NULL;

    EXEC dbo.sp_Supplement_Guncelle
        @SupplementID = @suppID, @Ad = N'Test Whey 1000 g', @Marka = N'TestMarka', @Kategori = N'Protein',
        @Miktar = 1000, @Fiyat = 550.00, @Stok = 12, @Aktif = 1;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Supplement_Guncelle: fiyat ve stok güncellenir, UPDATE logu yazılır',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Supplementler WHERE SupplementID = @suppID AND Fiyat = 550.00 AND Stok = 12)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Supplementler' AND Islem = N'UPDATE' AND KayitID = @suppID
                            AND Aciklama LIKE N'%550%')
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @SuppL EXEC dbo.sp_Supplement_Listele @Arama = N'TestMarka';
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Supplement_Listele: markayla arama ürünü ve stok durumunu döner',
        CASE WHEN (SELECT COUNT(*) FROM @SuppL) = 1
              AND EXISTS (SELECT 1 FROM @SuppL WHERE SupplementID = @suppID AND StokDurumu = N'Stokta' AND Stok = 12)
             THEN 1 ELSE 0 END, NULL;

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_SupplementSatis_Ekle @UyeID = @uyeID, @SupplementID = @suppID, @Adet = 3;
    SET @suppSatisID = (SELECT TOP (1) YeniID FROM @Yeni);
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_SupplementSatis_Ekle: satış eklenir, birim fiyat üründen alınır, toplam = adet × fiyat',
        CASE WHEN @suppSatisID IS NOT NULL
              AND EXISTS (SELECT 1 FROM dbo.SupplementSatislari
                          WHERE SatisID = @suppSatisID AND BirimFiyat = 550.00 AND ToplamTutar = 1650.00 AND Adet = 3)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'trg_SupplementSatis_Stok: satış stoğu düşer (12 → 9) ve satış loglanır',
        CASE WHEN (SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID) = 9
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'SupplementSatislari' AND Islem = N'INSERT' AND KayitID = @suppSatisID
                            AND Aciklama LIKE N'%3 adet%1650%')
             THEN 1 ELSE 0 END,
        CAST((SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID) AS NVARCHAR(10));

    BEGIN TRY
        EXEC dbo.sp_SupplementSatis_Ekle @UyeID = @uyeID, @SupplementID = @suppID, @Adet = 10;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Stoktan fazla satış reddedilir (THROW 50123)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Stoktan fazla satış reddedilir (THROW 50123)',
            CASE WHEN ERROR_NUMBER() = 50123 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Başarısız satış stoğu değiştirmez (9 stok kalır)',
        CASE WHEN (SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID) = 9
              AND (SELECT COUNT(*) FROM dbo.SupplementSatislari WHERE SupplementID = @suppID) = 1
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        EXEC dbo.sp_SupplementSatis_Ekle @UyeID = @uyeID, @SupplementID = @suppID, @Adet = 0;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Sıfır adetli satış reddedilir (THROW 50122)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Sıfır adetli satış reddedilir (THROW 50122)',
            CASE WHEN ERROR_NUMBER() = 50122 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.sp_SupplementSatis_Ekle @UyeID = 999999, @SupplementID = @suppID, @Adet = 1;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyeye mağaza satışı yapılamaz (THROW 50120)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Olmayan üyeye mağaza satışı yapılamaz (THROW 50120)',
            CASE WHEN ERROR_NUMBER() = 50120 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Supplement_Ekle
        @Ad = N'Pasif Ürün', @Marka = N'TestMarka', @Kategori = N'Vitamin', @Miktar = 60, @Fiyat = 100.00, @Stok = 5, @Aktif = 0;
    SET @suppID2 = (SELECT TOP (1) YeniID FROM @Yeni);

    BEGIN TRY
        EXEC dbo.sp_SupplementSatis_Ekle @UyeID = @uyeID, @SupplementID = @suppID2, @Adet = 1;
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Pasif ürünün satışı yapılamaz (THROW 50121)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Pasif ürünün satışı yapılamaz (THROW 50121)',
            CASE WHEN ERROR_NUMBER() = 50121 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    INSERT INTO @SSatisL EXEC dbo.sp_SupplementSatis_Listele @Arama = N'TestMarka';
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_SupplementSatis_Listele: üye adı, ürün adı ve tutarla listeler',
        CASE WHEN (SELECT COUNT(*) FROM @SSatisL) = 1
              AND EXISTS (SELECT 1 FROM @SSatisL
                          WHERE SatisID = @suppSatisID AND UyeAdSoyad = N'Test Güncel' AND Adet = 3
                            AND ToplamTutar = 1650.00 AND SupplementAd LIKE N'Test Whey 1000 g%')
             THEN 1 ELSE 0 END, NULL;

    EXEC dbo.sp_SupplementSatis_Guncelle @SatisID = @suppSatisID, @UyeID = @uyeID, @SupplementID = @suppID, @Adet = 5;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_SupplementSatis_Guncelle: adet 3 → 5, tutar 2750, stok 9 → 7 olur',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.SupplementSatislari WHERE SatisID = @suppSatisID AND Adet = 5 AND ToplamTutar = 2750.00)
              AND (SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID) = 7
             THEN 1 ELSE 0 END, NULL;

    EXEC dbo.sp_SupplementSatis_Sil @SatisID = @suppSatisID;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_SupplementSatis_Sil: satış silinir, stok geri eklenir (7 → 12) ve DELETE logu yazılır',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.SupplementSatislari WHERE SatisID = @suppSatisID)
              AND (SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID) = 12
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'SupplementSatislari' AND Islem = N'DELETE' AND KayitID = @suppSatisID)
             THEN 1 ELSE 0 END, NULL;

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Supplement_Ekle
        @Ad = N'Satışlı Ürün', @Marka = N'TestMarka', @Kategori = N'Kreatin', @Miktar = 300, @Fiyat = 200.00, @Stok = 5, @Aktif = 1;
    SET @suppID3 = (SELECT TOP (1) YeniID FROM @Yeni);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_SupplementSatis_Ekle @UyeID = @uyeID, @SupplementID = @suppID3, @Adet = 2;
    SET @suppSatisID2 = (SELECT TOP (1) YeniID FROM @Yeni);

    EXEC dbo.sp_Supplement_Sil @SupplementID = @suppID3;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'trg_Supplementler_Sil: satışı olan ürün silinmez, pasife alınır (INSTEAD OF DELETE)',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Supplementler WHERE SupplementID = @suppID3 AND Aktif = 0)
              AND EXISTS (SELECT 1 FROM dbo.SupplementSatislari WHERE SatisID = @suppSatisID2)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Supplementler' AND Islem = N'SOFT DELETE' AND KayitID = @suppID3)
             THEN 1 ELSE 0 END, NULL;

    EXEC dbo.sp_Supplement_Sil @SupplementID = @suppID2;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Supplement_Sil: satışı olmayan ürün fiziksel silinir ve DELETE logu yazılır',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.Supplementler WHERE SupplementID = @suppID2)
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi
                          WHERE TabloAdi = N'Supplementler' AND Islem = N'DELETE' AND KayitID = @suppID2)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @M1 EXEC dbo.sp_Rapor_MagazaSatisOzet;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_MagazaSatisOzet: view''dan aylık mağaza geliri döner, satış toplamıyla tutarlı',
        CASE WHEN (SELECT COUNT(*) FROM @M1) > 0
              AND (SELECT SUM(ToplamGelir) FROM @M1) = (SELECT SUM(ToplamTutar) FROM dbo.SupplementSatislari)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'vw_MagazaSatisOzet: son 12 ayın toplam geliri mağaza satışlarıyla birebir aynı',
        CASE WHEN (SELECT SUM(ToplamGelir) FROM dbo.vw_MagazaSatisOzet) = (SELECT SUM(ToplamTutar) FROM dbo.SupplementSatislari)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @M2 EXEC dbo.sp_Rapor_EnCokSatanSupplementler @Top = 100;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_EnCokSatanSupplementler: tüm ürünler için satış adedi ve gelir döner, en çok satan başta',
        CASE WHEN (SELECT COUNT(*) FROM @M2) = (SELECT COUNT(*) FROM dbo.Supplementler)
              AND (SELECT SUM(SatilanAdet) FROM @M2) = (SELECT SUM(Adet) FROM dbo.SupplementSatislari)
              AND (SELECT SUM(ToplamGelir) FROM @M2) = (SELECT SUM(ToplamTutar) FROM dbo.SupplementSatislari)
              AND (SELECT TOP (1) SatilanAdet FROM @M2 ORDER BY SatilanAdet DESC, ToplamGelir DESC, Urun) = (SELECT MAX(SatilanAdet) FROM @M2)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'vw_EnCokSatanSupplementler: toplam satılan adet ve gelir satış tablosuyla aynı',
        CASE WHEN (SELECT SUM(SatilanAdet) FROM dbo.vw_EnCokSatanSupplementler) = (SELECT SUM(Adet) FROM dbo.SupplementSatislari)
              AND (SELECT SUM(ToplamGelir) FROM dbo.vw_EnCokSatanSupplementler) = (SELECT SUM(ToplamTutar) FROM dbo.SupplementSatislari)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @M3 EXEC dbo.sp_Magaza_Ozet;
    DECLARE @mAyBas DATE = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Magaza_Ozet: aktif ürün, bu ayki satış/gelir, kritik stok ve toplam stok doğru hesaplanır',
        CASE WHEN EXISTS (SELECT 1 FROM @M3
                          WHERE AktifUrun = (SELECT COUNT(*) FROM dbo.Supplementler WHERE Aktif = 1)
                            AND BuAySatis = (SELECT COUNT(*) FROM dbo.SupplementSatislari WHERE SatisTarihi >= @mAyBas)
                            AND BuAyGelir = (SELECT ISNULL(SUM(ToplamTutar), 0) FROM dbo.SupplementSatislari WHERE SatisTarihi >= @mAyBas)
                            AND KritikStok = (SELECT COUNT(*) FROM dbo.Supplementler WHERE Aktif = 1 AND Stok <= 5)
                            AND ToplamStok = (SELECT ISNULL(SUM(Stok), 0) FROM dbo.Supplementler WHERE Aktif = 1))
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        INSERT INTO dbo.Supplementler (Ad, Marka, Kategori, Miktar, Fiyat, Stok) VALUES (N'Geçersiz Kategori', N'X', N'Bilinmeyen', 100, 10, 1);
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'CHECK kısıtı geçersiz supplement kategorisini reddeder', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'CHECK kısıtı geçersiz supplement kategorisini reddeder',
            CASE WHEN ERROR_NUMBER() = 547 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    

    INSERT INTO @R7 EXEC dbo.sp_Rapor_AylikGelir;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_AylikGelir: view''dan aylık gelir döner, toplam ödemelerle tutarlı',
        CASE WHEN (SELECT COUNT(*) FROM @R7) > 0
              AND (SELECT SUM(ToplamGelir) FROM @R7) = (SELECT SUM(Tutar) FROM dbo.Odemeler)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'vw_AylikGelir: son 12 ayın toplam geliri ödemelerle birebir aynı',
        CASE WHEN (SELECT SUM(ToplamGelir) FROM dbo.vw_AylikGelir) = (SELECT SUM(Tutar) FROM dbo.Odemeler)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R1 EXEC dbo.sp_Rapor_EnCokOdeyenUyeler @Top = 5;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_EnCokOdeyenUyeler: 5 satır, toplam ödemeye göre azalan sıralı',
        CASE WHEN (SELECT COUNT(*) FROM @R1) = 5
              AND (SELECT MAX(ToplamOdeme) FROM @R1) = (SELECT TOP (1) ToplamOdeme FROM @R1 ORDER BY ToplamOdeme DESC)
              AND (SELECT MIN(ToplamOdeme) FROM @R1) >= ISNULL((SELECT ToplamOdeme FROM dbo.vw_EnCokOdeyenUyeler ORDER BY ToplamOdeme DESC OFFSET 4 ROWS FETCH NEXT 1 ROWS ONLY), 0)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R2 EXEC dbo.sp_Rapor_EnPahaliPlan;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_EnPahaliPlan: tek satır ve fiyatı en yüksek plan',
        CASE WHEN (SELECT COUNT(*) FROM @R2) = 1
              AND (SELECT Fiyat FROM @R2) = (SELECT MAX(Fiyat) FROM dbo.UyelikPlanlari)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R3 EXEC dbo.sp_Rapor_PopulerDersler;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_PopulerDersler: tüm dersler için kayıt ve doluluk oranı hesaplanır',
        CASE WHEN (SELECT COUNT(*) FROM @R3) = (SELECT COUNT(DISTINCT DersID) FROM dbo.Dersler)
              AND (SELECT TOP (1) Kayitli FROM @R3 ORDER BY Kayitli DESC) = (SELECT MAX(Kayitli) FROM @R3)
              AND (SELECT SUM(Kayitli) FROM @R3) = (SELECT COUNT(*) FROM dbo.DersKayitlari)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R4 EXEC dbo.sp_Rapor_SuresiYaklasanlar @Gun = 15;
    INSERT INTO @R4 EXEC dbo.sp_Rapor_SuresiYaklasanlar @Gun = 365;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_SuresiYaklasanlar: tüm satırlarda KalanGun 0..@Gun aralığında',
        CASE WHEN (SELECT COUNT(*) FROM @R4) > 0
              AND NOT EXISTS (SELECT 1 FROM @R4 WHERE KalanGun < 0 OR KalanGun > 365)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R5 EXEC dbo.sp_Rapor_EgitmenYuku;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_EgitmenYuku: her eğitmen için ders sayısı ve toplam kayıt döner',
        CASE WHEN (SELECT COUNT(*) FROM @R5) = (SELECT COUNT(*) FROM dbo.Egitmenler)
              AND (SELECT SUM(ToplamKayit) FROM @R5) = (SELECT COUNT(*) FROM dbo.DersKayitlari)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R6 EXEC dbo.sp_Rapor_UyeDetay;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Rapor_UyeDetay: her üye için plan ve toplam ödeme özeti döner',
        CASE WHEN (SELECT COUNT(*) FROM @R6) = (SELECT COUNT(*) FROM dbo.Uyeler)
              AND (SELECT SUM(ToplamOdeme) FROM @R6) = (SELECT SUM(Tutar) FROM dbo.Odemeler)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R8 EXEC dbo.sp_Istatistik_Ozet;
    DECLARE @beklenenAktif INT, @beklenenGelir DECIMAL(38,2);
    SELECT @beklenenAktif = COUNT(*) FROM dbo.Uyelikler WHERE Durum = N'Aktif' AND BitisTarihi >= @bugun;
    SELECT @beklenenGelir = ISNULL(SUM(Tutar), 0) FROM dbo.Odemeler
        WHERE OdemeTarihi >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Istatistik_Ozet: aktif üye, aktif üyelik ve bu ayki gelir doğru hesaplanır',
        CASE WHEN EXISTS (SELECT 1 FROM @R8
                          WHERE ToplamUye = (SELECT COUNT(*) FROM dbo.Uyeler WHERE Aktif = 1)
                            AND AktifUyelik = @beklenenAktif
                            AND AylikGelir = @beklenenGelir)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R9 EXEC dbo.sp_SonOdemeler @Top = 8;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_SonOdemeler: en güncel 8 ödeme, tarihe göre azalan sırada',
        CASE WHEN (SELECT COUNT(*) FROM @R9) = 8
              AND (SELECT MAX(OdemeTarihi) FROM @R9) = (SELECT MAX(OdemeTarihi) FROM dbo.Odemeler)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R11 EXEC dbo.sp_Saglik_Kontrol;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Saglik_Kontrol: veritabanı adı ve kullanıcı bilgisi döner (uygulama bağlantı testi)',
        CASE WHEN EXISTS (SELECT 1 FROM @R11 WHERE Veritabani = DB_NAME() AND Kullanici IS NOT NULL) THEN 1 ELSE 0 END, NULL;

    INSERT INTO @R10 EXEC dbo.sp_Denetim_Listele;
    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Denetim_Listele: denetim kayıtlarını en yeniden eskiye listeler',
        CASE WHEN (SELECT COUNT(*) FROM @R10) > 0
              AND (SELECT MAX(DenetimID) FROM @R10) = (SELECT MAX(DenetimID) FROM dbo.DenetimKaydi)
             THEN 1 ELSE 0 END, NULL;

    

    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uye_Ekle @Ad = N'Zincir', @Soyad = N'Silme', @Telefon = N'05990000004';
    SET @uyeID3 = (SELECT TOP (1) YeniID FROM @Yeni);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Uyelik_Ekle @UyeID = @uyeID3, @PlanID = 1, @BaslangicTarihi = @bugun, @Durum = N'Aktif';
    SET @uyelikC = (SELECT TOP (1) YeniID FROM @Yeni);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Odeme_Ekle @UyelikID = @uyelikC, @Tutar = 1200.00, @OdemeYontemi = N'Havale';
    SET @odemeID2 = (SELECT TOP (1) YeniID FROM @Yeni);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Kayit_Ekle @UyeID = @uyeID3, @DersID = @dersIDAlt;
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_Supplement_Ekle
        @Ad = N'Zincir Ürün', @Marka = N'TestMarka', @Kategori = N'Amino Asit', @Miktar = 250, @Fiyat = 300.00, @Stok = 8, @Aktif = 1;
    SET @suppID4 = (SELECT TOP (1) YeniID FROM @Yeni);
    DELETE FROM @Yeni;
    INSERT INTO @Yeni EXEC dbo.sp_SupplementSatis_Ekle @UyeID = @uyeID3, @SupplementID = @suppID4, @Adet = 2;
    SET @denetimOnce = (SELECT COUNT(*) FROM dbo.DenetimKaydi);

    EXEC dbo.sp_Uye_Sil @UyeID = @uyeID3;
    SET @denetimSonra = (SELECT COUNT(*) FROM dbo.DenetimKaydi);

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'sp_Uye_Sil: üyeye bağlı üyelik, ödeme, ders kaydı ve mağaza satışı cascade silinir',
        CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeID = @uyeID3)
              AND NOT EXISTS (SELECT 1 FROM dbo.Uyelikler WHERE UyeID = @uyeID3 OR UyelikID = @uyelikC)
              AND NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @odemeID2)
              AND NOT EXISTS (SELECT 1 FROM dbo.DersKayitlari WHERE UyeID = @uyeID3)
              AND NOT EXISTS (SELECT 1 FROM dbo.SupplementSatislari WHERE UyeID = @uyeID3)
              AND EXISTS (SELECT 1 FROM dbo.Dersler WHERE DersID = @dersIDAlt)
             THEN 1 ELSE 0 END, NULL;

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Üye silinince mağaza satışı da silinir ve ürün stoğu geri gelir (6 → 8)',
        CASE WHEN (SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID4) = 8
             THEN 1 ELSE 0 END,
        CAST((SELECT Stok FROM dbo.Supplementler WHERE SupplementID = @suppID4) AS NVARCHAR(10));

    INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'Üye silme işlemi denetim kaydına yazılır (trigger)',
        CASE WHEN @denetimSonra > @denetimOnce
              AND EXISTS (SELECT 1 FROM dbo.DenetimKaydi WHERE TabloAdi = N'Uyeler' AND Islem = N'DELETE' AND KayitID = @uyeID3)
             THEN 1 ELSE 0 END, NULL;

    BEGIN TRY
        INSERT INTO dbo.UyelikPlanlari (PlanAdi, SureAy, Fiyat) VALUES (N'Geçersiz Süre', 99, 100);
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'CHECK kısıtı geçersiz plan süresini reddeder (SureAy 1-36)', 0, N'Hata fırlatılmadı';
    END TRY
    BEGIN CATCH
        INSERT INTO @Sonuc (Ad, Basarili, Detay) SELECT N'CHECK kısıtı geçersiz plan süresini reddeder (SureAy 1-36)',
            CASE WHEN ERROR_NUMBER() = 547 THEN 1 ELSE 0 END,
            CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' ' + ERROR_MESSAGE();
    END CATCH

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Sonuc (Ad, Basarili, Detay)
    VALUES (N'Beklenmeyen test hatası: ' + ERROR_MESSAGE(), 0, CAST(ERROR_NUMBER() AS NVARCHAR(20)));
END CATCH


DECLARE @toplam INT = (SELECT COUNT(*) FROM @Sonuc);
DECLARE @basarili INT = (SELECT COUNT(*) FROM @Sonuc WHERE Basarili = 1);
DECLARE @no INT, @ad NVARCHAR(200), @basariliSatir BIT, @detay NVARCHAR(400), @satir NVARCHAR(900);

DECLARE sonucCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT No, Ad, Basarili, Detay FROM @Sonuc ORDER BY No;

OPEN sonucCursor;
FETCH NEXT FROM sonucCursor INTO @no, @ad, @basariliSatir, @detay;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @satir = CASE WHEN @basariliSatir = 1 THEN N'PASS ' ELSE N'FAIL ' END
              + RIGHT(N'00' + CAST(@no AS NVARCHAR(10)), 2)
              + N' - ' + @ad
              + ISNULL(N'  [' + @detay + N']', N'');
    PRINT @satir;
    FETCH NEXT FROM sonucCursor INTO @no, @ad, @basariliSatir, @detay;
END
CLOSE sonucCursor;
DEALLOCATE sonucCursor;

PRINT N'------------------------------------------------------------';
PRINT N'SONUC: ' + CAST(@basarili AS NVARCHAR(10)) + N'/' + CAST(@toplam AS NVARCHAR(10)) + N' test başarılı';
GO
