using System.Data;
using Microsoft.Data.SqlClient;

namespace Fit;


public sealed class ReportsPage : UserControl, IRefreshable
{
    private sealed class ReportDef
    {
        public required string Title { get; init; }
        public required string Description { get; init; }
        public required string Sp { get; init; }
        public SqlParameter[] Params { get; init; } = Array.Empty<SqlParameter>();
        public Dictionary<string, string> Headers { get; init; } = new();
        public string[] Hidden { get; init; } = Array.Empty<string>();
        public (string Column, float Weight)[] Weights { get; init; } = Array.Empty<(string, float)>();
    }

    private static readonly ReportDef[] Reports =
    {
        new()
        {
            Title = "Aylık Gelir",
            Description = "Son 12 ayın ödeme adedi ve toplam geliri (vw_AylikGelir).",
            Sp = "sp_Rapor_AylikGelir",
            Headers = new() { ["Yil"] = "Yıl", ["Ay"] = "Ay", ["OdemeSayisi"] = "Ödeme Sayısı", ["ToplamGelir"] = "Toplam Gelir" },
            Weights = new[] { ("Yil", 16f), ("Ay", 12f), ("OdemeSayisi", 28f), ("ToplamGelir", 44f) }
        },
        new()
        {
            Title = "En Çok Ödeyen Üyeler",
            Description = "Toplam ödemeye göre ilk 5 üye (vw_EnCokOdeyenUyeler).",
            Sp = "sp_Rapor_EnCokOdeyenUyeler",
            Params = new[] { Db.P("@Top", 5) },
            Headers = new() { ["UyeAdSoyad"] = "Üye", ["Telefon"] = "Telefon", ["OdemeSayisi"] = "Ödeme Sayısı", ["ToplamOdeme"] = "Toplam Ödeme" },
            Hidden = new[] { "UyeID" },
            Weights = new[] { ("UyeAdSoyad", 36f), ("Telefon", 24f), ("OdemeSayisi", 18f), ("ToplamOdeme", 22f) }
        },
        new()
        {
            Title = "En Pahalı Plan",
            Description = "Fiyatı en yüksek üyelik planı ve abone sayısı (vw_EnPahaliPlan).",
            Sp = "sp_Rapor_EnPahaliPlan",
            Headers = new() { ["PlanID"] = "No", ["PlanAdi"] = "Plan", ["SureAy"] = "Süre (Ay)", ["Fiyat"] = "Fiyat", ["UyeSayisi"] = "Abone Sayısı" },
            Weights = new[] { ("PlanID", 10f), ("PlanAdi", 30f), ("SureAy", 18f), ("Fiyat", 20f), ("UyeSayisi", 22f) }
        },
        new()
        {
            Title = "Popüler Dersler",
            Description = "Ders kayıt sayısı ve kapasite doluluk oranları (vw_PopulerDersler).",
            Sp = "sp_Rapor_PopulerDersler",
            Headers = new()
            {
                ["DersAdi"] = "Ders", ["Egitmen"] = "Eğitmen", ["Gun"] = "Gün", ["BaslangicSaati"] = "Saat",
                ["Kapasite"] = "Kapasite", ["Kayitli"] = "Kayıtlı", ["DolulukYuzde"] = "Doluluk %"
            },
            Hidden = new[] { "DersID" },
            Weights = new[] { ("DersAdi", 26f), ("Egitmen", 20f), ("Gun", 14f), ("BaslangicSaati", 10f), ("Kapasite", 10f), ("Kayitli", 10f), ("DolulukYuzde", 10f) }
        },
        new()
        {
            Title = "Süresi Yaklaşan Üyelikler",
            Description = "Önümüzdeki 15 gün içinde bitecek aktif üyelikler (vw_SuresiYaklasanUyelikler).",
            Sp = "sp_Rapor_SuresiYaklasanlar",
            Params = new[] { Db.P("@Gun", 15) },
            Headers = new() { ["UyeAdSoyad"] = "Üye", ["Telefon"] = "Telefon", ["PlanAdi"] = "Plan", ["BitisTarihi"] = "Bitiş", ["KalanGun"] = "Kalan Gün" },
            Hidden = new[] { "UyelikID" },
            Weights = new[] { ("UyeAdSoyad", 32f), ("Telefon", 22f), ("PlanAdi", 20f), ("BitisTarihi", 16f), ("KalanGun", 10f) }
        },
        new()
        {
            Title = "Eğitmen Ders Yükü",
            Description = "Eğitmen başına ders sayısı ve toplam kayıt (vw_EgitmenDersYuku).",
            Sp = "sp_Rapor_EgitmenYuku",
            Headers = new() { ["EgitmenAdSoyad"] = "Eğitmen", ["Uzmanlik"] = "Uzmanlık", ["DersSayisi"] = "Ders Sayısı", ["ToplamKayit"] = "Toplam Kayıt" },
            Hidden = new[] { "EgitmenID" },
            Weights = new[] { ("EgitmenAdSoyad", 30f), ("Uzmanlik", 32f), ("DersSayisi", 18f), ("ToplamKayit", 20f) }
        },
        new()
        {
            Title = "Üye Detay",
            Description = "Üyelerin plan, üyelik ve toplam ödeme özeti (vw_UyeDetay).",
            Sp = "sp_Rapor_UyeDetay",
            Headers = new()
            {
                ["AdSoyad"] = "Üye", ["Telefon"] = "Telefon", ["Email"] = "E-posta", ["PlanAdi"] = "Plan",
                ["BaslangicTarihi"] = "Başlangıç", ["BitisTarihi"] = "Bitiş", ["Durum"] = "Durum", ["ToplamOdeme"] = "Toplam Ödeme"
            },
            Hidden = new[] { "UyeID" },
            Weights = new[] { ("AdSoyad", 20f), ("Telefon", 15f), ("Email", 20f), ("PlanAdi", 12f), ("BaslangicTarihi", 13f), ("BitisTarihi", 13f), ("Durum", 12f), ("ToplamOdeme", 14f) }
        },
        new()
        {
            Title = "Denetim Kayıtları",
            Description = "Trigger'ların üye, ödeme, ders ve mağaza işlemleri için yazdığı log kayıtları.",
            Sp = "sp_Denetim_Listele",
            Headers = new()
            {
                ["TabloAdi"] = "Tablo", ["Islem"] = "İşlem", ["KayitID"] = "Kayıt No", ["Aciklama"] = "Açıklama",
                ["Kullanici"] = "Kullanıcı", ["Tarih"] = "Tarih"
            },
            Hidden = new[] { "DenetimID" },
            Weights = new[] { ("TabloAdi", 10f), ("Islem", 11f), ("KayitID", 8f), ("Aciklama", 42f), ("Kullanici", 18f), ("Tarih", 16f) }
        },
        new()
        {
            Title = "Mağaza Satış Özeti",
            Description = "Son 12 ayın mağaza (supplement) satış adedi ve toplam geliri (vw_MagazaSatisOzet).",
            Sp = "sp_Rapor_MagazaSatisOzet",
            Headers = new() { ["Yil"] = "Yıl", ["Ay"] = "Ay", ["SatisSayisi"] = "Satış Sayısı", ["ToplamGelir"] = "Toplam Gelir" },
            Weights = new[] { ("Yil", 16f), ("Ay", 12f), ("SatisSayisi", 28f), ("ToplamGelir", 44f) }
        },
        new()
        {
            Title = "En Çok Satan Supplementler",
            Description = "Ürün başına satılan adet, toplam gelir ve kalan stok (vw_EnCokSatanSupplementler).",
            Sp = "sp_Rapor_EnCokSatanSupplementler",
            Params = new[] { Db.P("@Top", 10) },
            Headers = new()
            {
                ["Urun"] = "Ürün", ["Kategori"] = "Kategori", ["SatisSayisi"] = "Satış Sayısı", ["SatilanAdet"] = "Satılan Adet",
                ["ToplamGelir"] = "Toplam Gelir", ["Stok"] = "Kalan Stok"
            },
            Hidden = new[] { "SupplementID" },
            Weights = new[] { ("Urun", 34f), ("Kategori", 14f), ("SatisSayisi", 12f), ("SatilanAdet", 12f), ("ToplamGelir", 14f), ("Stok", 12f) }
        }
    };

