using System.Globalization;

namespace ArdFit;

internal static class Program
{
    [STAThread]
    private static void Main(string[] args)
    {
        var culture = new CultureInfo("tr-TR");
        CultureInfo.DefaultThreadCurrentCulture = culture;
        CultureInfo.DefaultThreadCurrentUICulture = culture;

        ApplicationConfiguration.Initialize();

        var settings = AppSettings.Load();
        AppSettings.Current = settings;
        Db.ConnectionString = settings.ConnectionString;

        if (args.Length >= 2 && args[0] == "--screenshot")
        {
            ScreenshotRunner.Run(args[1]);
            return;
        }

        Application.Run(new MainForm(settings));
    }
}
