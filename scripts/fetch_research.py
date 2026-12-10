"""Download the open-access literature listed in docs/research_manifest.yaml.

- `pmcid`   -> PDF, JATS XML and plain text from the PMC Open Access S3 bucket
               (official and meant for programmatic download).
- `pdf_url` -> the PDF itself; the response must really be a PDF.
- `access: web` -> an HTML snapshot in research/web/.

Files go to D:\\TanCare_app\\research (outside Git; copyrighted). A fetch log with SHA-256 sums is
written next to them. Sites that answer with a bot challenge are reported, never worked around:
those items go to docs/HUMAN_TASKS.md for a person to download in a browser.

Usage:
    uv run python scripts/fetch_research.py [--research-dir D:/TanCare_app/research] [--only ID ...]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import urllib.error
import urllib.request
from collections.abc import Callable, Iterator
from dataclasses import asdict, dataclass
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import yaml

REPO = Path(__file__).resolve().parents[1]
MANIFEST = REPO / "docs" / "research_manifest.yaml"
DEFAULT_RESEARCH_DIR = REPO.parent / "research"
PMC_BUCKET = "https://pmc-oa-opendata.s3.amazonaws.com"
USER_AGENT = "tancare-research-fetch/0.1 (+https://github.com/WEICHENG28/TanCare)"
PMC_FORMATS = ("pdf", "xml", "txt", "json")

Fetcher = Callable[[str], bytes]


class FetchError(Exception):
    """A download failed; `blocked` marks bot challenges and access denials."""

    def __init__(self, message: str, *, blocked: bool = False) -> None:
        super().__init__(message)
        self.blocked = blocked


@dataclass
class Result:
    id: str
    status: str  # ok | blocked | error | skipped
    source: str
    files: dict[str, str]  # file name -> sha256
    message: str = ""


def http_get(url: str) -> bytes:  # pragma: no cover - real network
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})  # noqa: S310
    try:
        with urllib.request.urlopen(request, timeout=60) as response:  # noqa: S310
            if response.status != 200:  # e.g. 202 = JavaScript challenge
                msg = f"HTTP {response.status} from {url}"
                raise FetchError(msg, blocked=True)
            body: bytes = response.read()
            return body
    except urllib.error.HTTPError as exc:
        raise FetchError(
            f"HTTP {exc.code} from {url}", blocked=exc.code in {401, 403, 429}
        ) from exc
    except (urllib.error.URLError, TimeoutError, OSError) as exc:
        raise FetchError(f"{type(exc).__name__}: {exc} ({url})") from exc


def iter_items(manifest: dict[str, Any]) -> Iterator[dict[str, Any]]:
    for section in manifest.values():
        if isinstance(section, list):
            yield from (item for item in section if isinstance(item, dict) and "id" in item)


def latest_pmc_version(pmcid: str, fetch: Fetcher) -> str:
    """Return e.g. 'PMC7279133.2' for the newest version present in the bucket."""
    listing = fetch(f"{PMC_BUCKET}/?list-type=2&prefix={pmcid}.").decode("utf-8")
    versions = {int(v) for v in re.findall(rf"<Key>{pmcid}\.(\d+)/", listing)}
    if not versions:
        msg = f"{pmcid} is not in the PMC Open Access bucket"
        raise FetchError(msg)
    return f"{pmcid}.{max(versions)}"


def looks_like_pdf(body: bytes) -> bool:
    return body.lstrip()[:5] == b"%PDF-"


def sha256(body: bytes) -> str:
    return hashlib.sha256(body).hexdigest()


def fetch_pmc(item: dict[str, Any], out_dir: Path, fetch: Fetcher) -> Result:
    item_id = str(item["id"])
    versioned = latest_pmc_version(str(item["pmcid"]), fetch)
    files: dict[str, str] = {}
    for ext in PMC_FORMATS:
        body = fetch(f"{PMC_BUCKET}/{versioned}/{versioned}.{ext}")
        if ext == "pdf" and not looks_like_pdf(body):
            msg = f"{versioned}.pdf is not a PDF"
            raise FetchError(msg)
        name = f"{item_id}.meta.json" if ext == "json" else f"{item_id}.{ext}"
        (out_dir / name).write_bytes(body)
        files[name] = sha256(body)
    return Result(item_id, "ok", f"{PMC_BUCKET}/{versioned}/", files)


def fetch_pdf(item: dict[str, Any], out_dir: Path, fetch: Fetcher) -> Result:
    item_id, url = str(item["id"]), str(item["pdf_url"])
    body = fetch(url)
    if not looks_like_pdf(body):
        msg = f"response from {url} is not a PDF (bot challenge or landing page)"
        raise FetchError(msg, blocked=True)
    name = f"{item_id}.pdf"
    (out_dir / name).write_bytes(body)
    return Result(item_id, "ok", url, {name: sha256(body)})


def fetch_web(item: dict[str, Any], out_dir: Path, fetch: Fetcher) -> Result:
    item_id, url = str(item["id"]), str(item["url"])
    body = fetch(url)
    name = f"{item_id}.html"
    (out_dir / name).write_bytes(body)
    return Result(item_id, "ok", url, {name: sha256(body)})


def fetch_item(item: dict[str, Any], research_dir: Path, fetch: Fetcher) -> Result:
    item_id, access = str(item["id"]), item.get("access")
    papers, web = research_dir / "papers", research_dir / "web"
    try:
        if access == "open" and item.get("pmcid"):
            return fetch_pmc(item, papers, fetch)
        if access == "open" and item.get("pdf_url"):
            return fetch_pdf(item, papers, fetch)
        if access == "web":
            return fetch_web(item, web, fetch)
    except FetchError as exc:
        status = "blocked" if exc.blocked else "error"
        source = str(item.get("pdf_url") or item.get("pmcid") or item.get("url"))
        return Result(item_id, status, source, {}, str(exc))
    reason = {
        "paywalled": "paywalled: abstract-level notes only",
        "request": "needs an application form",
    }.get(str(access), "no pmcid or pdf_url (dataset, fetched in Phase 1)")
    return Result(item_id, "skipped", str(item.get("url", "")), {}, reason)


def run(
    manifest_path: Path,
    research_dir: Path,
    fetch: Fetcher,
    only: set[str] | None = None,
) -> list[Result]:
    manifest = yaml.safe_load(manifest_path.read_text(encoding="utf-8"))
    for sub in ("papers", "web"):
        (research_dir / sub).mkdir(parents=True, exist_ok=True)
    results = [
        fetch_item(item, research_dir, fetch)
        for item in iter_items(manifest)
        if only is None or item["id"] in only
    ]
    log = {
        "fetched_at": datetime.now(UTC).isoformat(timespec="seconds"),
        "manifest": str(manifest_path),
        "results": [asdict(r) for r in results],
    }
    (research_dir / "fetch_log.json").write_text(json.dumps(log, indent=2), encoding="utf-8")
    return results


def main(argv: list[str] | None = None, fetch: Fetcher = http_get) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--manifest", type=Path, default=MANIFEST)
    parser.add_argument("--research-dir", type=Path, default=DEFAULT_RESEARCH_DIR)
    parser.add_argument("--only", nargs="*", help="limit to these manifest ids")
    args = parser.parse_args(argv)

    results = run(args.manifest, args.research_dir, fetch, set(args.only) if args.only else None)
    for r in results:
        print(f"{r.status:8} {r.id:34} {r.message or ', '.join(r.files)}")
    counts = {s: sum(r.status == s for r in results) for s in ("ok", "blocked", "error", "skipped")}
    print(" ".join(f"{k}={v}" for k, v in counts.items()))
    return 1 if counts["error"] else 0


if __name__ == "__main__":
    sys.exit(main())
