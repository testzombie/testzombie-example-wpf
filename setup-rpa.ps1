# Install RPA.Windows into an existing interpreter where possible.
# Never require a specific Python minor or force a Robot Framework downgrade.
[CmdletBinding()]
param(
    [Alias('PythonPath')] [string] $PythonExe = '',
    [switch] $SeparateVenv,
    [switch] $UpgradeRpa,
    [string] $LibraryPath = ''
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
if ($env:OS -ne 'Windows_NT') { throw 'RPA.Windows benoetigt Windows.' }

$flauiPython = Join-Path $root '.venv\Scripts\python.exe'
$rpaPython = Join-Path $root '.venv-rpa\Scripts\python.exe'
$rpaVenv = Join-Path $root '.venv-rpa'
if ($SeparateVenv -and $PythonExe) { throw '-SeparateVenv und -PythonExe bitte nicht kombinieren.' }

if ($PythonExe) {
    $python = $PythonExe
    if (-not (Test-Path -LiteralPath $python)) {
        $cmd = Get-Command $python -ErrorAction SilentlyContinue
        if (-not $cmd) { throw "Python nicht gefunden: $python" }
        $python = $cmd.Source
    }
    Write-Host "[RPA Setup] Verwende angegebene Python-Umgebung: $python" -ForegroundColor Cyan
} elseif (-not $SeparateVenv -and (Test-Path -LiteralPath $flauiPython)) {
    # Primary path for existing users: use the *working* FlaUI interpreter.
    $python = $flauiPython
    Write-Host "[RPA Setup] Verwende vorhandene .venv: $python" -ForegroundColor Cyan
} elseif (-not $SeparateVenv -and (Test-Path -LiteralPath $rpaPython)) {
    $python = $rpaPython
    Write-Host "[RPA Setup] Verwende vorhandene .venv-rpa: $python" -ForegroundColor Cyan
} else {
    # Optional isolated environment; use the installed Python 3, not a fixed minor.
    if (-not (Test-Path -LiteralPath $rpaPython)) {
        if (Get-Command py -ErrorAction SilentlyContinue) {
            & py -3 -m venv $rpaVenv
        } elseif (Get-Command python -ErrorAction SilentlyContinue) {
            & python -m venv $rpaVenv
        } else {
            throw 'Kein Python gefunden. Nutze -PythonExe C:\Pfad\python.exe.'
        }
        if ($LASTEXITCODE -ne 0) { throw 'RPA-venv konnte mit installiertem Python nicht erstellt werden.' }
    }
    $python = $rpaPython
    Write-Host "[RPA Setup] Separate Python-Umgebung: $python" -ForegroundColor Cyan
}

& $python --version
if ($LASTEXITCODE -ne 0) { throw 'Python-Interpreter nicht startbar.' }

# Package discovery without inline Python -c (PowerShell 5.1 quote issues).
& $python -m pip show rpaframework-windows
$rpaInstalled = ($LASTEXITCODE -eq 0)
if (-not $rpaInstalled) {
    Write-Host '[RPA Setup] RPA.Windows fehlt; pip sucht eine kompatible Version.' -ForegroundColor Cyan
    & $python -m pip install rpaframework-windows
    if ($LASTEXITCODE -ne 0) {
        throw 'RPA.Windows konnte in dieser Python-Umgebung nicht installiert werden. Pip-Fehler oben pruefen; optional -SeparateVenv verwenden.'
    }
} elseif ($UpgradeRpa) {
    Write-Host '[RPA Setup] RPA.Windows wird auf eine kompatible neuere Version aktualisiert.' -ForegroundColor Cyan
    & $python -m pip install --upgrade rpaframework-windows
    if ($LASTEXITCODE -ne 0) { throw 'RPA.Windows-Upgrade fehlgeschlagen.' }
} else {
    Write-Host '[RPA Setup] Vorhandene RPA.Windows-Version bleibt unveraendert.' -ForegroundColor Green
}

# Die RPA-Umgebung braucht eine eigene pip-Installation der Library.
# Der LibraryPath ist ein optionaler Pfad zu Wheel oder pyproject-Verzeichnis.
$verify = Join-Path $root 'tools\verify_library.py'
$installSpec = 'testzombie-windows>=0.2.32'
if ($LibraryPath) {
    if (-not (Test-Path -LiteralPath $LibraryPath)) { throw "LibraryPath nicht gefunden: $LibraryPath" }
    $installSpec = (Resolve-Path -LiteralPath $LibraryPath).ProviderPath
}
& $python $verify
if ($LASTEXITCODE -ne 0 -or $LibraryPath) {
    & $python -m pip install $installSpec
    if ($LASTEXITCODE -ne 0) { throw 'Library Installation fehlgeschlagen. -LibraryPath fuer lokales Wheel verwenden.' }
}
& $python $verify
if ($LASTEXITCODE -ne 0) { throw 'TestZombie Windows Library ist in der RPA-Umgebung nicht verfuegbar.' }

& $python -m pip check
if ($LASTEXITCODE -ne 0) {
    throw 'Bereits installierte Pakete haben inkompatible Abhaengigkeiten. Kein automatisches Upgrade erzwungen; bei alter RPA.Windows-Version mit -UpgradeRpa erneut pruefen.'
}
Write-Host '[RPA Setup] OK. Starte:' -ForegroundColor Green
Write-Host ('.\run.ps1 -Backend RPA -Level 0 -VerboseKeywords -PythonExe "' + $python + '"') -ForegroundColor Green
