# Included VODKA portable runtime

`vodka-win64-v0.8.1.zip` is the unchanged official VODKA v0.8.1 Windows portable
archive. `vodka-v0.8.1-SHA256SUMS.txt` is the unchanged checksum file from the
same release. Only their local filenames have been made version-specific.

Run the setup companion from the repository root. It verifies the bundled
archive before installing it into a separate runtime folder. Keep the ZIP
intact, including its licenses, shader files and helper scripts.

The complete matching upstream source is included as
[`third_party/vodka-v0.8.1-source.zip`](../third_party/vodka-v0.8.1-source.zip).
See [provenance and licensing](../docs/UPSTREAM.md) for the exact source commit,
hashes, credits and redistribution notes. The original toolkit's MIT license
does not replace VODKA's GPL-3.0-or-later license or its third-party notices.

This archive does not contain the game. A compatible game folder and required
vendor runtimes remain separate requirements; the setup workflow handles the
runtime downloads where supported.
