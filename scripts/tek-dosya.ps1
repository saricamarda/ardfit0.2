param(
    [string]$Output
)

# database klasorundeki ayri SQL dosyalarini tek bir kurulum dosyasinda birlestirir.
# Kullanim: powershell -ExecutionPolicy Bypass -File scripts\tek-dosya.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$dbDir = Join-Path $root "database"

if ([string]::IsNullOrWhiteSpace($Output)) {
    $Output = Join-Path $dbDir "FitDB_TekDosya.sql"
}

$parcalar = @(
    @{ Dosya = "00_create_database.sql"; Baslik = "1 / 7 - VERITABANI OLUSTURMA" },
    @{ Dosya = "01_tables.sql";          Baslik = "2 / 7 - TABLOLAR VE KISITLAR" },
    @{ Dosya = "02_indexes.sql";         Baslik = "3 / 7 - INDEX'LER" },
    @{ Dosya = "03_views.sql";           Baslik = "4 / 7 - VIEW'LAR" },
    @{ Dosya = "04_procedures.sql";      Baslik = "5 / 7 - STORED PROCEDURE'LER" },
    @{ Dosya = "05_triggers.sql";        Baslik = "6 / 7 - TRIGGER'LAR" },
    @{ Dosya = "06_seed.sql";            Baslik = "7 / 7 - ORNEK VERILER" }
)

$basliklar = @{
    "1 / 7 - VERITABANI OLUSTURMA"   = "1 / 7 - VERİTABANI OLUŞTURMA"
    "2 / 7 - TABLOLAR VE KISITLAR"   = "2 / 7 - TABLOLAR VE KISITLAR"
    "3 / 7 - INDEX'LER"              = "3 / 7 - INDEX'LER"
    "4 / 7 - VIEW'LAR"               = "4 / 7 - VIEW'LAR"
    "5 / 7 - STORED PROCEDURE'LER"   = "5 / 7 - STORED PROCEDURE'LER"
    "6 / 7 - TRIGGER'LAR"            = "6 / 7 - TRIGGER'LAR"
    "7 / 7 - ORNEK VERILER"          = "7 / 7 - ÖRNEK VERİLER"
}

$cizgi = "=" * 78

$sb = [Text.StringBuilder]::new()
$null = $sb.AppendLine("/* " + $cizgi)
$null = $sb.AppendLine("   FIT - SPOR SALONU YÖNETİM SİSTEMİ")
$null = $sb.AppendLine("   TEK DOSYA VERİTABANI KURULUMU  ·  FitDB  ·  SQL Server")
$null = $sb.AppendLine("")
$null = $sb.AppendLine("   Bu dosya, database klasöründeki yedi ayrı SQL dosyasının tek dosyada")
$null = $sb.AppendLine("   birleştirilmiş hâlidir. Baştan sona sırayla çalıştırıldığında veritabanını")
$null = $sb.AppendLine("   sıfırdan kurar:")
$null = $sb.AppendLine("")
$null = $sb.AppendLine("     1. Veritabanı oluşturma    (FitDB, Turkish_CI_AS, RECOVERY SIMPLE)")
$null = $sb.AppendLine("     2. Tablolar ve kısıtlar    (10 tablo, 8 FK, 4 UNIQUE, 18 CHECK)")
$null = $sb.AppendLine("     3. Index'ler               (12 nonclustered index)")
$null = $sb.AppendLine("     4. View'lar                (9 rapor görünümü)")
$null = $sb.AppendLine("     5. Stored procedure'ler    (65 hazır komut)")
$null = $sb.AppendLine("     6. Trigger'lar             (6 otomatik işlem)")
$null = $sb.AppendLine("     7. Örnek veriler           (167 kayıt: 10 supplement + 14 mağaza satışı dahil)")
$null = $sb.AppendLine("")
$null = $sb.AppendLine("   ÇALIŞTIRMA")
$null = $sb.AppendLine("     SSMS   : dosyayı açıp Execute (F5)")
$null = $sb.AppendLine("     sqlcmd : sqlcmd -S localhost -E -C -b -f 65001 -i database\FitDB_TekDosya.sql")
$null = $sb.AppendLine("")
$null = $sb.AppendLine("   NOT: Var olan bir FitDB'yi silmez; nesneler varsa dokunmadan geçer")
$null = $sb.AppendLine("   (CREATE OR ALTER / IF NOT EXISTS). Tertemiz kurulum için önce silin:")
$null = $sb.AppendLine("")
$null = $sb.AppendLine("     IF DB_ID(N'FitDB') IS NOT NULL")
$null = $sb.AppendLine("     BEGIN")
$null = $sb.AppendLine("         ALTER DATABASE FitDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;")
$null = $sb.AppendLine("         DROP DATABASE FitDB;")
$null = $sb.AppendLine("     END")
$null = $sb.AppendLine("")
$null = $sb.AppendLine("   Bu dosyayı elle düzenlemeyin. Kaynak dosyalar değişince yeniden üretin:")
$null = $sb.AppendLine("     powershell -ExecutionPolicy Bypass -File scripts\tek-dosya.ps1")
$null = $sb.AppendLine("   " + $cizgi + " */")
$null = $sb.AppendLine("")

$kodlama = [Text.UTF8Encoding]::new($false)

foreach ($parca in $parcalar) {
    $yol = Join-Path $dbDir $parca.Dosya
    if (-not (Test-Path $yol)) {
        throw "Kaynak SQL dosyasi bulunamadi: $yol"
    }

    $baslik = $basliklar[$parca.Baslik]
    $null = $sb.AppendLine("/* " + $cizgi)
    $null = $sb.AppendLine("   " + $baslik)
    $null = $sb.AppendLine("   Kaynak: database\" + $parca.Dosya)
    $null = $sb.AppendLine("   " + $cizgi + " */")
    $null = $sb.AppendLine("")

    $icerik = [IO.File]::ReadAllText($yol, $kodlama)
    $null = $sb.AppendLine($icerik)
}

[IO.File]::WriteAllText($Output, $sb.ToString(), $kodlama)

Write-Host ""
Write-Host ("Tek dosya hazir: {0}" -f $Output) -ForegroundColor Green
Write-Host ("Boyut: {0:N1} KB" -f ((Get-Item $Output).Length / 1KB)) -ForegroundColor DarkGray
