# Run from PowerShell: .\tools\package.ps1 [-Target Windows|Android] [-Godot <console.exe>]
param(
    [ValidateSet('All', 'Windows', 'Android')] [string] $Target = 'All',
    [string] $Godot = 'Godot_v4.7.2-stable_win64_console.exe'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build'
$windows = Join-Path $build 'windows'
$android = Join-Path $build 'android'
$licenses = @('OFL-Nunito.txt', 'LICENSE-Godot.txt')

function Assert-KivrimArchived([string] $RelativePath) {
    $target = Join-Path $build $RelativePath
    if (!(Test-Path -LiteralPath $target)) { return }
    $prior = Join-Path $build "archive\0.7.0-rc1\$RelativePath"
    if (!(Test-Path -LiteralPath $prior) -or
            (Get-FileHash -LiteralPath $prior).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
        throw "Existing output is not the archived RC1 copy. Preserve it separately before exporting: $RelativePath"
    }
}

function Invoke-KivrimExport([string] $Mode, [string] $Preset, [string] $Destination) {
    Write-Host "Exporting $Preset..."
    # Some script errors still yield exit code zero, so check the log too.
    $ErrorActionPreference = 'Continue'
    $log = & $Godot --headless --path $root $Mode $Preset $Destination 2>&1
    $status = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($status -ne 0 -or $log -match 'ERROR:' -or !(Test-Path -LiteralPath $Destination)) {
        $log | Out-Host
        throw "$Preset export failed ($status)."
    }
    $log | Select-String 'WARNING:' | Out-Host
}

New-Item -Path $windows, $android -ItemType Directory -Force | Out-Null
New-Item -Path (Join-Path $build '.gdignore') -ItemType File -Force | Out-Null
if ($Target -ne 'Android') {
    $exe = Join-Path $windows 'KivrimKargo.exe'
    $pck = Join-Path $windows 'KivrimKargo.pck'
    $zip = Join-Path $build 'KivrimKargo-Windows-x64-0.7.0-rc2.zip'
    if (Test-Path -LiteralPath $zip) { throw 'RC2 ZIP already exists. Preserve it separately first.' }
    foreach ($name in @('KivrimKargo.exe','KivrimKargo.pck') + $licenses) {
        Assert-KivrimArchived "windows\$name"
    }
    Invoke-KivrimExport '--export-release' 'Windows Desktop' $exe
    # Check the actual converted scenes and JSON inside the PCK before shipping.
    Write-Host 'Testing the exported Windows PCK...'
    & $Godot --headless --fixed-fps 60 --main-pack $pck -s (Join-Path $root 'tests\ui_tests.gd')
    if ($LASTEXITCODE -ne 0) { throw 'Windows PCK validation failed.' }
    $files = @($exe, $pck)
    foreach ($name in $licenses) {
        $copy = Join-Path $windows $name
        Copy-Item -LiteralPath (Join-Path $root "assets\$name") -Destination $copy -Force
        $files += $copy
    }
    Compress-Archive -LiteralPath $files -DestinationPath $zip
    Get-Item -LiteralPath $exe, $pck, $zip | Select-Object FullName, Length
}
if ($Target -ne 'Windows') {
    # The Android template uses Godot's local SDK, JDK and debug keystore settings.
    $apk = Join-Path $android 'KivrimKargo-debug.apk'
    Assert-KivrimArchived 'android\KivrimKargo-debug.apk'
    Assert-KivrimArchived 'android\KivrimKargo-debug.apk.idsig'
    Invoke-KivrimExport '--export-debug' 'Android' $apk
    Get-Item -LiteralPath $apk | Select-Object FullName, Length
}
