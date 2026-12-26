# Publish the complete setup package

This guide is for maintainers. Users should follow [INSTALLATION.md](INSTALLATION.md).

## Release identity

| Item | Value |
| --- | --- |
| Repository | `PyroOurson/GTA-VI` |
| About description | `Windows GTA-VI Porting` |
| Toolkit release | v0.4.0 |
| Release title | GTA VI Windows Setup \| Tequila |
| Runtime | Tequila v0.7.1, Classic |
| Main asset | `GTA_VI_Windows_Setup.zip` |
| Companion checksum | `GTA_VI_Windows_Setup_SHA256SUMS.txt` |
| Preserved release | v0.3.0, Vodka |

Keep the About description unchanged. The release presentation should explain the current package, requirements, startup steps and validation scope. Do not add a previous-version change log to the public release body.

## Prepare the package

Create a clean staging copy of the reviewed source commit. Include:

| Path | Required content |
| --- | --- |
| `START-HERE.txt` | Short standalone instructions |
| `Start-GTA-VI.cmd`, `GTA-VI.ps1` | Automatic Start entry and advanced CLI |
| `scripts/`, `config/` | Setup/download helpers and reviewed manifests |
| `inputs/game_scarlett_master.exe` | Owner-supplied executable matching its manifest |
| `inputs/game-data.torrent` | Owner-supplied torrent matching its manifest |
| `bundled/` | Pinned Tequila Windows ZIP and checksum document |
| `third_party/` | Matching Tequila source, GPL and attribution/provenance materials |
| `docs/`, `tests/`, `.github/` | Current documentation and repository validation files |
| Root license and notice files | Original toolkit MIT terms and component notices |

The source repository excludes the two release-only game inputs. The named full release ZIP adds them during staging. It does not contain the 223.88 GB data payload or an installed aria2 client. Additional selected dependencies are prepared during setup.

Check the input sizes and fingerprints before staging. Preserve upstream archives and the supplied input pair byte-for-byte. Exclude `.git`, completed game downloads, partial transfer state, settings, saves, caches, logs and inspection artifacts.

Package the staging root as `GTA_VI_Windows_Setup.zip`. Extraction should leave a `GTA-VI` directory containing the CMD beside `inputs`, `bundled`, `config` and `scripts`. Relative paths must work without edits.

## Prepare upstream files on the feature branch

The maintainer helper `scripts/Prepare-Bundle.py` obtains the exact pinned upstream archives and matching source from their primary URLs and verifies them before adding them to the branch. `.github/workflows/prepare-tequila.yml` provides the bounded preparation path on the `tequila-windows` feature branch.

When using that workflow, upload the reviewed small source files first and enable its trigger last. Inspect the resulting source commit and bundle contents before publishing. Its preparation sequence is intended to run Windows PowerShell 5.1 and PowerShell 7 fixture checks against the resulting commit and verify selected official runtime DLL downloads, hashes and signatures. It must not execute the game, the Tequila engine or vendor EXE installers as part of those checks.

The ordinary `.github/workflows/validate.yml` remains a manual, read-only validation workflow. These workflow descriptions are maintainer instructions, not claims that a particular run has completed. Record actual run links and outcomes in the validation record only after checking them.

## Validate before publishing

Run the affected checks listed in the workflow and [VALIDATION.md](VALIDATION.md). Use synthetic fixtures for automatic tests. Record the real operating system and shell. Do not describe helper tests as a full Windows installation or gameplay test.

Check archive integrity, file inventory and extraction layout. Verify every source file and supplied input included in staging. Confirm the binary/source pairing and preserved notices. Record the final ZIP size and SHA-256, then write the companion checksum file using the exact asset filename.

Link a passing CI run only after it exists and confirms the intended code commit. A later documentation-only commit should be described accurately rather than silently presented as the tested code head.

## Publish the new release

Publish the reviewed source commit and create **v0.4.0** from it. Attach the complete ZIP and companion checksum. Use [RELEASE.md](../RELEASE.md) for the release presentation, after checking that its claims match the completed validation.

The latest-user download link is:

[GTA_VI_Windows_Setup.zip](https://github.com/PyroOurson/GTA-VI/releases/latest/download/GTA_VI_Windows_Setup.zip)

Confirm that GitHub reports the intended filenames, sizes and asset digests. Verify the visible release instructions, current README and downloadable layout.

## Preserve the Vodka release

**Keep v0.3.0, its tag, source commit and both existing assets.** Its archived download link must be permanent:

[Original Vodka package](https://github.com/PyroOurson/GTA-VI/releases/download/v0.3.0/GTA_VI_Windows_Setup.zip)

If its release body currently links through `releases/latest/download`, correct that link to the exact v0.3.0 asset before marking Tequila latest. Otherwise the archived page's main link would lead to the new package. Do not replace the old asset's bytes or retarget its tag.

## Source and attribution

Preserve the original toolkit MIT license and Tequila's complete matching source, GPL and upstream component notices. Recipients must retain source access at no extra charge alongside the corresponding binary distribution. See [LICENSING.md](LICENSING.md), [UPSTREAM.md](UPSTREAM.md) and [AGENTS.md](../AGENTS.md).
