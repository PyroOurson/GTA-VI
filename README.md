# GTA VI

### Windows setup toolkit with VODKA included

**Prepare the tools. Check your local files. Launch from one place.**

This project brings the Windows setup steps for [VODKA](https://github.com/skuza-oss/vodka) into one repository. It includes the selected VODKA Windows release, its complete matching source archive, and a readable PowerShell toolkit that verifies the package, prepares additional runtimes and remembers the game folder you choose.

| Platform | Licenses | Included runtime | Starting profile |
| --- | --- | --- | --- |
| Windows 10/11, 64-bit | Original toolkit: MIT; VODKA: GPL-3.0-or-later, plus component notices | VODKA v0.8.1, with matching source | Series S, 2560 × 1440, 60 FPS cap |

**This is an unofficial setup companion. It is not the game or an official PC release, and it is not affiliated with Rockstar Games, Take-Two, Microsoft, NVIDIA or VODKA's maintainers. You must supply a complete game folder that you are entitled to use.**

[Quick start](#quick-start) · [What is included](#what-is-included) · [Commands](#commands) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [AI guide](docs/AI_GUIDE.md) · [Licensing](docs/LICENSING.md)

**[Download the complete setup package](https://github.com/PyroOurson/GTA-VI/releases/latest)** · [Passed Windows tests](https://github.com/PyroOurson/GTA-VI/actions/runs/50787844955)

The original toolkit passed 76 checks under Windows PowerShell 5.1, the same 76 under PowerShell 7, and 10 repository checks on a Windows runner. These checks cover setup code and synthetic fixtures; they do not establish a successful game launch. See the [validation record](docs/VALIDATION.md).

## Quick start

### 1. Put this project in its own folder

Download **`GTA_VI_Setup_v0.2.0_Full.zip`** from the [release page](https://github.com/PyroOurson/GTA-VI/releases/latest), or use **Code → Download ZIP**, then extract it. Both include the setup files, the VODKA runtime and its full source archive. Open the extracted project folder and confirm that you can see `Start-GTA-VI.cmd`, `GTA-VI.ps1`, `README.md`, `bundled`, `config`, `scripts` and `third_party`.

A folder in your Documents directory is a reasonable choice. Keep the project separate from your game directory. Do not copy game files into this repository.

### 2. Have the actual game files ready

Choose the folder containing your complete local game installation. For the supported layout, `game_scarlett_master.exe` sits beside files such as `appdata0.rpf`, with the `data` directory underneath it.

A `.torrent` file is only a download descriptor. It does not contain the game data. A standalone EXE is not a complete game either. This project does not supply game downloads, torrents, keys or instructions for bypassing a game protection system.

The examples below use `D:\Games\GTA6`. Replace that path with your own. If you do not have a D: drive, use the actual location of your files.

### 3. Run setup

Double-click **`Start-GTA-VI.cmd`**. Choose **1: Setup**, then enter the path to your complete game folder when prompted. After the action finishes, the window stays open so you can read its result. The shortcut uses normal Windows PowerShell and respects your existing script policy.

If you prefer a command, open a normal PowerShell window in the extracted project folder and use the equivalent setup command below. Administrator rights are not part of the standard setup. Before executing a downloaded script, review its source and scan the files with your existing security software.

Run:

```powershell
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

Setup uses the included VODKA archive and checksum document, verifies them, extracts the runtime into your local application-data directory, runs VODKA's runtime installer and saves your selected game folder. If both bundled files are absent, it downloads the same pinned release from upstream. A partial or altered bundle is an error. **Setup does not start the game.** It stops and reports a problem if a required step fails. An internet connection is needed for additional runtime downloads on the first setup.

If Windows blocks PowerShell scripts, use the [script-policy troubleshooting instructions](docs/TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled). This project does not change execution policy or disable Windows security features.

### 4. Launch

After setup completes, open **`Start-GTA-VI.cmd`** again and choose **3: Launch**. Or run:

```powershell
.\GTA-VI.ps1 -Action Launch
```

The first launch can involve shader preparation. Keep the terminal open so that any error remains visible. A 60 FPS cap is a requested limit, not a promise that the game will reach 60 FPS.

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

The setup workflow and VODKA files live here. The runtime helper obtains additional components from the sources selected by upstream, so the first setup is not fully offline. Their licenses remain separate. Game data, graphics drivers and Windows components must still be supplied through their own appropriate channels.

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

For an RTX 5080 and Ryzen 9 9950X3D2, start with the included **1440p / 60 FPS cap / Series S** configuration. This is a conservative initial profile for diagnosing setup, not a benchmark result or an assertion that all graphics options will work. Once a basic launch succeeds, change one setting at a time.

The toolkit does not automatically tune your registry, page file, GPU scheduling or driver settings. A machine meeting the hardware baseline can still encounter game-version, driver, runtime or compatibility problems.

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

The check looks for specific files and a basic executable header. An executable fingerprint is an identifier for comparing files, not an authenticity certificate. **A passing check does not mean the full game is intact, supported, licensed or malware-free.**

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

Use `1920x1080`, `2560x1440` or `3840x2160` for resolution, a frame-rate cap from 30 to 240, and `series-s` or `series-x` for the console profile. These are configuration choices, not measured performance targets. The normal launch path disables native mods for a simpler initial setup.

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

The toolkit retains the upstream archive locally as `.gta-vi-upstream.zip` so that it can check packaged files against the verified original. Do not remove it while using that installation through this toolkit.

The `-InstallRoot` option lets you choose another installation directory. The simplest approach is to pass it to `Setup` along with `-GamePath`, so the same directory is used and saved throughout. Choose a new folder path and let the toolkit create it, or reuse an intact installation previously created by this toolkit. An arbitrary existing folder, even an empty one, is not silently overwritten.

VODKA controls its own saves and caches. Removing the setup repository is different from removing the runtime, and removing a runtime is different from deleting game saves. Review each folder before any manual cleanup.

## Download verification and its limits

The release version, download location, file size and SHA-256 fingerprint are recorded in [`config/upstream.json`](config/upstream.json). Installation checks the bundled archive or fallback download before extraction. A bundled archive with the wrong bytes is an error, not permission to ignore verification. Archive entries are checked so that a ZIP cannot write outside the intended destination.

Before executing the runner or its runtime-install script, the toolkit checks the retained archive and the relevant installed package files. This helps catch incomplete downloads and local changes to the packaged software. It does not turn a checksum into an independent security audit, and it does not authenticate your game files.

The project does not upload game files, diagnostics or passwords. `Doctor` prints a small diagnostic report to your terminal. Review any report before sharing it, especially if you add upstream logs containing personal directory names.

Keep Windows security enabled. Treat a detection, unexpected download host or checksum mismatch as a reason to stop and investigate. Do not solve these errors by changing a checksum, adding an antivirus exclusion or running a command from an unknown comment. Read the [security policy](SECURITY.md) for the supported reporting approach.

## Versions and updates

This first toolkit version pins **VODKA v0.8.1**. It does not silently select whichever release happens to be newest. The pinned version makes it possible to explain what was downloaded and to reproduce package checks.

An upstream update or a modification inside the installed runtime directory can cause an integrity check to fail. That is expected: the files no longer match the pinned package. Do not copy a new executable over the old one and edit the hash to suppress the error.

Maintainers should review a new release, update the manifest with verified upstream metadata, replace the bundled archive and matching source together, preserve their notices, run the tests and document the change. Users can keep installations separate rather than mixing versions. Optional mods, prereleases and experimental rendering features are outside the initial setup path.

## If something goes wrong

Start with the error printed in the terminal. Most initial issues fall into a few groups: the selected directory is one level too high, the game files are incomplete, a download failed, PowerShell policy blocks a helper, or the installed runtime was changed after verification.

Run:

```powershell
.\GTA-VI.ps1 -Action Doctor
```

Then consult [Troubleshooting](docs/TROUBLESHOOTING.md). When asking for help, include the action you ran, the error text, the toolkit and upstream versions, Windows version, CPU, GPU and RAM. Do not attach the game executable, game archives, credentials or an unreviewed dump of your entire computer configuration.

## For AI assistants and contributors

Begin with [`AGENTS.md`](AGENTS.md) and the [AI guide](docs/AI_GUIDE.md). They explain the action boundaries, local-state model, expected verification steps and what not to infer from a successful file check. Keep proposed changes reviewable and preserve the user's game files and saves.

See [Contributing](CONTRIBUTING.md) for the development workflow, [Sources](docs/SOURCES.md) for upstream provenance and [Validation](docs/VALIDATION.md) for the checks actually completed. Tests validate the toolkit's own behavior. They are not a game compatibility benchmark or a malware scan. Any Windows or gameplay verification that has not actually been performed must remain explicitly unverified.

## License and acknowledgments

The original setup code and documentation in this repository are offered under the [MIT License](LICENSE), copyright 2026 PyroOurson. MIT is applied by including the license text and copyright notice; there is no MIT application or paid certificate required. See [GitHub's MIT guidance](https://choosealicense.com/licenses/mit/).

The included VODKA source and release retain the [upstream GPL license](third_party/VODKA-LICENSE.txt) and all accompanying notices; the upstream workspace declares `GPL-3.0-or-later`. They are stored separately from the original toolkit. Other downloaded components retain their publishers' terms. **This is a repository with several licenses, not an MIT relicensing of VODKA.** Details are in [Licensing](docs/LICENSING.md), [Notices](NOTICE.md) and [upstream provenance](docs/UPSTREAM.md).

Thank you to VODKA's maintainers and the upstream projects whose work makes the compatibility layer possible.

