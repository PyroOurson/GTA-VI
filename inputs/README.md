# Input files

The full `GTA_VI_Windows_Setup.zip` release places these two files in this folder:

- `game-data.torrent`
- `game_scarlett_master.exe`

The automatic start action verifies their sizes and SHA-256 fingerprints against [`config/game-inputs.json`](../config/game-inputs.json) before using them. It downloads the data into a separate managed game folder and copies the executable there after the download succeeds.

The Git source download contains this guide and the setup code. Obtain the full package from the [current release](https://github.com/PyroOurson/GTA-VI/releases/latest) for the packaged inputs. If you already have the original input files, the advanced `-TorrentPath` and `-ExecutablePath` options can point to their existing locations without moving them.

The game inputs retain their applicable proprietary rights. The toolkit's MIT license covers the original setup code and documentation.
