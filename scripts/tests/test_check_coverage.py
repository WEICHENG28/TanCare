from pathlib import Path

import check_coverage as cc
import pytest

LCOV = r"""SF:lib\app.dart
DA:1,1
DA:2,0
end_of_record
SF:lib/l10n/gen/app_localizations.dart
DA:1,0
DA:2,0
end_of_record
SF:lib/core/locales.dart
DA:1,3
DA:2,1
end_of_record
SF:lib/app.dart
DA:2,4
end_of_record
"""


def test_parse_normalizes_paths_and_merges_records() -> None:
    files = {f.path: f for f in cc.parse_lcov(LCOV)}
    assert set(files) == {
        "lib/app.dart",
        "lib/l10n/gen/app_localizations.dart",
        "lib/core/locales.dart",
    }
    assert files["lib/app.dart"].lines == {1: 1, 2: 4}


def test_parse_rejects_da_outside_source_file() -> None:
    with pytest.raises(ValueError, match="outside"):
        cc.parse_lcov("DA:1,1\n")


def test_exclude_glob_removes_generated_files() -> None:
    files = cc.select(cc.parse_lcov(LCOV), ["lib/l10n/gen/*"])
    assert [f.path for f in files] == ["lib/app.dart", "lib/core/locales.dart"]
    assert cc.percentage(files) == 100.0


def test_percentage_counts_every_instrumented_line() -> None:
    assert cc.percentage(cc.parse_lcov(LCOV)) == pytest.approx(100 * 4 / 6)


def test_percentage_of_nothing_is_full() -> None:
    assert cc.percentage([]) == 100.0


def test_report_lists_missed_lines() -> None:
    passed, report = cc.format_report(cc.parse_lcov(LCOV), 80)
    assert not passed
    assert "lib/l10n/gen/app_localizations.dart: 0/2 lines, missed 1, 2" in report
    assert report.endswith("FAIL")


def test_report_truncates_long_missed_lists() -> None:
    text = "SF:a.dart\n" + "".join(f"DA:{i},0\n" for i in range(1, 30)) + "end_of_record\n"
    _, report = cc.format_report(cc.parse_lcov(text), 0)
    assert "..." in report


def write(tmp_path: Path, text: str) -> Path:
    path = tmp_path / "lcov.info"
    path.write_text(text, encoding="utf-8")
    return path


def test_main_passes_and_fails_on_threshold(tmp_path: Path) -> None:
    path = write(tmp_path, LCOV)
    assert cc.main([str(path), "--min", "60"]) == 0
    assert cc.main([str(path), "--min", "80"]) == 1
    assert cc.main([str(path), "--min", "100", "--exclude", "lib/l10n/gen/*"]) == 0


def test_main_missing_file(tmp_path: Path) -> None:
    assert cc.main([str(tmp_path / "nope.info"), "--min", "80"]) == 2


def test_main_refuses_empty_selection(tmp_path: Path) -> None:
    path = write(tmp_path, LCOV)
    assert cc.main([str(path), "--min", "0", "--exclude", "*.dart"]) == 2
