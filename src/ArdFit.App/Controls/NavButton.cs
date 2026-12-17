using System.ComponentModel;

namespace ArdFit;


public sealed class NavButton : Button
{
    private bool _active;
    private bool _hover;

    [DesignerSerializationVisibility(DesignerSerializationVisibility.Hidden)]
    public bool Active
    {
        get => _active;
        set { _active = value; Invalidate(); }
    }

    public NavButton(string text)
    {
        Text = text;
        Height = 46;
        Dock = DockStyle.Fill;
        Margin = new Padding(0);
        FlatStyle = FlatStyle.Flat;
        FlatAppearance.BorderSize = 0;
        FlatAppearance.MouseOverBackColor = Theme.Sidebar;
        FlatAppearance.MouseDownBackColor = Theme.Sidebar;
        BackColor = Theme.Sidebar;
        ForeColor = Theme.Muted;
        Font = Theme.F(10);
        Cursor = Cursors.Hand;
        TabStop = true;
        UseMnemonic = false;
        SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint |
                 ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
    }

    protected override void OnMouseEnter(EventArgs e)
    {
        _hover = true;
        Invalidate();
        base.OnMouseEnter(e);
    }

    protected override void OnMouseLeave(EventArgs e)
    {
        _hover = false;
        Invalidate();
        base.OnMouseLeave(e);
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        var g = e.Graphics;
        var bg = _active ? Color.FromArgb(23, 33, 17)
               : _hover ? Color.FromArgb(18, 27, 37)
               : Theme.Sidebar;
        using (var brush = new SolidBrush(bg))
            g.FillRectangle(brush, ClientRectangle);

        if (_active)
        {
            using var bar = new SolidBrush(Theme.Accent);
            g.FillRectangle(bar, 0, 11, 3, Height - 22);
        }

        using var font = _active ? Theme.F(10f, FontStyle.Bold) : Theme.F(10f);
        var color = _active ? Theme.Accent : _hover ? Theme.Text : Theme.Muted;
        TextRenderer.DrawText(g, Text, font, new Rectangle(24, 0, Width - 30, Height), color,
            TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.NoPrefix | TextFormatFlags.EndEllipsis);
    }
}
