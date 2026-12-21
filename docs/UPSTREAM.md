# VODKA source and binary provenance

This repository includes the complete, unmodified source of **VODKA v0.8.1**
as [`third_party/vodka-v0.8.1-source.zip`](../third_party/vodka-v0.8.1-source.zip),
together with that release's official portable Windows archive in
[`bundled`](../bundled/). The source is an ordinary ZIP, so every file can be
extracted and inspected without Git or special software.

VODKA is by skuza and the contributors credited in its
[README](https://github.com/skuza-oss/vodka/blob/da4549a766325faecbd58d7c0b830b1614d2b44b/README.md#license-and-credits). Its Rust workspace
declares **GPL-3.0-or-later**. Its [GNU GPL](../third_party/VODKA-LICENSE.txt) and
embedded third-party notices are preserved. The MIT license for this
repository's original setup companion does not replace those licenses.

## Exact version

| Item | Value |
| --- | --- |
| Upstream repository | <https://github.com/skuza-oss/vodka> |
| Release | [v0.8.1](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1) |
| Source commit | `da4549a766325faecbd58d7c0b830b1614d2b44b` |
| Annotated tag object | `39e83c87ce9a87733ee623c30b7454a2bbcf629a` |
| Local source archive | `third_party/vodka-v0.8.1-source.zip` |
| Source archive size | 22,702,956 bytes |
| Directory inside the archive | `vodka-da4549a766325faecbd58d7c0b830b1614d2b44b/` |
| Tracked source files | 1,399 |
| Source file bytes | 89,406,764 |
| Git submodules / Git LFS pointers | None at this commit |
| Snapshot checked | 21 December 2026 |

The ZIP is an unchanged copy of the [archive of the exact commit](https://codeload.github.com/skuza-oss/vodka/zip/da4549a766325faecbd58d7c0b830b1614d2b44b).
Every extracted file was checked against the corresponding Git blob in the
complete upstream Git tree. All 1,399 matched. The source tree has no omitted
tracked files, submodules or Git LFS objects. Git history and a nested `.git`
directory are not included.

The included source archive is 22,702,956 bytes with SHA-256
`f4f2f90d33c7e2c303ed93ba57c99c3183fd51464a750913fdf106cfb69d112f`.
This identifies the archive retrieved for this import. The file-by-file Git
comparison identifies its contents independently of ZIP packaging details.
Machine-readable provenance is in
[`third_party/vodka-provenance.json`](../third_party/vodka-provenance.json).

To inspect or build the source, extract `third_party/vodka-v0.8.1-source.zip`
to a separate work folder. Open its `vodka-da4549a766325faecbd58d7c0b830b1614d2b44b`
directory. All original source paths, license notices, build files and lockfiles
are preserved there. The repository keeps this source in a single archive to
make the GitHub upload and download straightforward; it does not omit source
files or replace them with a link.

## Included portable release

| Local file | Upstream name | Size |
| --- | --- | ---: |
| `bundled/vodka-win64-v0.8.1.zip` | `vodka-win64.zip` | 24,866,132 bytes |
| `bundled/vodka-v0.8.1-SHA256SUMS.txt` | `SHA256SUMS.txt` | 259 bytes |

The portable archive's SHA-256 is
`e12bd35aa927ef22825e6ae130b85f83de66baf06bf6e869c755f0d3662de040`.
The checksum file's SHA-256 is
`9aee42c2a1f862de07b6c796761e850d5247b16f71fa7cc0e33287a7dbd765e3`.
Both files are byte-for-byte copies of the official release assets. Their local
names include the version to make updates explicit. The original checksum file
still uses the original upstream asset names.

The archive contains the upstream runner, GUI launcher, replacement shaders,
helper scripts and notices. Its `LICENSE` and `licenses/` directory remain
inside the archive and are retained when installed. The source archive beside
it contains the matching tag's runtime, launcher, replacement-shader sources,
build scripts and dependency lockfiles, available on the same terms and at no
additional charge. Keep these together when redistributing this bundle. See
[GPL version 3, section 6](https://www.gnu.org/licenses/gpl-3.0.html#section6)
and the upstream [license and credits](https://github.com/skuza-oss/vodka/blob/da4549a766325faecbd58d7c0b830b1614d2b44b/README.md#license-and-credits).

The binary was supplied by upstream. We did not build it ourselves or reproduce
its build, and a matching checksum is not a malware scan or proof of successful
gameplay. No upstream program, game executable or runtime installer was run
while preparing this import.

## What remains external

The source ZIP and portable ZIP are a compatibility layer, not the game.
The upstream README states that they contain no original game files, game
code, game assets, saves, caches or proprietary SDK binaries. A complete,
compatible game folder must be supplied by the user.

Microsoft and GPU-vendor runtime components are separate downloads, installed
by the upstream dependency helper or launcher under their own terms. This
repository does not turn those components into MIT- or GPL-licensed software.
An appropriate Windows installation and graphics driver remain prerequisites.

The archived source is complete as an upstream checkout, but it is not an
offline build environment. Building it also requires a Rust toolchain,
Visual Studio C++ build tools and Windows SDK, DirectX Shader Compiler, and
the dependencies referenced by its manifests and lockfiles. The launcher
additionally requires Node.js 24, pnpm 11 and WebView2. Creating the Windows
installer requires NSIS. Follow the upstream
[build instructions](https://github.com/skuza-oss/vodka/blob/da4549a766325faecbd58d7c0b830b1614d2b44b/README.md#build-from-source), also included in the archive's `README.md`.

## Maintenance

Treat `third_party/vodka-v0.8.1-source.zip` as an intact upstream snapshot. Keep
wrapper changes in this repository's own files. An upstream update must replace
both the source archive and matching portable archive, preserve notices, record the exact new
commit and hashes, and update the setup manifest. Do not change hashes to make
an unexplained download mismatch pass.

The `.github` directory inside the source ZIP is part of upstream's source and
does not activate workflows in this repository. The snapshot's `AGENTS.md`, `CLAUDE.md` and `.agents/`
files document upstream development; the setup companion's instructions live
at this repository's root.
