# SPDX-License-Identifier: MIT
# Copyright (c) 2026 PyroOurson
# Local torrent inspection and a managed aria2 download. No game execution.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-GtaViDownloadFullPath {
    param([Parameter(Mandatory)][string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { throw 'A filesystem path is required.' }
    $pathText = $Path.Trim().Trim('"')
    if ($pathText.StartsWith('\\?\') -or $pathText.StartsWith('\\.\')) {
        throw 'Device and extended-length paths are not supported by the download workflow.'
    }
    return [IO.Path]::GetFullPath($pathText)
}

function Test-GtaViDownloadPathWithin {
    param([string]$Path, [string]$Parent)
    $child = (Get-GtaViDownloadFullPath $Path).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    $root = (Get-GtaViDownloadFullPath $Parent).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    return $child.Equals($root, [StringComparison]::OrdinalIgnoreCase) -or
        $child.StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)
}

function Assert-GtaViDownloadNoReparse {
    param([Parameter(Mandatory)][string]$Path)
    $current = Get-GtaViDownloadFullPath $Path
    while ($current) {
        $item = $null
        try { $item = Get-Item -LiteralPath $current -Force -ErrorAction Stop }
        catch {
            if ($_.CategoryInfo.Category -ne [Management.Automation.ErrorCategory]::ObjectNotFound) { throw }
        }
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'A download path or one of its ancestors is a symbolic link, junction or other reparse point. Choose an ordinary local folder.'
        }
        $parent = [IO.Path]::GetDirectoryName($current.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar))
        if (-not $parent -or $parent.Equals($current, [StringComparison]::OrdinalIgnoreCase)) { break }
        $current = $parent
    }
}

function Compare-GtaViBencodeBytes {
    param([byte[]]$Left, [byte[]]$Right)
    $count = [Math]::Min($Left.Length, $Right.Length)
    for ($index = 0; $index -lt $count; $index++) {
        if ($Left[$index] -lt $Right[$index]) { return -1 }
        if ($Left[$index] -gt $Right[$index]) { return 1 }
    }
    return $Left.Length.CompareTo($Right.Length)
}

