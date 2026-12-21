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
| Missing WebView2 | Graphical launcher | Follow Microsoft's official WebView2 installation guidance |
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

Keep the managed download workspace and its partial files. Run `Start-GTA-VI.cmd` again: its pending-download record remembers the workspace and input paths. You can also repeat the same command with an explicit custom location:

```powershell
.\GTA-VI.ps1 -Action Start -DownloadRoot 'E:\Games\GTA-VI-Game'
```

The downloader checks existing pieces and resumes the remaining data. A period of disk activity with little network traffic can be part of that check. Closing the console interrupts the job, but existing partial files should stay in the workspace for the next verification pass. For a normal stop, press Ctrl+C once and let the downloader close before restarting.

## There is not enough free space

The torrent payload alone is 223,880,932,870 bytes, about 223.88 GB or 208.51 GiB. Plan for at least 250 GB free when choosing a download drive. The executable, tools, caches and saved data need room beyond the data payload.

Before starting, choose a drive with room for the whole installation. If a transfer stops for lack of space, keep its partial data, free space on that drive and resume in the same workspace. `-DownloadRoot` selects the download drive; `-InstallRoot` selects the smaller VODKA tool installation and does not redirect the large game-data transfer.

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

For an existing complete game folder, the GUI route is available through `bundled/vodka-win64-v0.8.1.zip`. Verify it against the recorded checksum, extract it to a separate dedicated directory, and open `vodka-launcher.exe`. Select your game folder in **Settings → Launcher → Folders**, prepare the components on **System → Runtimes**, then use **Play**. This route uses VODKA's own interface and settings; the automatic torrent workflow is the PowerShell Start action.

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

Installation stops when a file differs from the expected release. This can happen after an incomplete transfer, corruption, an upstream asset change or a local modification. Check the appropriate manifest, `config/upstream.json` for VODKA or `config/downloader.json` for aria2, and keep the reported filename and error text.

The bundled ZIP and checksum document are a pair. If the download omitted either file, extract a fresh copy of the complete setup package. Keep the expected fingerprints from the manifest unchanged while identifying the mismatch.

The toolkit keeps `.gta-vi-upstream.zip` inside its installed runtime directory. Removing that archive or updating files through the upstream launcher can also cause a mismatch. Use a separate clean installation for the pinned release and keep existing saves in place.

## Installation reports that the destination already exists

The toolkit avoids silently replacing an existing folder. First determine whether it is the intended pinned installation, an interrupted attempt, a different VODKA version or unrelated data.

Use a new, nonexistent `-InstallRoot` path for a separate installation and let the toolkit create it. The destination must be separate from the game and setup folders. Even an arbitrary empty folder is treated as an existing destination, so choose the new path without creating it first.

## The game path is not configured

Save it explicitly:

```powershell
.\GTA-VI.ps1 -Action Configure -GamePath 'D:\Games\GTA6'
```

Then use `Launch`. If you moved the game folder, run `Configure` again with its new path.

## A runtime download fails

`Runtimes` invokes the helper from the installed upstream release to download the additional components. A runtime download can fail separately from installation of the included VODKA ZIP.

Keep the error text and the component name. Check your internet connection and access to the source shown in the error, then rerun `Runtimes` after the connection issue is resolved. On a managed network, its administrator may need to review the blocked download.

## The GUI reports missing WebView2

Use [Microsoft's WebView2 page](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) and follow its official runtime instructions. The upstream command-line runner is a separate interface from the graphical launcher; a GUI dependency error is not necessarily a game-file error.

## The game starts, then crashes or renders incorrectly

Begin with the default Series S profile, 2560 × 1440 resolution and 60 FPS cap. Keep native mods disabled while diagnosing the issue. Record the exact error, game build, driver version and VODKA version. Change one setting at a time so that you can identify which adjustment helped.

For performance comparisons, keep the resolution, profile and test scene consistent. The FPS setting is a cap; measure the actual result in the game.

## Collect a useful diagnostic report

```powershell
.\GTA-VI.ps1 -Action Doctor
```

Doctor prints a local JSON summary to the terminal. Review any personal paths in this output or VODKA's logs before sharing them.

Include the following in a support request:

- Toolkit version and pinned VODKA version.
- The action that failed and the first error message.
- Windows version, CPU, GPU, RAM and display resolution.
- Whether the failure happened during input checks, downloading, data verification, runtime setup or launch.
- For a download issue, the displayed transfer rate, peer status and available disk space.
- A short reviewed diagnostic excerpt.

The error text and configuration summary are usually enough to start diagnosing the issue.

