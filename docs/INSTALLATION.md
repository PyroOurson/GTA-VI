# Installation guide

Download [GTA_VI_Windows_Setup.zip](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip), use **Extract All** on the drive you want to use, and double-click `Start-GTA-VI.cmd`. Plan for at least 250 GB free on the download drive. The Start workflow downloads or resumes the game data, prepares the software and launches automatically when preparation completes.

Use the named full release asset. The source repository ZIP does not contain the supplied executable and torrent inputs needed for the automatic download route.

## Understand the three locations

There are three separate things:

1. **The extracted setup package:** scripts, guides, the supplied `inputs`, the VODKA Windows archive and its complete source ZIP.
2. **The tool installation:** VODKA and the portable downloader, prepared in dedicated local directories.
3. **The download workspace:** a managed directory containing resume data and the torrent's root game folder. The executable is placed beside the completed game data in that root folder.

The default workspace is named `GTA-VI-Game` and sits beside the extracted setup folder. For example, extracting the setup to `D:\Games\GTA-VI` gives the default workspace `D:\Games\GTA-VI-Game`. The game itself is in the torrent's root subfolder inside that workspace; the workflow resolves and saves that path.

## Before starting

Use Windows 10 or 11 x64 with a supported CPU, GPU and driver. Review the [upstream requirements](https://github.com/skuza-oss/vodka#requirements). The data payload is 223,880,932,870 bytes, about 223.88 GB or 208.51 GiB. At least 250 GB free is a practical starting allowance for the data, executable and tools; saves and generated caches can grow.

Extract `GTA_VI_Windows_Setup.zip` before starting. In the project folder, confirm that `inputs/game_scarlett_master.exe` and `inputs/game-data.torrent` are present alongside the scripts and bundled tools.

Use a normal 64-bit PowerShell session with scripts permitted by the computer's existing policy. A machine using `Restricted`, or requiring signatures that these scripts do not have, will block startup until its script requirements are addressed. The CMD respects that policy. See [script-policy troubleshooting](TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled) for the exact limitation. Keep an internet connection available for the game-data and runtime downloads.

## Automatic download, setup and launch

Double-click `Start-GTA-VI.cmd`, or run this command from the extracted project folder:

```powershell
.\GTA-VI.ps1 -Action Start
```

The workflow first verifies the supplied inputs. It prepares the pinned portable aria2 downloader from its official release, then uses the included torrent to obtain the 108 game-data files. The terminal shows transfer progress, speed and ETA. Existing download data is checked and reused.

Once the download completes, seeding stops. The workflow places the supplied executable in the completed game folder, prepares VODKA and missing runtimes, saves configuration and launches. It stops if a required stage fails, leaving the error visible.

### Use another drive

```powershell
.\GTA-VI.ps1 -Action Start -DownloadRoot 'E:\Games\GTA-VI-Game'
```

Choose a new dedicated workspace or the same workspace from an interrupted transfer. Keep `DownloadRoot` separate from the setup folder, the tool installation and unrelated game folders. The workspace contains the torrent's own root folder; it is not itself the final game-folder path.

### Pause and resume

Press Ctrl+C once and let the downloader stop. Keep its partial files and state in place, then run `Start-GTA-VI.cmd` again to resume. The pending-download record remembers the selected workspace and input paths, including a custom `DownloadRoot`. Closing the window interrupts the job; reopening the same setup lets it check and reuse existing data. You can also repeat your original command explicitly. Verification can read existing data before the displayed download speed increases.

The [download-time table](../README.md#how-long-will-the-download-take) gives theoretical minimum times. Actual progress depends on peers, the connection and disk activity; the live ETA can change during the transfer.

### Subsequent starts

After the complete workflow has saved its settings in `%LOCALAPPDATA%\GTA-VI-Setup\settings.json`, `Start-GTA-VI.cmd` uses the saved complete game folder. Start prints that folder and the settings-file path, then removes the pending-download record. You can also use `-Action Launch` to start directly from that configuration. This settings file remembers launch paths and display choices; VODKA maintains its own game-save and cache locations, described in [Where files are stored](../README.md#where-files-are-stored).

## Use an existing complete game folder

If the game data and executable are already together, use:

```powershell
.\GTA-VI.ps1 -Action Start -GamePath 'D:\Games\GTA6'
```

Select the folder directly containing `game_scarlett_master.exe`, `appdata0.rpf` and the `data` directory. This route uses the existing folder, prepares the runtime and launches without downloading the torrent data.

## Advanced preparation commands

Use these actions when you want to inspect or prepare a stage separately. `Start` is the automatic route. `Setup` prepares tools and saves the selected game path without launching:

```powershell
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

For the advanced interactive menu, use `-Action Menu`.

If the expected supplied inputs are already stored elsewhere, `-TorrentPath` and `-ExecutablePath` can point to those local files. They are checked against the same manifest as the release inputs; these options change their location, not the expected file contents.

### Inspect the selected game folder

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

Select the directory immediately containing `game_scarlett_master.exe`, rather than its parent or a nested `data` directory. The check inspects the expected files and a basic executable header, then reports any missing items.

### Preview the start workflow

```powershell
.\GTA-VI.ps1 -Action Start -DryRun
```

Read the intended inputs and destinations. Dry-run mode performs no network operations, file writes or process launches.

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

The `Start` workflow launches after preparation succeeds. If you used the separate `Setup` action, follow it with `-Action Launch`. If any stage reports an error, use [Doctor](TROUBLESHOOTING.md#collect-a-useful-diagnostic-report) to gather the local configuration summary, then follow the matching troubleshooting section. Include the action, current stage and first error message when requesting help.