function Read-GtaViBencodeValue {
    param([Parameter(Mandatory)]$State, [int]$Depth = 0)
    if ($Depth -gt 64 -or $State.Items -ge 100000 -or $State.Position -ge $State.Data.Length) {
        throw 'Torrent metadata is truncated or exceeds the nesting or entry limit.'
    }
    $State.Items++
    $token = $State.Data[$State.Position]
    if ($token -eq 105) {
        $State.Position++
        $start = $State.Position
        while ($State.Position -lt $State.Data.Length -and $State.Data[$State.Position] -ne 101) {
            if ($State.Position - $start -ge 20) { throw 'Torrent integer exceeds the supported range.' }
            $State.Position++
        }
        if ($State.Position -ge $State.Data.Length) { throw 'Torrent contains an unterminated integer.' }
        $text = [Text.Encoding]::ASCII.GetString($State.Data, $start, $State.Position - $start)
        $State.Position++
        [long]$number = 0
        if ($text -notmatch '^(0|-?[1-9][0-9]*)$' -or
            -not [long]::TryParse($text, [Globalization.NumberStyles]::AllowLeadingSign, [Globalization.CultureInfo]::InvariantCulture, [ref]$number)) {
            throw 'Torrent contains an invalid or overflowing integer.'
        }
        return $number
    }
    if ($token -eq 108 -or $token -eq 100) {
        $dictionary = $token -eq 100
        $State.Position++
        $values = New-Object 'Collections.Generic.List[object]'
        $fields = New-Object 'Collections.Generic.Dictionary[string,object]' ([StringComparer]::Ordinal)
        $previousKey = $null
        while ($State.Position -lt $State.Data.Length -and $State.Data[$State.Position] -ne 101) {
            if ($dictionary) {
                $key = Read-GtaViBencodeValue $State ($Depth + 1)
                if ($key -isnot [byte[]]) { throw 'Torrent dictionary keys must be byte strings.' }
                $keyId = [Convert]::ToBase64String($key)
                if ($fields.ContainsKey($keyId)) { throw 'Torrent contains a duplicate dictionary key.' }
                if ($null -ne $previousKey -and (Compare-GtaViBencodeBytes $previousKey $key) -ge 0) {
                    throw 'Torrent dictionary keys are not in canonical byte order.'
                }
                $previousKey = $key
                $fields.Add($keyId, (Read-GtaViBencodeValue $State ($Depth + 1)))
            }
            else { $values.Add((Read-GtaViBencodeValue $State ($Depth + 1))) }
        }
        if ($State.Position -ge $State.Data.Length) { throw 'Torrent contains an unterminated collection.' }
        $State.Position++
        if ($dictionary) { return ,$fields }
        return ,$values
    }
    if ($token -ge 48 -and $token -le 57) {
        $start = $State.Position
        while ($State.Position -lt $State.Data.Length -and $State.Data[$State.Position] -ne 58) {
            if ($State.Position - $start -ge 10 -or $State.Data[$State.Position] -lt 48 -or $State.Data[$State.Position] -gt 57) {
                throw 'Torrent contains an invalid byte-string length.'
            }
            $State.Position++
        }
        if ($State.Position -ge $State.Data.Length) { throw 'Torrent byte-string length is truncated.' }
        $text = [Text.Encoding]::ASCII.GetString($State.Data, $start, $State.Position - $start)
        [long]$length = 0
        if ($text -notmatch '^(0|[1-9][0-9]*)$' -or -not [long]::TryParse($text, [ref]$length)) {
            throw 'Torrent contains a noncanonical byte-string length.'
        }
        $State.Position++
        if ($length -gt $State.Data.Length - $State.Position) { throw 'Torrent byte string is truncated.' }
        $bytes = New-Object byte[] ([int]$length)
        [Array]::Copy($State.Data, $State.Position, $bytes, 0, [int]$length)
        $State.Position += [int]$length
        return ,$bytes
    }
    throw 'Torrent contains an invalid bencode token.'
}

function Get-GtaViBencodeField {
    param([Parameter(Mandatory)]$Dictionary, [Parameter(Mandatory)][string]$Name, [switch]$Required)
    if ($Dictionary -isnot [Collections.Generic.Dictionary[string,object]]) { throw 'Torrent contains an invalid dictionary.' }
    $key = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($Name))
    if ($Dictionary.ContainsKey($key)) { return ,$Dictionary[$key] }
    if ($Required) { throw "Torrent is missing the required '$Name' field." }
    return $null
}

function ConvertFrom-GtaViTorrentUtf8 {
    param([Parameter(Mandatory)][AllowEmptyCollection()]$Value)
    if ($Value -isnot [byte[]]) { throw 'Torrent path fields must be byte strings.' }
    try { return (New-Object Text.UTF8Encoding($false, $true)).GetString($Value) }
    catch { throw 'Torrent paths must use valid UTF-8.' }
}

function Assert-GtaViTorrentComponent {
    param([AllowEmptyString()][string]$Component)
    if ([string]::IsNullOrEmpty($Component) -or $Component -in @('.', '..') -or $Component.Length -gt 255 -or
        $Component -match '[<>:"/\\|?*\x00-\x1f\x7f]' -or $Component.EndsWith('.') -or $Component.EndsWith(' ') -or
        $Component -match '^(?i:CON|PRN|AUX|NUL|COM[0-9\u00b9\u00b2\u00b3]|LPT[0-9\u00b9\u00b2\u00b3])(?:\.|$)') {
        throw 'Torrent contains an unsafe Windows filename or directory component.'
    }
}

