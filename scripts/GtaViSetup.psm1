# SPDX-License-Identifier: MIT
# Copyright (c) 2026 PyroOurson
# Original setup orchestration. Upstream VODKA is a separate GPL-3.0 program.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-GtaViFullPath {
    param([Parameter(Mandatory)][string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { throw 'A folder path is required.' }
    return [IO.Path]::GetFullPath($Path.Trim().Trim('"'))
}

function Test-GtaViPathWithin {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$Parent)
    $child = (Get-GtaViFullPath $Path).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    $root = (Get-GtaViFullPath $Parent).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    return $child.Equals($root, [StringComparison]::OrdinalIgnoreCase) -or
        $child.StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)
}

function Assert-GtaViSeparatedPaths {
    param([string]$GamePath, [string]$InstallRoot, [string]$RepositoryRoot)
    foreach ($candidate in @($GamePath, $InstallRoot)) {
        if ($candidate -and ((Test-GtaViPathWithin $candidate $RepositoryRoot) -or
            (Test-GtaViPathWithin $RepositoryRoot $candidate))) {
            throw 'Keep the game, downloaded runtime and this source repository in separate folders.'
        }
    }
    if ($GamePath -and $InstallRoot -and ((Test-GtaViPathWithin $GamePath $InstallRoot) -or
        (Test-GtaViPathWithin $InstallRoot $GamePath))) {
        throw 'The game folder and VODKA installation must be separate folders.'
    }
}

function Get-GtaViStateRoot {
    $base = [Environment]::GetEnvironmentVariable('LOCALAPPDATA')
    if (-not $base) { $base = [Environment]::GetFolderPath('LocalApplicationData') }
    if (-not $base) { throw 'Cannot locate the local application-data folder.' }
    return Join-Path $base 'GTA-VI-Setup'
}

function Assert-GtaViWindows {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or -not [Environment]::Is64BitProcess) {
        throw 'Installation and launching require a 64-bit PowerShell session on Windows. DryRun and offline checks can run elsewhere.'
    }
}

function Get-GtaViManifest {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$RepositoryRoot)
    $path = Join-Path $RepositoryRoot 'config/upstream.json'
    $manifest = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    if ($manifest.schemaVersion -ne 1 -or $manifest.project -ne 'skuza-oss/vodka' -or
        $manifest.version -notmatch '^v\d+\.\d+\.\d+$') { throw 'Unsupported or invalid upstream manifest.' }
    if ($manifest.archive.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or
        $manifest.checksums.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or
        [long]$manifest.archive.sizeBytes -le 0 -or [long]$manifest.archive.sizeBytes -gt 268435456) {
        throw 'The upstream manifest must contain valid pinned SHA-256 values and an archive size of at most 256 MiB.'
    }
    $prefix = 'https://github.com/skuza-oss/vodka/releases/download/' + $manifest.version + '/'
    if ($manifest.archive.url -cne ($prefix + 'vodka-win64.zip') -or
        $manifest.checksums.url -cne ($prefix + 'SHA256SUMS.txt')) {
        throw 'The manifest download URLs must identify the pinned release on the upstream GitHub repository.'
    }
    if ($manifest.archive.bundledPath -cne ('bundled/vodka-win64-' + $manifest.version + '.zip') -or
        $manifest.checksums.bundledPath -cne ('bundled/vodka-' + $manifest.version + '-SHA256SUMS.txt')) {
        throw 'The manifest bundle paths must identify the pinned release inside the bundled folder.'
    }
    return $manifest
}

function Test-GtaViChecksum {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$ExpectedSha256)
    if ($ExpectedSha256 -notmatch '^[a-fA-F0-9]{64}$') { throw 'ExpectedSha256 must contain exactly 64 hexadecimal characters.' }
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $actual = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
    return $actual.Equals($ExpectedSha256, [StringComparison]::OrdinalIgnoreCase)
}

function Test-GtaViDownloadUri {
    param([Parameter(Mandatory)][uri]$Uri)
    $hosts = @('github.com','objects.githubusercontent.com','release-assets.githubusercontent.com')
    return $Uri.IsAbsoluteUri -and $Uri.Scheme -eq 'https' -and $Uri.Port -eq 443 -and
        [string]::IsNullOrEmpty($Uri.UserInfo) -and [string]::IsNullOrEmpty($Uri.Fragment) -and
        $hosts -contains $Uri.DnsSafeHost.ToLowerInvariant()
}

function Copy-GtaViPinnedFile {
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination,
        [Parameter(Mandatory)][string]$ExpectedSha256,
        [long]$ExpectedSize = 0,
        [long]$MaximumSize = 268435456
    )
    if (Test-Path -LiteralPath $Destination) { throw 'Package staging destination already exists.' }
    if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) {
        throw 'The bundled release is incomplete. Restore both the archive and its checksum file from a trusted copy of this repository.'
    }
    $length = (Get-Item -LiteralPath $Source).Length
    if ($length -gt $MaximumSize -or ($ExpectedSize -gt 0 -and $length -ne $ExpectedSize)) {
        throw 'A bundled file differs from the pinned release size. Nothing will be installed.'
    }
    if (-not (Test-GtaViChecksum $Source $ExpectedSha256)) {
        throw 'A bundled file failed SHA-256 verification. Nothing will be installed.'
    }
    [IO.File]::Copy((Get-GtaViFullPath $Source), (Get-GtaViFullPath $Destination), $false)
    if (-not (Test-GtaViChecksum $Destination $ExpectedSha256)) {
        throw 'A bundled file changed while being copied. Nothing will be installed.'
    }
}

