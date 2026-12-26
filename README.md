# GTA VI

### Windows GTA-VI Porting

## [Download the Windows setup package](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip)

**Extract `GTA_VI_Windows_Setup.zip`, open the extracted folder, and double-click `Start-GTA-VI.cmd`. Keep the window open while setup downloads the data, prepares Tequila and launches.**

This release uses **Tequila v0.7.1 in Classic mode** for **Windows 10/11 x64 with an NVIDIA RTX GPU**. AMD Radeon, Intel Arc and integrated-only graphics configurations are not supported by this Tequila release. The [upstream README](https://github.com/recompdev/tequila/blob/v0.7.1/README.md) defines the hardware requirements.

| Package | Runtime | Downloaded game data | Starting profile |
| --- | --- | --- | --- |
| Toolkit v0.4.0 | Tequila v0.7.1, Classic | 223.88 GB across 108 files | Series S, 2560 × 1440, 60 FPS cap |

The named release ZIP includes the setup scripts, supplied executable and torrent descriptor, Tequila's portable Windows package, its matching source archive and these guides. Internet access is needed for the game-data transfer and additional runtime components. GitHub's **Code → Download ZIP** and automatic **Source code** archives do not include the supplied input pair.

**Want the Vodka package?** [The preserved v0.3.0 release](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) and its [original ZIP](https://github.com/PyroOurson/GTA-VI/releases/download/v0.3.0/GTA_VI_Windows_Setup.zip) remain available.

[Quick start](#quick-start) · [Requirements](#requirements) · [Download time](#how-long-will-the-download-take) · [Existing installations](#using-an-existing-installation) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [AI guide](docs/AI_GUIDE.md)

## Quick start

### 1. Download and extract

Get **`GTA_VI_Windows_Setup.zip`** from the [current release](https://github.com/PyroOurson/GTA-VI/releases/latest). Use Windows **Extract All** and open the extracted `GTA-VI` folder. Run the CMD from that folder, after extraction.

The folder should contain `Start-GTA-VI.cmd`, `GTA-VI.ps1`, `START-HERE.txt`, `inputs`, `bundled`, `config`, `scripts` and `third_party`. The complete release's `inputs` folder contains:

- `game-data.torrent`
- `game_scarlett_master.exe`

Keep these files and folders together. You do not need to install Git, Rust, a compiler or qBittorrent.

### 2. Choose a drive with enough space

For a new download, allow **at least 250 GB free on the download drive**, plus space on your Windows user-profile drive for the tools, saved data and caches. An SSD is recommended. The data alone is **223,880,932,870 bytes**, approximately **223.88 GB / 208.51 GiB**. Caches can grow during use.

By default, setup downloads into **`GTA-VI-Game` beside the extracted setup folder**. For example, `D:\Games\GTA-VI` uses `D:\Games\GTA-VI-Game`. The final game folder is the torrent's named subfolder inside that workspace. Setup prints the actual path.

To select another download drive, open PowerShell in the extracted setup folder and run:

```powershell
.\GTA-VI.ps1 -Action Start -DownloadRoot 'E:\Games\GTA-VI-Game'
```

Use a new dedicated workspace or the same managed workspace from an interrupted transfer.

### 3. Run Start-GTA-VI.cmd and wait

Double-click **`Start-GTA-VI.cmd`**. The automatic workflow:

1. Checks the selected setup inputs and platform requirements, then prepares Microsoft Visual C++ x64 if needed.
2. Prepares the pinned portable **aria2** downloader.
3. Downloads or resumes the 108 data files, showing progress, speed and estimated time remaining.
4. Checks the transfer and places the supplied executable in the completed game folder.
5. Installs the pinned Tequila package and prepares its selected graphics/input components.
6. Saves the paths and starts Tequila in Classic mode.

The equivalent PowerShell command is:

```powershell
.\GTA-VI.ps1 -Action Start
```

Keep the console open. If the official Microsoft Visual C++ installer asks for approval, confirm its Microsoft publisher; if it requires a restart, restart Windows and run the same CMD again. If a required stage fails, setup stops and leaves the error visible. The CMD respects the computer's PowerShell policy; see [script-policy help](docs/TROUBLESHOOTING.md#powershell-says-running-scripts-is-disabled) if Windows blocks it.

| Stage | What the window shows |
| --- | --- |
| Downloading | Preparing aria2, checking existing data, receiving pieces, speed and ETA |
| Preparing Tequila | Verifying and installing the runtime, then preparing missing dependencies |
| Saving | Remembering the completed game folder and display settings |
| Launching | Starting the Classic runner with the selected game executable |

The first game start can take additional time to prepare shaders. Download completion and shader preparation are separate stages.

### 4. Use the same CMD to play again

Run **`Start-GTA-VI.cmd`** again. Once a complete game folder has been saved, it is reused without another full data download. Keep the completed game folder and local runtime data in place.

To launch directly using saved configuration:

```powershell
.\GTA-VI.ps1 -Action Launch
```

## Requirements

The [tagged Tequila README](https://github.com/recompdev/tequila/blob/v0.7.1/README.md) lists:

| Component | Baseline for this package |
| --- | --- |
| Windows | Windows 10 or 11, x64, with current updates |
| GPU | NVIDIA RTX with at least 8 GB VRAM; AMD Radeon and Intel Arc are unsupported |
| CPU | AVX2 / x86-64-v3; upstream entry configuration is 6 cores and 12 threads |
| System memory | 16 GB minimum stated by upstream; 32 GB recommended |
| Storage | SSD recommended; at least 250 GB free on the download drive as a starting allowance |
| Shell | 64-bit Windows PowerShell 5.1 or newer, with local scripts permitted by the device's policy |
| Connection | Internet access for the data transfer and selected runtime downloads |

A Windows version alone does not establish game compatibility. Drivers, CPU instruction support, GPU features and available memory also matter.

The **60 FPS setting is a cap**, not a promised frame rate. The included Series S / 1440p profile is a starting configuration. After a successful start, change one setting at a time.

The upstream v0.7.0 notes state that the build was **not tested on RTX 50 or low-memory cards**; the v0.7.1 release does not establish testing on every such configuration. This package has not been gameplay-tested on an RTX 5080. See the [upstream notes](https://github.com/recompdev/tequila/releases/tag/v0.7.0) and [our validation scope](#validation-scope).

## How long will the download take?

These are theoretical minimum transfer times for the **223.88 GB payload** at a sustained payload rate. File checks, dependency setup and shader preparation add time.

| Sustained rate | Approximate payload speed | Minimum transfer time |
| ---: | ---: | ---: |
| 25 Mbps | 3.125 MB/s | 19 h 54 min |
| 50 Mbps | 6.25 MB/s | 9 h 57 min |
| 100 Mbps | 12.5 MB/s | 4 h 59 min |
| 250 Mbps | 31.25 MB/s | 1 h 59 min |
| 500 Mbps | 62.5 MB/s | 1 hour |
| 1,000 Mbps | 125 MB/s | 30 min |

This setup uses **aria2, not qBittorrent**. The toolkit sets no fixed download-speed cap. Actual speed depends on peers, their upload capacity, your connection and storage. A faster CPU or graphics card cannot create unavailable peer bandwidth. Follow the live speed and ETA in the console.

To pause, press **Ctrl+C once** and let the downloader stop. Leave its partial files and state in place, then run the same CMD to resume. A verification pass can show disk activity before network traffic increases. During transfer, BitTorrent can exchange pieces with peers; the configured workflow stops seeding when the download completes. [Download troubleshooting](docs/TROUBLESHOOTING.md#the-data-download-is-stalled-or-has-no-eta) explains stalled transfers.

## Using an existing installation

### Use a completed game folder

```powershell
.\GTA-VI.ps1 -Action Start -GamePath 'D:\Games\GTA6'
```

Choose the folder directly containing `game_scarlett_master.exe`, `appdata0.rpf` and the `data` directory. This route prepares Tequila around those existing files and skips the full torrent transfer.

### Keep Vodka available

The [Vodka release v0.3.0](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) is preserved with its own download. Extract the new Tequila package into a separate setup folder. Tequila receives a separate runtime installation and separate settings, data and cache paths.

When no Tequila configuration exists, the toolkit can read the old setup's saved game location and display preferences. It does not use the old Vodka runtime folder as a Tequila installation or overwrite the old settings file. A compatible managed partial download can also be resumed using its recorded paths.

Game progress belongs to the runtime's save area, separately from the downloaded game files. Existing Vodka saves are preserved. If you want to transfer progress, keep a backup and use the launcher's save-import interface for the intended source and destination; do not overwrite entire data or cache directories between engines.

## Commands

Run these from the extracted setup folder. Put paths containing spaces in quotes.

| Action | Purpose | Starts the game? |
| --- | --- | --- |
| `Start` | Download or reuse data, prepare Tequila, save configuration and launch | Yes |
| `Menu` | Open the advanced interactive menu | Depends on the selected action |
| `Check` | Inspect the expected game-folder layout and basic executable header | No |
| `Install` | Verify and install the pinned Tequila package | No |
| `Runtimes` | Prepare the selected official runtime components | No |
| `Configure` | Save the game path and display choices | No |
| `Setup` | Install Tequila, prepare runtimes and save configuration | No |
| `Launch` | Verify the installed package and invoke Classic mode | Yes |
| `Launcher` | Open Tequila's graphical interface | Opens the interface |
| `Doctor` | Print a limited local diagnostic summary | No |

Preview the automatic workflow without network activity, file writes or process launches:

```powershell
.\GTA-VI.ps1 -Action Start -DryRun
```

Inspect a game folder or prepare it without launching:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
.\GTA-VI.ps1 -Action Setup -GamePath 'D:\Games\GTA6'
```

Save display choices:

```powershell
.\GTA-VI.ps1 -Action Configure `
    -GamePath 'D:\Games\GTA6' `
    -Resolution '2560x1440' `
    -FrameRate 60 `
    -Console 'series-s'
```

Accepted resolutions are `1920x1080`, `2560x1440` and `3840x2160`; the frame-rate cap is 30 through 240; the console profile is `series-s` or `series-x`.

For the graphical interface:

```powershell
.\GTA-VI.ps1 -Action Launcher
```

The GUI requires Microsoft WebView2 and manages its own preferences. The CMD launch path uses the separate command-line engine and does not require WebView2. The toolkit selects **Classic mode** explicitly and keeps mods disabled for its launch path. Tequila's optional experimental Native renderer is outside this automatic setup flow.

## What is included

| Component | Delivery |
| --- | --- |
| Original setup scripts, guides and tests | Included under the repository's MIT license |
| Supplied executable and torrent descriptor | Included in the named release ZIP under `inputs/` |
| Tequila v0.7.1 Windows package | `bundled/tequila-win64-v0.7.1.zip` |
| Published Tequila checksums | `bundled/tequila-v0.7.1-SHA256SUMS.txt` |
| Matching Tequila source and notices | `third_party/tequila-v0.7.1-source.zip` and accompanying license/provenance files |
| aria2 portable downloader | Downloaded automatically from its pinned upstream package when needed |
| Microsoft Visual C++ x64 | Prepared from the reviewed official redistributable when missing or too old; approval/restart may be required |
| Microsoft Direct3D 12, NVIDIA DLSS and Streamline, SDL3 | Prepared by the verified upstream helper using an explicit component selection |
| 108 game-data files | Downloaded from the supplied torrent, or reused from an existing complete folder |

The game-data payload is obtained during setup. Keep the included upstream archives intact; their licenses, shaders, helper scripts and build sources are part of the package. [Upstream provenance](docs/UPSTREAM.md) records the exact version, source commit and fingerprints. [Downloader provenance](docs/DOWNLOADER.md) records aria2 separately.

## Where files are stored

| Default location | Contents |
| --- | --- |
| `%LOCALAPPDATA%\GTA-VI-Setup\tequila-settings.json` | Tequila setup paths and display preferences |
| `%LOCALAPPDATA%\GTA-VI-Setup\tequila-pending-download.json` | Paths for the current Tequila transfer and automatic resume |
| `%LOCALAPPDATA%\GTA-VI-Setup\versions\tequila\v0.7.1` | Pinned Tequila installation |
| `%LOCALAPPDATA%\GTA-VI-Setup\tequila\data` | Tequila runtime data and per-title save/settings area |
| `%LOCALAPPDATA%\GTA-VI-Setup\tequila\cache` | Tequila's generated cache |
| `GTA-VI-Game` beside the setup folder | Managed download workspace and the torrent's game subfolder |
| Your explicit `-GamePath` | An existing complete game folder |

The current torrent's game subfolder is `GTA6.Xbox.v1.0.2.1-CYBERLEEK`. The toolkit prints the resolved path after preparation. Its pending-transfer record is removed after completed configuration is saved. Old Vodka settings and pending-transfer records remain separate.

`-InstallRoot` can select another dedicated runtime directory. Choose a new path and let the toolkit create it, or use an intact matching installation created by this toolkit. Keep it separate from the setup and game folders. The installed `.gta-vi-upstream.zip` is retained for verification and should stay in place.

## Package verification and updates

[`config/upstream.json`](config/upstream.json), [`config/downloader.json`](config/downloader.json), [`config/vcredist.json`](config/vcredist.json) and [`config/game-inputs.json`](config/game-inputs.json) record the selected packages, Microsoft prerequisite and input files. The toolkit checks the paired Tequila archive and checksum document before extraction and checks packaged files before execution. A partial or altered bundle stops setup. If both Tequila bundle files are absent, installation can retrieve the same pinned release from its documented upstream source.

The installed runtime stays pinned to **Tequila v0.7.1**. Updating that installation through the upstream GUI can make its files differ from this toolkit's manifest. Use a separate installation for a different runtime version, or install a reviewed complete toolkit update.

## Validation scope

[Validation](docs/VALIDATION.md) records the checks actually completed and their environments. Package fingerprints, source review and synthetic setup tests support the behavior they inspect. They do **not** establish a clean malware scan, compatibility with every PC or a successful game session. No complete game download or end-to-end gameplay test was performed for this package in the preparation environment. Tequila's [release notes](https://github.com/recompdev/tequila/releases/tag/v0.7.1) and [issue reports](https://github.com/recompdev/tequila/issues) remain relevant for engine-specific problems.

## If something goes wrong

Keep the first error and the stage that failed. Run `-Action Doctor`, review its local output, and use [Troubleshooting](docs/TROUBLESHOOTING.md). Include the toolkit/runtime versions, Windows version, CPU, GPU, RAM and a short error excerpt when requesting help. A detection or failed fingerprint check should be investigated before execution continues.

## For AI assistants and contributors

Read [`AGENTS.md`](AGENTS.md), the [AI guide](docs/AI_GUIDE.md) and the relevant implementation before changing behavior. [Contributing](CONTRIBUTING.md) covers development, [Publishing](docs/PUBLISHING.md) covers release packaging, and [Sources](docs/SOURCES.md) lists primary references.

## License and acknowledgments

The original toolkit code, tests and documentation use the [MIT License](LICENSE), copyright 2026 PyroOurson. Tequila retains **GPL-3.0-or-later** and its component notices, including credit to VODKA and the other projects listed in its [attribution](https://github.com/recompdev/tequila/blob/v0.7.1/ATTRIBUTION.md). The matching source and [GPL text](third_party/TEQUILA-LICENSE.txt) are included. Vendor components and game content retain their own terms. See [Licensing](docs/LICENSING.md) and [Notices](NOTICE.md).
