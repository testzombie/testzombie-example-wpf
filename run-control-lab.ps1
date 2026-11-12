# Test the advanced UIA Control Lab without starting FlaUI's execnet process.
# A dedicated PID prevents stale old demo windows from being reused.
[CmdletBinding()]
param(
    [ValidateSet(0, 1, 2, 3)][int] $Level = 0,
    [switch] $Discovery,
    [switch] $ShowOnly,
    [switch] $Extended,
    [switch] $KeepOpen
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
if ($env:OS -ne 'Windows_NT') { throw 'An interactive Windows desktop session is required.' }
$localConfig = Join-Path $root 'testzombie-local.ps1'
if (Test-Path -LiteralPath $localConfig) { . $localConfig }
$python = Join-Path $root '.venv\Scripts\python.exe'
if (-not $ShowOnly -and -not (Test-Path -LiteralPath $python)) { throw 'Python .venv missing. Run .\setup.ps1 first.' }
$project = Join-Path $root 'wpf-app\TestZombie.WpfDemo\TestZombie.WpfDemo.csproj'
Write-Host "[TestZombie Windows] WPF-Projekt: $project" -ForegroundColor Cyan
if (-not $ShowOnly) {
    # Verify the independently installed package. No bundled wheel lookup.
    $syncScript = Join-Path $root 'tools\verify_library.py'
    if (-not (Test-Path -LiteralPath $syncScript)) { throw "Library-Pruefskript fehlt: $syncScript" }
    & $python $syncScript
    if ($LASTEXITCODE -ne 0) {
        throw 'Library/Umgebung unvollstaendig. Bitte die Library separat per pip installieren; siehe README.md.'
    }
}
& dotnet build $project --configuration Release
if ($LASTEXITCODE -ne 0) { throw 'WPF build failed.' }
$exe = Join-Path $root 'wpf-app\TestZombie.WpfDemo\bin\Release\net10.0-windows\TestZombie.WpfDemo.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw "WPF executable not found: $exe" }
$env:TZ_APP_NAME = 'TestZombie.WpfDemo'
$env:TZ_WINDOW_NAME = 'TestZombie WPF Demo'
$env:TZ_WINDOW_AUTOMATION_ID = 'TestZombieDemoWindow'
$env:TZ_BACKEND = 'FLAUI'
$env:TZ_DISCOVERY_ENABLED = if ($Discovery) { '1' } else { '0' }
$env:TZ_DISCOVERY_INSPECT_PATTERNS = '1'
$env:TZ_DISCOVERY_CAPTURE_GRID_DIMENSIONS = '1'
$env:TZ_ROBOT_DIAGNOSTICS = '1'
$process = $null
try {
    $process = Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -ArgumentList @('--mutation-level', [string]$Level, '--showcase') -PassThru
    Write-Host "[TestZombie Windows] WPF Lab started: PID=$($process.Id); EXE=$exe" -ForegroundColor Green
    if ($ShowOnly) {
        Write-Host 'UIA Control Lab is open. Close the application normally when finished.'
        $KeepOpen = $true
        return
    }
    Write-Host '[TestZombie Windows] GUI Elements: nur erfolgreich verwendete Test-Controls werden registriert.' -ForegroundColor Cyan
    Write-Host '[TestZombie Windows] -Discovery ist optional und speichert zusaetzlich TestRun-Screen-States.'
    $output = Join-Path $root ('results\advanced-uia-level-' + $Level)
    $suite = if ($Extended) { 'tests\extended_uia_controls.robot' } else { 'tests\advanced_uia_controls.robot' }
    if ($Extended) { $output = Join-Path $root ('results\extended-uia-level-' + $Level) }
    & $python -m robot --outputdir $output --variable "APP_PID:$($process.Id)" (Join-Path $root $suite)
    $exitCode = $LASTEXITCODE
    Write-Host "[TestZombie Windows] Robot exit code=$exitCode; results=$output"
    if ($exitCode -ne 0) { throw "UIA showcase Robot tests failed ($exitCode). Check output.xml/log.html in $output" }
} finally {
    if ($null -ne $process -and -not $KeepOpen) {
        if (-not $process.HasExited) { Stop-Process -Id $process.Id -ErrorAction SilentlyContinue }
        $process.Dispose()
    }
}