function Get-GtaViReleaseFiles {
    param(
        [Parameter(Mandatory)][string]$RepositoryRoot,
        [Parameter(Mandatory)]$Manifest,
        [Parameter(Mandatory)][string]$PackagePath,
        [Parameter(Mandatory)][string]$ChecksumsPath
    )
    $bundledPackage = Join-Path $RepositoryRoot $Manifest.archive.bundledPath
    $bundledChecksums = Join-Path $RepositoryRoot $Manifest.checksums.bundledPath
    if ((Test-Path -LiteralPath $bundledPackage) -or (Test-Path -LiteralPath $bundledChecksums)) {
        Write-Host "Using bundled VODKA $($Manifest.version); checking both pinned fingerprints..."
        Copy-GtaViPinnedFile -Source $bundledChecksums -Destination $ChecksumsPath -ExpectedSha256 $Manifest.checksums.sha256 -MaximumSize 65536
        Copy-GtaViPinnedFile -Source $bundledPackage -Destination $PackagePath -ExpectedSha256 $Manifest.archive.sha256 -ExpectedSize $Manifest.archive.sizeBytes
    }
    else {
        Write-Host "Bundled files are absent. Downloading VODKA $($Manifest.version) from its upstream GitHub release..."
        Receive-GtaViPinnedFile -Uri $Manifest.checksums.url -Destination $ChecksumsPath -ExpectedSha256 $Manifest.checksums.sha256 -MaximumSize 65536
        Receive-GtaViPinnedFile -Uri $Manifest.archive.url -Destination $PackagePath -ExpectedSha256 $Manifest.archive.sha256 -ExpectedSize $Manifest.archive.sizeBytes
    }
    $publishedMatch = @((Get-Content -LiteralPath $ChecksumsPath) | Where-Object {
        $_ -match '^([a-fA-F0-9]{64})\s+\*?vodka-win64\.zip\s*$' -and
        $Matches[1].Equals($Manifest.archive.sha256, [StringComparison]::OrdinalIgnoreCase)
    })
    if ($publishedMatch.Count -ne 1) { throw 'Published checksums do not match the pinned Windows archive.' }
}

function Receive-GtaViPinnedFile {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][uri]$Uri,
        [Parameter(Mandatory)][string]$Destination,
        [Parameter(Mandatory)][string]$ExpectedSha256,
        [long]$ExpectedSize = 0,
        [long]$MaximumSize = 268435456
    )
    if (Test-Path -LiteralPath $Destination) { throw 'Download destination already exists.' }
    if (-not (Test-GtaViDownloadUri $Uri)) { throw 'Download URL is outside the approved HTTPS hosts.' }
    Add-Type -AssemblyName System.Net.Http
    $previousTls = [Net.ServicePointManager]::SecurityProtocol
    $handler = $null; $client = $null; $response = $null; $source = $null; $target = $null; $cancellation = $null
    try {
        [Net.ServicePointManager]::SecurityProtocol = $previousTls -bor [Net.SecurityProtocolType]::Tls12
        $handler = New-Object Net.Http.HttpClientHandler
        $handler.AllowAutoRedirect = $false
        $handler.UseCookies = $false
        $client = New-Object Net.Http.HttpClient($handler)
        $client.Timeout = [TimeSpan]::FromMinutes(10)
        $client.DefaultRequestHeaders.UserAgent.ParseAdd('GTA-VI-Setup/1.0')
        $cancellation = New-Object Threading.CancellationTokenSource
        $cancellation.CancelAfter([TimeSpan]::FromMinutes(10))
        $next = $Uri
        for ($hop = 0; $hop -le 5; $hop++) {
            if (-not (Test-GtaViDownloadUri $next)) { throw 'Refusing an unapproved download redirect.' }
            $response = $client.GetAsync($next, [Net.Http.HttpCompletionOption]::ResponseHeadersRead, $cancellation.Token).GetAwaiter().GetResult()
            $status = [int]$response.StatusCode
            if ($status -ge 300 -and $status -lt 400) {
                if ($hop -eq 5 -or -not $response.Headers.Location) { throw 'Invalid or excessive download redirects.' }
                $next = New-Object Uri($next, $response.Headers.Location)
                $response.Dispose(); $response = $null
                continue
            }
            break
        }
        if (-not $response -or [int]$response.StatusCode -ne 200) { throw 'The upstream download did not return HTTP 200. Try again later.' }
        $reported = $response.Content.Headers.ContentLength
        if ($null -ne $reported -and ([long]$reported -gt $MaximumSize -or
            ($ExpectedSize -gt 0 -and [long]$reported -ne $ExpectedSize))) { throw 'Download size differs from the pinned release.' }
        $source = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
        $target = [IO.File]::Open($Destination, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
        $buffer = New-Object byte[] 65536
        [long]$total = 0
        while (($count = $source.ReadAsync($buffer, 0, $buffer.Length, $cancellation.Token).GetAwaiter().GetResult()) -gt 0) {
            $total += $count
            if ($total -gt $MaximumSize -or ($ExpectedSize -gt 0 -and $total -gt $ExpectedSize)) { throw 'Download exceeded the expected size.' }
            $target.Write($buffer, 0, $count)
        }
        $target.Dispose(); $target = $null
        if ($ExpectedSize -gt 0 -and $total -ne $ExpectedSize) { throw 'The downloaded file is incomplete.' }
        if (-not (Test-GtaViChecksum $Destination $ExpectedSha256)) { throw 'SHA-256 verification failed. Nothing will be installed.' }
    }
    finally {
        if ($target) { $target.Dispose() }
        if ($source) { $source.Dispose() }
        if ($response) { $response.Dispose() }
        if ($client) { $client.Dispose() } elseif ($handler) { $handler.Dispose() }
        if ($cancellation) { $cancellation.Dispose() }
        [Net.ServicePointManager]::SecurityProtocol = $previousTls
    }
}

