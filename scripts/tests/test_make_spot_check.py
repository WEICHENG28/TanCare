from pathlib import Path

import make_spot_check as ms
import pytest

REPO = Path(__file__).resolve().parents[2]


def fact(i: int, value: object = 1.0) -> ms.Fact:
    return ms.Fact(
        "src", "https://x", f"f.{i:03d}", "stmt | pipe", value, "percent", "Table 1", None
    )


def test_sample_is_deterministic_and_ten_percent() -> None:
    facts = [fact(i) for i in range(35)] + [fact(99, None)]
    first = ms.sample(facts, 0.1, 1)
    assert len(first) == 4  # ceil(0.1 * 35); null values excluded
    assert first == ms.sample(facts, 0.1, 1)
    assert all(f.value is not None for f in first)


def test_sample_edge_cases() -> None:
    assert ms.sample([fact(1, None)], 0.1, 1) == []
    assert len(ms.sample([fact(1)], 0.1, 1)) == 1


@pytest.mark.parametrize(
    ("value", "expected"),
    [(2.0, ["2.0", "2.00", "2"]), (4.97, ["4.97"]), (28, ["28"]), ([5, 10], ["5", "10"])],
)
def test_value_strings(value: object, expected: list[str]) -> None:
    assert ms.value_strings(value) == expected


def test_find_pages_matches_whole_numbers_only() -> None:
    pages = ["value 16.0 here", "116.05 and 3.16", "range 5 to 10", "2.00 kg"]
    assert ms.find_pages(pages, 16.0) == [1]
    assert ms.find_pages(pages, [5, 10]) == [3]
    assert ms.find_pages(pages, 2.0) == [4]
    assert ms.find_pages(pages, 99) == []


def test_render_with_and_without_pdfs(tmp_path: Path) -> None:
    (tmp_path / "src.pdf").write_bytes(b"%PDF")
    chosen = [fact(1, 7.5), fact(2, 8.0)]
    text = ms.render(chosen, 20, 1, tmp_path, lambda p: ["has 7.5", "nothing"])
    assert "| 1, " not in text
    assert "| 1 | [src](https://x) | `f.001` | 7.5 percent | stmt / pipe | Table 1 | 1 |" in text
    assert "未自動找到" in text
    assert "無本機 PDF" in ms.render([fact(1)], 1, 1, tmp_path / "none", lambda p: [])
    assert "| — |" in ms.render([fact(1)], 1, 1, None, lambda p: [])


def test_main_writes_file_for_repository_evidence(tmp_path: Path) -> None:
    out = tmp_path / "SPOT.md"
    code = ms.main(
        ["--out", str(out), "--papers", str(tmp_path / "missing")], read_pages=lambda p: []
    )
    assert code == 0
    assert out.read_text(encoding="utf-8").startswith("# 證據表抽查清單")
    assert len(ms.load_facts(REPO / "clinical" / "evidence")) > 100
