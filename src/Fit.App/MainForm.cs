using System.Globalization;

namespace Fit;


public sealed class MainForm : Form
{
    public sealed record PageMeta(string Title, string Subtitle);

    public static readonly (string Key, string Menu, PageMeta Meta)[] NavItems =
    {
        ("dashboard", "Genel Bakış",     new("Genel Bakış",          "FIT performans özeti ve güncel hareketler")),
        ("uyeler",     "Üyeler",         new("Üyeler",              "Üye kayıtlarını yönetin, arayın ve güncelleyin")),
        ("planlar",    "Üyelik Planları",new("Üyelik Planları",     "Paketleri, süreleri ve fiyatları yönetin")),
        ("egitmenler", "Eğitmenler",     new("Eğitmenler",          "Eğitmen kadrosu ve maaş bilgileri")),
        ("dersler",    "Dersler",        new("Dersler",             "Haftalık ders programı, kapasite ve doluluk")),
        ("uyelikler",  "Üyelikler",      new("Üyelikler",           "Üye–plan eşleşmeleri ve geçerlilik süreleri")),
        ("odemeler",   "Ödemeler",       new("Ödemeler",            "Tahsilat kayıtları ve ödeme yöntemleri")),
        ("kayitlar",   "Ders Kayıtları", new("Ders Kayıtları",      "Üyelerin derslere kaydı (kapasite kontrollü)")),
        ("magaza",     "Mağaza",         new("Mağaza",              "Supplement vitrini, stok durumu ve hızlı satış")),
        ("urunler",    "Mağaza Ürünleri", new("Mağaza Ürünleri",    "Supplement ürünleri, fiyatlar ve stok yönetimi")),
        ("satislar",   "Mağaza Satışları", new("Mağaza Satışları",  "Satış kayıtları; düzenleme ve silme (stok otomatik güncellenir)")),
        ("raporlar",   "Raporlar",       new("Raporlar",            "Özel sorgular, view sonuçları, mağaza raporları ve denetim kayıtları"))
    };

    private AppSettings _settings;
    private readonly Dictionary<string, Control> _pages = new();
    private readonly Dictionary<string, NavButton> _navButtons = new();
    private readonly Panel _content;
    private readonly Label _lblTitle;
    private readonly Label _lblSubtitle;
    private readonly Label _lblDate;
    private Label _lblConn = null!;
    private string _current = "dashboard";

    public string CurrentPage => _current;

