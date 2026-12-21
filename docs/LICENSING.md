# Licensing explained

## What the MIT license covers here

The original setup scripts, tests and documentation written for this repository are provided under the [MIT License](../LICENSE), with the copyright notice `Copyright (c) 2026 PyroOurson`.

MIT is a permissive software license. It allows others to use, modify and distribute the covered work, including commercially, subject to preserving the copyright and permission notice. It also includes a warranty and liability disclaimer. Read the actual license for its complete terms.

You do not buy an MIT license, apply to MIT or obtain a certificate. To apply it to work you have the right to license, include the license text and the appropriate copyright notice. GitHub's [MIT license guidance](https://choosealicense.com/licenses/mit/) and [repository licensing documentation](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository) explain the usual process.

## What the MIT license does not cover

| Material | Applicable source of rights and terms |
| --- | --- |
| Original scripts and documentation in this repository | This repository's MIT license |
| Included VODKA code in `third_party/vodka-v0.8.1-source.zip` and the release under `bundled/` | VODKA's GPL-3.0-or-later declaration and preserved component notices |
| Microsoft, NVIDIA, SDL and other runtime components | Their respective publisher licenses |
| GTA VI executable, data, artwork, music and other assets | The relevant proprietary rights and user terms |
| Project and product names and logos | Their respective trademark rights |

Including a license file does not give a project rights to material it does not own. A private repository is not a substitute for redistribution permission. Public availability of a file elsewhere does not establish that it can be relicensed.

## The included VODKA snapshot and release

VODKA declares `GPL-3.0-or-later` in its upstream workspace and includes the [GNU GPL text](../third_party/VODKA-LICENSE.txt). This repository preserves that license and the other notices shipped by upstream. Its full implementation is kept in `third_party/vodka-v0.8.1-source.zip`, separate from this project's original MIT helper code. The helper installs the prebuilt package to a separate local directory and invokes its documented interfaces.

The bundled Windows release is paired with the complete same-tag source ZIP, including the upstream build files and dependency lockfile. [UPSTREAM.md](UPSTREAM.md) records the exact commit and hashes. Extracting the source ZIP produces all 1,399 files from that Git commit, with no submodule or Git LFS content omitted. The original upstream license and component notices remain inside the archive, with an additional readable GPL copy beside it. Build toolchains and registry dependencies still need to be obtained when compiling; no independently reproduced build is claimed.

The GPL's source and notice requirements still apply when conveying its binaries. The complete source archive is supplied in the same repository download at no additional charge. Keep that matching source and its notices available with a redistributed package, including when creating a GitHub release. Do not remove the source ZIP, its license files, or the source-access information from a binary distribution. If you modify the GPL code, document the changes and preserve the applicable license obligations. Check the actual license for the conditions that apply to your particular distribution method; this packaging guide is not a substitute for it.

The same principle applies to optional components installed by upstream helpers. Retain the notices supplied with those components and follow their terms. A checksum identifies bytes; it grants no redistribution rights.

## Game files are user-supplied

This repository does not host the game executable, game archives, torrents, magnets, product keys or proprietary console SDK binaries. It accepts a complete local game folder that the user is entitled to use. Open-source compatibility code and its prebuilt release do not supply the game's content or ownership rights.

The project provides no legal assurance about a specific game copy or a particular jurisdiction. It also provides no instructions for extracting protected content or bypassing licensing or cryptographic protections.

## Naming and presentation

“GTA VI” is used descriptively so that users understand the intended setup context. This project is unofficial and is not endorsed by the game's publisher or the maintainers of the third-party tools it uses.

Do not add official-looking publisher branding or describe the toolkit as an authorized PC port. Keep the project's scope and attribution visible when modifying or redistributing it.

## Maintainer checklist for a new component

Before adding third-party material, identify its source, exact version and license. Determine whether the repository will contain the material or only invoke a separately obtained program. Preserve required notices and establish the right to redistribute anything that will be committed or attached to a release.

When uncertain about a distribution decision, obtain appropriate legal advice. The technical ability to upload a file is different from permission to distribute it.

