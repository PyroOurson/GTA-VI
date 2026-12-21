# SPDX-License-Identifier: MIT
<#
Offline regression tests for the original setup toolkit.
Requires PowerShell 5.1 or later. Does not download or execute VODKA or game files.
#>
[CmdletBinding()]
param(
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$script:Passed = 0
$script:Failed = 0

function Assert-True {
    param([bool]$Value, [string]$Message = 'Expected true')
    if (-not $Value) { throw $Message }
}

function Assert-Equal {
    param($Expected, $Actual, [string]$Message = 'Values differ')
    if ($Expected -cne $Actual) {
        throw "$Message. Expected [$Expected], got [$Actual]."
    }
}

function Assert-Throws {
    param([scriptblock]$Operation)
    $threw = $false
    try { & $Operation | Out-Null } catch { $threw = $true }
    if (-not $threw) { throw 'Expected the operation to reject this input.' }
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
}

function New-TestZip {
    param([string]$Path, [object[]]$Entries)
    $stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::CreateNew)
    $archive = New-Object System.IO.Compression.ZipArchive(
        $stream, [System.IO.Compression.ZipArchiveMode]::Create, $false
    )
    try {
        foreach ($item in $Entries) {
            $entry = $archive.CreateEntry($item.Path)
            if ($item.ContainsKey('Attributes')) { $entry.ExternalAttributes = $item.Attributes }
            if (-not $item.Path.EndsWith('/')) {
                $writer = New-Object System.IO.StreamWriter($entry.Open())
                try { $writer.Write([string]$item.Text) } finally { $writer.Dispose() }
            }
        }
    }
    finally { $archive.Dispose(); $stream.Dispose() }
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

Test-Case 'Original PowerShell source parses without errors' {
    $vendorPrefix = [IO.Path]::GetFullPath((Join-Path $RepositoryRoot 'third_party')) + [IO.Path]::DirectorySeparatorChar
    $sourceFiles = @(Get-ChildItem -LiteralPath $RepositoryRoot -Recurse -File |
        Where-Object { $_.Extension -in @('.ps1', '.psm1') -and
            -not $_.FullName.StartsWith($vendorPrefix, [StringComparison]::OrdinalIgnoreCase) })
    Assert-True ($sourceFiles.Count -ge 3) 'Expected entry script, module and tests.'
    foreach ($file in $sourceFiles) {
        $tokens = $null
        $errors = $null
        [System.Management.Automation.Language.Parser]::ParseFile(
            $file.FullName, [ref]$tokens, [ref]$errors
        ) | Out-Null
        if ($errors.Count -gt 0) {
            throw "$($file.Name): $($errors[0].Message)"
        }
    }
}

if ($script:Failed -gt 0) { exit 1 }
Import-Module (Join-Path $RepositoryRoot 'scripts/GtaViSetup.psm1') -Force

$script:FixtureRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('gta-vi-tests-' + [guid]::NewGuid().ToString('N'))
[System.IO.Directory]::CreateDirectory($script:FixtureRoot) | Out-Null

try {
    Test-Case 'Pinned release manifest loads' {
        $manifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
        Assert-Equal 'v0.8.1' $manifest.version
        Assert-Equal 'skuza-oss/vodka' $manifest.project
        Assert-Equal 24866132 $manifest.archive.sizeBytes
    }

    Test-Case 'SHA-256 check accepts the exact bytes' {
        $path = Join-Path $script:FixtureRoot 'hash fixture.txt'
        [System.IO.File]::WriteAllText($path, 'abc', (New-Object System.Text.UTF8Encoding($false)))
        Assert-True (Test-GtaViChecksum -Path $path -ExpectedSha256 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad')
    }

    Test-Case 'SHA-256 check rejects changed bytes' {
        $path = Join-Path $script:FixtureRoot 'changed.txt'
        [System.IO.File]::WriteAllText($path, 'abcd', (New-Object System.Text.UTF8Encoding($false)))
        Assert-True (-not (Test-GtaViChecksum -Path $path -ExpectedSha256 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'))
    }

    Test-Case 'Missing file does not pass a checksum check' {
        Assert-True (-not (Test-GtaViChecksum -Path (Join-Path $script:FixtureRoot 'absent') -ExpectedSha256 ('0' * 64)))
    }

    Test-Case 'Malformed expected checksum is rejected' {
        Assert-Throws { Test-GtaViChecksum -Path (Join-Path $script:FixtureRoot 'absent') -ExpectedSha256 'not-a-sha256' }
    }

    foreach ($downloadUri in @(
        'https://github.com/skuza-oss/vodka/releases/download/v0.8.1/vodka-win64.zip',
        'https://objects.githubusercontent.com/fixture',
        'https://release-assets.githubusercontent.com/fixture?signature=example'
    )) {
        Test-Case "Accept approved HTTPS origin: $downloadUri" {
            Assert-True (Test-GtaViDownloadUri -Uri ([uri]$downloadUri))
        }
    }

    foreach ($downloadUri in @(
        'http://github.com/fixture', 'https://github.com.example.invalid/fixture',
        'https://example.invalid/fixture', 'https://user:password@github.com/fixture',
        'https://github.com:444/fixture', 'https://github.com/fixture#fragment',
        'file:///tmp/fixture', 'https://127.0.0.1/fixture'
    )) {
        Test-Case "Reject unapproved download origin: $downloadUri" {
            Assert-True (-not (Test-GtaViDownloadUri -Uri ([uri]$downloadUri)))
        }
    }

    Test-Case 'Manifest with another download origin is rejected before networking' {
        $fixtureRepo = Join-Path $script:FixtureRoot 'manifest-origin'
        [System.IO.Directory]::CreateDirectory((Join-Path $fixtureRepo 'config')) | Out-Null
        $manifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
        $manifest.archive.url = 'https://example.invalid/vodka-win64.zip'
        $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $fixtureRepo 'config/upstream.json') -Encoding UTF8
        Assert-Throws { Get-GtaViManifest -RepositoryRoot $fixtureRepo }
    }

    Test-Case 'Manifest with an invalid pinned checksum is rejected' {
        $fixtureRepo = Join-Path $script:FixtureRoot 'manifest-checksum'
        [System.IO.Directory]::CreateDirectory((Join-Path $fixtureRepo 'config')) | Out-Null
        $manifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
        $manifest.archive.sha256 = 'invalid'
        $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $fixtureRepo 'config/upstream.json') -Encoding UTF8
        Assert-Throws { Get-GtaViManifest -RepositoryRoot $fixtureRepo }
    }

    Test-Case 'Oversized release manifest is rejected' {
        $fixtureRepo = Join-Path $script:FixtureRoot 'manifest-size'
        [System.IO.Directory]::CreateDirectory((Join-Path $fixtureRepo 'config')) | Out-Null
        $manifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
        $manifest.archive.sizeBytes = 1073741824
        $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $fixtureRepo 'config/upstream.json') -Encoding UTF8
        Assert-Throws { Get-GtaViManifest -RepositoryRoot $fixtureRepo }
    }

    Test-Case 'Manifest cannot redirect the bundled archive outside the repository' {
        $fixtureRepo = Join-Path $script:FixtureRoot 'manifest-bundle-path'
        [System.IO.Directory]::CreateDirectory((Join-Path $fixtureRepo 'config')) | Out-Null
        $manifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
        $manifest.archive.bundledPath = '../unexpected.zip'
        $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $fixtureRepo 'config/upstream.json') -Encoding UTF8
        Assert-Throws { Get-GtaViManifest -RepositoryRoot $fixtureRepo }
    }

    Test-Case 'Manifest cannot redirect the bundled checksum file to an arbitrary path' {
        $fixtureRepo = Join-Path $script:FixtureRoot 'manifest-bundle-sums'
        [System.IO.Directory]::CreateDirectory((Join-Path $fixtureRepo 'config')) | Out-Null
        $manifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
        $manifest.checksums.bundledPath = 'C:/outside/SHA256SUMS.txt'
        $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $fixtureRepo 'config/upstream.json') -Encoding UTF8
        Assert-Throws { Get-GtaViManifest -RepositoryRoot $fixtureRepo }
    }

    $script:BundleFixtureRepo = Join-Path $script:FixtureRoot 'bundle-fixture'
    [IO.Directory]::CreateDirectory((Join-Path $script:BundleFixtureRepo 'bundled')) | Out-Null
    $script:BundleManifest = Get-GtaViManifest -RepositoryRoot $RepositoryRoot
    $script:BundleFixtureZip = Join-Path $script:BundleFixtureRepo $script:BundleManifest.archive.bundledPath
    $script:BundleFixtureSums = Join-Path $script:BundleFixtureRepo $script:BundleManifest.checksums.bundledPath
    New-TestZip -Path $script:BundleFixtureZip -Entries @(
        @{ Path = 'vodka.exe'; Text = 'inert fixture; not an executable' },
        @{ Path = 'vodka-launcher.exe'; Text = 'inert fixture; not an executable' },
        @{ Path = 'scripts/get-runtimes.ps1'; Text = "throw 'Fixture must not be executed.'" }
    )
    $script:BundleManifest.archive.sha256 = (Get-FileHash -LiteralPath $script:BundleFixtureZip -Algorithm SHA256).Hash.ToLowerInvariant()
    $script:BundleManifest.archive.sizeBytes = (Get-Item -LiteralPath $script:BundleFixtureZip).Length
    [IO.File]::WriteAllText($script:BundleFixtureSums, ($script:BundleManifest.archive.sha256 + "  vodka-win64.zip`n"), (New-Object Text.UTF8Encoding($false)))
    $script:BundleManifest.checksums.sha256 = (Get-FileHash -LiteralPath $script:BundleFixtureSums -Algorithm SHA256).Hash.ToLowerInvariant()
    $module = Get-Module GtaViSetup
    $originalReceiver = & $module { ${function:Receive-GtaViPinnedFile} }
    & $module { Set-Item -Path Function:script:Receive-GtaViPinnedFile -Value { throw 'NETWORK_WAS_CALLED' } }
    try {
        Test-Case 'A complete bundled fixture installs without networking or executing its contents' {
            $install = Join-Path $script:FixtureRoot 'bundled-install'
            & $module { param($destination, $pin, $repo) Install-GtaViRuntime $destination $pin $repo } $install $script:BundleManifest $script:BundleFixtureRepo
            Assert-Equal 'inert fixture; not an executable' ([IO.File]::ReadAllText((Join-Path $install 'vodka.exe')))
            Assert-True (Test-GtaViChecksum (Join-Path $install '.gta-vi-upstream.zip') $script:BundleManifest.archive.sha256)
            Assert-True (Test-Path -LiteralPath (Join-Path $install '.gta-vi-upstream-checksums.txt'))
        }

        Test-Case 'An installed fixture is preserved and verified on a repeated Install' {
            $install = Join-Path $script:FixtureRoot 'bundled-install'
            $sentinel = Join-Path $install 'user-note.txt'
            [IO.File]::WriteAllText($sentinel, 'preserve this')
            & $module { param($destination, $pin, $repo) Install-GtaViRuntime $destination $pin $repo } $install $script:BundleManifest $script:BundleFixtureRepo
            Assert-Equal 'preserve this' ([IO.File]::ReadAllText($sentinel))
        }

        Test-Case 'Modified installed package files are rejected before execution' {
            $install = Join-Path $script:FixtureRoot 'bundled-install'
            [IO.File]::WriteAllText((Join-Path $install 'vodka.exe'), 'altered fixture')
            Assert-Throws { & $module { param($destination, $pin, $repo) Install-GtaViRuntime $destination $pin $repo } $install $script:BundleManifest $script:BundleFixtureRepo }
        }

        Test-Case 'A present corrupted bundle is rejected without network fallback or an installed destination' {
            $install = Join-Path $script:FixtureRoot 'corrupted-bundle-install'
            $pin = $script:BundleManifest | ConvertTo-Json -Depth 8 | ConvertFrom-Json
            $pin.archive.sha256 = '0' * 64
            $message = ''
            try { & $module { param($destination, $manifest, $repo) Install-GtaViRuntime $destination $manifest $repo } $install $pin $script:BundleFixtureRepo }
            catch { $message = $_.Exception.Message }
            Assert-True ($message -like '*bundled file failed SHA-256*') 'The corrupted bundle should fail its local fingerprint check.'
            Assert-True (-not (Test-Path -LiteralPath $install))
            Assert-True (@(Get-ChildItem -LiteralPath $script:FixtureRoot -Directory -Filter '.gta-vi-stage-*').Count -eq 0)
        }

        Test-Case 'A bundle with the wrong pinned size is rejected' {
            $install = Join-Path $script:FixtureRoot 'wrong-size-install'
            $pin = $script:BundleManifest | ConvertTo-Json -Depth 8 | ConvertFrom-Json
            $pin.archive.sizeBytes++
            $message = ''
            try { & $module { param($destination, $manifest, $repo) Install-GtaViRuntime $destination $manifest $repo } $install $pin $script:BundleFixtureRepo }
            catch { $message = $_.Exception.Message }
            Assert-True ($message -like '*pinned release size*')
            Assert-True (-not (Test-Path -LiteralPath $install))
        }

        Test-Case 'A partial bundle does not silently fall back to the network' {
            $repo = Join-Path $script:FixtureRoot 'partial-bundle'
            [IO.Directory]::CreateDirectory((Join-Path $repo 'bundled')) | Out-Null
            [IO.File]::Copy($script:BundleFixtureZip, (Join-Path $repo $script:BundleManifest.archive.bundledPath))
            $install = Join-Path $script:FixtureRoot 'partial-bundle-install'
            $message = ''
            try { & $module { param($destination, $pin, $repository) Install-GtaViRuntime $destination $pin $repository } $install $script:BundleManifest $repo }
            catch { $message = $_.Exception.Message }
            Assert-True ($message -like '*bundled release is incomplete*')
            Assert-True (-not (Test-Path -LiteralPath $install))
        }

        Test-Case 'Missing bundle selects the official download path' {
            $repo = Join-Path $script:FixtureRoot 'no-bundle'
            [IO.Directory]::CreateDirectory($repo) | Out-Null
            $install = Join-Path $script:FixtureRoot 'network-fallback-install'
            $message = ''
            try { & $module { param($destination, $pin, $repository) Install-GtaViRuntime $destination $pin $repository } $install $script:BundleManifest $repo }
            catch { $message = $_.Exception.Message }
            Assert-Equal 'NETWORK_WAS_CALLED' $message
            Assert-True (-not (Test-Path -LiteralPath $install))
        }

        Test-Case 'A checksum file naming the wrong archive cannot approve the bundle' {
            $repo = Join-Path $script:FixtureRoot 'wrong-name-bundle'
            [IO.Directory]::CreateDirectory((Join-Path $repo 'bundled')) | Out-Null
            [IO.File]::Copy($script:BundleFixtureZip, (Join-Path $repo $script:BundleManifest.archive.bundledPath))
            $sums = Join-Path $repo $script:BundleManifest.checksums.bundledPath
            [IO.File]::WriteAllText($sums, ($script:BundleManifest.archive.sha256 + "  other.zip`n"), (New-Object Text.UTF8Encoding($false)))
            $pin = $script:BundleManifest | ConvertTo-Json -Depth 8 | ConvertFrom-Json
            $pin.checksums.sha256 = (Get-FileHash -LiteralPath $sums -Algorithm SHA256).Hash.ToLowerInvariant()
            $install = Join-Path $script:FixtureRoot 'wrong-name-install'
            $message = ''
            try { & $module { param($destination, $manifest, $repository) Install-GtaViRuntime $destination $manifest $repository } $install $pin $repo }
            catch { $message = $_.Exception.Message }
            Assert-True ($message -like '*Published checksums do not match*')
            Assert-True (-not (Test-Path -LiteralPath $install))
        }
    }
    finally {
        & $module { param($receiver) Set-Item -Path Function:script:Receive-GtaViPinnedFile -Value $receiver } $originalReceiver
    }

    foreach ($entryName in @(
        'vodka.exe', 'scripts/get-runtimes.ps1', 'folder with spaces/file.txt',
        'docs/readme[1].txt', 'shaders/test-name_1.hlsl'
    )) {
        Test-Case "Accept ordinary archive path: $entryName" {
            Assert-True (Test-GtaViArchivePath -EntryName $entryName)
        }
    }

    foreach ($entryName in @(
        '../escape.txt', 'safe/../../escape.txt', '..\escape.txt',
        '/absolute.txt', '\absolute.txt', 'C:/absolute.txt', 'C:\absolute.txt',
        '\\server\share\file.txt', '//server/share/file.txt',
        'safe/file.txt:payload', 'safe/CON.txt', 'LPT1', 'aux.dll',
        'safe/trailing.', 'safe/trailing ', 'safe//empty.txt',
        'safe/<bad>.txt', 'safe/question?.txt', 'safe/pipe|name',
        ('safe/' + [char]0 + 'file.txt')
    )) {
        Test-Case "Reject unsafe archive path: $($entryName.Replace([string][char]0, '[NUL]'))" {
            Assert-True (-not (Test-GtaViArchivePath -EntryName $entryName))
        }
    }

    Test-Case 'Ordinary ZIP extracts expected bytes' {
        $zip = Join-Path $script:FixtureRoot 'ordinary.zip'
        $destination = Join-Path $script:FixtureRoot 'ordinary-output'
        New-TestZip -Path $zip -Entries @(
            @{ Path = 'docs/readme.txt'; Text = 'offline fixture' }
        )
        Expand-GtaViArchive -ArchivePath $zip -Destination $destination
        Assert-Equal 'offline fixture' ([System.IO.File]::ReadAllText((Join-Path $destination 'docs/readme.txt')))
    }

    Test-Case 'ZIP traversal never creates a file outside destination' {
        $zip = Join-Path $script:FixtureRoot 'traversal.zip'
        $destination = Join-Path $script:FixtureRoot 'traversal-output'
        New-TestZip -Path $zip -Entries @(@{ Path = '../escaped.txt'; Text = 'blocked' })
        Assert-Throws { Expand-GtaViArchive -ArchivePath $zip -Destination $destination }
        Assert-True (-not (Test-Path -LiteralPath (Join-Path $script:FixtureRoot 'escaped.txt')))
    }

    Test-Case 'ZIP entries colliding on Windows are rejected' {
        $zip = Join-Path $script:FixtureRoot 'collision.zip'
        $destination = Join-Path $script:FixtureRoot 'collision-output'
        New-TestZip -Path $zip -Entries @(
            @{ Path = 'file.txt'; Text = 'one' }, @{ Path = 'FILE.TXT'; Text = 'two' }
        )
        Assert-Throws { Expand-GtaViArchive -ArchivePath $zip -Destination $destination }
    }

    Test-Case 'ZIP symbolic links are rejected' {
        $zip = Join-Path $script:FixtureRoot 'symlink.zip'
        $destination = Join-Path $script:FixtureRoot 'symlink-output'
        New-TestZip -Path $zip -Entries @(
            @{ Path = 'link'; Text = '../outside'; Attributes = -1577123840 }
        )
        Assert-Throws { Expand-GtaViArchive -ArchivePath $zip -Destination $destination }
    }

    Test-Case 'Existing extraction destination is preserved' {
        $zip = Join-Path $script:FixtureRoot 'existing.zip'
        $destination = Join-Path $script:FixtureRoot 'existing-output'
        [System.IO.Directory]::CreateDirectory($destination) | Out-Null
        $sentinel = Join-Path $destination 'user-file.txt'
        [System.IO.File]::WriteAllText($sentinel, 'keep this')
        New-TestZip -Path $zip -Entries @(@{ Path = 'user-file.txt'; Text = 'replacement' })
        Assert-Throws { Expand-GtaViArchive -ArchivePath $zip -Destination $destination }
        Assert-Equal 'keep this' ([System.IO.File]::ReadAllText($sentinel))
    }

    $script:GameFixture = Join-Path $script:FixtureRoot 'Game folder & brackets [1]'
    [System.IO.Directory]::CreateDirectory((Join-Path $script:GameFixture 'data/ttdb/graphics')) | Out-Null
    $header = New-Object byte[] 64
    $header[0] = 77; $header[1] = 90
    [System.IO.File]::WriteAllBytes((Join-Path $script:GameFixture 'game_scarlett_master.exe'), $header)
    [System.IO.File]::WriteAllText((Join-Path $script:GameFixture 'appdata0.rpf'), 'fixture')
    [System.IO.File]::WriteAllText((Join-Path $script:GameFixture 'data/ttdb/graphics/ttdb_graphics.ttpf'), 'fixture')

    Test-Case 'Basic game check accepts fixture layout without executing it' {
        $result = Test-GtaViGame -GamePath $script:GameFixture -RepositoryRoot $RepositoryRoot
        Assert-True $result.Ready
        Assert-True ($result.Note -match '(?i)(not|cannot|doesn.t).*(authentic|safe|malware|complete|integrity)') 'Check must communicate its limited scope.'
    }

    Test-Case 'Missing game data is rejected' {
        $empty = Join-Path $script:FixtureRoot 'empty-game'
        [System.IO.Directory]::CreateDirectory($empty) | Out-Null
        $result = Test-GtaViGame -GamePath $empty -RepositoryRoot $RepositoryRoot
        Assert-True (-not $result.Ready)
    }

    Test-Case 'Game directories inside the source repository are rejected' {
        Assert-Throws { Test-GtaViGame -GamePath $RepositoryRoot -RepositoryRoot $RepositoryRoot }
    }

    Test-Case 'Launch plan preserves spaces and metacharacters as one argument' {
        $install = Join-Path $script:FixtureRoot 'Tool folder & [2]'
        [System.IO.Directory]::CreateDirectory($install) | Out-Null
        $plan = Get-GtaViLaunchPlan -GamePath $script:GameFixture -InstallRoot $install -Resolution '2560x1440' -FrameRate 60 -Console 'series-s'
        Assert-Equal (Join-Path $install 'vodka.exe') $plan.Executable
        Assert-Equal 'run' $plan.Arguments[0]
        Assert-Equal (Join-Path $script:GameFixture 'game_scarlett_master.exe') $plan.Arguments[1]
        Assert-Equal '--execute' $plan.Arguments[2]
        Assert-Equal '--console' $plan.Arguments[3]
        Assert-Equal 'series-s' $plan.Arguments[4]
        Assert-Equal 5 $plan.Arguments.Count
        Assert-Equal '2560x1440' $plan.Environment.LARP_RESOLUTION
        Assert-Equal '60' ([string]$plan.Environment.LARP_FRAME_RATE)
    }

    Test-Case 'Unsupported launch parameters are rejected' {
        $install = Join-Path $script:FixtureRoot 'unused-runtime'
        Assert-Throws { Get-GtaViLaunchPlan -GamePath $script:GameFixture -InstallRoot $install -Resolution 'unexpected' }
        Assert-Throws { Get-GtaViLaunchPlan -GamePath $script:GameFixture -InstallRoot $install -FrameRate 0 }
        Assert-Throws { Get-GtaViLaunchPlan -GamePath $script:GameFixture -InstallRoot $install -Console 'unexpected' }
    }

    Test-Case 'Working-directory failure restores process environment' {
        $before = [Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process')
        $location = (Get-Location).Path
        $plan = [pscustomobject]@{
            Executable = (Join-Path $script:FixtureRoot 'does-not-exist.exe')
            Arguments = @()
            WorkingDirectory = (Join-Path $script:FixtureRoot 'missing-working-directory')
            Environment = @{ LARP_RESOLUTION = 'offline-test-value' }
        }
        $module = Get-Module GtaViSetup
        Assert-Throws { & $module { param($p) Invoke-GtaViProcess $p } $plan }
        Assert-Equal $before ([Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process'))
        Assert-Equal $location (Get-Location).Path
    }

    Test-Case 'Missing program restores process environment and location' {
        $before = [Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process')
        $location = (Get-Location).Path
        $plan = [pscustomobject]@{
            Executable = (Join-Path $script:FixtureRoot 'does-not-exist.exe')
            Arguments = @()
            WorkingDirectory = $script:FixtureRoot
            Environment = @{ LARP_RESOLUTION = 'offline-test-value' }
        }
        $module = Get-Module GtaViSetup
        Assert-Throws { & $module { param($p) Invoke-GtaViProcess $p } $plan }
        Assert-Equal $before ([Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process'))
        Assert-Equal $location (Get-Location).Path
    }

    $script:OldLocalAppData = [Environment]::GetEnvironmentVariable('LOCALAPPDATA', 'Process')
    $script:DryRunState = Join-Path $script:FixtureRoot 'dry-run-state-not-created'
    [Environment]::SetEnvironmentVariable('LOCALAPPDATA', $script:DryRunState, 'Process')
    try {
        foreach ($action in @('Install', 'Runtimes', 'Configure', 'Launch', 'Launcher', 'Setup', 'Doctor', 'Check')) {
            Test-Case "Dry-run $action has no file or environment effects" {
                $install = Join-Path $script:FixtureRoot ('dry-run-install-' + $action)
                $oldResolution = [Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process')
                $output = Invoke-GtaViAction -Action $action -RepositoryRoot $RepositoryRoot -GamePath $script:GameFixture -InstallRoot $install -DryRun
                $plan = $output | ConvertFrom-Json
                Assert-True $plan.DryRun
                Assert-Equal $action $plan.Action
                Assert-True (-not (Test-Path -LiteralPath $install))
                Assert-True (-not (Test-Path -LiteralPath $script:DryRunState))
                Assert-Equal $oldResolution ([Environment]::GetEnvironmentVariable('LARP_RESOLUTION', 'Process'))
            }
        }

        Test-Case 'Entry script accepts defaults for an offline dry run' {
            $output = & (Join-Path $RepositoryRoot 'GTA-VI.ps1') -Action Install -DryRun
            $plan = $output | ConvertFrom-Json
            Assert-True $plan.DryRun
            Assert-Equal '2560x1440' $plan.Configuration.resolution
            Assert-Equal 60 $plan.Configuration.frameRate
            Assert-Equal 'series-s' $plan.Configuration.console
            Assert-True (-not (Test-Path -LiteralPath $script:DryRunState))
        }
    }
    finally {
        [Environment]::SetEnvironmentVariable('LOCALAPPDATA', $script:OldLocalAppData, 'Process')
    }
}
finally {
    if (Test-Path -LiteralPath $script:FixtureRoot) {
        Remove-Item -LiteralPath $script:FixtureRoot -Recurse -Force
    }
}

Write-Host "Tests: $script:Passed passed; $script:Failed failed."
if ($script:Failed -gt 0) { exit 1 }
exit 0
