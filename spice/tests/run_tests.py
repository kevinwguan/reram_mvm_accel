#!/usr/bin/env python3
"""
Sub-block regression test runner for spice/tests/.

Runs each tb_*.sp through ngspice -b, parses .meas results from the log,
and compares them against golden.json.

Usage:
  python run_tests.py                  # Run all tests, check against golden.json
  python run_tests.py --bless          # Run all, overwrite golden.json with current results
  python run_tests.py --filter dac     # Run only tests whose filename contains "dac"
  python run_tests.py --keep-logs      # Don't delete *.log files after parsing
  python run_tests.py --simulator ngspice
  python run_tests.py --exclude _rcx   # Skip tests whose filename contains "_rcx"
  python run_tests.py --use-cache      # Reuse cached results if circuit files unchanged
"""

import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

TESTS_DIR = Path(__file__).resolve().parent
GOLDEN_PATH = TESTS_DIR / "golden.json"
SPECS_PATH = TESTS_DIR / "specs.json"
REPORT_PATH = TESTS_DIR / "coverage_report.md"
CACHE_PATH = TESTS_DIR / "sim_cache.json"

# Default tolerance applied when --bless creates a brand-new entry.
DEFAULT_TOL_ABS = 0.05  # volts

# ANSI colors (no external dep). Disable by setting NO_COLOR=1 in env.
import os
USE_COLOR = sys.stdout.isatty() and not os.environ.get("NO_COLOR")
def _c(s, code):
    return f"\033[{code}m{s}\033[0m" if USE_COLOR else s
def green(s): return _c(s, "32")
def red(s):   return _c(s, "31")
def yellow(s):return _c(s, "33")
def bold(s):  return _c(s, "1")

# Regex matches lines emitted by ngspice .meas, e.g.
#   v_code7              =  3.097531e+00
#   err_at_1v0           = -1.234e-03
MEAS_RE = re.compile(
    r"^\s*([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*([+-]?\d+\.?\d*(?:[eE][+-]?\d+)?)\s*(?:FROM=.*)?$"
)


def hash_file(path: Path) -> str:
    """SHA-256 of a file's contents."""
    h = hashlib.sha256()
    h.update(path.read_bytes())
    return h.hexdigest()


def collect_tb_hashes(tb_path: Path) -> dict[str, str]:
    """Hash the testbench and all its .include/.lib files (first-level only)."""
    hashes: dict[str, str] = {}
    hashes[tb_path.name] = hash_file(tb_path)
    text = tb_path.read_text(errors="replace")
    for line in text.splitlines():
        line = line.strip()
        if line.lower().startswith((".include", ".lib")):
            parts = line.split(None, 1)
            if len(parts) < 2:
                continue
            inc = parts[1].split()[0]  # first token after directive
            inc_path = (tb_path.parent / inc).resolve()
            if inc_path.exists():
                hashes[str(inc_path)] = hash_file(inc_path)
    return hashes


def load_cache() -> dict:
    if not CACHE_PATH.exists():
        return {}
    return json.loads(CACHE_PATH.read_text())


def save_cache(data: dict) -> None:
    CACHE_PATH.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")


def run_ngspice(tb_path: Path, log_path: Path, timeout: int = 600) -> tuple[int, str]:
    """Run ngspice -b on a testbench, capture stdout/stderr, return (rc, combined)."""
    proc = subprocess.run(
        ["ngspice", "-b", "-o", str(log_path), str(tb_path.name)],
        cwd=str(tb_path.parent),
        capture_output=True,
        text=True,
        timeout=timeout,
    )
    return proc.returncode, proc.stdout + proc.stderr


