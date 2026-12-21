# Windows setup package

Download `GTA_VI_Windows_Setup.zip` from the [current release](https://github.com/PyroOurson/GTA-VI/releases/latest), extract it to a drive with enough space, and run `Start-GTA-VI.cmd`.

The automatic workflow checks the included input files, prepares a small portable downloader, downloads and verifies the game data, prepares VODKA and its required runtimes, saves the selected paths and launches. Run the CMD again to resume an interrupted download or use the saved installation.

The data download is **223,880,932,870 bytes**, approximately **223.88 GB**. Its progress display includes speed and estimated remaining time. Available peers determine the actual transfer rate. The [installation guide](docs/INSTALLATION.md) includes download-time estimates and storage details.

## Package contents

- Original Windows setup and launch tools.
- Pinned VODKA Windows runtime and its complete matching source archive.
- The two owner-supplied input files recorded in `config/game-inputs.json`.
- User and AI documentation, component notices and offline regression tests.

The source repository provides the original tools and VODKA archives. The full release ZIP also carries the owner-supplied inputs. aria2 and additional vendor runtimes are obtained automatically during setup.

See [Validation](docs/VALIDATION.md) for completed checks and [Licensing](docs/LICENSING.md) for component terms.
