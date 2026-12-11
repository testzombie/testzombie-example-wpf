# Eigenstaendige Python-uiautomation-Umgebung (ohne FlaUI).
[CmdletBinding()]
param(
    [string] $PythonPath = '',
    [string] $LibraryPath = ''
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
if ($env:OS -ne 'Windows_NT') { throw 'Windows benoetigt.' }
$venvDir = Join-Path $root '.venv-uia'
$python = Join-Path $venvDir 'Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python)) {
    if ($PythonPath) { & $PythonPath -m venv $venvDir }
    elseif (Get-Command py -ErrorAction SilentlyContinue) { & py -3 -m venv $venvDir }
    elseif (Get-Command python -ErrorAction SilentlyContinue) { & python -m venv $venvDir }
    else { throw 'Python fehlt; mit -PythonPath C:\Pfad\python.exe konfigurieren.' }
    if ($LASTEXITCODE -ne 0) { throw 'Konnte .venv-uia nicht anlegen.' }
}
$source = 'testzombie-windows>=0.2.33'
if ($LibraryPath) {
    if (-not (Test-Path -LiteralPath $LibraryPath)) { throw "LibraryPath nicht gefunden: $LibraryPath" }
    $source = (Resolve-Path -LiteralPath $LibraryPath).ProviderPath
}
& $python -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) { throw 'pip update fehlgeschlagen.' }
& $python -m pip install $source
if ($LASTEXITCODE -ne 0) { throw 'Library Installation fehlgeschlagen. -LibraryPath fuer ein lokales Wheel angeben.' }
& $python (Join-Path $root 'tools\verify_library.py') --kind uia
if ($LASTEXITCODE -ne 0) { throw 'uiautomation Library-Pruefung fehlgeschlagen.' }
Write-Host 'Python UIAutomation bereit. .\run-python.ps1 -Level 0' -ForegroundColor Green
