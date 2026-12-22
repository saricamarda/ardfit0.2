namespace Fit;


public static class CrudConfigs
{
    public static CrudConfig Uyeler() => new()
    {
        Title = "Üyeler",
        EntityName = "üye",
        KeyColumn = "UyeID",
        ListSp = "sp_Uye_Listele",
        InsertSp = "sp_Uye_Ekle",
        UpdateSp = "sp_Uye_Guncelle",
        DeleteSp = "sp_Uye_Sil",
        DeletePrompt = "Bu üyeyi silmek istediğinize emin misiniz?\n\nÜyeye bağlı üyelikler, ödemeler ve ders kayıtları da silinir.",
        Fields = new[]
        {
            new FieldDef { Column = "Ad", Label = "Ad", Required = true, Placeholder = "Örn. Ayşe" },
            new FieldDef { Column = "Soyad", Label = "Soyad", Required = true, Placeholder = "Örn. Yılmaz" },
            new FieldDef { Column = "Telefon", Label = "Telefon", Required = true, Placeholder = "05xx xxx xx xx" },
            new FieldDef { Column = "Email", Label = "E-posta", Placeholder = "ornek@eposta.com" },
            new FieldDef { Column = "DogumTarihi", Label = "Doğum Tarihi", Kind = FieldKind.Date },
            new FieldDef
            {
                Column = "Cinsiyet", Label = "Cinsiyet", Kind = FieldKind.Combo, Required = true,
                Items = new[] { "Kadın", "Erkek", "Belirtilmedi" }, Default = "Belirtilmedi"
            },
            new FieldDef { Column = "Aktif", Label = "Aktif üye", Kind = FieldKind.Bool, Default = true }
        },
        Headers = new()
        {
            ["UyeID"] = "No", ["Ad"] = "Ad", ["Soyad"] = "Soyad", ["Telefon"] = "Telefon",
            ["Email"] = "E-posta", ["DogumTarihi"] = "Doğum Tarihi", ["Cinsiyet"] = "Cinsiyet",
            ["KayitTarihi"] = "Kayıt Tarihi", ["Aktif"] = "Aktif"
        },
        HiddenColumns = new() { "AdSoyad", "KayitTarihi" },
        Weights = new()
        {
            ["UyeID"] = 7, ["Ad"] = 12, ["Soyad"] = 13, ["Telefon"] = 14,
            ["Email"] = 22, ["DogumTarihi"] = 16, ["Cinsiyet"] = 12, ["Aktif"] = 8
        }
    };

    public static CrudConfig Planlar() => new()
    {
        Title = "Üyelik Planları",
        EntityName = "plan",
        KeyColumn = "PlanID",
        ListSp = "sp_Plan_Listele",
        InsertSp = "sp_Plan_Ekle",
        UpdateSp = "sp_Plan_Guncelle",
        DeleteSp = "sp_Plan_Sil",
        NewButtonText = "Yeni Plan",
        DeletePrompt = "Bu üyelik planını silmek istediğinize emin misiniz?",
        Fields = new[]
        {
            new FieldDef { Column = "PlanAdi", Label = "Plan Adı", Required = true, Placeholder = "Örn. 3 Aylık" },
            new FieldDef { Column = "SureAy", Label = "Süre (Ay)", Kind = FieldKind.Number, Min = 1, Max = 36, Default = 1 },
            new FieldDef { Column = "Fiyat", Label = "Fiyat (₺)", Kind = FieldKind.Money, Min = 0, Max = 1_000_000, Increment = 100, Default = 1200m },
            new FieldDef { Column = "Aciklama", Label = "Açıklama", Kind = FieldKind.Multiline, Placeholder = "Plan avantajları..." },
            new FieldDef { Column = "Aktif", Label = "Aktif plan", Kind = FieldKind.Bool, Default = true }
        },
        Headers = new()
        {
            ["PlanID"] = "No", ["PlanAdi"] = "Plan Adı", ["SureAy"] = "Süre (Ay)", ["Fiyat"] = "Fiyat",
            ["Aciklama"] = "Açıklama", ["Aktif"] = "Aktif"
        },
        Weights = new() { ["PlanID"] = 7, ["PlanAdi"] = 20, ["SureAy"] = 11, ["Fiyat"] = 14, ["Aciklama"] = 37, ["Aktif"] = 9 }
    };

