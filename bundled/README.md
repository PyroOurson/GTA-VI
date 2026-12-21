# Included VODKA portable runtime

`vodka-win64-v0.8.1.zip` is the unchanged upstream VODKA v0.8.1 Windows portable
archive. `vodka-v0.8.1-SHA256SUMS.txt` is the unchanged checksum file from the
same release. Only their local filenames have been made version-specific.

Run the setup companion from the repository root. It verifies the bundled
archive before installing it into a separate runtime folder. Keep the ZIP
intact, including its licenses, shader files and helper scripts.

The complete matching upstream source is included as
[`third_party/vodka-v0.8.1-source.zip`](../third_party/vodka-v0.8.1-source.zip).
See [provenance and licensing](../docs/UPSTREAM.md) for the exact source commit,
hashes, credits and redistribution notes. The original toolkit uses MIT;
VODKA retains its GPL-3.0-or-later license and third-party notices.

A compatible game folder and the required vendor runtimes are prerequisites.
Automatic start prepares the game folder from the full package's inputs and
handles supported runtime downloads. Advanced commands can use an existing
complete game folder.