    public MainForm(AppSettings settings)
    {
        _settings = settings;
        AppSettings.Current = settings;
        Db.ConnectionString = settings.ConnectionString;

        Text = "FIT — Spor Salonu Yönetim Sistemi";
        BackColor = Theme.Bg;
        ForeColor = Theme.Text;
        Font = Theme.F(9.5f);
        ClientSize = new Size(1440, 900);
        MinimumSize = new Size(1200, 760);
        StartPosition = FormStartPosition.CenterScreen;
        AutoScaleMode = AutoScaleMode.Dpi;
        KeyPreview = true;
        DoubleBuffered = true;

        var root = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            RowCount = 2,
            BackColor = Theme.Bg,
            Margin = new Padding(0),
            Padding = new Padding(0)
        };
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 244));
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        root.RowStyles.Add(new RowStyle(SizeType.Absolute, 84));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var sidebar = BuildSidebar();
        root.Controls.Add(sidebar, 0, 0);
        root.SetRowSpan(sidebar, 2);

        var header = BuildHeader(out _lblTitle, out _lblSubtitle, out _lblDate);
        root.Controls.Add(header, 1, 0);

        _content = new Panel
        {
            Dock = DockStyle.Fill,
            BackColor = Theme.Bg,
            Padding = new Padding(22, 16, 22, 18),
            Margin = new Padding(0)
        };
        root.Controls.Add(_content, 1, 1);

        Controls.Add(root);

        KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.F5 && _current is not null)
            {
                ReloadAll();
                e.Handled = true;
            }
        };
    }

    private Control BuildSidebar()
    {
        var panel = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            BackColor = Theme.Sidebar,
            ColumnCount = 1,
            RowCount = 3,
            Margin = new Padding(0),
            Padding = new Padding(0)
        };
        panel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        panel.RowStyles.Add(new RowStyle(SizeType.Absolute, 84));
        panel.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        panel.RowStyles.Add(new RowStyle(SizeType.Absolute, 112));

        
        var logo = new Panel { Dock = DockStyle.Fill, Padding = new Padding(18, 22, 12, 12), BackColor = Theme.Sidebar };
        var mark = new Panel { Location = new Point(18, 20), Size = new Size(40, 40), BackColor = Theme.Accent };
        mark.Controls.Add(new Label
        {
            Text = "F",
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleCenter,
            Font = Theme.Display(19, FontStyle.Bold),
            ForeColor = Color.FromArgb(10, 14, 10),
            BackColor = Color.Transparent
        });
        var brand = new FlowLayoutPanel
        {
            Location = new Point(68, 17),
            Size = new Size(170, 30),
            FlowDirection = FlowDirection.LeftToRight,
            WrapContents = false,
            BackColor = Theme.Sidebar,
            Margin = new Padding(0)
        };
        brand.Controls.Add(new Label
        {
            Text = "FIT", AutoSize = true, Font = Theme.Display(22, FontStyle.Bold),
            ForeColor = Theme.Accent, BackColor = Color.Transparent, Margin = new Padding(0)
        });
        var tagline = new Label
        {
            Text = "SPOR SALONU YÖNETİMİ",
            AutoSize = true,
            Location = new Point(69, 47),
            Font = Theme.F(7.5f, FontStyle.Bold),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent
        };
        logo.Controls.Add(mark);
        logo.Controls.Add(brand);
        logo.Controls.Add(tagline);
        panel.Controls.Add(logo, 0, 0);

        
        var navHost = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Sidebar, AutoScroll = true, Padding = new Padding(0, 8, 0, 8) };
        var nav = new TableLayoutPanel
        {
            Dock = DockStyle.Top,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            ColumnCount = 1,
            BackColor = Theme.Sidebar,
            Margin = new Padding(0),
            Padding = new Padding(0)
        };
        nav.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        int row = 0;
        foreach (var item in NavItems)
        {
            nav.RowStyles.Add(new RowStyle(SizeType.Absolute, 46));
            var btn = new NavButton(item.Menu);
            string key = item.Key;
            btn.Click += (_, _) => ShowPage(key);
            _navButtons[key] = btn;
            nav.Controls.Add(btn, 0, row++);
        }
        nav.RowCount = row;
        navHost.Controls.Add(nav);
        panel.Controls.Add(navHost, 0, 1);

        
        var footer = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            BackColor = Theme.Sidebar,
            ColumnCount = 1,
            RowCount = 4,
            Padding = new Padding(18, 8, 18, 14),
            Margin = new Padding(0)
        };
        footer.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        footer.RowStyles.Add(new RowStyle(SizeType.Absolute, 22));
        footer.RowStyles.Add(new RowStyle(SizeType.Absolute, 20));
        footer.RowStyles.Add(new RowStyle(SizeType.Absolute, 10));
        footer.RowStyles.Add(new RowStyle(SizeType.Absolute, 36));

        var status = new FlowLayoutPanel { Dock = DockStyle.Fill, BackColor = Theme.Sidebar, Margin = new Padding(0), WrapContents = false };
        var dot = new Panel { Size = new Size(8, 8), BackColor = Theme.Green, Margin = new Padding(0, 6, 8, 0) };
        _lblConn = new Label
        {
            Text = "SQL Server bağlı",
            AutoSize = true,
            Font = Theme.F(8.5f, FontStyle.Bold),
            ForeColor = Theme.Text,
            BackColor = Color.Transparent,
            Margin = new Padding(0)
        };
        status.Controls.Add(dot);
        status.Controls.Add(_lblConn);
        footer.Controls.Add(status, 0, 0);

        footer.Controls.Add(new Label
        {
            Text = "FIT v1.1  ·  VTYS Dönem Projesi",
            AutoSize = true,
            Font = Theme.F(8),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent,
            Margin = new Padding(0)
        }, 0, 1);

        var settingsBtn = Ui.GhostButton("Bağlantı Ayarları", 206);
        settingsBtn.Height = 34;
        settingsBtn.Dock = DockStyle.Fill;
        settingsBtn.Click += (_, _) => OpenSettings();
        footer.Controls.Add(settingsBtn, 0, 3);

        panel.Controls.Add(footer, 0, 2);
        return panel;
    }

    private Control BuildHeader(out Label title, out Label subtitle, out Label date)
    {
        var header = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            BackColor = Theme.Bg,
            ColumnCount = 2,
            RowCount = 1,
            Padding = new Padding(24, 0, 22, 0),
            Margin = new Padding(0)
        };
        header.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        header.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        header.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var left = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 2,
            BackColor = Theme.Bg,
            Margin = new Padding(0, 10, 0, 8)
        };
        left.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        left.RowStyles.Add(new RowStyle(SizeType.Absolute, 38));
        left.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        title = new Label
        {
            Text = "Genel Bakış",
            AutoSize = true,
            Font = Theme.Display(20, FontStyle.Bold),
            ForeColor = Theme.Text,
            BackColor = Color.Transparent,
            Margin = new Padding(0, 0, 0, 0)
        };
        subtitle = new Label
        {
            Text = "",
            AutoSize = true,
            Font = Theme.F(9.5f),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent,
            Margin = new Padding(1, 0, 0, 0)
        };
        left.Controls.Add(title, 0, 0);
        left.Controls.Add(subtitle, 0, 1);
        header.Controls.Add(left, 0, 0);

        var right = new FlowLayoutPanel
        {
            AutoSize = true,
            FlowDirection = FlowDirection.RightToLeft,
            WrapContents = false,
            Anchor = AnchorStyles.Right,
            BackColor = Theme.Bg,
            Margin = new Padding(0)
        };

        var refresh = Ui.GhostButton("Yenile  ⟳", 104);
        refresh.Height = 36;
        refresh.Margin = new Padding(0, 23, 0, 0);
        refresh.Click += (_, _) => ReloadAll();

        var dateWrap = new Panel { Size = new Size(200, 84), BackColor = Theme.Bg, Margin = new Padding(0, 0, 14, 0) };
        var dateLabel = new Label
        {
            Text = FormatToday(),
            AutoSize = true,
            Font = Theme.F(9.5f),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent,
            Location = new Point(0, 32)
        };
        date = dateLabel;
        dateWrap.Controls.Add(dateLabel);
        dateWrap.Resize += (_, _) => dateLabel.Left = dateWrap.Width - dateLabel.Width;

        right.Controls.Add(refresh);
        right.Controls.Add(dateWrap);
        header.Controls.Add(right, 1, 0);

        return header;
    }

    private static string FormatToday()
    {
        var tr = new CultureInfo("tr-TR");
        var now = DateTime.Now;
        var text = now.ToString("dd MMMM yyyy, dddd", tr);
        return char.ToUpper(text[0], tr) + text[1..];
    }

    private UserControl CreatePage(string key) => key switch
    {
        "dashboard" => new DashboardPage(),
        "uyeler"    => new CrudPage(CrudConfigs.Uyeler()),
        "planlar"   => new CrudPage(CrudConfigs.Planlar()),
        "egitmenler"=> new CrudPage(CrudConfigs.Egitmenler()),
        "dersler"   => new CrudPage(CrudConfigs.Dersler()),
        "uyelikler" => new CrudPage(CrudConfigs.Uyelikler()),
        "odemeler"  => new CrudPage(CrudConfigs.Odemeler()),
        "kayitlar"  => new CrudPage(CrudConfigs.Kayitlar()),
        "magaza"    => new StorePage(),
        "urunler"   => new CrudPage(CrudConfigs.Supplementler()),
        "satislar"  => new CrudPage(CrudConfigs.SupplementSatislari()),
        "raporlar"  => new ReportsPage(),
        _ => throw new ArgumentException("Bilinmeyen sayfa: " + key)
    };

    private Panel BuildErrorPanel(string key, Exception ex)
    {
        var panel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Bg };
        var card = Ui.Card(28);
        card.Dock = DockStyle.Top;
        card.Height = 250;

        var title = Ui.Label("Veritabanına bağlanılamadı", 15, Theme.Red, FontStyle.Bold);
        title.Location = new Point(4, 6);
        var msg = Ui.Label(Ui.FriendlyError(ex), 10, Theme.Muted);
        msg.MaximumSize = new Size(820, 0);
        msg.Location = new Point(4, 46);
        var hint = Ui.Label(
            "Bağlantı dizesini kontrol edip tekrar deneyin. Varsayılan: Server=localhost;Database=FitDB;Integrated Security=True;",
            8.5f, Theme.Muted);
        hint.Location = new Point(4, 110);
        var retry = Ui.PrimaryButton("Tekrar Dene", 140);
        retry.Location = new Point(4, 160);
        retry.Click += (_, _) => ReloadAll();
        var set = Ui.GhostButton("Bağlantı Ayarları", 160);
        set.Location = new Point(154, 160);
        set.Click += (_, _) => OpenSettings();

        card.Controls.Add(title);
        card.Controls.Add(msg);
        card.Controls.Add(hint);
        card.Controls.Add(retry);
        card.Controls.Add(set);
        panel.Controls.Add(card);
        return panel;
    }

    public void ShowPage(string key)
    {
        var meta = NavItems.First(n => n.Key == key);
        _lblTitle.Text = meta.Meta.Title;
        _lblSubtitle.Text = meta.Meta.Subtitle;
        _current = key;

        foreach (var (k, btn) in _navButtons)
            btn.Active = k == key;

        if (!_pages.TryGetValue(key, out var page))
            page = CreateAndLoad(key);
        else if (page is IRefreshable refreshable)
        {
            try { refreshable.RefreshData(); }
            catch (Exception ex)
            {
                ReplacePage(key, page, ex);
                page = _pages[key];
            }
        }

        foreach (Control c in _content.Controls)
            c.Visible = ReferenceEquals(c, page);

        if (page.Parent is null)
            _content.Controls.Add(page);
        page.Visible = true;
        page.BringToFront();
    }

    private Control CreateAndLoad(string key)
    {
        try
        {
            var page = CreatePage(key);
            page.Dock = DockStyle.Fill;
            if (page is IRefreshable refreshable)
                refreshable.RefreshData();
            _content.Controls.Add(page);
            _pages[key] = page;
            return page;
        }
        catch (Exception ex)
        {
            var errorPage = BuildErrorPanel(key, ex);
            errorPage.Dock = DockStyle.Fill;
            _content.Controls.Add(errorPage);
            _pages[key] = errorPage;
            return errorPage;
        }
    }

    private void ReplacePage(string key, Control oldPage, Exception ex)
    {
        _content.Controls.Remove(oldPage);
        _pages.Remove(key);
        oldPage.Dispose();
        var errorPage = CreateAndLoad(key);
        errorPage.Visible = true;
    }

    
    public void ReloadAll()
    {
        var keys = _pages.Keys.ToList();
        foreach (var key in keys)
        {
            var page = _pages[key];
            _pages.Remove(key);
            _content.Controls.Remove(page);
            page.Dispose();
        }
        ShowPage(_current);
    }

    private void OpenSettings()
    {
        using var dialog = new SettingsDialog(_settings);
        if (dialog.ShowDialog(this) != DialogResult.OK) return;

        _settings = dialog.Settings;
        AppSettings.Current = _settings;
        Db.ConnectionString = _settings.ConnectionString;
        try { _settings.Save(); } catch {  }

        var keys = _pages.Keys.ToList();
        foreach (var key in keys)
        {
            var page = _pages[key];
            _pages.Remove(key);
            _content.Controls.Remove(page);
            page.Dispose();
        }
        ShowPage(_current);
    }

    public void ShowPageForScreenshot(string key)
    {
        ShowPage(key);
    }

    public void SelectFirstRowForScreenshot(string key)
    {
        if (_pages.TryGetValue(key, out var page) && page is CrudPage crud)
            crud.SelectFirstRow();
        Application.DoEvents();
    }

    public void SelectReportForScreenshot(string key, int index)
    {
        if (_pages.TryGetValue(key, out var page) && page is ReportsPage reports)
        {
            reports.ShowReport(index);
            Application.DoEvents();
        }
    }

    public void PrepareStoreForScreenshot()
    {
        if (_pages.TryGetValue("magaza", out var page) && page is StorePage store)
        {
            store.PrepareForScreenshot();
            Application.DoEvents();
        }
    }
}
