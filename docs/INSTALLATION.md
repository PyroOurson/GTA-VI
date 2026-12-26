# Installation guide

**Download [GTA_VI_Windows_Setup.zip](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip), extract it, and double-click `Start-GTA-VI.cmd`. Keep the window open.** The workflow downloads or resumes the supplied data, prepares Tequila v0.7.1 and its selected dependencies, then launches in Classic mode.

Use the named full release asset. GitHub's Code ZIP and automatic source archives exclude the supplied executable and torrent descriptor.

## Before starting

Use Windows 10/11 x64 with an NVIDIA RTX GPU, at least 8 GB VRAM, an AVX2 / x86-64-v3 CPU and at least 16 GB RAM. Upstream recommends 32 GB RAM and SSD storage. AMD Radeon and Intel Arc are unsupported by this release. Review the [tagged Tequila requirements](https://github.com/recompdev/tequila/blob/v0.7.1/README.md) and [validation limits](VALIDATION.md).

Allow **at least 250 GB free on the download drive**, and separate room for tools, saves and caches on your Windows user-profile drive. The data payload is 223,880,932,870 bytes, about 223.88 GB or 208.51 GiB. This allowance is a starting point; caches can grow.

Keep an internet connection available. Windows must permit the local PowerShell scripts under its existing policy. The CMD selects 64-bit Windows PowerShell and respects that policy. [Troubleshooting](TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled) explains blocked scripts.

## Extract the complete package

Use Windows **Extract All**. Open the extracted project folder containing the CMD, PowerShell script and its `inputs`, `bundled`, `config`, `scripts` and `third_party` folders. Confirm that the supplied files are present:

```text
inputs/game-data.torrent
inputs/game_scarlett_master.exe
```

Run the CMD after extraction, with its neighboring files in place. No separate qBittorrent, Git, Rust or compiler installation is needed.

## Understand the storage locations

| Location | Purpose |
| --- | --- |
| Extracted setup package | Scripts, input pair, Tequila archive, source and guides |
| Local runtime installation | The verified Tequila engine and its dependencies |
| Managed download workspace | Resume metadata and the torrent's root game folder |
| Tequila data and cache directories | Runtime settings, saves and generated cache |

The default download workspace is **`GTA-VI-Game` beside the setup folder**. A setup extracted to `D:\Games\GTA-VI` uses `D:\Games\GTA-VI-Game`. The final game lies in the torrent's `GTA6.Xbox.v1.0.2.1-CYBERLEEK` subfolder. Start resolves and prints the complete path.

## Run the automatic workflow

Double-click `Start-GTA-VI.cmd`, or run this from PowerShell in the extracted folder:

```powershell
.\GTA-VI.ps1 -Action Start
```

Start checks the supplied inputs and platform, prepares Microsoft Visual C++ x64 when required, then prepares the pinned portable aria2 client and downloads or resumes the 108 files. The terminal shows progress, speed and ETA. When that transfer completes, the client stops seeding. Setup places the supplied executable in the completed game folder, installs Tequila, prepares the selected dependencies, saves paths and launches.

The Microsoft Visual C++ prerequisite is checked before the large transfer. Its official installer may request UAC approval if the installed version is missing or too old; confirm the Microsoft publisher. If it requires a restart, restart Windows and run the same CMD again.

The explicit graphics/input runtime selection is Microsoft Direct3D 12, NVIDIA DLSS, NVIDIA Streamline and SDL3. The helper checks their recorded hashes and applicable publisher signatures. The toolkit's launch path uses Classic mode with mods disabled.

A failed required stage prevents subsequent stages. Keep the first error visible when asking for help.

### Use another download drive

```powershell
.\GTA-VI.ps1 -Action Start -DownloadRoot 'E:\Games\GTA-VI-Game'
```

Choose a new dedicated workspace or the matching workspace from an earlier interrupted transfer. `DownloadRoot` contains the torrent's own game folder. It must remain separate from the setup folder, runtime installation and unrelated files.

### Pause and resume

Press Ctrl+C once and let aria2 stop. Keep its partial files and control data. Run the same CMD again; `tequila-pending-download.json` remembers the workspace and input paths. You can also repeat the original `-DownloadRoot` command explicitly.

A verification phase can read existing data before network traffic resumes. The [download-time table](../README.md#how-long-will-the-download-take) gives theoretical minimum times; peers, bandwidth, disk activity and setup work determine the actual elapsed time.

### Start again after completion

Run the same CMD. It uses the saved complete game folder without another full data download. For a direct launch:

```powershell
.\GTA-VI.ps1 -Action Launch
```

Keep the console open during play; minimize it if preferred. Exit the game normally before closing that console.

## Use an existing complete game folder

```powershell
.\GTA-VI.ps1 -Action Start -GamePath 'D:\Games\GTA6'
```

Select the folder immediately containing `game_scarlett_master.exe`, `appdata0.rpf` and the `data` directory. This uses the existing data and prepares the Tequila installation around it.

## Preserve a Vodka installation

Keep the old setup folder and extract this package into a separate folder. The [v0.3.0 Vodka release](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) remains available.

The new toolkit stores Tequila preferences in `tequila-settings.json`, pending transfer paths in `tequila-pending-download.json`, and installs beneath `versions\tequila\v0.7.1`. These are inside `%LOCALAPPDATA%\GTA-VI-Setup`.

When Tequila settings are absent, the toolkit can read the legacy setup's game location and display preferences. It does not reuse the legacy runtime directory or overwrite the old `settings.json`. Legacy pending paths can identify a managed transfer to resume; its original record stays intact.

Tequila's data and cache roots are `%LOCALAPPDATA%\GTA-VI-Setup\tequila\data` and the neighboring `cache` directory. Existing Vodka saves and caches remain separate. Back up progress before any deliberate save import. The large game-data directory and the save directory serve different purposes.

## Advanced preparation commands

To inspect the folder:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

To preview Start without network activity, writes or process launches:

```powershell
.\GTA-VI.ps1 -Action Start -DryRun
```

To prepare everything around an existing folder without launching:

```powershell
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

`-Action Menu` opens the advanced interactive menu. `-TorrentPath` and `-ExecutablePath` can identify the same expected input files at other local locations; their size and fingerprint checks still apply.

### Install the pinned runtime

```powershell
.\GTA-VI.ps1 -Action Install
```

This verifies `bundled/tequila-win64-v0.7.1.zip` and `bundled/tequila-v0.7.1-SHA256SUMS.txt` against `config/upstream.json`. Both files are required when either is bundled. If both are absent, the same pinned files can be downloaded from upstream. A partial or changed bundle fails instead of silently switching sources.

The retained `.gta-vi-upstream.zip` supports later checks of the installed files. Keep it in place. The source archive under `third_party` is for review and source access; ordinary installation does not require extracting or compiling it.

For a custom runtime location, supply a new dedicated `-InstallRoot` to `Setup`. Let the toolkit create the directory. With individual actions, pass the same path to `Install`, `Runtimes` and `Configure` until it is saved. Do not use the game or setup directory as the runtime destination.

### Prepare dependencies separately

```powershell
.\GTA-VI.ps1 -Action Runtimes
```

This prepares the required Microsoft Visual C++ prerequisite and runs the verified upstream helper with the toolkit's explicit component selection. Keep the component name and first error if a download fails. Resolve the connection or verification problem before trying the action again.

### Save display choices

```powershell
.\GTA-VI.ps1 -Action Configure `
    -GamePath 'D:\Games\GTA6' `
    -Resolution '2560x1440' `
    -FrameRate 60 `
    -Console 'series-s'
```

Use `1920x1080`, `2560x1440` or `3840x2160`; a cap from 30 through 240; and `series-s` or `series-x`. The default profile is a starting configuration. The cap does not guarantee that frame rate.

### Open Tequila's graphical interface

```powershell
.\GTA-VI.ps1 -Action Launcher
```

The GUI requires WebView2; the CMD's command-line launch path does not. The GUI manages its own preferences. Settings changed there are not automatically interchangeable with the toolkit's saved display choices. The toolkit selects Classic mode explicitly; the experimental Native path is not part of the automatic workflow.

Updating the installed engine through the GUI can invalidate the toolkit's pinned package checks. Keep other engine versions in separate installations.

## Confirm the outcome

Successful preparation means the selected setup stages completed. Successful gameplay requires observing the game itself. [Validation](VALIDATION.md) lists what was actually tested for this package. If anything fails, follow [Troubleshooting](TROUBLESHOOTING.md) and include the first error and the stage where it appeared.