function Test-GtaViArchivePath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowEmptyString()][string]$EntryName)
    if ([string]::IsNullOrWhiteSpace($EntryName) -or $EntryName -match '[\x00-\x1f\x7f:]' -or
        $EntryName.StartsWith('/') -or $EntryName.StartsWith('\')) { return $false }
    $normalized = $EntryName.Replace('\','/').TrimEnd('/')
    if (-not $normalized -or $normalized.Length -gt 240) { return $false }
    foreach ($part in $normalized.Split('/')) {
        if (-not $part -or $part -eq '.' -or $part -eq '..' -or $part -match '[<>"|?*]' -or
            $part.EndsWith('.') -or $part.EndsWith(' ') -or
            $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)') { return $false }
    }
    return $true
}

function Get-GtaViArchiveEntries {
    param([Parameter(Mandatory)]$Archive)
    if ($Archive.Entries.Count -gt 10000) { throw 'Archive contains too many entries.' }
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    [long]$total = 0
    foreach ($entry in $Archive.Entries) {
        if (-not (Test-GtaViArchivePath $entry.FullName)) { throw 'Archive contains an unsafe path.' }
        $normalized = $entry.FullName.Replace('\','/').TrimEnd('/')
        if (-not $seen.Add($normalized)) { throw 'Archive contains duplicate or case-colliding paths.' }
        $unixType = (($entry.ExternalAttributes -shr 16) -band 0xF000)
        if ($unixType -eq 0xA000 -or ($entry.ExternalAttributes -band 0x400) -ne 0) { throw 'Archive symbolic links and reparse points are not allowed.' }
        $total += $entry.Length
        if ($entry.Length -gt 536870912 -or $total -gt 1073741824) { throw 'Archive exceeds the extraction size limit.' }
    }
    return $Archive.Entries
}

function Expand-GtaViArchive {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$ArchivePath, [Parameter(Mandatory)][string]$Destination)
    if (Test-Path -LiteralPath $Destination) { throw 'Archive extraction requires a new destination folder.' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead((Get-GtaViFullPath $ArchivePath))
    try {
        $entries = @(Get-GtaViArchiveEntries $archive)
        $root = Get-GtaViFullPath $Destination
        [void][IO.Directory]::CreateDirectory($root)
        foreach ($entry in $entries) {
            $relative = $entry.FullName.Replace('\','/').Replace('/',[IO.Path]::DirectorySeparatorChar)
            $target = [IO.Path]::GetFullPath((Join-Path $root $relative))
            if (-not (Test-GtaViPathWithin $target $root)) { throw 'Archive path escapes the extraction folder.' }
            if ($entry.FullName.EndsWith('/') -or $entry.FullName.EndsWith('\')) {
                [void][IO.Directory]::CreateDirectory($target)
            } else {
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $false)
            }
        }
    }
    finally { $archive.Dispose() }
}

function Assert-GtaViInstallation {
    param([Parameter(Mandatory)][string]$InstallRoot, [Parameter(Mandatory)]$Manifest)
    $archivePath = Join-Path $InstallRoot '.gta-vi-upstream.zip'
    if (-not (Test-GtaViChecksum $archivePath $Manifest.archive.sha256)) {
        throw 'The installed runtime has no matching pinned package. Run Install with a new folder path that does not already exist.'
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($archivePath)
    try {
        foreach ($entry in @(Get-GtaViArchiveEntries $archive)) {
            if ($entry.FullName.EndsWith('/') -or $entry.FullName.EndsWith('\')) { continue }
            $path = Join-Path $InstallRoot ($entry.FullName.Replace('\','/'))
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "A packaged VODKA file is missing: $($entry.FullName)" }
            $stream = $entry.Open(); $hasher = [Security.Cryptography.SHA256]::Create()
            try { $expected = [BitConverter]::ToString($hasher.ComputeHash($stream)).Replace('-','') }
            finally { $stream.Dispose(); $hasher.Dispose() }
            if (-not (Test-GtaViChecksum $path $expected)) {
                throw "A packaged VODKA file changed: $($entry.FullName). This setup stays pinned; use a clean installation or a reviewed manifest update."
            }
        }
    }
    finally { $archive.Dispose() }
    foreach ($relative in @('vodka.exe','vodka-launcher.exe','scripts/get-runtimes.ps1')) {
        if (-not (Test-Path -LiteralPath (Join-Path $InstallRoot $relative) -PathType Leaf)) {
            throw "The upstream archive does not have the expected layout: $relative"
        }
    }
}

function Install-GtaViRuntime {
    param([string]$InstallRoot, $Manifest, [Parameter(Mandatory)][string]$RepositoryRoot)
    if (Test-Path -LiteralPath $InstallRoot) {
        Assert-GtaViInstallation $InstallRoot $Manifest
        Write-Host "Pinned VODKA $($Manifest.version) is already installed and matches its package."
        return
    }
    $parent = [IO.Path]::GetDirectoryName((Get-GtaViFullPath $InstallRoot))
    [void][IO.Directory]::CreateDirectory($parent)
    $work = Join-Path $parent ('.gta-vi-stage-' + [Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($work)
    try {
        $package = Join-Path $work 'package.zip'
        $sums = Join-Path $work 'SHA256SUMS.txt'
        Get-GtaViReleaseFiles -RepositoryRoot $RepositoryRoot -Manifest $Manifest -PackagePath $package -ChecksumsPath $sums
        $expanded = Join-Path $work 'expanded'
        Expand-GtaViArchive -ArchivePath $package -Destination $expanded
        Move-Item -LiteralPath $package -Destination (Join-Path $expanded '.gta-vi-upstream.zip')
        Copy-Item -LiteralPath $sums -Destination (Join-Path $expanded '.gta-vi-upstream-checksums.txt')
        Assert-GtaViInstallation $expanded $Manifest
        [IO.Directory]::Move($expanded, $InstallRoot)
        Write-Host "Installed VODKA $($Manifest.version). No game was launched."
    }
    finally {
        if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
    }
}

function Test-GtaViGame {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$GamePath, [Parameter(Mandatory)][string]$RepositoryRoot)
    $path = Get-GtaViFullPath $GamePath
    Assert-GtaViSeparatedPaths -GamePath $path -RepositoryRoot $RepositoryRoot
    $checks = @()
    foreach ($relative in @('game_scarlett_master.exe','appdata0.rpf','data/ttdb/graphics/ttdb_graphics.ttpf')) {
        $present = Test-Path -LiteralPath (Join-Path $path $relative) -PathType Leaf
        $checks += [pscustomobject]@{ Name = $relative; Passed = [bool]$present; Detail = $(if ($present) { 'Present' } else { 'Missing' }) }
    }
    $exe = Join-Path $path 'game_scarlett_master.exe'
    $fingerprint = $null
    if (Test-Path -LiteralPath $exe -PathType Leaf) {
        $stream = [IO.File]::OpenRead($exe)
        try { $header = New-Object byte[] 64; $read = $stream.Read($header,0,64) }
        finally { $stream.Dispose() }
        $basic = $read -eq 64 -and $header[0] -eq 0x4D -and $header[1] -eq 0x5A
        $checks += [pscustomobject]@{ Name = 'Basic executable header'; Passed = [bool]$basic; Detail = $(if ($basic) { 'MZ header present; identity is unverified' } else { 'Missing or invalid basic header' }) }
        $fingerprint = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
    }
    return [pscustomobject]@{
        Ready = @($checks | Where-Object { -not $_.Passed }).Count -eq 0
        Checks = $checks
        ExecutableSha256 = $fingerprint
        Note = 'These are basic presence checks, not a complete game validation, antivirus scan, publisher authentication or compatibility guarantee.'
    }
}

function Get-GtaViLaunchPlan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$GamePath,
        [Parameter(Mandatory)][string]$InstallRoot,
        [ValidateSet('1920x1080','2560x1440','3840x2160')][string]$Resolution = '2560x1440',
        [ValidateRange(30,240)][int]$FrameRate = 60,
        [ValidateSet('series-s','series-x')][string]$Console = 'series-s'
    )
    $install = Get-GtaViFullPath $InstallRoot
    $game = Get-GtaViFullPath $GamePath
    return [pscustomobject]@{
        Executable = Join-Path $install 'vodka.exe'
        Arguments = @('run', (Join-Path $game 'game_scarlett_master.exe'), '--execute', '--console', $Console)
        WorkingDirectory = $install
        Environment = [ordered]@{
            LARP_DLSS_PATH = Join-Path $install 'dlss'
            LARP_STREAMLINE_DIR = Join-Path $install 'streamline'
            LARP_RESOLUTION = $Resolution
            LARP_FRAME_RATE = [string]$FrameRate
            LARP_NO_MODS = '1'
        }
    }
}

function Get-GtaViConfiguration {
    param([string]$GamePath, [string]$InstallRoot, [string]$Resolution, [int]$FrameRate, [string]$Console, $Manifest)
    $state = Join-Path (Get-GtaViStateRoot) 'settings.json'
    $saved = @{}
    if (Test-Path -LiteralPath $state -PathType Leaf) {
        try {
            $data = Get-Content -LiteralPath $state -Raw | ConvertFrom-Json
            if ($data.schemaVersion -ne 1) { throw 'Unsupported settings schema.' }
            foreach ($key in @('gamePath','installRoot','resolution','frameRate','console')) {
                if ($data.PSObject.Properties.Name -contains $key) { $saved[$key] = $data.$key }
            }
        }
        catch { throw 'Local settings could not be read. Inspect settings.json in the local GTA-VI-Setup application-data folder.' }
    }
    if (-not $GamePath -and $saved.ContainsKey('gamePath')) { $GamePath = [string]$saved.gamePath }
    if (-not $InstallRoot) {
        if ($saved.ContainsKey('installRoot')) { $InstallRoot = [string]$saved.installRoot }
        else { $InstallRoot = Join-Path (Get-GtaViStateRoot) ('versions/' + $Manifest.version) }
    }
    if (-not $Resolution) { $Resolution = $(if ($saved.ContainsKey('resolution')) { [string]$saved.resolution } else { '2560x1440' }) }
    if (-not $FrameRate) { $FrameRate = $(if ($saved.ContainsKey('frameRate')) { [int]$saved.frameRate } else { 60 }) }
    if (-not $Console) { $Console = $(if ($saved.ContainsKey('console')) { [string]$saved.console } else { 'series-s' }) }
    if ($Resolution -notin @('1920x1080','2560x1440','3840x2160') -or $FrameRate -lt 30 -or $FrameRate -gt 240 -or $Console -notin @('series-s','series-x')) {
        throw 'Saved display settings are invalid. Configure a supported resolution, frame cap and console profile.'
    }
    return [pscustomobject]@{
        schemaVersion = 1
        gamePath = $(if ($GamePath) { Get-GtaViFullPath $GamePath } else { $null })
        installRoot = Get-GtaViFullPath $InstallRoot
        resolution = $Resolution
        frameRate = $FrameRate
        console = $Console
    }
}

function Save-GtaViConfiguration {
    param($Configuration)
    $root = Get-GtaViStateRoot
    Assert-GtaViNoReparsePath $root
    [void][IO.Directory]::CreateDirectory($root)
    $path = Join-Path $root 'settings.json'
    Assert-GtaViNoReparsePath $path
    $temporary = Join-Path $root ('.settings-' + [Guid]::NewGuid().ToString('N') + '.json')
    try {
        $Configuration | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $temporary -Encoding UTF8
        if (Test-Path -LiteralPath $path) { [IO.File]::Replace($temporary,$path,[NullString]::Value) }
        else { [IO.File]::Move($temporary,$path) }
    }
    finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force } }
}

function Invoke-GtaViRuntimes {
    param([string]$InstallRoot, $Manifest)
    Assert-GtaViInstallation $InstallRoot $Manifest
    Push-Location -LiteralPath $InstallRoot
    try {
        Write-Host 'Running the pinned upstream dependency installer for D3D12, DLSS, Streamline and SDL3.'
        & (Join-Path $InstallRoot 'scripts/get-runtimes.ps1') -Components D3D12,DLSS,Streamline,SDL3
    }
    catch {
        throw ('Dependency setup stopped: ' + $_.Exception.Message + ' If Windows blocks scripts, use the upstream VODKA launcher System > Runtimes. This toolkit does not change execution policy.')
    }
    finally { Pop-Location }
}

function Invoke-GtaViProcess {
    param($Plan)
    $previous = @{}
    $locationPushed = $false
    try {
        foreach ($key in $Plan.Environment.Keys) {
            $previous[$key] = [Environment]::GetEnvironmentVariable($key,'Process')
            [Environment]::SetEnvironmentVariable($key,[string]$Plan.Environment[$key],'Process')
        }
        Push-Location -LiteralPath $Plan.WorkingDirectory
        $locationPushed = $true
        $nativeArguments = @($Plan.Arguments)
        & $Plan.Executable @nativeArguments
        if ($LASTEXITCODE -ne 0) { throw "VODKA exited with code $LASTEXITCODE. Keep the console error text for troubleshooting." }
    }
    finally {
        if ($locationPushed) { Pop-Location }
        foreach ($key in $previous.Keys) {
            if ($null -eq $previous[$key]) { [Environment]::SetEnvironmentVariable($key,[NullString]::Value,'Process') }
            else { [Environment]::SetEnvironmentVariable($key,$previous[$key],'Process') }
        }
    }
}

function Assert-GtaViNoReparsePath {
    param([Parameter(Mandatory)][string]$Path)
    $current = Get-GtaViFullPath $Path
    while ($current) {
        if (Test-Path -LiteralPath $current) {
            $item = Get-Item -LiteralPath $current -Force
            if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                throw 'Choose a normal local folder without symbolic links or junctions.'
            }
        }
        $next = [IO.Path]::GetDirectoryName($current.TrimEnd([IO.Path]::DirectorySeparatorChar))
        if ($next -eq $current) { break }
        $current = $next
    }
}

function Get-GtaViDownloaderManifest {
    param([Parameter(Mandatory)][string]$RepositoryRoot)
    $manifest = Get-Content -LiteralPath (Join-Path $RepositoryRoot 'config/downloader.json') -Raw | ConvertFrom-Json
    if ($manifest.schemaVersion -ne 1 -or $manifest.project -cne 'aria2/aria2' -or $manifest.version -notmatch '^\d+\.\d+\.\d+$') {
        throw 'Invalid downloader manifest.'
    }
    $folder = 'aria2-' + $manifest.version + '-win-64bit-build1'
    $expectedUrl = 'https://github.com/aria2/aria2/releases/download/release-' + $manifest.version + '/' + $folder + '.zip'
    if ($manifest.archive.url -cne $expectedUrl -or $manifest.executable.relativePath -cne ($folder + '/aria2c.exe') -or
        $manifest.archive.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or $manifest.executable.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or
        [long]$manifest.archive.sizeBytes -le 0 -or [long]$manifest.archive.sizeBytes -gt 16777216 -or
        [long]$manifest.executable.sizeBytes -le 0 -or [long]$manifest.executable.sizeBytes -gt 67108864) {
        throw 'Downloader URL, layout, fingerprints or sizes are invalid.'
    }
    return $manifest
}

function Assert-GtaViDownloader {
    param([Parameter(Mandatory)][string]$InstallRoot, [Parameter(Mandatory)]$Manifest)
    Assert-GtaViNoReparsePath $InstallRoot
    $package = Join-Path $InstallRoot '.gta-vi-downloader.zip'
    $executable = Join-Path $InstallRoot $Manifest.executable.relativePath
    Assert-GtaViNoReparsePath $package
    Assert-GtaViNoReparsePath $executable
    if (-not (Test-GtaViChecksum $package $Manifest.archive.sha256) -or
        -not (Test-GtaViChecksum $executable $Manifest.executable.sha256)) {
        throw 'The downloader files do not match the selected package. Keep existing game data and inspect the downloader installation.'
    }
    if ((Get-Item -LiteralPath $package -Force).Length -ne [long]$Manifest.archive.sizeBytes -or
        (Get-Item -LiteralPath $executable -Force).Length -ne [long]$Manifest.executable.sizeBytes) {
        throw 'The downloader package is incomplete.'
    }
    return $executable
}

function Install-GtaViDownloader {
    param([Parameter(Mandatory)][string]$RepositoryRoot)
    $manifest = Get-GtaViDownloaderManifest $RepositoryRoot
    $root = Join-Path (Get-GtaViStateRoot) ('downloaders/aria2-' + $manifest.version)
    Assert-GtaViNoReparsePath $root
    if (Test-Path -LiteralPath $root) { return Assert-GtaViDownloader $root $manifest }
    $parent = [IO.Path]::GetDirectoryName($root)
    [void][IO.Directory]::CreateDirectory($parent)
    $work = Join-Path $parent ('.aria2-stage-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($work)
    try {
        $package = Join-Path $work 'package.zip'
        Write-Host 'Preparing the portable downloader (approximately 2.5 MB)...'
        Receive-GtaViPinnedFile -Uri $manifest.archive.url -Destination $package -ExpectedSha256 $manifest.archive.sha256 -ExpectedSize $manifest.archive.sizeBytes -MaximumSize 16777216
        $expanded = Join-Path $work 'expanded'
        Expand-GtaViArchive -ArchivePath $package -Destination $expanded
        [IO.File]::Move($package, (Join-Path $expanded '.gta-vi-downloader.zip'))
        [void](Assert-GtaViDownloader $expanded $manifest)
        [IO.Directory]::Move($expanded, $root)
    }
    finally {
        if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
    }
    return Assert-GtaViDownloader $root $manifest
}

function Get-GtaViInputManifest {
    param([Parameter(Mandatory)][string]$RepositoryRoot)
    $manifest = Get-Content -LiteralPath (Join-Path $RepositoryRoot 'config/game-inputs.json') -Raw | ConvertFrom-Json
    if ($manifest.schemaVersion -ne 1 -or [long]$manifest.downloadBytes -le 0 -or [long]$manifest.downloadBytes -gt 1099511627776 -or
        [int]$manifest.fileCount -le 0 -or [int]$manifest.fileCount -gt 10000 -or
        $manifest.torrent.relativePath -cne 'inputs/game-data.torrent' -or
        $manifest.executable.relativePath -cne 'inputs/game_scarlett_master.exe') { throw 'Invalid input manifest.' }
    foreach ($entry in @($manifest.torrent, $manifest.executable)) {
        if ($entry.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or [long]$entry.sizeBytes -le 0 -or [long]$entry.sizeBytes -gt 268435456) {
            throw 'Invalid input fingerprint or size.'
        }
    }
    return $manifest
}

function Assert-GtaViInput {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)]$Entry, [Parameter(Mandatory)][string]$Label)
    Assert-GtaViNoReparsePath $Path
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "$Label is missing. Extract the full GTA_VI_Windows_Setup.zip release, or supply the original input file using its documented path option."
    }
    if ((Get-Item -LiteralPath $Path).Length -ne [long]$Entry.sizeBytes -or -not (Test-GtaViChecksum $Path $Entry.sha256)) {
        throw "$Label differs from the recorded package. Setup stopped before executing it."
    }
}

function Copy-GtaViGameExecutable {
    param([string]$Source, [string]$GamePath, $Entry)
    Assert-GtaViInput -Path $Source -Entry $Entry -Label 'Game executable'
    $destination = Join-Path $GamePath 'game_scarlett_master.exe'
    Assert-GtaViNoReparsePath $destination
    if (Test-Path -LiteralPath $destination) {
        if (-not (Test-GtaViChecksum $destination $Entry.sha256)) { throw 'A different game executable already exists in the destination. It has been left untouched.' }
        return
    }
    [IO.File]::Copy((Get-GtaViFullPath $Source), $destination, $false)
    Assert-GtaViInput -Path $destination -Entry $Entry -Label 'Copied game executable'
}

function Get-GtaViPendingDownload {
    param($Inputs)
    $path = Join-Path (Get-GtaViStateRoot) 'pending-download.json'
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    Assert-GtaViNoReparsePath $path
    $pending = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    if ($pending.schemaVersion -ne 1 -or $pending.torrentSha256 -cne $Inputs.torrent.sha256 -or
        [string]::IsNullOrWhiteSpace($pending.downloadRoot) -or [string]::IsNullOrWhiteSpace($pending.torrentPath) -or
        [string]::IsNullOrWhiteSpace($pending.executablePath)) { throw 'The pending download settings are invalid. Inspect pending-download.json in the local GTA-VI-Setup folder.' }
    return $pending
}

function Save-GtaViPendingDownload {
    param([string]$DownloadRoot, [string]$TorrentPath, [string]$ExecutablePath, [string]$TorrentSha256)
    $root = Get-GtaViStateRoot
    Assert-GtaViNoReparsePath $root
    [void][IO.Directory]::CreateDirectory($root)
    $path = Join-Path $root 'pending-download.json'
    Assert-GtaViNoReparsePath $path
    $temporary = Join-Path $root ('.pending-' + [guid]::NewGuid().ToString('N') + '.json')
    try {
        [pscustomobject]@{ schemaVersion=1; downloadRoot=(Get-GtaViFullPath $DownloadRoot); torrentPath=(Get-GtaViFullPath $TorrentPath); executablePath=(Get-GtaViFullPath $ExecutablePath); torrentSha256=$TorrentSha256 } |
            ConvertTo-Json | Set-Content -LiteralPath $temporary -Encoding UTF8
        if (Test-Path -LiteralPath $path) { [IO.File]::Replace($temporary,$path,[NullString]::Value) }
        else { [IO.File]::Move($temporary,$path) }
    }
    finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force } }
}

