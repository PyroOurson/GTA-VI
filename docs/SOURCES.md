# Sources and pinned download provenance

Checked on **26 December 2026**. Use the exact versioned references below when reviewing this package.

## Tequila v0.7.1

| Topic | Primary source |
| --- | --- |
| Repository | [recompdev/tequila](https://github.com/recompdev/tequila) |
| Selected release | [v0.7.1 release](https://github.com/recompdev/tequila/releases/tag/v0.7.1) |
| Release metadata | [GitHub release API](https://api.github.com/repos/recompdev/tequila/releases/tags/v0.7.1) |
| Requirements and usage | [Tagged README](https://github.com/recompdev/tequila/blob/v0.7.1/README.md) |
| Earlier release's hardware testing limits | [v0.7.0 notes](https://github.com/recompdev/tequila/releases/tag/v0.7.0) |
| Published checksums | [SHA256SUMS.txt](https://github.com/recompdev/tequila/releases/download/v0.7.1/SHA256SUMS.txt) |
| Source commit | [2dc2158901de419991d1d2c8ff8d1de4b51bab73](https://github.com/recompdev/tequila/tree/2dc2158901de419991d1d2c8ff8d1de4b51bab73) |
| CLI declaration | [apps/larp/src/main.rs](https://github.com/recompdev/tequila/blob/v0.7.1/apps/larp/src/main.rs) |
| Engine selection | [apps/larp/src/native.rs](https://github.com/recompdev/tequila/blob/v0.7.1/apps/larp/src/native.rs) |
| Dependency helper | [scripts/get-runtimes.ps1](https://github.com/recompdev/tequila/blob/v0.7.1/scripts/get-runtimes.ps1) |
| Runtime data/cache configuration | [crates/larp-core/src/config.rs](https://github.com/recompdev/tequila/blob/v0.7.1/crates/larp-core/src/config.rs) |
| License | [GPL license](https://github.com/recompdev/tequila/blob/v0.7.1/LICENSE) |
| Credits and component origins | [ATTRIBUTION.md](https://github.com/recompdev/tequila/blob/v0.7.1/ATTRIBUTION.md) |

[`config/upstream.json`](../config/upstream.json) selects a fixed release. Setup does not silently switch to a newer upstream version. [UPSTREAM.md](UPSTREAM.md) records the bundled archive/source sizes, fingerprints and source inventory.

The tagged README is authoritative for this version's stated NVIDIA-only support. Older configuration documents may describe an earlier release. Issue reports are useful observations from reporters, not a substitute for a controlled test on the user's PC.

## Windows and optional GUI

- [Microsoft execution-policy documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1).
- [Microsoft Visual C++ supported redistributable guidance](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist); the reviewed installer is pinned in [`config/vcredist.json`](../config/vcredist.json).
- [Microsoft WebView2 runtime information](https://developer.microsoft.com/en-us/microsoft-edge/webview2/), for Tequila's optional graphical interface.
- [NVIDIA driver downloads](https://www.nvidia.com/Download/index.aspx), for the installed NVIDIA graphics hardware.

The CMD path uses the command-line runner. GPU and operating-system requirements do not guarantee every driver or hardware combination has been tested.

## Downloader and supplied inputs

[DOWNLOADER.md](DOWNLOADER.md) records aria2's pinned official package, license and source references. [`config/game-inputs.json`](../config/game-inputs.json) identifies the exact owner-supplied input files and the torrent payload size. This package adds no alternate game sources.

## Licensing and hosting

- [MIT license text and application instructions](https://choosealicense.com/licenses/mit/).
- [GitHub's repository licensing guide](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository).
- [GNU GPL v3, section 6](https://www.gnu.org/licenses/gpl-3.0.html#section6), covering object-code conveyance and corresponding source.
- [GitHub large-file information](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github).

Original toolkit files use MIT. Third-party software and game content retain their own terms; see [LICENSING.md](LICENSING.md) and [NOTICE.md](../NOTICE.md).

## Preserved Vodka release

[Toolkit v0.3.0](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) preserves the original Vodka package. Its permanent asset URL is [the v0.3.0 ZIP](https://github.com/PyroOurson/GTA-VI/releases/download/v0.3.0/GTA_VI_Windows_Setup.zip). A link through `releases/latest` is for the current release and must not be used as the archived package's download link.

## Validation

[VALIDATION.md](VALIDATION.md) records performed checks and their actual environments. The repository's workflow runs source/fixture checks and must not be described as gameplay verification.
