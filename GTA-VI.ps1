# SPDX-License-Identifier: MIT
# Copyright (c) 2026 PyroOurson
#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Start','Menu','Check','Install','Runtimes','Configure','Launch','Launcher','Doctor','Setup')]
    [string]$Action = 'Menu',
    [string]$GamePath,
    [string]$InstallRoot,
    [string]$TorrentPath,
    [string]$ExecutablePath,
    [string]$DownloadRoot,
    [ValidateSet('1920x1080','2560x1440','3840x2160')]
    [string]$Resolution,
    [ValidateRange(30,240)]
    [int]$FrameRate,
    [ValidateSet('series-s','series-x')]
    [string]$Console,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$arguments = @{}
foreach ($key in $PSBoundParameters.Keys) { $arguments[$key] = $PSBoundParameters[$key] }
$arguments['Action'] = $Action
$arguments['RepositoryRoot'] = $PSScriptRoot
try {
    Import-Module (Join-Path $PSScriptRoot 'scripts\GtaViSetup.psm1') -Force -ErrorAction Stop
    Invoke-GtaViAction @arguments
}
catch {
    Write-Error -Message $_.Exception.Message -ErrorAction Continue
    exit 1
}