function Get-GtaViTorrentInfo {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $sourcePath = Get-GtaViDownloadFullPath $Path
    Assert-GtaViDownloadNoReparse $sourcePath
    $file = Get-Item -LiteralPath $sourcePath -Force
    if ($file.PSIsContainer -or $file.Length -le 0 -or $file.Length -gt 16777216) {
        throw 'Provide a nonempty local torrent file no larger than 16 MiB.'
    }
    $stream = [IO.File]::Open($sourcePath, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
    try {
        if ($stream.Length -le 0 -or $stream.Length -gt 16777216) { throw 'Torrent metadata changed size while it was read.' }
        $data = New-Object byte[] ([int]$stream.Length)
        $offset = 0
        while ($offset -lt $data.Length) {
            $count = $stream.Read($data, $offset, $data.Length - $offset)
            if ($count -le 0) { throw 'Torrent metadata became truncated while it was read.' }
            $offset += $count
        }
        if ($stream.ReadByte() -ne -1) { throw 'Torrent metadata changed size while it was read.' }
    }
    finally { $stream.Dispose() }
    $state = [pscustomobject]@{ Data = $data; Position = 0; Items = 0 }
    $metadata = Read-GtaViBencodeValue $state
    if ($state.Position -ne $data.Length) { throw 'Torrent contains trailing data after its root value.' }
    $info = Get-GtaViBencodeField $metadata 'info' -Required
    $version = Get-GtaViBencodeField $info 'meta version'
    if ($null -ne $version) { throw 'This download workflow supports v1 torrents; v2 and hybrid metadata are not supported.' }
    $nameBytes = Get-GtaViBencodeField $info 'name' -Required
    $name = ConvertFrom-GtaViTorrentUtf8 $nameBytes
    Assert-GtaViTorrentComponent $name
    if ($name.StartsWith('.gta-vi-', [StringComparison]::OrdinalIgnoreCase) -or $name.EndsWith('.aria2', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Torrent root name conflicts with managed download metadata.'
    }
    $utf8Name = Get-GtaViBencodeField $info 'name.utf-8'
    if ($null -ne $utf8Name -and (ConvertFrom-GtaViTorrentUtf8 $utf8Name) -cne $name) {
        throw 'Torrent contains ambiguous alternate root names.'
    }
    $private = Get-GtaViBencodeField $info 'private'
    if ($null -ne $private -and ($private -isnot [long] -or $private -notin @(0, 1))) {
        throw 'Torrent contains an invalid private flag.'
    }
    $fileEntries = Get-GtaViBencodeField $info 'files' -Required
    if ($fileEntries -isnot [Collections.Generic.List[object]] -or $fileEntries.Count -eq 0 -or $fileEntries.Count -gt 10000 -or
        $null -ne (Get-GtaViBencodeField $info 'length')) {
        throw 'Provide a v1 multi-file torrent containing between 1 and 10000 files.'
    }
    $files = New-Object 'Collections.Generic.List[object]'
    $fileNames = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $directories = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $spellings = New-Object 'Collections.Generic.Dictionary[string,string]' ([StringComparer]::OrdinalIgnoreCase)
    [long]$total = 0
    foreach ($entry in $fileEntries) {
        $length = Get-GtaViBencodeField $entry 'length' -Required
        if ($length -isnot [long] -or $length -lt 0 -or $length -gt [long]::MaxValue - $total) {
            throw 'Torrent contains an invalid file length or total size.'
        }
        $attributes = Get-GtaViBencodeField $entry 'attr'
        if ($null -ne (Get-GtaViBencodeField $entry 'symlink path') -or
            ($null -ne $attributes -and (ConvertFrom-GtaViTorrentUtf8 $attributes).Contains('l'))) {
            throw 'Symbolic-link entries are not supported in torrent downloads.'
        }
        $parts = Get-GtaViBencodeField $entry 'path' -Required
        if ($parts -isnot [Collections.Generic.List[object]] -or $parts.Count -eq 0 -or $parts.Count -gt 64) {
            throw 'Torrent contains an invalid file path.'
        }
        $decoded = New-Object 'Collections.Generic.List[string]'
        foreach ($part in $parts) {
            $component = ConvertFrom-GtaViTorrentUtf8 $part
            Assert-GtaViTorrentComponent $component
            $decoded.Add($component)
        }
        $alternate = Get-GtaViBencodeField $entry 'path.utf-8'
        if ($null -ne $alternate) {
            if ($alternate -isnot [Collections.Generic.List[object]] -or $alternate.Count -ne $decoded.Count) {
                throw 'Torrent contains ambiguous alternate file paths.'
            }
            for ($index = 0; $index -lt $decoded.Count; $index++) {
                if ((ConvertFrom-GtaViTorrentUtf8 $alternate[$index]) -cne $decoded[$index]) {
                    throw 'Torrent contains ambiguous alternate file paths.'
                }
            }
        }
        $relativePath = [string]::Join('/', $decoded.ToArray())
        if (($name.Length + 1 + $relativePath.Length) -gt 240) { throw 'Torrent contains a path too long for the supported Windows workflow.' }
        $normalized = $relativePath.Normalize([Text.NormalizationForm]::FormC)
        if ($directories.Contains($normalized) -or -not $fileNames.Add($normalized)) {
            throw 'Torrent contains duplicate, case-colliding or file/directory-colliding paths.'
        }
        for ($index = 0; $index -lt $decoded.Count; $index++) {
            $prefix = [string]::Join('/', $decoded.GetRange(0, $index + 1).ToArray())
            $folded = $prefix.Normalize([Text.NormalizationForm]::FormC)
            if ($spellings.ContainsKey($folded) -and $spellings[$folded] -cne $prefix) {
                throw 'Torrent contains inconsistent case or Unicode spellings for a path.'
            }
            if (-not $spellings.ContainsKey($folded)) { $spellings.Add($folded, $prefix) }
            if ($index -lt $decoded.Count - 1) {
                if ($fileNames.Contains($folded)) { throw 'Torrent uses the same path as both a file and a directory.' }
                [void]$directories.Add($folded)
            }
        }
        $total += $length
        $files.Add([pscustomobject]@{ RelativePath = $relativePath; Length = [long]$length })
    }
    $pieceLength = Get-GtaViBencodeField $info 'piece length' -Required
    $pieces = Get-GtaViBencodeField $info 'pieces' -Required
    if ($total -le 0 -or $pieceLength -isnot [long] -or $pieceLength -le 0 -or $pieceLength -gt 1073741824 -or
        $pieces -isnot [byte[]] -or $pieces.Length -eq 0 -or $pieces.Length % 20 -ne 0 -or
        ($pieces.Length / 20) -ne [Math]::Ceiling([decimal]$total / [decimal]$pieceLength)) {
        throw 'Torrent piece metadata is missing or does not match its declared data size.'
    }
    $hasher = [Security.Cryptography.SHA256]::Create()
    try { $fingerprint = [BitConverter]::ToString($hasher.ComputeHash($data)).Replace('-', '').ToLowerInvariant() }
    finally { $hasher.Dispose() }
    return [pscustomobject]@{
        Name = $name; RootFolderName = $name; TotalBytes = $total; Files = $files.ToArray()
        TorrentType = 'v1'; Private = ($null -ne $private -and $private -eq 1)
        PieceLength = $pieceLength; PieceCount = [int]($pieces.Length / 20)
        MetainfoSha256 = $fingerprint; SourcePath = $sourcePath
    }
}

function Get-GtaViDownloadEstimate {
    [CmdletBinding()]
    param([Parameter(Mandatory)][ValidateRange(0, [long]::MaxValue)][long]$Bytes,
          [Parameter(Mandatory)][double]$MegabitsPerSecond)
    if ($MegabitsPerSecond -le 0 -or [double]::IsNaN($MegabitsPerSecond) -or [double]::IsInfinity($MegabitsPerSecond)) {
        throw 'Download speed must be a positive finite number of megabits per second.'
    }
    $seconds = ([double]$Bytes * 8.0) / ($MegabitsPerSecond * 1000000.0)
    if ([double]::IsInfinity($seconds) -or $seconds -gt [TimeSpan]::MaxValue.TotalSeconds) {
        throw 'The requested estimate is outside the supported duration range.'
    }
    $duration = [TimeSpan]::FromSeconds([Math]::Ceiling($seconds))
    $display = '{0}d {1:00}h {2:00}m {3:00}s' -f $duration.Days, $duration.Hours, $duration.Minutes, $duration.Seconds
    return [pscustomobject]@{
        Bytes = $Bytes; MegabitsPerSecond = $MegabitsPerSecond
        EstimatedSeconds = $seconds; EstimatedDuration = $duration; Display = $display
        Note = 'Ideal transfer time. Actual speed depends on available peers, their upload rates, network overhead and disk verification.'
    }
}

function Get-GtaViDownloadWorkspaceState {
    param([string]$DownloadRoot, $TorrentInfo)
    Assert-GtaViDownloadNoReparse $DownloadRoot
    $existing = New-Object 'Collections.Generic.List[object]'
    if (-not (Test-Path -LiteralPath $DownloadRoot)) {
        return [pscustomobject]@{ Exists = $false; Owned = $false; ExistingFiles = @() }
    }
    $rootItem = Get-Item -LiteralPath $DownloadRoot -Force
    if (-not $rootItem.PSIsContainer) { throw 'The download workspace must be a directory.' }
    $markerPath = Join-Path $DownloadRoot '.gta-vi-download.json'
    $rootEntries = @(Get-ChildItem -LiteralPath $DownloadRoot -Force)
    if ($rootEntries.Count -eq 0) { return [pscustomobject]@{ Exists = $true; Owned = $false; ExistingFiles = @() } }
    if (-not (Test-Path -LiteralPath $markerPath -PathType Leaf)) {
        throw 'The selected download folder contains unrelated data and has no matching ownership marker. Choose a new or empty dedicated folder.'
    }
    Assert-GtaViDownloadNoReparse $markerPath
    if ((Get-Item -LiteralPath $markerPath -Force).Length -gt 8192) { throw 'The download ownership marker is invalid.' }
    try { $marker = [IO.File]::ReadAllText($markerPath) | ConvertFrom-Json }
    catch { throw 'The download ownership marker is unreadable or invalid.' }
    try {
        $matches = $marker.schemaVersion -eq 1 -and $marker.torrentSha256 -ceq $TorrentInfo.MetainfoSha256 -and
            $marker.rootFolderName -ceq $TorrentInfo.RootFolderName -and $marker.totalBytes -eq $TorrentInfo.TotalBytes -and
            $marker.fileCount -eq $TorrentInfo.Files.Count
    }
    catch { $matches = $false }
    if (-not $matches) { throw 'This download workspace belongs to different torrent metadata. Choose a different dedicated folder.' }
    $allowedMetadata = @(
        '.gta-vi-download.json', '.gta-vi-source.torrent',
        '.gta-vi-dht.dat', '.gta-vi-dht.dat__temp', '.gta-vi-dht6.dat', '.gta-vi-dht6.dat__temp',
        ($TorrentInfo.RootFolderName + '.aria2'), ($TorrentInfo.RootFolderName + '.aria2__temp')
    )
    $fileMap = New-Object 'Collections.Generic.Dictionary[string,object]' ([StringComparer]::OrdinalIgnoreCase)
    $directoryMap = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    [void]$directoryMap.Add($TorrentInfo.RootFolderName)
    foreach ($file in $TorrentInfo.Files) {
        $relative = $TorrentInfo.RootFolderName + '/' + $file.RelativePath
        $fileMap.Add($relative, $file)
        $parent = $relative
        while ($parent.Contains('/')) {
            $parent = $parent.Substring(0, $parent.LastIndexOf('/'))
            [void]$directoryMap.Add($parent)
        }
    }
    $knownExe = $TorrentInfo.RootFolderName + '/game_scarlett_master.exe'
    $stack = New-Object 'Collections.Generic.Stack[string]'
    $stack.Push($DownloadRoot)
    $prefix = $DownloadRoot.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    while ($stack.Count -gt 0) {
        foreach ($item in @(Get-ChildItem -LiteralPath $stack.Pop() -Force)) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw 'The download workspace contains a reparse point. No files will be followed or replaced.'
            }
            $relative = $item.FullName.Substring($prefix.Length).Replace('\', '/')
            if ($item.PSIsContainer) {
                if (-not $directoryMap.Contains($relative)) { throw 'The download workspace contains an unrelated directory.' }
                $stack.Push($item.FullName)
            }
            elseif ($fileMap.ContainsKey($relative)) {
                $expected = $fileMap[$relative]
                if ($item.Length -gt $expected.Length) { throw 'An existing data file exceeds its declared torrent size. It will not be truncated.' }
                $existing.Add([pscustomobject]@{ Path = $item.FullName; Length = [long]$item.Length; ExpectedLength = [long]$expected.Length })
            }
            elseif ($allowedMetadata -inotcontains $relative -and $relative -ine $knownExe) {
                throw 'The download workspace contains an unrelated file. Move unrelated files elsewhere or choose a new dedicated folder.'
            }
        }
    }
    return [pscustomobject]@{ Exists = $true; Owned = $true; ExistingFiles = $existing.ToArray() }
}

function Assert-GtaViDownloadPlatform {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or -not [Environment]::Is64BitProcess) {
        throw 'Actual downloads require 64-bit PowerShell on Windows. Metadata inspection and DryRun can run elsewhere.'
    }
}

