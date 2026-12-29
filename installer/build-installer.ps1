param(
    [switch]$SkipTests
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    if (-not $SkipTests) {
        dotnet test tests/WeatherWidget.Tests/WeatherWidget.Tests.csproj -c Release
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }

    $csproj = [xml](Get-Content 'frmweatherwid.csproj')
    $version = ($csproj.Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1).Trim()
    if (-not $version) { throw 'Could not read <Version> from frmweatherwid.csproj' }

    dotnet publish frmweatherwid.csproj -c Release -r win-x64 -o out
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
        'C:\Program Files (x86)\Inno Setup 6\ISCC.exe',
        'C:\Program Files\Inno Setup 6\ISCC.exe'
    )
    $iscc = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $iscc) { throw 'Inno Setup 6 (ISCC.exe) not found.' }

    & $iscc "/DMyAppVersion=$version" (Join-Path $PSScriptRoot 'WeatherWidget.iss')
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $setup = Join-Path $root "dist\WeatherWidgetSetup-v$version.exe"
    if (-not (Test-Path $setup)) { throw "Expected installer not found: $setup" }
    Write-Host "Created installer: $setup ($((Get-Item $setup).Length) bytes)"
}
finally {
    Pop-Location
}
