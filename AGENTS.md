# Working on GTA VI Setup

This repository contains the Windows setup toolkit, the pinned Tequila Windows release and its complete matching source archive. Read `README.md`, `docs/AI_GUIDE.md`, `docs/UPSTREAM.md`, `config/upstream.json`, `config/vcredist.json` and the relevant implementation before changing behavior.

## Scope

- Maintain original setup code, documentation, tests and the pinned release manifest.
- Keep game data, local configuration, installed runtimes, saves and caches outside Git. The full release archive includes only the two owner-supplied input files pinned in `config/game-inputs.json`; they are packaged from release staging, not committed as source. The repository's prebuilt runtime is the pinned Tequila archive under `bundled/`, with matching source and notices.
- Use the documented upstream command-line interfaces. Do not copy GPL implementation code into MIT files.
- Treat `third_party/tequila-v0.7.1-source.zip` as a complete upstream snapshot under its own licenses. Extract it outside the deliverable repository when source work is needed. Do not edit it casually, remove attribution or apply the root MIT license to it. A source update must remain tied to the corresponding binary version. The upstream GPL is also available at `third_party/TEQUILA-LICENSE.txt`.
- The automatic workflow may download the data described by the exact owner-supplied torrent. Verify its recorded fingerprint and paths before use. Do not add other game sources, magnets, keys, license workarounds or protection-bypass functionality.
- Do not claim that file presence, an MZ header or a matching hash proves that a game is authentic, safe or playable.

## User operations

- Prefer `Check` and `-DryRun` while investigating a setup problem.
- `Install` verifies and extracts the bundled archive and checksum document, using pinned downloads only when both bundled files are absent. A partial or altered bundle must fail. `Runtimes` prepares the reviewed Microsoft Visual C++ x64 runtime and executes the verified upstream dependency helper with the explicit components D3D12, DLSS, Streamline and SDL3. Never substitute the helper's broader default selection. `Setup` combines installation, runtimes and configuration. None of these actions should start the game.
- `Launch` is the explicit game-execution action. `Launcher` opens the upstream interface.
- `Start` is the authorized combined download, setup and launch action used by `Start-GTA-VI.cmd`. It verifies the packaged inputs, resumes only a managed download workspace, prepares dependencies, saves configuration and launches. Any failed stage must prevent later stages. Subsequent starts can use a complete saved game folder.
- Keep execution policy, antivirus, firewall and system security settings unchanged.
- Keep `Start-GTA-VI.cmd` as a readable, policy-respecting entry to `Start`. The advanced menu remains available through `GTA-VI.ps1 -Action Menu`.
- Do not request blanket administrator access or add unrequested registry, page-file or GPU-scheduling changes.
- Never execute a game binary, a runtime installer or a downloaded dependency merely to inspect it.
- Preserve the original game folder, other runtime versions and all saves. Do not overwrite or remove unrelated paths.

## Configuration and diagnostics

Default local state is `%LOCALAPPDATA%\GTA-VI-Setup`. Tequila preferences belong in `tequila-settings.json`; pending transfer paths belong in `tequila-pending-download.json`. Its default runtime is under `versions\tequila\v0.7.1`, with explicit data and cache roots under `tequila\data` and `tequila\cache`. Keep all personal state outside the repository.

Preserve legacy Vodka installations, `settings.json`, pending records and saves. Legacy configuration may supply a game path and display preferences when current Tequila state is absent; it must never select the old runtime folder as a Tequila installation. Preserve release v0.3.0 and its assets. Archived download links must use that exact tag.

Normal launches set `LARP_ENGINE=classic` and `LARP_NO_MODS=1`. Use the reviewed Classic CLI and explicit vendor runtime selection. Optional Native renderer, unlockers and unsigned component paths are outside this setup contract. Microsoft redistributable setup may require its normal UAC approval or a restart; report the actual result and do not call it a completed game launch.

Diagnostics should remain local, concise and redacted. Do not upload logs, game files, environment variables, credentials or personal paths automatically. Review any diagnostic output before asking the user to share it.

## Downloads and updates

Keep HTTPS, allowed-host checks, pinned archive verification, safe extraction and package verification before process launch. If a check fails, stop with a useful error. Never “repair” a mismatch by accepting the downloaded value as the expected hash.

A component update requires review of the upstream release and published metadata, a manifest update, matching source where distributed, preserved notices and meaningful tests. Document exact Tequila provenance in `docs/UPSTREAM.md` and downloader provenance in `docs/DOWNLOADER.md`. Keep the public release presentation focused on the current package. Never accept a mismatched archive by changing its expected fingerprint.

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

