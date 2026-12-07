# Setup the original Robot Framework + FlaUI adapter on Windows.
# Chooses an installed compatible CPython (x64) instead of requiring a fixed minor version.
[CmdletBinding()]
param(
    [string] $PythonPath = '',
    [string] $LibraryPath = '',
    [switch] $UpgradeLibrary
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
$venvPython = Join-Path $root '.venv\Scripts\python.exe'
$venvDir = Join-Path $root '.venv'

if ($env:OS -ne 'Windows_NT') {
    throw 'Diese Demo benoetigt Windows und eine interaktive Desktop-Sitzung.'
}
if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    throw '.NET 10 SDK fehlt. Installiere das .NET 10 SDK (Windows Desktop).'
}

# Using CPython 3.10-3.14 x64 is intentional: the demo libraries support
# these versions. Python.NET/FlaUI uses native code, so the architecture matters.
$pythonProbe = 'import sys,struct; print(sys.version_info.major,sys.version_info.minor,struct.calcsize(chr(80)),sys.implementation.name)'

function Get-PythonInfo {
    param([string] $Executable, [string[]] $Arguments = @())
    try {
        $result = & $Executable @Arguments -c $pythonProbe 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        $line = ($result | Select-Object -Last 1).ToString().Trim()
        if ($line -notmatch '^3\s+(\d+)\s+8\s+cpython$') { return $null }
        $minor = [int]$Matches[1]
        if ($minor -lt 10 -or $minor -gt 14) { return $null }
        return [pscustomobject]@{
            Executable = $Executable
            Arguments = [string[]]$Arguments
            Version = "3.$minor"
        }
    } catch {
        return $null
    }
}

if (Test-Path -LiteralPath $venvPython) {
    $existing = Get-PythonInfo -Executable $venvPython
    if ($null -eq $existing) {
        throw 'Die vorhandene .venv ist defekt oder nicht kompatibel (CPython 3.10-3.14 x64). Loesche den Ordner .venv und starte setup.ps1 erneut.'
    }
    Write-Host "Verwende vorhandene .venv mit Python $($existing.Version) x64." -ForegroundColor Cyan
    if ($PythonPath) {
        Write-Warning 'PythonPath hat bei vorhandener .venv keine Wirkung. Fuer einen Wechsel zuerst die .venv entfernen.'
    }
} else {
    $selected = $null
    if ($PythonPath) {
        # Optional override for special Windows configurations; not required by default.
        $selected = Get-PythonInfo -Executable $PythonPath
        if ($null -eq $selected) {
            throw "PythonPath '$PythonPath' ist kein startbares CPython 3.10-3.14 x64."
        }
    } else {
        # The Windows Python launcher chooses the newest installed Python 3 first.
        # If that version is outside the demo-tested range, try other installed minors.
        if (Get-Command py -ErrorAction SilentlyContinue) {
            $selected = Get-PythonInfo -Executable 'py' -Arguments @('-3')
            if ($null -eq $selected) {
                for ($minor = 14; $minor -ge 10; $minor--) {
                    $selected = Get-PythonInfo -Executable 'py' -Arguments @("-3.$minor")
                    if ($null -ne $selected) { break }
                }
            }
        }
        if ($null -eq $selected) {
            foreach ($command in @('python', 'python3')) {
                if (Get-Command $command -ErrorAction SilentlyContinue) {
                    $selected = Get-PythonInfo -Executable $command
                    if ($null -ne $selected) { break }
                }
            }
        }
    }
    if ($null -eq $selected) {
        throw 'Keine kompatible CPython-Installation (3.10-3.14, 64 Bit) gefunden. Pruefe: py --list-paths, python --version. Optional: .\setup.ps1 -PythonPath C:\Pfad\python.exe'
    }
    Write-Host "Gefunden: Python $($selected.Version) x64 ($($selected.Executable) $($selected.Arguments -join ' '))" -ForegroundColor Green
    Write-Host 'Erzeuge die Python-Virtual-Environment (.venv)...' -ForegroundColor Cyan
    $pythonArgs = [string[]]$selected.Arguments
    & $selected.Executable @pythonArgs -m venv $venvDir
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $venvPython)) {
        throw 'Python venv konnte nicht erzeugt werden.'
    }
}

Write-Host 'Installiere Robot Framework und FlaUILibrary...' -ForegroundColor Cyan
& $venvPython -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) { throw 'pip-Upgrade fehlgeschlagen.' }
& $venvPython -m pip install -r (Join-Path $root 'requirements.txt')
if ($LASTEXITCODE -ne 0) { throw 'Python-Abhaengigkeiten konnten nicht installiert werden.' }

# Die Library gehoert NICHT zum Example. Bei setup per pip installieren oder
# ein explizites lokales Wheel/Projektverzeichnis angeben. Keine sibling-Suche.
$verify = Join-Path $root 'tools\verify_library.py'
$installSpec = 'testzombie-windows>=0.2.27'
if (-not [string]::IsNullOrWhiteSpace($LibraryPath)) {
    if (-not (Test-Path -LiteralPath $LibraryPath)) { throw "LibraryPath nicht gefunden: $LibraryPath" }
    $installSpec = (Resolve-Path -LiteralPath $LibraryPath).ProviderPath
}
$needsInstall = $false
if ($LibraryPath -or $UpgradeLibrary) { $needsInstall = $true }
else {
    & $venvPython $verify
    $needsInstall = ($LASTEXITCODE -ne 0)
}
if ($needsInstall) {
    Write-Host "Installiere TestZombie Windows Library per pip: $installSpec" -ForegroundColor Cyan
    $pipArgs = @('-m','pip','install')
    if ($UpgradeLibrary) { $pipArgs += '--upgrade' }
    $pipArgs += $installSpec
    & $venvPython @pipArgs
    if ($LASTEXITCODE -ne 0) {
        throw 'Library-Installation fehlgeschlagen. Wenn noch kein Paketindex konfiguriert ist: .\setup.ps1 -LibraryPath C:\Pfad\testzombie_windows-0.2.27-py3-none-any.whl'
    }
}
& $venvPython $verify
if ($LASTEXITCODE -ne 0) { throw 'TestZombie Windows Library fehlt oder ist inkompatibel. Bitte per pip oder -LibraryPath installieren.' }

Write-Host 'Baue die WPF-Anwendung (.NET 10)...' -ForegroundColor Cyan
$csproj = Join-Path $root 'wpf-app\TestZombie.WpfDemo\TestZombie.WpfDemo.csproj'
& dotnet build $csproj --configuration Release
if ($LASTEXITCODE -ne 0) { throw 'WPF-Build fehlgeschlagen.' }

Write-Host ''
Write-Host 'Fertig. Starte jetzt:' -ForegroundColor Green
Write-Host '  .\run.ps1 -Level 0'
Write-Host '  .\run-codeupdate.ps1 -Backend FLAUI -Level 0 -CodeUpdate -ResetSandbox'
Write-Host '  .\run-control-lab.ps1 -Level 0 -Extended -Discovery'