    public static CrudConfig Egitmenler() => new()
    {
        Title = "Eğitmenler",
        EntityName = "eğitmen",
        KeyColumn = "EgitmenID",
        ListSp = "sp_Egitmen_Listele",
        InsertSp = "sp_Egitmen_Ekle",
        UpdateSp = "sp_Egitmen_Guncelle",
        DeleteSp = "sp_Egitmen_Sil",
        NewButtonText = "Yeni Eğitmen",
        DeletePrompt = "Bu eğitmeni silmek istediğinize emin misiniz?",
        Fields = new[]
        {
            new FieldDef { Column = "Ad", Label = "Ad", Required = true, Placeholder = "Örn. Melis" },
            new FieldDef { Column = "Soyad", Label = "Soyad", Required = true, Placeholder = "Örn. Doğan" },
            new FieldDef { Column = "Uzmanlik", Label = "Uzmanlık", Required = true, Placeholder = "Örn. Yoga & Pilates" },
            new FieldDef { Column = "Telefon", Label = "Telefon", Placeholder = "05xx xxx xx xx" },
            new FieldDef { Column = "Maas", Label = "Maaş (₺)", Kind = FieldKind.Money, Min = 0, Max = 1_000_000, Increment = 1000, Default = 36000m },
            new FieldDef { Column = "IseGirisTarihi", Label = "İşe Giriş Tarihi", Kind = FieldKind.Date, DefaultToday = true, Required = true },
            new FieldDef { Column = "Aktif", Label = "Aktif eğitmen", Kind = FieldKind.Bool, Default = true }
        },
        Headers = new()
        {
            ["EgitmenID"] = "No", ["Ad"] = "Ad", ["Soyad"] = "Soyad", ["Uzmanlik"] = "Uzmanlık",
            ["Telefon"] = "Telefon", ["Maas"] = "Maaş", ["IseGirisTarihi"] = "İşe Giriş", ["Aktif"] = "Aktif"
        },
        HiddenColumns = new() { "AdSoyad" },
        Weights = new()
        {
            ["EgitmenID"] = 6, ["Ad"] = 11, ["Soyad"] = 12, ["Uzmanlik"] = 21,
            ["Telefon"] = 15, ["Maas"] = 11, ["IseGirisTarihi"] = 14, ["Aktif"] = 8
        }
    };

    public static CrudConfig Dersler() => new()
    {
        Title = "Dersler",
        EntityName = "ders",
        KeyColumn = "DersID",
        ListSp = "sp_Ders_Listele",
        InsertSp = "sp_Ders_Ekle",
        UpdateSp = "sp_Ders_Guncelle",
        DeleteSp = "sp_Ders_Sil",
        NewButtonText = "Yeni Ders",
        DeletePrompt = "Bu dersi silmek istediğinize emin misiniz?\n\nKayıtlı üyesi olan dersler silinmez, pasife alınır (INSTEAD OF DELETE trigger).",
        SoftDeleteColumn = "Aktif",
        SoftDeleteMessage = "Dersin kayıtlı üyeleri olduğu için silinmedi; pasife alındı (Aktif = Hayır).",
        Fields = new[]
        {
            new FieldDef { Column = "DersAdi", Label = "Ders Adı", Required = true, Placeholder = "Örn. Pilates" },
            new FieldDef
            {
                Column = "EgitmenID", Label = "Eğitmen", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Egitmen_Kombo", ComboValue = "EgitmenID", ComboDisplay = "Etiket"
            },
            new FieldDef { Column = "Salon", Label = "Salon", Required = true, Placeholder = "Örn. Stüdyo", Default = "Salon A" },
            new FieldDef { Column = "Kapasite", Label = "Kapasite", Kind = FieldKind.Number, Min = 1, Max = 100, Default = 12 },
            new FieldDef
            {
                Column = "Gun", Label = "Gün", Kind = FieldKind.Combo, Required = true,
                Items = new[] { "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar" },
                Default = "Pazartesi"
            },
            new FieldDef { Column = "BaslangicSaati", Label = "Başlangıç Saati (SS:DD)", Kind = FieldKind.Time, Required = true, Default = "18:30" },
            new FieldDef { Column = "SureDk", Label = "Süre (Dakika)", Kind = FieldKind.Number, Min = 15, Max = 180, Increment = 5, Default = 60 },
            new FieldDef { Column = "Aktif", Label = "Aktif ders", Kind = FieldKind.Bool, Default = true }
        },
        Headers = new()
        {
            ["DersID"] = "No", ["DersAdi"] = "Ders", ["EgitmenAdSoyad"] = "Eğitmen", ["Salon"] = "Salon",
            ["Kapasite"] = "Kapasite", ["Gun"] = "Gün", ["BaslangicSaati"] = "Saat", ["SureDk"] = "Süre",
            ["Aktif"] = "Aktif", ["Kayitli"] = "Kayıtlı"
        },
        HiddenColumns = new() { "EgitmenID" },
        Weights = new()
        {
            ["DersID"] = 6, ["DersAdi"] = 20, ["EgitmenAdSoyad"] = 19, ["Salon"] = 11, ["Kapasite"] = 13,
            ["Gun"] = 11, ["BaslangicSaati"] = 9, ["SureDk"] = 9, ["Aktif"] = 8, ["Kayitli"] = 10
        }
    };

