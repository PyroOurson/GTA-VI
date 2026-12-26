# Third-party notices

This repository combines original setup tooling with Tequila's unchanged source archive and prebuilt Windows release. The root MIT license covers the original toolkit code, tests and documentation. Other components retain their own licenses and notices.

| Project or publisher | Role | Source and notices |
| --- | --- | --- |
| Tequila / recompdev and contributors | Included v0.7.1 compatibility runtime, GUI and matching source; GPL-3.0-or-later | [Source ZIP](third_party/tequila-v0.7.1-source.zip), [GPL](third_party/TEQUILA-LICENSE.txt), [release](https://github.com/recompdev/tequila/releases/tag/v0.7.1), [attribution](https://github.com/recompdev/tequila/blob/v0.7.1/ATTRIBUTION.md) |
| VODKA and other Tequila upstream projects | Code and fixes credited by Tequila | Tequila's preserved `ATTRIBUTION.md` and component notices |
| aria2 | Automatically downloaded portable BitTorrent client; GPL-2.0-or-later | [Downloader provenance](docs/DOWNLOADER.md), [upstream source](https://github.com/aria2/aria2/tree/release-1.37.0) |
| Microsoft | Visual C++ runtime, Direct3D runtime, and optional GUI's WebView2 | Applicable installer/package terms, [DirectX resources](https://devblogs.microsoft.com/directx/), [WebView2](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) |
| NVIDIA | Selected DLSS and Streamline components | [DLSS source/distribution](https://github.com/NVIDIA/DLSS), [Streamline](https://github.com/NVIDIA-RTX/Streamline), accompanying terms |
| SDL | Controller and platform support | [SDL](https://www.libsdl.org/), accompanying license |

The Tequila snapshot is from commit `2dc2158901de419991d1d2c8ff8d1de4b51bab73`. Its source files, build files, lockfiles, attribution and licenses remain in the source archive. The Windows archive retains its internal `LICENSE`, `ATTRIBUTION.md` and `licenses/` files. [UPSTREAM.md](docs/UPSTREAM.md) records exact fingerprints and import details.

Keep the matching source available with the binary package at no additional charge. Extract it into a separate work folder for inspection or source development. Building requires the upstream toolchains and registry dependencies.

The setup uses an explicit subset of the upstream dependency helper's components. Downloads retain their publishers' notices. The untouched upstream archive can contain optional components that the standard CMD workflow does not enable.

GTA VI and related product names belong to their respective rights holders. The full release contains the two owner-supplied input files identified by `config/game-inputs.json`; the large data payload is downloaded separately. The original toolkit's MIT license does not grant rights to proprietary game material.

The [v0.3.0 Vodka release](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) is preserved separately with its original runtime, source and notices.