function Get-GtaViDownloadAllocatedBytes {
    param([Parameter(Mandatory)][string]$Path)
    if (-not ('GtaViDownload.NativeStorage' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
namespace GtaViDownload {
    public static class NativeStorage {
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true, ExactSpelling = true)]
        private static extern uint GetCompressedFileSizeW(string path, out uint high);
        [DllImport("kernel32.dll", EntryPoint = "SetLastError", ExactSpelling = true)]
        private static extern void ClearLastError(uint error);
        public static ulong AllocatedBytes(string path) {
            ClearLastError(0);
            uint high;
            uint low = GetCompressedFileSizeW(path, out high);
            int error = Marshal.GetLastWin32Error();
            if (low == 0xffffffff && error != 0) throw new Win32Exception(error);
            return ((ulong)high << 32) | low;
        }
    }
}
'@
    }
    return [GtaViDownload.NativeStorage]::AllocatedBytes($Path)
}

function Get-GtaViDownloadRequiredSpace {
    param($TorrentInfo, $WorkspaceState)
    [long]$allocated = 0
    foreach ($file in $WorkspaceState.ExistingFiles) {
        $physicalBytes = Get-GtaViDownloadAllocatedBytes $file.Path
        $allocated += [long][Math]::Min([decimal]$file.ExpectedLength, [decimal]$physicalBytes)
    }
    [long]$remaining = [Math]::Max([long]0, ($TorrentInfo.TotalBytes - $allocated))
    [long]$reserve = 1073741824
    if ($remaining -gt [long]::MaxValue - $reserve) { throw 'The requested download size is too large.' }
    return [long]($remaining + $reserve)
}

