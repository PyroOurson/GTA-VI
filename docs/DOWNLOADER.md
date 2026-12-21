# Automatic download component

The download workflow uses **aria2 1.37.0 for Windows x64**. Setup retrieves
the portable client directly from aria2's upstream GitHub release when it is
first needed. Users do not need to install a separate torrent application or
visit another download page.

The repository and its release package provide the downloader configuration
and integration code. The aria2 Windows client is obtained directly from
upstream during setup.

## Verified package

[`config/downloader.json`](../config/downloader.json) records the exact URL,
size and SHA-256 for the archive and executable.

| Item | Value |
| --- | --- |
| Release | [aria2 1.37.0](https://github.com/aria2/aria2/releases/tag/release-1.37.0) |
| Published | 15 November 2023 |
| Windows archive | `aria2-1.37.0-win-64bit-build1.zip` |
| Archive size | 2,475,379 bytes |
| Executable in archive | `aria2-1.37.0-win-64bit-build1/aria2c.exe` |
| Executable size | 5,649,408 bytes |

Archive SHA-256:

```text
67d015301eef0b612191212d564c5bb0a14b5b9c4796b76454276a4d28d9b288
```

Executable SHA-256:

```text
be2099c214f63a3cb4954b09a0becd6e2e34660b886d4c898d260febfe9d70c2
```

The downloaded archive matched the x64 hash in
[Microsoft's WinGet manifest](https://github.com/microsoft/winget-pkgs/blob/master/manifests/a/aria2/aria2/1.37.0/aria2.aria2.installer.yaml).
The executable hash was calculated from that verified archive. The
[upstream release API](https://api.github.com/repos/aria2/aria2/releases/tags/release-1.37.0)
provides the asset URL and size; this older asset has no API-provided digest.
Package provenance was checked on **21 December 2026**.

Setup verifies the package before extraction and the executable before use.
An existing installation is reused only after verification. The complete
upstream package is retained, including `COPYING`, `AUTHORS`, `LICENSE.OpenSSL`
and the Windows build notes.

## Progress, resume and completion

aria2 displays the downloaded and total size, percentage, connection count,
download speed, upload speed and estimated time remaining. The estimate
changes with available peers and throughput. During a file check, the console
shows checksum progress instead.

Press **Ctrl+C once**, then allow shutdown to finish. Run the same workflow
again with the same torrent and destination to resume. Keep the downloaded
data and its `.aria2` control file. A piece check can recover valid downloaded
data even if that control file is missing.

The integration uses these options from the
[aria2 manual](https://aria2.github.io/manual/en/html/aria2c.html):

| Option | Purpose |
| --- | --- |
| `--no-conf=true` | Ignore external `aria2.conf` files. |
| `--no-netrc=true` | Ignore stored netrc credentials. |
| `--enable-rpc=false` | Keep the remote-control server disabled. |
| `--check-integrity=true` | Verify existing pieces and replace incomplete or damaged pieces. |
| `--allow-overwrite=false` | Retain the overwrite safeguard. |
| `--allow-piece-length-change=false` | Reject incompatible saved progress. |
| `--auto-save-interval=10` | Save progress every ten seconds. |
| `--seed-time=0` | Stop seeding when the download finishes. |
| `--bt-hash-check-seed=false` | Finish when existing data passes the complete-file check. |
| `--show-console-readout=true` | Display live progress, speed and ETA. |
| `--summary-interval=10` | Print a progress summary every ten seconds. |
| `--file-allocation=none` | Begin without a lengthy full-size preallocation. |

BitTorrent resume uses its piece state and control file. The manual's
`--continue` and `--auto-file-renaming` options apply to HTTP/FTP transfers.
Normal peer uploads can occur during downloading; seeding stops at completion.
The next setup stage starts only after a successful downloader exit and the
required local files have been checked.

## License and source

aria2 is licensed under **GPL-2.0-or-later**, separately from the original MIT
setup code. Its copyright, contributor list, license text and component
notices remain with the downloaded package.

- [Upstream GPL text](https://github.com/aria2/aria2/blob/release-1.37.0/COPYING).
- [Source license declaration](https://github.com/aria2/aria2/blob/release-1.37.0/src/main.cc).
- [Matching source commit](https://github.com/aria2/aria2/tree/02f2d0d8472b3c38c29b4dba8c75ebd5fdd2899a).
- [Upstream source distribution](https://github.com/aria2/aria2/releases/download/release-1.37.0/aria2-1.37.0.tar.xz).
- [Windows build and dependency recipe](https://github.com/aria2/aria2/blob/release-1.37.0/Dockerfile.mingw).

The source release includes its build scripts. The upstream Windows binary
also uses the component versions listed in its `README.mingw`. Keep the
upstream notices with any local installation. Maintainers who change from
direct upstream installation to redistributing the client must review the
corresponding-source and notice requirements for that distribution.