    public static CrudConfig Uyelikler() => new()
    {
        Title = "Üyelikler",
        EntityName = "üyelik",
        KeyColumn = "UyelikID",
        ListSp = "sp_Uyelik_Listele",
        InsertSp = "sp_Uyelik_Ekle",
        UpdateSp = "sp_Uyelik_Guncelle",
        DeleteSp = "sp_Uyelik_Sil",
        NewButtonText = "Yeni Üyelik",
        DeletePrompt = "Bu üyeliği silmek istediğinize emin misiniz?\n\nÜyeliğe bağlı tüm ödeme kayıtları da silinir.",
        Fields = new[]
        {
            new FieldDef
            {
                Column = "UyeID", Label = "Üye", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Uye_Kombo", ComboValue = "UyeID", ComboDisplay = "AdSoyad"
            },
            new FieldDef
            {
                Column = "PlanID", Label = "Üyelik Planı", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Plan_Kombo", ComboValue = "PlanID", ComboDisplay = "Etiket"
            },
            new FieldDef { Column = "BaslangicTarihi", Label = "Başlangıç Tarihi", Kind = FieldKind.Date, DefaultToday = true, Required = true },
            new FieldDef
            {
                Column = "Durum", Label = "Durum", Kind = FieldKind.Combo, Required = true,
                Items = new[] { "Aktif", "Beklemede", "İptal", "Süresi Doldu" }, Default = "Aktif"
            }
        },
        Headers = new()
        {
            ["UyelikID"] = "No", ["UyeAdSoyad"] = "Üye", ["PlanAdi"] = "Plan", ["BaslangicTarihi"] = "Başlangıç",
            ["BitisTarihi"] = "Bitiş", ["Durum"] = "Durum", ["KalanGun"] = "Kalan Gün"
        },
        HiddenColumns = new() { "UyeID", "PlanID" },
        Weights = new()
        {
            ["UyelikID"] = 7, ["UyeAdSoyad"] = 24, ["PlanAdi"] = 16, ["BaslangicTarihi"] = 15,
            ["BitisTarihi"] = 14, ["Durum"] = 13, ["KalanGun"] = 11
        }
    };

