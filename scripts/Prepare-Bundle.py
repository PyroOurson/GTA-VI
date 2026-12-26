#!/usr/bin/env python3
"""Prepare the reviewed Tequila bundle on the maintainer branch only.

No downloaded program is executed. --verify-only reads local files without
network access, repository writes, commits or pushes. The writing mode is
restricted to GitHub Actions for PyroOurson/GTA-VI, branch tequila-windows.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import urllib.error
import urllib.parse
import urllib.request
import zipfile


ROOT = Path(__file__).resolve().parent.parent
REPOSITORY = "PyroOurson/GTA-VI"
BRANCH = "tequila-windows"
VERSION = "v0.7.1"
COMMIT = "2dc2158901de419991d1d2c8ff8d1de4b51bab73"

# Deliberately narrow: a different upstream release requires a fresh review.
REVIEWED = {
    "bundled/tequila-win64-v0.7.1.zip": (
        "https://github.com/recompdev/tequila/releases/download/v0.7.1/tequila-win64.zip",
        54476025,
        "aff51d8bab8cb6787d451f948cfe1688badac92b69701e8508a6015f3e381844",
    ),
    "bundled/tequila-v0.7.1-SHA256SUMS.txt": (
        "https://github.com/recompdev/tequila/releases/download/v0.7.1/SHA256SUMS.txt",
        85,
        "5ab4fbfb5120b150d4dfa531fa7a58de645d302bfc427f602af9d8963f5586d0",
    ),
    "third_party/tequila-v0.7.1-source.zip": (
        f"https://codeload.github.com/recompdev/tequila/zip/{COMMIT}",
        28090806,
        "716e3aa7e0a4519702d5992947d3d37b3ff6db4a25ab8032cb27626ac1112f68",
    ),
}

# Only these unchanged legacy files may be removed from the new branch.
# The v0.3.0 tag, release and release assets are never touched.
LEGACY = {
    "bundled/vodka-v0.8.1-SHA256SUMS.txt":
        "9aee42c2a1f862de07b6c796761e850d5247b16f71fa7cc0e33287a7dbd765e3",
    "bundled/vodka-win64-v0.8.1.zip":
        "e12bd35aa927ef22825e6ae130b85f83de66baf06bf6e869c755f0d3662de040",
    "third_party/VODKA-LICENSE.txt":
        "3972dc9744f6499f0f9b2dbf76696f2ae7ad8af9b23dde66d6af86c9dfb36986",
    "third_party/vodka-provenance.json":
        "ae6d6ba3568853d2b14acebf241dcc33a230eba2c772d408083a021f603ef2ba",
    "third_party/vodka-v0.8.1-source.zip":
        "f4f2f90d33c7e2c303ed93ba57c99c3183fd51464a750913fdf106cfb69d112f",
}


def git(*arguments: str, check: bool = True) -> subprocess.CompletedProcess[str]:
    result = subprocess.run(
        ["git", *arguments], cwd=ROOT, text=True, capture_output=True, check=False
    )
    if check and result.returncode:
        raise RuntimeError(f"Git operation failed: {arguments[0]} (exit {result.returncode}).")
    return result


def project_file(relative: str) -> Path:
    path = ROOT / relative
    if path.is_symlink() or any(parent.is_symlink() for parent in path.parents if parent != ROOT):
        raise RuntimeError(f"Symbolic links are not allowed: {relative}.")
    if not path.parent.is_dir():
        raise RuntimeError(f"Required project directory is missing: {path.parent.name}.")
    if path.exists() and not stat.S_ISREG(path.stat().st_mode):
        raise RuntimeError(f"Expected a regular file: {relative}.")
    return path


def digest(path: Path) -> str:
    value = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(block)
    return value.hexdigest()


def verify(path: Path, size: int, sha256: str) -> None:
    if not path.is_file() or path.stat().st_size != size or digest(path) != sha256:
        raise RuntimeError(f"Pinned size or SHA-256 did not match: {path.name}. File preserved.")


def read_json(relative: str) -> dict:
    with project_file(relative).open(encoding="utf-8") as stream:
        return json.load(stream)


def check_manifests() -> None:
    upstream = read_json("config/upstream.json")
    provenance = read_json("third_party/tequila-provenance.json")
    if upstream.get("project") != "recompdev/tequila" or upstream.get("version") != VERSION:
        raise RuntimeError("The upstream manifest is not the reviewed Tequila release.")
    if provenance.get("version") != VERSION or provenance.get("commit") != COMMIT:
        raise RuntimeError("The source provenance is not the reviewed commit.")
    for key, relative in zip(("archive", "checksums"), list(REVIEWED)[:2]):
        item = upstream[key]
        url, size, sha256 = REVIEWED[relative]
        if (item.get("bundledPath"), item.get("url"), item.get("sha256")) != (relative, url, sha256):
            raise RuntimeError(f"The reviewed {key} pin differs from the manifest.")
        if key == "archive" and item.get("sizeBytes") != size:
            raise RuntimeError("The reviewed archive size differs from the manifest.")
    relative = "third_party/tequila-v0.7.1-source.zip"
    url, size, sha256 = REVIEWED[relative]
    if (
        provenance.get("sourceArchivePath"), provenance.get("sourceArchiveUrl"),
        provenance.get("sourceArchiveBytes"), provenance.get("sourceArchiveSha256"),
    ) != (relative, url, size, sha256):
        raise RuntimeError("The reviewed source pin differs from its provenance.")


def check_context(verify_only: bool) -> str:
    if Path(git("rev-parse", "--show-toplevel").stdout.strip()).resolve() != ROOT:
        raise RuntimeError("Run this script from its own Git repository.")
    approved_origins = {
        f"https://github.com/{REPOSITORY}.git", f"https://github.com/{REPOSITORY}",
        f"git@github.com:{REPOSITORY}.git",
    }
    for arguments in (("remote", "get-url", "origin"), ("remote", "get-url", "--push", "origin")):
        if git(*arguments).stdout.strip() not in approved_origins:
            raise RuntimeError("The origin must be the intended PyroOurson/GTA-VI repository.")
    sha = git("rev-parse", "HEAD").stdout.strip()
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise RuntimeError("Cannot determine a full source commit SHA.")
    if verify_only:
        if git("branch", "--show-current").stdout.strip() != BRANCH:
            raise RuntimeError("Local verification is restricted to the tequila-windows branch.")
        return sha
    if (
        os.environ.get("GITHUB_ACTIONS") != "true"
        or os.environ.get("GITHUB_REPOSITORY") != REPOSITORY
        or os.environ.get("GITHUB_REF") != f"refs/heads/{BRANCH}"
        or os.environ.get("GITHUB_EVENT_NAME") not in {"push", "workflow_dispatch"}
        or os.environ.get("GITHUB_SHA") != sha
    ):
        raise RuntimeError("Writes require the exact GitHub Actions repository, branch and event commit.")
    if git("status", "--porcelain", "--untracked-files=all").stdout:
        raise RuntimeError("The checkout must be clean before bundle preparation.")
    return sha


def check_legacy() -> list[str]:
    present = []
    for relative, sha256 in LEGACY.items():
        path = project_file(relative)
        if path.exists():
            if digest(path) != sha256:
                raise RuntimeError(f"Legacy file has changed; refusing to remove {relative}.")
            present.append(relative)
    return present


def approved_url(url: str, hosts: set[str]) -> None:
    parsed = urllib.parse.urlsplit(url)
    if (parsed.scheme != "https" or parsed.hostname not in hosts or parsed.username
            or parsed.password or parsed.fragment or parsed.port not in {None, 443}):
        raise RuntimeError("Download redirected outside the approved HTTPS hosts.")


class ApprovedRedirects(urllib.request.HTTPRedirectHandler):
    def __init__(self, hosts: set[str]):
        self.hosts = hosts
        super().__init__()

    def redirect_request(self, request, response, code, message, headers, new_url):
        approved_url(new_url, self.hosts)
        return super().redirect_request(request, response, code, message, headers, new_url)


def download(relative: str, destination: Path) -> None:
    url, size, sha256 = REVIEWED[relative]
    hosts = {"codeload.github.com"} if url.startswith("https://codeload.github.com/") else {
        "github.com", "release-assets.githubusercontent.com", "objects.githubusercontent.com",
    }
    approved_url(url, hosts)
    opener = urllib.request.build_opener(ApprovedRedirects(hosts))
    request = urllib.request.Request(url, headers={"User-Agent": "GTA-VI-Bundle-Preparation/1"})
    try:
        with opener.open(request, timeout=30) as response, destination.open("xb") as output:
            approved_url(response.geturl(), hosts)
            length = response.headers.get("Content-Length")
            if length is not None and int(length) != size:
                raise RuntimeError(f"Unexpected download size for {relative}.")
            received = 0
            while block := response.read(1024 * 1024):
                received += len(block)
                if received > size:
                    raise RuntimeError(f"Download exceeds the reviewed size for {relative}.")
                output.write(block)
    except (urllib.error.URLError, TimeoutError, OSError) as error:
        # Redirect URLs can contain temporary credentials; never put them in logs.
        raise RuntimeError(f"Download failed for {relative}; no repository file was replaced.") from None
    verify(destination, size, sha256)


def check_pairing(files: dict[str, Path]) -> None:
    sums = files["bundled/tequila-v0.7.1-SHA256SUMS.txt"].read_text(encoding="ascii")
    expected = REVIEWED["bundled/tequila-win64-v0.7.1.zip"][2] + "  tequila-win64.zip\n"
    if sums != expected:
        raise RuntimeError("The checksum document does not identify the reviewed binary archive.")
    with zipfile.ZipFile(files["bundled/tequila-win64-v0.7.1.zip"]) as binary, zipfile.ZipFile(
        files["third_party/tequila-v0.7.1-source.zip"]
    ) as source:
        prefix = f"tequila-{COMMIT}/"
        for name, notice in (("LICENSE", "third_party/TEQUILA-LICENSE.txt"),
                             ("ATTRIBUTION.md", "third_party/TEQUILA-ATTRIBUTION.md")):
            if binary.read(name) != source.read(prefix + name) or binary.read(name) != project_file(notice).read_bytes():
                raise RuntimeError(f"The source, binary and published {name} notice must agree.")
        if binary.read("scripts/get-runtimes.ps1") != source.read(prefix + "scripts/get-runtimes.ps1"):
            raise RuntimeError("The packaged helper differs from its corresponding source.")


def install_new(source: Path, destination: Path) -> None:
    # A hard link publishes the complete staged file atomically without overwrite.
    handle, temporary = tempfile.mkstemp(prefix=".prepare-tequila-", dir=destination.parent)
    try:
        with os.fdopen(handle, "wb") as output, source.open("rb") as stream:
            shutil.copyfileobj(stream, output, 1024 * 1024)
            output.flush()
            os.fsync(output.fileno())
        os.link(temporary, destination)
    finally:
        Path(temporary).unlink(missing_ok=True)


def prepare(verify_only: bool) -> str:
    original_sha = check_context(verify_only)
    check_manifests()
    check_legacy()  # Check every removal before any download or repository write.
    files = {}
    missing = []
    for relative, (_, size, sha256) in REVIEWED.items():
        path = project_file(relative)
        if path.exists():
            verify(path, size, sha256)
            files[relative] = path
        else:
            missing.append(relative)
    if verify_only:
        if missing:
            raise RuntimeError("Local verification requires all three reviewed bundle files.")
        check_pairing(files)
        print("Verified all three pinned files, matching source/helper and preserved notices.")
        return original_sha

    with tempfile.TemporaryDirectory(prefix="gta-vi-tequila-bundle-") as stage:
        for index, relative in enumerate(missing):
            path = Path(stage) / str(index)
            print(f"Fetching reviewed artifact: {relative}", flush=True)
            download(relative, path)
            files[relative] = path
        check_pairing(files)
        remote = git("ls-remote", "--heads", "origin", f"refs/heads/{BRANCH}").stdout.split()
        if len(remote) != 2 or remote[0] != original_sha:
            raise RuntimeError("The branch advanced; refusing to write or push over newer work.")
        removals = check_legacy()
        for relative in missing:
            install_new(files[relative], project_file(relative))
        for relative in removals:
            project_file(relative).unlink()

    # Include a deletion only when Git still tracks that path. Re-runs are safe.
    tracked_legacy = [relative for relative in LEGACY
                      if git("ls-files", "--error-unmatch", "--", relative, check=False).returncode == 0]
    git("add", "--all", "--", *REVIEWED, *tracked_legacy)
    changed = set(git("diff", "--cached", "--name-only", "-z").stdout.rstrip("\0").split("\0")) - {""}
    if not changed <= set(REVIEWED) | set(LEGACY):
        raise RuntimeError("Unexpected staged paths; refusing to commit.")
    if changed:
        git("-c", "user.name=github-actions[bot]", "-c",
            "user.email=41898282+github-actions[bot]@users.noreply.github.com", "commit", "-m",
            "Bundle verified Tequila v0.7.1 and corresponding source")
        if git("push", "origin", f"HEAD:refs/heads/{BRANCH}", check=False).returncode:
            raise RuntimeError("Normal branch push failed or its outcome is uncertain. No force push or retry was attempted.")
    sha = git("rev-parse", "HEAD").stdout.strip()
    output = os.environ.get("GITHUB_OUTPUT")
    if not output:
        raise RuntimeError("GitHub Actions did not provide its step-output file.")
    with open(output, "a", encoding="utf-8") as stream:
        stream.write(f"sha={sha}\n")
    print(f"Prepared and verified bundle at commit {sha}.")
    return sha


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verify-only", action="store_true", help="Read local files only; no network or writes.")
    arguments = parser.parse_args()
    try:
        prepare(arguments.verify_only)
    except (RuntimeError, ValueError, KeyError, OSError, zipfile.BadZipFile) as error:
        print(f"Bundle preparation stopped: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
