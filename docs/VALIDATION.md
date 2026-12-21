# Validation record

**Review date:** 21 December 2026  
**Scope:** the original GTA VI Windows Setup toolkit, its bundled VODKA release, and the matching source snapshot.

The offline checks below passed. They verify specific setup-tool behaviours and repository boundaries. They do **not** establish that a game copy is authentic, malware-free, complete or playable.

## Results

| Check | Result | What it establishes |
| --- | --- | --- |
| PowerShell regression suite | **76 passed, 0 failed** | Syntax, checksums, download-origin rules, offline bundle installation, archive handling, path checks, launch arguments, dry-run behaviour and failure cleanup worked for the fixtures tested. |
| Python repository checks | **10 passed, 0 failed** | The source package contains the expected documentation, licensing and pinned bundle, a matching upstream source tree, and no prohibited security-weakening operations in the original setup scripts. |
| Vendored VODKA source | **1,399 files verified** | Every file matches the upstream Git blob at commit `da4549a766325faecbd58d7c0b830b1614d2b44b`. No tracked files, submodules or LFS content are missing. |
| Pinned VODKA archive inspection | **198 entries accepted** | The actual archive fits the toolkit's extraction policy and expected flat directory layout. No archive program was executed. |
| Windows PowerShell 5.1 regression suite | **76 passed, 0 failed** | The original setup and synthetic fixture checks passed on a GitHub-hosted Windows Server 2025 runner. |
| PowerShell 7 on Windows regression suite | **76 passed, 0 failed** | The same original setup and synthetic fixture checks passed under PowerShell 7 on the Windows runner. |
| Python checks on Windows | **10 passed, 0 failed** | The uploaded repository, both pinned archives, notices and documentation passed the packaging checks on Windows. |
| Windows installation and gameplay | **Not performed** | No claim of a successful game launch, frame rate or end-to-end compatibility is made. |

## How the offline tests were run

### Published Windows validation

[GitHub Actions run 50787844955](https://github.com/PyroOurson/GTA-VI/actions/runs/50787844955) completed successfully on 21 December 2026. It tested commit `d13132f1e6db983c950489ad0ea66596a0854c2e` on **Windows Server 2025, build 10.0.26100**. All 10 Python checks passed, followed by 76 PowerShell checks under Windows PowerShell 5.1 and another 76 under PowerShell 7. Subsequent documentation updates do not change the tested implementation.

The first Windows packaging run identified Git newline conversion in the separately supplied upstream GPL text. The repository now marks the upstream license and checksum document as byte-preserved, alongside its binary archives. The successful run above includes that fix.

These are source and fixture tests. They do not execute VODKA, install its additional runtimes, open its GUI, or run a game. Windows 10/11 interactive installation and gameplay remain separate, unverified steps.

### Local Linux validation

The local test environment was Debian Linux with **PowerShell 7.7.1** and Python 3. The Microsoft PowerShell runtime came from its [official release](https://github.com/PowerShell/PowerShell/releases/tag/v7.7.1). Its archive size and SHA-256 were checked against the release metadata and published checksum file before it was extracted.

The repository's regression suite does not require Pester or other test packages. From the repository directory:

```powershell
pwsh -NoLogo -NoProfile -File .\tests\Run-Tests.ps1
python .\tests\test_repository.py
```

On Windows, the same PowerShell suite can also be run with Windows PowerShell:

```powershell
powershell.exe -NoLogo -NoProfile -File .\tests\Run-Tests.ps1
```

These commands respect the machine's existing script-execution policy. They do not change it.

## What the PowerShell suite covers

- Every original `.ps1` and `.psm1` file parses successfully.
- Correct file bytes pass SHA-256 comparison. Changed bytes, a missing file and malformed expected hashes do not.
- Bundled installation uses the exact local ZIP and checksum file without networking. Synthetic tests cover corrupted or partial bundles, wrong sizes, changed installed files and the official-download fallback when both bundle files are absent.
- Approved HTTPS origins are accepted. HTTP, lookalike hosts, credentials in URLs, unexpected ports, fragments and local-file URLs are rejected.
- A release manifest with an unexpected origin, malformed hash or excessive archive size is rejected before networking.
- Normal archive paths are accepted. Traversal, absolute paths, UNC paths, alternate data streams, Windows device names, invalid characters and ambiguous trailing characters are rejected.
- ZIP extraction rejects case-colliding entries and symbolic links, prevents writing outside the destination, and preserves an existing destination rather than overwriting it.
- A basic game-file fixture is checked without executing it. Missing files and game directories inside the source repository are rejected.
- Paths containing spaces, brackets and `&` remain one process argument. Unsupported display and console options are rejected.
- The eight non-menu dry-run actions do not create their proposed installation/state directories or change launch environment variables.
- Failures before a program starts restore both the original working directory and process environment, including variables that were originally absent.

All game-file fixtures are deliberately tiny synthetic test files in temporary directories. The executable fixture contains only a basic 64-byte `MZ` header. Its acceptance is an intentional demonstration of the check's limited scope: **a basic presence/header check is not publisher authentication or malware detection**.

## Pinned upstream archive checked

| Property | Observed value |
| --- | --- |
| Upstream | `skuza-oss/vodka` |
| Release | `v0.8.1` |
| Archive | `vodka-win64.zip` |
| Compressed size | 24,866,132 bytes |
| SHA-256 | `e12bd35aa927ef22825e6ae130b85f83de66baf06bf6e869c755f0d3662de040` |
| ZIP entries | 198 |
| Total declared uncompressed size | 64,492,319 bytes |
| Program execution during inspection | None |

The archive was checked against the digest in [the pinned upstream release](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1). Its entries passed the toolkit's archive-validation helper. The expected `vodka.exe`, `vodka-launcher.exe` and `scripts/get-runtimes.ps1` paths were present at the expected locations.

This confirms consistency with the pinned release and compatibility with the extraction rules. It does not independently certify the upstream author's software as safe.

## What remains unverified

This review did not run the network installation action on Windows, execute VODKA's dependency installer, start VODKA, load a game, scan the full game directory with antivirus, or measure performance on an RTX 5080 or Ryzen 9 9950X3D2.

Windows permissions, script policy, vendor installers, drivers, graphics features, runtime behaviour and game compatibility still require a real Windows validation run. The workflow and local tests are designed to check the original setup tool without requiring game files. They do not replace that end-to-end check.

## Revalidation after changes

Rerun both suites when changing setup code, the release manifest or packaging. If the upstream version or hash changes, inspect the new archive and update this record with the new evidence. Keep gameplay results separate from source-tool tests and include hardware, drivers, game version and settings if gameplay is later tested.
