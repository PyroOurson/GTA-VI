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

This means your current PowerShell policy does not permit the script or an upstream helper. It does not prove the script contains malware, and it is not a reason to turn off security controls.

This toolkit does not change execution policy. On a managed device, ask its administrator about the intended software-installation process.

For the GUI route, the official VODKA ZIP is already in `bundled/vodka-win64-v0.8.1.zip`. Verify it against the recorded checksum, extract it to a separate dedicated directory, and open its launcher. The same package is available from the [official VODKA release](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1). Select your game folder in **Settings → Launcher → Folders**. Its **System → Runtimes** page prepares the components, and **Play** starts the game. This fallback uses VODKA's own interface and does not make the PowerShell toolkit run under a blocked policy.

If Windows reports a downloaded-file warning or an antivirus detection, distinguish that from an execution-policy message. Review the specific warning rather than treating every security message as the same problem.

## A required game file is missing

Run the check against the exact folder you intend to use:

```powershell
.\GTA-VI.ps1 -Action Check -GamePath 'D:\Games\GTA6'
```

The directory should contain `game_scarlett_master.exe` directly. Selecting `D:\Games` or `D:\Games\GTA6\data` is not the same thing. A download descriptor or an isolated executable cannot pass as a complete installation.

If the directory is correct but files are absent, fix the completeness of your legitimate local copy. Do not download replacement DLLs from generic DLL sites or arbitrary issue comments.

## A checksum or package check fails

Stop before execution. Possible causes include an incomplete transfer, a changed upstream release asset, corruption or a local modification. A hash mismatch does not identify which cause applies.

Do not replace the expected fingerprint with whatever was downloaded. Do not delete verification code. Check the version in `config/upstream.json` against the intended upstream release, then investigate or report the mismatch.

The bundled ZIP and checksum document are a pair. If a partial repository download omitted one of them, obtain the complete repository package again. If either file's contents differ from the manifest, stop and investigate; the installer will not silently ignore the failed bundle and proceed through another route.

The toolkit keeps `.gta-vi-upstream.zip` inside its installed runtime directory. Removing that archive or allowing the upstream launcher to update files can cause verification to fail. Use a separate clean installation for the pinned release instead of mixing files from different versions. Preserve saves and review directories before removing anything.

## Installation reports that the destination already exists

The toolkit avoids silently replacing an existing folder. First determine whether it is the intended pinned installation, an interrupted attempt, a different VODKA version or unrelated data.

Use a new, nonexistent `-InstallRoot` path if you need a separate installation, and let the toolkit create it. Even an arbitrary empty folder is not accepted as an existing installation. Do not choose the game directory, this repository or a folder that holds unrelated files. Never use a broad delete command to clear the error.

## The game path is not configured

Save it explicitly:

```powershell
.\GTA-VI.ps1 -Action Configure -GamePath 'D:\Games\GTA6'
```

Then use `Launch`. If you moved the game folder, update the saved path. Do not edit the source code to hard-code a personal directory.

## A runtime download fails

`Runtimes` invokes the verified helper from the installed upstream release. The helper makes additional downloads. A successful VODKA ZIP download therefore does not guarantee that every dependency host is reachable.

Keep the error text. Check the source domain, network connection and any device policy. Retry only after understanding a transient failure. Do not swap in a random mirror or remove signature checks to force progress.

## The GUI reports missing WebView2

Use [Microsoft's WebView2 page](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) and follow its official runtime instructions. The upstream command-line runner is a separate interface from the graphical launcher; a GUI dependency error is not necessarily a game-file error.

## The game starts, then crashes or renders incorrectly

The toolkit can prepare software and call the documented runner. It cannot guarantee that a particular game build, driver or hardware combination is supported.

Begin with the default Series S profile and a moderate output resolution. Keep native mods disabled for the first diagnosis. Record the exact error, profile and runtime version. Change one setting at a time so that a successful change can be identified.

Do not infer an FPS result from the CPU or GPU model alone. A 60 FPS cap is not a measured frame rate, and generated frames are not the same measurement as native rendered frames.

## Collect a useful diagnostic report

```powershell
.\GTA-VI.ps1 -Action Doctor
```

Doctor prints limited JSON to the terminal and does not upload it. Review the output before sharing it. If you also collect VODKA's logs, check them for personal paths or other sensitive details.

Include the following in a support request:

- Toolkit version and pinned VODKA version.
- The action that failed and the first error message.
- Windows version, CPU, GPU, RAM and display resolution.
- Whether the failure happened before download, during runtime setup or after launch.
- A short reviewed diagnostic excerpt.

Do not attach game executables, archives, saved credentials, license material or large unreviewed diagnostic bundles. Support does not require a copy of the game.

