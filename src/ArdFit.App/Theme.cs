namespace ArdFit;


public static class Theme
{
    public static readonly Color Bg = Color.FromArgb(8, 12, 17);
    public static readonly Color Sidebar = Color.FromArgb(11, 17, 24);
    public static readonly Color Card = Color.FromArgb(15, 22, 31);
    public static readonly Color CardAlt = Color.FromArgb(20, 29, 39);
    public static readonly Color Input = Color.FromArgb(10, 16, 23);
    public static readonly Color Header = Color.FromArgb(13, 20, 28);
    public static readonly Color Border = Color.FromArgb(31, 44, 58);
    public static readonly Color BorderSoft = Color.FromArgb(24, 35, 47);
    public static readonly Color Text = Color.FromArgb(232, 240, 247);
    public static readonly Color Muted = Color.FromArgb(135, 154, 172);
    public static readonly Color Accent = Color.FromArgb(198, 255, 0);
    public static readonly Color AccentHover = Color.FromArgb(216, 255, 72);
    public static readonly Color AccentDim = Color.FromArgb(35, 48, 13);
    public static readonly Color Green = Color.FromArgb(74, 222, 128);
    public static readonly Color Amber = Color.FromArgb(251, 191, 36);
    public static readonly Color Red = Color.FromArgb(248, 113, 113);
    public static readonly Color Blue = Color.FromArgb(96, 165, 250);
    public static readonly Color Purple = Color.FromArgb(167, 139, 250);

    public static Font F(float size, FontStyle style = FontStyle.Regular) =>
        new("Segoe UI", size, style, GraphicsUnit.Point);

    public static Font Display(float size, FontStyle style = FontStyle.Bold) =>
        new("Bahnschrift", size, style, GraphicsUnit.Point);
}
