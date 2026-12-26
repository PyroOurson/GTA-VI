# Troubleshooting

Keep the terminal open and start with the first error. A later missing-file message can be a consequence of an earlier download or extraction failure.

## Quick reference

| Symptom | Likely stage | Useful next step |
| --- | --- | --- |
| `GTA-VI.ps1` is not recognized | Opening the toolkit | Open PowerShell in the extracted repository directory |
| Double-click entry reports a script-policy error | Opening Start | Follow the policy guidance below |
| `inputs` or a supplied input is missing | Selecting the download package | Use `GTA_VI_Windows_Setup.zip` from Releases |
| Input size or fingerprint differs | Checking supplied files | Check that both input files came from the complete package |
| Data download is stalled or ETA is unavailable | BitTorrent transfer | Check the current peer and connection status |
| Download was interrupted | BitTorrent transfer | Repeat Start with the same download workspace |
| Insufficient free space | Download workspace | Allow for the data payload, executable and tools |
| Required game file is missing | Folder selection | Check that the selected path immediately contains the EXE |
| Download or connection failure | Installation or runtimes | Check normal internet access and the documented source |
| Checksum or package mismatch | Verification | Stop; investigate the source or a changed installation |
| Running scripts is disabled | PowerShell policy | Use the supported GUI fallback or ask the device administrator |
| No saved game path | Configuration | Run `Configure` with the actual game directory |
| Runner starts and exits with an error | Runtime or game | Keep the console text and collect a diagnostic report |
| Missing WebView2 | Graphical launcher | Follow Microsoft's official WebView2 guidance; CMD launching does not require it |
| Missing Visual C++ DLL or Microsoft installer result | Dependency setup | Follow the Visual C++ section below |
| Unsupported Windows architecture or GPU | Platform check | Confirm the NVIDIA RTX / Windows x64 requirements |
| Slow first run, stutter or visual problems | Compatibility/performance | Establish a basic profile and change one option at a time |

## The release inputs are missing

Download [GTA_VI_Windows_Setup.zip](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip) and extract the complete archive. The startup script expects these files in the project's `inputs` folder:

- `game_scarlett_master.exe`
- `game-data.torrent`

GitHub's Code ZIP and automatically generated source archives do not contain those supplied inputs. Keep the extracted package together; running a copied CMD file without its neighboring scripts and folders will also fail.

If you already have a complete game folder, use `-Action Start -GamePath 'D:\Games\GTA6'` with its actual location.

## An input file has the wrong size or fingerprint

The expected input files are recorded in `config/game-inputs.json`. Start checks them before downloading or copying them. A mismatch can indicate a partial extraction, a different file or local changes.

Keep the filename and error message. Extract the input files from the complete package again and leave the recorded values unchanged. For a different completed installation, use the existing-folder route with `-GamePath`.

## The data download is stalled or has no ETA

The game data is transferred by BitTorrent. An internet connection alone does not determine the transfer rate; available peers and the data they can supply also matter. Read the current connection, peer, progress and speed information in the terminal.

When there is no useful transfer rate, an ETA may be unavailable or change sharply. Allow for initial peer discovery and existing-file checks. If the transfer remains idle, check the network connection and the first downloader error. Restarting the same command with the same workspace preserves resume data, but cannot create peers that are unavailable.