    public static CrudConfig Odemeler() => new()
    {
        Title = "Ödemeler",
        EntityName = "ödeme",
        KeyColumn = "OdemeID",
        ListSp = "sp_Odeme_Listele",
        InsertSp = "sp_Odeme_Ekle",
        UpdateSp = "sp_Odeme_Guncelle",
        DeleteSp = "sp_Odeme_Sil",
        NewButtonText = "Yeni Ödeme",
        DeletePrompt = "Bu ödeme kaydını silmek istediğinize emin misiniz?",
        Fields = new[]
        {
            new FieldDef
            {
                Column = "UyelikID", Label = "Üyelik", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Uyelik_Kombo", ComboValue = "UyelikID", ComboDisplay = "Etiket"
            },
            new FieldDef { Column = "Tutar", Label = "Tutar (₺)", Kind = FieldKind.Money, Min = 1, Max = 1_000_000, Increment = 50, Default = 1200m, Required = true },
            new FieldDef { Column = "OdemeTarihi", Label = "Ödeme Tarihi", Kind = FieldKind.Date, DefaultToday = true, Required = true },
            new FieldDef
            {
                Column = "OdemeYontemi", Label = "Ödeme Yöntemi", Kind = FieldKind.Combo, Required = true,
                Items = new[] { "Nakit", "Kredi Kartı", "Havale", "Online" }, Default = "Kredi Kartı"
            },
            new FieldDef { Column = "Aciklama", Label = "Açıklama", Placeholder = "Örn. Aylık üyelik ödemesi" }
        },
        Headers = new()
        {
            ["OdemeID"] = "No", ["UyeAdSoyad"] = "Üye", ["PlanAdi"] = "Plan", ["Tutar"] = "Tutar",
            ["OdemeTarihi"] = "Ödeme Tarihi", ["OdemeYontemi"] = "Yöntem", ["Aciklama"] = "Açıklama"
        },
        HiddenColumns = new() { "UyelikID" },
        Weights = new()
        {
            ["OdemeID"] = 6, ["UyeAdSoyad"] = 20, ["PlanAdi"] = 13, ["Tutar"] = 12,
            ["OdemeTarihi"] = 16, ["OdemeYontemi"] = 15, ["Aciklama"] = 20
        }
    };

    public static CrudConfig Kayitlar() => new()
    {
        Title = "Ders Kayıtları",
        EntityName = "ders kaydı",
        KeyColumn = "KayitID",
        ListSp = "sp_Kayit_Listele",
        InsertSp = "sp_Kayit_Ekle",
        UpdateSp = "sp_Kayit_Guncelle",
        DeleteSp = "sp_Kayit_Sil",
        NewButtonText = "Yeni Kayıt",
        DeletePrompt = "Bu ders kaydını silmek istediğinize emin misiniz?",
        Fields = new[]
        {
            new FieldDef
            {
                Column = "UyeID", Label = "Üye", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Uye_Kombo", ComboValue = "UyeID", ComboDisplay = "AdSoyad"
            },
            new FieldDef
            {
                Column = "DersID", Label = "Ders", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Ders_Kombo", ComboValue = "DersID", ComboDisplay = "Etiket"
            }
        },
        Headers = new()
        {
            ["KayitID"] = "No", ["UyeAdSoyad"] = "Üye", ["DersAdi"] = "Ders", ["Gun"] = "Gün",
            ["BaslangicSaati"] = "Saat", ["KayitTarihi"] = "Kayıt Tarihi"
        },
        HiddenColumns = new() { "UyeID", "DersID" },
        Weights = new()
        {
            ["KayitID"] = 8, ["UyeAdSoyad"] = 25, ["DersAdi"] = 22, ["Gun"] = 15,
            ["BaslangicSaati"] = 12, ["KayitTarihi"] = 18
        }
    };

