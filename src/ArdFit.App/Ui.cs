using System.Data;
using System.Globalization;
using System.Reflection;
using Microsoft.Data.SqlClient;

namespace ArdFit;


public static class Ui
{
    private static readonly HashSet<string> DateOnlyColumns = new(StringComparer.OrdinalIgnoreCase)
    {
        "DogumTarihi", "BaslangicTarihi", "BitisTarihi", "IseGirisTarihi", "OdemeTarihi"
    };

    public static Label Label(string text, float size = 9.5f, Color? color = null,
        FontStyle style = FontStyle.Regular) => new()
    {
        Text = text,
        AutoSize = true,
        Font = Theme.F(size, style),
        ForeColor = color ?? Theme.Text,
        BackColor = Color.Transparent,
        UseMnemonic = false
    };

    public static TextBox Input(string? placeholder = null, bool multiline = false) => new()
    {
        PlaceholderText = placeholder ?? string.Empty,
        BackColor = Theme.Input,
        ForeColor = Theme.Text,
        BorderStyle = BorderStyle.FixedSingle,
        Font = Theme.F(10),
        Multiline = multiline,
        AutoSize = false,
        Height = multiline ? 62 : 32
    };

    public static ComboBox Combo()
    {
        var combo = new ComboBox
        {
            DropDownStyle = ComboBoxStyle.DropDownList,
            FlatStyle = FlatStyle.Flat,
            BackColor = Theme.Input,
            ForeColor = Theme.Text,
            Font = Theme.F(10),
            Height = 32,
            IntegralHeight = false,
            DropDownHeight = 260,
            DrawMode = DrawMode.OwnerDrawFixed,
            ItemHeight = 24
        };

        
        combo.DrawItem += (_, e) =>
        {
            if (e.Index < 0) return;
            var source = combo;
            bool selected = (e.State & DrawItemState.Selected) == DrawItemState.Selected;
            bool focused = (e.State & DrawItemState.ComboBoxEdit) == DrawItemState.ComboBoxEdit;

            using var back = new SolidBrush(selected && !focused ? Theme.AccentDim : Theme.Input);
            e.Graphics.FillRectangle(back, e.Bounds);

            var text = source.GetItemText(source.Items[e.Index]);
            var color = selected && !focused ? Theme.Accent
                      : focused ? Theme.Text
                      : e.ForeColor;
            TextRenderer.DrawText(e.Graphics, text, source.Font,
                new Rectangle(e.Bounds.X + 8, e.Bounds.Y, e.Bounds.Width - 10, e.Bounds.Height),
                color, TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
        };

        return combo;
    }

    public static Button PrimaryButton(string text, int width = 130)
    {
        var b = new Button
        {
            Text = text,
            Width = width,
            Height = 38,
            FlatStyle = FlatStyle.Flat,
            BackColor = Theme.Accent,
            ForeColor = Color.FromArgb(10, 14, 10),
            Font = Theme.F(10, FontStyle.Bold),
            Cursor = Cursors.Hand,
            UseVisualStyleBackColor = false,
            TabStop = true
        };
        b.FlatAppearance.BorderSize = 0;
        b.FlatAppearance.MouseOverBackColor = Theme.AccentHover;
        b.FlatAppearance.MouseDownBackColor = Color.FromArgb(170, 220, 0);
        return b;
    }

    public static Button GhostButton(string text, int width = 110)
    {
        var b = new Button
        {
            Text = text,
            Width = width,
            Height = 38,
            FlatStyle = FlatStyle.Flat,
            BackColor = Theme.CardAlt,
            ForeColor = Theme.Text,
            Font = Theme.F(9.5f, FontStyle.Bold),
            Cursor = Cursors.Hand,
            UseVisualStyleBackColor = false
        };
        b.FlatAppearance.BorderSize = 1;
        b.FlatAppearance.BorderColor = Theme.Border;
        b.FlatAppearance.MouseOverBackColor = Color.FromArgb(30, 43, 56);
        return b;
    }

    public static Button DangerButton(string text, int width = 110)
    {
        var b = new Button
        {
            Text = text,
            Width = width,
            Height = 38,
            FlatStyle = FlatStyle.Flat,
            BackColor = Color.FromArgb(40, 18, 22),
            ForeColor = Theme.Red,
            Font = Theme.F(9.5f, FontStyle.Bold),
            Cursor = Cursors.Hand,
            UseVisualStyleBackColor = false
        };
        b.FlatAppearance.BorderSize = 1;
        b.FlatAppearance.BorderColor = Color.FromArgb(80, 36, 44);
        b.FlatAppearance.MouseOverBackColor = Color.FromArgb(70, 28, 36);
        return b;
    }

    public static DataGridView Grid()
    {
        var g = new DataGridView
        {
            Dock = DockStyle.Fill,
            BackgroundColor = Theme.Card,
            BorderStyle = BorderStyle.None,
            AllowUserToAddRows = false,
            AllowUserToDeleteRows = false,
            AllowUserToResizeRows = false,
            ReadOnly = true,
            RowHeadersVisible = false,
            SelectionMode = DataGridViewSelectionMode.FullRowSelect,
            MultiSelect = false,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            AutoSizeRowsMode = DataGridViewAutoSizeRowsMode.None,
            EnableHeadersVisualStyles = false,
            GridColor = Theme.BorderSoft,
            CellBorderStyle = DataGridViewCellBorderStyle.SingleHorizontal,
            ColumnHeadersBorderStyle = DataGridViewHeaderBorderStyle.None,
            ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing,
            ColumnHeadersHeight = 42,
            Font = Theme.F(9.5f),
            ShowCellToolTips = true,
            StandardTab = true
        };

        g.RowTemplate.Height = 40;

        g.ColumnHeadersDefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Theme.Header,
            ForeColor = Theme.Muted,
            Font = Theme.F(8.5f, FontStyle.Bold),
            Alignment = DataGridViewContentAlignment.MiddleLeft,
            Padding = new Padding(10, 0, 4, 0),
            SelectionBackColor = Theme.Header,
            SelectionForeColor = Theme.Muted,
            WrapMode = DataGridViewTriState.False
        };

        g.DefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Theme.Card,
            ForeColor = Theme.Text,
            SelectionBackColor = Color.FromArgb(28, 42, 26),
            SelectionForeColor = Theme.Text,
            Alignment = DataGridViewContentAlignment.MiddleLeft,
            Padding = new Padding(10, 0, 4, 0),
            WrapMode = DataGridViewTriState.False,
            NullValue = "—"
        };

