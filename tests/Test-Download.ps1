# SPDX-License-Identifier: MIT
# Synthetic offline tests only. No aria2 process, peers, trackers or game run.
#Requires -Version 5.1
[CmdletBinding()]
param([string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot))
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$script:Passed = 0
$script:Failed = 0
$script:Skipped = 0

function Assert-True { param([bool]$Condition, [string]$Message = 'Expected true'); if (-not $Condition) { throw $Message } }
function Assert-Equal { param($Expected, $Actual); if ($Expected -cne $Actual) { throw "Expected [$Expected], got [$Actual]." } }
function Assert-Throws {
    param([scriptblock]$Operation, [string]$Pattern = '*')
    $message = $null
    try { & $Operation | Out-Null } catch { $message = $_.Exception.Message }
    if ($null -eq $message) { throw 'Expected an error.' }
    if ($message -notlike $Pattern) { throw "Unexpected error: $message" }
}
function Test-Case {
    param([string]$Name, [scriptblock]$Body)
    try { & $Body; $script:Passed++; Write-Host "PASS $Name" }
    catch { $script:Failed++; Write-Host "FAIL $Name : $($_.Exception.Message)" }
}
function Write-TestBencode {
    param([IO.Stream]$Stream, $Value)
    if ($Value -is [Collections.IDictionary]) {
        $Stream.WriteByte(100)
        $keys = [string[]]@($Value.Keys)
        [Array]::Sort($keys, [StringComparer]::Ordinal)
        foreach ($key in $keys) { Write-TestBencode $Stream $key; Write-TestBencode $Stream $Value[$key] }
        $Stream.WriteByte(101)
    }
    elseif ($Value -is [byte[]] -or $Value -is [string]) {
        if ($Value -is [string]) { $bytes = [Text.Encoding]::UTF8.GetBytes($Value) } else { $bytes = $Value }
        $prefix = [Text.Encoding]::ASCII.GetBytes([string]$bytes.Length + ':')
        $Stream.Write($prefix, 0, $prefix.Length); $Stream.Write($bytes, 0, $bytes.Length)
    }
    elseif ($Value -is [Collections.IList]) {
        $Stream.WriteByte(108)
        foreach ($entry in $Value) { Write-TestBencode $Stream $entry }
        $Stream.WriteByte(101)
    }
    elseif ($Value -is [int] -or $Value -is [long]) {
        $bytes = [Text.Encoding]::ASCII.GetBytes('i' + [string]$Value + 'e')
        $Stream.Write($bytes, 0, $bytes.Length)
    }
    else { throw 'Unsupported fixture type.' }
}
function New-TestMetadata {
    return @{
        announce = 'udp://tracker.invalid:80/announce'
        info = @{
            name = 'Synthetic Game'
            files = @(
                @{ length = 3; path = @('appdata0.rpf') },
                @{ length = 4; path = @('data', 'ttdb', 'graphics', 'ttdb_graphics.ttpf') }
            )
            'piece length' = 16384
            pieces = (New-Object byte[] 20)
            private = 0
        }
    }
}
function Save-TestTorrent {
    param($Metadata, [string]$Name = ([guid]::NewGuid().ToString('N') + '.torrent'))
    $path = Join-Path $script:FixtureRoot $Name
    $stream = New-Object IO.MemoryStream
    try { Write-TestBencode $stream $Metadata; [IO.File]::WriteAllBytes($path, $stream.ToArray()) }
    finally { $stream.Dispose() }
    return $path
}
function Save-TestRaw {
    param([byte[]]$Bytes)
    $path = Join-Path $script:FixtureRoot ([guid]::NewGuid().ToString('N') + '.torrent')
    [IO.File]::WriteAllBytes($path, $Bytes)
    return $path
}
function New-TestWorkspace {
    param([string]$Name)
    return Join-Path $script:FixtureRoot $Name
}
function Write-TestMarker {
    param([string]$Workspace, $TorrentInfo)
    [void][IO.Directory]::CreateDirectory($Workspace)
    [pscustomobject]@{
        schemaVersion = 1; torrentSha256 = $TorrentInfo.MetainfoSha256
        rootFolderName = $TorrentInfo.RootFolderName; totalBytes = $TorrentInfo.TotalBytes; fileCount = $TorrentInfo.Files.Count
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $Workspace '.gta-vi-download.json') -Encoding UTF8
}

