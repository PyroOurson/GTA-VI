# Third-party notices

This repository combines original setup tooling with an unchanged upstream VODKA source archive and its prebuilt Windows release. The root MIT license applies only to the original toolkit code, tests and documentation. It does not apply to the upstream source and license under `third_party/`, the upstream files under `bundled/`, or components downloaded during setup.

| Project or publisher | Role | Authoritative source |
| --- | --- | --- |
| VODKA / skuza-oss | Included compatibility runtime, launcher and matching source, v0.8.1; upstream workspace declares GPL-3.0-or-later | [Complete source ZIP](third_party/vodka-v0.8.1-source.zip), [included license](third_party/VODKA-LICENSE.txt), [pinned release](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1) |
| Microsoft | Direct3D runtime and, when needed by the GUI, WebView2 | [DirectX developer resources](https://devblogs.microsoft.com/directx/), [WebView2](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) |
| NVIDIA | DLSS and Streamline components selected by upstream | [NVIDIA developer](https://developer.nvidia.com/), [Streamline](https://github.com/NVIDIA-RTX/Streamline) |
| SDL | Controller and platform support components selected by upstream | [SDL](https://www.libsdl.org/) |

The source snapshot is from commit `da4549a766325faecbd58d7c0b830b1614d2b44b`. Its original files and notices are preserved. The bundled Windows ZIP is the unchanged official release asset and retains its internal `LICENSE` and `licenses/` files. See [UPSTREAM.md](docs/UPSTREAM.md) for exact provenance and package hashes.

Anyone receiving this repository also receives all 1,399 source files, build files and notices inside `third_party/vodka-v0.8.1-source.zip`. Extract that archive for inspection or source development. Keep the source available alongside any redistribution of the binary package. Do not publish a binary-only copy while removing access to the matching source and notices. The upstream build uses separately obtained toolchains and registry dependencies; the source snapshot is not a fully offline build environment or an independently reproduced binary.

The exact extra runtime dependencies and their versions are determined by the verified upstream release and its runtime helper. Those additional downloads are not bundled here. Refer to the notices and license files distributed with each installed component. This table is an attribution aid, not a replacement for those terms.

GTA VI and related product names belong to their respective rights holders. No game content or official publisher artwork is included. This project is not affiliated with or endorsed by Rockstar Games, Take-Two, Microsoft, NVIDIA, SDL or VODKA's maintainers.