    private readonly DataGridView _grid = Ui.Grid();
    private readonly Label _lblReportTitle = Ui.Label("", 13, Theme.Text, FontStyle.Bold);
    private readonly Label _lblReportDesc = Ui.Label("", 8.5f, Theme.Muted);
    private readonly Label _lblCount = Ui.Label("", 8.5f, Theme.Muted);
    private readonly Label _lblSp = Ui.Label("", 8.5f, Theme.Muted);
    private readonly List<Button> _buttons = new();
    private readonly ToolTip _toolTip = new();
    private int _selected = -1;

    public ReportsPage()
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.Bg;

        var root = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Bg, Margin = new Padding(0)
        };
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 340));
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        
        var left = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 1, RowCount = 3,
            Padding = new Padding(14, 14, 14, 12), Margin = new Padding(0, 0, 16, 0)
        };
        left.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        left.RowStyles.Add(new RowStyle(SizeType.Absolute, 32));
        left.RowStyles.Add(new RowStyle(SizeType.Absolute, 30));
        left.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var leftTitle = Ui.Label("Raporlar", 12, Theme.Text, FontStyle.Bold);
        leftTitle.Dock = DockStyle.Fill;
        var leftHint = Ui.Label("Özel sorgular · view sonuçları · denetim", 8.5f, Theme.Muted);
        leftHint.Dock = DockStyle.Top;
        left.Controls.Add(leftTitle, 0, 0);
        left.Controls.Add(leftHint, 0, 1);

        var list = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 1,
            RowCount = Reports.Length + 1, AutoScroll = true, Margin = new Padding(0, 6, 0, 0)
        };
        list.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        for (int i = 0; i < Reports.Length; i++)
        {
            list.RowStyles.Add(new RowStyle(SizeType.Absolute, 46));
            int index = i;
            var def = Reports[i];
            var button = new Button
            {
                Text = def.Title,
                Dock = DockStyle.Fill,
                Margin = new Padding(0, 0, 0, 4),
                FlatStyle = FlatStyle.Flat,
                BackColor = Theme.Card,
                ForeColor = Theme.Text,
                Font = Theme.F(9.5f),
                TextAlign = ContentAlignment.MiddleLeft,
                Padding = new Padding(14, 0, 6, 0),
                Cursor = Cursors.Hand,
                UseVisualStyleBackColor = false,
                UseMnemonic = false
            };
            button.FlatAppearance.BorderSize = 0;
            button.FlatAppearance.MouseOverBackColor = Theme.CardAlt;
            button.FlatAppearance.MouseDownBackColor = Theme.CardAlt;
            button.Click += (_, _) => ShowReport(index);
            _toolTip.SetToolTip(button, def.Description);
            _buttons.Add(button);
            list.Controls.Add(button, 0, i);
        }
        list.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        left.Controls.Add(list, 0, 2);

        
        var right = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 1, RowCount = 3,
            Padding = new Padding(16, 12, 16, 10), Margin = new Padding(0)
        };
        right.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        right.RowStyles.Add(new RowStyle(SizeType.Absolute, 58));
        right.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        right.RowStyles.Add(new RowStyle(SizeType.Absolute, 30));

        var head = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 2, RowCount = 2, Margin = new Padding(0)
        };
        head.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        head.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        head.RowStyles.Add(new RowStyle(SizeType.Absolute, 32));
        head.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        _lblReportTitle.Dock = DockStyle.Fill;
        _lblReportDesc.Dock = DockStyle.Fill;
        _lblCount.Anchor = AnchorStyles.Right | AnchorStyles.Bottom;
        _lblCount.Margin = new Padding(0, 0, 0, 2);
        head.Controls.Add(_lblReportTitle, 0, 0);
        head.Controls.Add(_lblCount, 1, 0);
        head.SetColumnSpan(_lblReportDesc, 2);
        head.Controls.Add(_lblReportDesc, 0, 1);

        _lblSp.Dock = DockStyle.Fill;
        _lblSp.Font = new Font("Consolas", 8.5f);
        _lblSp.TextAlign = ContentAlignment.MiddleLeft;

        right.Controls.Add(head, 0, 0);
        right.Controls.Add(_grid, 0, 1);
        right.Controls.Add(_lblSp, 0, 2);

        root.Controls.Add(left, 0, 0);
        root.Controls.Add(right, 1, 0);
        Controls.Add(root);
    }

    public void RefreshData()
    {
        ShowReport(_selected >= 0 ? _selected : 0);
    }

    public void ShowReport(int index)
    {
        if (index < 0 || index >= Reports.Length) return;
        _selected = index;
        var def = Reports[index];

        for (int i = 0; i < _buttons.Count; i++)
        {
            bool active = i == index;
            var b = _buttons[i];
            b.BackColor = active ? Theme.AccentDim : Theme.Card;
            b.ForeColor = active ? Theme.Accent : Theme.Muted;
            b.Font = Theme.F(9.5f, active ? FontStyle.Bold : FontStyle.Regular);
        }

        _lblReportTitle.Text = def.Title;
        _lblReportDesc.Text = def.Description;
        _lblSp.Text = "Kaynak: " + def.Sp + (def.Params.Length > 0 ? "  (" + string.Join(", ", def.Params.Select(p => $"{p.ParameterName} = {p.Value}")) + ")" : string.Empty);

        try
        {
            // Rapor tanımları statik tutulduğu için parametreler her çağrıda yeniden üretilmeli
            // (aynı SqlParameter nesnesi ikinci bir komuta eklenemez).
            var freshParams = def.Params.Select(p => Db.P(p.ParameterName, p.Value)).ToArray();
            var table = Db.Query(def.Sp, freshParams);
            _grid.DataSource = table;

            foreach (var hidden in def.Hidden)
                if (table.Columns.Contains(hidden))
                    _grid.Columns[hidden]!.Visible = false;

            Ui.ApplyHeaders(_grid, def.Headers);
            Ui.ApplyFormats(_grid);
            Ui.SetWeights(_grid, def.Weights);

            _lblCount.Text = $"{table.Rows.Count} satır";
        }
        catch (Exception ex)
        {
            _lblCount.Text = "Hata";
            Ui.ShowError(this, ex);
        }
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing) _toolTip.Dispose();
        base.Dispose(disposing);
    }
}
