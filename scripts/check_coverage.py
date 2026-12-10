"""Fail when line coverage in an lcov report is below a threshold.

Used by CI: the app needs >= 80 % and packages/triage_engine needs 100 % (AGENTS.md section 5).

Usage:
    python scripts/check_coverage.py app/coverage/lcov.info --min 80 --exclude "lib/l10n/gen/*"
"""

from __future__ import annotations

import argparse
import fnmatch
import sys
from dataclasses import dataclass, field
from pathlib import Path


@dataclass
class FileCoverage:
    """Line hits for one source file."""

    path: str
    lines: dict[int, int] = field(default_factory=dict)

    @property
    def found(self) -> int:
        return len(self.lines)

    @property
    def hit(self) -> int:
        return sum(1 for hits in self.lines.values() if hits > 0)

    @property
    def missed_lines(self) -> list[int]:
        return sorted(line for line, hits in self.lines.items() if hits == 0)


def normalize(path: str) -> str:
    """Use forward slashes so patterns work on Windows and Linux alike."""
    return path.replace("\\", "/")


def parse_lcov(text: str) -> list[FileCoverage]:
    """Parse the SF/DA records of an lcov tracefile.

    Line hits for the same file appearing in several records are merged.
    """
    files: dict[str, FileCoverage] = {}
    current: FileCoverage | None = None
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith("SF:"):
            path = normalize(line[3:])
            current = files.setdefault(path, FileCoverage(path))
        elif line.startswith("DA:"):
            if current is None:
                msg = f"DA record outside of a source file: {line!r}"
                raise ValueError(msg)
            number, hits, *_ = line[3:].split(",")
            key = int(number)
            current.lines[key] = max(current.lines.get(key, 0), int(hits))
        elif line == "end_of_record":
            current = None
    return list(files.values())


def is_excluded(path: str, patterns: list[str]) -> bool:
    return any(fnmatch.fnmatch(path, normalize(p)) or path.endswith(normalize(p)) for p in patterns)


def select(files: list[FileCoverage], exclude: list[str]) -> list[FileCoverage]:
    return [f for f in files if not is_excluded(f.path, exclude)]


def percentage(files: list[FileCoverage]) -> float:
    found = sum(f.found for f in files)
    if found == 0:
        return 100.0
    return 100.0 * sum(f.hit for f in files) / found


def format_report(files: list[FileCoverage], minimum: float) -> tuple[bool, str]:
    """Return (passed, human-readable report)."""
    total = percentage(files)
    passed = total + 1e-9 >= minimum
    lines = [f"Line coverage: {total:.2f}% (minimum {minimum:.2f}%) over {len(files)} file(s)"]
    for f in sorted(files, key=lambda f: f.path):
        if f.missed_lines:
            shown = ", ".join(str(n) for n in f.missed_lines[:20])
            more = " ..." if len(f.missed_lines) > 20 else ""
            lines.append(f"  {f.path}: {f.hit}/{f.found} lines, missed {shown}{more}")
    lines.append("PASS" if passed else "FAIL")
    return passed, "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("lcov", type=Path, help="path to lcov.info")
    parser.add_argument("--min", type=float, required=True, dest="minimum", help="minimum percent")
    parser.add_argument(
        "--exclude",
        action="append",
        default=[],
        help="glob or path suffix of files to ignore (repeatable)",
    )
    args = parser.parse_args(argv)

    if not args.lcov.is_file():
        print(f"lcov file not found: {args.lcov}", file=sys.stderr)
        return 2
    files = select(parse_lcov(args.lcov.read_text(encoding="utf-8")), args.exclude)
    if not files:
        print("No source files left after exclusions; refusing to pass.", file=sys.stderr)
        return 2
    passed, report = format_report(files, args.minimum)
    print(report)
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
