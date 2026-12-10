"""Draw the 10 % human spot-check sample of evidence facts (docs/ML_PIPELINE.md section 1).

The sample is deterministic (fixed seed over the sorted fact ids), so re-running it gives the same
list until facts are added or removed. When the PDFs are available locally, the script also lists
the PDF pages on which the value appears, to speed up checking.

Usage:
    uv run python scripts/make_spot_check.py [--fraction 0.1] [--seed 20261210]
        [--papers D:/TanCare_app/research/papers] [--out clinical/evidence/SPOT_CHECK.md]
"""

from __future__ import annotations

import argparse
import math
import random
import re
import sys
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import yaml

REPO = Path(__file__).resolve().parents[1]
DEFAULT_PAPERS = REPO.parent / "research" / "papers"
DEFAULT_SEED = 20261210

PageTexts = Callable[[Path], list[str]]


@dataclass(frozen=True)
class Fact:
    source_id: str
    url: str
    id: str
    statement: str
    value: Any
    unit: str
    location: str
    checked_by: str | None


def load_facts(evidence_dir: Path) -> list[Fact]:
    facts = []
    for path in sorted(evidence_dir.glob("*.yaml")):
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
        facts += [
            Fact(
                data["source_id"],
                data["url"],
                f["id"],
                f["statement"],
                f["value"],
                f["unit"],
                f["location"],
                f.get("checked_by"),
            )
            for f in data["facts"]
        ]
    return sorted(facts, key=lambda f: f.id)


def sample(facts: list[Fact], fraction: float, seed: int) -> list[Fact]:
    """At least one fact; ceil(fraction * n) otherwise. Facts with a null value are skipped."""
    numeric = [f for f in facts if f.value is not None]
    if not numeric:
        return []
    k = min(len(numeric), max(1, math.ceil(fraction * len(numeric))))
    return sorted(
        random.Random(seed).sample(  # noqa: S311 - reproducible sampling, not crypto
            numeric, k
        ),
        key=lambda f: (f.source_id, f.id),
    )


def value_strings(value: Any) -> list[str]:
    """Spellings of a value as it may appear in a PDF: 2.0 -> ['2.0', '2.00', '2']."""
    values = value if isinstance(value, list) else [value]
    spellings: list[str] = []
    for v in values:
        if isinstance(v, float):
            spellings += [repr(v), f"{v:.2f}"]
            if v.is_integer():
                spellings.append(str(int(v)))
        else:
            spellings.append(str(v))
    return list(dict.fromkeys(spellings))


def find_pages(pages: list[str], value: Any) -> list[int]:
    """1-based pages on which every component of the value appears as a whole number token."""
    wanted = value if isinstance(value, list) else [value]
    hits = []
    for number, text in enumerate(pages, 1):
        if all(
            any(re.search(rf"(?<![\d.]){re.escape(s)}(?![\d])", text) for s in value_strings(v))
            for v in wanted
        ):
            hits.append(number)
    return hits


def pypdf_pages(pdf: Path) -> list[str]:  # pragma: no cover - needs real PDFs
    from pypdf import PdfReader  # noqa: PLC0415 - optional, only when PDFs exist

    return [page.extract_text() or "" for page in PdfReader(pdf).pages]


def render(
    chosen: list[Fact], total: int, seed: int, papers: Path | None, read_pages: PageTexts
) -> str:
    lines = [
        "# 證據表抽查清單（B6）",
        "",
        f"由 `scripts/make_spot_check.py` 產生：從 {total} 個有數值的事實中，"
        f"以固定種子 {seed} 抽出 {len(chosen)} 個（10%）。",
        "",
        "核對方式：打開原文，到「位置」欄或「PDF 頁碼」欄找到數字，確認數值、單位與描述都正確。",
        "正確就在對應的 `clinical/evidence/<source_id>.yaml`，"
        "把該事實的 `checked_by` 填上你的代號；",
        "不正確就在 PR 或 issue 說明，由 agent 修正後重新抽查。",
        "",
        "| # | 來源 | 事實 ID | 數值 | 描述 | 位置 | PDF 頁碼 | 已核對 |",
        "| --- | --- | --- | --- | --- | --- | --- | --- |",
    ]
    cache: dict[str, list[str] | None] = {}
    for i, fact in enumerate(chosen, 1):
        pages_cell = "—"
        if papers is not None:
            pdf = papers / f"{fact.source_id}.pdf"
            if fact.source_id not in cache:
                cache[fact.source_id] = read_pages(pdf) if pdf.is_file() else None
            texts = cache[fact.source_id]
            if texts is None:
                pages_cell = "無本機 PDF"
            else:
                hits = find_pages(texts, fact.value)
                pages_cell = ", ".join(map(str, hits[:5])) if hits else "未自動找到"
        value = f"{fact.value} {fact.unit}"
        checked = fact.checked_by or ""
        statement = fact.statement.replace("|", "/")
        lines.append(
            f"| {i} | [{fact.source_id}]({fact.url}) | `{fact.id}` | {value} | {statement} "
            f"| {fact.location} | {pages_cell} | {checked} |"
        )
    return "\n".join(lines) + "\n"


def main(argv: list[str] | None = None, read_pages: PageTexts = pypdf_pages) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--evidence", type=Path, default=REPO / "clinical" / "evidence")
    parser.add_argument("--papers", type=Path, default=DEFAULT_PAPERS)
    parser.add_argument("--fraction", type=float, default=0.1)
    parser.add_argument("--seed", type=int, default=DEFAULT_SEED)
    parser.add_argument(
        "--out", type=Path, default=REPO / "clinical" / "evidence" / "SPOT_CHECK.md"
    )
    args = parser.parse_args(argv)

    facts = load_facts(args.evidence)
    numeric_total = sum(f.value is not None for f in facts)
    chosen = sample(facts, args.fraction, args.seed)
    papers = args.papers if args.papers.is_dir() else None
    args.out.write_text(
        render(chosen, numeric_total, args.seed, papers, read_pages), encoding="utf-8"
    )
    print(f"wrote {args.out} with {len(chosen)} of {numeric_total} facts")
    return 0


if __name__ == "__main__":
    sys.exit(main())
