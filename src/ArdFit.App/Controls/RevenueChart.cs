using System.Drawing.Drawing2D;
using System.Globalization;

namespace ArdFit;


public sealed class RevenueChart : Control
{
    private static readonly CultureInfo Tr = new("tr-TR");
    private List<(string Label, decimal Value)> _data = new();

    public RevenueChart()
    {
        SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint |
                 ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw |
                 ControlStyles.SupportsTransparentBackColor, true);
        BackColor = Color.Transparent;
        Font = Theme.F(8.5f);
    }

    public void SetData(List<(string Label, decimal Value)> data)
    {
        _data = data;
        Invalidate();
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        var g = e.Graphics;
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit;

        if (Width < 120 || Height < 100) return;

        var area = new Rectangle(56, 26, Width - 76, Height - 60);
        if (area.Width <= 10 || area.Height <= 10) return;

        if (_data.Count == 0)
        {
            TextRenderer.DrawText(g, "Bu dönem için gelir kaydı bulunamadı.", Font, ClientRectangle,
                Theme.Muted, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            return;
        }

        decimal max = _data.Max(x => x.Value);
        if (max <= 0) max = 1;
        decimal niceMax = NiceCeil(max);

        const int lines = 4;
        using var gridPen = new Pen(Theme.BorderSoft, 1f) { DashStyle = DashStyle.Dash };
        for (int i = 0; i <= lines; i++)
        {
            float y = area.Bottom - area.Height * i / (float)lines;
            g.DrawLine(gridPen, area.Left, y, area.Right, y);

            decimal val = niceMax * i / lines;
            string text = val >= 1000 ? (val / 1000m).ToString("0.#", Tr) + "k" : val.ToString("0", Tr);
            TextRenderer.DrawText(g, text, Font, new Rectangle(0, (int)y - 9, area.Left - 10, 18),
                Theme.Muted, TextFormatFlags.Right | TextFormatFlags.VerticalCenter);
        }

        int count = _data.Count;
        float slot = area.Width / (float)count;
        float barWidth = Math.Min(52f, Math.Max(14f, slot * 0.46f));

        for (int i = 0; i < count; i++)
        {
            var (label, value) = _data[i];
            float height = Math.Max(3f, (float)(value / niceMax) * area.Height);
            float x = area.Left + slot * i + (slot - barWidth) / 2f;
            float y = area.Bottom - height;

            var rect = new RectangleF(x, y, barWidth, height);
            using (var path = RoundedRect(rect, 5f))
            using (var brush = new LinearGradientBrush(
                       new RectangleF(x, y, barWidth, Math.Max(height, 1f)),
                       Theme.Accent, Color.FromArgb(74, 130, 36), LinearGradientMode.Vertical))
            {
                g.FillPath(brush, path);
            }

            TextRenderer.DrawText(g, value.ToString("N0", Tr), Theme.F(8f, FontStyle.Bold),
                new Rectangle((int)(x - 24), (int)y - 21, (int)barWidth + 48, 18),
                Theme.Text, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);

            TextRenderer.DrawText(g, label, Font,
                new Rectangle((int)(area.Left + slot * i), area.Bottom + 9, (int)slot, 18),
                Theme.Muted, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }
    }

    private static decimal NiceCeil(decimal value)
    {
        double exponent = Math.Floor(Math.Log10((double)value));
        double fraction = (double)value / Math.Pow(10, exponent);
        double nice = fraction <= 1 ? 1
                   : fraction <= 2 ? 2
                   : fraction <= 2.5 ? 2.5
                   : fraction <= 5 ? 5
                   : 10;
        return (decimal)(nice * Math.Pow(10, exponent));
    }

    private static GraphicsPath RoundedRect(RectangleF rect, float radius)
    {
        var path = new GraphicsPath();
        float diameter = Math.Min(radius * 2f, Math.Min(rect.Width, rect.Height));
        if (diameter <= 0) diameter = 1;

        path.AddArc(rect.X, rect.Y, diameter, diameter, 180, 90);
        path.AddArc(rect.Right - diameter, rect.Y, diameter, diameter, 270, 90);
        path.AddArc(rect.Right - diameter, rect.Bottom - diameter, diameter, diameter, 0, 90);
        path.AddArc(rect.X, rect.Bottom - diameter, diameter, diameter, 90, 90);
        path.CloseFigure();
        return path;
    }
}
