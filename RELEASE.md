# GTA VI Windows Setup | Tequila

**Download `GTA_VI_Windows_Setup.zip`, extract it, and run `Start-GTA-VI.cmd`. Keep the window open while setup completes.**

| Item | Included configuration |
| --- | --- |
| Toolkit | v0.4.0 |
| Runtime | Tequila v0.7.1, Classic mode |
| Platform | Windows 10/11 x64, NVIDIA RTX GPU |
| Starting profile | Series S, 2560 × 1440, 60 FPS cap |
| Game-data transfer | 223.88 GB across 108 files |

The complete asset contains the startup scripts, supplied executable and torrent descriptor, the pinned Tequila Windows package, matching source, license notices and guides. The CMD prepares aria2, downloads or resumes the data, checks required files, prepares selected runtime components, remembers the completed game folder and launches. Run the same CMD to resume or play again.

Allow **at least 250 GB free on the download drive**, plus room for tools, saves and caches on the Windows user-profile drive. Tequila requires an AVX2 / x86-64-v3 CPU, an NVIDIA RTX GPU with at least 8 GB VRAM and at least 16 GB system memory; 32 GB is recommended. AMD Radeon and Intel Arc are unsupported by this release. Windows must permit the local PowerShell scripts to run. The official Microsoft Visual C++ prerequisite installer may request approval or a restart; restart if required and rerun the same CMD.

The live progress display shows speed and ETA. The transfer alone takes about 5 hours at a sustained 100 Mbps or 1 hour at 500 Mbps; peer availability and disk activity can extend it. Shader preparation adds time on first launch.

Use the named package above. GitHub's automatic source archives exclude the supplied executable and torrent input pair. The full game-data payload is downloaded during setup. aria2 and additional selected vendor components are also obtained during setup.

**Vodka remains available:** [v0.3.0 release](https://github.com/PyroOurson/GTA-VI/releases/tag/v0.3.0) · [original Vodka package](https://github.com/PyroOurson/GTA-VI/releases/download/v0.3.0/GTA_VI_Windows_Setup.zip).

[Installation](https://github.com/PyroOurson/GTA-VI/blob/v0.4.0/docs/INSTALLATION.md) · [Troubleshooting](https://github.com/PyroOurson/GTA-VI/blob/v0.4.0/docs/TROUBLESHOOTING.md) · [Validation](https://github.com/PyroOurson/GTA-VI/blob/v0.4.0/docs/VALIDATION.md) · [Licensing](https://github.com/PyroOurson/GTA-VI/blob/v0.4.0/docs/LICENSING.md)

Package checks and synthetic setup tests do not establish successful gameplay. No complete game download or end-to-end game session was performed in the preparation environment. Tequila's [v0.7.0 notes](https://github.com/recompdev/tequila/releases/tag/v0.7.0) also identify untested RTX 50 configurations; this package does not promise a particular frame rate or compatibility with every Windows PC.