$modulePath = Join-Path $RepositoryRoot 'scripts/GtaViDownload.psm1'
Test-Case 'Download module and tests parse on the current PowerShell host' {
    foreach ($path in @($modulePath, $PSCommandPath)) {
        $tokens = $null; $errors = $null
        [Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors) | Out-Null
        Assert-Equal 0 $errors.Count
    }
}
if ($script:Failed -gt 0) { exit 1 }
Import-Module $modulePath -Force
$module = Get-Module GtaViDownload
$script:FixtureRoot = Join-Path ([IO.Path]::GetTempPath()) ('gta-vi-download-tests-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($script:FixtureRoot)
$script:RepoFixture = Join-Path $script:FixtureRoot 'repository'
[void][IO.Directory]::CreateDirectory($script:RepoFixture)
$script:DownloaderFixture = Join-Path $script:FixtureRoot 'inert-downloader.txt'
[IO.File]::WriteAllText($script:DownloaderFixture, 'Never executed. The process function is mocked.')

try {
    $script:ValidTorrent = Save-TestTorrent (New-TestMetadata) 'valid.torrent'
    $script:ValidInfo = Get-GtaViTorrentInfo $script:ValidTorrent
    Test-Case 'Parses a multi-file torrent without a network operation' {
        Assert-Equal 'Synthetic Game' $script:ValidInfo.Name
        Assert-Equal 'Synthetic Game' $script:ValidInfo.RootFolderName
        Assert-Equal 7 $script:ValidInfo.TotalBytes
        Assert-Equal 2 $script:ValidInfo.Files.Count
        Assert-Equal 'appdata0.rpf' $script:ValidInfo.Files[0].RelativePath
        Assert-Equal 'data/ttdb/graphics/ttdb_graphics.ttpf' $script:ValidInfo.Files[1].RelativePath
        Assert-Equal 4 $script:ValidInfo.Files[1].Length
        Assert-Equal 'v1' $script:ValidInfo.TorrentType
        Assert-True (-not $script:ValidInfo.Private)
        Assert-Equal (Get-FileHash -LiteralPath $script:ValidTorrent -Algorithm SHA256).Hash.ToLowerInvariant() $script:ValidInfo.MetainfoSha256
    }
    Test-Case 'Large file lengths and totals retain Int64 precision' {
        $metadata = New-TestMetadata
        $metadata.info.files[0].length = [long]76155065056
        $metadata.info.'piece length' = [long]1073741824
        $metadata.info.pieces = New-Object byte[] (20 * [int][Math]::Ceiling(([decimal]76155065056 + 4) / 1073741824))
        $info = Get-GtaViTorrentInfo (Save-TestTorrent $metadata)
        Assert-Equal ([long]76155065060) $info.TotalBytes
    }
    Test-Case 'A private flag is reported without exposing tracker information' {
        $metadata = New-TestMetadata; $metadata.info.private = 1
        $info = Get-GtaViTorrentInfo (Save-TestTorrent $metadata)
        Assert-True $info.Private
        Assert-True ($null -eq $info.PSObject.Properties['announce'])
    }
    foreach ($badPath in @('..', '/absolute', 'C:', 'dir/file', 'dir\file', 'CON', 'nul.txt', 'COM1.dat', 'LPT1', 'trailing.', 'trailing ', 'name:stream', 'bad?name')) {
        Test-Case "Rejects unsafe Windows component [$badPath]" {
            $metadata = New-TestMetadata; $metadata.info.files[0].path = @($badPath)
            Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*unsafe Windows*'
        }
    }
    Test-Case 'Rejects case-colliding files' {
        $metadata = New-TestMetadata; $metadata.info.files[0].path = @('FILE'); $metadata.info.files[1].path = @('file')
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*colliding*'
    }
    Test-Case 'Rejects inconsistent directory case' {
        $metadata = New-TestMetadata; $metadata.info.files[0].path = @('Data', 'one'); $metadata.info.files[1].path = @('data', 'two')
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*inconsistent case*'
    }
    Test-Case 'Rejects a file also used as a directory' {
        $metadata = New-TestMetadata; $metadata.info.files[0].path = @('data'); $metadata.info.files[1].path = @('data', 'file')
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*both a file and a directory*'
    }
    Test-Case 'Rejects a directory later reused as a file' {
        $metadata = New-TestMetadata; $metadata.info.files[0].path = @('data', 'file'); $metadata.info.files[1].path = @('data')
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*colliding*'
    }
    Test-Case 'Rejects invalid UTF-8 names' {
        $metadata = New-TestMetadata; $metadata.info.name = [byte[]]@(255)
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*valid UTF-8*'
    }
    Test-Case 'Rejects symlink torrent entries' {
        $metadata = New-TestMetadata; $metadata.info.files[0].attr = 'l'
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*Symbolic-link*'
    }
    Test-Case 'Rejects alternate names that would change the target path' {
        $metadata = New-TestMetadata; $metadata.info.'name.utf-8' = 'Different root'
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*ambiguous alternate root*'
    }
    Test-Case 'Rejects alternate file paths that would change the target' {
        $metadata = New-TestMetadata; $metadata.info.files[0].'path.utf-8' = @('different.rpf')
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*ambiguous alternate file*'
    }
    Test-Case 'Rejects negative file lengths' {
        $metadata = New-TestMetadata; $metadata.info.files[0].length = -1
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*invalid file length*'
    }
    Test-Case 'Rejects a mismatched piece table' {
        $metadata = New-TestMetadata; $metadata.info.pieces = New-Object byte[] 40
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*piece metadata*'
    }
    Test-Case 'Rejects v2 or hybrid metadata explicitly' {
        $metadata = New-TestMetadata; $metadata.info.'meta version' = 2
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestTorrent $metadata) } '*v2 and hybrid*'
    }
    foreach ($raw in @('d4:infode4:infodee', 'd1:bi0e1:ai0ee', 'i03e', 'i-0e', 'i9223372036854775808e', '01:a', '9:short', 'd4:info')) {
        Test-Case "Rejects malformed bencode [$raw]" {
            $path = Save-TestRaw ([Text.Encoding]::ASCII.GetBytes($raw))
            Assert-Throws { Get-GtaViTorrentInfo $path }
        }
    }
    Test-Case 'Rejects trailing bytes after complete metadata' {
        $bytes = [IO.File]::ReadAllBytes($script:ValidTorrent) + [byte[]]@(101)
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestRaw $bytes) } '*trailing data*'
    }
    Test-Case 'Rejects excessive nesting' {
        $bytes = [Text.Encoding]::ASCII.GetBytes(('l' * 66) + ('e' * 66))
        Assert-Throws { Get-GtaViTorrentInfo (Save-TestRaw $bytes) } '*nesting or entry limit*'
    }
    Test-Case 'Rejects metadata larger than the read limit before parsing' {
        $path = Join-Path $script:FixtureRoot 'oversize.torrent'
        $stream = [IO.File]::Create($path)
        try { $stream.SetLength(16777217) } finally { $stream.Dispose() }
        Assert-Throws { Get-GtaViTorrentInfo $path } '*16 MiB*'
    }
    Test-Case 'Enforces the parser item bound before another value is read' {
        $state = [pscustomobject]@{ Data = [byte[]]@(105, 48, 101); Position = 0; Items = 100000 }
        Assert-Throws { & $module { param($s) Read-GtaViBencodeValue $s } $state } '*entry limit*'
    }
    Test-Case 'Estimates decimal megabit transfer time correctly' {
        $estimate = Get-GtaViDownloadEstimate -Bytes 100000000 -MegabitsPerSecond 100
        Assert-Equal 8 $estimate.EstimatedSeconds
        Assert-Equal '0d 00h 00m 08s' $estimate.Display
    }
    Test-Case 'Zero remaining bytes estimates zero time' {
        Assert-Equal 0 (Get-GtaViDownloadEstimate -Bytes 0 -MegabitsPerSecond 100).EstimatedSeconds
    }
    foreach ($speed in @(0, -1, [double]::NaN, [double]::PositiveInfinity)) {
        Test-Case "Rejects invalid speed [$speed]" {
            Assert-Throws { Get-GtaViDownloadEstimate -Bytes 1 -MegabitsPerSecond $speed }
        }
    }
    Test-Case 'DryRun does not create a download workspace or launch a process' {
        $workspace = New-TestWorkspace 'dry-run-new'
        $plan = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun
        Assert-True $plan.DryRun
        Assert-Equal 7 $plan.TotalBytes
        Assert-True (-not (Test-Path -LiteralPath $workspace))
        Assert-True ($plan.Arguments -contains '--no-conf=true')
        Assert-True ($plan.Arguments -contains '--no-netrc=true')
        Assert-True ($plan.Arguments -contains '--enable-rpc=false')
        Assert-True ($plan.Arguments -contains '--check-integrity=true')
        Assert-True ($plan.Arguments -contains '--bt-hash-check-seed=false')
        Assert-True ($plan.Arguments -contains '--seed-time=0')
        Assert-True ($plan.Arguments -contains '--allow-piece-length-change=false')
    }
    Test-Case 'DryRun does not claim an existing empty folder' {
        $workspace = New-TestWorkspace 'dry-run-empty'; [void][IO.Directory]::CreateDirectory($workspace)
        $plan = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun
        Assert-True (-not $plan.OwnedWorkspace)
        Assert-Equal 0 @(Get-ChildItem -LiteralPath $workspace -Force).Count
    }
    Test-Case 'Rejects download folders inside the source repository' {
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot (Join-Path $script:RepoFixture 'downloads') -DownloaderPath $script:DownloaderFixture -DryRun } '*separate from the setup repository*'
    }
    Test-Case 'Rejects a workspace enclosing the source repository' {
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $script:FixtureRoot -DownloaderPath $script:DownloaderFixture -DryRun } '*separate from the setup repository*'
    }
    Test-Case 'Preserves and rejects unrelated nonempty folders' {
        $workspace = New-TestWorkspace 'unowned'; [void][IO.Directory]::CreateDirectory($workspace)
        $sentinel = Join-Path $workspace 'user-file.txt'; [IO.File]::WriteAllText($sentinel, 'preserve')
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*no matching ownership marker*'
        Assert-Equal 'preserve' ([IO.File]::ReadAllText($sentinel))
    }
    Test-Case 'Rejects ownership markers bound to another torrent' {
        $workspace = New-TestWorkspace 'wrong-owner'; Write-TestMarker $workspace $script:ValidInfo
        $metadata = New-TestMetadata; $metadata.announce = 'udp://different.invalid:80/announce'
        $other = Save-TestTorrent $metadata
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $other -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*different torrent metadata*'
    }
    Test-Case 'Rejects unrelated files even in a matching managed workspace' {
        $workspace = New-TestWorkspace 'owned-extra'; Write-TestMarker $workspace $script:ValidInfo
        [IO.File]::WriteAllText((Join-Path $workspace 'extra.txt'), 'preserve')
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*unrelated file*'
    }
    Test-Case 'Rejects a retained snapshot in an unowned workspace' {
        $workspace = New-TestWorkspace 'unowned-snapshot'; [void][IO.Directory]::CreateDirectory($workspace)
        $snapshot = Join-Path $workspace '.gta-vi-source.torrent'
        [IO.File]::Copy($script:ValidTorrent, $snapshot)
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $snapshot -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*no matching ownership marker*'
        Assert-True (-not (Test-Path -LiteralPath (Join-Path $workspace '.gta-vi-download.json')))
    }
    Test-Case 'Rejects any other source torrent path inside an owned workspace' {
        $workspace = New-TestWorkspace 'other-internal-source'; Write-TestMarker $workspace $script:ValidInfo
        $internal = Join-Path $workspace 'other.torrent'; [IO.File]::Copy($script:ValidTorrent, $internal)
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $internal -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*source torrent outside*'
    }
    Test-Case 'Rejects oversized existing payload files without truncating them' {
        $workspace = New-TestWorkspace 'oversize-existing'; Write-TestMarker $workspace $script:ValidInfo
        $game = Join-Path $workspace $script:ValidInfo.Name; [void][IO.Directory]::CreateDirectory($game)
        $path = Join-Path $game 'appdata0.rpf'; [IO.File]::WriteAllText($path, 'too large')
        Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*will not be truncated*'
        Assert-Equal 'too large' ([IO.File]::ReadAllText($path))
    }

    $originals = @{}
    foreach ($functionName in @('Assert-GtaViDownloadPlatform', 'Assert-GtaViDownloadSpace', 'Invoke-GtaViAria2Process', 'Get-GtaViDownloadAllocatedBytes')) {
        $originals[$functionName] = & $module { param($n) (Get-Item -LiteralPath ('Function:' + $n)).ScriptBlock } $functionName
    }
    & $module {
        Set-Item Function:script:Assert-GtaViDownloadPlatform -Value { }
        Set-Item Function:script:Assert-GtaViDownloadSpace -Value { if ($script:TestMode -eq 'disk-full') { throw 'Synthetic disk space failure.' } }
        Set-Item Function:script:Get-GtaViDownloadAllocatedBytes -Value { return $script:TestAllocatedBytes }
        Set-Item Function:script:Invoke-GtaViAria2Process -Value {
            param([string]$Executable, [string[]]$Arguments)
            $script:TestProcessCalls++
            $root = @($Arguments | Where-Object { $_.StartsWith('--dir=') })[0].Substring(6)
            $source = @($Arguments | Where-Object { $_.StartsWith('--torrent-file=') })[0].Substring(15)
            $info = Get-GtaViTorrentInfo $source
            if ($script:TestMode -eq 'failure') { return 7 }
            if ($script:TestMode -eq 'incomplete') { return 0 }
            foreach ($file in $info.Files) {
                if ($file.Length -gt 1024) { throw 'Fixture unexpectedly exceeds the synthetic test size limit.' }
                $path = Join-Path (Join-Path $root $info.Name) $file.RelativePath
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
                if (-not (Test-Path -LiteralPath $path)) { [IO.File]::WriteAllBytes($path, (New-Object byte[] ([int]$file.Length))) }
            }
            if ($script:TestMode -eq 'control-left') { [IO.File]::WriteAllText((Join-Path $root ($info.Name + '.aria2')), 'synthetic resume state') }
            if ($script:TestMode -eq 'temp-left') { [IO.File]::WriteAllText((Join-Path $root ($info.Name + '.aria2__temp')), 'synthetic temporary state') }
            if ($script:TestMode -eq 'success') {
                foreach ($suffix in @('.aria2', '.aria2__temp')) {
                    $control = Join-Path $root ($info.Name + $suffix)
                    if (Test-Path -LiteralPath $control) { Remove-Item -LiteralPath $control }
                }
            }
            Write-Host 'Synthetic progress: 100%, ETA 0s. No downloader was executed.'
            return 0
        }
        $script:TestMode = 'success'; $script:TestProcessCalls = 0; $script:TestAllocatedBytes = [long]0
    }
    try {
        Test-Case 'Sparse logical file lengths do not reduce the free-space requirement' {
            $state = [pscustomobject]@{ ExistingFiles = @([pscustomobject]@{ Path = 'synthetic'; Length = 7; ExpectedLength = 7 }) }
            & $module { $script:TestAllocatedBytes = [long]0 }
            $required = & $module { param($i, $s) Get-GtaViDownloadRequiredSpace $i $s } $script:ValidInfo $state
            Assert-Equal ([long]1073741831) $required
        }
        Test-Case 'Already allocated bytes reduce only the remaining data requirement' {
            $state = [pscustomobject]@{ ExistingFiles = @([pscustomobject]@{ Path = 'synthetic'; Length = 7; ExpectedLength = 7 }) }
            & $module { $script:TestAllocatedBytes = [long]4 }
            $required = & $module { param($i, $s) Get-GtaViDownloadRequiredSpace $i $s } $script:ValidInfo $state
            Assert-Equal ([long]1073741827) $required
        }
        Test-Case 'Disk-space failure occurs before creating the target or starting a process' {
            $workspace = New-TestWorkspace 'disk-full'
            & $module { $script:TestMode = 'disk-full'; $script:TestProcessCalls = 0 }
            Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture } '*disk space failure*'
            Assert-True (-not (Test-Path -LiteralPath $workspace))
            Assert-Equal 0 (& $module { $script:TestProcessCalls })
        }
        Test-Case 'Downloader failure preserves ownership and blocks success' {
            $workspace = New-TestWorkspace 'download-failure'
            & $module { $script:TestMode = 'failure'; $script:TestProcessCalls = 0 }
            Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture } '*exit code 7*'
            Assert-Equal 1 (& $module { $script:TestProcessCalls })
            Assert-True (Test-Path -LiteralPath (Join-Path $workspace '.gta-vi-download.json'))
            Assert-True (Test-Path -LiteralPath (Join-Path $workspace '.gta-vi-source.torrent'))
        }
        Test-Case 'Exit zero without complete data does not report success' {
            $workspace = New-TestWorkspace 'incomplete-result'
            & $module { $script:TestMode = 'incomplete' }
            Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture } '*every expected data file*'
        }
        foreach ($mode in @('control-left', 'temp-left')) {
            Test-Case "Unfinished aria2 state [$mode] blocks completion and can be resumed" {
                $workspace = New-TestWorkspace $mode
                & $module { param($m) $script:TestMode = $m } $mode
                Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture } '*unfinished control state*'
                & $module { $script:TestMode = 'success' }
                $result = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture
                Assert-Equal (Join-Path $workspace $script:ValidInfo.Name) $result
            }
        }
        Test-Case 'Successful download returns only one GamePath string and preserves a known EXE on resume' {
            $workspace = New-TestWorkspace 'successful-result'
            & $module { $script:TestMode = 'success' }
            $result = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture
            Assert-True ($result -is [string])
            Assert-Equal (Join-Path $workspace $script:ValidInfo.Name) $result
            $exe = Join-Path $result 'game_scarlett_master.exe'; [IO.File]::WriteAllText($exe, 'inert separate EXE fixture')
            $again = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture
            Assert-Equal $result $again
            Assert-Equal 'inert separate EXE fixture' ([IO.File]::ReadAllText($exe))
        }
        Test-Case 'A changed retained metainfo snapshot blocks process execution' {
            $workspace = New-TestWorkspace 'changed-snapshot'; Write-TestMarker $workspace $script:ValidInfo
            [IO.File]::WriteAllText((Join-Path $workspace '.gta-vi-source.torrent'), 'changed')
            & $module { $script:TestMode = 'success'; $script:TestProcessCalls = 0 }
            Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture } '*retained torrent metadata*'
            Assert-Equal 0 (& $module { $script:TestProcessCalls })
        }
        Test-Case 'An owned retained snapshot resumes missing data when the original torrent is gone' {
            $workspace = New-TestWorkspace 'retained-recovery'
            $original = Save-TestTorrent (New-TestMetadata) 'original-to-remove.torrent'
            & $module { $script:TestMode = 'success' }
            $gamePath = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $original -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture
            Remove-Item -LiteralPath $original
            Remove-Item -LiteralPath (Join-Path $gamePath 'appdata0.rpf')
            $snapshot = Join-Path $workspace '.gta-vi-source.torrent'
            $before = (Get-FileHash -LiteralPath $snapshot -Algorithm SHA256).Hash
            $resumed = Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $snapshot -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture
            Assert-Equal $gamePath $resumed
            Assert-True (-not (Test-Path -LiteralPath $original))
            Assert-Equal 3 (Get-Item -LiteralPath (Join-Path $gamePath 'appdata0.rpf')).Length
            Assert-Equal $before (Get-FileHash -LiteralPath $snapshot -Algorithm SHA256).Hash
        }
    }
    finally {
        foreach ($functionName in $originals.Keys) {
            & $module { param($n, $body) Set-Item -LiteralPath ('Function:script:' + $n) -Value $body } $functionName $originals[$functionName]
        }
    }

    $link = Join-Path $script:FixtureRoot 'symlink-workspace'
    $target = Join-Path $script:FixtureRoot 'ordinary-target'; [void][IO.Directory]::CreateDirectory($target)
    $canMakeLink = $false
    try { New-Item -ItemType SymbolicLink -Path $link -Target $target -ErrorAction Stop | Out-Null; $canMakeLink = $true } catch { }
    if ($canMakeLink) {
        Test-Case 'Rejects a symbolic-link download root' {
            Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $link -DownloaderPath $script:DownloaderFixture -DryRun } '*reparse point*'
        }
        Test-Case 'Rejects a symbolic-link ancestor of a new download folder' {
            Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot (Join-Path $link 'new-child') -DownloaderPath $script:DownloaderFixture -DryRun } '*reparse point*'
        }
        Test-Case 'Rejects an existing payload symlink without following or changing its target' {
            $workspace = New-TestWorkspace 'payload-symlink'; Write-TestMarker $workspace $script:ValidInfo
            $game = Join-Path $workspace $script:ValidInfo.Name; [void][IO.Directory]::CreateDirectory($game)
            $outside = Join-Path $script:FixtureRoot 'outside-payload.txt'; [IO.File]::WriteAllText($outside, 'untouched')
            $payloadLink = Join-Path $game 'appdata0.rpf'
            New-Item -ItemType SymbolicLink -Path $payloadLink -Target $outside -ErrorAction Stop | Out-Null
            try {
                Assert-Throws { Invoke-GtaViDataDownload -RepositoryRoot $script:RepoFixture -TorrentPath $script:ValidTorrent -DownloadRoot $workspace -DownloaderPath $script:DownloaderFixture -DryRun } '*reparse point*'
                Assert-Equal 'untouched' ([IO.File]::ReadAllText($outside))
            }
            finally { Remove-Item -LiteralPath $payloadLink -Force }
        }
        Remove-Item -LiteralPath $link -Force
    }
    else { $script:Skipped += 3; Write-Host 'SKIP three filesystem-link tests: this host did not permit creating a synthetic symbolic link.' }
    if ([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT) {
        Test-Case 'Windows allocation API reads a synthetic local file' {
            $path = Join-Path $script:FixtureRoot 'allocation-fixture.txt'
            [IO.File]::WriteAllText($path, 'synthetic storage fixture')
            $bytes = & $module { param($p) Get-GtaViDownloadAllocatedBytes $p } $path
            Assert-True ($bytes -ge (Get-Item -LiteralPath $path).Length)
            Assert-True ($bytes -lt 1048576)
        }
    }
    else { $script:Skipped++; Write-Host 'SKIP native allocation API check: this host is not Windows.' }
}
finally {
    if (Test-Path -LiteralPath $script:FixtureRoot) { Remove-Item -LiteralPath $script:FixtureRoot -Recurse -Force }
}
Write-Host "Download tests: $script:Passed passed; $script:Failed failed; $script:Skipped skipped."
if ($script:Failed -gt 0) { exit 1 }
exit 0
