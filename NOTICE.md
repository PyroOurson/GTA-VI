# Third-party notices

This repository combines original setup tooling with an unchanged upstream VODKA source archive and its prebuilt Windows release. The root MIT license covers the original toolkit code, tests and documentation. VODKA and the components downloaded during setup retain their respective licenses and notices.

| Project or publisher | Role | Authoritative source |
| --- | --- | --- |
| VODKA / skuza-oss | Included compatibility runtime, launcher and matching source, v0.8.1; upstream workspace declares GPL-3.0-or-later | [Complete source ZIP](third_party/vodka-v0.8.1-source.zip), [included license](third_party/VODKA-LICENSE.txt), [pinned release](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1) |
| aria2 | Portable BitTorrent client downloaded automatically from upstream; GPL-2.0-or-later and component notices | [Downloader provenance](docs/DOWNLOADER.md), [source and license](https://github.com/aria2/aria2/tree/release-1.37.0) |
| Microsoft | Direct3D runtime and, when needed by the GUI, WebView2 | [DirectX developer resources](https://devblogs.microsoft.com/directx/), [WebView2](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) |
| NVIDIA | DLSS and Streamline components selected by upstream | [NVIDIA developer](https://developer.nvidia.com/), [Streamline](https://github.com/NVIDIA-RTX/Streamline) |
| SDL | Controller and platform support components selected by upstream | [SDL](https://www.libsdl.org/) |

The source snapshot is from commit `da4549a766325faecbd58d7c0b830b1614d2b44b`. Its original files and notices are preserved. The bundled Windows ZIP is the unchanged upstream release asset and retains its internal `LICENSE` and `licenses/` files. See [UPSTREAM.md](docs/UPSTREAM.md) for exact provenance and package hashes.

The repository includes all 1,399 upstream source files, build files and notices inside `third_party/vodka-v0.8.1-source.zip`. Extract that archive for inspection or source development. Keep the matching source and notices available alongside any redistribution of the binary package. Compiling the source requires the upstream toolchains and registry dependencies.

The verified upstream release and its runtime helper determine the additional runtime dependencies and versions. Setup downloads those components separately. Their accompanying notices and license files contain the applicable terms.

GTA VI and related product names belong to their respective rights holders. The full release package contains the two input files supplied by the project owner, identified in `config/game-inputs.json`. The large game-data payload is downloaded separately. These inputs and game data retain their applicable proprietary rights; the original toolkit's MIT license does not license them.

