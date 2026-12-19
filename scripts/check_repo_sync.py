#!/usr/bin/env python3
"""Verify Breathnote repository invariants for CI:
1. Version parity across pubspec.yaml, lib/src/version.dart, and docs/PRD.md.
2. Exact parity between .github/workflows/ios.yml and scripts/ci/ios.yml.
"""

from __future__ import annotations

import argparse
import difflib
import pathlib
import re
import sys


def check_version_parity(root: pathlib.Path) -> list[str]:
    errors: list[str] = []

    pubspec_path = root / "pubspec.yaml"
    version_dart_path = root / "lib" / "src" / "version.dart"
    prd_path = root / "docs" / "PRD.md"

    pubspec_text = pubspec_path.read_text(encoding="utf-8")
    pubspec_match = re.search(
        r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)\s*$",
        pubspec_text,
        flags=re.MULTILINE,
    )
    if not pubspec_match:
        return [
            f"Could not parse 'version: X.Y.Z+N' from {pubspec_path.relative_to(root)}"
        ]

    expected_name, expected_build = pubspec_match.group(1), pubspec_match.group(2)
    expected_full = f"v{expected_name}+{expected_build}"

    # 1. Check lib/src/version.dart
    version_dart_text = version_dart_path.read_text(encoding="utf-8")
    dart_name_match = re.search(
        r"kAppVersionName\s*=\s*String\.fromEnvironment\([^)]*defaultValue:\s*'([^']+)'",
        version_dart_text,
        flags=re.DOTALL,
    )
    dart_build_match = re.search(
        r"kAppBuildNumber\s*=\s*int\.fromEnvironment\([^)]*defaultValue:\s*([0-9]+)",
        version_dart_text,
        flags=re.DOTALL,
    )
    if not dart_name_match:
        errors.append(
            f"Could not parse kAppVersionName defaultValue from {version_dart_path.relative_to(root)}"
        )
    elif dart_name_match.group(1) != expected_name:
        errors.append(
            f"Version name mismatch: pubspec.yaml has '{expected_name}', "
            f"but lib/src/version.dart kAppVersionName defaults to '{dart_name_match.group(1)}'"
        )

    if not dart_build_match:
        errors.append(
            f"Could not parse kAppBuildNumber defaultValue from {version_dart_path.relative_to(root)}"
        )
    elif dart_build_match.group(1) != expected_build:
        errors.append(
            f"Build number mismatch: pubspec.yaml has '+{expected_build}', "
            f"but lib/src/version.dart kAppBuildNumber defaults to '{dart_build_match.group(1)}'"
        )

    # 2. Check docs/PRD.md header progress line
    prd_text = prd_path.read_text(encoding="utf-8")
    header_line = next(
        (line for line in prd_text.splitlines()[:20] if "**文档版本**" in line),
        None,
    )
    if header_line is None:
        errors.append("Could not locate '**文档版本**' header line in docs/PRD.md")
    else:
        header_versions = re.findall(r"`(v[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)`", header_line)
        if expected_full not in header_versions:
            found = ", ".join(header_versions) if header_versions else "<none>"
            errors.append(
                f"docs/PRD.md header version mismatch: expected `{expected_full}`, found {found}"
            )

    # 3. Check docs/PRD.md milestone table (latest versioned milestone row)
    milestone_idx = prd_text.find("## 5.")
    if milestone_idx == -1:
        errors.append("Could not locate '## 5.' milestone section in docs/PRD.md")
    else:
        milestone_section = prd_text[milestone_idx:]
        table_versions: list[str] = []
        for line in milestone_section.splitlines():
            if line.lstrip().startswith("|"):
                first_cell = line.split("|")[1] if len(line.split("|")) > 1 else ""
                table_versions.extend(
                    re.findall(r"`(v[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)`", first_cell)
                )
        if not table_versions:
            errors.append(
                "Could not locate any versioned milestone rows (`vX.Y.Z+N`) in docs/PRD.md"
            )
        elif table_versions[-1] != expected_full:
            errors.append(
                f"docs/PRD.md milestone table mismatch: expected latest milestone to be "
                f"`{expected_full}`, found `{table_versions[-1]}`"
            )

    if not errors:
        print(
            f"OK: Version parity verified ({expected_full}) across "
            "pubspec.yaml, lib/src/version.dart, and docs/PRD.md"
        )
    return errors


def check_ios_workflow_mirror(root: pathlib.Path) -> list[str]:
    workflow_path = root / ".github" / "workflows" / "ios.yml"
    mirror_path = root / "scripts" / "ci" / "ios.yml"

    if not workflow_path.is_file():
        return [f"Missing workflow file: {workflow_path.relative_to(root)}"]
    if not mirror_path.is_file():
        return [f"Missing workflow mirror file: {mirror_path.relative_to(root)}"]

    workflow_bytes = workflow_path.read_bytes()
    mirror_bytes = mirror_path.read_bytes()
    if workflow_bytes != mirror_bytes:
        diff = "".join(
            difflib.unified_diff(
                workflow_bytes.decode("utf-8", errors="replace").splitlines(keepends=True),
                mirror_bytes.decode("utf-8", errors="replace").splitlines(keepends=True),
                fromfile=".github/workflows/ios.yml",
                tofile="scripts/ci/ios.yml",
            )
        )
        return [
            ".github/workflows/ios.yml and scripts/ci/ios.yml are out of sync. "
            "Copy .github/workflows/ios.yml to scripts/ci/ios.yml.\n" + diff
        ]

    print("OK: .github/workflows/ios.yml and scripts/ci/ios.yml are identical")
    return []


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Breathnote repo sync invariants.")
    parser.add_argument(
        "--root",
        type=pathlib.Path,
        default=pathlib.Path(__file__).resolve().parent.parent,
        help="Repository root directory.",
    )
    args = parser.parse_args()
    root = args.root.resolve()

    errors = check_version_parity(root) + check_ios_workflow_mirror(root)
    if errors:
        for err in errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
