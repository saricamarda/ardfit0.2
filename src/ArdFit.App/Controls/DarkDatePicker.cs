using System.ComponentModel;
using System.Globalization;

namespace ArdFit;


public sealed class DarkDatePicker : UserControl
{
    private static readonly CultureInfo Tr = new("tr-TR");
    private static readonly string[] Formats = { "dd.MM.yyyy", "d.M.yyyy", "dd/MM/yyyy", "d/M/yyyy", "dd-MM-yyyy" };

    private readonly TextBox _text = new();
    private readonly Button _button = new();
    private readonly MonthCalendar _calendar = new();
    private readonly ToolStripDropDown _dropDown = new();

    public event EventHandler? ValueChanged;

    public DarkDatePicker()
    {
        BackColor = Theme.Input;
        BorderStyle = BorderStyle.FixedSingle;
        Height = 32;
        Padding = new Padding(0);
        Margin = new Padding(0);

        _text.BorderStyle = BorderStyle.None;
        _text.BackColor = Theme.Input;
        _text.ForeColor = Theme.Text;
        _text.Font = Theme.F(10);
        _text.Dock = DockStyle.Fill;
        _text.PlaceholderText = "gg.aa.yyyy";
        _text.Margin = new Padding(0);
        _text.TextChanged += (_, _) => ValueChanged?.Invoke(this, EventArgs.Empty);
        _text.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Down)
            {
                OpenCalendar();
                e.Handled = true;
                e.SuppressKeyPress = true;
            }
        };

        _button.Dock = DockStyle.Right;
        _button.Width = 30;
        _button.FlatStyle = FlatStyle.Flat;
        _button.FlatAppearance.BorderSize = 0;
        _button.BackColor = Theme.CardAlt;
        _button.ForeColor = Theme.Muted;
        _button.Text = "▾";
        _button.Font = Theme.F(9, FontStyle.Bold);
        _button.Cursor = Cursors.Hand;
        _button.TabStop = false;
        _button.Click += (_, _) => OpenCalendar();

        _calendar.BackColor = Theme.Card;
        _calendar.ForeColor = Theme.Text;
        _calendar.TitleBackColor = Theme.AccentDim;
        _calendar.TitleForeColor = Theme.Accent;
        _calendar.TrailingForeColor = Color.FromArgb(80, 96, 112);
        _calendar.MaxSelectionCount = 1;
        _calendar.DateSelected += (_, e) =>
        {
            SetValueCore(e.Start.Date);
            _dropDown.Close();
            ValueChanged?.Invoke(this, EventArgs.Empty);
        };

        var host = new ToolStripControlHost(_calendar)
        {
            Margin = Padding.Empty,
            Padding = Padding.Empty,
            AutoSize = true
        };
        _dropDown.Padding = Padding.Empty;
        _dropDown.BackColor = Theme.Card;
        _dropDown.Items.Add(host);

        Controls.Add(_text);
        Controls.Add(_button);
    }

    public bool HasText => !string.IsNullOrWhiteSpace(_text.Text);

    [DesignerSerializationVisibility(DesignerSerializationVisibility.Hidden)]
    public DateTime? Value
    {
        get
        {
            if (!HasText) return null;
            return DateTime.TryParseExact(_text.Text.Trim(), Formats, Tr, DateTimeStyles.None, out var date)
                ? date.Date
                : null;
        }
        set => SetValueCore(value);
    }

    public void SetValueCore(DateTime? value)
    {
        _text.Text = value.HasValue ? value.Value.ToString("dd.MM.yyyy", Tr) : string.Empty;
        if (value.HasValue) _calendar.SetDate(value.Value);
    }

    public new void Focus() => _text.Focus();

    private void OpenCalendar()
    {
        _calendar.SetDate(Value ?? DateTime.Today);
        _dropDown.Show(this, new Point(0, Height + 1));
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing) _dropDown.Dispose();
        base.Dispose(disposing);
    }
}
