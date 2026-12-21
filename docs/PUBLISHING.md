# Publish the complete setup package

This page is for the repository owner. Users can follow [INSTALLATION.md](INSTALLATION.md).

## Repository and release identity

| Item | Current value |
| --- | --- |
| Repository | `PyroOurson/GTA-VI` |
| Display title | GTA VI |
| About description | `Windows GTA-VI Porting` |
| Release title | GTA VI Windows Setup |
| Main downloadable asset | `GTA_VI_Windows_Setup.zip` |

Keep the About description exactly as shown. Present the release as a complete standalone setup package with its contents, requirements and startup instructions.

## Source repository and full package

The source repository contains the toolkit, documentation, tests, pinned manifests, bundled VODKA release and its matching source archive. The supplied executable and torrent descriptor are release-packaging inputs and stay outside Git.

The full release asset includes those supplied inputs in addition to the source package. The 223.88 GB data payload is downloaded when Start runs; it is not stored inside the release ZIP. aria2 is fetched automatically from its pinned official release rather than redistributed in this package. See [DOWNLOADER.md](DOWNLOADER.md) for its provenance.

## Prepare the release asset

Create a clean staging copy of the reviewed project. Keep the directory structure intact and include:

| Path | Required content |
| --- | --- |
| `START-HERE.txt` | A short, standalone guide for users opening the extracted ZIP |
| `Start-GTA-VI.cmd` and `GTA-VI.ps1` | Automatic Start entry point and advanced CLI |
| `scripts/` and `config/` | Setup, download handling and pinned manifests |
| `inputs/game_scarlett_master.exe` | The supplied executable matching `config/game-inputs.json` |
| `inputs/game-data.torrent` | The supplied torrent matching the same manifest |
| `bundled/` | The exact VODKA Windows ZIP and published checksum document |
| `third_party/` | The complete VODKA source ZIP, GPL text and provenance |
| `docs/`, `tests/` and `.github/` | Current guides, validation and repository maintenance files |
| Root license and notice files | The original toolkit's MIT license and separate material notices |

Check input sizes and fingerprints against the manifest before adding them to staging. Preserve the supplied files and upstream archives byte-for-byte. Keep completed game downloads, partial-transfer state, local settings, saves, caches, logs and `.git` out of the release asset.

Package the staging folder as `GTA_VI_Windows_Setup.zip`. Extraction must leave `Start-GTA-VI.cmd` beside `inputs`, `bundled`, `config` and `scripts`, so its relative paths work without editing.

## Validate the package

Run the applicable tests listed in the current workflow and [validation record](VALIDATION.md), including download-helper and Start behavior. Record the environment and actual results. Use dry-run and synthetic fixtures for checks that should not transfer the game or execute its code.

Check the release ZIP's file list and extraction layout. Confirm that the supplied inputs, all current scripts, VODKA's binary package, matching source and required notices are present. Record the final archive size and SHA-256 value.

The GitHub workflow runs manually. Link only to a real passing run for the relevant tested code, and keep the validation scope explicit.

## Publish and check the download

Publish the source changes to `PyroOurson/GTA-VI` and create the current release from the reviewed source commit so GitHub's generated source archives match the code. Attach the complete ZIP, title the release `GTA VI Windows Setup`, and make its contents, the 223.88 GB download, double-click startup and automatic preparation/launch flow clear. The user-facing links follow the latest release rather than a fixed tag.

The main download link is:

[GTA_VI_Windows_Setup.zip](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip)

Confirm that the published asset matches the intended filename, size and checksum. Verify the README's download link and the visible release instructions. GitHub's automatic source archives are development downloads and do not replace the complete asset containing `inputs/`.

## Preserve attribution and source access

Keep the original toolkit's MIT license and the separate licenses and notices associated with the other materials. Preserve the complete matching VODKA source archive alongside its binary release in the downloadable package. The source remains available to recipients at no additional charge. Refer to [LICENSING.md](LICENSING.md), [UPSTREAM.md](UPSTREAM.md) and [AGENTS.md](../AGENTS.md) for the detailed scope and maintenance requirements.
