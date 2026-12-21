# Troubleshooting

Keep the terminal open and start with the first error. A later missing-file message can be a consequence of an earlier download or extraction failure.

## Quick reference

| Symptom | Likely stage | Useful next step |
| --- | --- | --- |
| `GTA-VI.ps1` is not recognized | Opening the toolkit | Open PowerShell in the extracted repository directory |
| Double-click entry reports a script-policy error | Opening the menu | `Start-GTA-VI.cmd` respects the same policy; follow the policy guidance below |
| Required game file is missing | Folder selection | Check that the selected path immediately contains the EXE |
| Download or connection failure | Installation or runtimes | Check normal internet access and the documented source |
| Checksum or package mismatch | Verification | Stop; investigate the source or a changed installation |
| Running scripts is disabled | PowerShell policy | Use the supported GUI fallback or ask the device administrator |
| No saved game path | Configuration | Run `Configure` with the actual game directory |
| Runner starts and exits with an error | Runtime or game | Keep the console text and collect a diagnostic report |
| Missing WebView2 | Graphical launcher | Follow Microsoft's official WebView2 installation guidance |
| Slow first run, stutter or visual problems | Compatibility/performance | Establish a basic profile and change one option at a time |

## PowerShell says running scripts is disabled

The current PowerShell policy is preventing the script or an upstream helper from running. On a managed device, ask its administrator which installation method is available.

For the GUI route, VODKA is already in `bundled/vodka-win64-v0.8.1.zip`. Verify it against the recorded checksum, extract it to a separate dedicated directory, and open `vodka-launcher.exe`. Select your game folder in **Settings → Launcher → Folders**, prepare the components on **System → Runtimes**, then use **Play**. This route uses VODKA's own interface and settings.

For a Windows download warning or antivirus message, use the exact message to identify the issue; those are different from a script-policy error.

## A required game file is missing

Run the check against the exact folder you intend to use:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

The directory should contain `game_scarlett_master.exe` directly, alongside `appdata0.rpf` and the `data` subdirectory. In the example above, select `D:\Games\GTA6`, rather than `D:\Games` or `D:\Games\GTA6\data`.

If you began with a separate executable and torrent descriptor, check that the associated data download has finished and that the executable is in the completed data folder. Then rerun `Check` with that folder's path.

## A checksum or package check fails

Installation stops when a file differs from the expected release. This can happen after an incomplete transfer, corruption, an upstream asset change or a local modification. Check the version in `config/upstream.json` and keep the reported filename and error text.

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
- Whether the failure happened before download, during runtime setup or after launch.
- A short reviewed diagnostic excerpt.

The error text and configuration summary are usually enough to start diagnosing the issue.