        g.AlternatingRowsDefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Color.FromArgb(13, 19, 27),
            ForeColor = Theme.Text,
            SelectionBackColor = Color.FromArgb(28, 42, 26),
            SelectionForeColor = Theme.Text,
            Padding = new Padding(10, 0, 4, 0)
        };

        g.DataBindingComplete += (_, _) => ApplyFormats(g);

        g.DataError += (_, e) => e.ThrowException = false;

        g.CellFormatting += (_, e) =>
        {
            if (e.Value is TimeSpan ts && e.ColumnIndex >= 0)
            {
                e.Value = ts.ToString(@"hh\:mm");
                e.FormattingApplied = true;
            }
        };

        return g;
    }

    
    public static void SetWeights(DataGridView grid, params (string Column, float Weight)[] weights)
    {
        var map = new Dictionary<string, float>(weights.Length);
        foreach (var (column, weight) in weights)
            map[column] = weight;
        SetWeights(grid, map);
    }

    public static void SetWeights(DataGridView grid, IReadOnlyDictionary<string, float> weights)
    {
        if (weights.Count == 0) return;

        
        var order = grid.Columns.Cast<DataGridViewColumn>().ToList();
        foreach (var column in order)
            if (weights.TryGetValue(column.Name, out var weight) && weight > 0)
                column.FillWeight = weight;

        for (int i = 0; i < order.Count; i++)
            if (order[i].DisplayIndex != i)
                order[i].DisplayIndex = i;
    }

    
    public static DataTable NormalizeForDisplay(DataTable source)
    {
        bool hasBoolean = false;
        foreach (DataColumn column in source.Columns)
            if (column.DataType == typeof(bool)) { hasBoolean = true; break; }
        if (!hasBoolean) return source;

        var clone = source.Clone();
        foreach (DataColumn column in clone.Columns)
            if (column.DataType == typeof(bool))
                column.DataType = typeof(string);

        foreach (DataRow sourceRow in source.Rows)
        {
            var targetRow = clone.NewRow();
            foreach (DataColumn column in source.Columns)
            {
                var value = sourceRow[column.ColumnName];
                if (column.DataType == typeof(bool) && value is bool flag)
                    targetRow[column.ColumnName] = flag ? "Evet" : "Hayır";
                else
                    targetRow[column.ColumnName] = value;
            }
            clone.Rows.Add(targetRow);
        }
        return clone;
    }

    public static void ApplyFormats(DataGridView grid)
    {
        foreach (DataGridViewColumn col in grid.Columns)
        {
            var name = col.DataPropertyName;
            if (col.ValueType == typeof(DateTime))
                col.DefaultCellStyle.Format = DateOnlyColumns.Contains(name) ? "dd.MM.yyyy" : "dd.MM.yyyy HH:mm";
            else if (col.ValueType == typeof(decimal) || col.ValueType == typeof(double) || col.ValueType == typeof(float))
                col.DefaultCellStyle.Format = "N2";
            else if (col.ValueType == typeof(int) && (name.EndsWith("ID", StringComparison.Ordinal)))
                col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
        }
    }

    public static void ApplyHeaders(DataGridView grid, IReadOnlyDictionary<string, string> map)
    {
        foreach (DataGridViewColumn col in grid.Columns)
            if (map.TryGetValue(col.DataPropertyName, out var header))
                col.HeaderText = header;
    }

    public static Panel Card(int padding = 18) => new()
    {
        BackColor = Theme.Card,
        Padding = new Padding(padding),
        Dock = DockStyle.Fill,
        Margin = new Padding(0)
    };

    public static string FriendlyError(Exception ex)
    {
        if (ex is SqlException sql)
        {
            return sql.Number switch
            {
                2627 or 2601 => "Bu kayıt zaten mevcut. Tekrar eden bir değer girdiniz (telefon, plan adı vb.).",
                547 => "İlişkili kayıtlar nedeniyle bu işlem yapılamaz. Önce bağlı kayıtları kontrol edin.",
                4060 or 18456 => "SQL Server'a bağlanılamadı. Sunucu adını ve kullanıcı yetkisini kontrol edin.",
                _ => sql.Message
            };
        }

        if (ex is InvalidOperationException or ArgumentException)
            return ex.Message;

        if (ex.InnerException is not null)
            return FriendlyError(ex.InnerException);

        return ex.Message;
    }

    public static void ShowError(IWin32Window? owner, Exception ex)
    {
        MessageBox.Show(owner, FriendlyError(ex), "İşlem Tamamlanamadı",
            MessageBoxButtons.OK, MessageBoxIcon.Warning);
    }

    
    public static string? ReadEmbedded(string endsWith)
    {
        var asm = Assembly.GetExecutingAssembly();
        var name = asm.GetManifestResourceNames().FirstOrDefault(n => n.EndsWith(endsWith, StringComparison.OrdinalIgnoreCase));
        if (name is null) return null;
        using var stream = asm.GetManifestResourceStream(name);
        if (stream is null) return null;
        using var reader = new StreamReader(stream);
        return reader.ReadToEnd();
    }
}
