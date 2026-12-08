# Separate direct Python/uiautomation example (no Robot Framework).
# Uses local TestZombie config; starts and stops WPF demo in this process.
[CmdletBinding()]
param(
    [ValidateSet(0, 1, 2, 3)] [int] $Level = 0,
    [string] $PythonExe = '',
    [switch] $Discovery,
    [switch] $AutoContext,
    [ValidateSet("CONTENT", "FULL")] [string] $CaptureMode,
    [switch] $RefreshMetadata,
    [switch] $ConfiguredContext,
    [switch] $NativeCoverage,
    [switch] $Native
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
if ($AutoContext -and $ConfiguredContext) { throw 'Choose either AutoContext or ConfiguredContext.' }
$useAutoContext = -not $ConfiguredContext
if ($NativeCoverage -and $Level -ne 0) { throw 'NativeCoverage uses Level 0 only.' }
if ($Native -and -not $NativeCoverage) { throw 'Native comparison is available with -NativeCoverage.' }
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
    throw "Python nicht gefunden: $PythonExe. Zuerst .\setup-uia.ps1 ausfuehren."
}

# Check the independently installed TestZombie Library (never auto-install).
$syncScript = Join-Path $root 'tools\verify_library.py'
& $PythonExe $syncScript --kind uia
if ($LASTEXITCODE -ne 0) { throw 'TestZombie Windows Library fehlt oder ist inkompatibel. .\setup-uia.ps1 ausfuehren (lokales Wheel: -LibraryPath am Setup-Skript).' }

# TestZombie configuration is shared by FlaUI/RPA/direct Python.
if (-not $useAutoContext) {
    if (-not $env:TZ_APP_NAME) { $env:TZ_APP_NAME = 'TestZombie.WpfDemo' }
    if (-not $env:TZ_WINDOW_NAME) { $env:TZ_WINDOW_NAME = 'TestZombie WPF Demo' }
    if (-not $env:TZ_WINDOW_AUTOMATION_ID) { $env:TZ_WINDOW_AUTOMATION_ID = 'TestZombieDemoWindow' }
}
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
    if (-not $NativeCoverage) {
        $startedApp = Start-Process -FilePath $app -ArgumentList @('--mutation-level', "$Level") -PassThru
        Start-Sleep -Milliseconds 1500
    }
    # The test contains only native uiautomation code, no TestZombie imports.
    # Interception is activated by the separate TestZombie runner.
    if (-not $env:TZ_ENABLED) { $env:TZ_ENABLED = '1' }
    $demo = Join-Path $root 'tests\python_uiautomation_original.py'
    # Remove even filters loaded from testzombie-local.ps1, only for this run.
    $savedFilters = @{}
    try {
        if ($PSBoundParameters.ContainsKey('CaptureMode')) {
            $savedFilters['TZ_CAPTURE_MODE'] = [Environment]::GetEnvironmentVariable('TZ_CAPTURE_MODE', 'Process')
            $env:TZ_CAPTURE_MODE = $CaptureMode
        }
        if ($RefreshMetadata) {
            $savedFilters['TZ_REFRESH_METADATA'] = [Environment]::GetEnvironmentVariable('TZ_REFRESH_METADATA', 'Process')
            $env:TZ_REFRESH_METADATA = '1'
        }
        if ($useAutoContext) {
            foreach ($name in @('TZ_APP_NAME', 'TZ_WINDOW_NAME', 'TZ_WINDOW_AUTOMATION_ID')) {
                $savedFilters[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
                [Environment]::SetEnvironmentVariable($name, $null, 'Process')
            }
            Write-Host '[TestZombie Windows] Automatic application/window detection' -ForegroundColor Cyan
        }
        if ($NativeCoverage) {
            $coverage = Join-Path $root 'tests\python_native_coverage.py'
            if ($Native) { & $PythonExe $coverage --app $app }
            else { & $PythonExe -m testzombie_windows.run_python $coverage --app $app }
        } else {
            & $PythonExe -m testzombie_windows.run_python $demo --level $Level
        }
        $rc = $LASTEXITCODE
    } finally {
        foreach ($name in $savedFilters.Keys) {
            [Environment]::SetEnvironmentVariable($name, $savedFilters[$name], 'Process')
        }
    }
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
