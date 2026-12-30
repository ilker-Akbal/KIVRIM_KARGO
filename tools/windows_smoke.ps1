# From the project root: powershell -File tools/windows_smoke.ps1 [-Version 0.5.0]
# The stock release template disallows --script. Exercise the unchanged EXE
# separately, then run the external input driver with the matching Godot runtime
# on the very same extracted PCK. No test files are injected into the ZIP.
param(
    [ValidatePattern('^\d+\.\d+\.\d+$')][string] $Version = '0.7.0',
    [ValidatePattern('^rc[1-9]\d*$')][string] $Candidate,
    [ValidatePattern('^\d+\.\d+\.\d+(-rc[1-9]\d*)?$')][string] $PreviousVersion,
    [string] $Godot = 'Godot_v4.7.2-stable_win64.exe',
    [string] $ReferenceDirectory
)
$ErrorActionPreference = 'Stop'
$build = Join-Path (Split-Path -Parent $PSScriptRoot) 'build'
if (!$Candidate -and $Version -eq '0.7.0') { $Candidate = 'rc2' }
$suffix = if ($Candidate) { "-$Candidate" } else { '' }
$zip = Join-Path $build "KivrimKargo-Windows-x64-$Version$suffix.zip"
if (!$ReferenceDirectory) {
    $ReferenceDirectory = Join-Path $build 'windows'
    $archive = Join-Path $build "archive\$Version$suffix\windows"
    if (Test-Path -LiteralPath $archive) { $ReferenceDirectory = $archive }
}
$runtime = (Get-Command -CommandType Application $Godot).Source
$harness = Join-Path $PSScriptRoot 'windows_smoke.gd'
$run = Join-Path $build ('scratch\windows-smoke-' + [Guid]::NewGuid().ToString('N'))
$bin = Join-Path $run 'game'
$roaming = Join-Path $run 'roaming'
$local = Join-Path $run 'local'
New-Item -ItemType Directory -Path $bin, $roaming, $local | Out-Null
Write-Host "Windows smoke evidence: $run"
Expand-Archive -LiteralPath $zip -DestinationPath $bin
$entries = @('KivrimKargo.exe', 'KivrimKargo.pck', 'LICENSE-Godot.txt', 'OFL-Nunito.txt')
if (@(Get-ChildItem -LiteralPath $bin -Force).Count -ne $entries.Count) {
    throw 'Unexpected ZIP contents.'
}
$hashes = @{zip = (Get-FileHash -LiteralPath $zip).Hash}
foreach ($name in $entries) {
    $hashes[$name] = (Get-FileHash -LiteralPath (Join-Path $bin $name)).Hash
    if ($hashes[$name] -ne (Get-FileHash -LiteralPath (Join-Path $ReferenceDirectory $name)).Hash) {
        throw "Hash mismatch: $name"
    }
}
$hashes | ConvertTo-Json | Set-Content -Encoding Ascii -LiteralPath (Join-Path $run 'sha256.json')

function Invoke-KivrimWindow([string]$Label, [string]$Program, [string[]]$Options) {
    $log = Join-Path $run "$Label.log"
    $params = @('--windowed', '--resolution', '432x768', '--wid', $hostId,
        '--audio-driver', 'Dummy', '--log-file', $log) + $Options
    $quoted = ($params | ForEach-Object { '"' + $_ + '"' }) -join ' '
    $child = Start-Process -FilePath $Program -WorkingDirectory $bin -ArgumentList $quoted `
        -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $run "$Label.out") `
        -RedirectStandardError (Join-Path $run "$Label.err")
    $null = $child.Handle
    $deadline = [datetime]::UtcNow.AddSeconds(18)
    while (!$child.WaitForExit(25)) {
        [System.Windows.Forms.Application]::DoEvents()
        if ([datetime]::UtcNow -gt $deadline) {
            $child.Kill()
            throw "Timeout in $Label. Inspect $log"
        }
    }
    $child.WaitForExit()
    if ($child.ExitCode -ne 0 -or !(Test-Path -LiteralPath $log) -or
            (Select-String -LiteralPath @($log, (Join-Path $run "$Label.err")) -Pattern 'ERROR:|SMOKE FAILED:')) {
        throw "Failure in $Label ($($child.ExitCode)). Inspect $log"
    }
    Write-Host "$Label exited successfully."
}

# Keep the parent invisible, including when a renderer requests window focus.
# Redirect Windows Godot's data and cache paths for the lifetime of the children.
Add-Type -AssemblyName System.Windows.Forms
$window = New-Object System.Windows.Forms.Form
$window.ShowInTaskbar = $false
$window.ClientSize = New-Object System.Drawing.Size(432, 768)
$hostId = $window.Handle.ToInt64().ToString()
$oldRoaming = $env:APPDATA
$oldLocal = $env:LOCALAPPDATA
try {
    $env:APPDATA = $roaming
    $env:LOCALAPPDATA = $local
    $release = Join-Path $bin 'KivrimKargo.exe'
    $pack = Join-Path $bin 'KivrimKargo.pck'
    $savePath = Join-Path $roaming 'Godot\app_userdata\KIVRIM KARGO\profile.json'
    foreach ($stage in @('solve', 'reload')) {
        $program = $release
        $payload = $pack
        $expected = $Version
        if ($PreviousVersion -and $stage -eq 'solve') {
            $prior = Join-Path $build "archive\$PreviousVersion\windows"
            $program = Join-Path $prior 'KivrimKargo.exe'
            $payload = Join-Path $prior 'KivrimKargo.pck'
            $expected = $PreviousVersion -replace '-rc\d+$', ''
            Write-Host "Checking a save created in $PreviousVersion, loading in $Version$suffix."
        }
        Invoke-KivrimWindow "exe-$stage" $program @('--quit-after', '4',
            '--write-movie', (Join-Path $run "exe-$stage.png"))
        $frames = @(Get-ChildItem -LiteralPath $run -Filter "exe-$stage*.png")
        if (!$frames.Count) { throw "Missing release viewport capture during $stage." }
        Invoke-KivrimWindow $stage $runtime @('--main-pack', $payload, '--script', $harness,
            '--', $stage, $run, $expected)
        $state = Get-Content -LiteralPath (Join-Path $run "$stage.json") -Raw | ConvertFrom-Json
        if ($state.stage -ne $stage -or $state.version -ne $expected -or
                $state.save_sha256 -ne (Get-FileHash -LiteralPath $savePath).Hash) {
            throw "Invalid evidence during $stage."
        }
        if ($stage -eq 'solve') {
            $first = $state
        } elseif ($first.process -eq $state.process -or $first.save_sha256 -ne $state.save_sha256) {
            throw 'Relaunch must use a separate process and preserve the profile.'
        }
    }
    Write-Host "PASS Windows $Version. Release startup twice, PCK 001 hint and win, save, resume 002 on $($state.gpu)."
} finally {
    $env:APPDATA = $oldRoaming
    $env:LOCALAPPDATA = $oldLocal
    $window.Dispose()
}
