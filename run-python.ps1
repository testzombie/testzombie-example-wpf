# Separate direct Python/uiautomation example (no Robot Framework).
# Uses local TestZombie config; starts and stops WPF demo in this process.
[CmdletBinding()]
param(
    [ValidateSet(0, 1, 2, 3)] [int] $Level = 0,
    [string] $PythonExe = '',
    [switch] $Discovery
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
# CodeUpdate ist opt-in; eine eindeutige Quellcode-Grenze verhindert
# Veraenderungen ausserhalb dieses Examples.
if ([string]::IsNullOrWhiteSpace($env:TZ_CODE_UPDATE_ROOT)) {
    $env:TZ_CODE_UPDATE_ROOT = $root
}
$config = Join-Path $root 'testzombie-local.ps1'
if (Test-Path -LiteralPath $config) {
    Write-Host '[TestZombie Windows] Lade testzombie-local.ps1 ...' -ForegroundColor Cyan
    . $config
}
if ($Discovery) {
    $env:TZ_DISCOVERY_ENABLED = '1'
    # Nur bei dieser bekannten Demo mit synthetischen Testdaten werden
    # die Dropdown-Optionen fuer die Codegenerierung mitgespeichert.
    # Bei Kundenanwendungen ist diese Option standardmaessig AUS.
    $env:TZ_DISCOVERY_CAPTURE_OPTION_LABELS = '1'
    # Die WPF-Demo enthaelt ausschliesslich synthetische Zaehlerwerte.
    # Fuer Kundenanwendungen bleibt der Zugriff auf numerische Zaehler AUS.
    $env:TZ_DISCOVERY_CAPTURE_COUNTER_DELTAS = '1'
    # Reproduzierbare Discovery-Demo: keine Testdateien durch CodeUpdate aendern.
    $env:TZ_CODE_UPDATE = '0'
}
if ($env:OS -ne 'Windows_NT') { throw 'Windows mit interaktiver Desktopsitzung erforderlich.' }
if (-not $PythonExe) { $PythonExe = Join-Path $root '.venv-uia\Scripts\python.exe' }
if (-not (Test-Path -LiteralPath $PythonExe)) {
    throw "Python nicht gefunden: $PythonExe. Siehe README (uiautomation-Venv einrichten)."
}

# Check the independently installed TestZombie Library (never auto-install).
$syncScript = Join-Path $root 'tools\verify_library.py'
& $PythonExe $syncScript --kind uia
if ($LASTEXITCODE -ne 0) { throw 'TestZombie Windows Library nicht installiert. Siehe README.md: Installation per pip oder -LibraryPath.' }

# TestZombie configuration is shared by FlaUI/RPA/direct Python.
if (-not $env:TZ_APP_NAME) { $env:TZ_APP_NAME = 'TestZombie.WpfDemo' }
if (-not $env:TZ_WINDOW_NAME) { $env:TZ_WINDOW_NAME = 'TestZombie WPF Demo' }
if (-not $env:TZ_WINDOW_AUTOMATION_ID) { $env:TZ_WINDOW_AUTOMATION_ID = 'TestZombieDemoWindow' }
# Import-Check als Python-Datei statt Inline-Code mit -c. Windows PowerShell 5.1
# entfernt sonst u.U. verschachtelte Anfuehrungszeichen vor der Python-Ausfuehrung.
# Die Pruefung benoetigt weder API-Verbindung noch Paketinstallation.
$checkScript = Join-Path $root 'tools\check_uia_environment.py'
if (-not (Test-Path -LiteralPath $checkScript)) {
    throw "Diagnose-Skript nicht gefunden: $checkScript (Runner-Paket vollstaendig entpacken)."
}
& $PythonExe $checkScript
if ($LASTEXITCODE -ne 0) {
    throw "Python-Importpruefung fehlgeschlagen (Exit $LASTEXITCODE). Siehe die konkrete Meldung oben."
}
# Fail-open: API config/network is supplemental. Do not block native UIA tests.
# The client switches to native-only mode if initZombie cannot be reached.
if ([string]::IsNullOrWhiteSpace($env:TZ_API_KEY)) {
    Write-Warning '[TestZombie Windows] API nicht konfiguriert: native uiautomation laeuft weiter; Healing/CodeUpdate nicht verfuegbar.'
} else {
    $apiDisplay = if ([string]::IsNullOrWhiteSpace($env:TZ_API_URL)) { 'https://testzombie.ai/api (Standard)' } else { $env:TZ_API_URL }
    Write-Host "[TestZombie Windows] API konfiguriert: $apiDisplay" -ForegroundColor DarkCyan
}

$csproj = Join-Path $root 'wpf-app\TestZombie.WpfDemo\TestZombie.WpfDemo.csproj'
$app = Join-Path $root 'wpf-app\TestZombie.WpfDemo\bin\Release\net10.0-windows\TestZombie.WpfDemo.exe'
# Level 3 must use the current AI-Challenge binary, not a stale build.
if ($Level -eq 3 -or -not (Test-Path -LiteralPath $app)) {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { throw '.NET 10 SDK fehlt.' }
    & dotnet build $csproj --configuration Release
    if ($LASTEXITCODE -ne 0) { throw 'WPF-Build fehlgeschlagen.' }
}
$startedApp = $null
$rc = 1
try {
    $startedApp = Start-Process -FilePath $app -ArgumentList @('--mutation-level', "$Level") -PassThru
    Start-Sleep -Milliseconds 1500
    # The test contains only native uiautomation code, no TestZombie imports.
    # Interception is activated by the separate TestZombie runner.
    if (-not $env:TZ_ENABLED) { $env:TZ_ENABLED = '1' }
    $demo = Join-Path $root 'tests\python_uiautomation_original.py'
    & $PythonExe -m testzombie_windows.run_python $demo --level $Level
    $rc = $LASTEXITCODE
    # A successful native keyword alone does not prove a correct AI target.
    # Level-3 QA runs outside the customer's unchanged Python test and reads
    # only the synthetic demo's status/details. Fail on wrong semantic values.
    if ($rc -eq 0 -and $Level -eq 3) {
        Write-Host '[Level3 QA] Unabhaengige fachliche Pruefung aktiviert (Python UIA).' -ForegroundColor Cyan
        $demoPid = [string] $startedApp.Id
        & $PythonExe (Join-Path $root 'tools\check_uia_level3.py') --pid $demoPid --tier Business
        $rc = $LASTEXITCODE
    }
}
finally {
    if ($null -ne $startedApp -and -not $startedApp.HasExited) {
        Stop-Process -Id $startedApp.Id -Force -ErrorAction SilentlyContinue
    }
}
if ($rc -ne 0) { throw "uiautomation-Demo fehlgeschlagen (Exit $rc); Python-Log beachten." }
Write-Host "[PASS] Python uiautomation, Level $Level" -ForegroundColor Green
