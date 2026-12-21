# Working on GTA VI Setup

This repository contains an independent Windows setup companion, an unchanged pinned VODKA Windows release archive and its complete matching upstream source archive. It does not contain the game. Read `README.md`, `docs/AI_GUIDE.md`, `docs/UPSTREAM.md`, `config/upstream.json` and the relevant implementation before changing behavior.

## Scope

- Maintain original setup code, documentation, tests and the pinned release manifest.
- Keep game files, local configuration, installed runtimes, saves and caches outside Git. The only prebuilt runtime permitted in the repository is the explicitly reviewed, pinned archive under `bundled/` with its matching source and notices.
- Use the documented upstream command-line interfaces. Do not copy GPL implementation code into MIT files.
- Treat `third_party/vodka-v0.8.1-source.zip` as a complete upstream snapshot under its own licenses. Extract it outside the deliverable repository when source work is needed. Do not edit it casually, remove attribution or apply the root MIT license to it. A source update must remain tied to the corresponding binary version. The upstream GPL is also available at `third_party/VODKA-LICENSE.txt`.
- Do not add game downloads, torrents, magnets, keys, license workarounds or protection-bypass functionality.
- Do not claim that file presence, an MZ header or a matching hash proves that a game is authentic, safe or playable.

## User operations

- Prefer `Check` and `-DryRun` while investigating a setup problem.
- `Install` verifies and extracts the bundled archive and checksum document, using pinned downloads only when both bundled files are absent. A partial or altered bundle must fail. `Runtimes` executes the verified upstream dependency helper. `Setup` combines installation, runtimes and configuration. None of these actions should start the game.
- `Launch` is the explicit game-execution action. `Launcher` opens the upstream interface.
- Keep execution policy, antivirus, firewall and system security settings unchanged.
- Keep `Start-GTA-VI.cmd` as a readable, policy-respecting entry to the same menu, not a second installer with different behavior.
- Do not request blanket administrator access or add unrequested registry, page-file or GPU-scheduling changes.
- Never execute a game binary, a runtime installer or a downloaded dependency merely to inspect it.
- Preserve the original game folder, other runtime versions and all saves. Do not overwrite or remove unrelated paths.

## Configuration and diagnostics

Default local state is `%LOCALAPPDATA%\GTA-VI-Setup`. The user's settings belong in `settings.json`, outside the repository. Default runtime installations are versioned beneath `versions`.

Diagnostics should remain local, concise and redacted. Do not upload logs, game files, environment variables, credentials or personal paths automatically. Review any diagnostic output before asking the user to share it.

## Downloads and updates

Keep HTTPS, allowed-host checks, pinned archive verification, safe extraction and package verification before process launch. If a check fails, stop with a useful error. Never “repair” a mismatch by accepting the downloaded value as the expected hash.

A version update requires review of the new upstream release and its published metadata, a manifest update, the matching bundled archive and source, preserved license/build files, meaningful tests and a changelog entry. Document exact provenance in `docs/UPSTREAM.md`. Never treat a mismatch in a present bundled archive as permission to bypass or replace the expected fingerprint. An upstream GUI update can invalidate the existing pinned installation; explain this rather than weakening verification.

## Implementation style

- Write readable PowerShell compatible with the project's declared Windows baseline.
- Keep parameter validation and path handling separate from process execution.
- Pass arguments directly. Do not construct executable command strings with `Invoke-Expression`.
- Treat paths, archive entry names, download metadata and error text as data.
- Restore temporary environment changes and working directories after a launch attempt.
- Keep dry-run behavior free of network, writes and process launches.
- Use tests to resolve concrete risks such as path escape, checksum mismatch or unintended side effects. Avoid tests that merely repeat the implementation.

## Validation and reporting

Check the actual test files and CI workflow for the current commands. Use synthetic fixtures, never proprietary game files. Report which tests ran, on which operating system, and what remains untested. A parser check on Linux is not a completed Windows install or a successful game launch.

Keep Markdown links relative within the repository. Update user and AI documentation when an action, parameter, path or safety boundary changes. Use plain language, no exaggerated performance promises and no claims of affiliation with the game's publisher.