    public static CrudConfig Supplementler() => new()
    {
        Title = "Mağaza Ürünleri",
        EntityName = "ürün",
        KeyColumn = "SupplementID",
        ListSp = "sp_Supplement_Listele",
        InsertSp = "sp_Supplement_Ekle",
        UpdateSp = "sp_Supplement_Guncelle",
        DeleteSp = "sp_Supplement_Sil",
        NewButtonText = "Yeni Ürün",
        DeletePrompt = "Bu supplement ürününü silmek istediğinize emin misiniz?\n\nSatışı olan ürünler silinmez, pasife alınır (INSTEAD OF DELETE trigger).",
        SoftDeleteColumn = "Aktif",
        SoftDeleteMessage = "Ürünün mağaza satışları olduğu için silinmedi; pasife alındı (Aktif = Hayır).",
        Fields = new[]
        {
            new FieldDef { Column = "Ad", Label = "Ürün Adı", Required = true, Placeholder = "Örn. Whey Protein 2280 g" },
            new FieldDef { Column = "Marka", Label = "Marka", Required = true, Placeholder = "Örn. Hardline" },
            new FieldDef
            {
                Column = "Kategori", Label = "Kategori", Kind = FieldKind.Combo, Required = true,
                Items = new[] { "Protein", "Kreatin", "Amino Asit", "Vitamin", "Pre-Workout", "Yağ Yakıcı", "Enerji Barı" },
                Default = "Protein"
            },
            new FieldDef { Column = "Miktar", Label = "Miktar (g / ml / adet)", Kind = FieldKind.Number, Min = 10, Max = 10000, Increment = 10, Default = 500 },
            new FieldDef { Column = "Fiyat", Label = "Fiyat (₺)", Kind = FieldKind.Money, Min = 1, Max = 1_000_000, Increment = 50, Default = 500m, Required = true },
            new FieldDef { Column = "Stok", Label = "Stok Adedi", Kind = FieldKind.Number, Min = 0, Max = 100000, Increment = 1, Default = 10 },
            new FieldDef { Column = "Aktif", Label = "Aktif ürün", Kind = FieldKind.Bool, Default = true }
        },
        Headers = new()
        {
            ["SupplementID"] = "No", ["Ad"] = "Ürün", ["Marka"] = "Marka", ["Kategori"] = "Kategori",
            ["Miktar"] = "Miktar", ["Fiyat"] = "Fiyat", ["Stok"] = "Stok", ["StokDurumu"] = "Durum", ["Aktif"] = "Aktif"
        },
        Weights = new()
        {
            ["SupplementID"] = 6, ["Ad"] = 22, ["Marka"] = 13, ["Kategori"] = 12,
            ["Miktar"] = 9, ["Fiyat"] = 11, ["Stok"] = 8, ["StokDurumu"] = 10, ["Aktif"] = 8
        }
    };

    public static CrudConfig SupplementSatislari() => new()
    {
        Title = "Mağaza Satışları",
        EntityName = "mağaza satışı",
        KeyColumn = "SatisID",
        ListSp = "sp_SupplementSatis_Listele",
        InsertSp = "sp_SupplementSatis_Ekle",
        UpdateSp = "sp_SupplementSatis_Guncelle",
        DeleteSp = "sp_SupplementSatis_Sil",
        NewButtonText = "Yeni Satış",
        DeletePrompt = "Bu mağaza satış kaydını silmek istediğinize emin misiniz?\n\nSatış silinince adet kadar stok ürüne geri eklenir.",
        Fields = new[]
        {
            new FieldDef
            {
                Column = "UyeID", Label = "Üye", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Uye_Kombo", ComboValue = "UyeID", ComboDisplay = "AdSoyad"
            },
            new FieldDef
            {
                Column = "SupplementID", Label = "Ürün", Kind = FieldKind.Combo, Required = true,
                ComboSp = "sp_Supplement_Kombo", ComboValue = "SupplementID", ComboDisplay = "Etiket"
            },
            new FieldDef { Column = "Adet", Label = "Adet", Kind = FieldKind.Number, Min = 1, Max = 100, Increment = 1, Default = 1 }
        },
        Headers = new()
        {
            ["SatisID"] = "No", ["UyeAdSoyad"] = "Üye", ["SupplementAd"] = "Ürün", ["Kategori"] = "Kategori",
            ["Adet"] = "Adet", ["BirimFiyat"] = "Birim Fiyat", ["ToplamTutar"] = "Toplam", ["SatisTarihi"] = "Satış Tarihi"
        },
        HiddenColumns = new() { "UyeID", "SupplementID" },
        Weights = new()
        {
            ["SatisID"] = 6, ["UyeAdSoyad"] = 19, ["SupplementAd"] = 22, ["Kategori"] = 11,
            ["Adet"] = 7, ["BirimFiyat"] = 11, ["ToplamTutar"] = 11, ["SatisTarihi"] = 15
        }
    };
}
