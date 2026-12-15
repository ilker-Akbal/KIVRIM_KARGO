#requires -Version 5.1
<#
.SYNOPSIS
Checks an external, existing Windows vault. Creation requires -Create and explicit owner approval.
.DESCRIPTION
Default and -WhatIf modes create no files. Never pass a password on the command line.
See docs/ANDROID_YAYIN.md before creating or registering a new Play upload certificate.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string] $Directory,
    [switch] $Create
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$package = 'com.kivrimkargo.game'
$alias = 'kivrim-upload'
$file = 'upload.p12'
$cert = 'upload.cer'

function Get-KivrimVault {
    param([string] $Path)
    if ($Path -notmatch '^[A-Za-z]:[\\/]') { throw 'Use an absolute path on a local Windows drive.' }
    $folder = Get-Item -LiteralPath $Path -Force
    if ($folder -isnot [System.IO.DirectoryInfo]) { throw 'An existing private directory is required.' }
    $drive = [IO.DriveInfo]::new($folder.Root.FullName)
    if ($drive.DriveType -ne 'Fixed' -or $drive.DriveFormat -ne 'NTFS') {
        throw 'Use a private NTFS directory on a fixed drive.'
    }
    $project = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
    for ($node = $folder; $null -ne $node; $node = $node.Parent) {
        if (($node.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            $node.FullName -eq $project -or
            (Test-Path -LiteralPath (Join-Path $node.FullName '.git'))) {
            throw 'Refusing a project, Git working tree or reparse point.'
        }
    }
    $destination = Join-Path $folder.FullName "$package-upload"
    if (Test-Path -LiteralPath $destination) { throw 'Upload directory already exists. Nothing replaced.' }
    return $destination
}

function Invoke-KivrimKeytool {
    param([string] $Options, [string] $Folder, [string] $Secret)
    # Only fixed options and relative file names. Secrets remain out of argv and the parent environment.
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName = $keytool
    $start.Arguments = $Options
    $start.WorkingDirectory = $Folder
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.RedirectStandardInput = $true
    foreach ($name in @($start.EnvironmentVariables.Keys)) {
        if ($name -match '^(GODOT_ANDROID_KEYSTORE_|KIVRIM_|JAVA_TOOL_OPTIONS$|JDK_JAVA_OPTIONS$|_JAVA_OPTIONS$)') {
            $start.EnvironmentVariables.Remove($name)
        }
    }
    if ($Secret) { $start.EnvironmentVariables['KIVRIM_KEY_PASS'] = $Secret }
    try {
        $process = [Diagnostics.Process]::Start($start)
        try {
            $process.StandardInput.Close()
            $outTask = $process.StandardOutput.ReadToEndAsync()
            $errTask = $process.StandardError.ReadToEndAsync()
            if (-not $process.WaitForExit(60000)) {
                $process.Kill()
                $process.WaitForExit()
                throw 'keytool timed out.'
            }
            if ($process.ExitCode -ne 0) { throw 'keytool failed. No upload key was installed.' }
            [void]$outTask.GetAwaiter().GetResult()
            [void]$errTask.GetAwaiter().GetResult()
        } finally {
            $process.Dispose()
        }
    } finally {
        $start.EnvironmentVariables.Remove('KIVRIM_KEY_PASS')
    }
}

function Read-KivrimSecret {
    param([string] $Prompt)
    $secure = Read-Host -Prompt $Prompt -AsSecureString
    $address = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($address)
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($address)
        $secure.Dispose()
    }
}

$destination = Get-KivrimVault $Directory
$keytool = (Get-Command -Name 'keytool.exe' -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
if ((Get-Item -LiteralPath $keytool).VersionInfo.FileMajorPart -lt 17) { throw 'Use JDK 17 or newer.' }
Invoke-KivrimKeytool '-help' (Split-Path -Parent $destination) ''
Write-Host 'Keep two encrypted backups in separate locations. Keep the password separately in a password manager.'
Write-Host 'Record the alias and the public SHA-256 fingerprint. Verify a restore before use.'
if (-not $Create) {
    Write-Host 'CHECK ONLY. No key or certificate created.'
    return
}
if (-not $PSCmdlet.ShouldProcess($package, 'Create a permanent Play upload key')) { return }
if ((Read-Host 'Project owner approval required. Type CREATE com.kivrimkargo.game') -cne "CREATE $package") {
    throw 'Cancelled. No key was created.'
}

$stage = Join-Path (Split-Path -Parent $destination) ('.upload-' + [Guid]::NewGuid().ToString('N'))
$created = $false
try {
    $secret = Read-KivrimSecret 'Enter a random password (20+ printable ASCII characters, mixed case, digit and symbol)'
    if ($secret -cnotmatch '^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[^A-Za-z0-9])[!-~]{20,}$') {
        throw 'Password does not meet the stated requirements.'
    }
    if ($secret -cne (Read-KivrimSecret 'Confirm the password')) { throw 'Passwords differ.' }
    [void](New-Item -ItemType Directory -Path $stage)
    $created = $true
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl = [Security.AccessControl.DirectorySecurity]::new()
    $acl.SetAccessRuleProtection($true, $false)
    $acl.SetOwner($user)
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new(
        $user, 'FullControl', 'ContainerInherit, ObjectInherit', 'None', 'Allow'))
    Set-Acl -LiteralPath $stage -AclObject $acl
    $options = "-storetype PKCS12 -keystore $file -alias $alias -storepass:env KIVRIM_KEY_PASS"
    Invoke-KivrimKeytool "-genkeypair -noprompt $options -keyalg RSA -keysize 3072 -sigalg SHA256withRSA -validity 10000 -dname CN=$package" $stage $secret
    Invoke-KivrimKeytool "-exportcert $options -file $cert" $stage $secret
    $digest = (Get-FileHash -LiteralPath (Join-Path $stage $cert) -Algorithm SHA256).Hash
    # Same-volume move fails if anything created the destination after the initial check.
    [IO.Directory]::Move($stage, $destination)
    $created = $false
    Write-Host "Upload certificate SHA-256 $digest"
    Write-Host "Keystore $file and public $cert in $package-upload. Alias $alias. Nothing was submitted."
} finally {
    $secret = $null
    if ($created) {
        foreach ($leaf in @($file, $cert)) {
            $partial = Join-Path $stage $leaf
            if (Test-Path -LiteralPath $partial -PathType Leaf) { Remove-Item -LiteralPath $partial -Force }
        }
        [IO.Directory]::Delete($stage, $false)
    }
}
