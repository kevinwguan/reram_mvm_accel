# cocotb cosimulation testbench for the real ReRAM MVM controller.
#
# DUT: cosim_top (wishbone_slave + DFFRAM128x32 + uart_module + encoder)
# Analog: CrossbarModel computes reading_result reactively from WL DACs.
# Verification: replay-based golden -- logs every reading_result the bridge
#   drives, replays through the same accumulation logic, compares to DFFRAM.

from __future__ import annotations

import numpy as np

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, Timer

from reram_models import CrossbarModel

CLKS_PER_BIT = 100
BIT_PERIOD_NS = CLKS_PER_BIT * 10  # 1us per bit at 100 MHz


# Register addresses
ADDR_MVM_OP0 = 0x15
ADDR_MVM_IN  = [0x16, 0x17, 0x18, 0x19, 0x1A, 0x1B, 0x1C, 0x1D]

UART_WRITE = 0


# -- UART TX driver ------------------------------------------------------------

async def uart_send_byte(dut, data: int) -> None:
    bit_ns = BIT_PERIOD_NS
    dut.i_Rx_Serial.value = 0
    await Timer(bit_ns, unit="ns")
    for i in range(8):
        dut.i_Rx_Serial.value = (data >> i) & 1
        await Timer(bit_ns, unit="ns")
    dut.i_Rx_Serial.value = 1
    await Timer(bit_ns, unit="ns")


async def uart_send_addr(dut, addr: int, rw: int) -> None:
    await uart_send_byte(dut, ((addr << 1) | (rw & 1)) & 0xFF)


async def uart_write_reg(dut, addr: int, data_bytes: list[int]) -> None:
    await uart_send_addr(dut, addr, UART_WRITE)
    await Timer(BIT_PERIOD_NS * 10, unit="ns")
    for b in data_bytes:
        await uart_send_byte(dut, b)
        await Timer(BIT_PERIOD_NS * 10, unit="ns")


# -- Logging analog bridge -----------------------------------------------------

async def analog_bridge(dut, xbar: CrossbarModel, log: list | None = None) -> None:
    """Drive reading_result reactively. Optionally log values at accumulation points.

    The controller only accumulates reading_result when k_iter_start && sram_read_flag
    && k < 4 (on negedge clk). We log only those cycles so the replay golden matches.
    """
    while True:
        await FallingEdge(dut.clk)

        # Log reading_result BEFORE updating it -- this is the value the
        # controller's negedge accumulation just consumed.
        if log is not None:
            try:
                k_start = int(dut.u_ctrl.k_iter_start.value)
                sram_flag = int(dut.u_ctrl.sram_read_flag.value)
                k_val = int(dut.u_ctrl.k.value)
                i_val = int(dut.u_ctrl.i.value)
                mvm_done = int(dut.u_ctrl.MVM_done.value)
                old_rr = int(dut.reading_result.value)
                if k_start and sram_flag and k_val < 4 and not mvm_done:
                    log.append({
                        "i": i_val,
                        "subset_col": int(dut.subset_col.value),
                        "adc1": old_rr & 0x7,
                        "adc2": (old_rr >> 3) & 0x7,
                    })
            except ValueError:
                pass

        # Now compute and drive the new reading_result for the next cycle.
        wl_dacs = [
            int(dut.WL_DAC0.value), int(dut.WL_DAC1.value),
            int(dut.WL_DAC2.value), int(dut.WL_DAC3.value),
            int(dut.WL_DAC4.value), int(dut.WL_DAC5.value),
            int(dut.WL_DAC6.value), int(dut.WL_DAC7.value),
        ]
        subset_row = int(dut.subset_row.value)
        subset_col = int(dut.subset_col.value)

        if any(d != 0 for d in wl_dacs):
            result = xbar.compute(wl_dacs, subset_row, subset_col)
            dut.reading_result.value = result


# -- Replay golden -------------------------------------------------------------

