#!/usr/bin/env python3
"""
Compare RCX-extracted measurements against source (schematic) golden values.

Reads golden.json, pairs each tb_*_rcx.sp entry with its source counterpart,
and reports per-measurement deltas (absolute and percentage).

Usage:
  python compare_rcx_delta.py              # Print delta table
  python compare_rcx_delta.py --report     # Also write rcx_delta_report.md
"""

import argparse
import json
import re
import sys
from pathlib import Path

TESTS_DIR = Path(__file__).resolve().parent
GOLDEN_PATH = TESTS_DIR / "golden.json"
REPORT_PATH = TESTS_DIR / "rcx_delta_report.md"

# Map RCX test name → source test name
RCX_TO_SOURCE = {
    "tb_opamp_rcx.sp":          "tb_opamp.sp",
    "tb_opamp_settle_rcx.sp":   "tb_opamp_settle.sp",
    "tb_dac_wl_rcx.sp":         "tb_dac_wl.sp",
    "tb_dac_bl_rcx.sp":         "tb_dac_bl.sp",
    "tb_dac_sl_rcx.sp":         "tb_dac_sl.sp",
    "tb_bimux_5bit_rcx.sp":     "tb_bimux_5bit.sp",
    "tb_bimux_5bit_ron_rcx.sp": "tb_bimux_5bit_ron.sp",
    "tb_tia_rcx.sp":            "tb_tia.sp",
    "tb_flash_adc_3bit_rcx.sp": "tb_flash_adc_3bit.sp",
}

# Threshold for flagging large shifts
FLAG_ABS = 0.05    # 50 mV absolute
FLAG_PCT = 10.0    # 10% relative


def load_golden() -> dict:
    if not GOLDEN_PATH.exists():
        print(f"ERROR: {GOLDEN_PATH} not found", file=sys.stderr)
        sys.exit(1)
    return json.loads(GOLDEN_PATH.read_text())


def fmt_val(v: float) -> str:
    """Format a value for display."""
    if abs(v) < 1e-6:
        return f"{v:+.4e}"
    return f"{v:+.6f}"


def pct(src: float, delta: float) -> str:
    """Compute percentage shift, handling near-zero denominators."""
    if abs(src) < 1e-9:
        return "  N/A"
    p = 100.0 * delta / abs(src)
    return f"{p:+.1f}%"


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--report", action="store_true", help="Write rcx_delta_report.md")
    args = p.parse_args()

    golden = load_golden()

    lines = []  # for report
    lines.append("# RCX vs Source Delta Report\n")

    total_meas = 0
    flagged = 0
    missing_rcx = []

    print(f"{'Block':<28} {'Measurement':<22} {'Source':>12} {'RCX':>12} {'Delta':>12} {'%Shift':>8} {'':>5}")
    print("-" * 105)

    for rcx_name, src_name in sorted(RCX_TO_SOURCE.items()):
        if rcx_name not in golden:
            missing_rcx.append(rcx_name)
            continue
        if src_name not in golden:
            print(f"WARNING: source {src_name} not in golden.json", file=sys.stderr)
            continue

        rcx_meas = golden[rcx_name].get("measurements", {})
        src_meas = golden[src_name].get("measurements", {})

        # Block label (strip tb_ prefix and _rcx.sp suffix)
        block = rcx_name.replace("tb_", "").replace("_rcx.sp", "")

        lines.append(f"\n## {block}\n")
        lines.append(f"| Measurement | Source | RCX | Delta | %Shift | Flag |")
        lines.append(f"|-------------|--------|-----|-------|--------|------|")

        for meas_name in sorted(src_meas.keys()):
            src_val = src_meas[meas_name]
            if meas_name not in rcx_meas:
                print(f"  {block:<26} {meas_name:<22} {fmt_val(src_val):>12} {'MISSING':>12}")
                lines.append(f"| {meas_name} | {src_val:.6g} | MISSING | - | - | MISSING |")
                continue

            rcx_val = rcx_meas[meas_name]
            delta = rcx_val - src_val
            pct_str = pct(src_val, delta)
            total_meas += 1

            flag = ""
            if abs(delta) > FLAG_ABS:
                flag = "ABS"
                flagged += 1
            elif abs(src_val) > 1e-9 and abs(100.0 * delta / abs(src_val)) > FLAG_PCT:
                flag = "PCT"
                flagged += 1

            marker = f"  <-- {flag}" if flag else ""
            print(f"  {block:<26} {meas_name:<22} {fmt_val(src_val):>12} {fmt_val(rcx_val):>12} {fmt_val(delta):>12} {pct_str:>8}{marker}")
            lines.append(f"| {meas_name} | {src_val:.6g} | {rcx_val:.6g} | {delta:+.6g} | {pct_str} | {'**FLAG**' if flag else 'ok'} |")

    print()
    print(f"Total measurements compared: {total_meas}")
    print(f"Flagged (|delta|>{FLAG_ABS}V or >{FLAG_PCT}%): {flagged}")

    if missing_rcx:
        print(f"\nRCX tests not yet in golden.json (run with --bless first):")
        for m in missing_rcx:
            print(f"  - {m}")

    lines.append(f"\n---\n**Total: {total_meas} measurements, {flagged} flagged**\n")

    if args.report:
        REPORT_PATH.write_text("\n".join(lines) + "\n")
        print(f"\nReport written to {REPORT_PATH}")

    return 1 if flagged > 0 else 0


if __name__ == "__main__":
    sys.exit(main())
