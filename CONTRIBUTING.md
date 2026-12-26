# Contributing

Useful contributions make setup easier to understand, improve error messages, strengthen package handling or document a reproducible compatibility issue. Keep the project focused on the documented download, setup and launch workflow.

## Before changing code

Read `AGENTS.md` and `docs/AI_GUIDE.md`, then inspect the relevant implementation and tests. Explain the concrete problem and the resulting behavior you intend to change.

Do not commit game files, incidental runtime downloads, torrents, personal configuration, caches or logs. The reviewed archive and checksum document in `bundled/` are an explicit exception, paired with the complete matching source ZIP and notices under `third_party/`. Do not copy GPL implementation code into the project's MIT files. Keep optional tools and their licenses distinct.

Treat the bundled source ZIP as an unchanged upstream snapshot. Extract it outside this repository for source work. Submit upstream code fixes to the appropriate upstream project or document any deliberate fork clearly. Update the pinned source and binary together, record exact provenance, and preserve all license/build files. Do not activate the archived upstream workflows as this repository's automatic CI.

## Development approach

Keep changes small enough to review. Use direct process arguments, validated paths and synthetic test fixtures. Preserve download verification and safe extraction. Avoid new dependencies unless they solve a concrete problem and their terms are understood.

Use the test commands in the current workflow and validation documentation. Add meaningful tests when changing path safety, archive extraction, download verification, state handling or process-launch behavior. Do not use a proprietary game binary as a test fixture.

Tests must not download the game, launch it, change system security settings or upload diagnostics. Real Windows checks should be explicitly documented as such, with the environment and outcome recorded.

## Updating documentation

When changing an action or parameter, update `README.md`, `docs/INSTALLATION.md`, `docs/AI_GUIDE.md` and any affected troubleshooting guidance. Explain both the happy path and a useful error path. Keep source links current.

Do not claim a frame rate, malware-free result, successful installation or game compatibility without direct evidence. Label unperformed checks as unverified.

## Pull requests

Describe the problem, the change, the resulting behavior and the validation performed. Include any remaining limitations. Review your diff for proprietary files, credentials and personal paths before publishing it.

For a potential security issue, follow `SECURITY.md` rather than posting sensitive details in a public issue.


## Tequila and legacy compatibility

Use the selected Classic CLI and explicit official component list. Keep Tequila runtime state separate from Vodka. Changes to migration must preserve legacy records and game saves, and must not reuse an old runtime path for a different engine. Preserve the archived v0.3.0 release and use permanent versioned links for its assets.
