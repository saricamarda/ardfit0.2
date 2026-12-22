using System.Drawing.Imaging;

namespace Fit;


public static class ScreenshotRunner
{
    public static void Run(string outputDirectory)
    {
        Directory.CreateDirectory(outputDirectory);

        using var form = new MainForm(AppSettings.Current);
        form.StartPosition = FormStartPosition.Manual;
        form.Location = new Point(0, 0);
        form.WindowState = FormWindowState.Maximized;
        form.Show();
        Pump(600);

        var root = form.Controls[0];

        var shots = new (string Key, string FileName, Action? Prepare)[]
        {
            ("dashboard", "01-genel-bakis.png", null),
            ("uyeler", "02-uyeler.png", () => form.SelectFirstRowForScreenshot("uyeler")),
            ("planlar", "03-uyelik-planlari.png", () => form.SelectFirstRowForScreenshot("planlar")),
            ("egitmenler", "04-egitmenler.png", () => form.SelectFirstRowForScreenshot("egitmenler")),
            ("dersler", "05-dersler.png", () => form.SelectFirstRowForScreenshot("dersler")),
            ("uyelikler", "06-uyelikler.png", () => form.SelectFirstRowForScreenshot("uyelikler")),
            ("odemeler", "07-odemeler.png", () => form.SelectFirstRowForScreenshot("odemeler")),
            ("kayitlar", "08-ders-kayitlari.png", () => form.SelectFirstRowForScreenshot("kayitlar")),
            ("raporlar", "09-rapor-en-cok-odeyen.png", () => form.SelectReportForScreenshot("raporlar", 1)),
            ("raporlar", "10-rapor-denetim.png", () => form.SelectReportForScreenshot("raporlar", 7)),
            ("magaza", "11-magaza.png", () => form.PrepareStoreForScreenshot()),
            ("urunler", "12-magaza-urunleri.png", () => form.SelectFirstRowForScreenshot("urunler")),
            ("satislar", "13-magaza-satislari.png", () => form.SelectFirstRowForScreenshot("satislar")),
            ("raporlar", "14-rapor-magaza.png", () => form.SelectReportForScreenshot("raporlar", 9))
        };

        foreach (var (key, fileName, prepare) in shots)
        {
            form.ShowPage(key);
            Pump(300);
            prepare?.Invoke();
            Pump(350);
            Capture(root, Path.Combine(outputDirectory, fileName));
        }

        form.Close();
    }

    private static void Pump(int milliseconds)
    {
        Application.DoEvents();
        Thread.Sleep(milliseconds);
        Application.DoEvents();
    }

    private static void Capture(Control control, string path)
    {
        control.Refresh();
        Application.DoEvents();

        using var bitmap = new Bitmap(control.Width, control.Height);
        control.DrawToBitmap(bitmap, new Rectangle(0, 0, control.Width, control.Height));
        bitmap.Save(path, ImageFormat.Png);
    }
}
