# Guide for AI assistants

This document explains how to help a user operate and maintain this repository without confusing preparation, verification and execution. `AGENTS.md` contains the corresponding contributor instructions.

## Project structure

The project combines an MIT-licensed PowerShell toolkit with the unchanged VODKA release and its complete matching source archive. The full release asset, `GTA_VI_Windows_Setup.zip`, also contains the supplied executable and torrent descriptor in `inputs/`. The source repository excludes those input files. VODKA and the other included or downloaded materials retain their own licenses and notices.

The default CMD entry invokes `-Action Start`: validate inputs, prepare a pinned portable downloader, download or resume data, verify it, place the supplied executable, prepare VODKA and missing runtimes, save configuration and launch. An explicitly supplied complete `GamePath`, or an existing saved complete folder, can be used without another full torrent transfer.

Keep these claims separate:

| Observation | What it establishes | What it does not establish |
| --- | --- | --- |
| A file exists | Something is present at that path | Authenticity, completeness or safety |
| The executable begins with an MZ header | A basic expected header is present | Supported game version or valid code |
| An EXE fingerprint is printed | An identifier for those bytes | A publisher endorsement |
| A downloaded package matches the pinned fingerprint | It matches the recorded release bytes | Absence of malicious behavior |
| Toolkit tests pass | The tested helper behavior worked | Successful Windows installation or gameplay |
| The runner starts | Execution was attempted | The game reached a playable state |

Use only the supplied torrent and inputs identified by the current manifest for the automated download route. Do not search for substitute game downloads, keys or protection-bypass tools. Preserve the project's existing security settings and verification behavior.

## Read before acting

Inspect the current versions of:

1. `README.md` and `docs/INSTALLATION.md`.
2. `config/upstream.json`, `config/downloader.json` and `config/game-inputs.json`.
3. `GTA-VI.ps1`, `scripts/GtaViSetup.psm1` and `scripts/GtaViDownload.psm1`.
4. The relevant tests and CI workflow.
5. The user's actual error text and selected paths.
6. `docs/UPSTREAM.md`, `docs/DOWNLOADER.md` and the applicable notices before changing or redistributing software.

Do not treat a previously remembered version or a GitHub search snippet as the current implementation. Use this repository's actual files as the source of truth for the wrapper's interface.

## CLI contract

The PowerShell entry point is `GTA-VI.ps1`. `Start-GTA-VI.cmd` invokes `-Action Start` using Windows PowerShell, without policy overrides or elevation. The documented actions are:

```text
Start, Menu, Check, Install, Runtimes, Configure, Setup, Launch, Launcher, Doctor
```

Parameters include `GamePath`, `DownloadRoot`, `TorrentPath`, `ExecutablePath`, `InstallRoot`, `Resolution`, `FrameRate`, `Console` and `DryRun`. `TorrentPath` and `ExecutablePath` let the same expected supplied inputs remain at other local paths; their manifest checks still apply. Resolutions are `1920x1080`, `2560x1440` and `3840x2160`; the frame-rate cap range is 30 through 240; console profiles are `series-s` and `series-x`.

Actual installation and execution are Windows x64 operations. Dry-run mode is designed to support inspection without network requests, file writes or process execution, including in a non-Windows validation environment.

Installation prefers the included ZIP and checksum document. It verifies both against their recorded values before extracting. Only when both bundle files are absent does it download the same pinned files. Do not silently ignore a partial or altered bundle or switch to an unpinned release.

`Start` performs preparation and then launches automatically. `Setup` prepares the installation, invokes the upstream runtime helper and saves configuration without launching. `Launch` starts from saved settings. `Launcher` opens the upstream graphical interface. `Menu` remains available for choosing an advanced action.

## Download contract

The supplied inputs are `inputs/game-data.torrent` and `inputs/game_scarlett_master.exe`, with expected sizes and SHA-256 values in `config/game-inputs.json`. The torrent data totals 223,880,932,870 bytes across 108 files; the separate executable is placed in the game folder after the data stage completes.

aria2 is downloaded automatically on first use from the official package recorded in `config/downloader.json`. It is not bundled in the release asset. Verify the pinned package and executable, preserve its accompanying notices, and use the existing helper rather than constructing an executable command string.

`DownloadRoot` is a dedicated managed workspace, defaulting to `GTA-VI-Game` beside the setup directory. The actual game folder is the torrent's root subfolder within that workspace. Before transfer, the toolkit saves `pending-download.json` in its local state directory so the CMD can resume a custom workspace and input paths automatically. It removes that record only after saving completed configuration. An explicit `GamePath` selects a completed existing installation; an explicit `DownloadRoot` can select a managed transfer even when an old saved game path is incomplete. Resume only matching metadata in a recognized workspace. Existing data is checked and reused, and post-completion seeding is disabled. Preserve partial files and control data after interruption.

The downloader reports progress, transfer speed and ETA. The fixed time table uses `bytes × 8 ÷ (Mbps × 1,000,000)` and describes a theoretical minimum at a sustained payload rate. Do not treat the table or an unstable live ETA as a promised finish time. Available peers, network throughput, disk checks and runtime preparation affect elapsed time.