def replay_golden(bridge_log: list) -> list[int]:
    """Replay logged reading_result values through the controller's accumulation.

    The controller accumulates per column pair (i=0..31):
      Even i: meantime_result[23:16] += adc1, [31:24] += adc2
      Odd i:  meantime_result[7:0] += adc1, [15:8] += adc2
    Then writes the 32-bit word to DFFRAM every 2 i iterations.

    Group the log by subset_col to reconstruct per-column accumulation.
    """
    # Group by subset_col (= i in the controller loop)
    col_accum = {}
    for entry in bridge_log:
        col = entry["subset_col"]
        if col not in col_accum:
            col_accum[col] = {"adc1": 0, "adc2": 0}
        col_accum[col]["adc1"] += entry["adc1"]
        col_accum[col]["adc2"] += entry["adc2"]

    # Pack into 32-bit output words (even/odd i pairs)
    outputs = []
    for pair_idx in range(16):
        i_even = pair_idx * 2
        i_odd = pair_idx * 2 + 1

        even = col_accum.get(i_even, {"adc1": 0, "adc2": 0})
        odd = col_accum.get(i_odd, {"adc1": 0, "adc2": 0})

        word = ((even["adc2"] & 0xFF) << 24) | \
               ((even["adc1"] & 0xFF) << 16) | \
               ((odd["adc2"] & 0xFF) << 8) | \
               (odd["adc1"] & 0xFF)
        outputs.append(word)

    return outputs


# -- Reset ---------------------------------------------------------------------

async def do_reset(dut) -> None:
    dut.reset_n.value = 1
    dut.i_Rx_Serial.value = 1
    dut.reading_result.value = 0
    await ClockCycles(dut.clk, 2)
    dut.reset_n.value = 0
    await ClockCycles(dut.clk, 20)
    dut.reset_n.value = 1
    await ClockCycles(dut.clk, 10)


# -- Shared MVM golden helper --------------------------------------------------

async def run_mvm_golden(dut, xbar: CrossbarModel, input_words: list[list[int]],
                         label: str) -> None:
    """Load input_words (8 x [b0,b1,b2,b3]), trigger MVM, verify via replay golden."""
    bridge_log = []
    cocotb.start_soon(analog_bridge(dut, xbar, log=bridge_log))

    for addr, data in zip(ADDR_MVM_IN, input_words):
        await uart_write_reg(dut, addr, data)

    await uart_write_reg(dut, ADDR_MVM_OP0, [0x00, 0x00, 0x00, 0x00])
    cocotb.log.info(f"[{label}] MVM triggered")

    await Timer(BIT_PERIOD_NS * 2000, unit="ns")

    cocotb.log.info(f"[{label}] Bridge logged {len(bridge_log)} values")

    expected = replay_golden(bridge_log)
    actual = []
    for i in range(16):
        try:
            val = int(dut.u_ram.RAM[0x10 + i].value)
        except ValueError:
            val = 0
        actual.append(val)

    cocotb.log.info(f"[{label}] Replay golden: {[hex(w) for w in expected]}")
    cocotb.log.info(f"[{label}] DFFRAM actual: {[hex(w) for w in actual]}")

    mismatches = 0
    for i, (exp, act) in enumerate(zip(expected, actual)):
        if exp != act:
            cocotb.log.error(f"[{label}] Output[{i}]: expected {hex(exp)}, got {hex(act)}")
            mismatches += 1

    cocotb.log.info(f"[{label}] {16 - mismatches}/16 outputs match")
    assert mismatches == 0, f"[{label}] {mismatches}/{len(expected)} output words mismatched"


# -- Tests ---------------------------------------------------------------------

