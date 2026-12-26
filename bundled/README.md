# Included Tequila portable runtime

`tequila-win64-v0.7.1.zip` is the unchanged upstream Tequila v0.7.1 Windows archive. `tequila-v0.7.1-SHA256SUMS.txt` is the published checksum document from that release. Only the local filenames have been made version-specific.

Run `Start-GTA-VI.cmd` from the extracted package root. The toolkit verifies the archive and checksum document before installation into a separate runtime directory. Keep the archive intact, including its licenses, shader files, helper scripts and optional components. The toolkit's normal launch path selects **Classic mode** explicitly.

The complete matching source is [`third_party/tequila-v0.7.1-source.zip`](../third_party/tequila-v0.7.1-source.zip). [Provenance](../docs/UPSTREAM.md) records the commit, fingerprints and source-access details. Original wrapper files use MIT; Tequila retains GPL-3.0-or-later and its component notices.

Tequila v0.7.1 targets Windows 10/11 x64 and NVIDIA RTX. AMD Radeon and Intel Arc are unsupported. Additional selected runtime dependencies are prepared during setup. Use the full named release package for the supplied inputs or point Start to an existing complete game folder.
