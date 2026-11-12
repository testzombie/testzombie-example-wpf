# Run *unchanged native customer-style* Robot tests from imported resources.
# With -CodeUpdate, work on a disposable copy so source examples stay pristine.
[CmdletBinding()]
param(
    [ValidateSet('FLAUI', 'RPA')] [string] $Backend = 'FLAUI',
    [ValidateSet(0, 1, 2)] [int] $Level = 0,
    [switch] $CodeUpdate,
    [switch] $ResetSandbox,
    [switch] $VerboseKeywords
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
$original = if ($Backend -eq 'FLAUI') { 'tests\resource_flaui.robot' } else { 'tests\resource_rpa.robot' }
$previousCode = $env:TZ_CODE_UPDATE
$previousRoot = $env:TZ_CODE_UPDATE_ROOT
$workingSuite = $original
if ($CodeUpdate) {
    # Copy source fixture to an isolated directory to keep release examples clean.
    $sandbox = Join-Path $root 'codeupdate-sandbox'
    $testsDir = Join-Path $sandbox 'tests'
    $resourceDir = Join-Path $testsDir 'resources'
    if ($ResetSandbox -and (Test-Path -LiteralPath $sandbox)) {
        Remove-Item -LiteralPath $sandbox -Force -Recurse
    }
    # On subsequent invocations preserve the CodeUpdate from the previous
    # run, so Level 1 can be replayed without a second healing request.
    $copyPath = Join-Path $testsDir (Split-Path $original -Leaf)
    if (-not (Test-Path -LiteralPath $copyPath)) {
        New-Item -ItemType Directory -Force -Path $resourceDir | Out-Null
        Copy-Item -LiteralPath (Join-Path $root $original) -Destination $testsDir -Force
        Copy-Item -Path (Join-Path $root 'tests\resources\*') -Destination $resourceDir -Force -Recurse
    }
    $workingSuite = Join-Path $testsDir (Split-Path $original -Leaf)
    $env:TZ_CODE_UPDATE = '1'
    $env:TZ_CODE_UPDATE_ROOT = $sandbox
    Write-Host "[TestZombie Windows] Isolated CodeUpdate sandbox: $sandbox" -ForegroundColor Cyan
} else {
    # A previously enabled CodeUpdate flag must not mutate the checked-in
    # fixture when the caller requests the ordinary resource smoke test.
    $env:TZ_CODE_UPDATE = '0'
}
try {
    $rootForCodeUpdate = if ($CodeUpdate) { Join-Path $root 'codeupdate-sandbox' } else { $root }
    & (Join-Path $root 'run.ps1') -Backend $Backend -Level $Level `
        -Suite $workingSuite -VerboseKeywords:$VerboseKeywords `
        -EnableCodeUpdate:$CodeUpdate -DisableCodeUpdate:(-not $CodeUpdate) `
        -CodeUpdateRoot $rootForCodeUpdate
    exit $LASTEXITCODE
}
finally {
    $env:TZ_CODE_UPDATE = $previousCode
    $env:TZ_CODE_UPDATE_ROOT = $previousRoot
}
