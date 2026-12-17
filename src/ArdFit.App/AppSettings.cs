using System.Text.Json;
using System.Text.Json.Serialization;

namespace ArdFit;


public sealed class AppSettings
{
    public const string DefaultConnectionString =
        "Server=localhost;Database=ArdFitDB;Integrated Security=True;TrustServerCertificate=True;Encrypt=False;";

    public static string FilePath => Path.Combine(AppContext.BaseDirectory, "appsettings.json");

    public string ConnectionString { get; set; } = DefaultConnectionString;

    [JsonIgnore]
    public static AppSettings Current { get; set; } = new();

    public static AppSettings Load()
    {
        var settings = new AppSettings();
        try
        {
            if (File.Exists(FilePath))
            {
                var loaded = JsonSerializer.Deserialize<AppSettings>(File.ReadAllText(FilePath));
                if (loaded is not null && !string.IsNullOrWhiteSpace(loaded.ConnectionString))
                    settings = loaded;
            }
        }
        catch
        {
            
        }

        var env = Environment.GetEnvironmentVariable("ARDFIT_CONNECTION");
        if (!string.IsNullOrWhiteSpace(env))
            settings.ConnectionString = env;

        return settings;
    }

    public void Save()
    {
        var json = JsonSerializer.Serialize(this, new JsonSerializerOptions { WriteIndented = true });
        File.WriteAllText(FilePath, json);
    }
}