def parse_measurements(log_path: Path) -> dict[str, float]:
    """Extract all .meas results from an ngspice log file."""
    results: dict[str, float] = {}
    if not log_path.exists():
        return results
    text = log_path.read_text(errors="replace")
    for line in text.splitlines():
        m = MEAS_RE.match(line)
        if not m:
            continue
        name = m.group(1)
        # Skip ngspice's "system" output lines that happen to look like assignments.
        if name in {"Date", "OS", "Compiled", "Source", "Title", "Note", "Warning", "Error", "options"}:
            continue
        try:
            results[name] = float(m.group(2))
        except ValueError:
            pass
    return results


def load_golden() -> dict:
    if not GOLDEN_PATH.exists():
        return {}
    return json.loads(GOLDEN_PATH.read_text())


def save_golden(data: dict) -> None:
    GOLDEN_PATH.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")


def check_one(tb_name: str, measured: dict[str, float], golden_entry: dict) -> tuple[bool, list[str]]:
    """Check measurements against a golden entry. Return (ok, list_of_failure_messages)."""
    failures: list[str] = []
    if not golden_entry:
        return False, [f"no golden entry for {tb_name} (run with --bless)"]
    expected = golden_entry.get("measurements", {})
    if not expected:
        return False, [f"empty golden measurements for {tb_name}"]
    tol_abs = golden_entry.get("tolerance_abs")
    tol_pct = golden_entry.get("tolerance_pct")
    if tol_abs is None and tol_pct is None:
        tol_abs = DEFAULT_TOL_ABS

    for name, exp_val in expected.items():
        if name not in measured:
            failures.append(f"missing measurement: {name}")
            continue
        got = measured[name]
        err = abs(got - exp_val)
        if tol_abs is not None and err > tol_abs:
            failures.append(
                f"{name}: measured {got:+.4g}, expected {exp_val:+.4g} "
                f"(|err|={err:.4g} > tol_abs={tol_abs:.4g})"
            )
        elif tol_pct is not None:
            tol = abs(exp_val) * (tol_pct / 100.0)
            if err > tol:
                failures.append(
                    f"{name}: measured {got:+.4g}, expected {exp_val:+.4g} "
                    f"(|err|={err:.4g} > {tol_pct:.2f}% = {tol:.4g})"
                )
    return (len(failures) == 0), failures


def load_specs() -> dict:
    if not SPECS_PATH.exists():
        return {}
    return json.loads(SPECS_PATH.read_text())


def check_specs_one(tb_name: str, measured: dict[str, float], spec_entry: dict) -> list[tuple[str, bool, str]]:
    """Check measurements against per-spec min/max ranges.
    Returns list of (spec_name, pass_bool, detail_string)."""
    rows: list[tuple[str, bool, str]] = []
    for meas_name, info in spec_entry.items():
        spec_name = info.get("spec", meas_name)
        lo = info.get("min", float("-inf"))
        hi = info.get("max", float("inf"))
        if meas_name not in measured:
            rows.append((spec_name, False, f"{meas_name}: NOT MEASURED"))
            continue
        val = measured[meas_name]
        ok = lo <= val <= hi
        detail = f"{meas_name}: measured {val:+.4g}  spec [{lo:+.4g}, {hi:+.4g}]"
        rows.append((spec_name, ok, detail))
    return rows


def write_report(all_spec_results: dict[str, list[tuple[str, bool, str]]]) -> None:
    """Write coverage_report.md grouped by testbench."""
    lines = ["# MVM Spec Coverage Report\n"]
    total_pass = total_fail = 0
    for tb_name in sorted(all_spec_results):
        rows = all_spec_results[tb_name]
        n_p = sum(1 for _, ok, _ in rows if ok)
        n_f = sum(1 for _, ok, _ in rows if not ok)
        total_pass += n_p
        total_fail += n_f
        lines.append(f"\n## {tb_name}  ({n_p}/{n_p+n_f} pass)\n")
        lines.append("| Status | Spec | Detail |")
        lines.append("|--------|------|--------|")
        for spec_name, ok, detail in rows:
            tag = "PASS" if ok else "**FAIL**"
            lines.append(f"| {tag} | {spec_name} | `{detail}` |")
    lines.append(f"\n---\n**Total: {total_pass} pass, {total_fail} fail "
                 f"({total_pass+total_fail} specs checked)**\n")
    REPORT_PATH.write_text("\n".join(lines) + "\n")


