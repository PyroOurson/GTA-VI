# Validation record

**Review date:** 21 December 2026  
**Scope:** original Windows setup code, automatic download orchestration, packaging and pinned component provenance.

## Current checks

| Suite | Observed local result | Scope |
| --- | --- | --- |
| Repository checks | 12 passed | Source/package inventory, component pins, supplied-input manifest, license text, relative links and original script checks |
| Original setup suite | 76 passed | Package verification, installation, arguments, dry runs and error cleanup with synthetic fixtures |
| Download suite | 69 passed; 1 Windows-only check skipped locally | Torrent parsing, safe paths, managed workspace ownership, resume, retained metadata, disk accounting, completion checks and failure handling |
| Automatic start suite | 21 passed | Saved-game and fresh-download orchestration, custom workspace recovery, input checks, dependency failures, settings persistence and launch gating |

The local environment is Linux with PowerShell 7.7.1 and Python 3. All data transfers and native game/runtime launches in these tests are replaced with synthetic boundaries. The Windows-only disk-allocation API check passed on the Windows runner described below.

### Windows validation

[GitHub Actions run 50798064590](https://github.com/PyroOurson/GTA-VI/actions/runs/50798064590) completed successfully on 21 December 2026. It tested commit `928fec6f74898e02e06c83f74fdb1aa891beb074` on **Windows Server 2025**.

| Windows checks | Windows PowerShell 5.1 | PowerShell 7 |
| --- | ---: | ---: |
| Original setup suite | 76 passed | 76 passed |
| Download suite | 70 passed; 0 skipped | 70 passed; 0 skipped |
| Automatic start suite | 21 passed | 21 passed |

The 12 Python repository checks also passed. The native Windows allocation API was exercised on a synthetic file in both shells. This is 167 PowerShell checks per shell, plus the repository checks. The implementation in this package matches that tested snapshot; this record adds the resulting evidence.

## How to run the tests

From a source checkout, run:

```powershell
python .\tests\test_repository.py
powershell.exe -NoLogo -NoProfile -File .\tests\Run-Tests.ps1
powershell.exe -NoLogo -NoProfile -File .\tests\Test-Download.ps1
powershell.exe -NoLogo -NoProfile -File .\tests\Test-Start.ps1
```

Repeat the three PowerShell commands with `pwsh` to check PowerShell 7. These suites do not obtain the game data, execute the downloader or start the game.

## Download and start coverage

The download tests cover malformed and oversized metadata, invalid integers and UTF-8, v1 piece-table consistency, traversal and Windows path collisions, reparse points, unrelated existing data, ownership mismatches, logical versus physical storage accounting, failed transfers, unfinished control files and missing output files. A retained metadata snapshot can resume only its matching owned workspace. Estimates use decimal Mbps and clearly separate transfer time from later work.

The start tests cover existing complete folders, fresh synthetic downloads, missing or changed inputs, inventory mismatch, downloader corruption, transfer failure, missing runtimes, dependency failure, configuration-save failure and protected executable copies. Pending download paths survive interruption. A completed explicitly selected game folder can be used without download inputs. Later stages are reached only after their prerequisites succeed.

## Component and input verification

- VODKA Windows archive: pinned release v0.8.1, 24,866,132 bytes, SHA-256 `e12bd35aa927ef22825e6ae130b85f83de66baf06bf6e869c755f0d3662de040`.
- VODKA source: all 1,399 source files matched the upstream Git tree at `da4549a766325faecbd58d7c0b830b1614d2b44b`; the source archive and license remain unchanged. See [UPSTREAM.md](UPSTREAM.md).
- aria2: the official Windows package hash matches Microsoft's WinGet manifest; archive and executable sizes and hashes are pinned. See [DOWNLOADER.md](DOWNLOADER.md).
- Supplied torrent: inspected locally without contacting peers; v1 multi-file metadata describes 108 files totaling 223,880,932,870 bytes. Required data paths are present in its inventory, with no executable in that inventory.
- Supplied executable: 120,181,760 bytes with the fingerprint recorded in `config/game-inputs.json`. The file was not run.

## Runtime validation still required

The 223.88 GB transfer, real vendor runtime installation, game launch and gameplay performance have not been exercised here. Automated checks use synthetic data and test the setup software's behavior. They do not establish that the game build is compatible, authentic or malware-free.

A real Windows end-to-end run must record the Windows build, driver, CPU, GPU, game build, selected settings, transfer result and launch result. Windows script policy can block scripts before this workflow starts; the CMD preserves that policy and points users to the specific troubleshooting section.
