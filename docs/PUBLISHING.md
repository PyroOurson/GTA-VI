# Publish this repository

This page is for the repository owner. Ordinary users can follow [INSTALLATION.md](INSTALLATION.md).

The display title is **GTA VI**. Use **GTA-VI** as the repository name. The package contains the original MIT setup toolkit plus the pinned upstream VODKA source and Windows archive under their own licenses. Game folders, installed runtimes and personal configuration belong outside the repository.

## GitHub website

1. Sign in to the GitHub account that should own the repository.
2. Create a repository named `GTA-VI`. Start with **Private** visibility if you are still reviewing it.
3. Use this description: `Windows setup and launcher with bundled VODKA runtime, complete source and guided configuration.`
4. Upload the contents of this project folder, retaining `bundled`, `third_party`, `scripts`, `config`, `docs`, `tests`, and `.github`. Confirm that `third_party/vodka-v0.8.1-source.zip`, its readable GPL license and all provenance files are included, alongside the Windows release archive. Preserve the upstream source ZIP unchanged rather than uploading only selected source files.
5. Keep `LICENSE` as the original toolkit's MIT license and preserve the separate GPL license and component notices with their respective packages.
6. Review the resulting README, files, and visibility before sharing the URL.

## GitHub CLI

If you have Git and GitHub CLI installed, run the following from this project folder. `gh auth login` opens GitHub's own authorization flow. Do not paste a token into a chat or commit it to a file.

```powershell
gh auth login
git init -b main
git add .
git diff --cached --stat
git commit -m "Add Windows setup toolkit and documentation"
gh repo create GTA-VI --private --source . --remote origin --push
```

If the folder already contains a Git repository, skip `git init`. If the target repository already exists, inspect it before setting an existing remote or pushing. Do not force-push over another project. Git may ask you to configure your commit name and a privacy-preserving email address; use the account details you normally use for GitHub.

## Before sharing a release

- Run `python tests/test_repository.py` and `./tests/Run-Tests.ps1`.
- Inspect `git status` and the tracked file list.
- Publish the installation requirements and actual validation results with the release.
- The GitHub Actions workflow runs **only when manually dispatched**. There is no passing CI badge unless a real run has passed.
- Include the original toolkit, the exact reviewed upstream ZIP and checksum document, and the matching upstream source. Game content and user-generated runtime data remain local to each user.
- Keep the matching source freely available to recipients of the bundled binary. If distributing a separate release asset, include the source and license materials or preserve the equivalent source-access arrangement required by the applicable license.
- Choose **Public** visibility for a public download page or **Private** for access limited to authorized collaborators.

To update VODKA, follow the maintenance instructions in [AGENTS.md](../AGENTS.md), including review of the new release and its matching source and checksums.
