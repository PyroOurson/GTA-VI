# SPDX-License-Identifier: MIT
# Copyright (c) 2026 PyroOurson
<#
Offline tests for automatic Start orchestration and the downloader installer.
All packages and game files are small, inert fixtures. Windows, network,
runtime execution, transfer and native-process boundaries are mocked in the
setup module's scope. No upstream executable, game or downloader is run.
#>
#Requires -Version 5.1
[CmdletBinding()]
param([string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot))

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$script:Passed = 0
$script:Failed = 0
$script:CaseNumber = 0
$script:CurrentModule = $null
$script:OriginalLocalAppData = [Environment]::GetEnvironmentVariable('LOCALAPPDATA', 'Process')
$script:FixtureRoot = Join-Path ([IO.Path]::GetTempPath()) ('gta-vi-start-tests-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($script:FixtureRoot)
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Assert-True {
    param([bool]$Value, [string]$Message = 'Expected true')
    if (-not $Value) { throw $Message }
}

function Assert-Equal {
    param($Expected, $Actual, [string]$Message = 'Values differ')
    if ($Expected -cne $Actual) { throw "$Message. Expected [$Expected], got [$Actual]." }
}

function Assert-Rejects {
    param([scriptblock]$Operation, [string]$Pattern = '*')
    $message = $null
    try { & $Operation | Out-Null } catch { $message = $_.Exception.Message }
    if ($null -eq $message) { throw 'Expected rejection, but the operation succeeded.' }
    if ($message -notlike $Pattern) { throw "Unexpected rejection: $message" }
}

function Test-Case {
    param([string]$Name, [scriptblock]$Body)
    try {
        & $Body
        $script:Passed++
        Write-Host "PASS $Name"
    }
    catch {
        $script:Failed++
        Write-Host "FAIL $Name : $($_.Exception.Message)"
    }
    finally {
        if ($script:CurrentModule) {
            Remove-Module $script:CurrentModule -Force -ErrorAction SilentlyContinue
            $script:CurrentModule = $null
        }
    }
}

function Write-TestText {
    param([string]$Path, [string]$Text)
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
    [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding($false)))
}

function Write-TestJson {
    param([string]$Path, $Value)
    Write-TestText $Path ($Value | ConvertTo-Json -Depth 10)
}

function New-TestZip {
    param([string]$Path, [object[]]$Entries)
    $stream = [IO.File]::Open($Path, [IO.FileMode]::CreateNew)
    $archive = New-Object IO.Compression.ZipArchive($stream, [IO.Compression.ZipArchiveMode]::Create, $false)
    try {
        foreach ($item in $Entries) {
            $entry = $archive.CreateEntry($item.Path)
            $writer = New-Object IO.StreamWriter($entry.Open(), (New-Object Text.UTF8Encoding($false)))
            try { $writer.Write([string]$item.Text) } finally { $writer.Dispose() }
        }
    }
    finally { $archive.Dispose(); $stream.Dispose() }
}