function Invoke-GtaViAutomaticStart {
    param([string]$RepositoryRoot, $Manifest, $Configuration, [string]$TorrentPath, [string]$ExecutablePath, [string]$DownloadRoot, [switch]$GamePathExplicit, [switch]$DryRun)
    $inputs = Get-GtaViInputManifest $RepositoryRoot
    $downloadRequested = -not [string]::IsNullOrWhiteSpace($DownloadRoot)
    $pending = $null
    if (-not $GamePathExplicit) { $pending = Get-GtaViPendingDownload -Inputs $inputs }
    if ($pending) {
        if (-not $DownloadRoot) { $DownloadRoot = [string]$pending.downloadRoot }
        if (-not $TorrentPath) { $TorrentPath = [string]$pending.torrentPath }
        if (-not $ExecutablePath) { $ExecutablePath = [string]$pending.executablePath }
        $downloadRequested = $true
    }
    if (-not $TorrentPath) { $TorrentPath = Join-Path $RepositoryRoot $inputs.torrent.relativePath }
    if (-not $ExecutablePath) { $ExecutablePath = Join-Path $RepositoryRoot $inputs.executable.relativePath }
    if (-not $DownloadRoot) {
        $DownloadRoot = Join-Path ([IO.Path]::GetDirectoryName((Get-GtaViFullPath $RepositoryRoot).TrimEnd([IO.Path]::DirectorySeparatorChar))) 'GTA-VI-Game'
    }
    $DownloadRoot = Get-GtaViFullPath $DownloadRoot
    Assert-GtaViSeparatedPaths -GamePath $DownloadRoot -InstallRoot $Configuration.installRoot -RepositoryRoot $RepositoryRoot
    if ($DryRun) {
        [pscustomobject]@{
            Action = 'Start'; DryRun = $true; GamePath = $Configuration.gamePath; DownloadRoot = $DownloadRoot
            TorrentPath = Get-GtaViFullPath $TorrentPath; ExecutablePath = Get-GtaViFullPath $ExecutablePath
            DownloadBytes = [long]$inputs.downloadBytes; UpstreamVersion = $Manifest.version
            Stages = @('Use an existing complete configured game folder, or verify supplied inputs and download the data','Prepare VODKA and missing runtimes','Save configuration','Launch')
            Effects = 'Plan only: no downloads, file writes, dependency execution or game launch.'
        } | ConvertTo-Json -Depth 6
        return
    }
    Assert-GtaViWindows
    Write-Host "`nGTA VI | Automatic Setup`n"
    $ready = $false
    if ($Configuration.gamePath -and -not $downloadRequested) {
        $existing = Test-GtaViGame -GamePath $Configuration.gamePath -RepositoryRoot $RepositoryRoot
        $ready = $existing.Ready
        if (-not $ready) {
            $managedParent = [IO.Path]::GetDirectoryName($Configuration.gamePath)
            if (Test-Path -LiteralPath (Join-Path $managedParent '.gta-vi-download.json') -PathType Leaf) {
                $DownloadRoot = $managedParent
                $snapshot = Join-Path $managedParent '.gta-vi-source.torrent'
                if (-not (Test-Path -LiteralPath $TorrentPath -PathType Leaf) -and (Test-Path -LiteralPath $snapshot -PathType Leaf)) { $TorrentPath = $snapshot }
                $savedExecutable = Join-Path $Configuration.gamePath 'game_scarlett_master.exe'
                if (-not (Test-Path -LiteralPath $ExecutablePath -PathType Leaf) -and (Test-Path -LiteralPath $savedExecutable -PathType Leaf)) { $ExecutablePath = $savedExecutable }
            }
            else { throw 'The selected game folder is incomplete. Use Start with -DownloadRoot pointing to a managed download workspace, or select a complete folder with -GamePath.' }
        }
    }
    if (-not $ready) {
        Assert-GtaViInput -Path $TorrentPath -Entry $inputs.torrent -Label 'Game download descriptor'
        Assert-GtaViInput -Path $ExecutablePath -Entry $inputs.executable -Label 'Game executable'
        Import-Module (Join-Path $RepositoryRoot 'scripts/GtaViDownload.psm1') -Force -ErrorAction Stop
        $torrent = Get-GtaViTorrentInfo -Path $TorrentPath
        if ($torrent.TotalBytes -ne [long]$inputs.downloadBytes -or @($torrent.Files).Count -ne [int]$inputs.fileCount) {
            throw 'The download descriptor does not match the expected data inventory.'
        }
        Write-Host ('[1/4] Downloading {0:N2} GB. Destination: {1}' -f ($torrent.TotalBytes / 1000000000.0), $DownloadRoot)
        Write-Host 'The console shows live speed and remaining time. Press Ctrl+C once to stop, then run this CMD again to resume.'
        Write-Host 'At a sustained 100 Mbps, the data transfer alone takes approximately 5 hours; available peers determine actual speed.'
        Save-GtaViPendingDownload -DownloadRoot $DownloadRoot -TorrentPath $TorrentPath -ExecutablePath $ExecutablePath -TorrentSha256 $inputs.torrent.sha256
        $downloader = Install-GtaViDownloader -RepositoryRoot $RepositoryRoot
        $Configuration.gamePath = Invoke-GtaViDataDownload -RepositoryRoot $RepositoryRoot -TorrentPath $TorrentPath -DownloadRoot $DownloadRoot -DownloaderPath $downloader
        Copy-GtaViGameExecutable -Source $ExecutablePath -GamePath $Configuration.gamePath -Entry $inputs.executable
    }
    else { Write-Host '[1/4] Using the saved complete game folder.' }
    Assert-GtaViSeparatedPaths -GamePath $Configuration.gamePath -InstallRoot $Configuration.installRoot -RepositoryRoot $RepositoryRoot
    $result = Test-GtaViGame -GamePath $Configuration.gamePath -RepositoryRoot $RepositoryRoot
    if (-not $result.Ready) { Write-GtaViCheck $result; throw 'The completed folder did not pass the required file checks.' }
    Write-Host '[2/4] Preparing VODKA and required runtimes...'
    Install-GtaViRuntime $Configuration.installRoot $Manifest $RepositoryRoot
    $missing = @('D3D12/D3D12Core.dll','dlss/nvngx_dlss.dll','streamline/sl.interposer.dll','SDL3.dll') |
        Where-Object { -not (Test-Path -LiteralPath (Join-Path $Configuration.installRoot $_) -PathType Leaf) }
    if (@($missing).Count -gt 0) { Invoke-GtaViRuntimes $Configuration.installRoot $Manifest }
    Write-Host '[3/4] Saving the game folder and display settings...'
    Save-GtaViConfiguration $Configuration
    Write-Host ('Game folder: ' + $Configuration.gamePath)
    Write-Host ('Saved settings: ' + (Join-Path (Get-GtaViStateRoot) 'settings.json'))
    if (-not $ready) {
        $pendingPath = Join-Path (Get-GtaViStateRoot) 'pending-download.json'
        if (Test-Path -LiteralPath $pendingPath) {
            Assert-GtaViNoReparsePath $pendingPath
            Remove-Item -LiteralPath $pendingPath -Force
        }
    }
    Write-Host '[4/4] Launching...'
    Invoke-GtaViAction -Action Launch -RepositoryRoot $RepositoryRoot -GamePath $Configuration.gamePath -InstallRoot $Configuration.installRoot -Resolution $Configuration.resolution -FrameRate $Configuration.frameRate -Console $Configuration.console
}

