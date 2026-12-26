# Validation record

**Review date:** 26 December 2026

**Package:** toolkit v0.4.0, Tequila v0.7.1, Classic launch path.

## Completed local checks

| Suite | Result | Scope |
| --- | --- | --- |
| Python repository checks | 12 passed | Package pins, source and license pairing, supplied-input manifest, relative links and original script boundaries |
| Setup fixtures | 95 passed | Extraction, launch arguments, environment cleanup, Windows/x64/RTX preflight, legacy settings isolation and Microsoft prerequisite handling |
| Download fixtures | 69 passed; 1 Windows-only check skipped | Torrent parsing, safe paths, owned workspace resume, storage accounting, completion and failure handling |
| Automatic start fixtures | 31 passed | Existing folders, new downloads, migration, custom-path recovery, complete runtime inventory, prerequisite failures and launch gating |
| Bundle preparation | Passed offline verification | Both pinned archives, checksum document, matching source/helper and preserved notices |
| Whitespace review | Passed | `git diff --check` |

These checks ran on Linux with PowerShell 7.7.1 and Python 3. They use synthetic fixtures and substitute the Windows, installer, download and launch boundaries. They do not execute Tequila, a vendor installer, aria2 or the game.

## Completed Windows validation

The [Windows validation run](https://github.com/PyroOurson/GTA-VI/actions/runs/51952998123) passed on 26 December 2026. Its [Windows job](https://github.com/PyroOurson/GTA-VI/actions/runs/51952998123/job/160629016007) checked out the prepared source commit **`304942ac969add88f156e401a8df5f087e6b4853`** and ran on Microsoft Windows Server 2025, GitHub image `windows-2025-vs2026`.

| Suite | Windows PowerShell 5.1 | PowerShell 7 |
| --- | ---: | ---: |
| Setup and prerequisites | 95 passed | 95 passed |
| Download and resume | 70 passed | 70 passed |
| Automatic start and migration | 31 passed | 31 passed |
| Total per shell | 196 passed | 196 passed |

The Python repository suite also passed all **12 checks**, giving **404 check executions** in total. This count includes the same PowerShell fixtures under two different shells. There were no failed or skipped checks in this Windows run. The download fixtures include the native Windows allocated-size API against a synthetic file.

Two additional steps performed actual official dependency downloads. The reviewed helper prepared D3D12 Agility 1.620.2, NVIDIA DLSS 310.9.16, NVIDIA Streamline 2.14.16 and SDL3 3.4.20 in an isolated temporary directory, validating pinned hashes and applicable Microsoft/NVIDIA publisher signatures. The pinned Microsoft Visual C++ x64 installer also passed its size, SHA-256 and valid Microsoft Authenticode signature checks. Neither a downloaded DLL nor the installer EXE was executed.

The run was triggered at `1a6653461345a68a57fcdcf343baa0c0c719d2c3`; its preparation job added the verified archives and emitted the tested commit above. A later merge and this documentation-only validation record retain the tested implementation. These results are Windows Server CI evidence, not a completed installation on every Windows 10/11 desktop.

## Package and source verification

The Tequila portable archive is 54,476,025 bytes. Its SHA-256 matches both GitHub's release asset metadata and the published checksum document: `aff51d8bab8cb6787d451f948cfe1688badac92b69701e8508a6015f3e381844`. ZIP CRC checks passed for all 502 entries. No unsafe paths, case-insensitive duplicates, symlinks or encrypted entries were found in the reviewed archive.

The matching source archive contains 2,797 files at commit `2dc2158901de419991d1d2c8ff8d1de4b51bab73`. Of these, 2,793 match the Git blob bytes exactly. Four CMD files match after CRLF-to-LF normalization. The archive itself is unchanged. Its license, attribution and runtime helper match the portable package. See [upstream provenance](UPSTREAM.md) and [the machine-readable record](../third_party/tequila-provenance.json).

Static PE inspection confirmed that `tequila.exe` and `tequila-launcher.exe` are AMD64 PE32+ programs. Neither has an Authenticode certificate table. The Classic engine imports `MSVCP140.dll`, `VCRUNTIME140.dll` and `VCRUNTIME140_1.dll`; those files are not bundled. The setup therefore prepares the official Microsoft x64 Visual C++ Redistributable when the registered version is insufficient.

The Microsoft installer is pinned to version 14.52.37029.0, 18,863,624 bytes, SHA-256 `9c02c9ed120f671b900e6b9471d890e3b2414117a7e53f4ae2e855466fa2b7c9`. Its bytes match the exact Microsoft-hosted package and [Microsoft's WinGet manifest](https://github.com/microsoft/winget-pkgs/blob/master/manifests/m/Microsoft/VCRedist/2015%2B/x64/14.52.37029.0/Microsoft.VCRedist.2015%2B.x64.installer.yaml). Setup additionally requires a valid Microsoft Authenticode signature before installation.

The reviewed upstream helper is invoked with the explicit component list `D3D12,DLSS,Streamline,SDL3`. The Classic setup does not select the optional Native renderer or additional component paths. Its complete runtime presence check covers nine DLLs, including all six selected Streamline DLLs. A missing component triggers preparation; an incomplete result blocks configuration saving and launch.

The supplied input fingerprints remain in [the input manifest](../config/game-inputs.json). The descriptor identifies 108 files totaling 223,880,932,870 bytes. It was inspected without contacting torrent peers. The supplied game executable was not executed. Downloader provenance remains in [DOWNLOADER.md](DOWNLOADER.md).

## Migration and interruption coverage

Fixtures check that Tequila uses its own installation, settings, pending-transfer record and data/cache paths. Legacy game/display preferences can be read without reusing the Vodka installation directory or changing its records. A custom download drive and input paths are saved before the Microsoft prerequisite, so an installer failure or restart request does not lose those choices.

Installer fixtures exercise newer installed versions, an altered package, an invalid signature, user cancellation/error, restart-required exit 3010 and exit zero without the required runtime registration. These are inert boundary tests, not observations of every Windows installer configuration.

## Run the tests

From a source checkout:

```powershell
python .\tests\test_repository.py
powershell.exe -NoLogo -NoProfile -File .\tests\Run-Tests.ps1
powershell.exe -NoLogo -NoProfile -File .\tests\Test-Download.ps1
powershell.exe -NoLogo -NoProfile -File .\tests\Test-Start.ps1
```

Repeat the three PowerShell commands with `pwsh` for PowerShell 7. On the maintainer branch, `python scripts/Prepare-Bundle.py --verify-only` checks the local pinned bundle without network or writes.

## Practical limits

No complete 223.88 GB transfer, real Microsoft installer execution, game launch or gameplay session has been performed for this package in the preparation environment. Passing setup tests does not establish that the supplied game build is authentic, malware-free or playable.

The hardware preflight checks Windows version, native x64 architecture and an NVIDIA RTX adapter reported by Windows. It does not measure AVX2 support, usable VRAM, free RAM, driver feature support or frame rate. Windows PowerShell policy may block the scripts before setup begins. The CMD preserves that policy.

Tequila's [v0.7.0 release notes](https://github.com/recompdev/tequila/releases/tag/v0.7.0) say that build was not tested on RTX 50 or low-memory cards. This package has not been gameplay-tested on an RTX 5080. A real end-to-end report must identify Windows, driver, CPU, GPU, memory, game build, settings and the observed launch/gameplay result.
