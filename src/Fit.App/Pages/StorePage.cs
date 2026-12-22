using System.Data;
using System.Globalization;

namespace Fit;

/// <summary>
/// Mağaza vitrini: supplement ürün kartları (kategori rengi + stok durumu), kategori/arama filtresi,
/// hızlı satış paneli (üye + adet → sp_SupplementSatis_Ekle) ve son mağaza satışları.
/// Satış yapılınca stok veritabanındaki trigger ile otomatik düşer; kurallar (stok, pasif ürün) SQL'dedir.
/// </summary>
public sealed class StorePage : UserControl, IRefreshable
{
    private static readonly CultureInfo Tr = new("tr-TR");
    private static readonly string[] Categories =
    {
        "Tüm Kategoriler", "Protein", "Kreatin", "Amino Asit", "Vitamin", "Pre-Workout", "Yağ Yakıcı", "Enerji Barı"
    };

    private sealed class Product
    {
        public int Id;
        public string Name = "";
        public string Brand = "";
        public string Category = "";
        public int Amount;
        public decimal Price;
        public int Stock;
        public bool Active;
        public string StockText = "";
        public Color StockColor;
    }

    private sealed class ProductCard
    {
        public required Panel Root { get; init; }
        public required Panel Stripe { get; init; }
        public required Label Price { get; init; }
        public required Label SelectedTag { get; init; }
        public required Product Product { get; init; }
    }

    private readonly FlowLayoutPanel _cards = new();
    private readonly TextBox _search = Ui.Input("Ürün, marka veya kategori ara...");
    private readonly ComboBox _category = Ui.Combo();
    private readonly Label _lblCount = Ui.Label("", 8.5f, Theme.Muted);
    private readonly Label _lblEmpty = Ui.Label("Aramanıza uygun ürün bulunamadı.", 10.5f, Theme.Muted);
    private readonly List<Product> _products = new();
    private readonly List<ProductCard> _productCards = new();
    private readonly System.Windows.Forms.Timer _searchTimer = new() { Interval = 320 };

    private readonly Label _lblSelName = Ui.Label("Ürün seçin", 12.5f, Theme.Text, FontStyle.Bold);
    private readonly Label _lblSelMeta = Ui.Label("Soldaki vitrinden bir ürüne tıkla.", 8.5f, Theme.Muted);
    private readonly Label _lblSelPrice = Ui.Label("—", 19, Theme.Accent, FontStyle.Bold);
    private readonly Label _lblSelStock = Ui.Label("", 9, Theme.Muted, FontStyle.Bold);
    private readonly ComboBox _cmbMember = Ui.Combo();
    private readonly NumericUpDown _numQty = new();
    private readonly Label _lblTotal = Ui.Label("Toplam: —", 14, Theme.Text, FontStyle.Bold);
    private readonly Button _btnSell = Ui.PrimaryButton("SATIŞI TAMAMLA", 336);
    private readonly Label _lblStatus = Ui.Label("", 9, Theme.Muted);
    private readonly Label _lblMonth = Ui.Label("", 9, Theme.Muted);
    private readonly DataGridView _gridRecent = Ui.Grid();

    private Product? _selected;
    private bool _loading;

    public StorePage()
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.Bg;

