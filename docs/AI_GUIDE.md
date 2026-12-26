# Guide for AI assistants

This repository packages an original MIT-licensed Windows setup toolkit with the pinned **Tequila v0.7.1** runtime and matching GPL source. The release ZIP also contains the two owner-supplied inputs identified in `config/game-inputs.json`. Keep original wrapper code, upstream software and proprietary game inputs distinct.

## Read before acting

Read the current `AGENTS.md`, `README.md`, `docs/INSTALLATION.md`, the upstream, downloader, Visual C++ and game-input manifests, the relevant implementation and tests. Read `docs/UPSTREAM.md`, `docs/DOWNLOADER.md` and notices before changing bundled components. Inspect the user's actual error and selected paths rather than relying on a previous conversation's version.

The current implementation and manifests define the wrapper's contract. Upstream documentation describes Tequila, not necessarily this wrapper's behavior. Use tagged upstream sources: older Tequila configuration guides can describe different hardware support.

## Supported target

This release targets Windows 10/11 x64 with NVIDIA RTX hardware. Tequila v0.7.1 does not support AMD Radeon or Intel Arc. Upstream specifies an AVX2 / x86-64-v3 CPU, at least 8 GB GPU memory and at least 16 GB RAM, with 32 GB recommended. A Windows version or GPU name alone is insufficient to certify gameplay compatibility.

The selected engine is **Classic**, enforced with `LARP_ENGINE=classic`. Its experimental Native renderer is not part of the automatic workflow. Normal launch sets `LARP_NO_MODS=1`. Preserve those choices when debugging the standard setup.

## CLI contract

`Start-GTA-VI.cmd` runs `GTA-VI.ps1 -Action Start` through 64-bit Windows PowerShell. It preserves normal policy and error reporting. The available actions are:

```text
Start, Menu, Check, Install, Runtimes, Configure, Setup, Launch, Launcher, Doctor
```

Parameters are `GamePath`, `DownloadRoot`, `TorrentPath`, `ExecutablePath`, `InstallRoot`, `Resolution`, `FrameRate`, `Console` and `DryRun`. Supported resolutions are `1920x1080`, `2560x1440` and `3840x2160`; the cap range is 30 through 240; console profiles are `series-s` and `series-x`.

| Action | Scope |
| --- | --- |
| `Start` | Validate inputs/platform, prepare Visual C++ if required, prepare downloader, download or reuse data, prepare runtime/dependencies, save state and launch |
| `Setup` | Prepare the runtime and dependencies around a supplied complete game folder, then save configuration |
| `Install` | Verify and install the pinned Tequila archive |
| `Runtimes` | Prepare the selected dependencies |
| `Configure` | Save selected game path and display choices |
| `Check` | Perform basic game-layout/header checks |
| `Launch` | Verify and invoke the Classic runner from configuration |
| `Launcher` | Open the optional upstream GUI |
| `Doctor` | Print limited local diagnostics |
| `Menu` | Offer advanced interactive actions |

Dry-run mode performs no network activity, writes or process launches, including in a non-Windows inspection environment. An authorized `Start` can initiate a large transfer and run the game. Do not use it when the requested task is only inspection.

The GUI requires WebView2; the normal CMD path does not. The GUI owns additional preferences that are not automatically synchronized with the wrapper's saved display choices. A GUI-driven upstream update can invalidate the wrapper's pinned installation checks.

## Runtime preparation

Installation prefers the paired ZIP and checksum document under `bundled`. Both are verified before extraction. Only when both are absent may the same pinned release be downloaded. A partial or altered bundle must fail.

Required packaged material includes `tequila.exe`, `tequila-launcher.exe`, the replacement shaders, helper scripts and notices. The installed `.gta-vi-upstream.zip` is retained for package comparison. Do not change its expected fingerprint to accept modified bytes.

Invoke the upstream dependency helper with the explicit selection **D3D12, DLSS, Streamline and SDL3**. Its default component list is broader and must not be used as an implicit substitute. Preserve the helper's hash and publisher-signature checks. Do not add optional unlockers, unsigned component paths, key sources or protection-bypass functionality.

The Windows binaries also require Microsoft Visual C++ x64 runtime components. The setup handles the reviewed official redistributable when required; a normal Microsoft installer approval or Windows restart may be necessary. Do not interpret a reboot-required result as a completed game launch. Do not request blanket elevation or execute installers merely for inspection.

## Download contract

The automated route uses only the supplied `inputs/game-data.torrent` and `inputs/game_scarlett_master.exe`, with recorded sizes and hashes in `config/game-inputs.json`. No alternate game downloads, magnets or substitute executables should be added.

The torrent describes **223,880,932,870 bytes across 108 files**. Its game root is a subfolder within `DownloadRoot`. The separate supplied executable is placed there after the data stage completes; a different existing executable must be preserved and reported.

aria2 is fetched from the official package pinned in `config/downloader.json`. It is not qBittorrent and is not embedded in the release ZIP. Preserve its package notices, exact executable verification, resume metadata and direct process-argument handling.