function Write-GtaViCheck {
    param($Result)
    foreach ($item in $Result.Checks) {
        $label = $(if ($item.Passed) { 'PASS' } else { 'FAIL' })
        Write-Host "[$label] $($item.Name): $($item.Detail)"
    }
    if ($Result.ExecutableSha256) { Write-Host "EXE SHA-256 (identifier only): $($Result.ExecutableSha256)" }
    Write-Host $Result.Note
}

function Invoke-GtaViAction {
    [CmdletBinding()]
    param(
        [ValidateSet('Start','Menu','Check','Install','Runtimes','Configure','Launch','Launcher','Doctor','Setup')][string]$Action = 'Menu',
        [Parameter(Mandatory)][string]$RepositoryRoot,
        [string]$GamePath,
        [string]$InstallRoot,
        [string]$TorrentPath,
        [string]$ExecutablePath,
        [string]$DownloadRoot,
        [string]$Resolution,
        [int]$FrameRate,
        [string]$Console,
        [switch]$DryRun
    )
    $manifest = Get-GtaViManifest $RepositoryRoot
    $config = Get-GtaViConfiguration -GamePath $GamePath -InstallRoot $InstallRoot -Resolution $Resolution -FrameRate $FrameRate -Console $Console -Manifest $manifest
    Assert-GtaViSeparatedPaths -GamePath $config.gamePath -InstallRoot $config.installRoot -RepositoryRoot $RepositoryRoot
    if ($Action -eq 'Menu') {
        if ($DryRun) { [pscustomobject]@{ Action = 'Menu'; DryRun = $true; Effects = 'No menu, network, file writes or program launch.' }; return }
        Write-Host "`nGTA VI | Windows Setup`nSetup, configuration and launch.`n"
        Write-Host '0  Download, set up and launch automatically'
        Write-Host '1  Set up VODKA and dependencies'
        Write-Host '2  Check your game folder'
        Write-Host '3  Launch the game'
        Write-Host '4  Open the VODKA launcher'
        Write-Host '5  Configure paths and display settings'
        Write-Host '6  Show redacted diagnostics'
        Write-Host 'Q  Quit'
        $choice = Read-Host 'Choose an option'
        $choices = @{ '0'='Start'; '1'='Setup'; '2'='Check'; '3'='Launch'; '4'='Launcher'; '5'='Configure'; '6'='Doctor' }
        if ($choice -eq 'q') { return }
        if (-not $choices.ContainsKey($choice)) { throw 'Unknown menu option.' }
        $Action = $choices[$choice]
        if ($Action -eq 'Configure') {
            $answer = Read-Host "Game folder [$($config.gamePath)]"
            if (-not [string]::IsNullOrWhiteSpace($answer)) { $config.gamePath = Get-GtaViFullPath $answer }
            $answer = Read-Host "VODKA installation folder [$($config.installRoot)]"
            if (-not [string]::IsNullOrWhiteSpace($answer)) { $config.installRoot = Get-GtaViFullPath $answer }
            $answer = Read-Host "Resolution: 1920x1080, 2560x1440 or 3840x2160 [$($config.resolution)]"
            if (-not [string]::IsNullOrWhiteSpace($answer)) {
                if ($answer.Trim() -notin @('1920x1080','2560x1440','3840x2160')) { throw 'Choose one of the listed resolutions.' }
                $config.resolution = $answer.Trim()
            }
            $answer = Read-Host "Frame-rate cap from 30 to 240 [$($config.frameRate)]"
            if (-not [string]::IsNullOrWhiteSpace($answer)) {
                $number = 0
                if (-not [int]::TryParse($answer.Trim(),[ref]$number) -or $number -lt 30 -or $number -gt 240) { throw 'The frame-rate cap must be an integer from 30 to 240.' }
                $config.frameRate = $number
            }
            $answer = Read-Host "Console profile: series-s or series-x [$($config.console)]"
            if (-not [string]::IsNullOrWhiteSpace($answer)) {
                if ($answer.Trim() -notin @('series-s','series-x')) { throw 'Choose series-s or series-x.' }
                $config.console = $answer.Trim()
            }
        }
        if (-not $config.gamePath -and $Action -in @('Setup','Check','Launch','Configure')) {
            $config.gamePath = Get-GtaViFullPath (Read-Host 'Full path to your complete game folder')
        }
        Assert-GtaViSeparatedPaths -GamePath $config.gamePath -InstallRoot $config.installRoot -RepositoryRoot $RepositoryRoot
    }
    if ($Action -eq 'Start') {
        Invoke-GtaViAutomaticStart -RepositoryRoot $RepositoryRoot -Manifest $manifest -Configuration $config -TorrentPath $TorrentPath -ExecutablePath $ExecutablePath -DownloadRoot $DownloadRoot -GamePathExplicit:($PSBoundParameters.ContainsKey('GamePath')) -DryRun:$DryRun
        return
    }
    if ($DryRun) {
        $plan = $null
        if ($config.gamePath) { $plan = Get-GtaViLaunchPlan -GamePath $config.gamePath -InstallRoot $config.installRoot -Resolution $config.resolution -FrameRate $config.frameRate -Console $config.console }
        [pscustomobject]@{
            Action = $Action; DryRun = $true; UpstreamVersion = $manifest.version
            DownloadUrl = $manifest.archive.url; ArchiveSha256 = $manifest.archive.sha256
            BundledArchivePath = Join-Path $RepositoryRoot $manifest.archive.bundledPath
            BundledChecksumsPath = Join-Path $RepositoryRoot $manifest.checksums.bundledPath
            PackagePreference = 'Use the complete verified bundle when present; download the pinned upstream release only when both bundle files are absent.'
            Configuration = $config; LaunchPlan = $plan
            Effects = 'Plan only: no downloads, file writes, dependency execution or game launch.'
        } | ConvertTo-Json -Depth 8
        return
    }
    if ($Action -in @('Install','Runtimes','Configure','Launch','Launcher','Setup')) { Assert-GtaViWindows }
    if ($Action -in @('Check','Configure','Launch','Setup') -and -not $config.gamePath) {
        throw 'Provide -GamePath with the full game folder, or run the menu to configure it.'
    }
    switch ($Action) {
        'Check' {
            $result = Test-GtaViGame -GamePath $config.gamePath -RepositoryRoot $RepositoryRoot
            Write-GtaViCheck $result
            if (-not $result.Ready) { throw 'The basic game-folder checks failed.' }
        }
        'Install' { Install-GtaViRuntime $config.installRoot $manifest $RepositoryRoot }
        'Runtimes' { Invoke-GtaViRuntimes $config.installRoot $manifest }
        'Configure' {
            $result = Test-GtaViGame -GamePath $config.gamePath -RepositoryRoot $RepositoryRoot
            Write-GtaViCheck $result
            if (-not $result.Ready) { throw 'Configuration was not saved because basic game files are missing.' }
            Save-GtaViConfiguration $config
            Write-Host 'Saved game folder and display preferences.'
        }
        'Setup' {
            $result = Test-GtaViGame -GamePath $config.gamePath -RepositoryRoot $RepositoryRoot
            Write-GtaViCheck $result
            if (-not $result.Ready) { throw 'Supply the complete game folder before setup.' }
            Install-GtaViRuntime $config.installRoot $manifest $RepositoryRoot
            Invoke-GtaViRuntimes $config.installRoot $manifest
            Save-GtaViConfiguration $config
            Write-Host 'Setup finished. Run .\GTA-VI.ps1 -Action Launch when you are ready to start.'
        }
        'Launch' {
            $result = Test-GtaViGame -GamePath $config.gamePath -RepositoryRoot $RepositoryRoot
            if (-not $result.Ready) { Write-GtaViCheck $result; throw 'The game folder is incomplete.' }
            Assert-GtaViInstallation $config.installRoot $manifest
            foreach ($relative in @('D3D12/D3D12Core.dll','dlss/nvngx_dlss.dll','streamline/sl.interposer.dll','SDL3.dll')) {
                if (-not (Test-Path -LiteralPath (Join-Path $config.installRoot $relative) -PathType Leaf)) { throw "Missing dependency: $relative. Run the Runtimes action first." }
            }
            $plan = Get-GtaViLaunchPlan -GamePath $config.gamePath -InstallRoot $config.installRoot -Resolution $config.resolution -FrameRate $config.frameRate -Console $config.console
            Write-Host "Starting VODKA with $($config.resolution), a $($config.frameRate) FPS cap and $($config.console)."
            Invoke-GtaViProcess $plan
        }
        'Launcher' {
            Assert-GtaViInstallation $config.installRoot $manifest
            $plan = [pscustomobject]@{ Executable=(Join-Path $config.installRoot 'vodka-launcher.exe'); Arguments=@(); WorkingDirectory=$config.installRoot; Environment=@{} }
            Invoke-GtaViProcess $plan
        }
        'Doctor' {
            $gameCheck = $null
            if ($config.gamePath) { $gameCheck = Test-GtaViGame -GamePath $config.gamePath -RepositoryRoot $RepositoryRoot }
            $validInstall = $false
            try { Assert-GtaViInstallation $config.installRoot $manifest; $validInstall = $true } catch { }
            $diagnostic = [ordered]@{
                schemaVersion = 1; toolkit = 'GTA-VI-Setup'; upstreamVersion = $manifest.version
                os = [Environment]::OSVersion.VersionString; is64BitProcess = [Environment]::Is64BitProcess
                powerShellVersion = [string]$PSVersionTable.PSVersion
                configuredGameFolder = [bool]$config.gamePath; basicGameChecksPassed = $(if ($gameCheck) { $gameCheck.Ready } else { $null })
                gameChecks = $(if ($gameCheck) { $gameCheck.Checks } else { @() })
                pinnedPackageFilesMatch = $validInstall
                resolution = $config.resolution; frameRateCap = $config.frameRate; console = $config.console
                note = 'Contains no full paths, account names or game data. Review before sharing. No antivirus or gameplay verification was performed.'
            }
            $diagnostic | ConvertTo-Json -Depth 6
        }
    }
}

Export-ModuleMember -Function Get-GtaViManifest,Test-GtaViChecksum,Test-GtaViDownloadUri,Test-GtaViArchivePath,Expand-GtaViArchive,Test-GtaViGame,Get-GtaViLaunchPlan,Invoke-GtaViAction
