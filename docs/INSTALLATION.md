# Installation guide

This guide explains the same workflow as the quick start, with enough detail to diagnose a first installation. For the guided route, double-click `Start-GTA-VI.cmd`, choose 1 for setup, and supply the requested game-folder path. When setup finishes, run it again and choose 3 to launch. The menu handles one action per run. The commands below are run from the repository folder in a normal PowerShell window.

## Understand the three locations

There are three separate things:

1. **The setup repository:** scripts, guides, the pinned VODKA Windows archive and its complete matching source ZIP, downloaded together from this GitHub project.
2. **The VODKA installation:** the compatibility runtime and launcher extracted by `Install` into a dedicated local directory.
3. **Your game folder:** the executable and complete game data, kept together in their own directory.

When starting with a separate executable and a `.torrent` descriptor, finish the associated data download first. Place `game_scarlett_master.exe` beside the downloaded data files, including `appdata0.rpf`, and keep the `data` subdirectory in that same game folder. The setup menu needs the path to this completed folder.

## Before starting

Use Windows 10 or 11 x64 with a supported CPU, GPU and driver. Review the [upstream requirements](https://github.com/skuza-oss/vodka#requirements). Have enough free disk space for tools, your local game and generated caches.

Extract `GTA_VI_Setup_v0.2.1_Full.zip` before starting, then open its project folder. Run `Start-GTA-VI.cmd` from the extracted folder so the menu can find its configuration and bundled files.

Use a normal 64-bit PowerShell session with local scripts permitted by the computer's existing policy. Keep an internet connection available for the additional runtime downloads.

## Recommended setup

With the actual game directory substituted:

```powershell
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

The combined action prepares the pinned VODKA installation, runs its runtime helper and stores configuration.

Then start the game explicitly:

```powershell
.\GTA-VI.ps1 -Action Launch
```

Keep the terminal visible to follow first-run preparation and read any error message.

## Step-by-step setup

Use these separate actions when you want to inspect each stage.

### Inspect the selected game folder

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

Select the directory immediately containing `game_scarlett_master.exe`, rather than its parent or a nested `data` directory. The check inspects the expected files and a basic executable header, then reports any missing items.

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

This executes the helper packaged by the verified upstream release. It prepares Direct3D, DLSS, Streamline and SDL3. These components are downloaded during setup and retain their upstream licenses.

If a component download fails, keep its error message and check the connection before running `Runtimes` again. The [runtime troubleshooting section](TROUBLESHOOTING.md#a-runtime-download-fails) explains what to check.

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

Follow [Troubleshooting](TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled) for the available GUI route and guidance for managed devices.

## Check the result

After setup finishes, use `Launch` from the menu or command line. If any stage reports an error, use [Doctor](TROUBLESHOOTING.md#collect-a-useful-diagnostic-report) to gather the local configuration summary, then follow the matching troubleshooting section. Include the action and first error message when requesting help.

