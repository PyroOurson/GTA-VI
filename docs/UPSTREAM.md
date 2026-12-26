# Tequila source and binary provenance

This package includes **Tequila v0.7.1** as the unchanged portable Windows release and the matching source archive. The original setup toolkit remains separate from the upstream GPL code.

## Exact version

| Item | Value |
| --- | --- |
| Upstream | [recompdev/tequila](https://github.com/recompdev/tequila) |
| Selected release | [v0.7.1](https://github.com/recompdev/tequila/releases/tag/v0.7.1) |
| Published | 26 December 2026, 05:30:32 UTC |
| Source commit | `2dc2158901de419991d1d2c8ff8d1de4b51bab73` |
| Source archive | `third_party/tequila-v0.7.1-source.zip` |
| Source archive bytes | 28,090,806 |
| Extracted root | `tequila-2dc2158901de419991d1d2c8ff8d1de4b51bab73/` |
| Source files in archive | 2,797 |
| Uncompressed file bytes | 124,027,641 |
| License | GPL-3.0-or-later, with preserved component notices |
| Metadata checked | 26 December 2026 |

The source ZIP comes from [the exact commit archive](https://codeload.github.com/recompdev/tequila/zip/2dc2158901de419991d1d2c8ff8d1de4b51bab73). It includes the runtime, launcher, shaders, build files, lockfiles and upstream attribution. Git history and a nested `.git` directory are not included. Machine-readable import details are in [`third_party/tequila-provenance.json`](../third_party/tequila-provenance.json).

Source archive SHA-256:

```text
716e3aa7e0a4519702d5992947d3d37b3ff6db4a25ab8032cb27626ac1112f68
```

This records the retrieved archive's bytes. The import compared all 2,797 source files with the tagged Git tree: 2,793 matched their Git blobs byte-for-byte; four Windows CMD files matched after normalizing CRLF to LF. The source archive itself is unchanged. No other content differences were found. The [validation record](VALIDATION.md) records the checks and their scope.

## Portable release assets

| Local file | Original upstream name | Bytes |
| --- | --- | ---: |
| `bundled/tequila-win64-v0.7.1.zip` | `tequila-win64.zip` | 54,476,025 |
| `bundled/tequila-v0.7.1-SHA256SUMS.txt` | `SHA256SUMS.txt` | 85 |

Portable ZIP SHA-256:

```text
aff51d8bab8cb6787d451f948cfe1688badac92b69701e8508a6015f3e381844
```

Published checksum document SHA-256:

```text
5ab4fbfb5120b150d4dfa531fa7a58de645d302bfc427f602af9d8963f5586d0
```

These values were checked against the [release API metadata](https://api.github.com/repos/recompdev/tequila/releases/tags/v0.7.1) and downloaded files. Local filenames include the version; the contents remain unchanged. The checksum document retains its original upstream asset name.

The portable archive includes `tequila.exe`, `tequila-launcher.exe`, replacement shaders, helper scripts, notices and optional Native components. The toolkit uses the **Classic command-line path** and explicitly sets `LARP_ENGINE=classic`. Keeping the upstream package intact preserves its fingerprints, notices and corresponding source relationship; it does not enable every optional feature.

## Selected command and dependencies

The wrapper invokes the tagged [CLI interface](https://github.com/recompdev/tequila/blob/v0.7.1/apps/larp/src/main.rs) with the selected game executable, execution flag and console profile. It sets explicit data/cache locations and disables mods for its normal launch path.

The [upstream dependency helper](https://github.com/recompdev/tequila/blob/v0.7.1/scripts/get-runtimes.ps1) is invoked with the explicit components **D3D12, DLSS, Streamline and SDL3**. Its broader default component selection is not the toolkit's selection. These downloaded components keep their own licenses. The helper checks recorded hashes and applicable publisher signatures.

Static import inspection identified Microsoft Visual C++ runtime dependencies in the Windows binaries. The toolkit prepares the reviewed official x64 redistributable when required. Its installer may require normal UAC approval or a restart. See [Microsoft's supported redistributable documentation](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) and [`config/vcredist.json`](../config/vcredist.json).

The optional graphical interface uses WebView2. The Classic command-line path does not require the GUI to be running. Windows updates and a suitable graphics driver remain prerequisites.

## Platform and validation

The [tagged README](https://github.com/recompdev/tequila/blob/v0.7.1/README.md) advertises Windows 10/11 x64 and NVIDIA RTX hardware. AMD Radeon and Intel Arc are unsupported by this version. The [v0.7.0 notes](https://github.com/recompdev/tequila/releases/tag/v0.7.0) state that the build was not tested on RTX 50 or low-memory cards. Do not turn those requirements into a claim that every listed PC has been tested.

The binary is supplied by upstream. Archive integrity checks and static source review do not establish its complete behavior or a malware-free result. [VALIDATION.md](VALIDATION.md) separates completed setup checks from unperformed gameplay testing.

## Source access and attribution

Tequila declares **GPL-3.0-or-later**. The [GPL text](../third_party/TEQUILA-LICENSE.txt), original `LICENSE`, `ATTRIBUTION.md` and other component notices are retained. Its attribution credits VODKA, larp-more-better, Whiskey, Darner and the other named contributors. See the [tagged attribution file](https://github.com/recompdev/tequila/blob/v0.7.1/ATTRIBUTION.md) for the complete list.

The complete matching source archive accompanies the binary at no additional charge. Preserve this relationship, the source-access information and notices when redistributing the package. See [GNU GPL version 3, section 6](https://www.gnu.org/licenses/gpl-3.0.html#section6) and [Licensing](LICENSING.md).

Extract the source to a separate working directory for review. It is a source snapshot, not an offline build environment. The [upstream build instructions](https://github.com/recompdev/tequila/blob/v0.7.1/README.md#building-from-source-windows-x64) require Rust for Windows x64 MSVC, LLVM/Clang, the Windows SDK and DirectX Shader Compiler, plus Node.js for the launcher. Its package manifests and lockfiles identify additional dependencies.

## Maintenance

Update the source and binary together from the same reviewed version. Record exact commit, sizes and hashes; preserve all notices; verify the wrapper's interface; and run meaningful tests. Never change an expected fingerprint solely to accept an unexplained mismatch.

The upstream source archive is separate from the setup repository. Its development instructions and workflow files do not authorize executing upstream scripts, enabling unrelated features or replacing this toolkit's safety boundaries. Keep wrapper changes in the original toolkit files.

The [v0.3.0 Vodka release](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) remains available separately with its original package and source.
