# Separate WPF example runner. TestZombie library is installed independently.
[CmdletBinding()]
param(
    [ValidateSet(0, 1, 2, 3)] [int] $Level = 0,
    [ValidateSet('FLAUI', 'RPA', 'RPA_WINDOWS')] [string] $Backend = 'FLAUI',
    [string] $PythonExe = '',
    [switch] $VerboseKeywords,
    [switch] $Native,
    [switch] $AutoContext,
    [switch] $ConfiguredContext,
    [switch] $Discovery,
    [switch] $NoDiscovery,
    [ValidateSet('CONTENT', 'FULL')] [string] $CaptureMode = 'CONTENT',
    [string] $Suite = '',
    [switch] $EnableCodeUpdate,
    [switch] $DisableCodeUpdate,
    [string] $CodeUpdateRoot = ''
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
# CodeUpdate ist opt-in; eine eindeutige Quellcode-Grenze verhindert
# Veraenderungen ausserhalb dieses Examples.
if ([string]::IsNullOrWhiteSpace($env:TZ_CODE_UPDATE_ROOT)) {
    $env:TZ_CODE_UPDATE_ROOT = $root
}

# Lokales Config-Skript optional automatisch laden. Fuer CI ohne Datei
# gelten weiterhin die bereits gesetzten TZ_* Umgebungsvariablen.
$localConfig = Join-Path $root 'testzombie-local.ps1'
if (Test-Path -LiteralPath $localConfig) {
    Write-Host '[TestZombie Windows] Lade testzombie-local.ps1 ...' -ForegroundColor Cyan
    . $localConfig
}
# Explicit runner settings override the optional local configuration; the
# default runner behavior remains unchanged for existing callers.
if ($EnableCodeUpdate -and $DisableCodeUpdate) { throw 'CodeUpdate cannot be enabled and disabled simultaneously.' }
if ($EnableCodeUpdate) { $env:TZ_CODE_UPDATE = '1' }
if ($DisableCodeUpdate) { $env:TZ_CODE_UPDATE = '0' }
if (-not [string]::IsNullOrWhiteSpace($CodeUpdateRoot)) { $env:TZ_CODE_UPDATE_ROOT = $CodeUpdateRoot }
if ($env:OS -ne 'Windows_NT') { throw 'Das Windows-Example benoetigt Windows.' }
if (-not $PythonExe) {
    $flauiPython = Join-Path $root '.venv\Scripts\python.exe'
    $rpaPython = Join-Path $root '.venv-rpa\Scripts\python.exe'
    if ($Backend -in @('RPA', 'RPA_WINDOWS')) {
        # Use the interpreter that actually has RPA.Windows installed.
        # Prefer the existing shared .venv; do not silently switch to an old venv.
        foreach ($candidate in @($flauiPython, $rpaPython)) {
            if (-not (Test-Path -LiteralPath $candidate)) { continue }
            & $candidate -c 'import RPA.Windows' 2>$null
            if ($LASTEXITCODE -eq 0) { $PythonExe = $candidate; break }
        }
        if (-not $PythonExe) { $PythonExe = $flauiPython }
    } else {
        $PythonExe = $flauiPython
    }
}
if (-not (Test-Path -LiteralPath $PythonExe)) { throw "Python nicht gefunden: $PythonExe (zuerst .\setup.ps1 ausfuehren)" }
if (-not $Native) {
    $syncScript = Join-Path $root 'tools\verify_library.py'
    & $PythonExe $syncScript
    if ($LASTEXITCODE -ne 0) { throw 'TestZombie Windows Library fehlt oder ist inkompatibel. .\setup.ps1 (FlaUI) oder .\setup-rpa.ps1 (RPA) ausfuehren.' }
}

if ($Native) {
    # Same original .robot suite, without TestZombie import or modifier.
    & $PythonExe -c 'import robot'
    if ($LASTEXITCODE -ne 0) { throw 'Robot Framework fehlt in dieser Python-Umgebung.' }
} else {
    & $PythonExe -c 'import testzombie_windows; import robot'
    if ($LASTEXITCODE -ne 0) { throw 'TestZombie Windows Library oder Robot Framework fehlt. Siehe README.md.' }
}
if ($Backend -in @('RPA', 'RPA_WINDOWS')) {
    & $PythonExe -c 'import RPA.Windows'
    if ($LASTEXITCODE -ne 0) {
        throw 'RPA.Windows nicht importierbar. Installiere die separate Umgebung: .\setup-rpa.ps1'
    }
    Write-Host "[TestZombie Windows] RPA.Windows Import OK ($PythonExe)" -ForegroundColor Green
}
# In native comparison mode, do not load the TestZombie bridge at all.
# The unchanged Robot suite is then executed by the stock Robot CLI.
if ($Native) {
    Write-Host '[RPA Probe] Native Robot run: original suite, no TestZombie modifier.' -ForegroundColor Cyan
} elseif ([string]::IsNullOrWhiteSpace($env:TZ_API_KEY)) {
    Write-Warning '[TestZombie Windows] API nicht konfiguriert: native Robot-Keywords bleiben aktiv.'
} else {
    $apiDisplay = if ([string]::IsNullOrWhiteSpace($env:TZ_API_URL)) { 'https://testzombie.ai/api (Standard)' } else { $env:TZ_API_URL }
    Write-Host "[TestZombie Windows] API konfiguriert: $apiDisplay" -ForegroundColor DarkCyan
}

$csproj = Join-Path $root 'wpf-app\TestZombie.WpfDemo\TestZombie.WpfDemo.csproj'
$app = Join-Path $root 'wpf-app\TestZombie.WpfDemo\bin\Release\net10.0-windows\TestZombie.WpfDemo.exe'
# Always compile the Level-3 demo when requested. An older Level-2 binary
# may still exist in a customer's extracted Example directory.
if ($Level -eq 3 -or -not (Test-Path -LiteralPath $app)) {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { throw '.NET 10 SDK fehlt.' }
    & dotnet build $csproj --configuration Release
    if ($LASTEXITCODE -ne 0) { throw 'WPF-Build fehlgeschlagen.' }
}
if ($AutoContext -and $ConfiguredContext) { throw 'Choose AutoContext or ConfiguredContext, not both.' }
if ($Discovery -and $NoDiscovery) { throw 'Choose Discovery or NoDiscovery, not both.' }
if ($AutoContext) {
    foreach ($name in @('TZ_APP_NAME', 'TZ_WINDOW_NAME', 'TZ_WINDOW_AUTOMATION_ID')) {
        Remove-Item "Env:$name" -ErrorAction SilentlyContinue
    }
}
if ($ConfiguredContext) {
    if (-not $env:TZ_APP_NAME) { $env:TZ_APP_NAME = 'TestZombie.WpfDemo' }
    if (-not $env:TZ_WINDOW_NAME) { $env:TZ_WINDOW_NAME = 'TestZombie WPF Demo' }
    if (-not $env:TZ_WINDOW_AUTOMATION_ID) { $env:TZ_WINDOW_AUTOMATION_ID = 'TestZombieDemoWindow' }
}
if ($Discovery) { $env:TZ_DISCOVERY_ENABLED = '1' }
if ($NoDiscovery) { $env:TZ_DISCOVERY_ENABLED = '0' }
if ($PSBoundParameters.ContainsKey('CaptureMode')) { $env:TZ_CAPTURE_MODE = $CaptureMode }
# Do not enable internal development-only AI test overrides in customer examples.
$env:TZ_WINDOWS_TEST_FORCE_AI = '0'
if ($VerboseKeywords -and -not $Native) { $env:TZ_ROBOT_DIAGNOSTICS = '1' }
$effectiveBackend = if ($Backend -eq 'RPA') { 'RPA_WINDOWS' } else { $Backend }
$env:TZ_BACKEND = $effectiveBackend
# The runner must not reuse a PID from a previous RPA run when FlaUI
# launches its own demo instance inside the original Robot suite.
$env:TZ_DEMO_PID = ''
$suitePath = Join-Path $root 'tests\customer_onboarding.robot'
if ($effectiveBackend -eq 'RPA_WINDOWS') { $suitePath = Join-Path $root 'tests\rpa_windows_smoke.robot' }
if (-not [string]::IsNullOrWhiteSpace($Suite)) {
    $candidate = if ([System.IO.Path]::IsPathRooted($Suite)) { $Suite } else { Join-Path $root $Suite }
    if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { throw "Robot-Suite nicht gefunden: $candidate" }
    $suitePath = (Resolve-Path -LiteralPath $candidate).Path
}
$suite = $suitePath
$modeName = if ($Native) { 'native' } else { 'testzombie' }
$out = Join-Path $root "results\$modeName-$($effectiveBackend.ToLower())-level-$Level"
New-Item -ItemType Directory -Path $out -Force | Out-Null
$startedApp = $null
$windowLocator = $null
$rc = 1
try {
    if ($effectiveBackend -eq 'RPA_WINDOWS') {
        # The RPA test connects to an already running WPF process. Wait for
        # its actual main window instead of sleeping for an arbitrary 1.5s.
        $startedApp = Start-Process -FilePath $app -ArgumentList @('--mutation-level', "$Level") -PassThru
        $deadline = (Get-Date).AddSeconds(20)
        $ready = $false
        do {
            Start-Sleep -Milliseconds 250
            $startedApp.Refresh()
            if ($startedApp.HasExited) {
                throw "WPF-Demo-Prozess $($startedApp.Id) wurde vor dem Fensterstart beendet."
            }
            if ($startedApp.MainWindowHandle -ne [IntPtr]::Zero) {
                $ready = $true
                break
            }
        } while ((Get-Date) -lt $deadline)
        if (-not $ready) { throw "WPF-Demo wurde gestartet (PID=$($startedApp.Id)), hat aber innerhalb von 20s kein Hauptfenster erzeugt." }
        # Bind the RPA smoke suite to exactly this newly launched process.
        # handle: is a native RPA.Windows locator; no TestZombie code in tests.
        $windowLocator = 'handle:' + [string]$startedApp.MainWindowHandle.ToInt64()
        if ($Level -eq 3) { $env:TZ_DEMO_PID = [string]$startedApp.Id }
        Write-Host "[RPA Probe] WPF-Hauptfenster bereit (PID=$($startedApp.Id); Locator=$windowLocator)." -ForegroundColor Cyan
    }
    # FlaUI original suite launches and closes the demo itself.
    # Native Robot suites/resources remain unchanged. Only runner opts in.
    $suiteArgs = @('--outputdir', $out, '--variable', "APP_EXE:$app", '--variable', "UI_LEVEL:$Level")
    if ($null -ne $windowLocator) {
        # CLI Robot variable overrides the .robot default without editing it.
        $suiteArgs += @('--variable', "WINDOW:$windowLocator")
    }
    if ($Level -eq 3) {
        # The original FlaUI smoke test (tag stable) explicitly expects only
        # L0/L1/L2 IDs; skip just that mutation-specific assertion, not the
        # unchanged customer onboarding test with its Level-0 locators.
        if ($effectiveBackend -eq 'FLAUI') { $suiteArgs += @('--exclude', 'stable') }
        if (-not $Native) {
            # External read-only QA; never modify customers' .robot/.resource files.
            $env:TZ_LEVEL3_EXPECTED_TIER = if ($effectiveBackend -eq 'FLAUI') { 'Business' } else { 'Standard' }
            $suiteArgs += @('--pythonpath', $root, '--listener', 'tools.level3_oracle.Level3Oracle')
            Write-Host '[Level3 QA] Unabhaengige fachliche Pruefung aktiviert.' -ForegroundColor Cyan
        }
    }
    $suiteArgs += $suite
    if ($Native) {
        & $PythonExe -m robot @suiteArgs
    } else {
        if (-not $env:TZ_ENABLED) { $env:TZ_ENABLED = '1' }
        & $PythonExe -m testzombie_windows.run_robot --backend $effectiveBackend -- @suiteArgs
    }
    $rc = $LASTEXITCODE
}
finally {
    if ($null -ne $startedApp -and -not $startedApp.HasExited) {
        Stop-Process -Id $startedApp.Id -Force -ErrorAction SilentlyContinue
    }
}
Write-Host "Report: $(Join-Path $out 'report.html')"
Write-Host "Log:    $(Join-Path $out 'log.html')"
exit $rc
