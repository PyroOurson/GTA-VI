# GTA VI

### Windows GTA-VI Porting

## [Download the FULL Windows setup package](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip)

**Extract `GTA_VI_Windows_Setup.zip` on the drive you want to use, then double-click `Start-GTA-VI.cmd`. Plan for at least 250 GB of free space on the download drive.**

Use this named release asset. GitHub's **Code → Download ZIP** and automatic **Source code** archives do not include the supplied executable and torrent inputs.

The complete setup package includes the supplied game executable and torrent descriptor, the selected [VODKA](https://github.com/skuza-oss/vodka) Windows release, and VODKA's matching source archive. Double-click `Start-GTA-VI.cmd` to download or resume the game data, prepare the required runtimes, save the configuration and launch.

| Platform | Game-data download | Included runtime | Starting profile |
| --- | --- | --- | --- |
| Windows 10/11, 64-bit | 223.88 GB across 108 files | VODKA v0.8.1, with matching source | Series S, 2560 × 1440, 60 FPS cap |

Keep an internet connection available. The terminal shows download progress, speed and estimated time remaining. Windows must permit the PowerShell scripts to run; [script-policy help](docs/TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled) explains the startup requirement.

[Quick start](#quick-start) · [Download time](#how-long-will-the-download-take) · [Commands](#commands) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [AI guide](docs/AI_GUIDE.md) · [Licensing](docs/LICENSING.md)

See the [validation record](docs/VALIDATION.md) for completed checks and their scope.

## Quick start

### 1. Download and extract the setup package

Download **`GTA_VI_Windows_Setup.zip`** from the [release page](https://github.com/PyroOurson/GTA-VI/releases/latest), then use **Extract All** to unpack it on the drive you want to use. Open the extracted project folder containing `START-HERE.txt`, `Start-GTA-VI.cmd`, `GTA-VI.ps1`, `README.md`, `inputs`, `bundled`, `config`, `scripts` and `third_party`.

The `inputs` folder contains `game_scarlett_master.exe` and `game-data.torrent`. The large game-data files are downloaded when you start the setup.

### 2. Choose a location with enough space

By default, the download workspace is a folder named **`GTA-VI-Game` beside the extracted setup folder**. For example, if the setup is in `D:\Games\GTA-VI`, the workspace is `D:\Games\GTA-VI-Game`. The downloaded game sits inside the torrent's root subfolder within that workspace.

The data alone occupies **223.88 GB**, approximately **208.51 GiB**. Plan for **at least 250 GB free** as a starting allowance for the data, executable and tools; saved data and caches can grow. To use another drive, see [Choose a different download location](#choose-a-different-download-location).

Keep the setup folder and its `inputs` together. Keep the managed download workspace in place when pausing or resuming.

### 3. Double-click Start-GTA-VI.cmd

Double-click **`Start-GTA-VI.cmd`**. It opens Windows PowerShell and runs the complete **Start** action:

1. Check the supplied input files against the recorded sizes and fingerprints.
2. Prepare the pinned portable aria2 downloader automatically.
3. Download or resume the torrent data, showing progress, speed and ETA.
4. Check the downloaded data and place the supplied executable in the completed game folder.
5. Install VODKA and any missing runtime components.
6. Save the paths and launch settings, then start the game.

The equivalent PowerShell command is:

```powershell
.\GTA-VI.ps1 -Action Start
```

No separate torrent-client installation or manual VODKA download is needed. Keep the terminal open to follow each stage. If a required stage fails, the workflow stops and leaves the error visible.

### What you will see

| Console stage | What is happening |
| --- | --- |
| `[1/4] Downloading` | Preparing the downloader, receiving or checking data, and showing speed and ETA |
| `[2/4] Preparing VODKA` | Checking the bundled runtime and preparing missing dependencies |
| `[3/4] Saving` | Remembering the completed game folder and display settings |
| `[4/4] Launching` | Starting VODKA with the selected game executable |

On a completed installation, stage 1 reports that it is using the saved complete folder. A file-checking phase can show disk activity before network transfer resumes. After preparation, Start prints the resolved game folder and the path to its saved settings.

If Windows reports that scripts are disabled, follow the [script-policy troubleshooting instructions](docs/TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled).

### 4. Start again whenever you want to play

Run **`Start-GTA-VI.cmd`** again. It uses the saved complete game folder, so a completed setup does not need another full data download.

To launch directly from the saved configuration:

```powershell
.\GTA-VI.ps1 -Action Launch
```

The first launch can involve shader preparation. Keep the console open while playing; you can minimize it. Exit the game normally before closing that window.

For the advanced interactive menu:

```powershell
.\GTA-VI.ps1 -Action Menu
```

The menu and individual commands let you inspect a folder, prepare tools or change settings separately. `Start` performs the whole workflow; `Setup` on its own prepares tools and settings without launching.

## How long will the download take?

The torrent payload is **223,880,932,870 bytes**, or **223.88 GB**. The table shows the theoretical minimum transfer time if the stated payload rate is sustained for the whole download.

| Sustained payload rate | Equivalent speed | Minimum download time |
| ---: | ---: | ---: |
| 25 Mbps | 3.125 MB/s | 19 h 54 min 02 s |
| 50 Mbps | 6.25 MB/s | 9 h 57 min 01 s |
| 100 Mbps | 12.5 MB/s | 4 h 58 min 30 s |
| 250 Mbps | 31.25 MB/s | 1 h 59 min 24 s |
| 500 Mbps | 62.5 MB/s | 59 min 42 s |
| 1,000 Mbps | 125 MB/s | 29 min 51 s |

Actual time depends on available BitTorrent peers, their upload speeds, your connection and disk activity. The live ETA changes with the measured transfer speed. Checking files, preparing runtimes and first-launch processing take additional time.

### Pause and resume

Press **Ctrl+C once** to stop an active transfer, and allow the downloader to close. Run **`Start-GTA-VI.cmd` again to resume**. The toolkit remembers the pending download location and input paths, including a custom `DownloadRoot`. Existing data is checked and reused. Keep the partial files and download state together in that workspace.

Closing the console interrupts the job. If that happens, reopen the same setup and let it check the existing files before continuing. You can also repeat the same `-DownloadRoot` command explicitly. Avoid choosing a new workspace when you want to resume an existing transfer.

During a BitTorrent transfer the client can exchange pieces with peers. The configured workflow stops seeding when the download is complete. If no peers are available, the transfer can wait without a useful completion estimate; see [download troubleshooting](docs/TROUBLESHOOTING.md#the-data-download-is-stalled-or-has-no-eta).

## What is included

The complete release asset brings the startup scripts, supplied input files, VODKA package, matching VODKA source, guides and tests together. The startup process prepares the small portable downloader and additional runtime components automatically.

| Component | How it is supplied |
| --- | --- |
| This project's setup scripts and guides | Included in the repository under MIT |
| Supplied game executable and torrent descriptor | Included in the full release asset under `inputs/` |
| Game data: 108 files, 223.88 GB | Downloaded or resumed from the included torrent on first use |
| Portable aria2 downloader | Downloaded from its pinned official release when first needed; see [Downloader](docs/DOWNLOADER.md) |
| VODKA compatibility runtime and launcher | Included unchanged in `bundled/vodka-win64-v0.8.1.zip` |
| Published VODKA checksum document | Included in `bundled/vodka-v0.8.1-SHA256SUMS.txt` and checked against its own recorded fingerprint |
| All 1,399 VODKA source files, build files and upstream notices | Included in `third_party/vodka-v0.8.1-source.zip`; see [upstream provenance](docs/UPSTREAM.md) |
| Direct3D, DLSS, Streamline and SDL3 components | Installed by the verified upstream runtime helper, subject to their own terms |
| Graphics driver and Windows updates | Managed through NVIDIA and Windows, outside this project |

The complete game-data payload is obtained during setup rather than stored inside the release ZIP. The source repository contains the toolkit and its open-source materials; use the named full release asset for the supplied input files.

### Repository map

| Path | What it is for |
| --- | --- |
| `START-HERE.txt` | Short instructions for the extracted release package |
| `Start-GTA-VI.cmd`, `GTA-VI.ps1` and `scripts/` | Automatic start workflow, download handling, checks and launcher |
| `inputs/` in the full release | Supplied executable and torrent descriptor |
| `bundled/` | The pinned official Windows release archive |
| `third_party/` | The complete matching upstream source ZIP, accessible GPL license and provenance |
| `config/upstream.json` | The expected release version, download location, size and fingerprint |
| `config/downloader.json` | The pinned portable downloader and its package details |
| `config/game-inputs.json` | Expected input sizes, fingerprints and data-download size |
| `docs/` | Installation, troubleshooting, AI guidance, licensing and provenance |
| `tests/` and `.github/` | Toolkit validation and repository maintenance |

The bundled source ZIP contains the full versioned source snapshot, including its original licenses and build files. Extract it to a separate working folder when you or an AI assistant want to inspect or build VODKA. The extracted top-level folder is `vodka-da4549a766325faecbd58d7c0b830b1614d2b44b`. Git history stays in the linked upstream repository. Normal setup uses the prebuilt Windows package and does not need the source ZIP to be extracted or compiled.

## Requirements

The upstream project documents Windows 10 or 11 x64, an AVX2-capable CPU and a supported Direct3D 12 GPU. Its stated GPU baseline is NVIDIA RTX or AMD RX 6000 and newer, with at least 8 GB of VRAM; AMD support remains experimental. Check the [current upstream requirements](https://github.com/skuza-oss/vodka#requirements) for additional driver and graphics-feature requirements.

You also need PowerShell 5.1 or newer, permission to run local scripts under your computer's policy, internet access for downloading and setup, and a download drive with at least 250 GB free as a starting allowance. Use a 64-bit PowerShell session on Windows. The CMD entry point selects Windows PowerShell automatically; it does not override a policy that blocks scripts.

For an RTX 5080 and Ryzen 9 9950X3D2, start with the included **1440p / 60 FPS cap / Series S** configuration. Once the game has launched, adjust one setting at a time. The frame-rate setting controls the cap; actual performance depends on the game build, driver and graphics settings.

## Commands

Run commands from the directory containing `GTA-VI.ps1`. Use quotes around paths that contain spaces.

| Action | Purpose | Starts the game? |
| --- | --- | --- |
| `Start` | Download or reuse game data, prepare tools and settings, then launch | Yes |
| `Menu` | Open the advanced interactive menu | Depending on the action selected |
| `Check` | Inspect the supplied game-folder layout and report basic checks | No |
| `Install` | Verify and extract bundled VODKA, or download it if both bundle files are absent | No |
| `Runtimes` | Execute the verified upstream helper to prepare dependencies | No |
| `Configure` | Save the chosen game path and launch settings | No |
| `Setup` | Install VODKA, prepare runtimes and configure the game path | No |
| `Launch` | Verify the installed package and invoke its command-line runner | Yes |
| `Launcher` | Open the VODKA graphical launcher | Opens its interface |
| `Doctor` | Print a limited diagnostic summary as JSON | No |

### Check the folder before setup

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

The check looks for the expected files and a basic executable header, reports missing items, and prints an executable fingerprint for comparing versions. Use its output to confirm that you selected the right folder before installation.

### Choose a different download location

```powershell
.\GTA-VI.ps1 -Action Start -DownloadRoot 'E:\Games\GTA-VI-Game'
```

Replace the example with a path on your own drive. Choose a new dedicated workspace, or the same managed workspace from an earlier interrupted transfer. `DownloadRoot` is the workspace containing the torrent's root folder; it is not the folder of an unrelated existing game installation.

### Use an existing complete game folder

```powershell
.\GTA-VI.ps1 -Action Start -GamePath 'D:\Games\GTA6'
```

Select the folder directly containing `game_scarlett_master.exe`, files such as `appdata0.rpf`, and the `data` directory. This route uses that completed folder, prepares the runtime and launches without downloading the torrent payload.

### Preview the start workflow

```powershell
.\GTA-VI.ps1 -Action Start -DryRun
```

Dry-run mode describes the intended operation without network activity, file writes or process launches. It is useful when checking paths or asking an AI assistant to review the workflow.

### Save your preferred starting settings

```powershell
.\GTA-VI.ps1 -Action Configure `
    -GamePath 'D:\Games\GTA6' `
    -Resolution '2560x1440' `
    -FrameRate 60 `
    -Console 'series-s'
```

Use `1920x1080`, `2560x1440` or `3840x2160` for resolution, a frame-rate cap from 30 to 240, and `series-s` or `series-x` for the console profile. The normal launch path keeps native mods disabled for a consistent starting configuration.

### Open the graphical launcher

```powershell
.\GTA-VI.ps1 -Action Launcher
```

The graphical launcher has its own settings. If you use it to change configuration or update VODKA, read [Included runtime and settings](#included-runtime-and-settings). The wrapper's saved settings and the GUI's settings should not be assumed to synchronize automatically.

## Where files are stored

The default layout keeps the active installation and personal configuration outside the repository:

| Location | Contents |
| --- | --- |
| `%LOCALAPPDATA%\GTA-VI-Setup\settings.json` | Your selected paths and launch settings |
| `%LOCALAPPDATA%\GTA-VI-Setup\pending-download.json` | The active download workspace and input paths used for automatic resume |
| `%LOCALAPPDATA%\GTA-VI-Setup\versions\v0.8.1` | The pinned VODKA installation |
| `GTA-VI-Game` beside the setup folder, or your chosen `-DownloadRoot` | Managed download state and the torrent's game-data subfolder |
| Your chosen `-GamePath`, when supplied | An existing complete game folder |
| `%LOCALAPPDATA%\larp\data` by default | VODKA's runtime data, including its settings/save area |
| `%LOCALAPPDATA%\larp\cache` by default | VODKA's generated cache data |

For the supplied torrent, the game subfolder is named `GTA6.Xbox.v1.0.2.1-CYBERLEEK`. With the example setup location above, the completed game is in `D:\Games\GTA-VI-Game\GTA6.Xbox.v1.0.2.1-CYBERLEEK`. Start prints the actual location used on your computer.

The pending-download record is retained while preparation is incomplete and removed after the completed configuration is saved. The toolkit retains the VODKA archive locally as `.gta-vi-upstream.zip` for package checks; keep it in the runtime installation directory.

The `-InstallRoot` option lets you choose another installation directory. The simplest approach is to pass it to `Setup` along with `-GamePath`, so the same directory is used and saved throughout. Choose a new folder path and let the toolkit create it, or reuse an intact installation previously created by this toolkit. An arbitrary existing folder, even an empty one, is not silently overwritten.

`settings.json` remembers the paths and display settings used by the toolkit; it is separate from game progress. VODKA controls its own saves and caches. Its [documented data and cache defaults](https://github.com/skuza-oss/vodka/blob/v0.8.1/README.md) can be overridden by existing portable folders or environment settings. The graphical launcher's **Settings → Launcher → Folders** page shows its configured locations.

Keep the completed game folder and runtime data in place between launches. Closing the setup window does not remove them. Review these locations before manually removing a setup folder or runtime installation.

## Package verification

The expected VODKA package is recorded in [`config/upstream.json`](config/upstream.json), the portable downloader in [`config/downloader.json`](config/downloader.json), and the supplied input files in [`config/game-inputs.json`](config/game-inputs.json). Input and tool checks run before those files are used. The torrent downloader checks data integrity and reuses existing pieces when resuming.

If both bundled files are absent, installation downloads the same pinned release from upstream. If only one is present or either file differs from the expected package, installation reports the problem. Before starting the runner or its runtime helper, the toolkit also compares relevant installed files with the retained archive. These checks help identify incomplete transfers and changes to the installed package.

For a mismatch, follow [Troubleshooting](docs/TROUBLESHOOTING.md#a-checksum-or-package-check-fails). The [security policy](SECURITY.md) covers reporting, and [upstream provenance](docs/UPSTREAM.md) records the exact source and release files.

## Included runtime and settings

This toolkit uses **VODKA v0.8.1**. Keeping the release fixed makes installations and package checks reproducible.

An update through the upstream launcher can change files inside its installation directory. The toolkit will then report that they differ from its selected package. Keep different runtime versions in separate directories, or update the toolkit's complete package when a new supported release is available.

Keep the runtime archive and its matching source together when maintaining the package. The advanced graphical launcher manages its own settings; the toolkit's saved configuration controls the command-line launch path.

## If something goes wrong

Start with the first error printed in the terminal. Common causes include missing release inputs, a drive with insufficient free space, unavailable torrent peers, a blocked component download, an incorrect game-folder path or a changed runtime installation.

Run:

```powershell
.\GTA-VI.ps1 -Action Doctor
```

Then consult [Troubleshooting](docs/TROUBLESHOOTING.md). When asking for help, include the action you ran, the error text, the toolkit and upstream versions, Windows version, CPU, GPU and RAM. `Doctor` prints a local diagnostic report; review any personal paths in logs before sharing them.

## For AI assistants and contributors

Begin with [`AGENTS.md`](AGENTS.md) and the [AI guide](docs/AI_GUIDE.md). They explain the command interface, local settings, verification steps and maintenance workflow. Keep proposed changes reviewable and preserve the user's game files and saves.

See [Contributing](CONTRIBUTING.md) for the development workflow, [Sources](docs/SOURCES.md) for upstream references and [Validation](docs/VALIDATION.md) for completed checks and their results.

## License and acknowledgments

The original setup code and documentation in this repository are offered under the [MIT License](LICENSE), copyright 2026 PyroOurson. The license text and copyright notice are included in the repository. See [GitHub's MIT guidance](https://choosealicense.com/licenses/mit/) for how it is applied.

The included VODKA source and release retain the [upstream GPL license](third_party/VODKA-LICENSE.txt) and all accompanying notices; the upstream workspace declares `GPL-3.0-or-later`. Other downloaded components retain their publishers' terms. Details are in [Licensing](docs/LICENSING.md), [Notices](NOTICE.md) and [upstream provenance](docs/UPSTREAM.md).

Thank you to VODKA's maintainers and the upstream projects whose work makes the compatibility layer possible.

