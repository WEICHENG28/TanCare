from pathlib import Path

import fetch_research as fr
import pytest

PDF = b"%PDF-1.7 fake"
MANIFEST = """\
epidemiology:
  - id: pmc_item
    url: "https://example.org/a"
    access: open
    pmcid: PMC1
  - id: pdf_item
    url: "https://example.org/b"
    access: open
    pdf_url: "https://example.org/b.pdf"
  - id: blocked_item
    url: "https://example.org/c"
    access: open
    pdf_url: "https://example.org/c.pdf"
  - id: paywalled_item
    url: "https://example.org/d"
    access: paywalled
datasets:
  - id: dataset_item
    url: "https://example.org/e"
    access: open
  - id: request_item
    url: "https://example.org/f"
    access: request
taiwan_context:
  - id: web_item
    url: "https://example.org/web"
    access: web
  - id: broken_web
    url: "https://example.org/down"
    access: web
"""

LISTING = (
    b"<ListBucketResult><Key>PMC1.1/PMC1.1.pdf</Key><Key>PMC1.2/PMC1.2.pdf</Key>"
    b"<Key>PMC1.2/PMC1.2.xml</Key></ListBucketResult>"
)


def fake_fetch(url: str) -> bytes:
    responses = {
        f"{fr.PMC_BUCKET}/?list-type=2&prefix=PMC1.": LISTING,
        f"{fr.PMC_BUCKET}/PMC1.2/PMC1.2.pdf": PDF,
        f"{fr.PMC_BUCKET}/PMC1.2/PMC1.2.xml": b"<article/>",
        f"{fr.PMC_BUCKET}/PMC1.2/PMC1.2.txt": b"text",
        f"{fr.PMC_BUCKET}/PMC1.2/PMC1.2.json": b"{}",
        "https://example.org/b.pdf": PDF,
        "https://example.org/c.pdf": b"<html>challenge</html>",
        "https://example.org/web": b"<html>ok</html>",
    }
    if url == "https://example.org/down":
        raise fr.FetchError("timeout")
    return responses[url]


@pytest.fixture
def manifest(tmp_path: Path) -> Path:
    path = tmp_path / "manifest.yaml"
    path.write_text(MANIFEST, encoding="utf-8")
    return path


def test_run_handles_every_access_type(manifest: Path, tmp_path: Path) -> None:
    research = tmp_path / "research"
    results = {r.id: r for r in fr.run(manifest, research, fake_fetch)}

    assert results["pmc_item"].status == "ok"
    assert results["pmc_item"].source.endswith("/PMC1.2/")  # newest version wins
    assert (research / "papers" / "pmc_item.pdf").read_bytes() == PDF
    assert (research / "papers" / "pmc_item.meta.json").is_file()
    assert results["pdf_item"].files == {"pdf_item.pdf": fr.sha256(PDF)}
    assert results["blocked_item"].status == "blocked"
    assert results["paywalled_item"].status == "skipped"
    assert "paywalled" in results["paywalled_item"].message
    assert "dataset" in results["dataset_item"].message
    assert "application" in results["request_item"].message
    assert (research / "web" / "web_item.html").is_file()
    assert results["broken_web"].status == "error"
    assert (research / "fetch_log.json").is_file()


def test_run_only_limits_items(manifest: Path, tmp_path: Path) -> None:
    results = fr.run(manifest, tmp_path / "r", fake_fetch, only={"pdf_item"})
    assert [r.id for r in results] == ["pdf_item"]


def test_missing_pmc_article_is_an_error(tmp_path: Path) -> None:
    def empty(url: str) -> bytes:
        return b"<ListBucketResult></ListBucketResult>"

    item = {"id": "x", "access": "open", "pmcid": "PMC9"}
    result = fr.fetch_item(item, tmp_path, empty)
    assert result.status == "error"
    assert "not in the PMC Open Access bucket" in result.message


def test_pmc_pdf_must_be_a_pdf(tmp_path: Path) -> None:
    def bad_pdf(url: str) -> bytes:
        return LISTING if "list-type" in url else b"not a pdf"

    (tmp_path / "papers").mkdir()
    result = fr.fetch_item({"id": "x", "access": "open", "pmcid": "PMC1"}, tmp_path, bad_pdf)
    assert result.status == "error"


def test_main_exit_codes(
    manifest: Path, tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    args = ["--manifest", str(manifest), "--research-dir", str(tmp_path / "r")]
    assert fr.main(args, fetch=fake_fetch) == 1  # broken_web is an error
    assert "error=1" in capsys.readouterr().out
    assert fr.main([*args, "--only", "pmc_item", "blocked_item"], fetch=fake_fetch) == 0


def test_looks_like_pdf() -> None:
    assert fr.looks_like_pdf(b"  %PDF-1.4")
    assert not fr.looks_like_pdf(b"<html>")
