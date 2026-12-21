# Security policy

## What this project verifies

The toolkit checks the bundled archive and checksum document, or the pinned fallback downloads, and selected packaged files before execution. It validates archive extraction paths and keeps local configuration outside the repository. The matching upstream source is included for transparency and distribution. These checks are integrity controls, not a malware certification, a reproduced-build attestation or a guarantee of upstream trustworthiness.

The game-folder check is intentionally limited. It does not establish that a game executable or its assets are genuine, unmodified, safe or supported. Keep your normal security protections enabled and review software before executing it.

## Report a security issue

If GitHub's private vulnerability reporting is enabled for this repository, use **Security → Report a vulnerability**. If that option is unavailable, open a minimal issue asking the maintainer for a private reporting channel. Do not include exploit details, private data or sensitive logs in that initial public issue.

Provide a clear description of the affected toolkit version, expected behavior, observed behavior and a minimal reproduction using synthetic files where possible. Do not send proprietary game binaries, passwords or tokens.

No response-time commitment is implied. This is an independent project; its maintainers cannot guarantee the security or support status of upstream components.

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

