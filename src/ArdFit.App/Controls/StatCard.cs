using System.Globalization;

namespace ArdFit;


public sealed class StatCard : Panel
{
    private static readonly CultureInfo Tr = new("tr-TR");
    private readonly Label _value;
    private readonly Label _sub;

    public StatCard(string title, Color accent)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.Card;
        Padding = new Padding(16, 12, 16, 8);
        Margin = new Padding(0, 0, 16, 0);

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 4,
            BackColor = Theme.Card,
            Margin = new Padding(0),
            Padding = new Padding(0)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 4));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 22));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 46));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        var bar = new Panel { Dock = DockStyle.Fill, BackColor = accent, Margin = new Padding(0, 0, 0, 0) };
        var lblTitle = new Label
        {
            Text = title.ToUpper(Tr),
            Dock = DockStyle.Fill,
            Font = Theme.F(8.5f, FontStyle.Bold),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent,
            TextAlign = ContentAlignment.BottomLeft,
            Margin = new Padding(0, 4, 0, 0),
            UseMnemonic = false
        };
        _value = new Label
        {
            Text = "—",
            Dock = DockStyle.Fill,
            Font = Theme.Display(22, FontStyle.Bold),
            ForeColor = Theme.Text,
            BackColor = Color.Transparent,
            TextAlign = ContentAlignment.MiddleLeft,
            Margin = new Padding(0, 0, 0, 0),
            UseMnemonic = false
        };
        _sub = new Label
        {
            Text = "",
            Dock = DockStyle.Fill,
            Font = Theme.F(8.5f),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent,
            TextAlign = ContentAlignment.TopLeft,
            Margin = new Padding(0, 2, 0, 0),
            UseMnemonic = false
        };

        layout.Controls.Add(bar, 0, 0);
        layout.Controls.Add(lblTitle, 0, 1);
        layout.Controls.Add(_value, 0, 2);
        layout.Controls.Add(_sub, 0, 3);
        Controls.Add(layout);
    }

    public void SetValue(string value, string subtitle)
    {
        _value.Text = value;
        _sub.Text = subtitle;
    }
}
