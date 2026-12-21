# Installation guide

This guide explains the same workflow as the quick start, with enough detail to diagnose a first installation. For the guided route, double-click `Start-GTA-VI.cmd`, choose 1 for setup, and supply the requested game-folder path. When setup finishes, run it again and choose 3 to launch. The menu handles one action per run. The commands below are run from the repository folder in a normal PowerShell window.

## Understand the three locations

There are three separate things:

1. **The setup repository:** scripts, guides, the pinned VODKA Windows archive and its complete matching source ZIP, downloaded together from this GitHub project.
2. **The VODKA installation:** the compatibility runtime and launcher extracted by `Install` into a dedicated local directory.
3. **Your game folder:** the complete files you already have and are entitled to use.

The setup repository does not contain the game. A `.torrent` file only describes a download, and an EXE by itself lacks the assets needed by a large game. Keep game data outside the repository so that it cannot accidentally be committed or uploaded.

## Before starting

Use Windows 10 or 11 x64 with a supported CPU, GPU and driver. Review the [upstream requirements](https://github.com/skuza-oss/vodka#requirements). Have enough free disk space for tools, your local game and generated caches.

Extract the repository ZIP before running anything. Do not run the script from the ZIP viewer. Review `GTA-VI.ps1`, `scripts/GtaViSetup.psm1` and `config/upstream.json`; scan downloaded files with your normal security software.

Your computer must allow local PowerShell scripts under its existing policy. This project does not change that policy. A managed school or work computer may deliberately block script execution; do not try to evade its restrictions.

## Recommended setup

With the actual game directory substituted:

```powershell
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

The combined action prepares the pinned VODKA installation, runs its runtime helper and stores configuration. It does not launch the game.

Then start the game explicitly:

```powershell
.\GTA-VI.ps1 -Action Launch
```

Keep the terminal visible. First-run preparation and a game crash are different events; use the messages to identify which stage failed.

## Step-by-step setup

Use these separate actions when you want to inspect each stage.

### Inspect the selected game folder

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

Select the directory immediately containing `game_scarlett_master.exe`, not its parent or a nested `data` directory. The check inspects a limited set of expected files and a basic executable header. It does not certify the entire game or establish its origin.

### Preview the tool installation

```powershell
.\GTA-VI.ps1 -Action Install -DryRun
```

Read the planned release and destination. Dry-run mode does not download, extract or launch anything.

### Install VODKA

```powershell
.\GTA-VI.ps1 -Action Install
```

Installation uses `bundled/vodka-win64-v0.8.1.zip` and `bundled/vodka-v0.8.1-SHA256SUMS.txt`, checked against the release pinned in `config/upstream.json`. If both files are absent, the toolkit downloads the same release and checksums from the official upstream URLs. If only one bundled file is present or either file fails verification, installation stops. The original archive is verified before extraction and retained locally for package checks. Existing installations are not silently replaced.

The included `third_party/vodka-v0.8.1-source.zip` holds the complete upstream source and build files for review and redistribution. You do not need to extract it, install Git or a C++ compiler, or obtain a separate VODKA clone for the normal prebuilt setup.

For a different dedicated directory, use `-InstallRoot` with a new folder path; let the toolkit create it. When running separate actions, pass that same option to `Install`, `Runtimes` and `Configure`; configuration then saves the choice for later launches. Alternatively, pass it once to `Setup`. Do not point it at your game directory or pre-create an empty folder at the installation destination.

### Prepare the runtimes

```powershell
.\GTA-VI.ps1 -Action Runtimes
```

This executes the helper packaged by the verified upstream release. The initial component set is Direct3D, DLSS, Streamline and SDL3. These downloads keep their own upstream licenses; they are not relicensed under this repository's MIT license.

The first runtime setup needs internet access even though the VODKA ZIP is included. These additional components are not bundled or relicensed here. A network error should be fixed by restoring access to the documented upstream source, not by substituting an unknown mirror.

### Save launch configuration

```powershell
.\GTA-VI.ps1 -Action Configure `
    -GamePath 'D:\Games\GTA6' `
    -Resolution '2560x1440' `
    -FrameRate 60 `
    -Console 'series-s'
```

Your paths and settings are stored locally, outside Git. The initial profile is intended to establish a working baseline. Change one option at a time after a successful start.

### Launch or open the interface

```powershell
.\GTA-VI.ps1 -Action Launch
```

Or open the upstream graphical launcher:

```powershell
.\GTA-VI.ps1 -Action Launcher
```

The GUI manages its own configuration and update features. Its settings are not automatically interchangeable with the wrapper's saved settings. An upstream update can change package files and make the toolkit reject that installation until the pinned version is updated or a clean versioned installation is used.

## If PowerShell scripts are blocked

Follow [Troubleshooting](TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled). The upstream GUI provides a separate supported setup path. This repository does not offer an execution-policy bypass or an antivirus exclusion as a shortcut.

## Installation is not a security certification

The archive fingerprint verifies that the downloaded bytes match the pinned release. It does not replace trust in the upstream publisher, a malware scan or a compatibility test. Likewise, a game-folder check cannot prove that proprietary game data is unmodified.

Use [Doctor](TROUBLESHOOTING.md#collect-a-useful-diagnostic-report) to gather a limited report if setup fails. Do not upload the game files when requesting support.

