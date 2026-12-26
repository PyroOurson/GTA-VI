# Security policy

## What this project verifies

The toolkit verifies the pinned release archive, checksum document and selected packaged files before execution. It validates archive extraction paths and stores local configuration separately. The matching upstream source is included for review. Tequila is pinned to v0.7.1; its upstream executables are unsigned, so their fingerprints identify reviewed release bytes rather than a publisher-signed executable. Selected vendor DLLs and installers retain their separate hash and publisher-signature checks.

The game-folder check covers the expected file layout and executable header. The [validation record](docs/VALIDATION.md) lists the checks performed and the environments tested.

## Report a security issue

If GitHub's private vulnerability reporting is enabled for this repository, use **Security → Report a vulnerability**. If that option is unavailable, open a minimal issue asking the maintainer for a private reporting channel. Do not include exploit details, private data or sensitive logs in that initial public issue.

Provide a clear description of the affected toolkit version, expected behavior, observed behavior and a minimal reproduction using synthetic files where possible. Do not send proprietary game binaries, passwords or tokens.

Include the relevant upstream version when reporting a component issue so that it can be directed to the appropriate maintainer.

## Problems that should stop execution

- A release fingerprint does not match the pinned manifest.
- A ZIP entry attempts to leave the installation directory.
- A download is redirected to an unexpected source.
- A packaged executable or helper no longer matches the verified archive.
- Antivirus reports a detection.
- A proposed fix asks to disable protection, add broad exclusions or run an opaque downloaded command.

Do not suppress the error simply to continue. Preserve the message and investigate the source, version or local modification.

## Local data

The toolkit does not upload game files or diagnostic reports. `Doctor` prints limited information locally. Review anything you choose to share, including logs created by upstream software, because those may include personal directory names or other details.

Normal setup does not require changing antivirus, firewall or PowerShell execution-policy settings. The toolkit does not automatically elevate itself or tune system registry settings.


## Current launch scope

The automatic path selects Tequila Classic with mods disabled. It uses an explicit runtime component selection and separate data/cache roots. Do not switch to optional unlockers or unsigned component paths to resolve a setup error.

The Microsoft Visual C++ redistributable can require its ordinary UAC approval and a Windows restart. This does not authorize blanket elevation of the toolkit or changes to system security settings.
