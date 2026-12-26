# Licensing explained

## Original toolkit: MIT

The original setup scripts, tests and documentation use the [MIT License](../LICENSE), with `Copyright (c) 2026 PyroOurson`. MIT permits use, modification and distribution of the covered work subject to preserving its notice and permission text, and includes warranty/liability disclaimers. Read the license for its complete terms.

Applying MIT to work you have the right to license does not require purchasing a license. Include the license text and correct copyright notice. See [GitHub's MIT guidance](https://choosealicense.com/licenses/mit/) and [repository licensing documentation](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository).

## Component scope

| Material | Applicable terms |
| --- | --- |
| Original toolkit scripts, tests and guides | Repository MIT license |
| Tequila source and prebuilt Windows package | GPL-3.0-or-later and preserved component notices |
| aria2 downloaded from upstream | GPL-2.0-or-later and its component notices |
| Microsoft Visual C++, Direct3D and WebView2 | Microsoft's respective component terms |
| NVIDIA DLSS and Streamline | Their published component terms |
| SDL3 | Its license and accompanying notices |
| Game executable, data, artwork, music and other assets | Applicable proprietary rights and user terms |
| Product names and logos | Their respective trademark rights |

The root license covers the original toolkit. It does not relicense other software or game content bundled with or obtained through it.

## Tequila binary and matching source

The [tagged Tequila README](https://github.com/recompdev/tequila/blob/v0.7.1/README.md) declares **GPL-3.0-or-later**. The [included GPL text](../third_party/TEQUILA-LICENSE.txt), original license and upstream attribution are preserved. Its implementation remains in the separate source and binary archives, rather than being copied into the original MIT helper code.

The Windows binary is paired with `third_party/tequila-v0.7.1-source.zip`, containing the matching source snapshot, build files and lockfiles. [UPSTREAM.md](UPSTREAM.md) records its exact commit and fingerprints. Extract the source archive for inspection or source development. Building still requires the upstream toolchain and dependencies.

The matching source is supplied beside the binary at no additional charge. Preserve the source-access information and all applicable notices when redistributing the package. [GNU GPL v3, section 6](https://www.gnu.org/licenses/gpl-3.0.html#section6) explains corresponding-source requirements for object-code distribution. Changes to GPL code must be documented and distributed under the applicable license conditions.

Tequila's [ATTRIBUTION.md](https://github.com/recompdev/tequila/blob/v0.7.1/ATTRIBUTION.md) credits VODKA, larp-more-better and the other upstream projects and contributors. Preserve that complete attribution when redistributing its archives.

## Supplied inputs and downloaded data

The named full release includes the executable and torrent descriptor supplied by the project owner. `config/game-inputs.json` identifies their exact sizes and fingerprints. The 223.88 GB payload is downloaded into the user's managed game folder; these inputs and the payload are outside the source Git tree.

The toolkit's MIT license grants no license to the game executable, downloaded content or other proprietary assets. Their existing rights and user terms continue to apply.

## Components downloaded during setup

aria2 is obtained directly from its pinned upstream release. Its full package and notices are preserved in the local tool installation. See [DOWNLOADER.md](DOWNLOADER.md) for package and source references.

The selected Microsoft, NVIDIA and SDL components retain their publisher licenses and accompanying files. Installing a vendor component does not convert it into MIT- or GPL-licensed software. Preserve those notices in local installations and any permitted redistributions.

## Maintainer responsibilities

Record the source, exact version, license and distribution terms before adding a component. Keep the original toolkit and third-party licensing scope explicit. Preserve matching source and required notices with binary releases, including the archived [v0.3.0 Vodka package](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0).