function Assert-GtaViDownloadSpace {
    param([string]$DownloadRoot, $TorrentInfo, $WorkspaceState)
    if ($DownloadRoot.StartsWith('\\')) { throw 'Choose a local Windows volume for the managed download workspace.' }
    $drive = New-Object IO.DriveInfo([IO.Path]::GetPathRoot($DownloadRoot))
    if (-not $drive.IsReady) { throw 'The download volume is not ready.' }
    if ($drive.DriveFormat -in @('FAT', 'FAT32') -and @($TorrentInfo.Files | Where-Object { $_.Length -gt 4294967295 }).Count -gt 0) {
        throw 'The selected filesystem cannot hold the torrent large files. Use a volume supporting files larger than 4 GiB.'
    }
    [long]$required = Get-GtaViDownloadRequiredSpace $TorrentInfo $WorkspaceState
    if ($drive.AvailableFreeSpace -lt $required) {
        throw ('Not enough free space. This download needs approximately {0:N2} GiB more, including 1 GiB of working space; {1:N2} GiB is available.' -f ($required / 1GB), ($drive.AvailableFreeSpace / 1GB))
    }
}

function Invoke-GtaViAria2Process {
    param([string]$Executable, [string[]]$Arguments)
    $previousPreference = $ErrorActionPreference
    $exitCode = $null
    try {
        $ErrorActionPreference = 'Continue'
        $LASTEXITCODE = $null
        & $Executable @Arguments 2>&1 | ForEach-Object { Write-Host ([string]$_) }
        $exitCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $previousPreference }
    if ($null -eq $exitCode) { throw 'The downloader did not return an exit status.' }
    return [int]$exitCode
}

