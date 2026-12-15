
param(
    [string]$Server = "localhost",
    [string]$Database = "ArdFitDB"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

function Invoke-SqlFile {
    param([string]$File, [string]$Db)

    Write-Host ("  -> {0}" -f (Split-Path -Leaf $File)) -ForegroundColor Cyan
    $args = @("-S", $Server, "-E", "-C", "-b", "-f", "65001", "-i", $File)
    if ($Db) { $args += @("-d", $Db) }

    & sqlcmd @args
    if ($LASTEXITCODE -ne 0) {
        throw "SQL dosyası çalıştırılamadı: $File (çıkış kodu $LASTEXITCODE)"
    }
}

Write-Host "ARDFIT veritabanı kuruluyor..." -ForegroundColor Yellow
Write-Host ("Sunucu: {0} / Veritabanı: {1}" -f $Server, $Database) -ForegroundColor DarkGray

Invoke-SqlFile (Join-Path $root "database\00_create_database.sql") $null
Invoke-SqlFile (Join-Path $root "database\01_tables.sql") $Database
Invoke-SqlFile (Join-Path $root "database\02_indexes.sql") $Database
Invoke-SqlFile (Join-Path $root "database\03_views.sql") $Database
Invoke-SqlFile (Join-Path $root "database\04_procedures.sql") $Database
Invoke-SqlFile (Join-Path $root "database\05_triggers.sql") $Database
Invoke-SqlFile (Join-Path $root "database\06_seed.sql") $Database

Write-Host ""
Write-Host "Kurulum tamamlandı." -ForegroundColor Green
Write-Host "Uygulamayı çalıştırmak için: dotnet run --project src\ArdFit.App" -ForegroundColor DarkGray
