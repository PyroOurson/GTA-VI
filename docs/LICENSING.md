# Licensing explained

## What the MIT license covers here

The original setup scripts, tests and documentation written for this repository are provided under the [MIT License](../LICENSE), with the copyright notice `Copyright (c) 2026 PyroOurson`.

MIT is a permissive software license. It allows others to use, modify and distribute the covered work, including commercially, subject to preserving the copyright and permission notice. It also includes a warranty and liability disclaimer. Read the actual license for its complete terms.

To apply MIT to work you have the right to license, include the license text and the appropriate copyright notice. No purchase or application is required. GitHub's [MIT license guidance](https://choosealicense.com/licenses/mit/) and [repository licensing documentation](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository) explain the process.

## License scope

| Material | Applicable source of rights and terms |
| --- | --- |
| Original scripts and documentation in this repository | This repository's MIT license |
| Included VODKA code in `third_party/vodka-v0.8.1-source.zip` and the release under `bundled/` | VODKA's GPL-3.0-or-later declaration and preserved component notices |
| aria2 client downloaded directly during setup | GPL-2.0-or-later and its preserved component notices |
| Microsoft, NVIDIA, SDL and other runtime components | Their respective publisher licenses |
| GTA VI executable, data, artwork, music and other assets | The relevant proprietary rights and user terms |
| Project and product names and logos | Their respective trademark rights |

Each component retains its applicable license. Redistribution must preserve the rights and notices associated with that component.

## The included VODKA snapshot and release

VODKA declares `GPL-3.0-or-later` in its upstream workspace and includes the [GNU GPL text](../third_party/VODKA-LICENSE.txt). This repository preserves that license and the other notices shipped by upstream. Its full implementation is kept in `third_party/vodka-v0.8.1-source.zip`, separate from this project's original MIT helper code. The helper installs the prebuilt package to a separate local directory and invokes its documented interfaces.

The bundled Windows release is paired with the complete same-tag source ZIP, including the upstream build files and dependency lockfile. [UPSTREAM.md](UPSTREAM.md) records the exact commit and hashes. Extracting the source ZIP produces all 1,399 files from that Git commit, including all required source files. The original upstream license and component notices remain inside the archive, with an additional readable GPL copy beside it. Compiling requires the upstream build toolchains and registry dependencies.

The GPL's source and notice requirements apply when distributing its binaries. The complete source archive is supplied in the same repository download at no additional charge. Keep that matching source, its license files and its source-access information available with a redistributed package, including GitHub releases. Document changes to GPL code and follow the license conditions for the chosen distribution method.

Retain the notices supplied with optional components installed by upstream helpers and follow their terms.

## Packaged inputs and game data

The full Windows release includes the game executable and torrent descriptor supplied by the project owner. `config/game-inputs.json` records their sizes and fingerprints. The approximately 223.88 GB data payload is downloaded separately into the user's managed game folder. The source repository keeps these game inputs outside Git.

The MIT license applies to the original setup code and documentation. It grants no license to the game executable, downloaded data or other proprietary game content. Those materials retain their applicable rights and user terms.

## Automatically downloaded client

Setup retrieves aria2 directly from its upstream release and preserves the complete package, license and component notices in the local installation. Its client binary is not redistributed inside this project's source or release archive. See [DOWNLOADER.md](DOWNLOADER.md) for the exact package and matching source references.

## Product names

“GTA VI” describes the toolkit's intended setup context. Product names and logos retain their respective trademark rights. Preserve the project scope and author attribution when modifying or redistributing the toolkit.

## Maintainer checklist for a new component

Before adding third-party material, record its source, exact version, license and redistribution terms. Determine whether it will be included in the repository or installed separately. Preserve the required notices with every committed file or release asset.

