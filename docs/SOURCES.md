# Sources and pinned download provenance

Checked on **21 December 2026**. Source links explain the tools and requirements. They do not authenticate a user's game files or constitute a malware-free guarantee.

## VODKA

| Item | Source |
| --- | --- |
| Upstream project and usage | [skuza-oss/vodka](https://github.com/skuza-oss/vodka) |
| Selected stable release | [v0.8.1](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1) |
| Release metadata | [GitHub release API](https://api.github.com/repos/skuza-oss/vodka/releases/tags/v0.8.1) |
| Published checksums | [SHA256SUMS.txt](https://github.com/skuza-oss/vodka/releases/download/v0.8.1/SHA256SUMS.txt) |
| Matching source | [Source at v0.8.1](https://github.com/skuza-oss/vodka/tree/v0.8.1) |
| Complete included source | [`third_party/vodka-v0.8.1-source.zip`](../third_party/vodka-v0.8.1-source.zip), commit `da4549a766325faecbd58d7c0b830b1614d2b44b` |
| Upstream license | [GPL-3.0 license](https://github.com/skuza-oss/vodka/blob/v0.8.1/LICENSE) |
| Runtime dependency helper | [get-runtimes.ps1](https://github.com/skuza-oss/vodka/blob/v0.8.1/scripts/get-runtimes.ps1) |

This toolkit's `config/upstream.json` pins one specific release rather than silently changing to whatever an endpoint calls latest. The following values were read from that release's API metadata and the checksum document. The checksum document itself was downloaded and its fingerprint was checked during preparation.

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `vodka-win64.zip` | 24,866,132 | `e12bd35aa927ef22825e6ae130b85f83de66baf06bf6e869c755f0d3662de040` |
| `SHA256SUMS.txt` | 259 | `9aee42c2a1f862de07b6c796761e850d5247b16f71fa7cc0e33287a7dbd765e3` |

The exact Windows archive is included as `bundled/vodka-win64-v0.8.1.zip`, alongside the published checksum document. Its complete matching source ZIP is included as `third_party/vodka-v0.8.1-source.zip`. See [UPSTREAM.md](UPSTREAM.md) for the source inventory, archive provenance and build limitations. A checksum pin detects different bytes. It does not establish independent trust in the software author, prove the software is harmless, or validate any separately obtained game data.

## Hardware and platform

- [VODKA's current requirements](https://github.com/skuza-oss/vodka#requirements) specify Windows 10/11 x64, an AVX2-capable CPU, and supported Direct3D 12 hardware. Check upstream when assessing a new GPU or driver.
- [NVIDIA GeForce RTX 5080 specifications](https://www.nvidia.com/en-us/geforce/graphics-cards/50-series/rtx-5080/) list 16 GB GDDR7 and the supported graphics features.
- [AMD Ryzen 9 9950X3D2 Dual Edition specifications](https://www.amd.com/en/products/processors/desktops/ryzen/9000-series/amd-ryzen-9-9950x3d2-dual-edition.html) list AVX2 support.
- [Microsoft's Start-MpScan documentation](https://learn.microsoft.com/powershell/module/defender/start-mpscan) explains local Defender scans. This toolkit is not an antivirus product.

## Licensing and hosting

- [MIT license and application instructions](https://choosealicense.com/licenses/mit/).
- [GitHub's guide to licensing a repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository).
- [GitHub file size limits](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github).
- [GitHub repository creation](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository).

The MIT license in this repository applies to the original setup tooling and documentation. See [LICENSING.md](LICENSING.md) and [NOTICE.md](../NOTICE.md) for the separate status of upstream software and game content.

## Validation tooling

The manual GitHub Actions workflow pins `actions/checkout` v4.2.2 to commit `11bd71901bbe5b1630ceea73d27597364c9af683`, checked against [the official tag](https://api.github.com/repos/actions/checkout/git/ref/tags/v4.2.2). It runs source and fixture tests. It does not download or run a game.