The [README time table](../README.md#how-long-will-the-download-take) assumes a sustained payload rate. It excludes verification and setup time, and is not a scheduled completion time for a particular torrent.

## The download was interrupted

Keep the managed download workspace and its partial files. Run `Start-GTA-VI.cmd` again: its `tequila-pending-download.json` record remembers the workspace and input paths. You can also repeat the same command with an explicit custom location:

```powershell
.\GTA-VI.ps1 -Action Start -DownloadRoot 'E:\Games\GTA-VI-Game'
```

The downloader checks existing pieces and resumes the remaining data. A period of disk activity with little network traffic can be part of that check. Closing the console interrupts the job, but existing partial files should stay in the workspace for the next verification pass. For a normal stop, press Ctrl+C once and let the downloader close before restarting.

## There is not enough free space

The torrent payload alone is 223,880,932,870 bytes, about 223.88 GB or 208.51 GiB. Plan for at least 250 GB free when choosing a download drive. The executable, tools, caches and saved data need room beyond the data payload.

Before starting, choose a drive with room for the whole installation. If a transfer stops for lack of space, keep its partial data, free space on that drive and resume in the same workspace. `-DownloadRoot` selects the download drive; `-InstallRoot` selects the smaller Tequila tool installation and does not redirect the large game-data transfer.

## The download workspace is rejected

`DownloadRoot` must be a dedicated workspace created or recognized by this toolkit for the selected torrent. The downloader avoids using an unrelated nonempty directory or a workspace associated with different metadata.

Use a new dedicated path for a new transfer, or the same intact workspace for a resumed transfer. To use an already completed game installation, pass its actual game folder with `-GamePath` instead of treating it as a new download workspace.

## PowerShell says running scripts is disabled

The CMD starts a PowerShell script. Under `Restricted`, Windows PowerShell blocks scripts, so the automatic download/setup workflow cannot begin. Microsoft documents `Restricted` as the default for Windows client computers. Policies such as `AllSigned`, and `RemoteSigned` for downloaded unsigned files, can also block this package. The supplied scripts are unsigned, and the toolkit does not change or bypass the policy. See [Microsoft's execution-policy documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1).

To inspect the effective policy without changing it, open Windows PowerShell and run:

```powershell
Get-ExecutionPolicy
Get-ExecutionPolicy -List
```

On a managed device, ask its administrator for an approved way to run these scripts. On a personal device, review the scripts and Microsoft's guidance before deciding how downloaded scripts should be allowed. Running the CMD as administrator by itself does not resolve every policy or signature requirement.

For an existing complete game folder, Tequila's own GUI is another interface. The portable archive is `bundled/tequila-win64-v0.7.1.zip`; verify its fingerprint before extracting it to a separate directory. The GUI requires the appropriate Microsoft Visual C++ runtime and WebView2. Open `tequila-launcher.exe`, select the game folder and use its Runtimes tab as described in the [tagged upstream README](https://github.com/recompdev/tequila/blob/v0.7.1/README.md). This manual route uses its own settings and data locations. It does not replace the toolkit's automatic torrent workflow.

For a Windows download warning or antivirus message, use the exact message to identify the issue; those are different from a script-policy error.

## A required game file is missing

Run the check against the exact folder you intend to use:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

The directory should contain `game_scarlett_master.exe` directly, alongside `appdata0.rpf` and the `data` subdirectory. In the example above, select `D:\Games\GTA6`, rather than `D:\Games` or `D:\Games\GTA6\data`.

For the automatic route, the game folder is the torrent's root subfolder inside `DownloadRoot`. Use the completed path reported by Start, rather than the workspace's parent directory. If the transfer is incomplete, rerun Start so it can resume the pending or recognized managed workspace, finish verification and place the supplied executable. Use `-DownloadRoot` explicitly if you need to select that managed workspace, or `-GamePath` for an existing complete folder.

## An executable already exists at the destination

The workflow preserves an existing executable with different contents instead of silently replacing it. Confirm whether the selected destination belongs to the intended torrent transfer or another installation. Keep other installations separate. Use `-GamePath` for a completed game folder you intend to retain.

## The portable downloader could not be prepared

aria2 is fetched automatically from the official release recorded in `config/downloader.json`; it is not embedded in the setup ZIP. Check the reported network error or package mismatch and confirm access to that source. The [downloader documentation](DOWNLOADER.md) records its package and source details.

## A checksum or package check fails

Installation stops when a file differs from the expected release. This can happen after an incomplete transfer, corruption, an upstream asset change or a local modification. Check the appropriate manifest, `config/upstream.json` for Tequila or `config/downloader.json` for aria2, and keep the reported filename and error text.

The bundled ZIP and checksum document are a pair. If the download omitted either file, extract a fresh copy of the complete setup package. Keep the expected fingerprints from the manifest unchanged while identifying the mismatch.

The toolkit keeps `.gta-vi-upstream.zip` inside its installed runtime directory. Removing that archive or updating files through the upstream launcher can also cause a mismatch. Use a separate clean installation for the pinned release and keep existing saves in place.

## Installation reports that the destination already exists

The toolkit avoids silently replacing an existing folder. First determine whether it is the intended pinned installation, an interrupted attempt, a different Tequila version or unrelated data.

Use a new, nonexistent `-InstallRoot` path for a separate installation and let the toolkit create it. The destination must be separate from the game and setup folders. Even an arbitrary empty folder is treated as an existing destination, so choose the new path without creating it first.

## The game path is not configured

Save it explicitly:

```powershell
.\GTA-VI.ps1 -Action Configure -GamePath 'D:\Games\GTA6'
```

Then use `Launch`. If you moved the game folder, run `Configure` again with its new path.

## A runtime download fails

`Runtimes` prepares the reviewed Microsoft Visual C++ x64 runtime when required and invokes the helper from the installed upstream release with the explicit D3D12, DLSS, Streamline and SDL3 components. A runtime download can fail separately from installation of the included Tequila ZIP.

Keep the error text and the component name. Check your internet connection and access to the source shown in the error, then rerun `Runtimes` after the connection issue is resolved. On a managed network, its administrator may need to review the blocked download.

## The GUI reports missing WebView2

Use [Microsoft's WebView2 page](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) and follow its official runtime instructions. The automatic CMD uses the command-line runner and does not require WebView2. A GUI dependency error is not a game-file error.

## The game starts, then crashes or renders incorrectly

Begin with the default Series S profile, 2560 × 1440 resolution and 60 FPS cap. Keep Classic mode and mods disabled while diagnosing the issue. The toolkit enforces `LARP_ENGINE=classic`; do not enable the experimental Native renderer as a routine fix. Record the exact error, game build, driver version and Tequila version. Change one setting at a time so that you can identify which adjustment helped.

For performance comparisons, keep the resolution, profile and test scene consistent. The FPS setting is a cap; measure the actual result in the game.

## Collect a useful diagnostic report

```powershell
.\GTA-VI.ps1 -Action Doctor
```

Doctor prints a local JSON summary to the terminal. Review any personal paths in this output or Tequila's logs before sharing them.

Include the following in a support request:

- Toolkit version and pinned Tequila version.
- The action that failed and the first error message.
- Windows version, CPU, GPU, RAM and display resolution.
- Whether the failure happened during input checks, downloading, data verification, runtime setup or launch.
- For a download issue, the displayed transfer rate, peer status and available disk space.
- A short reviewed diagnostic excerpt.

The error text and configuration summary are usually enough to start diagnosing the issue.


## The hardware check rejects this PC

This Tequila release supports Windows 10/11 x64 and NVIDIA RTX graphics. AMD Radeon, Intel Arc, integrated-only graphics and ARM Windows are outside its supported target. The CPU must meet the upstream AVX2 / x86-64-v3 requirement. Installing a different downloader or increasing download speed cannot change those requirements.

On a laptop or a desktop with several GPUs, verify that the NVIDIA driver is installed and that Windows can see the RTX card. Use Windows' normal graphics settings to select the appropriate GPU for the engine. Keep the reported hardware information when requesting help. The current platform check does not certify every graphics feature, driver version or memory requirement.

## Microsoft Visual C++ installation asks for approval or a restart

The Tequila Windows binaries depend on Microsoft Visual C++ x64 runtime files. If the required runtime is missing or too old, the setup uses the reviewed official redistributable. Its normal installer may ask for UAC approval. Confirm the expected Microsoft publisher in that prompt.

If installation requires a restart, save other work and restart Windows, then run `Start-GTA-VI.cmd` again. A reboot-required result is not a completed game launch. Do not repeatedly launch the game while the prerequisite installation is unfinished.

Keep the installer result and first error if installation fails. Do not download individual missing DLLs from DLL collection websites or disable signature checks. Review [Microsoft's supported redistributable guidance](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) for the official component.

## Tequila does not show my old Vodka progress

Tequila uses separate data and cache roots beneath `%LOCALAPPDATA%\GTA-VI-Setup\tequila`. The downloaded game files and wrapper settings do not contain all runtime save data. Your old Vodka save area is preserved separately.

Back up existing progress before any deliberate import. Use Tequila's documented save-import controls with the intended old save location; do not overwrite the new data/cache directory with the entire old one. Keep the [v0.3.0 package](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) available if you want to continue using Vodka.

## A saved Tequila setting is invalid

The active settings file is `%LOCALAPPDATA%\GTA-VI-Setup\tequila-settings.json`. Keep a backup before correcting its contents. An explicit complete `-GamePath` can recover an invalid Tequila configuration. Specify that path and supported display choices when configuring again. Do not delete the legacy Vodka `settings.json`, game data or saves to resolve a Tequila setting error.

## The upstream launcher updated itself

The toolkit verifies the installation against the pinned v0.7.1 archive. Files from a different upstream release will fail that check. Use a separate reviewed runtime installation or a complete toolkit update. Do not replace the retained archive or expected hashes merely to accept the changed files.
