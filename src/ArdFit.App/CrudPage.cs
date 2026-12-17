using System.Data;
using System.Globalization;
using Microsoft.Data.SqlClient;

namespace ArdFit;


public sealed class CrudPage : UserControl, IRefreshable
{
    private static readonly CultureInfo Tr = new("tr-TR");
    private static readonly string[] TimeFormats = { @"hh\:mm", @"h\:mm" };

    private readonly CrudConfig _cfg;
    private readonly DataGridView _grid = Ui.Grid();
    private readonly TextBox _search = Ui.Input();
    private readonly Label _lblCount = Ui.Label("", 8.5f, Theme.Muted);
    private readonly Label _lblMode = Ui.Label("Yeni kayıt", 8.5f, Theme.Muted);
    private readonly FlowLayoutPanel _fieldsFlow = new();
    private readonly Button _btnNew;
    private readonly Button _btnSave;
    private readonly Button _btnClear;
    private readonly Button _btnDelete;
    private readonly Dictionary<string, Control> _editors = new();
    private readonly List<(FieldDef Field, Panel Panel)> _fieldPanels = new();
    private readonly System.Windows.Forms.Timer _searchTimer = new() { Interval = 320 };

    private DataTable? _table;
    private bool _combosLoaded;
    private bool _suspend;
    private int? _editingId;