## A useful diagnostic sequence

Begin by establishing the stage that failed. If the user is asking for a review rather than execution, do not launch anything.

For a known local game directory:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
.\GTA-VI.ps1 -Action Start -DryRun
.\GTA-VI.ps1 -Action Doctor
```

Use the actual user-provided path. Never assume that `D:` exists, that the Windows username matches the GitHub name, or that the game was downloaded just because its torrent descriptor exists.

For the authorized complete workflow, use `Start` with the supplied inputs or the user's complete `GamePath`. For preparation alone, use `Setup` or individual actions. `Start` can make a very large download and launch the game, so use dry-run or read-only checks when the task is only inspection. Preserve and report the first error if any stage fails.

## Local state

Default completed state is `%LOCALAPPDATA%\GTA-VI-Setup\settings.json`; pending transfer paths are in the neighboring `pending-download.json`. Default runtime installations live below `%LOCALAPPDATA%\GTA-VI-Setup\versions`, in a directory named for the pinned release. Start prints the resolved game folder and saved-settings path after preparation.

The installation retains `.gta-vi-upstream.zip` to verify relevant packaged files against the original release. Do not replace that archive or its expected fingerprint to make a failed check pass.

Game data stays in the external managed download workspace or a selected existing game folder, separate from the runtime installation. The full release's supplied inputs are packaging inputs, not source-repository files. Do not add them, completed game data, partial downloads, local settings, logs or caches to Git while troubleshooting. The prebuilt upstream archive under `bundled/` remains paired with its matching source and notices.

`third_party/vodka-v0.8.1-source.zip` contains all 1,399 files in the source snapshot for the included release. Users do not need to extract or compile it for normal setup. For source work, extract it outside this repository and inspect its `vodka-da4549a766325faecbd58d7c0b830b1614d2b44b` top-level folder. Keep upstream attribution and build-related files intact. Instructions inside that snapshot describe upstream development; do not mistake them for permission to replace this toolkit's safe setup contract or run upstream CI automatically. The GPL text is also directly readable at `third_party/VODKA-LICENSE.txt`.

## Handle errors without weakening the project

The CLI fails rather than silently continuing after a required error. Read the actual message; do not invent numeric error-code meanings that the implementation does not define.

| Failure | Appropriate response |
| --- | --- |
| Missing release inputs | Use the named complete release asset, or an existing complete `GamePath` |
| Input size or hash mismatch | Inspect the input package and recorded manifest without changing expected values |
| No peers or fluctuating ETA | Report the observed transfer state and preserve resume data |
| Interrupted transfer | Resume with the same managed workspace and torrent |
| Insufficient disk space | Check the download drive separately from the runtime installation drive |
| Unrecognized or mismatched workspace | Use a new dedicated destination or the matching saved transfer |
| Missing game files | Confirm directory level and completeness of the user's copy |
| Missing saved settings | Run Configure with supplied values |
| Invalid parameter | Use the documented accepted values |
| Network or TLS error | Inspect the documented endpoint and network availability |
| Archive/package mismatch | Stop and compare intended upstream release metadata |
| Unsafe ZIP entry | Treat as a failed package, not an extraction inconvenience |
| Existing destination | Inspect it and use a new dedicated location if appropriate |
| Blocked PowerShell helper | Explain the existing device policy or supported GUI route |
| Nonzero runner exit | Preserve output and identify the failing runtime/game stage |

Never suggest `Invoke-Expression` for downloaded text, disable certificate validation, skip hash checks, change execution policy automatically, add antivirus exclusions or broadly delete directories.

## Diagnostics and privacy

`Doctor` emits limited JSON to the console. It does not automatically upload reports. Treat even a redacted report as user data and review it before posting externally. Raw upstream logs can reveal personal paths; do not share them blindly.

Do not read browser stores, credential managers or unrelated environment variables to solve a launch problem. An AI assistant does not need the user's passwords or a copy of the full game.

## Package maintenance

Maintain each software package together with its manifest, provenance and required license/source materials. Keep VODKA's binary and source snapshot matched. Verify the portable downloader against its own manifest. Keep the supplied input fingerprints tied to the actual release inputs. Run the applicable tests for any affected behavior and retain separate runtime installations rather than mixing package versions.

Present the current release as a complete standalone package. Keep the repository About description exactly `Windows GTA-VI Porting` and use `GTA VI Windows Setup` as the release title. Its primary download asset is `GTA_VI_Windows_Setup.zip`, linked through `/releases/latest/download/GTA_VI_Windows_Setup.zip` so user-facing instructions follow the current release.

Do not copy GPL implementation into MIT helper files. Ordinary command-line invocation keeps the upstream program separate; its license and the licenses of its dependencies continue to apply to those programs.

## Reporting completion honestly

A useful completion report states which actions completed, what commands or tests ran, what platform was used, whether any runtime was executed and what remains unverified. Distinguish:

- Repository or documentation prepared.
- Static checks or helper tests passed.
- Tools installed on Windows.
- Game actually reached a visible playable state.

Only claim the stages supported by observed evidence. Do not invent screenshots, frame rates, clean antivirus results or a successful game launch.

