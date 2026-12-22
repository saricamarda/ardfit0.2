using System.Data;
using System.Globalization;

namespace Fit;


public sealed class DashboardPage : UserControl, IRefreshable
{
    private static readonly CultureInfo Tr = new("tr-TR");

    private readonly StatCard _cardUye = new("Toplam Üye", Theme.Accent);
    private readonly StatCard _cardAktif = new("Aktif Üyelik", Theme.Green);
    private readonly StatCard _cardGelir = new("Bu Ay Gelir", Theme.Blue);
    private readonly StatCard _cardYaklasan = new("Yaklaşan Bitiş", Theme.Amber);
    private readonly StatCard _cardMagaza = new("Mağaza Geliri", Theme.Purple);

    private readonly RevenueChart _chart = new() { Dock = DockStyle.Fill };
    private readonly Label _lblChartTotal = Ui.Label("", 9.5f, Theme.Accent, FontStyle.Bold);
    private readonly DataGridView _gridExpiring = Ui.Grid();
    private readonly DataGridView _gridRecent = Ui.Grid();

    public DashboardPage()
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.Bg;

        var root = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 3,
            BackColor = Theme.Bg, Margin = new Padding(0)
        };
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        root.RowStyles.Add(new RowStyle(SizeType.Absolute, 112));
        root.RowStyles.Add(new RowStyle(SizeType.Absolute, 290));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        
        var stats = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 5, RowCount = 1,
            BackColor = Theme.Bg, Margin = new Padding(0)
        };
        for (int i = 0; i < 5; i++) stats.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 20));
        stats.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        _cardMagaza.Margin = new Padding(0);
        stats.Controls.Add(_cardUye, 0, 0);
        stats.Controls.Add(_cardAktif, 1, 0);
        stats.Controls.Add(_cardGelir, 2, 0);
        stats.Controls.Add(_cardYaklasan, 3, 0);
        stats.Controls.Add(_cardMagaza, 4, 0);
        root.Controls.Add(stats, 0, 0);

        
        var middle = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Bg, Margin = new Padding(0, 12, 0, 0)
        };
        middle.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 58));
        middle.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 42));
        middle.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var chartCard = BuildChartCard();
        chartCard.Margin = new Padding(0, 0, 16, 0);
        var expiringCard = BuildExpiringCard();
        middle.Controls.Add(chartCard, 0, 0);
        middle.Controls.Add(expiringCard, 1, 0);
        root.Controls.Add(middle, 0, 1);

        
        var recentCard = BuildRecentCard();
        recentCard.Margin = new Padding(0, 12, 0, 0);
        root.Controls.Add(recentCard, 0, 2);

        Controls.Add(root);
    }

    private Control BuildChartCard()
    {
        var card = Ui.Card(16);
        card.Padding = new Padding(18, 10, 18, 8);

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 2,
            BackColor = Theme.Card, Margin = new Padding(0)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 38));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var head = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Card, Margin = new Padding(0)
        };
        head.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        head.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        var title = Ui.Label("Aylık Gelir Trendi", 11, Theme.Text, FontStyle.Bold);
        title.Anchor = AnchorStyles.Left;
        _lblChartTotal.Anchor = AnchorStyles.Right;
        _lblChartTotal.Margin = new Padding(0, 5, 0, 0);
        head.Controls.Add(title, 0, 0);
        head.Controls.Add(_lblChartTotal, 1, 0);

        layout.Controls.Add(head, 0, 0);
        layout.Controls.Add(_chart, 0, 1);
        card.Controls.Add(layout);
        return card;
    }

    private Control BuildExpiringCard()
    {
        var card = Ui.Card(16);
        card.Padding = new Padding(16, 10, 16, 8);

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 2,
            BackColor = Theme.Card, Margin = new Padding(0)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 38));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var head = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Card, Margin = new Padding(0)
        };
        head.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        head.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        var title = Ui.Label("Bitişi Yaklaşan Üyelikler", 11, Theme.Text, FontStyle.Bold);
        title.Anchor = AnchorStyles.Left;
        var hint = Ui.Label("15 gün", 8.5f, Theme.Accent, FontStyle.Bold);
        hint.Anchor = AnchorStyles.Right;
        hint.Margin = new Padding(0, 5, 0, 0);
        head.Controls.Add(title, 0, 0);
        head.Controls.Add(hint, 1, 0);

        _gridExpiring.RowTemplate.Height = 36;
        _gridExpiring.ColumnHeadersHeight = 38;
        _gridExpiring.DefaultCellStyle.Font = Theme.F(9);
        _gridExpiring.ColumnHeadersDefaultCellStyle.Font = Theme.F(8f, FontStyle.Bold);

        layout.Controls.Add(head, 0, 0);
        layout.Controls.Add(_gridExpiring, 0, 1);
        card.Controls.Add(layout);
        return card;
    }

    private Control BuildRecentCard()
    {
        var card = Ui.Card(16);
        card.Padding = new Padding(16, 10, 16, 8);

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 2,
            BackColor = Theme.Card, Margin = new Padding(0)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 38));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var head = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Card, Margin = new Padding(0)
        };
        head.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        head.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        var title = Ui.Label("Son Ödemeler", 11, Theme.Text, FontStyle.Bold);
        title.Anchor = AnchorStyles.Left;
        var hint = Ui.Label("En güncel 8 işlem", 8.5f, Theme.Muted);
        hint.Anchor = AnchorStyles.Right;
        hint.Margin = new Padding(0, 5, 0, 0);
        head.Controls.Add(title, 0, 0);
        head.Controls.Add(hint, 1, 0);

        _gridRecent.RowTemplate.Height = 36;
        _gridRecent.ColumnHeadersHeight = 36;

        layout.Controls.Add(head, 0, 0);
        layout.Controls.Add(_gridRecent, 0, 1);
        card.Controls.Add(layout);
        return card;
    }

    public void RefreshData()
    {
        
        var summary = Db.Query("sp_Istatistik_Ozet");
        if (summary.Rows.Count > 0)
        {
            var r = summary.Rows[0];
            _cardUye.SetValue(Convert.ToInt32(r["ToplamUye"]).ToString("N0", Tr), "Aktif üye kaydı");
            _cardAktif.SetValue(Convert.ToInt32(r["AktifUyelik"]).ToString("N0", Tr),
                $"{r["AktifDers"]} aktif ders · {r["AktifEgitmen"]} eğitmen");
            _cardGelir.SetValue(Convert.ToDecimal(r["AylikGelir"]).ToString("N0", Tr) + " ₺",
                "Bu ay tahsil edilen");
            _cardYaklasan.SetValue(Convert.ToInt32(r["YaklasanBitis"]).ToString("N0", Tr),
                "Önümüzdeki 15 gün");
        }

        
        var store = Db.Query("sp_Magaza_Ozet");
        if (store.Rows.Count > 0)
        {
            var s = store.Rows[0];
            _cardMagaza.SetValue(Convert.ToDecimal(s["BuAyGelir"]).ToString("N0", Tr) + " ₺",
                $"{s["BuAySatis"]} satış · {s["AktifUrun"]} ürün");
        }

        
        var revenue = Db.Query("sp_Rapor_AylikGelir");
        var points = new List<(string Label, decimal Value)>();
        foreach (DataRow row in revenue.Rows)
        {
            int year = Convert.ToInt32(row["Yil"]);
            int month = Convert.ToInt32(row["Ay"]);
            if (month is < 1 or > 12) continue;
            string label = new DateTime(year, month, 1).ToString("MMM", Tr);
            points.Add((label, Convert.ToDecimal(row["ToplamGelir"])));
        }
        var lastSix = points.Skip(Math.Max(0, points.Count - 6)).ToList();
        _chart.SetData(lastSix);
        _lblChartTotal.Text = lastSix.Count == 0
            ? string.Empty
            : "Son 6 ay toplamı · " + lastSix.Sum(p => p.Value).ToString("N0", Tr) + " ₺";

        
        var expiring = Db.Query("sp_Rapor_SuresiYaklasanlar", Db.P("@Gun", 15));
        _gridExpiring.DataSource = expiring;
        HideColumns(_gridExpiring, "UyelikID", "Telefon");
        Ui.ApplyHeaders(_gridExpiring, new Dictionary<string, string>
        {
            ["UyeAdSoyad"] = "Üye", ["PlanAdi"] = "Plan", ["BitisTarihi"] = "Bitiş", ["KalanGun"] = "Kalan"
        });
        Ui.ApplyFormats(_gridExpiring);
        Ui.SetWeights(_gridExpiring, ("UyeAdSoyad", 40), ("PlanAdi", 24), ("BitisTarihi", 22), ("KalanGun", 14));

        
        var recent = Db.Query("sp_SonOdemeler", Db.P("@Top", 8));
        _gridRecent.DataSource = recent;
        HideColumns(_gridRecent, "OdemeID");
        Ui.ApplyHeaders(_gridRecent, new Dictionary<string, string>
        {
            ["Uye"] = "Üye", ["PlanAdi"] = "Plan", ["Tutar"] = "Tutar", ["OdemeTarihi"] = "Tarih", ["OdemeYontemi"] = "Yöntem"
        });
        Ui.ApplyFormats(_gridRecent);
        Ui.SetWeights(_gridRecent, ("Uye", 32), ("PlanAdi", 20), ("Tutar", 16), ("OdemeTarihi", 16), ("OdemeYontemi", 16));
    }

    private static void HideColumns(DataGridView grid, params string[] names)
    {
        foreach (var name in names)
            if (grid.Columns.Contains(name))
                grid.Columns[name]!.Visible = false;
    }
}