    public CrudPage(CrudConfig cfg)
    {
        _cfg = cfg;
        Dock = DockStyle.Fill;
        BackColor = Theme.Bg;

        var root = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, ColumnCount = 2, RowCount = 1,
            BackColor = Theme.Bg, Margin = new Padding(0)
        };
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 352));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        
        var left = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 1, RowCount = 2,
            Margin = new Padding(0, 0, 16, 0), Padding = new Padding(16, 8, 16, 12)
        };
        left.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        left.RowStyles.Add(new RowStyle(SizeType.Absolute, 58));
        left.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var toolbar = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 2, RowCount = 1, Margin = new Padding(0)
        };
        toolbar.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        toolbar.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        toolbar.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var leftFlow = new FlowLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, WrapContents = false, Margin = new Padding(0)
        };
        _search.Width = 260;
        _search.PlaceholderText = "Ara: " + cfg.Title;
        _search.Margin = new Padding(0, 6, 12, 0);
        _search.TextChanged += (_, _) =>
        {
            if (_table is null) return;
            _searchTimer.Stop();
            _searchTimer.Start();
        };
        _searchTimer.Tick += (_, _) =>
        {
            _searchTimer.Stop();
            try { Reload(resetEditor: true); }
            catch (Exception ex) { Ui.ShowError(this, ex); }
        };
        _lblCount.Margin = new Padding(0, 14, 0, 0);
        leftFlow.Controls.Add(_search);
        leftFlow.Controls.Add(_lblCount);

        _btnNew = Ui.PrimaryButton("+ " + cfg.NewButtonText, 146);
        _btnNew.Height = 36;
        _btnNew.Margin = new Padding(0, 7, 0, 0);
        _btnNew.Anchor = AnchorStyles.Right;
        _btnNew.Click += (_, _) => StartNew();

        toolbar.Controls.Add(leftFlow, 0, 0);
        toolbar.Controls.Add(_btnNew, 1, 0);

        _grid.SelectionChanged += Grid_SelectionChanged;

        left.Controls.Add(toolbar, 0, 0);
        left.Controls.Add(_grid, 0, 1);

        
        var right = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 1, RowCount = 3,
            Margin = new Padding(0), Padding = new Padding(16, 12, 16, 14)
        };
        right.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        right.RowStyles.Add(new RowStyle(SizeType.Absolute, 40));
        right.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        right.RowStyles.Add(new RowStyle(SizeType.Absolute, 56));

        var head = new TableLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, ColumnCount = 2, RowCount = 1, Margin = new Padding(0)
        };
        head.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        head.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        var formTitle = Ui.Label("Kayıt Bilgileri", 11, Theme.Text, FontStyle.Bold);
        formTitle.Anchor = AnchorStyles.Left;
        _lblMode.Anchor = AnchorStyles.Right;
        _lblMode.Margin = new Padding(0, 6, 0, 0);
        head.Controls.Add(formTitle, 0, 0);
        head.Controls.Add(_lblMode, 1, 0);

        _fieldsFlow.Dock = DockStyle.Fill;
        _fieldsFlow.FlowDirection = FlowDirection.TopDown;
        _fieldsFlow.WrapContents = false;
        _fieldsFlow.AutoScroll = true;
        _fieldsFlow.BackColor = Theme.Card;
        _fieldsFlow.Padding = new Padding(0, 6, 0, 4);
        _fieldsFlow.Margin = new Padding(0);
        _fieldsFlow.SizeChanged += (_, _) => ResizeFields();
        BuildFields();

        var buttons = new FlowLayoutPanel
        {
            Dock = DockStyle.Fill, BackColor = Theme.Card, FlowDirection = FlowDirection.LeftToRight,
            WrapContents = false, Padding = new Padding(0, 14, 0, 0), Margin = new Padding(0)
        };
        _btnSave = Ui.PrimaryButton("Kaydet", 140);
        _btnSave.Margin = new Padding(0, 0, 6, 0);
        _btnSave.Click += (_, _) => Save();
        _btnClear = Ui.GhostButton("Temizle", 92);
        _btnClear.Click += (_, _) => StartNew();
        _btnDelete = Ui.DangerButton("Sil", 92);
        _btnDelete.Enabled = false;
        _btnDelete.Margin = new Padding(6, 0, 0, 0);
        _btnDelete.Click += (_, _) => Delete();
        buttons.Controls.Add(_btnSave);
        buttons.Controls.Add(_btnClear);
        buttons.Controls.Add(_btnDelete);

        right.Controls.Add(head, 0, 0);
        right.Controls.Add(_fieldsFlow, 0, 1);
        right.Controls.Add(buttons, 0, 2);

        root.Controls.Add(left, 0, 0);
        root.Controls.Add(right, 1, 0);
        Controls.Add(root);
    }

    public void RefreshData()
    {
        EnsureCombosLoaded();
        Reload(resetEditor: true);
    }

    private void BuildFields()
    {
        foreach (var f in _cfg.Fields)
        {
            if (f.Kind == FieldKind.Bool)
            {
                var check = new CheckBox
                {
                    Text = f.Label,
                    AutoSize = true,
                    ForeColor = Theme.Text,
                    BackColor = Theme.Card,
                    Font = Theme.F(10),
                    Cursor = Cursors.Hand,
                    Location = new Point(0, 12),
                    UseMnemonic = false
                };
                var checkPanel = new Panel
                {
                    BackColor = Theme.Card, Height = 46, Width = 300, Margin = new Padding(0, 2, 0, 2)
                };
                checkPanel.Controls.Add(check);
                _editors[f.Column] = check;
                _fieldPanels.Add((f, checkPanel));
                _fieldsFlow.Controls.Add(checkPanel);
                continue;
            }

            var panel = new Panel
            {
                BackColor = Theme.Card,
                Height = f.Kind == FieldKind.Multiline ? 100 : 68,
                Width = 300,
                Margin = new Padding(0, 0, 0, 2)
            };
            var label = new Label
            {
                Text = f.Label + (f.Required ? " *" : ""),
                AutoSize = true,
                Font = Theme.F(8.5f, FontStyle.Bold),
                ForeColor = Theme.Muted,
                BackColor = Color.Transparent,
                Location = new Point(0, 2),
                UseMnemonic = false
            };
            var editor = CreateEditor(f);
            editor.Location = new Point(0, 24);
            editor.Width = 300;

            panel.Controls.Add(label);
            panel.Controls.Add(editor);
            _editors[f.Column] = editor;
            _fieldPanels.Add((f, panel));
            _fieldsFlow.Controls.Add(panel);
        }
        ResizeFields();
    }

    private Control CreateEditor(FieldDef f)
    {
        switch (f.Kind)
        {
            case FieldKind.Text:
            case FieldKind.Time:
            case FieldKind.Multiline:
                var textBox = Ui.Input(f.Placeholder, f.Kind == FieldKind.Multiline);
                textBox.Height = f.Kind == FieldKind.Multiline ? 62 : 32;
                return textBox;

            case FieldKind.Number:
            case FieldKind.Money:
                return new NumericUpDown
                {
                    Minimum = f.Min,
                    Maximum = f.Max,
                    DecimalPlaces = f.Kind == FieldKind.Money ? 2 : 0,
                    Increment = f.Increment,
                    ThousandsSeparator = true,
                    BackColor = Theme.Input,
                    ForeColor = Theme.Text,
                    BorderStyle = BorderStyle.FixedSingle,
                    Font = Theme.F(10),
                    AutoSize = false,
                    Height = 32,
                    TextAlign = HorizontalAlignment.Left
                };

            case FieldKind.Date:
                return new DarkDatePicker { Height = 32 };

            case FieldKind.Combo:
                var combo = Ui.Combo();
                if (f.Items is not null)
                    combo.Items.AddRange(f.Items);
                return combo;

            default:
                return Ui.Input(f.Placeholder);
        }
    }

    private void ResizeFields()
    {
        int width = Math.Max(160, _fieldsFlow.ClientSize.Width - 24);
        foreach (var (field, panel) in _fieldPanels)
        {
            if (panel.Width == width) continue;
            panel.Width = width;
            if (field.Kind != FieldKind.Bool && _editors.TryGetValue(field.Column, out var editor))
                editor.Width = width;
        }
    }

    private void EnsureCombosLoaded()
    {
        if (_combosLoaded) return;

        foreach (var f in _cfg.Fields)
        {
            if (f.Kind != FieldKind.Combo || f.ComboSp is null) continue;

            var combo = (ComboBox)_editors[f.Column];
            var table = Db.Query(f.ComboSp);
            string valueMember = f.ComboValue ?? table.Columns[0].ColumnName;
            string displayMember = f.ComboDisplay
                                   ?? (table.Columns.Count > 1 ? table.Columns[1].ColumnName : table.Columns[0].ColumnName);

            combo.DisplayMember = displayMember;
            combo.ValueMember = valueMember;
            combo.DataSource = table;
            combo.SelectedIndex = -1;
        }

        _combosLoaded = true;
    }

    private void Reload(bool resetEditor)
    {
        _suspend = true;
        try
        {
            var search = _search.Text.Trim();
            var raw = search.Length == 0
                ? Db.Query(_cfg.ListSp)
                : Db.Query(_cfg.ListSp, Db.P(_cfg.SearchParameter, search));

            var table = Ui.NormalizeForDisplay(raw);
            _table = table;
            _grid.DataSource = table;

            foreach (var hidden in _cfg.HiddenColumns)
                if (table.Columns.Contains(hidden))
                    _grid.Columns[hidden]!.Visible = false;

            Ui.ApplyHeaders(_grid, _cfg.Headers);
            Ui.ApplyFormats(_grid);
            Ui.SetWeights(_grid, _cfg.Weights);
            _lblCount.Text = $"{table.Rows.Count} kayıt";

            if (resetEditor) ClearEditorCore();
        }
        finally
        {
            _suspend = false;
        }
    }

    private void ClearEditorCore()
    {
        _editingId = null;
        foreach (var f in _cfg.Fields)
            SetEditorValue(f, DefaultValue(f));
        _btnSave.Text = "Kaydet";
        _btnDelete.Enabled = false;
        SetMode("Yeni kayıt", Theme.Muted);
    }

    private static object? DefaultValue(FieldDef f)
    {
        return f.Kind switch
        {
            FieldKind.Bool => f.Default is bool b ? b : true,
            FieldKind.Date => f.DefaultToday ? DateTime.Today : f.Default is DateTime d ? d : null,
            FieldKind.Combo => f.Default,
            FieldKind.Time => f.Default as string ?? "18:30",
            FieldKind.Number or FieldKind.Money => f.Default ?? f.Min,
            _ => f.Default?.ToString()
        };
    }

    private void SetEditorValue(FieldDef f, object? value)
    {
        var editor = _editors[f.Column];
        switch (f.Kind)
        {
            case FieldKind.Text:
            case FieldKind.Multiline:
                editor.Text = value?.ToString() ?? string.Empty;
                break;

            case FieldKind.Time:
                editor.Text = value is TimeSpan ts ? ts.ToString(@"hh\:mm") : value?.ToString() ?? string.Empty;
                break;

            case FieldKind.Number:
            case FieldKind.Money:
                var numeric = (NumericUpDown)editor;
                decimal number = 0;
                if (value is not null)
                {
                    try { number = Convert.ToDecimal(value, CultureInfo.InvariantCulture); }
                    catch { number = 0; }
                }
                numeric.Value = Math.Clamp(number, numeric.Minimum, numeric.Maximum);
                break;

            case FieldKind.Date:
                var picker = (DarkDatePicker)editor;
                DateTime? date = value switch
                {
                    DateTime dt => dt,
                    string s when DateTime.TryParse(s, Tr, DateTimeStyles.None, out var parsed) => parsed,
                    _ => null
                };
                picker.Value = date;
                break;

            case FieldKind.Bool:
                ((CheckBox)editor).Checked = value switch
                {
                    bool flag => flag,
                    string text => text.Equals("Evet", StringComparison.OrdinalIgnoreCase),
                    _ => false
                };
                break;

            case FieldKind.Combo:
                var combo = (ComboBox)editor;
                if (f.ComboSp is not null)
                {
                    if (value is null)
                    {
                        combo.SelectedIndex = combo.Items.Count > 0 ? 0 : -1;
                    }
                    else
                    {
                        try { combo.SelectedValue = Convert.ToInt32(value, CultureInfo.InvariantCulture); }
                        catch { combo.SelectedIndex = -1; }
                    }
                }
                else
                {
                    var text = value?.ToString();
                    if (text is null)
                        combo.SelectedIndex = combo.Items.Count > 0 ? 0 : -1;
                    else
                        combo.SelectedItem = combo.Items.Contains(text) ? text : null;
                }
                break;
        }
    }

    private void Grid_SelectionChanged(object? sender, EventArgs e)
    {
        if (_suspend) return;
        if (_grid.CurrentRow?.DataBoundItem is not DataRowView view) return;
        LoadRow(view.Row);
    }

    
    public void SelectFirstRow()
    {
        if (_grid.Rows.Count == 0) return;
        _grid.CurrentCell = _grid.Rows[0].Cells[0];
        _grid.Rows[0].Selected = true;
        if (_grid.Rows[0].DataBoundItem is DataRowView view) LoadRow(view.Row);
    }

    private void LoadRow(DataRow row)
    {
        _suspend = true;
        try
        {
            _editingId = Convert.ToInt32(row[_cfg.KeyColumn], CultureInfo.InvariantCulture);
            foreach (var f in _cfg.Fields)
            {
                object? value = row.Table.Columns.Contains(f.Column) && row[f.Column] != DBNull.Value
                    ? row[f.Column]
                    : null;
                SetEditorValue(f, value);
            }
            _btnSave.Text = "Güncelle";
            _btnDelete.Enabled = true;
            SetMode($"Düzenleme · #{_editingId}", Theme.Accent);
        }
        finally
        {
            _suspend = false;
        }
    }

    private void StartNew()
    {
        _suspend = true;
        try
        {
            _grid.ClearSelection();
            ClearEditorCore();
        }
        finally
        {
            _suspend = false;
        }

        var first = _cfg.Fields.FirstOrDefault(f => f.Kind != FieldKind.Bool);
        if (first is not null) _editors[first.Column].Focus();
    }

    private bool TryReadField(FieldDef f, out object? value, out string? error)
    {
        error = null;
        value = null;
        var editor = _editors[f.Column];

        switch (f.Kind)
        {
            case FieldKind.Text:
            case FieldKind.Multiline:
                var text = editor.Text.Trim();
                if (f.Required && text.Length == 0)
                {
                    error = $"{f.Label} alanı zorunludur.";
                    return false;
                }
                value = text.Length == 0 ? null : text;
                return true;

            case FieldKind.Time:
                var timeText = editor.Text.Trim();
                if (timeText.Length == 0)
                {
                    error = $"{f.Label} alanı zorunludur (SS:DD).";
                    return false;
                }
                if (!TimeSpan.TryParseExact(timeText, TimeFormats, CultureInfo.InvariantCulture, out var time) &&
                    !TimeSpan.TryParse(timeText, CultureInfo.InvariantCulture, out time))
                {
                    error = $"{f.Label} biçimi SS:DD olmalıdır (örn. 18:30).";
                    return false;
                }
                if (time < TimeSpan.Zero || time >= TimeSpan.FromDays(1))
                {
                    error = $"{f.Label} 00:00 ile 23:59 arasında olmalıdır.";
                    return false;
                }
                value = time;
                return true;

            case FieldKind.Number:
                value = (int)((NumericUpDown)editor).Value;
                return true;

            case FieldKind.Money:
                value = ((NumericUpDown)editor).Value;
                return true;

            case FieldKind.Date:
                var picker = (DarkDatePicker)editor;
                if (!picker.HasText)
                {
                    if (f.Required)
                    {
                        error = $"{f.Label} alanı zorunludur (gg.aa.yyyy).";
                        return false;
                    }
                    value = null;
                    return true;
                }
                var date = picker.Value;
                if (date is null)
                {
                    error = $"{f.Label} geçerli bir tarih olmalıdır (gg.aa.yyyy).";
                    return false;
                }
                value = date.Value;
                return true;

            case FieldKind.Bool:
                value = ((CheckBox)editor).Checked;
                return true;

            case FieldKind.Combo:
                var combo = (ComboBox)editor;
                if (combo.SelectedIndex < 0)
                {
                    error = $"{f.Label} seçilmelidir.";
                    return false;
                }
                if (f.ComboSp is not null)
                {
                    var selected = combo.SelectedValue;
                    if (selected is null || selected == DBNull.Value)
                    {
                        error = $"{f.Label} seçilmelidir.";
                        return false;
                    }
                    value = selected;
                    return true;
                }
                value = combo.SelectedItem?.ToString();
                if (value is null && f.Required)
                {
                    error = $"{f.Label} seçilmelidir.";
                    return false;
                }
                return true;

            default:
                return true;
        }
    }

    private void Save()
    {
        var parameters = new List<SqlParameter>();
        foreach (var f in _cfg.Fields)
        {
            if (!TryReadField(f, out var value, out var error))
            {
                MessageBox.Show(this, error, "Eksik veya Hatalı Bilgi",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);
                _editors[f.Column].Focus();
                return;
            }
            parameters.Add(Db.P("@" + f.Column, value));
        }

        try
        {
            bool isUpdate = _editingId.HasValue;
            if (isUpdate)
            {
                parameters.Add(Db.P("@" + _cfg.KeyColumn, _editingId!.Value));
                Db.Exec(_cfg.UpdateSp, parameters.ToArray());
            }
            else
            {
                Db.Exec(_cfg.InsertSp, parameters.ToArray());
            }

            Reload(resetEditor: true);
            SetMode(isUpdate ? "Kayıt güncellendi ✓" : "Kayıt eklendi ✓", Theme.Green);
        }
        catch (Exception ex)
        {
            Ui.ShowError(this, ex);
        }
    }

    private void Delete()
    {
        if (_editingId is not int id) return;

        var prompt = _cfg.DeletePrompt ?? $"Bu {_cfg.EntityName} kaydını silmek istediğinize emin misiniz?";
        var answer = MessageBox.Show(this, prompt, "Silme Onayı",
            MessageBoxButtons.YesNo, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2);
        if (answer != DialogResult.Yes) return;

        try
        {
            Db.Exec(_cfg.DeleteSp, Db.P("@" + _cfg.KeyColumn, id));
            Reload(resetEditor: true);

            if (_cfg.SoftDeleteColumn is not null && RowExists(id))
            {
                SetMode("Pasife alındı", Theme.Amber);
                MessageBox.Show(this, _cfg.SoftDeleteMessage ?? "Kayıt pasife alındı.", "Bilgi",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            else
            {
                SetMode("Kayıt silindi ✓", Theme.Green);
            }
        }
        catch (Exception ex)
        {
            Ui.ShowError(this, ex);
        }
    }

    private bool RowExists(int id)
    {
        if (_table is null || !_table.Columns.Contains(_cfg.KeyColumn)) return false;
        foreach (DataRow row in _table.Rows)
            if (Convert.ToInt32(row[_cfg.KeyColumn], CultureInfo.InvariantCulture) == id)
                return true;
        return false;
    }

    private void SetMode(string text, Color color)
    {
        _lblMode.Text = text;
        _lblMode.ForeColor = color;
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing) _searchTimer.Dispose();
        base.Dispose(disposing);
    }
}