        var root = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Bg, Margin = new Padding(0)
        };
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 372));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        root.Controls.Add(BuildLeft(), 0, 0);
        root.Controls.Add(BuildRight(), 1, 0);
        Controls.Add(root);

        _searchTimer.Tick += (_, _) =>
        {
            _searchTimer.Stop();
            try { ReloadData(_selected?.Id ?? 0); }
            catch (Exception ex) { Ui.ShowError(this, ex); }
        };
    }

    private Control BuildLeft()
    {
        var left = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Bg, ColumnCount = 1, RowCount = 3,
            Margin = new Padding(0, 0, 16, 0), Padding = new Padding(0)
        };
        left.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        left.RowStyles.Add(new RowStyle(SizeType.Absolute, 50));
        left.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        left.RowStyles.Add(new RowStyle(SizeType.Absolute, 274));

        
        var toolbar = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Bg, Margin = new Padding(0) };
        var lblSearch = Ui.Label("ARA", 8, Theme.Muted, FontStyle.Bold);
        lblSearch.Location = new Point(0, 15);
        _search.Width = 214;
        _search.Location = new Point(36, 6);
        _search.PlaceholderText = "Ürün, marka veya kategori ara...";

        _search.TextChanged += (_, _) =>
        {
            if (_loading) return;
            _searchTimer.Stop();
            _searchTimer.Start();
        };
        _category.Location = new Point(258, 8);
        _category.Width = 180;
        _category.Items.AddRange(Categories);
        _category.SelectedIndex = 0;
        _category.SelectedIndexChanged += (_, _) =>
        {
            if (_loading) return;
            try { ReloadData(_selected?.Id ?? 0); }
            catch (Exception ex) { Ui.ShowError(this, ex); }
        };
        _lblCount.Location = new Point(450, 15);
        toolbar.Controls.Add(lblSearch);
        toolbar.Controls.Add(_search);
        toolbar.Controls.Add(_category);
        toolbar.Controls.Add(_lblCount);
        left.Controls.Add(toolbar, 0, 0);

        
        _cards.Dock = DockStyle.Fill;
        _cards.BackColor = Theme.Bg;
        _cards.AutoScroll = true;
        _cards.WrapContents = true;
        _cards.FlowDirection = FlowDirection.LeftToRight;
        _cards.Padding = new Padding(0, 4, 2, 4);
        _cards.Margin = new Padding(0);
        _lblEmpty.BackColor = Theme.Bg;
        _lblEmpty.Margin = new Padding(4, 24, 0, 0);
        _lblEmpty.Visible = false;
        _cards.Controls.Add(_lblEmpty);
        left.Controls.Add(_cards, 0, 1);

        
        var recentHost = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Bg, Padding = new Padding(0, 12, 0, 0), Margin = new Padding(0) };
        var recentCard = Ui.Card(12);
        recentCard.Dock = DockStyle.Fill;
        var recentLayout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 1, RowCount = 2, Margin = new Padding(0)
        };
        recentLayout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        recentLayout.RowStyles.Add(new RowStyle(SizeType.Absolute, 30));
        recentLayout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        var head = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 2, RowCount = 1, Margin = new Padding(0)
        };
        head.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        head.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        var title = Ui.Label("Son Mağaza Satışları", 10.5f, Theme.Text, FontStyle.Bold);
        title.Anchor = AnchorStyles.Left;
        var hint = Ui.Label("En güncel 8 işlem · stok otomatik düşer, silinince geri eklenir", 8.5f, Theme.Muted);
        hint.Anchor = AnchorStyles.Right;
        hint.Margin = new Padding(0, 6, 0, 0);
        head.Controls.Add(title, 0, 0);
        head.Controls.Add(hint, 1, 0);

        _gridRecent.RowTemplate.Height = 30;
        _gridRecent.ColumnHeadersHeight = 32;
        _gridRecent.DefaultCellStyle.Font = Theme.F(9);
        _gridRecent.ColumnHeadersDefaultCellStyle.Font = Theme.F(8, FontStyle.Bold);
        recentLayout.Controls.Add(head, 0, 0);
        recentLayout.Controls.Add(_gridRecent, 0, 1);
        recentCard.Controls.Add(recentLayout);
        recentHost.Controls.Add(recentCard);
        left.Controls.Add(recentHost, 0, 2);
        return left;
    }

    private Control BuildRight()
    {
        var card = Ui.Card(18);
        var body = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Card, Margin = new Padding(0) };

        var title = Ui.Label("Hızlı Satış", 13, Theme.Text, FontStyle.Bold);
        title.Location = new Point(0, 0);
        var sub = new Label
        {
            Text = "Ürün seç, üyeyi ve adedi belirle.",
            AutoSize = false, Size = new Size(336, 34), Location = new Point(0, 30),
            Font = Theme.F(8.5f), ForeColor = Theme.Muted, BackColor = Color.Transparent
        };

        var selPanel = new Panel { Location = new Point(0, 66), Size = new Size(336, 128), BackColor = Theme.CardAlt };
        _lblSelName.AutoSize = false;
        _lblSelName.AutoEllipsis = true;
        _lblSelName.Location = new Point(12, 10);
        _lblSelName.Size = new Size(312, 24);
        _lblSelName.BackColor = Color.Transparent;
        _lblSelMeta.AutoSize = false;
        _lblSelMeta.AutoEllipsis = true;
        _lblSelMeta.Location = new Point(12, 36);
        _lblSelMeta.Size = new Size(312, 18);
        _lblSelMeta.BackColor = Color.Transparent;
        _lblSelPrice.AutoSize = false;
        _lblSelPrice.Location = new Point(12, 58);
        _lblSelPrice.Size = new Size(200, 38);
        _lblSelPrice.BackColor = Color.Transparent;
        _lblSelPrice.Font = Theme.Display(20, FontStyle.Bold);
        _lblSelStock.AutoSize = false;
        _lblSelStock.Location = new Point(196, 72);
        _lblSelStock.Size = new Size(128, 20);
        _lblSelStock.TextAlign = ContentAlignment.MiddleRight;
        _lblSelStock.BackColor = Color.Transparent;
        selPanel.Controls.Add(_lblSelName);
        selPanel.Controls.Add(_lblSelMeta);
        selPanel.Controls.Add(_lblSelPrice);
        selPanel.Controls.Add(_lblSelStock);

        var lblMember = Ui.Label("ÜYE", 8, Theme.Muted, FontStyle.Bold);
        lblMember.Location = new Point(0, 208);
        _cmbMember.Location = new Point(0, 226);
        _cmbMember.Width = 336;

        var lblQty = Ui.Label("ADET", 8, Theme.Muted, FontStyle.Bold);
        lblQty.Location = new Point(0, 272);
        _numQty.Minimum = 1;
        _numQty.Maximum = 100;
        _numQty.Value = 1;
        _numQty.DecimalPlaces = 0;
        _numQty.Increment = 1;
        _numQty.BackColor = Theme.Input;
        _numQty.ForeColor = Theme.Text;
        _numQty.BorderStyle = BorderStyle.FixedSingle;
        _numQty.Font = Theme.F(11, FontStyle.Bold);
        _numQty.AutoSize = false;
        _numQty.TextAlign = HorizontalAlignment.Center;
        _numQty.Location = new Point(0, 290);
        _numQty.Size = new Size(110, 34);
        _numQty.ValueChanged += (_, _) => UpdateTotal();
        var qtyHint = Ui.Label("1 – 100 adet · stok SQL'de", 8.5f, Theme.Muted);
        qtyHint.Location = new Point(122, 299);

        _lblTotal.Location = new Point(0, 342);
        _lblTotal.AutoSize = false;
        _lblTotal.Size = new Size(336, 30);

        _btnSell.Location = new Point(0, 380);
        _btnSell.Size = new Size(336, 46);
        _btnSell.Font = Theme.F(11, FontStyle.Bold);
        _btnSell.Click += (_, _) => Sell();

        _lblStatus.AutoSize = false;
        _lblStatus.Location = new Point(0, 436);
        _lblStatus.Size = new Size(336, 46);

        var sep = new Panel { Location = new Point(0, 494), Size = new Size(336, 1), BackColor = Theme.Border };
        var monthTitle = Ui.Label("MAĞAZA ÖZETİ (BU AY)", 8, Theme.Muted, FontStyle.Bold);
        monthTitle.Location = new Point(0, 504);
        _lblMonth.AutoSize = false;
        _lblMonth.Location = new Point(0, 522);
        _lblMonth.Size = new Size(336, 44);
        _lblMonth.Text = "";

        body.Controls.Add(title);
        body.Controls.Add(sub);
        body.Controls.Add(selPanel);
        body.Controls.Add(lblMember);
        body.Controls.Add(_cmbMember);
        body.Controls.Add(lblQty);
        body.Controls.Add(_numQty);
        body.Controls.Add(qtyHint);
        body.Controls.Add(_lblTotal);
        body.Controls.Add(_btnSell);
        body.Controls.Add(_lblStatus);
        body.Controls.Add(monthTitle);
        body.Controls.Add(sep);
        body.Controls.Add(_lblMonth);
        card.Controls.Add(body);
        return card;
    }

    public void RefreshData()
    {
        LoadMembers();
        ReloadData(_selected?.Id ?? 0);
    }

    /// <summary>Ekran görüntüsü için: örnek bir üye ve protein ürünü seçer (veri değiştirmez).</summary>
    public void PrepareForScreenshot()
    {
        ActiveControl = null; // arama kutusundaki odak kalksın ki placeholder görünsün
        if (_cmbMember.Items.Count > 0) _cmbMember.SelectedIndex = 0;
        var pick = _products.FirstOrDefault(p => p.Category == "Protein" && p.Active && p.Stock > 0)
                   ?? _products.FirstOrDefault(p => p.Active && p.Stock > 0);
        SelectProduct(pick);
        _numQty.Value = 2;
    }

    private void LoadMembers()
    {
        object? keep = _cmbMember.SelectedValue;
        var table = Db.Query("sp_Uye_Kombo");
        _cmbMember.DisplayMember = "AdSoyad";
        _cmbMember.ValueMember = "UyeID";
        _cmbMember.DataSource = table;
        _cmbMember.SelectedIndex = -1;
        if (keep is not null && keep != DBNull.Value)
        {
            try
            {
                int id = Convert.ToInt32(keep, CultureInfo.InvariantCulture);
                _cmbMember.SelectedValue = id;
            }
            catch
            {
                
            }
        }
        if (_cmbMember.SelectedIndex < 0 && table.Rows.Count > 0)
            _cmbMember.SelectedIndex = 0;
    }

    private void ReloadData(int keepSelectionId)
    {
        _loading = true;
        try
        {
            string search = _search.Text.Trim();
            var table = search.Length == 0
                ? Db.Query("sp_Supplement_Listele")
                : Db.Query("sp_Supplement_Listele", Db.P("@Arama", search));

            _products.Clear();
            int categoryIndex = _category.SelectedIndex;
            string categoryFilter = categoryIndex > 0 && categoryIndex < Categories.Length ? Categories[categoryIndex] : "";

            foreach (DataRow row in table.Rows)
            {
                var p = new Product
                {
                    Id = Convert.ToInt32(row["SupplementID"], CultureInfo.InvariantCulture),
                    Name = row["Ad"]?.ToString() ?? "",
                    Brand = row["Marka"]?.ToString() ?? "",
                    Category = row["Kategori"]?.ToString() ?? "",
                    Amount = Convert.ToInt32(row["Miktar"], CultureInfo.InvariantCulture),
                    Price = Convert.ToDecimal(row["Fiyat"], CultureInfo.InvariantCulture),
                    Stock = Convert.ToInt32(row["Stok"], CultureInfo.InvariantCulture),
                    Active = Convert.ToBoolean(row["Aktif"], CultureInfo.InvariantCulture)
                };
                (p.StockText, p.StockColor) = StockInfo(p);
                if (categoryFilter.Length > 0 && p.Category != categoryFilter) continue;
                _products.Add(p);
            }

            BuildCards(keepSelectionId);
            _lblCount.Text = $"{_products.Count} ürün";

            
            var recent = Db.Query("sp_SupplementSatis_Listele");
            var top = recent.Clone();
            int n = 0;
            foreach (DataRow r in recent.Rows)
            {
                if (n++ >= 8) break;
                top.ImportRow(r);
            }
            _gridRecent.DataSource = top;
            foreach (var hidden in new[] { "SatisID", "UyeID", "SupplementID", "Kategori", "BirimFiyat" })
                if (top.Columns.Contains(hidden))
                    _gridRecent.Columns[hidden]!.Visible = false;
            Ui.ApplyHeaders(_gridRecent, new Dictionary<string, string>
            {
                ["SatisTarihi"] = "Tarih", ["UyeAdSoyad"] = "Üye", ["SupplementAd"] = "Ürün", ["Adet"] = "Adet", ["ToplamTutar"] = "Toplam"
            });
            Ui.ApplyFormats(_gridRecent);
            Ui.SetWeights(_gridRecent, ("SatisTarihi", 25f), ("UyeAdSoyad", 19f), ("SupplementAd", 31f), ("Adet", 7f), ("ToplamTutar", 16f));
            if (_gridRecent.Columns.Contains("SatisTarihi"))
                _gridRecent.Columns["SatisTarihi"]!.DisplayIndex = 0;

            
            var ozet = Db.Query("sp_Magaza_Ozet");
            if (ozet.Rows.Count > 0)
            {
                var r = ozet.Rows[0];
                _lblMonth.Text =
                    $"Bu ay mağaza geliri: {Convert.ToDecimal(r["BuAyGelir"], CultureInfo.InvariantCulture).ToString("N2", Tr)} ₺ ({r["BuAySatis"]} satış)\n" +
                    $"{r["AktifUrun"]} aktif ürün · {r["ToplamStok"]} adet stok · {r["KritikStok"]} kritik stok (≤ 5)";
            }
        }
        finally
        {
            _loading = false;
        }
    }

    private void BuildCards(int keepSelectionId)
    {
        _cards.SuspendLayout();
        foreach (var c in _productCards)
        {
            _cards.Controls.Remove(c.Root);
            c.Root.Dispose();
        }
        _productCards.Clear();

        foreach (var p in _products)
        {
            var catColor = CategoryColor(p.Category);
            var root = new Panel
            {
                Size = new Size(236, 148),
                Margin = new Padding(0, 0, 8, 8),
                BackColor = Theme.CardAlt,
                Cursor = Cursors.Hand
            };
            var stripe = new Panel { Location = new Point(0, 0), Size = new Size(4, 148), BackColor = catColor };

            var badge = new Label
            {
                Text = p.Category.ToUpper(Tr), AutoSize = true, Location = new Point(14, 10),
                Font = Theme.F(7.5f, FontStyle.Bold), ForeColor = catColor, BackColor = Color.Transparent,
                UseMnemonic = false, Cursor = Cursors.Hand
            };
            var stock = new Label
            {
                Text = p.StockText, AutoSize = false, Location = new Point(140, 10), Size = new Size(86, 18),
                TextAlign = ContentAlignment.MiddleRight, Font = Theme.F(8, FontStyle.Bold),
                ForeColor = p.StockColor, BackColor = Color.Transparent, UseMnemonic = false, Cursor = Cursors.Hand
            };
            var name = new Label
            {
                Text = p.Name, AutoSize = false, AutoEllipsis = false, Location = new Point(14, 30), Size = new Size(214, 38),
                Font = Theme.F(10f, FontStyle.Bold), ForeColor = Theme.Text, BackColor = Color.Transparent,
                UseMnemonic = false, Cursor = Cursors.Hand
            };
            var brand = new Label
            {
                Text = $"{p.Brand} · {p.Amount.ToString("N0", Tr)} g/ml", AutoSize = false, AutoEllipsis = true,
                Location = new Point(14, 70), Size = new Size(214, 18),
                Font = Theme.F(8.5f), ForeColor = Theme.Muted, BackColor = Color.Transparent,
                UseMnemonic = false, Cursor = Cursors.Hand
            };
            var price = new Label
            {
                Text = p.Price.ToString("N2", Tr) + " ₺", AutoSize = false, Location = new Point(14, 98), Size = new Size(214, 30),
                Font = Theme.Display(15, FontStyle.Bold), ForeColor = Theme.Accent, BackColor = Color.Transparent,
                UseMnemonic = false, Cursor = Cursors.Hand
            };
            var selTag = new Label
            {
                Text = "SEÇİLİ", AutoSize = false, Location = new Point(160, 124), Size = new Size(68, 16),
                TextAlign = ContentAlignment.MiddleRight, Font = Theme.F(7.5f, FontStyle.Bold),
                ForeColor = Theme.Accent, BackColor = Color.Transparent, UseMnemonic = false,
                Cursor = Cursors.Hand, Visible = false
            };

            var card = new ProductCard { Root = root, Stripe = stripe, Price = price, SelectedTag = selTag, Product = p };
            var clickTargets = new Control[] { root, stripe, badge, stock, name, brand, price, selTag };
            foreach (var target in clickTargets)
                target.Click += (_, _) => SelectProduct(p);

            root.Controls.Add(selTag);
            root.Controls.Add(price);
            root.Controls.Add(brand);
            root.Controls.Add(name);
            root.Controls.Add(stock);
            root.Controls.Add(badge);
            root.Controls.Add(stripe);
            _cards.Controls.Add(root);
            _productCards.Add(card);
        }

        _lblEmpty.Visible = _products.Count == 0;
        if (_products.Count == 0)
        {
            _cards.Controls.SetChildIndex(_lblEmpty, 0);
        }
        _cards.ResumeLayout(true);

        Product? sel = keepSelectionId > 0 ? _products.FirstOrDefault(x => x.Id == keepSelectionId) : null;
        if (sel is null)
            sel = _products.FirstOrDefault(p => p.Active && p.Stock > 0) ?? _products.FirstOrDefault();
        SelectProduct(sel);
    }

    private void SelectProduct(Product? p)
    {
        _selected = p;
        foreach (var c in _productCards)
        {
            bool isSel = p is not null && c.Product.Id == p.Id;
            c.Root.BackColor = isSel ? Theme.AccentDim : Theme.CardAlt;
            c.Stripe.BackColor = isSel ? Theme.Accent : CategoryColor(c.Product.Category);
            c.SelectedTag.Visible = isSel;
            c.Price.ForeColor = isSel ? Theme.AccentHover : Theme.Accent;
        }

        if (p is null)
        {
            _lblSelName.Text = "Ürün seçin";
            _lblSelMeta.Text = "Soldaki vitrinden bir ürüne tıkla.";
            _lblSelPrice.Text = "—";
            _lblSelStock.Text = "";
        }
        else
        {
            _lblSelName.Text = p.Name;
            _lblSelMeta.Text = $"{p.Brand} · {p.Category} · {p.Amount.ToString("N0", Tr)} g/ml";
            _lblSelPrice.Text = p.Price.ToString("N2", Tr) + " ₺";
            _lblSelStock.Text = p.StockText;
            _lblSelStock.ForeColor = p.StockColor;
        }
        UpdateTotal();
    }

    private void UpdateTotal()
    {
        bool canSell = _selected is not null && _selected.Active && _selected.Stock > 0;
        _btnSell.Enabled = canSell;
        if (_selected is null)
        {
            _lblTotal.Text = "Toplam: —";
            return;
        }
        int qty = (int)_numQty.Value;
        decimal total = _selected.Price * qty;
        _lblTotal.Text = $"Toplam: {total.ToString("N2", Tr)} ₺  ({qty} adet)";
        _lblTotal.ForeColor = canSell ? Theme.Text : Theme.Muted;
    }

    private void Sell()
    {
        if (_selected is null)
        {
            SetStatus("Önce vitrinden bir ürün seç.", Theme.Amber);
            return;
        }
        if (_cmbMember.SelectedValue is null || _cmbMember.SelectedValue == DBNull.Value)
        {
            SetStatus("Satış için listeden bir üye seç.", Theme.Amber);
            return;
        }
        if (!_selected.Active)
        {
            SetStatus("Pasif ürün satılamaz. Ürünler sayfasından aktifleştirin.", Theme.Amber);
            return;
        }
        int memberId = Convert.ToInt32(_cmbMember.SelectedValue, CultureInfo.InvariantCulture);
        int qty = (int)_numQty.Value;
        string productName = _selected.Name;
        decimal unit = _selected.Price;
        try
        {
            Db.Exec("sp_SupplementSatis_Ekle",
                Db.P("@UyeID", memberId), Db.P("@SupplementID", _selected.Id), Db.P("@Adet", qty));
            ReloadData(_selected.Id);
            SetStatus($"Satış tamamlandı ✓  {qty} × {productName} = {(unit * qty).ToString("N2", Tr)} ₺  ·  stok güncellendi.", Theme.Green);
            _numQty.Value = 1;
        }
        catch (Exception ex)
        {
            Ui.ShowError(this, ex);
            SetStatus("Satış yapılamadı: " + Ui.FriendlyError(ex), Theme.Red);
        }
    }

    private void SetStatus(string text, Color color)
    {
        _lblStatus.Text = text;
        _lblStatus.ForeColor = color;
    }

    private static (string Text, Color Color) StockInfo(Product p)
    {
        if (!p.Active) return ("Pasif", Theme.Muted);
        if (p.Stock <= 0) return ("Tükendi", Theme.Red);
        if (p.Stock <= 5) return ($"Kritik: {p.Stock}", Theme.Amber);
        return ($"Stok: {p.Stock}", Theme.Green);
    }

    private static Color CategoryColor(string category) => category switch
    {
        "Protein" => Theme.Blue,
        "Kreatin" => Theme.Purple,
        "Amino Asit" => Theme.Green,
        "Vitamin" => Theme.Amber,
        "Pre-Workout" => Theme.Red,
        "Yağ Yakıcı" => Color.FromArgb(251, 146, 60),
        "Enerji Barı" => Color.FromArgb(244, 114, 182),
        _ => Theme.Muted
    };
}
