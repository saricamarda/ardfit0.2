
param(
    [string]$Server = "localhost",
    [string]$Database = "ArdFitDB"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$sqlFile = Join-Path $PSScriptRoot "tests.sql"
if (-not (Test-Path $sqlFile)) {
    throw "Test dosyası bulunamadı: $sqlFile"
}

Write-Host "ARDFIT testleri çalıştırılıyor..." -ForegroundColor Yellow
Write-Host ("Sunucu: {0} / Veritabanı: {1}" -f $Server, $Database) -ForegroundColor DarkGray

$output = & sqlcmd -S $Server -d $Database -E -C -b -f 65001 -i $sqlFile 2>&1
$code = $LASTEXITCODE
$output | ForEach-Object { Write-Host $_ }

if ($code -ne 0) {
    Write-Host ("TEST BETİĞİ HATA İLE SONLANDI (çıkış kodu {0})" -f $code) -ForegroundColor Red
    exit $code
}

$satirlar = @($output | Where-Object { $_ -match '^(PASS|FAIL)\s' })
$basarili = @($satirlar | Where-Object { $_ -match '^PASS\s' }).Count
$basarisiz = @($satirlar | Where-Object { $_ -match '^FAIL\s' }).Count

Write-Host ""
if ($basarisiz -eq 0 -and $basarili -gt 0) {
    Write-Host ("TÜM TESTLER BAŞARILI: {0}/{1}" -f $basarili, $satirlar.Count) -ForegroundColor Green
    exit 0
} else {
    Write-Host ("BAŞARISIZ TEST VAR: {0} başarılı, {1} başarısız" -f $basarili, $basarisiz) -ForegroundColor Red
    exit 1
}
