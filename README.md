# GTA VI

### Windows setup toolkit with VODKA included

**Prepare the tools. Check your local files. Launch from one place.**

This project brings the Windows setup steps for [VODKA](https://github.com/skuza-oss/vodka) into one repository. It includes the selected VODKA Windows release, its complete matching source archive, and a readable PowerShell toolkit that verifies the package, prepares additional runtimes and remembers the game folder you choose.

| Platform | Licenses | Included runtime | Starting profile |
| --- | --- | --- | --- |
| Windows 10/11, 64-bit | Original toolkit: MIT; VODKA: GPL-3.0-or-later, plus component notices | VODKA v0.8.1, with matching source | Series S, 2560 × 1440, 60 FPS cap |

Have your complete game folder ready and an internet connection for the first runtime setup. The steps below take you from the downloaded package to the launch menu.

[Quick start](#quick-start) · [What is included](#what-is-included) · [Commands](#commands) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [AI guide](docs/AI_GUIDE.md) · [Licensing](docs/LICENSING.md)

**[Download the complete setup package](https://github.com/PyroOurson/GTA-VI/releases/latest)** · [Passed Windows tests](https://github.com/PyroOurson/GTA-VI/actions/runs/50787844955)

The setup code passed 76 checks under Windows PowerShell 5.1, the same 76 under PowerShell 7, and 10 repository checks on a Windows runner. See the [validation record](docs/VALIDATION.md) for the test scope and results.

## Quick start

### 1. Put this project in its own folder

Download **`GTA_VI_Setup_v0.2.1_Full.zip`** from the [release page](https://github.com/PyroOurson/GTA-VI/releases/latest), or use **Code → Download ZIP**, then extract it. Both include the setup files, the VODKA runtime and its full source archive. Open the extracted project folder and confirm that you can see `Start-GTA-VI.cmd`, `GTA-VI.ps1`, `README.md`, `bundled`, `config`, `scripts` and `third_party`.

A folder in your Documents directory is a reasonable choice. Keep the setup project and game data in separate folders so their paths are easy to identify.

### 2. Prepare your game folder

Choose the folder containing your complete local game installation. In the expected layout, `game_scarlett_master.exe` sits beside files such as `appdata0.rpf`, with the `data` directory underneath it.

If you are starting with a separate executable and a `.torrent` descriptor, finish the associated data download before running setup. Place the executable alongside the downloaded game data in the same game folder. Select that completed folder when the setup menu asks for a path.

The examples below use `D:\Games\GTA6`. Replace that path with your own. If you do not have a D: drive, use the actual location of your files.

### 3. Run setup

Double-click **`Start-GTA-VI.cmd`**. Choose **1: Setup**, then enter the path to your complete game folder when prompted. After the action finishes, the window stays open so you can read its result. The shortcut opens Windows PowerShell for you.

If you prefer a command, open a normal PowerShell window in the extracted project folder and use the equivalent setup command below.

Run:

```powershell
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

Setup verifies the included VODKA package, extracts it into your local application-data directory, prepares the additional runtimes and saves your selected game folder. Keep your internet connection available for the first runtime setup. Once setup finishes, use the separate Launch action below.

If Windows reports that scripts are disabled, follow the [script-policy troubleshooting instructions](docs/TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled).

### 4. Launch

After setup completes, open **`Start-GTA-VI.cmd`** again and choose **3: Launch**. Or run:

```powershell
.\GTA-VI.ps1 -Action Launch
```

The first launch can involve shader preparation. Keep the terminal open so you can follow progress and read any error message.

Prefer an interactive menu?

```powershell
.\GTA-VI.ps1
```

The menu gives a guided entry point for setup, checking, configuration and launch. It returns to the terminal after your chosen action; run the command again to reopen it. The individual commands below also let you handle installation and runtimes separately.

## What is included

This repository contains the setup entry point, original helper code, a pinned upstream manifest, the selected VODKA Windows archive, the complete matching upstream source archive, documentation, maintenance guidance and tests. You do not need to build VODKA or search for its release package to use the standard setup.

| Component | How it is supplied |
| --- | --- |
| This project's setup scripts and guides | Included in the repository under MIT |
| VODKA compatibility runtime and launcher | Included unchanged in `bundled/vodka-win64-v0.8.1.zip` |
| Published VODKA checksum document | Included in `bundled/vodka-v0.8.1-SHA256SUMS.txt` and checked against its own recorded fingerprint |
| All 1,399 VODKA source files, build files and upstream notices | Included in `third_party/vodka-v0.8.1-source.zip`; see [upstream provenance](docs/UPSTREAM.md) |
| Direct3D, DLSS, Streamline and SDL3 components | Installed by the verified upstream runtime helper, subject to their own terms |
| Game executable and game assets | Supplied locally by the user |
| Graphics driver and Windows updates | Managed through NVIDIA and Windows, outside this project |

The runtime helper handles the additional component downloads during setup. Keep Windows and your graphics driver current, and have the complete game data available at the path you select.

### Repository map

| Path | What it is for |
| --- | --- |
| `Start-GTA-VI.cmd`, `GTA-VI.ps1` and `scripts/` | Double-click entry point, original setup menu, checks and launcher |
| `bundled/` | The pinned official Windows release archive |
| `third_party/` | The complete matching upstream source ZIP, accessible GPL license and provenance |
| `config/upstream.json` | The expected release version, download location, size and fingerprint |
| `docs/` | Installation, troubleshooting, AI guidance, licensing and provenance |
| `tests/` and `.github/` | Toolkit validation and repository maintenance |

The bundled source ZIP contains the full versioned source snapshot, including its original licenses and build files. Extract it to a separate working folder when you or an AI assistant want to inspect or build VODKA. The extracted top-level folder is `vodka-da4549a766325faecbd58d7c0b830b1614d2b44b`. Git history stays in the linked upstream repository. Normal setup uses the prebuilt Windows package and does not need the source ZIP to be extracted or compiled.

## Requirements

The upstream project documents Windows 10 or 11 x64, an AVX2-capable CPU and a supported Direct3D 12 GPU. Its stated GPU baseline is NVIDIA RTX or AMD RX 6000 and newer, with at least 8 GB of VRAM; AMD support remains experimental. Check the [current upstream requirements](https://github.com/skuza-oss/vodka#requirements) for additional driver and graphics-feature requirements.

You also need PowerShell 5.1 or newer, permission to run local scripts under your computer's policy, internet access for setup, and enough disk space for your game, downloaded tools and caches. Use a 64-bit PowerShell session on Windows for installation and execution.

For an RTX 5080 and Ryzen 9 9950X3D2, start with the included **1440p / 60 FPS cap / Series S** configuration. Once the game has launched, adjust one setting at a time. The frame-rate setting controls the cap; actual performance depends on the game build, driver and graphics settings.

## Commands

Run commands from the directory containing `GTA-VI.ps1`. Use quotes around paths that contain spaces.

| Action | Purpose | Starts the game? |
| --- | --- | --- |
| `Menu` | Open the interactive menu; the default action | Only when you choose Launch |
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

### Preview an installation

```powershell
.\GTA-VI.ps1 -Action Install -DryRun
```

Dry-run mode describes the intended operation without downloading, writing configuration or starting programs. It is useful when reviewing the workflow or asking an AI assistant to prepare a plan.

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

The graphical launcher has its own settings. If you use it to change configuration or update VODKA, read [how this project treats upstream updates](#versions-and-updates). The wrapper's saved settings and the GUI's settings should not be assumed to synchronize automatically.

## Where files are stored

The default layout keeps the active installation and personal configuration outside the repository:

| Location | Contents |
| --- | --- |
| `%LOCALAPPDATA%\GTA-VI-Setup\settings.json` | Your selected paths and launch settings |
| `%LOCALAPPDATA%\GTA-VI-Setup\versions\v0.8.1` | The pinned VODKA installation |
| Your chosen external game directory | The game files you provide |
| VODKA's own data and cache directories | Its settings, saves and generated caches |

The toolkit retains the upstream archive locally as `.gta-vi-upstream.zip` to check packaged files against the original. Keep it in the installation directory while using the toolkit.

The `-InstallRoot` option lets you choose another installation directory. The simplest approach is to pass it to `Setup` along with `-GamePath`, so the same directory is used and saved throughout. Choose a new folder path and let the toolkit create it, or reuse an intact installation previously created by this toolkit. An arbitrary existing folder, even an empty one, is not silently overwritten.

VODKA controls its own saves and caches. Removing the setup repository is different from removing the runtime, and removing a runtime is different from deleting game saves. Review each folder before any manual cleanup.

## Package verification

The release version, download location, file size and SHA-256 fingerprint are recorded in [`config/upstream.json`](config/upstream.json). Installation checks the bundled archive and checksum document before extraction, then checks archive paths against the intended destination.

If both bundled files are absent, installation downloads the same pinned release from upstream. If only one is present or either file differs from the expected package, installation reports the problem. Before starting the runner or its runtime helper, the toolkit also compares relevant installed files with the retained archive. These checks help identify incomplete transfers and changes to the installed package.

For a mismatch, follow [Troubleshooting](docs/TROUBLESHOOTING.md#a-checksum-or-package-check-fails). The [security policy](SECURITY.md) covers reporting, and [upstream provenance](docs/UPSTREAM.md) records the exact source and release files.

## Versions and updates

This toolkit uses **VODKA v0.8.1**. Keeping the release fixed makes installations and package checks reproducible.

An update through the upstream launcher can change files inside its installation directory. The toolkit will then report that they differ from its selected package. Keep different runtime versions in separate directories, or update the toolkit's complete package when a new supported release is available.

Maintainers should review a new release, update the manifest with verified upstream metadata, replace the bundled archive and matching source together, preserve their notices, run the tests and document the change. Users can keep installations separate rather than mixing versions. Optional mods, prereleases and experimental rendering features are outside the initial setup path.

## If something goes wrong

Start with the error printed in the terminal. Most initial issues fall into a few groups: the selected directory is one level too high, the game files are incomplete, a download failed, PowerShell policy blocks a helper, or the installed runtime was changed after verification.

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

