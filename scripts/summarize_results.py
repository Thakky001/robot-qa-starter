"""Print a compact Robot Framework summary for CI logs and evidence.

Run from the repository root after `rebot` has created
`results/combined/output.xml`.
"""
from pathlib import Path

from robot.api import ExecutionResult


def main() -> int:
    output = Path("results/combined/output.xml")
    if not output.exists():
        print(f"Combined output not found: {output}")
        return 1

    result = ExecutionResult(str(output))
    stats = result.statistics.total
    print(
        "COMBINED TOTAL: "
        f"pass={stats.passed} fail={stats.failed} skip={stats.skipped}"
    )

    failed = [test.longname for test in result.suite.all_tests if test.status == "FAIL"]
    for name in failed:
        print(f"FAILED: {name}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