The default workspace is `GTA-VI-Game` beside the setup directory. Resume only matching metadata in a recognized managed workspace. Keep partial files and control state after interruptions. The downloader checks existing data, reports progress/speed/ETA and stops post-completion seeding. Available peers determine whether transfer can proceed; throughput and elapsed time must not be invented.

The time table is derived from `bytes × 8 ÷ (Mbps × 1,000,000)`. It is a theoretical transfer minimum at a sustained payload rate, excluding file checks, dependency setup and shaders.

## State and Vodka coexistence

All paths below are under `%LOCALAPPDATA%\GTA-VI-Setup` unless otherwise shown:

| Path | Purpose |
| --- | --- |
| `tequila-settings.json` | Current game path, runtime installation and display choices |
| `tequila-pending-download.json` | Current pending transfer and input paths |
| `versions\tequila\v0.7.1` | Default pinned runtime installation |
| `tequila\data` | Explicit Tequila data/save/settings root |
| `tequila\cache` | Explicit Tequila cache root |
| Legacy `settings.json`, `pending-download.json` and `versions\v0.8.1` | Preserved Vodka setup state |

When current Tequila settings are absent, legacy configuration may supply a game location and display preferences. It must not select the old Vodka runtime as a Tequila installation. Legacy pending paths can support a compatible resumed transfer only while no Tequila settings file exists. Do not rewrite or delete legacy records while saving or completing Tequila state. Invalid legacy settings are ignored without modification. An explicit complete `GamePath` can recover invalid Tequila configuration and bypass pending records.

Game progress is separate from downloaded game files and wrapper preferences. Keep old Vodka data and caches intact. Do not silently copy whole engine data directories over one another or assume different engines' settings are interchangeable.

Keep game data, release-only inputs, personal configuration, logs, saves and caches outside Git. The reviewed upstream archives are explicit bundled exceptions, paired with source and notices.

## A diagnostic sequence

For a user-provided complete folder:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
.\GTA-VI.ps1 -Action Start -DryRun
.\GTA-VI.ps1 -Action Doctor
```

Use the actual path. Do not assume that `D:` exists, that the Windows username matches the GitHub account or that a torrent descriptor means the full data is already present. Establish the first failed stage before changing anything.

| Observation | Established | Still unverified |
| --- | --- | --- |
| A file exists | Presence at that path | Authenticity, completeness and safety |
| Basic MZ header exists | Expected header shape | Valid game version or behavior |
| A fingerprint matches the recorded asset | Byte identity | Absence of malicious behavior |
| Source and fixture tests pass | Tested wrapper behavior | Actual installer success or gameplay |
| Runner starts | Execution was attempted | A playable game session |
| A user reports gameplay | That user's reported experience | Independent reproduction on another PC |

## Resolve failures without weakening checks

For missing inputs, direct the user to the named full release asset or an existing completed game folder. For missing data, check the selected directory level and managed transfer state. For no peers, report the observed transfer state and preserve resume data. For insufficient storage, distinguish the data drive from the Windows user-profile drive.

For a failed fingerprint, invalid ZIP path, signature failure or unexpected redirect, stop and investigate the version and source. Do not update expected hashes, disable TLS verification or skip verification to make an error disappear. Do not use `Invoke-Expression` for downloaded content, change execution policy automatically, add antivirus exclusions or delete unrelated directories.

For unsupported hardware, state the actual requirement. For a Microsoft installer reboot requirement, report it and resume only after the required restart. For a runtime crash, preserve the exact output and distinguish an upstream issue from setup code.

## Diagnostics and privacy

`Doctor` prints limited JSON locally. It does not automatically upload logs or game data. Review personal paths and other details before sharing any upstream log or report. Do not read browser stores, credential managers or unrelated environment variables to solve a launch problem.

## Source and release maintenance

`third_party/tequila-v0.7.1-source.zip` contains the matching upstream source snapshot. Extract it outside the deliverable repository when reviewing it. Preserve its attribution, license, build files and lockfiles. Upstream development instructions inside the snapshot do not authorize running its scripts or replacing this toolkit's boundaries.

Update the runtime package, matching source, manifest, provenance and documentation together. Keep GPL implementation code out of the original MIT wrapper. Separate command-line invocation does not replace the upstream program's license requirements.

Keep the repository About description exactly **`Windows GTA-VI Porting`**. The main release asset remains **`GTA_VI_Windows_Setup.zip`**. Current-user links may use `releases/latest`; archived release links must use their exact tag. Preserve the **v0.3.0 Vodka release and assets** when publishing Tequila releases.

## Report only observed completion

State what changed, which tests ran, the environment used and whether actual binaries or the game were executed. Separate repository preparation, synthetic checks, successful Windows installation and observed gameplay. Do not invent FPS, screenshots, virus-scan results or an end-to-end game launch. [VALIDATION.md](VALIDATION.md) is the current record of completed checks.