function Invoke-GtaViDataDownload {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$RepositoryRoot,
        [Parameter(Mandatory)][string]$TorrentPath,
        [Parameter(Mandatory)][string]$DownloadRoot,
        [Parameter(Mandatory)][string]$DownloaderPath,
        [switch]$DryRun
    )
    $repository = Get-GtaViDownloadFullPath $RepositoryRoot
    $workspace = Get-GtaViDownloadFullPath $DownloadRoot
    $downloader = Get-GtaViDownloadFullPath $DownloaderPath
    $torrent = Get-GtaViTorrentInfo $TorrentPath
    $snapshot = Join-Path $workspace '.gta-vi-source.torrent'
    $usingRetainedSnapshot = $false
    if ((Test-GtaViDownloadPathWithin $workspace $repository) -or (Test-GtaViDownloadPathWithin $repository $workspace)) {
        throw 'Keep the download workspace separate from the setup repository, not inside it or around it.'
    }
    if (Test-GtaViDownloadPathWithin $torrent.SourcePath $workspace) {
        if (-not $torrent.SourcePath.Equals($snapshot, [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Keep the source torrent outside the managed download workspace, except for its verified retained snapshot.'
        }
        $usingRetainedSnapshot = $true
    }
    if (Test-GtaViDownloadPathWithin $downloader $workspace) {
        throw 'Keep the verified downloader outside its managed download workspace.'
    }
    $volumeRoot = [IO.Path]::GetPathRoot($workspace)
    if ($workspace.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar) -eq
        $volumeRoot.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)) {
        throw 'A drive root cannot be used as the managed download workspace.'
    }
    Assert-GtaViDownloadNoReparse $workspace
    Assert-GtaViDownloadNoReparse $downloader
    $gamePath = Join-Path $workspace $torrent.RootFolderName
    foreach ($file in $torrent.Files) {
        $target = [IO.Path]::GetFullPath((Join-Path $gamePath $file.RelativePath.Replace('/', [IO.Path]::DirectorySeparatorChar)))
        if (-not (Test-GtaViDownloadPathWithin $target $gamePath) -or $target.Length -gt 240) {
            throw 'Choose a shorter download folder path; one of the torrent paths exceeds the supported Windows path limit.'
        }
    }
    $state = Get-GtaViDownloadWorkspaceState $workspace $torrent
    if ($usingRetainedSnapshot -and -not $state.Owned) {
        throw 'A retained torrent snapshot can be used only in its matching owned download workspace.'
    }
    $arguments = @(
        '--no-conf=true', '--no-netrc=true', '--enable-rpc=false',
        '--check-integrity=true', '--allow-overwrite=false', '--allow-piece-length-change=false',
        '--seed-time=0', '--bt-hash-check-seed=false', '--auto-save-interval=10',
        '--file-allocation=none', '--bt-enable-lpd=false', '--bt-save-metadata=false',
        '--follow-torrent=false', '--follow-metalink=false',
        '--show-console-readout=true', '--summary-interval=10', '--download-result=default',
        '--console-log-level=notice', '--enable-dht=true', '--enable-dht6=false',
        ('--dht-file-path=' + (Join-Path $workspace '.gta-vi-dht.dat')),
        ('--dht-file-path6=' + (Join-Path $workspace '.gta-vi-dht6.dat')),
        ('--dir=' + $workspace), ('--torrent-file=' + $snapshot)
    )
    if ($DryRun) {
        return [pscustomobject]@{
            DryRun = $true; Action = 'DataDownload'; GamePath = $gamePath; DownloadRoot = $workspace
            TorrentName = $torrent.Name; TorrentSha256 = $torrent.MetainfoSha256
            FileCount = $torrent.Files.Count; TotalBytes = $torrent.TotalBytes
            OwnedWorkspace = $state.Owned; DownloaderPath = $downloader; Arguments = $arguments
            Effects = 'Plan only: no downloads, program execution, directory creation or file writes. Windows disk space is checked before a real download.'
        }
    }
    Assert-GtaViDownloadPlatform
    if (-not (Test-Path -LiteralPath $downloader -PathType Leaf)) { throw 'The caller must supply the already verified aria2 executable.' }
    Assert-GtaViDownloadSpace $workspace $torrent $state
    [void][IO.Directory]::CreateDirectory($workspace)
    $state = Get-GtaViDownloadWorkspaceState $workspace $torrent
    $markerPath = Join-Path $workspace '.gta-vi-download.json'
    if (-not $state.Owned) {
        $marker = [ordered]@{
            schemaVersion = 1; torrentSha256 = $torrent.MetainfoSha256
            rootFolderName = $torrent.RootFolderName; totalBytes = $torrent.TotalBytes; fileCount = $torrent.Files.Count
        } | ConvertTo-Json -Depth 4
        $stream = [IO.File]::Open($markerPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
        $writer = New-Object IO.StreamWriter($stream, (New-Object Text.UTF8Encoding($false)))
        try { $writer.Write($marker); $writer.Flush() }
        finally { $writer.Dispose(); $stream.Dispose() }
    }
    if (-not (Test-Path -LiteralPath $snapshot)) { [IO.File]::Copy($torrent.SourcePath, $snapshot, $false) }
    Assert-GtaViDownloadNoReparse $snapshot
    if ((Get-FileHash -LiteralPath $snapshot -Algorithm SHA256).Hash -ine $torrent.MetainfoSha256) {
        throw 'The retained torrent metadata does not match its ownership marker. No download was started.'
    }
    [void](Get-GtaViDownloadWorkspaceState $workspace $torrent)
    Write-Host ('Downloading/verifying {0} files, {1:N2} GiB. aria2 shows transferred data, speed and ETA.' -f $torrent.Files.Count, ($torrent.TotalBytes / 1GB))
    Write-Host 'Press Ctrl+C once and wait for the downloader to stop before closing the window. Run the same setup again to resume.'
    $exitCode = Invoke-GtaViAria2Process -Executable $downloader -Arguments $arguments
    if ($exitCode -ne 0) {
        throw "The download stopped with aria2 exit code $exitCode. Existing partial files and resume state were preserved. Run the same setup again to resume."
    }
    $finished = Get-GtaViDownloadWorkspaceState $workspace $torrent
    foreach ($control in @(($torrent.RootFolderName + '.aria2'), ($torrent.RootFolderName + '.aria2__temp'))) {
        if (Test-Path -LiteralPath (Join-Path $workspace $control)) {
            throw 'The downloader left unfinished control state. The game will not launch; run the same setup again to verify and resume.'
        }
    }
    if ($finished.ExistingFiles.Count -ne $torrent.Files.Count -or
        @($finished.ExistingFiles | Where-Object { $_.Length -ne $_.ExpectedLength }).Count -ne 0) {
        throw 'The download did not produce every expected data file at its declared size. The game will not launch.'
    }
    Write-Host 'Torrent download and aria2 integrity checking finished. The expected data files are present.'
    return [string]$gamePath
}

Export-ModuleMember -Function Get-GtaViTorrentInfo, Get-GtaViDownloadEstimate, Invoke-GtaViDataDownload
