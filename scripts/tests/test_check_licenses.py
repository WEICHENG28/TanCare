import json
from pathlib import Path

import check_licenses as cl
import pytest

MIT = "Permission is hereby granted, free of charge, to any person obtaining a copy"
BSD2 = "Redistribution and use in source and binary forms, with or without modification"
BSD3 = BSD2 + "\nNeither the name of Google Inc. nor the names of its contributors"
APACHE = "Apache License\n   Version 2.0, January 2004"


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        (MIT, "MIT"),
        (BSD2, "BSD-2-Clause"),
        (BSD3, "BSD-3-Clause"),
        (APACHE, "Apache-2.0"),
        ("GNU GENERAL PUBLIC LICENSE Version 3", "GPL"),
        ("GNU LESSER GENERAL PUBLIC LICENSE", "LGPL"),
        ("GNU AFFERO GENERAL PUBLIC LICENSE", "AGPL"),
        ("Mozilla Public License Version 2.0", "MPL-2.0"),
        ("All rights reserved.", "UNKNOWN"),
    ],
)
def test_classify(text: str, expected: str) -> None:
    assert cl.classify(text) == expected


def test_mpl2_is_not_mistaken_for_agpl() -> None:
    mpl = (
        "Mozilla Public License Version 2.0\n==================================\n"
        '1.13. "Secondary License" means either the GNU General Public License, '
        "Version 2.0, the GNU Lesser General Public License, Version 2.1, the GNU "
        "Affero General Public License, Version 3.0, or any later versions."
    )
    assert cl.classify(mpl) == "MPL-2.0"
    assert cl.classify("Mozilla Public License, version 1.1") == "MPL"


def test_copyleft_wins_over_permissive_text() -> None:
    assert cl.classify(MIT + "\nGNU GENERAL PUBLIC LICENSE") == "GPL"


def make_project(tmp_path: Path, packages: dict[str, str | None]) -> Path:
    """Create a fake project with one package per entry; value None means no license file."""
    project = tmp_path / "app"
    (project / ".dart_tool").mkdir(parents=True)
    entries = [{"name": "app", "rootUri": "../"}]
    for name, text in packages.items():
        root = tmp_path / "pub" / name
        root.mkdir(parents=True)
        if text is not None:
            (root / "LICENSE").write_text(text, encoding="utf-8")
        entries.append({"name": name, "rootUri": root.as_uri()})
    config = {"configVersion": 2, "packages": entries}
    (project / ".dart_tool" / "package_config.json").write_text(json.dumps(config), "utf-8")
    return project


def test_package_roots_handles_file_and_relative_uris(tmp_path: Path) -> None:
    project = make_project(tmp_path, {"a": MIT})
    roots = cl.package_roots(project)
    assert roots["app"].resolve() == project.resolve()
    assert roots["a"].resolve() == (tmp_path / "pub" / "a").resolve()


def test_main_passes_for_permissive_licenses(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    project = make_project(tmp_path, {"a": MIT, "b": BSD3, "c": APACHE})
    exceptions = tmp_path / "none.json"
    assert cl.main([str(project), "--exceptions", str(exceptions), "--verbose"]) == 0
    out = capsys.readouterr().out
    assert "4 packages checked, 0 problem(s)" in out
    assert "a: MIT" in out


def test_main_fails_for_gpl_and_missing(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    project = make_project(tmp_path, {"bad": "GNU GENERAL PUBLIC LICENSE", "nolicense": None})
    exceptions = tmp_path / "none.json"
    assert cl.main([str(project), "--exceptions", str(exceptions)]) == 1
    out = capsys.readouterr().out
    assert "NOT ALLOWED bad: GPL" in out
    assert "NOT ALLOWED nolicense: MISSING" in out


def test_exception_with_reason_allows_package(tmp_path: Path) -> None:
    project = make_project(tmp_path, {"sdkpkg": None})
    exceptions = tmp_path / "exceptions.json"
    exceptions.write_text(
        json.dumps({"packages": {"sdkpkg": {"reason": "Part of the Flutter SDK (BSD-3-Clause)."}}}),
        encoding="utf-8",
    )
    assert cl.main([str(project), "--exceptions", str(exceptions)]) == 0


@pytest.mark.parametrize(
    ("content", "error"),
    [
        ({"packages": []}, TypeError),
        ({"packages": {"x": {"reason": "  "}}}, ValueError),
        ({"packages": {"x": "BSD"}}, ValueError),
    ],
)
def test_bad_exceptions_file_is_rejected(
    tmp_path: Path, content: object, error: type[Exception]
) -> None:
    path = tmp_path / "exceptions.json"
    path.write_text(json.dumps(content), encoding="utf-8")
    with pytest.raises(error):
        cl.load_exceptions(path)
