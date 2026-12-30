# Build an isolated profiling APK from this checkout. No SDK settings or keys copied.
param(
    [ValidateSet('benchmark','gallery','store','empty','control')][string] $Mode='benchmark',
    [string] $Godot='Godot_v4.7.2-stable_win64_console.exe'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root 'project.godot'
$presets = Join-Path $root 'export_presets.cfg'
$scene = Join-Path $root "kivrim_$Mode.tscn"
$scriptFile = Join-Path $root "kivrim_$Mode.gd"
$uid = $scriptFile + '.uid'
foreach ($name in @($scene,$scriptFile,$uid)) {
    if (Test-Path -LiteralPath $name) { throw "File exists: $name" }
}
$encoding = [System.Text.UTF8Encoding]::new($false)
$original = [IO.File]::ReadAllText($project)
$originalPresets = [IO.File]::ReadAllText($presets)
$version = [regex]::Match($original,'config/version="([\d.]+)"').Groups[1].Value
$entry = $original.Replace('res://scenes/main.tscn',"res://kivrim_$Mode.tscn")
$testPresets = $originalPresets.Replace('com.kivrimkargo.game',"com.kivrimkargo.lab.$Mode")
if (!$version -or ($entry -eq $original) -or ($testPresets -eq $originalPresets)) { throw 'Unexpected project layout' }
$testRoot = Join-Path $root 'build\scratch\phase8'
New-Item -ItemType Directory -Path $testRoot -Force | Out-Null
if (!(Test-Path -LiteralPath (Join-Path $root 'build\.gdignore'))) {
    New-Item -ItemType File -Path (Join-Path $root 'build\.gdignore') | Out-Null
}
$apk = Join-Path $testRoot "$Mode-$version.apk"
$body = "[gd_scene format=3]`n[node name=""Lab"" type=""Control""]"
if ($Mode -ne 'empty') {
    $body = @'
[gd_scene format=3]
[ext_resource type="Script" path="res://kivrim_lab.gd" id="1_lab"]
[node name="Lab" type="Control"]
anchor_right=1.0
anchor_bottom=1.0
script=ExtResource("1_lab")
'@
}
try {
    if ($Mode -ne 'empty') { Copy-Item -LiteralPath (Join-Path $PSScriptRoot "$Mode.gd") -Destination $scriptFile }
    [IO.File]::WriteAllText($scene,$body.Replace('kivrim_lab.gd',"kivrim_$Mode.gd"),$encoding)
    [IO.File]::WriteAllText($project,$entry,$encoding)
    [IO.File]::WriteAllText($presets,$testPresets,$encoding)
    $ErrorActionPreference = 'Continue'
    $lines = & $Godot --headless --path $root --export-debug Android $apk 2>&1
    $result = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $lines | Select-String 'ERROR:|WARNING:' | Out-Host
    if ($result -ne 0 -or $lines -match 'ERROR:' -or !(Test-Path -LiteralPath $apk)) { throw 'Lab export failed' }
    Get-Item -LiteralPath $apk | Select-Object FullName,Length
} finally {
    if ([IO.File]::ReadAllText($project) -ceq $entry) { [IO.File]::WriteAllText($project,$original,$encoding) }
    if ([IO.File]::ReadAllText($presets) -ceq $testPresets) { [IO.File]::WriteAllText($presets,$originalPresets,$encoding) }
    foreach ($name in @($scene,$scriptFile,$uid)) {
        if (Test-Path -LiteralPath $name) { Remove-Item -LiteralPath $name }
    }
}
