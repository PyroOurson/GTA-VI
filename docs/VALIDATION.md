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

## Windows validation

Windows verification for this release is pending. The maintainer preparation workflow tests the prepared source commit under Windows PowerShell 5.1 and PowerShell 7, including the native Windows allocated-size API against a synthetic file. It also verifies the selected official runtime downloads and the Microsoft Visual C++ installer's signature without executing the engine, game or vendor EXE installer.

A completed run, its exact tested commit and observed results must be recorded here before publication. A passing run for the preserved Vodka release is not evidence for this Tequila release.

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
