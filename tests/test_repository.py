#!/usr/bin/env python3
"""Offline checks for repository content and distribution boundaries.

These checks never download dependencies, install software or start a game.
Run with: python tests/test_repository.py
"""

from __future__ import annotations

import json
import hashlib
import re
import unittest
import zipfile
from pathlib import Path, PurePosixPath
from urllib.parse import urlparse


ROOT = Path(__file__).resolve().parents[1]
IGNORED_PARTS = {".git", "__pycache__", ".pytest_cache"}
APPROVED_ARCHIVES = {
    "bundled/tequila-win64-v0.7.1.zip",
    "third_party/tequila-v0.7.1-source.zip",
}
PACKAGED_INPUTS = {
    "inputs/game-data.torrent",
    "inputs/game_scarlett_master.exe",
}


def project_files():
    return [
        path
        for path in ROOT.rglob("*")
        if path.is_file()
        and not any(part in IGNORED_PARTS for part in path.relative_to(ROOT).parts)
    ]


def original_files():
    """Our own checks must not silently rewrite unchanged upstream source."""
    return [path for path in project_files()
            if path.relative_to(ROOT).parts[0] != "third_party"]


class RepositoryTests(unittest.TestCase):
    def test_no_game_payload_or_unapproved_binary_archives(self):
        prohibited = {
            ".exe", ".dll", ".asi", ".torrent", ".rpf", ".ttpf", ".xvd",
            ".pdb", ".zip", ".7z", ".rar", ".msi", ".lnk",
        }
        offenders = [path.relative_to(ROOT).as_posix() for path in project_files()
                     if path.suffix.lower() in prohibited
                     and path.relative_to(ROOT).as_posix() not in APPROVED_ARCHIVES | PACKAGED_INPUTS]
        self.assertEqual([], offenders, "Binary files must be a pinned runtime archive or a separately verified packaged input")

    def test_repository_files_remain_small(self):
        oversized = [str(path.relative_to(ROOT)) for path in project_files()
                     if path.stat().st_size > 5 * 1024 * 1024
                     and path.relative_to(ROOT).as_posix() not in APPROVED_ARCHIVES | PACKAGED_INPUTS]
        self.assertEqual([], oversized)
        for relative_path in APPROVED_ARCHIVES:
            self.assertLess((ROOT / relative_path).stat().st_size, 75 * 1024 * 1024)

    def test_no_workstation_paths_or_private_contact_data(self):
        for path in original_files():
            if path.suffix.lower() not in {".md", ".ps1", ".psm1", ".json", ".yml", ".yaml"}:
                continue
            text = path.read_text(encoding="utf-8-sig")
            self.assertNotIn("/workspace/scratch/", text, str(path.relative_to(ROOT)))
            self.assertNotIn("/tmp/tequila_security_review", text, str(path.relative_to(ROOT)))
            self.assertNotRegex(text, r"[A-Za-z0-9._%+-]+@(?:gmail|outlook|hotmail)\.com")

    def test_original_source_has_mit_license(self):
        license_text = (ROOT / "LICENSE").read_text(encoding="utf-8")
        self.assertTrue(license_text.lstrip().startswith("MIT License"))
        self.assertIn("2026", license_text)
        self.assertIn("PyroOurson", license_text)
        self.assertIn("Permission is hereby granted", license_text)
        self.assertIn('THE SOFTWARE IS PROVIDED "AS IS"', license_text)

    def test_upstream_is_versioned_and_pinned(self):
        manifest = json.loads((ROOT / "config" / "upstream.json").read_text(encoding="utf-8-sig"))
        self.assertEqual(1, manifest["schemaVersion"])
        self.assertEqual("recompdev/tequila", manifest["project"])
        self.assertRegex(manifest["version"], r"^v\d+\.\d+\.\d+$")
        self.assertEqual("GPL-3.0-or-later", manifest["license"])
        for key, filename in (("archive", "tequila-win64.zip"), ("checksums", "SHA256SUMS.txt")):
            entry = manifest[key]
            self.assertRegex(entry["sha256"], r"^[0-9a-fA-F]{64}$")
            parsed = urlparse(entry["url"])
            self.assertEqual("https", parsed.scheme)
            self.assertEqual("github.com", parsed.netloc)
            self.assertEqual(
                f'/recompdev/tequila/releases/download/{manifest["version"]}/{filename}',
                parsed.path,
            )
            self.assertFalse(parsed.query or parsed.fragment)
        self.assertGreater(manifest["archive"]["sizeBytes"], 0)
        self.assertLess(manifest["archive"]["sizeBytes"], 512 * 1024 * 1024)

    def test_bundled_release_matches_the_pinned_upstream_bytes(self):
        manifest = json.loads((ROOT / "config" / "upstream.json").read_text(encoding="utf-8-sig"))
        expected_paths = {
            "archive": f'bundled/tequila-win64-{manifest["version"]}.zip',
            "checksums": f'bundled/tequila-{manifest["version"]}-SHA256SUMS.txt',
        }
        for key, relative_path in expected_paths.items():
            self.assertEqual(relative_path, manifest[key]["bundledPath"])
            path = ROOT / relative_path
            self.assertTrue(path.is_file(), f"Missing bundled {key}")
            digest = hashlib.sha256()
            with path.open("rb") as stream:
                for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(chunk)
            self.assertEqual(manifest[key]["sha256"], digest.hexdigest())
        self.assertEqual(manifest["archive"]["sizeBytes"],
                         (ROOT / expected_paths["archive"]).stat().st_size)
        sums = (ROOT / expected_paths["checksums"]).read_text(encoding="utf-8")
        matches = re.findall(r"(?m)^([0-9a-fA-F]{64})\s+\*?tequila-win64\.zip\s*$", sums)
        self.assertEqual([manifest["archive"]["sha256"]], matches)

    def test_vendored_source_keeps_its_license_and_provenance(self):
        provenance = json.loads((ROOT / "third_party" / "tequila-provenance.json").read_text(encoding="utf-8"))
        manifest = json.loads((ROOT / "config" / "upstream.json").read_text(encoding="utf-8-sig"))
        self.assertEqual(manifest["version"], provenance["version"])
        self.assertRegex(provenance["commit"], r"^[0-9a-f]{40}$")
        source = ROOT / "third_party" / f'tequila-{manifest["version"]}-source.zip'
        self.assertEqual(source.relative_to(ROOT).as_posix(), provenance["sourceArchivePath"])
        self.assertEqual(source.stat().st_size, provenance["sourceArchiveBytes"])
        self.assertEqual("third_party/TEQUILA-LICENSE.txt", provenance["licensePath"])
        digest = hashlib.sha256()
        with source.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                digest.update(chunk)
        self.assertEqual(provenance["sourceArchiveSha256"], digest.hexdigest())
        prefix = f'tequila-{provenance["commit"]}/'
        self.assertEqual(prefix, provenance["archiveRoot"])
        with zipfile.ZipFile(source) as archive:
            files = [entry for entry in archive.infolist() if not entry.is_dir()]
            self.assertEqual(provenance["sourceFiles"], len(files))
            self.assertEqual(provenance["sourceBytes"], sum(entry.file_size for entry in files))
            self.assertEqual(len(files), len({entry.filename for entry in files}))
            for entry in files:
                self.assertTrue(entry.filename.startswith(prefix))
                relative = PurePosixPath(entry.filename[len(prefix):])
                self.assertFalse(relative.is_absolute())
                self.assertNotIn("..", relative.parts)
            for filename in ("Cargo.toml", "Cargo.lock", "LICENSE"):
                self.assertIn(prefix + filename, archive.namelist())
            license_bytes = archive.read(prefix + "LICENSE")
            self.assertIn(b"GNU GENERAL PUBLIC LICENSE", license_bytes)
            self.assertEqual(license_bytes, (ROOT / "third_party" / "TEQUILA-LICENSE.txt").read_bytes())
        self.assertEqual([], provenance["gitSubmodules"])
        self.assertEqual([], provenance["gitLfsPointers"])

    def test_scripts_do_not_weaken_windows_security(self):
        prohibited = {
            "execution-policy override": r"(?i)(?:Set-ExecutionPolicy|-(?:ExecutionPolicy|ep)\s+(?:Bypass|Unrestricted))\b",
            "antivirus exclusion or tampering": r"(?i)\b(?:Set-MpPreference|Add-MpPreference|Remove-MpPreference)\b",
            "evaluating downloaded text": r"(?i)\b(?:Invoke-Expression|iex)\b",
            "silent elevation": r"(?i)-Verb\s+['\"]?RunAs\b",
            "registry modification": r"(?i)\b(?:Set|New|Remove)-ItemProperty\b",
        }
        scripts = [path for path in original_files()
                   if path.suffix.lower() in {".ps1", ".psm1", ".cmd"}
                   and "tests" not in path.relative_to(ROOT).parts]
        self.assertTrue(scripts, "PowerShell implementation is missing")
        for path in scripts:
            code = "\n".join(line for line in path.read_text(encoding="utf-8-sig").splitlines()
                             if not line.lstrip().startswith("#"))
            for label, pattern in prohibited.items():
                self.assertIsNone(re.search(pattern, code), f"{path.relative_to(ROOT)}: {label}")

    def test_downloader_has_a_pinned_official_package(self):
        manifest = json.loads((ROOT / "config/downloader.json").read_text(encoding="utf-8"))
        self.assertEqual(1, manifest["schemaVersion"])
        self.assertEqual("aria2/aria2", manifest["project"])
        version = manifest["version"]
        self.assertRegex(version, r"^\d+\.\d+\.\d+$")
        folder = f"aria2-{version}-win-64bit-build1"
        self.assertEqual(f"https://github.com/aria2/aria2/releases/download/release-{version}/{folder}.zip", manifest["archive"]["url"])
        self.assertEqual(f"{folder}/aria2c.exe", manifest["executable"]["relativePath"])
        for key in ("archive", "executable"):
            self.assertRegex(manifest[key]["sha256"], r"^[0-9a-f]{64}$")
            self.assertGreater(manifest[key]["sizeBytes"], 0)
        self.assertNotIn("bundledPath", manifest["archive"])

    def test_packaged_inputs_are_exact_and_complete_when_present(self):
        manifest = json.loads((ROOT / "config/game-inputs.json").read_text(encoding="utf-8"))
        self.assertEqual(1, manifest["schemaVersion"])
        self.assertEqual(223880932870, manifest["downloadBytes"])
        self.assertEqual(108, manifest["fileCount"])
        expected = {manifest[key]["relativePath"] for key in ("torrent", "executable")}
        self.assertEqual(PACKAGED_INPUTS, expected)
        present = [path for path in expected if (ROOT / path).is_file()]
        self.assertIn(len(present), (0, 2), "Release inputs must be a complete pair")
        for key in ("torrent", "executable"):
            entry = manifest[key]
            self.assertRegex(entry["sha256"], r"^[0-9a-f]{64}$")
            self.assertGreater(entry["sizeBytes"], 0)
            path = ROOT / entry["relativePath"]
            if not path.is_file():
                continue
            self.assertEqual(entry["sizeBytes"], path.stat().st_size)
            digest = hashlib.sha256()
            with path.open("rb") as stream:
                for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(chunk)
            self.assertEqual(entry["sha256"], digest.hexdigest())

    def test_required_documentation_exists(self):
        for filename in (
            "README.md", "AGENTS.md", "NOTICE.md", "SECURITY.md", "CONTRIBUTING.md",
            "docs/INSTALLATION.md", "docs/TROUBLESHOOTING.md", "docs/AI_GUIDE.md",
            "docs/LICENSING.md", "docs/VALIDATION.md",
        ):
            with self.subTest(file=filename):
                self.assertTrue((ROOT / filename).is_file())
                self.assertGreater((ROOT / filename).stat().st_size, 100)

    def test_markdown_relative_file_links_resolve(self):
        missing = []
        for path in original_files():
            if path.suffix.lower() != ".md":
                continue
            text = path.read_text(encoding="utf-8-sig")
            for target in re.findall(r"\]\(([^\s)]+)(?:\s+[^)]*)?\)", text):
                if target.startswith(("http:", "https:", "mailto:", "#")):
                    continue
                target = target.split("#", 1)[0]
                if not target or "<" in target or "{" in target:
                    continue
                if not (path.parent / target).exists():
                    missing.append(f"{path.relative_to(ROOT)} -> {target}")
        self.assertEqual([], missing)


if __name__ == "__main__":
    unittest.main(verbosity=2)
