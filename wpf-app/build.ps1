# Requires Windows and the .NET 10 SDK.
$ErrorActionPreference = 'Stop'
$project = Join-Path $PSScriptRoot 'TestZombie.WpfDemo/TestZombie.WpfDemo.csproj'
$output = Join-Path $PSScriptRoot 'publish/win-x64'

dotnet publish $project -c Release -r win-x64 --self-contained true `
  -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
  -o $output

if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed with exit code $LASTEXITCODE" }
Write-Host "Published application: $output/TestZombie.WpfDemo.exe"
