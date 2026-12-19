#!/usr/bin/env python3
"""Parse Xcode cross-worktree CAS cache hit metrics and enforce a minimum threshold."""

from __future__ import annotations

import argparse
import os
import pathlib
import re
import sys


def parse_cas_metrics(log_text: str) -> tuple[float | None, list[str]]:
    metrics = re.findall(
        r"note:\s*(\d+)\s*hits\s*/\s*(\d+)\s*cacheable tasks\s*\((\d+(?:\.\d+)?)%\)",
        log_text,
    )
    hits = len(
        re.findall(
            r"cache hit|replay output (?:from|file)",
            log_text,
            flags=re.IGNORECASE,
        )
    )
    misses = len(re.findall(r"cache miss", log_text, flags=re.IGNORECASE))
    total = hits + misses
    remarks_pct = (hits * 100.0 / total) if total > 0 else None

    details: list[str] = []
    measured_pct: float | None = None

    if metrics:
        m_hits_s, m_total_s, m_pct_s = metrics[-1]
        m_hits, m_total, m_pct = int(m_hits_s), int(m_total_s), float(m_pct_s)
        details.append(
            f"- **Xcode CompilationCacheMetrics (Worktree B)**: **{m_hits} / {m_total} cacheable tasks ({m_pct:.1f}%)**"
        )
        if m_total > 0:
            measured_pct = m_pct

    if total > 0 and remarks_pct is not None:
        details.append(
            f"- **Diagnostic Remarks Hits**: **{hits} / {total} ({remarks_pct:.1f}%)** (misses: {misses})"
        )
        if measured_pct is None:
            measured_pct = remarks_pct

    return measured_pct, details


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Verify cross-worktree CAS hit rate meets minimum threshold."
    )
    parser.add_argument(
        "--log",
        required=True,
        type=pathlib.Path,
        help="Path to Worktree B Xcode build log.",
    )
    parser.add_argument(
        "--min-hit-rate",
        type=float,
        default=float(os.environ.get("BREATHNOTE_MIN_CAS_HIT_RATE", "80.0")),
        help="Minimum acceptable CAS hit rate percentage (0-100).",
    )
    args = parser.parse_args()

    if not (0.0 <= args.min_hit_rate <= 100.0):
        print(
            f"ERROR: --min-hit-rate must be between 0 and 100 (got {args.min_hit_rate})",
            file=sys.stderr,
        )
        return 1

    log_text = args.log.read_text(encoding="utf-8", errors="replace")
    measured_pct, metric_lines = parse_cas_metrics(log_text)

    summary_lines = [
        "### iOS Cross-Worktree CAS Cache Summary",
        f"- **Commit**: `{os.environ.get('GITHUB_SHA', '')}`",
        f"- **Worktree A DerivedData**: `{os.environ.get('GITHUB_WORKSPACE', '')}/build/ios-derived-data`",
        f"- **Worktree B DerivedData**: `{os.environ.get('BREATHNOTE_DERIVED_DATA_DIR', '')}`",
        f"- **Global Shared CAS**: `{os.environ.get('BREATHNOTE_CAS_CACHE_DIR', '')}`",
        f"- **Required Minimum Hit Rate**: **{args.min_hit_rate:.1f}%**",
        *metric_lines,
    ]
    report = "\n".join(summary_lines) + "\n"
    print(report)

    summary_file = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_file:
        with open(summary_file, "a", encoding="utf-8") as handle:
            handle.write(report)

    if measured_pct is None:
        print(
            "ERROR: No Xcode CompilationCacheMetrics or CAS diagnostic remarks were found in Worktree B build log.",
            file=sys.stderr,
        )
        return 1

    if measured_pct < args.min_hit_rate:
        print(
            f"ERROR: Cross-worktree CAS hit rate {measured_pct:.1f}% is below the required minimum {args.min_hit_rate:.1f}%.",
            file=sys.stderr,
        )
        return 1

    print(
        f"OK: Cross-worktree CAS hit rate {measured_pct:.1f}% meets minimum threshold {args.min_hit_rate:.1f}%."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