@cocotb.test()
async def test_mvm_golden(dut) -> None:
    """MVM with replay-based golden: sequential byte pattern."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    rng = np.random.default_rng(seed=42)
    G = rng.uniform(1e-4, 1e-3, size=(256, 64))
    xbar = CrossbarModel(conductances=G)

    inputs = [[idx * 4 + 1, idx * 4 + 2, idx * 4 + 3, idx * 4 + 4]
              for idx in range(8)]
    await run_mvm_golden(dut, xbar, inputs, "sequential")


@cocotb.test()
async def test_mvm_all_ones(dut) -> None:
    """MVM stress: all-ones input (every WL active, maximum current)."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    rng = np.random.default_rng(seed=99)
    G = rng.uniform(1e-4, 1e-3, size=(256, 64))
    xbar = CrossbarModel(conductances=G)

    inputs = [[0xFF, 0xFF, 0xFF, 0xFF] for _ in range(8)]
    await run_mvm_golden(dut, xbar, inputs, "all-ones")


@cocotb.test()
async def test_mvm_all_zeros(dut) -> None:
    """MVM stress: all-zeros input (no WL active, output must be zero)."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    rng = np.random.default_rng(seed=99)
    G = rng.uniform(1e-4, 1e-3, size=(256, 64))
    xbar = CrossbarModel(conductances=G)

    inputs = [[0x00, 0x00, 0x00, 0x00] for _ in range(8)]
    await run_mvm_golden(dut, xbar, inputs, "all-zeros")


@cocotb.test()
async def test_mvm_random(dut) -> None:
    """MVM stress: random input vector."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    rng = np.random.default_rng(seed=77)
    G = rng.uniform(1e-4, 1e-3, size=(256, 64))
    xbar = CrossbarModel(conductances=G)

    input_rng = np.random.default_rng(seed=123)
    inputs = [input_rng.integers(0, 256, size=4).tolist() for _ in range(8)]
    await run_mvm_golden(dut, xbar, inputs, "random")


@cocotb.test()
async def test_mvm_single_bit(dut) -> None:
    """MVM stress: sparse input -- only one bit set per word."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    rng = np.random.default_rng(seed=55)
    G = rng.uniform(1e-4, 1e-3, size=(256, 64))
    xbar = CrossbarModel(conductances=G)

    # One bit set per 32-bit word: bit 0, 8, 16, 24, 1, 9, 17, 25
    inputs = [
        [0x01, 0x00, 0x00, 0x00],
        [0x00, 0x01, 0x00, 0x00],
        [0x00, 0x00, 0x01, 0x00],
        [0x00, 0x00, 0x00, 0x01],
        [0x02, 0x00, 0x00, 0x00],
        [0x00, 0x02, 0x00, 0x00],
        [0x00, 0x00, 0x02, 0x00],
        [0x00, 0x00, 0x00, 0x02],
    ]
    await run_mvm_golden(dut, xbar, inputs, "single-bit")


@cocotb.test()
async def test_mvm_alternating(dut) -> None:
    """MVM stress: alternating bit pattern (0xAA / 0x55)."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    rng = np.random.default_rng(seed=33)
    G = rng.uniform(1e-4, 1e-3, size=(256, 64))
    xbar = CrossbarModel(conductances=G)

    inputs = [[0xAA, 0x55, 0xAA, 0x55] if i % 2 == 0
              else [0x55, 0xAA, 0x55, 0xAA] for i in range(8)]
    await run_mvm_golden(dut, xbar, inputs, "alternating")


@cocotb.test()
async def test_uart_write(dut) -> None:
    """Verify UART write path loads DFFRAM correctly."""
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    await do_reset(dut)

    dut.reading_result.value = 0
    await uart_write_reg(dut, ADDR_MVM_IN[0], [0xAA, 0x55, 0x12, 0x34])
    await Timer(BIT_PERIOD_NS * 10, unit="ns")

    val = int(dut.u_ram.RAM[0].value)
    expected = 0xAA | (0x55 << 8) | (0x12 << 16) | (0x34 << 24)
    cocotb.log.info(f"DFFRAM[0] = {hex(val)}, expected {hex(expected)}")
    assert val == expected, f"DFFRAM write mismatch: {hex(val)} != {hex(expected)}"
