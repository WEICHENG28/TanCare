"""Check that every resolved Dart/Flutter dependency uses an allowed license.

Allowed: MIT, BSD-2-Clause, BSD-3-Clause, Apache-2.0 (AGENTS.md section 5). Anything else,
including a missing or unrecognised license file, fails unless the package is listed in
scripts/license_exceptions.json with a written justification (GPL-family needs an ADR first).

Run after `flutter pub get`:
    python scripts/check_licenses.py app
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from urllib.parse import unquote, urlparse

ALLOWED = frozenset({"MIT", "BSD-2-Clause", "BSD-3-Clause", "Apache-2.0"})
LICENSE_FILE_NAMES = ("LICENSE", "LICENSE.md", "LICENSE.txt", "COPYING", "LICENCE")
DEFAULT_EXCEPTIONS = Path(__file__).with_name("license_exceptions.json")


@dataclass(frozen=True)
class PackageLicense:
    name: str
    license: str
    source: str


BSD_TEXT = "redistribution and use in source and binary forms"
BSD3_CLAUSE = ("neither the name", "names of its contributors")

# Ordered: copyleft first so a permissive notice in the same file can never mask it.
# Each entry: (license id, phrases that must all appear in the lower-cased, whitespace-folded text).
SIGNATURES: tuple[tuple[str, tuple[str, ...]], ...] = (
    ("AGPL", ("gnu affero general public license",)),
    ("LGPL", ("gnu lesser general public license",)),
    ("GPL", ("gnu general public license",)),
    ("MPL", ("mozilla public license",)),
    ("Apache-2.0", ("apache license", "version 2.0")),
    ("MIT", ("permission is hereby granted, free of charge",)),
    ("BSD", (BSD_TEXT,)),
)


def classify(text: str) -> str:
    """Identify a license from its full text."""
    t = re.sub(r"\s+", " ", text).lower().strip()
    # The MPL-2.0 text names the GPL, LGPL and AGPL as "Secondary Licenses",
    # so it is recognised by its title before the copyleft signatures run.
    if t.startswith("mozilla public license"):
        return "MPL-2.0" if t.startswith("mozilla public license version 2.0") else "MPL"
    for license_id, phrases in SIGNATURES:
        if all(p in t for p in phrases):
            if license_id == "BSD":
                return "BSD-3-Clause" if any(c in t for c in BSD3_CLAUSE) else "BSD-2-Clause"
            return license_id
    return "UNKNOWN"


def package_roots(project: Path) -> dict[str, Path]:
    """Map package name -> root directory, from .dart_tool/package_config.json."""
    config_path = project / ".dart_tool" / "package_config.json"
    config = json.loads(config_path.read_text(encoding="utf-8"))
    roots: dict[str, Path] = {}
    for pkg in config["packages"]:
        uri = str(pkg["rootUri"])
        if uri.startswith("file:"):
            parsed = unquote(urlparse(uri).path)
            # file:///D:/x -> /D:/x on Windows; strip the leading slash before a drive letter.
            if re.match(r"^/[A-Za-z]:", parsed):
                parsed = parsed[1:]
            root = Path(parsed)
        else:
            root = (config_path.parent / uri).resolve()
        roots[str(pkg["name"])] = root
    return roots


def find_license_file(root: Path) -> Path | None:
    for name in LICENSE_FILE_NAMES:
        candidate = root / name
        if candidate.is_file():
            return candidate
    return None


def detect(name: str, root: Path) -> PackageLicense:
    license_file = find_license_file(root)
    if license_file is None:
        return PackageLicense(name, "MISSING", str(root))
    text = license_file.read_text(encoding="utf-8", errors="replace")
    return PackageLicense(name, classify(text), str(license_file))


def load_exceptions(path: Path) -> dict[str, str]:
    if not path.is_file():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    exceptions = data.get("packages", {})
    if not isinstance(exceptions, dict):
        msg = f"{path}: 'packages' must be an object"
        raise TypeError(msg)
    for name, entry in exceptions.items():
        if not isinstance(entry, dict) or not str(entry.get("reason", "")).strip():
            msg = f"{path}: exception for {name!r} needs a non-empty 'reason'"
            raise ValueError(msg)
    return {str(k): str(v["reason"]) for k, v in exceptions.items()}


def check(
    licenses: list[PackageLicense],
    exceptions: dict[str, str],
    own_packages: set[str],
) -> list[str]:
    """Return one problem line per package that is not allowed."""
    problems = []
    for pkg in sorted(licenses, key=lambda p: p.name):
        if pkg.name in own_packages or pkg.license in ALLOWED or pkg.name in exceptions:
            continue
        problems.append(f"{pkg.name}: {pkg.license} ({pkg.source})")
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("projects", nargs="+", type=Path, help="Dart/Flutter project directories")
    parser.add_argument("--exceptions", type=Path, default=DEFAULT_EXCEPTIONS)
    parser.add_argument("--verbose", action="store_true", help="print every package")
    args = parser.parse_args(argv)

    exceptions = load_exceptions(args.exceptions)
    failed = False
    for project in args.projects:
        roots = package_roots(project)
        own = {name for name, root in roots.items() if root.resolve() == project.resolve()}
        licenses = [detect(name, root) for name, root in roots.items()]
        if args.verbose:
            for pkg in sorted(licenses, key=lambda p: p.name):
                print(f"  {pkg.name}: {pkg.license}")
        problems = check(licenses, exceptions, own)
        print(f"{project}: {len(licenses)} packages checked, {len(problems)} problem(s)")
        for line in problems:
            print(f"  NOT ALLOWED {line}")
        failed = failed or bool(problems)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
