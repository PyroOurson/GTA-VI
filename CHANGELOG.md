# Changelog

## 0.2.1 (2026-12-21)

- Refined the README, repository presentation and setup menu wording.
- Consolidated setup requirements and explained the executable-plus-data-download workflow.
- Kept the VODKA version, included archives, verification and launch behavior unchanged.

This update changes presentation and documentation. The existing Windows validation record applies to the setup commands and checks.

## 0.2.0 (2026-12-21)

- Included the unchanged VODKA v0.8.1 Windows archive and published checksum document.
- Included all 1,399 files of the matching upstream source snapshot as `third_party/vodka-v0.8.1-source.zip`, from commit `da4549a766325faecbd58d7c0b830b1614d2b44b`, preserving GPL and component notices. The GPL text is also available directly beside the archive.
- Made installation prefer the verified local bundle, with the same pinned official downloads used only when both bundled files are absent.
- Added `Start-GTA-VI.cmd` as a policy-respecting double-click entry to the existing menu.
- Updated user and AI guides for the included source, license scopes and first-setup runtime downloads.
- Preserved exact upstream license and checksum bytes across Windows Git checkouts.
- Passed 10 repository checks and 76 setup checks under each of Windows PowerShell 5.1 and PowerShell 7; see the linked validation record.

The initial setup still requires user-supplied game data and internet access for missing runtime dependencies. End-to-end game installation and gameplay remain untested.

## 0.1.0 (2026-12-21)

Initial setup-toolkit source package.

- Added explicit actions for installation, runtime preparation, configuration, checking, launch, the upstream launcher and diagnostics.
- Pinned the upstream VODKA package to v0.8.1 with recorded release metadata.
- Added separate local configuration and versioned runtime installation paths.
- Added user documentation, troubleshooting guidance and instructions for AI assistants.
- Applied MIT to the original toolkit code and documentation, with separate third-party notices.

This entry records the toolkit's intended first version. It does not assert that a GitHub release was published or that the game was launched successfully. Refer to the actual validation record for completed checks.

