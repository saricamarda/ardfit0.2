namespace ArdFit;


public sealed class SettingsDialog : Form
{
    private readonly TextBox _txtConnection;
    private readonly Label _lblStatus;

    public AppSettings Settings { get; }

    public SettingsDialog(AppSettings current)
    {
        Settings = new AppSettings { ConnectionString = current.ConnectionString };

        Text = "Bağlantı Ayarları";
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterParent;
        MaximizeBox = false;
        MinimizeBox = false;
        ShowInTaskbar = false;
        ClientSize = new Size(680, 306);
        BackColor = Theme.Bg;
        ForeColor = Theme.Text;
        Font = Theme.F(9.5f);
        AutoScaleMode = AutoScaleMode.Dpi;

        var title = Ui.Label("SQL Server Bağlantısı", 14, Theme.Text, FontStyle.Bold);
        title.Location = new Point(24, 20);

        var desc = new Label
        {
            Text = "ArdFit yalnızca stored procedure çağırır. Sunucu adını ve veritabanını bağlantı dizesinde belirtin.",
            AutoSize = false,
            Size = new Size(632, 34),
            Location = new Point(24, 52),
            Font = Theme.F(9),
            ForeColor = Theme.Muted,
            BackColor = Color.Transparent
        };

        var lbl = Ui.Label("BAĞLANTI DİZESİ", 8.5f, Theme.Muted, FontStyle.Bold);
        lbl.Location = new Point(24, 94);

        _txtConnection = Ui.Input("Server=localhost;Database=ArdFitDB;...");
        _txtConnection.Location = new Point(24, 118);
        _txtConnection.Width = 632;
        _txtConnection.Text = Settings.ConnectionString;

        var hint = new Label
        {
            Text = "Örnek:  Server=localhost;Database=ArdFitDB;Integrated Security=True;TrustServerCertificate=True;Encrypt=False;\nSQLEXPRESS için:  Server=.\\SQLEXPRESS;Database=ArdFitDB;Integrated Security=True;TrustServerCertificate=True;Encrypt=False;",
            AutoSize = false,
            Size = new Size(632, 40),
            Location = new Point(24, 158),
            Font = Theme.F(8),
            ForeColor = Theme.Amber,
            BackColor = Color.Transparent
        };

        _lblStatus = Ui.Label("", 8.5f, Theme.Muted);
        _lblStatus.AutoSize = false;
        _lblStatus.Size = new Size(632, 22);
        _lblStatus.Location = new Point(24, 204);

        var btnTest = Ui.GhostButton("Bağlantıyı Test Et", 168);
        btnTest.Location = new Point(24, 246);
        btnTest.Click += (_, _) => TestConnection();

        var btnCancel = Ui.GhostButton("İptal", 100);
        btnCancel.Location = new Point(400, 246);
        btnCancel.Click += (_, _) => { DialogResult = DialogResult.Cancel; Close(); };

        var btnSave = Ui.PrimaryButton("Kaydet", 132);
        btnSave.Location = new Point(510, 246);
        btnSave.Click += (_, _) => SaveAndClose();

        Controls.Add(title);
        Controls.Add(desc);
        Controls.Add(lbl);
        Controls.Add(_txtConnection);
        Controls.Add(hint);
        Controls.Add(_lblStatus);
        Controls.Add(btnTest);
        Controls.Add(btnCancel);
        Controls.Add(btnSave);

        CancelButton = btnCancel;
        Shown += (_, _) => { _txtConnection.Focus(); _txtConnection.SelectAll(); };
    }

    private void TestConnection()
    {
        var candidate = _txtConnection.Text.Trim();
        if (candidate.Length == 0)
        {
            SetStatus("Bağlantı dizesi boş olamaz.", Theme.Red);
            return;
        }

        var previous = Db.ConnectionString;
        try
        {
            Db.ConnectionString = candidate;
            var result = Db.Query("sp_Saglik_Kontrol");
            if (result.Rows.Count > 0)
            {
                var db = result.Rows[0]["Veritabani"]?.ToString();
                var user = result.Rows[0]["Kullanici"]?.ToString();
                SetStatus($"Bağlantı başarılı ✓  Veritabanı: {db}  ·  Kullanıcı: {user}", Theme.Green);
            }
            else
            {
                SetStatus("Bağlantı kuruldu ancak yanıt alınamadı.", Theme.Amber);
            }
        }
        catch (Exception ex)
        {
            SetStatus("Bağlantı kurulamadı: " + Ui.FriendlyError(ex), Theme.Red);
        }
        finally
        {
            Db.ConnectionString = previous;
        }
    }

    private void SaveAndClose()
    {
        var value = _txtConnection.Text.Trim();
        if (value.Length == 0)
        {
            SetStatus("Bağlantı dizesi boş olamaz.", Theme.Red);
            return;
        }
        Settings.ConnectionString = value;
        DialogResult = DialogResult.OK;
        Close();
    }

    private void SetStatus(string text, Color color)
    {
        _lblStatus.Text = text;
        _lblStatus.ForeColor = color;
    }
}