def discover_testbenches(filter_str: str | None, exclude_str: str | None = None) -> list[Path]:
    tbs = sorted(TESTS_DIR.glob("tb_*.sp"))
    if filter_str:
        tbs = [tb for tb in tbs if filter_str in tb.name]
    if exclude_str:
        tbs = [tb for tb in tbs if exclude_str not in tb.name]
    return tbs


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--bless", action="store_true",
                   help="Overwrite golden.json with current measurements (use after intentional changes)")
    p.add_argument("--check-specs", action="store_true",
                   help="Check measurements against specs.json (MVM spec compliance)")
    p.add_argument("--report", action="store_true",
                   help="With --check-specs: also write coverage_report.md")
    p.add_argument("--filter", default=None,
                   help="Only run testbenches whose filename contains this substring")
    p.add_argument("--keep-logs", action="store_true",
                   help="Don't delete *.log files after parsing")
    p.add_argument("--exclude", default=None,
                   help="Skip testbenches whose filename contains this substring")
    p.add_argument("--use-cache", action="store_true",
                   help="Reuse cached results when circuit files are unchanged (avoids re-running slow sims)")
    p.add_argument("--timeout", type=int, default=600,
                   help="Per-test timeout in seconds (default 600)")
    p.add_argument("--simulator", default="ngspice", choices=["ngspice"],
                   help="Simulator backend (only ngspice currently supported)")
    args = p.parse_args()

    tbs = discover_testbenches(args.filter, args.exclude)
    if not tbs:
        print(red("No testbenches found"))
        return 1

    golden = load_golden()
    specs = load_specs() if args.check_specs else {}
    # Always start from existing golden so that --bless --filter only updates
    # the matching entries instead of wiping all the others.
    new_golden = dict(golden)

    cache = load_cache() if args.use_cache else {}
    new_cache = dict(cache)

    results: list[tuple[str, str, list[str], int]] = []  # (name, status, failures, n_meas)
    all_measured: dict[str, dict[str, float]] = {}  # tb_name -> measurements (for --check-specs)
    for tb in tbs:
        log_path = tb.with_suffix(".log")

        # Check cache: skip sim if circuit files unchanged
        if args.use_cache:
            tb_hashes = collect_tb_hashes(tb)
            cached = cache.get(tb.name, {})
            if cached.get("hashes") == tb_hashes and cached.get("measurements"):
                print(f"  cached  {tb.name} (circuit unchanged)", flush=True)
                measured = cached["measurements"]
                all_measured[tb.name] = measured
                if args.bless:
                    existing_entry = golden.get(tb.name, {})
                    tol_abs = existing_entry.get("tolerance_abs")
                    tol_pct = existing_entry.get("tolerance_pct")
                    entry: dict = {"measurements": measured}
                    if tol_abs is not None:
                        entry["tolerance_abs"] = tol_abs
                    elif tol_pct is not None:
                        entry["tolerance_pct"] = tol_pct
                    else:
                        entry["tolerance_abs"] = DEFAULT_TOL_ABS
                    new_golden[tb.name] = entry
                    results.append((tb.name, "BLESS", [], len(measured)))
                else:
                    ok, failures = check_one(tb.name, measured, golden.get(tb.name, {}))
                    results.append((tb.name, "PASS" if ok else "FAIL", failures, len(measured)))
                continue

        print(f"  running {tb.name}...", flush=True)
        rc, out = run_ngspice(tb, log_path, timeout=args.timeout)
        if rc != 0:
            results.append((tb.name, "ERROR", [f"ngspice exited with code {rc}", out[-2000:]], 0))
            continue

        measured = parse_measurements(log_path)
        if not measured:
            results.append((tb.name, "ERROR", ["no .meas results parsed from log"], 0))
            continue

        # Update cache with hashes and results
        if args.use_cache:
            new_cache[tb.name] = {"hashes": collect_tb_hashes(tb), "measurements": {k: v for k, v in measured.items()}}

        all_measured[tb.name] = measured

        if args.bless:
            existing_entry = golden.get(tb.name, {})
            tol_abs = existing_entry.get("tolerance_abs")
            tol_pct = existing_entry.get("tolerance_pct")
            entry: dict = {"measurements": measured}
            if tol_abs is not None:
                entry["tolerance_abs"] = tol_abs
            elif tol_pct is not None:
                entry["tolerance_pct"] = tol_pct
            else:
                entry["tolerance_abs"] = DEFAULT_TOL_ABS
            new_golden[tb.name] = entry
            results.append((tb.name, "BLESS", [], len(measured)))
        else:
            ok, failures = check_one(tb.name, measured, golden.get(tb.name, {}))
            results.append((tb.name, "PASS" if ok else "FAIL", failures, len(measured)))

        if not args.keep_logs and log_path.exists():
            log_path.unlink()

    if args.use_cache:
        save_cache(new_cache)

    if args.bless:
        save_golden(new_golden)
        print()
        print(bold("Wrote " + str(GOLDEN_PATH)))

    print()
    print(bold("Summary:"))
    n_pass = n_fail = n_err = n_bless = 0
    name_w = max(len(r[0]) for r in results)
    for name, status, failures, n_meas in results:
        pad = name.ljust(name_w)
        if status == "PASS":
            print(f"  {pad}  {green('PASS')}  ({n_meas} measurements)")
            n_pass += 1
        elif status == "BLESS":
            print(f"  {pad}  {yellow('BLESS')} ({n_meas} measurements)")
            n_bless += 1
        elif status == "FAIL":
            print(f"  {pad}  {red('FAIL')}")
            for f in failures:
                print(f"       {red('-')} {f}")
            n_fail += 1
        else:
            print(f"  {pad}  {red('ERROR')}")
            for f in failures:
                print(f"       {red('-')} {f}")
            n_err += 1

    print()
    rc = 0
    if args.bless:
        print(bold(f"{n_bless} testbenches blessed"))
        rc = 1 if n_err > 0 else 0
    else:
        total = n_pass + n_fail + n_err
        if n_fail == 0 and n_err == 0:
            print(bold(green(f"{n_pass}/{total} passed")))
        else:
            print(bold(red(f"{n_pass}/{total} passed, {n_fail} failed, {n_err} errored")))
            rc = 1

    # ---- Spec compliance mode ----
    if args.check_specs and specs:
        print()
        print(bold("Spec compliance:"))
        all_spec_results: dict[str, list[tuple[str, bool, str]]] = {}
        spec_pass = spec_fail = 0
        name_w = max((len(n) for n in specs), default=20)
        for tb_name in sorted(specs):
            if tb_name not in all_measured:
                continue
            rows = check_specs_one(tb_name, all_measured[tb_name], specs[tb_name])
            all_spec_results[tb_name] = rows
            for spec_name, ok, detail in rows:
                tag = green("PASS") if ok else red("FAIL")
                print(f"  {tb_name.ljust(name_w)}  {tag}  {detail}  ({spec_name})")
                if ok:
                    spec_pass += 1
                else:
                    spec_fail += 1
        print()
        if spec_fail == 0:
            print(bold(green(f"Specs: {spec_pass}/{spec_pass+spec_fail} pass")))
        else:
            print(bold(red(f"Specs: {spec_pass}/{spec_pass+spec_fail} pass, {spec_fail} fail")))
            rc = 1

        if args.report:
            write_report(all_spec_results)
            print(bold(f"Report written to {REPORT_PATH}"))

    return rc


if __name__ == "__main__":
    sys.exit(main())