function Get-TestHash {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function New-StartFixture {
    $script:CaseNumber++
    $base = Join-Path $script:FixtureRoot ('case-' + $script:CaseNumber)
    $repo = Join-Path $base 'repository'
    $fixture = [pscustomobject]@{
        Base = $base
        Repository = $repo
        LocalAppData = Join-Path $base 'local-state'
        StateRoot = Join-Path $base 'local-state/GTA-VI-Setup'
        GamePath = Join-Path $base 'Existing game & [1]'
        InstallRoot = Join-Path $base 'Runtime & [2]'
        DownloadRoot = Join-Path $base 'Download workspace & [3]'
        TorrentPath = Join-Path $repo 'inputs/game-data.torrent'
        ExecutablePath = Join-Path $repo 'inputs/game_scarlett_master.exe'
        ToolArchive = Join-Path $base 'synthetic-downloader.zip'
        RuntimeArchive = Join-Path $repo 'bundled/tequila-win64-v0.7.1.zip'
    }
    [void][IO.Directory]::CreateDirectory((Join-Path $repo 'config'))
    [void][IO.Directory]::CreateDirectory((Join-Path $repo 'inputs'))
    [void][IO.Directory]::CreateDirectory((Join-Path $repo 'bundled'))
    $upstream = Get-Content -LiteralPath (Join-Path $RepositoryRoot 'config/upstream.json') -Raw | ConvertFrom-Json
    New-TestZip $fixture.RuntimeArchive @(
        @{ Path = 'tequila.exe'; Text = 'INERT TEST FIXTURE, NOT A PROGRAM' },
        @{ Path = 'tequila-launcher.exe'; Text = 'INERT TEST FIXTURE, NOT A PROGRAM' },
        @{ Path = 'scripts/get-runtimes.ps1'; Text = "throw 'A test must mock the runtime execution boundary.'" },
        @{ Path = 'LICENSE'; Text = 'Synthetic fixture notice.' }
    )
    $upstream.archive.sha256 = Get-TestHash $fixture.RuntimeArchive
    $upstream.archive.sizeBytes = (Get-Item -LiteralPath $fixture.RuntimeArchive).Length
    $sums = Join-Path $repo $upstream.checksums.bundledPath
    Write-TestText $sums ($upstream.archive.sha256 + "  tequila-win64.zip`n")
    $upstream.checksums.sha256 = Get-TestHash $sums
    Write-TestJson (Join-Path $repo 'config/upstream.json') $upstream

    Write-TestText $fixture.TorrentPath 'Synthetic transfer descriptor. Never used on a network.'
    $header = New-Object byte[] 64
    $header[0] = 77
    $header[1] = 90
    [IO.File]::WriteAllBytes($fixture.ExecutablePath, $header)
    $inputs = [pscustomobject]@{
        schemaVersion = 1
        downloadBytes = 16
        fileCount = 2
        torrent = [pscustomobject]@{
            relativePath = 'inputs/game-data.torrent'
            sha256 = Get-TestHash $fixture.TorrentPath
            sizeBytes = (Get-Item -LiteralPath $fixture.TorrentPath).Length
        }
        executable = [pscustomobject]@{
            relativePath = 'inputs/game_scarlett_master.exe'
            sha256 = Get-TestHash $fixture.ExecutablePath
            sizeBytes = (Get-Item -LiteralPath $fixture.ExecutablePath).Length
        }
    }
    Write-TestJson (Join-Path $repo 'config/game-inputs.json') $inputs

    $downloader = Get-Content -LiteralPath (Join-Path $RepositoryRoot 'config/downloader.json') -Raw | ConvertFrom-Json
    $toolText = 'INERT DOWNLOADER FIXTURE, NOT A PROGRAM'
    New-TestZip $fixture.ToolArchive @(
        @{ Path = $downloader.executable.relativePath; Text = $toolText },
        @{ Path = 'aria2-1.37.0-win-64bit-build1/COPYING'; Text = 'Synthetic fixture notice.' }
    )
    $downloader.archive.sha256 = Get-TestHash $fixture.ToolArchive
    $downloader.archive.sizeBytes = (Get-Item -LiteralPath $fixture.ToolArchive).Length
    $toolBytes = [Text.Encoding]::UTF8.GetBytes($toolText)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $downloader.executable.sha256 = [BitConverter]::ToString($sha.ComputeHash($toolBytes)).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
    $downloader.executable.sizeBytes = $toolBytes.Length
    Write-TestJson (Join-Path $repo 'config/downloader.json') $downloader

    [Environment]::SetEnvironmentVariable('LOCALAPPDATA', $fixture.LocalAppData, 'Process')
    $script:CurrentModule = Import-Module (Join-Path $RepositoryRoot 'scripts/GtaViSetup.psm1') -Force -PassThru
    return $fixture
}

function New-SyntheticGame {
    param($Fixture, [string]$Path = $Fixture.GamePath)
    Write-TestText (Join-Path $Path 'appdata0.rpf') 'data-one'
    Write-TestText (Join-Path $Path 'data/ttdb/graphics/ttdb_graphics.ttpf') 'data-two'
    [IO.File]::Copy($Fixture.ExecutablePath, (Join-Path $Path 'game_scarlett_master.exe'), $false)
}

function Set-SavedGame {
    param($Fixture)
    New-SyntheticGame $Fixture
    Write-TestJson (Join-Path $Fixture.StateRoot 'tequila-settings.json') ([pscustomobject]@{
        schemaVersion = 1
        gamePath = $Fixture.GamePath
        installRoot = $Fixture.InstallRoot
        resolution = '1920x1080'
        frameRate = 75
        console = 'series-s'
    })
}

function Set-StartBoundaries {
    param($Fixture)
    $state = @{
        Fixture = $Fixture
        Events = (New-Object Collections.ArrayList)
        NetworkCalls = 0
        ProcessCalls = 0
        DataCalls = 0
        RuntimeCalls = 0
        SaveCalls = 0
        ImportCalls = 0
        AllowDownloaderFetch = $false
        FailTransfer = $false
        FailRuntimes = $false
        OmitRuntimeFiles = $false
        FailSave = $false
        FailPreflight = $false
        FailVisualCpp = $false
        PreflightCalls = 0
        GraphicsPreflightCalls = 0
        VisualCppCalls = 0
        MismatchInventory = $false
        LastPlan = $null
    }
    & $script:CurrentModule {
        param($qa)
        $script:StartQa = $qa
        $script:StartQaOriginalSave = ${function:Save-GtaViConfiguration}
        Set-Item Function:script:Assert-GtaViWindows -Value {
            param([switch]$RequireGraphics)
            $script:StartQa.PreflightCalls++
            if ($RequireGraphics) { $script:StartQa.GraphicsPreflightCalls++ }
            if ($script:StartQa.FailPreflight) { throw 'SYNTHETIC_UNSUPPORTED_HARDWARE' }
        }
        Set-Item Function:script:Install-GtaViVisualCppRuntime -Value {
            param([string]$RepositoryRoot)
            $script:StartQa.VisualCppCalls++
            if ($script:StartQa.FailVisualCpp) { throw 'SYNTHETIC_VISUAL_CPP_FAILURE' }
        }
        Set-Item Function:script:Receive-GtaViPinnedFile -Value {
            param($Uri, $Destination, $ExpectedSha256, $ExpectedSize, $MaximumSize)
            $script:StartQa.NetworkCalls++
            [void]$script:StartQa.Events.Add('fetch-downloader')
            if (-not $script:StartQa.AllowDownloaderFetch) { throw 'UNEXPECTED_NETWORK_BOUNDARY' }
            $pin = Get-GtaViDownloaderManifest $script:StartQa.Fixture.Repository
            if ([string]$Uri -cne $pin.archive.url -or $ExpectedSha256 -cne $pin.archive.sha256 -or
                [long]$ExpectedSize -ne [long]$pin.archive.sizeBytes) { throw 'Unexpected download request.' }
            [IO.File]::Copy($script:StartQa.Fixture.ToolArchive, $Destination, $false)
        }
        Set-Item Function:script:Import-Module -Value {
            [CmdletBinding()]
            param([Parameter(Position = 0)][string]$Name, [switch]$Force)
            if ([IO.Path]::GetFileName($Name) -cne 'GtaViDownload.psm1') { throw 'Unexpected module import.' }
            $script:StartQa.ImportCalls++
        }
        Set-Item Function:script:Get-GtaViTorrentInfo -Value {
            param([string]$Path)
            $pin = Get-GtaViInputManifest $script:StartQa.Fixture.Repository
            $bytes = [long]$pin.downloadBytes
            if ($script:StartQa.MismatchInventory) { $bytes++ }
            return [pscustomobject]@{ TotalBytes = $bytes; Files = @('appdata0.rpf', 'data/ttdb/graphics/ttdb_graphics.ttpf') }
        }
        Set-Item Function:script:Invoke-GtaViDataDownload -Value {
            param($RepositoryRoot, $TorrentPath, $DownloadRoot, $DownloaderPath)
            $script:StartQa.DataCalls++
            [void]$script:StartQa.Events.Add('download-data')
            if ($script:StartQa.FailTransfer) { throw 'SYNTHETIC_TRANSFER_FAILURE' }
            if (-not (Test-Path -LiteralPath $DownloaderPath -PathType Leaf)) { throw 'Downloader installer did not supply a file.' }
            $game = Join-Path $DownloadRoot 'Payload & [4]'
            [void][IO.Directory]::CreateDirectory((Join-Path $game 'data/ttdb/graphics'))
            [IO.File]::WriteAllText((Join-Path $game 'appdata0.rpf'), 'data-one')
            [IO.File]::WriteAllText((Join-Path $game 'data/ttdb/graphics/ttdb_graphics.ttpf'), 'data-two')
            return $game
        }
        Set-Item Function:script:Invoke-GtaViRuntimes -Value {
            param($InstallRoot, $Manifest)
            $script:StartQa.RuntimeCalls++
            [void]$script:StartQa.Events.Add('runtimes')
            if ($script:StartQa.FailRuntimes) { throw 'SYNTHETIC_RUNTIME_FAILURE' }
            if (-not $script:StartQa.OmitRuntimeFiles) {
                foreach ($relative in @(
                    'D3D12/D3D12Core.dll', 'dlss/nvngx_dlss.dll', 'SDL3.dll',
                    'streamline/sl.interposer.dll', 'streamline/sl.common.dll', 'streamline/sl.dlss_g.dll',
                    'streamline/sl.reflex.dll', 'streamline/sl.pcl.dll', 'streamline/nvngx_dlssg.dll'
                )) {
                    $path = Join-Path $InstallRoot $relative
                    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
                    [IO.File]::WriteAllText($path, 'INERT LIBRARY FIXTURE')
                }
            }
        }
        Set-Item Function:script:Save-GtaViConfiguration -Value {
            param($Configuration)
            $script:StartQa.SaveCalls++
            [void]$script:StartQa.Events.Add('save')
            if ($script:StartQa.FailSave) { throw 'SYNTHETIC_SAVE_FAILURE' }
            & $script:StartQaOriginalSave $Configuration
        }
        Set-Item Function:script:Invoke-GtaViProcess -Value {
            param($Plan)
            $script:StartQa.ProcessCalls++
            [void]$script:StartQa.Events.Add('launch')
            $script:StartQa.LastPlan = $Plan
            $settings = Join-Path (Get-GtaViStateRoot) 'tequila-settings.json'
            if (-not (Test-Path -LiteralPath $settings -PathType Leaf)) { throw 'Launch occurred before settings were saved.' }
            $saved = Get-Content -LiteralPath $settings -Raw | ConvertFrom-Json
            if ($Plan.Arguments[1] -cne (Join-Path $saved.gamePath 'game_scarlett_master.exe')) {
                throw 'Launch path does not match saved configuration.'
            }
        }
    } $state
    return $state
}

function Get-FixtureSnapshot {
    param([string]$Path)
    $items = @(Get-ChildItem -LiteralPath $Path -Force -Recurse | Sort-Object FullName | ForEach-Object {
        if ($_.PSIsContainer) { 'D|' + $_.FullName }
        else { 'F|' + $_.FullName + '|' + $_.Length + '|' + (Get-TestHash $_.FullName) }
    })
    return ($items -join "`n")
}

try {
    Test-Case 'Start DryRun leaves files, network, process and environment unchanged' {
        $f = New-StartFixture
        Remove-Item -LiteralPath (Join-Path $f.Repository 'inputs') -Recurse -Force
        $qa = Set-StartBoundaries $f
        $before = Get-FixtureSnapshot $f.Base
        $location = (Get-Location).Path
        $resolution = [Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process')
        $plan = Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot -DryRun | ConvertFrom-Json
        Assert-True $plan.DryRun
        Assert-Equal 'Start' $plan.Action
        Assert-Equal 16 $plan.DownloadBytes
        Assert-Equal $f.DownloadRoot $plan.DownloadRoot
        Assert-Equal $before (Get-FixtureSnapshot $f.Base)
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal 0 $qa.ImportCalls
        Assert-Equal 0 $qa.PreflightCalls
        Assert-Equal 0 $qa.VisualCppCalls
        Assert-Equal $location (Get-Location).Path
        Assert-Equal $resolution ([Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process'))
    }

    Test-Case 'Saved complete game prepares runtimes, saves settings and launches exactly once' {
        $f = New-StartFixture
        Set-SavedGame $f
        Remove-Item -LiteralPath (Join-Path $f.Repository 'inputs') -Recurse -Force
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal 'runtimes,save,launch' ($qa.Events -join ',')
        Assert-Equal 1 $qa.ProcessCalls
        Assert-Equal 0 $qa.NetworkCalls
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 0 $qa.ImportCalls
        Assert-Equal 2 $qa.GraphicsPreflightCalls
        Assert-Equal '1920x1080' $qa.LastPlan.Environment.LARP_RESOLUTION
        Assert-Equal '75' $qa.LastPlan.Environment.LARP_FRAME_RATE
        Assert-Equal (Join-Path $f.GamePath 'game_scarlett_master.exe') $qa.LastPlan.Arguments[1]
        Assert-True (Test-Path -LiteralPath (Join-Path $f.InstallRoot '.gta-vi-upstream.zip'))
    }

    Test-Case 'A repeated Start reuses installed dependencies and launches once per request' {
        $f = New-StartFixture
        Set-SavedGame $f
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal 'runtimes,save,launch,save,launch' ($qa.Events -join ',')
        Assert-Equal 1 $qa.RuntimeCalls
        Assert-Equal 2 $qa.ProcessCalls
        Assert-Equal 0 $qa.NetworkCalls
    }

    Test-Case 'Legacy Vodka settings import game and display options without reusing its installation or changing its files' {
        $f = New-StartFixture
        Set-SavedGame $f
        $legacySettings = Join-Path $f.StateRoot 'settings.json'
        [IO.File]::Move((Join-Path $f.StateRoot 'tequila-settings.json'), $legacySettings)
        $legacyHash = Get-TestHash $legacySettings
        Write-TestText (Join-Path $f.InstallRoot 'legacy-save.sav') 'KEEP VODKA SAVE'
        $legacyInstallSnapshot = Get-FixtureSnapshot $f.InstallRoot
        Remove-Item -LiteralPath (Join-Path $f.Repository 'inputs') -Recurse -Force
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal $legacyHash (Get-TestHash $legacySettings)
        Assert-Equal $legacyInstallSnapshot (Get-FixtureSnapshot $f.InstallRoot)
        $expectedInstall = Join-Path $f.StateRoot 'versions/tequila/v0.7.1'
        Assert-Equal (Join-Path $expectedInstall 'tequila.exe') $qa.LastPlan.Executable
        Assert-Equal '1920x1080' $qa.LastPlan.Environment.LARP_RESOLUTION
        Assert-Equal '75' $qa.LastPlan.Environment.LARP_FRAME_RATE
        Assert-Equal 'classic' $qa.LastPlan.Environment.LARP_ENGINE
        Assert-Equal (Join-Path $f.StateRoot 'tequila/data') $qa.LastPlan.Environment.LARP_DATA_DIR
        Assert-Equal (Join-Path $f.StateRoot 'tequila/cache') $qa.LastPlan.Environment.LARP_CACHE_DIR
        Assert-Equal 0 $qa.DataCalls
    }

    Test-Case 'The optional GUI uses the same isolated Classic environment as the CMD launcher' {
        $f = New-StartFixture
        Set-SavedGame $f
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        & $script:CurrentModule {
            Set-Item Function:script:Invoke-GtaViProcess -Value {
                param($Plan)
                $script:StartQa.ProcessCalls++
                $script:StartQa.LastPlan = $Plan
            }
        }
        Invoke-GtaViAction -Action Launcher -RepositoryRoot $f.Repository
        Assert-Equal (Join-Path $f.InstallRoot 'tequila-launcher.exe') $qa.LastPlan.Executable
        Assert-Equal 0 $qa.LastPlan.Arguments.Count
        Assert-Equal 'classic' $qa.LastPlan.Environment.LARP_ENGINE
        Assert-Equal (Join-Path $f.StateRoot 'tequila/data') $qa.LastPlan.Environment.LARP_DATA_DIR
        Assert-Equal (Join-Path $f.StateRoot 'tequila/cache') $qa.LastPlan.Environment.LARP_CACHE_DIR
        Assert-Equal $f.GamePath $qa.LastPlan.Environment.LARP_GAME_DIR
    }

    Test-Case 'New Tequila settings take priority and leave a malformed legacy settings file unread' {
        $f = New-StartFixture
        Set-SavedGame $f
        $legacySettings = Join-Path $f.StateRoot 'settings.json'
        Write-TestText $legacySettings '{ malformed legacy fixture'
        $legacyHash = Get-TestHash $legacySettings
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal $legacyHash (Get-TestHash $legacySettings)
        Assert-Equal (Join-Path $f.InstallRoot 'tequila.exe') $qa.LastPlan.Executable
        Assert-Equal 1 $qa.ProcessCalls
    }

    Test-Case 'An explicit complete game recovers from malformed legacy settings without changing them' {
        $f = New-StartFixture
        New-SyntheticGame $f
        $legacySettings = Join-Path $f.StateRoot 'settings.json'
        $legacyPending = Join-Path $f.StateRoot 'pending-download.json'
        Write-TestText $legacySettings '{ malformed legacy fixture'
        Write-TestText $legacyPending '{ malformed legacy pending fixture'
        $settingsHash = Get-TestHash $legacySettings
        $pendingHash = Get-TestHash $legacyPending
        Remove-Item -LiteralPath (Join-Path $f.Repository 'inputs') -Recurse -Force
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -GamePath $f.GamePath -InstallRoot $f.InstallRoot
        Assert-Equal $settingsHash (Get-TestHash $legacySettings)
        Assert-Equal $pendingHash (Get-TestHash $legacyPending)
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 1 $qa.ProcessCalls
    }

    Test-Case 'An explicit complete game can replace invalid Tequila settings with verified configuration' {
        $f = New-StartFixture
        New-SyntheticGame $f
        Write-TestText (Join-Path $f.StateRoot 'tequila-settings.json') '{ malformed Tequila fixture'
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -GamePath $f.GamePath -InstallRoot $f.InstallRoot
        $saved = Get-Content -LiteralPath (Join-Path $f.StateRoot 'tequila-settings.json') -Raw | ConvertFrom-Json
        Assert-Equal $f.GamePath $saved.gamePath
        Assert-Equal $f.InstallRoot $saved.installRoot
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 1 $qa.ProcessCalls
    }

    Test-Case 'Unsupported hardware stops before inputs, transfer, installers or state changes' {
        $f = New-StartFixture
        $qa = Set-StartBoundaries $f
        $qa.FailPreflight = $true
        $before = Get-FixtureSnapshot $f.Base
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository } '*SYNTHETIC_UNSUPPORTED_HARDWARE*'
        Assert-Equal $before (Get-FixtureSnapshot $f.Base)
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal 0 $qa.VisualCppCalls
    }

    Test-Case 'A Visual C++ prerequisite failure prevents the large transfer and later stages' {
        $f = New-StartFixture
        $qa = Set-StartBoundaries $f
        $qa.FailVisualCpp = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -DownloadRoot $f.DownloadRoot } '*SYNTHETIC_VISUAL_CPP_FAILURE*'
        Assert-Equal 1 $qa.VisualCppCalls
        Assert-Equal 0 $qa.NetworkCalls
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 0 $qa.RuntimeCalls
        Assert-Equal 0 $qa.SaveCalls
        Assert-Equal 0 $qa.ProcessCalls
    }

    Test-Case 'Custom transfer choices survive a prerequisite interruption and resume from the plain CMD action' {
        $f = New-StartFixture
        $inputRoot = Join-Path $f.Base 'Custom inputs & [6]'
        [void][IO.Directory]::CreateDirectory($inputRoot)
        $torrent = Join-Path $inputRoot 'selected.torrent'
        $executable = Join-Path $inputRoot 'selected.exe'
        [IO.File]::Move($f.TorrentPath, $torrent)
        [IO.File]::Move($f.ExecutablePath, $executable)
        $qa = Set-StartBoundaries $f
        $qa.FailVisualCpp = $true
        Assert-Rejects {
            Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -DownloadRoot $f.DownloadRoot -TorrentPath $torrent -ExecutablePath $executable
        } '*SYNTHETIC_VISUAL_CPP_FAILURE*'
        $pending = Get-Content -LiteralPath (Join-Path $f.StateRoot 'tequila-pending-download.json') -Raw | ConvertFrom-Json
        Assert-Equal $f.DownloadRoot $pending.downloadRoot
        Assert-Equal $torrent $pending.torrentPath
        Assert-Equal $executable $pending.executablePath
        Assert-Equal 0 $qa.DataCalls
        $qa.FailVisualCpp = $false
        $qa.AllowDownloaderFetch = $true
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal 1 $qa.DataCalls
        Assert-Equal (Join-Path $f.DownloadRoot 'Payload & [4]/game_scarlett_master.exe') $qa.LastPlan.Arguments[1]
        Assert-Equal 1 $qa.ProcessCalls
    }

    Test-Case 'Legacy pending transfer resumes once and remains unchanged after Tequila completion' {
        $f = New-StartFixture
        $legacyPending = Join-Path $f.StateRoot 'pending-download.json'
        $inputs = Get-Content -LiteralPath (Join-Path $f.Repository 'config/game-inputs.json') -Raw | ConvertFrom-Json
        Write-TestJson $legacyPending ([pscustomobject]@{
            schemaVersion=1; downloadRoot=$f.DownloadRoot; torrentPath=$f.TorrentPath; executablePath=$f.ExecutablePath; torrentSha256=$inputs.torrent.sha256
        })
        $legacyHash = Get-TestHash $legacyPending
        $qa = Set-StartBoundaries $f
        $qa.AllowDownloaderFetch = $true
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot
        Assert-Equal 1 $qa.DataCalls
        Assert-Equal $legacyHash (Get-TestHash $legacyPending)
        Assert-True (-not (Test-Path -LiteralPath (Join-Path $f.StateRoot 'tequila-pending-download.json')))
        Assert-Equal (Join-Path $f.DownloadRoot 'Payload & [4]/game_scarlett_master.exe') $qa.LastPlan.Arguments[1]
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal 1 $qa.DataCalls
        Assert-Equal 2 $qa.ProcessCalls
        Assert-Equal $legacyHash (Get-TestHash $legacyPending)
    }

    Test-Case 'Synthetic download installs a pinned downloader then copies, configures and launches' {
        $f = New-StartFixture
        $qa = Set-StartBoundaries $f
        $qa.AllowDownloaderFetch = $true
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot
        Assert-Equal 'fetch-downloader,download-data,runtimes,save,launch' ($qa.Events -join ',')
        Assert-Equal 1 $qa.ProcessCalls
        Assert-Equal 1 $qa.DataCalls
        $game = Join-Path $f.DownloadRoot 'Payload & [4]'
        Assert-Equal (Get-TestHash $f.ExecutablePath) (Get-TestHash (Join-Path $game 'game_scarlett_master.exe'))
        $saved = Get-Content -LiteralPath (Join-Path $f.StateRoot 'tequila-settings.json') -Raw | ConvertFrom-Json
        Assert-Equal $game $saved.gamePath
        $toolParent = Join-Path $f.StateRoot 'downloaders'
        Assert-Equal 0 @(Get-ChildItem -LiteralPath $toolParent -Directory -Force | Where-Object { $_.Name -like '.aria2-stage-*' }).Count
    }

    Test-Case 'An incomplete saved game stops before downloading, saving or launching' {
        $f = New-StartFixture
        Set-SavedGame $f
        Remove-Item -LiteralPath (Join-Path $f.GamePath 'appdata0.rpf') -Force
        $qa = Set-StartBoundaries $f
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository } '*selected game folder is incomplete*'
        Assert-Equal 0 $qa.Events.Count
    }

    Test-Case 'A missing input stops before downloader installation or game launch' {
        $f = New-StartFixture
        Remove-Item -LiteralPath $f.TorrentPath -Force
        $qa = Set-StartBoundaries $f
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*descriptor is missing*'
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal 0 $qa.ImportCalls
        Assert-True (-not (Test-Path -LiteralPath $f.StateRoot))
    }

    Test-Case 'A changed input executable stops before downloader installation or game launch' {
        $f = New-StartFixture
        Write-TestText $f.ExecutablePath 'changed fixture'
        $qa = Set-StartBoundaries $f
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*differs from the recorded package*'
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal 0 $qa.ImportCalls
    }

    Test-Case 'A descriptor inventory mismatch stops before download or launch' {
        $f = New-StartFixture
        $qa = Set-StartBoundaries $f
        $qa.MismatchInventory = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*expected data inventory*'
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal 1 $qa.ImportCalls
    }

    Test-Case 'A failed data transfer prevents runtime setup, save and launch' {
        $f = New-StartFixture
        $qa = Set-StartBoundaries $f
        $qa.AllowDownloaderFetch = $true
        $qa.FailTransfer = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*SYNTHETIC_TRANSFER_FAILURE*'
        Assert-Equal 'fetch-downloader,download-data' ($qa.Events -join ',')
        Assert-Equal 0 $qa.ProcessCalls
        Assert-Equal 0 $qa.SaveCalls
        Assert-True (-not (Test-Path -LiteralPath $f.InstallRoot))
    }

    Test-Case 'A changed Tequila package prevents runtime execution, save and launch' {
        $f = New-StartFixture
        Set-SavedGame $f
        $before = Get-TestHash (Join-Path $f.StateRoot 'tequila-settings.json')
        [IO.File]::AppendAllText($f.RuntimeArchive, 'changed')
        $qa = Set-StartBoundaries $f
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository }
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal $before (Get-TestHash (Join-Path $f.StateRoot 'tequila-settings.json'))
    }

    Test-Case 'A runtime execution failure preserves settings and prevents launch' {
        $f = New-StartFixture
        Set-SavedGame $f
        $before = Get-TestHash (Join-Path $f.StateRoot 'tequila-settings.json')
        $qa = Set-StartBoundaries $f
        $qa.FailRuntimes = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository } '*SYNTHETIC_RUNTIME_FAILURE*'
        Assert-Equal 'runtimes' ($qa.Events -join ',')
        Assert-Equal 0 $qa.ProcessCalls
        Assert-Equal $before (Get-TestHash (Join-Path $f.StateRoot 'tequila-settings.json'))
    }

    Test-Case 'Missing dependency files after runtime setup still prevent native launch' {
        $f = New-StartFixture
        Set-SavedGame $f
        $qa = Set-StartBoundaries $f
        $qa.OmitRuntimeFiles = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository } '*Missing dependency*'
        Assert-Equal 0 $qa.ProcessCalls
        Assert-Equal 0 $qa.SaveCalls
    }

    Test-Case 'Missing Streamline plugins trigger repair and an incomplete repair cannot save or launch' {
        $f = New-StartFixture
        Set-SavedGame $f
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Remove-Item -LiteralPath (Join-Path $f.InstallRoot 'streamline/sl.reflex.dll') -Force
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal 2 $qa.RuntimeCalls
        Assert-Equal 2 $qa.ProcessCalls
        Assert-True (Test-Path -LiteralPath (Join-Path $f.InstallRoot 'streamline/sl.reflex.dll'))
        Remove-Item -LiteralPath (Join-Path $f.InstallRoot 'streamline/sl.common.dll') -Force
        $qa.OmitRuntimeFiles = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository } '*Missing dependency: streamline/sl.common.dll*'
        Assert-Equal 3 $qa.RuntimeCalls
        Assert-Equal 2 $qa.SaveCalls
        Assert-Equal 2 $qa.ProcessCalls
    }

    Test-Case 'A settings-save failure prevents launch' {
        $f = New-StartFixture
        Set-SavedGame $f
        $qa = Set-StartBoundaries $f
        $qa.FailSave = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository } '*SYNTHETIC_SAVE_FAILURE*'
        Assert-Equal 'runtimes,save' ($qa.Events -join ',')
        Assert-Equal 0 $qa.ProcessCalls
    }

    Test-Case 'An interrupted custom workspace and custom inputs resume on the next plain Start' {
        $f = New-StartFixture
        $inputRoot = Join-Path $f.Base 'Transfer inputs & [5]'
        [void][IO.Directory]::CreateDirectory($inputRoot)
        $torrent = Join-Path $inputRoot 'original.torrent'
        $executable = Join-Path $inputRoot 'original.exe'
        [IO.File]::Move($f.TorrentPath, $torrent)
        [IO.File]::Move($f.ExecutablePath, $executable)
        $qa = Set-StartBoundaries $f
        $qa.AllowDownloaderFetch = $true
        $qa.FailTransfer = $true
        Assert-Rejects {
            Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -DownloadRoot $f.DownloadRoot -TorrentPath $torrent -ExecutablePath $executable
        } '*SYNTHETIC_TRANSFER_FAILURE*'
        $pendingPath = Join-Path $f.StateRoot 'tequila-pending-download.json'
        $pending = Get-Content -LiteralPath $pendingPath -Raw | ConvertFrom-Json
        Assert-Equal $f.DownloadRoot $pending.downloadRoot
        Assert-Equal $torrent $pending.torrentPath
        Assert-Equal $executable $pending.executablePath
        Assert-Equal 0 $qa.SaveCalls
        Assert-Equal 0 $qa.ProcessCalls

        $qa.FailTransfer = $false
        $qa.AllowDownloaderFetch = $false
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository
        Assert-Equal 'fetch-downloader,download-data,download-data,runtimes,save,launch' ($qa.Events -join ',')
        Assert-Equal 1 $qa.NetworkCalls
        Assert-Equal 2 $qa.DataCalls
        Assert-Equal 1 $qa.ProcessCalls
        $game = Join-Path $f.DownloadRoot 'Payload & [4]'
        $saved = Get-Content -LiteralPath (Join-Path $f.StateRoot 'tequila-settings.json') -Raw | ConvertFrom-Json
        Assert-Equal $game $saved.gamePath
        Assert-Equal (Get-TestHash $executable) (Get-TestHash (Join-Path $game 'game_scarlett_master.exe'))
        Assert-True (-not (Test-Path -LiteralPath $pendingPath))
    }

    Test-Case 'An explicit complete GamePath bypasses pending settings and needs no download inputs' {
        $f = New-StartFixture
        Set-SavedGame $f
        $pendingPath = Join-Path $f.StateRoot 'tequila-pending-download.json'
        Write-TestText $pendingPath 'Malformed pending fixture that must not be read for an explicit GamePath.'
        $pendingHash = Get-TestHash $pendingPath
        Remove-Item -LiteralPath (Join-Path $f.Repository 'inputs') -Recurse -Force
        $qa = Set-StartBoundaries $f
        Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -GamePath $f.GamePath
        Assert-Equal 'runtimes,save,launch' ($qa.Events -join ',')
        Assert-Equal 1 $qa.ProcessCalls
        Assert-Equal 0 $qa.NetworkCalls
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 0 $qa.ImportCalls
        Assert-Equal $pendingHash (Get-TestHash $pendingPath)
        Assert-Equal (Join-Path $f.GamePath 'game_scarlett_master.exe') $qa.LastPlan.Arguments[1]
    }

    Test-Case 'EXE copying refuses a different target and preserves its bytes' {
        $f = New-StartFixture
        New-SyntheticGame $f
        $destination = Join-Path $f.GamePath 'game_scarlett_master.exe'
        Write-TestText $destination 'different existing file'
        $before = Get-TestHash $destination
        $pin = Get-Content -LiteralPath (Join-Path $f.Repository 'config/game-inputs.json') -Raw | ConvertFrom-Json
        Assert-Rejects {
            & $script:CurrentModule { param($source, $game, $entry) Copy-GtaViGameExecutable $source $game $entry } $f.ExecutablePath $f.GamePath $pin.executable
        } '*different game executable already exists*'
        Assert-Equal $before (Get-TestHash $destination)
    }

    Test-Case 'EXE copying accepts an identical target without replacing it' {
        $f = New-StartFixture
        New-SyntheticGame $f
        $destination = Join-Path $f.GamePath 'game_scarlett_master.exe'
        $stamp = [datetime]::SpecifyKind([datetime]'2020-01-02T03:04:05', [DateTimeKind]::Utc)
        [IO.File]::SetLastWriteTimeUtc($destination, $stamp)
        $pin = Get-Content -LiteralPath (Join-Path $f.Repository 'config/game-inputs.json') -Raw | ConvertFrom-Json
        & $script:CurrentModule { param($source, $game, $entry) Copy-GtaViGameExecutable $source $game $entry } $f.ExecutablePath $f.GamePath $pin.executable
        Assert-Equal $stamp ([IO.File]::GetLastWriteTimeUtc($destination))
        Assert-Equal (Get-TestHash $f.ExecutablePath) (Get-TestHash $destination)
    }

    Test-Case 'A corrupted cached downloader fails before transfer or process execution' {
        $f = New-StartFixture
        $qa = Set-StartBoundaries $f
        $qa.AllowDownloaderFetch = $true
        $executable = & $script:CurrentModule { param($repo) Install-GtaViDownloader $repo } $f.Repository
        Write-TestText $executable 'changed downloader fixture'
        $qa.NetworkCalls = 0
        $qa.Events.Clear()
        $qa.AllowDownloaderFetch = $false
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*downloader files do not match*'
        Assert-Equal 0 $qa.Events.Count
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 0 $qa.ProcessCalls
        Assert-Equal 'changed downloader fixture' ([IO.File]::ReadAllText($executable))
    }

    Test-Case 'A corrupted downloader download is rejected and its staging directory is cleaned' {
        $f = New-StartFixture
        [IO.File]::AppendAllText($f.ToolArchive, 'changed archive')
        $qa = Set-StartBoundaries $f
        $qa.AllowDownloaderFetch = $true
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*downloader files do not match*'
        Assert-Equal 'fetch-downloader' ($qa.Events -join ',')
        Assert-Equal 0 $qa.DataCalls
        Assert-Equal 0 $qa.ProcessCalls
        $parent = Join-Path $f.StateRoot 'downloaders'
        Assert-True (-not (Test-Path -LiteralPath (Join-Path $parent 'aria2-1.37.0')))
        Assert-Equal 0 @(Get-ChildItem -LiteralPath $parent -Force).Count
    }

    Test-Case 'A downloader manifest with an unapproved origin is rejected before networking' {
        $f = New-StartFixture
        $pinPath = Join-Path $f.Repository 'config/downloader.json'
        $pin = Get-Content -LiteralPath $pinPath -Raw | ConvertFrom-Json
        $pin.archive.url = 'https://example.invalid/downloader.zip'
        Write-TestJson $pinPath $pin
        $qa = Set-StartBoundaries $f
        Assert-Rejects { Invoke-GtaViAction -Action Start -RepositoryRoot $f.Repository -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot } '*Downloader URL*'
        Assert-Equal 0 $qa.Events.Count
    }

    Test-Case 'The public entry script accepts Start and preserves an offline dry run' {
        $f = New-StartFixture
        $before = Get-FixtureSnapshot $f.Base
        $plan = & (Join-Path $RepositoryRoot 'GTA-VI.ps1') -Action Start -InstallRoot $f.InstallRoot -DownloadRoot $f.DownloadRoot -TorrentPath $f.TorrentPath -ExecutablePath $f.ExecutablePath -DryRun | ConvertFrom-Json
        Assert-Equal 'Start' $plan.Action
        Assert-True $plan.DryRun
        Assert-Equal $f.TorrentPath $plan.TorrentPath
        Assert-Equal $f.ExecutablePath $plan.ExecutablePath
        Assert-Equal $before (Get-FixtureSnapshot $f.Base)
    }
}
finally {
    if ($script:CurrentModule) { Remove-Module $script:CurrentModule -Force -ErrorAction SilentlyContinue }
    if ($null -eq $script:OriginalLocalAppData) {
        [Environment]::SetEnvironmentVariable('LOCALAPPDATA', [NullString]::Value, 'Process')
    }
    else { [Environment]::SetEnvironmentVariable('LOCALAPPDATA', $script:OriginalLocalAppData, 'Process') }
    if (Test-Path -LiteralPath $script:FixtureRoot) { Remove-Item -LiteralPath $script:FixtureRoot -Recurse -Force }
}

Write-Host "Start tests: $script:Passed passed; $script:Failed failed."
if ($script:Failed -gt 0) { exit 1 }
exit 0
