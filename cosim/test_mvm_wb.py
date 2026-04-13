# cocotb cosimulation testbench for the real ReRAM MVM controller.
#
# DUT: cosim_top (wishbone_slave + DFFRAM128x32 + uart_module + encoder)
# Analog: CrossbarModel computes reading_result reactively from WL DACs.
# Verification: numpy_golden_mvm computes the expected DFFRAM contents from
#   (G, input_words) alone, independent of the DUT. Compared bit-accurately
#   to RAM[0x10..0x1F] -- a mismatch points unambiguously at controller RTL.
#
# Bridge timing note: the analog bridge runs at RisingEdge(clk). This places
# reading_result writes at the posedge so the value commits before the next
# negedge's accumulator NBA reads it. Running at FallingEdge would introduce
# a 1-cycle pipeline lag (the controller would see reading_result from the
# previous cycle) and numpy golden would not match DFFRAM.

from __future__ import annotations

import os

import numpy as np

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer
from cocotb.utils import get_sim_time

from golden import numpy_golden_mvm
from reram_models import CrossbarModel
from spice_bridge.sampler import digital_sampler

CLKS_PER_BIT = 100
BIT_PERIOD_NS = CLKS_PER_BIT * 10  # 1us per bit at 100 MHz

# SPICE bridge: opt-in stimulus capture window after MVM trigger.
# Default 20 us matches the existing bench_full_mvm.sp .tran budget; override
# via env var SPICE_CAPTURE_NS for wider capture (e.g., for debug).
SPICE_CAPTURE_NS = int(os.environ.get("SPICE_CAPTURE_NS", "50000"))
# Set SPICE_NO_WAIT=1 to disable the wait-for-WL-activity gate (capture from
# the trigger immediately, useful for diagnostics).
SPICE_NO_WAIT = bool(os.environ.get("SPICE_NO_WAIT"))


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


# -- Analog bridge -------------------------------------------------------------

async def analog_bridge(dut, xbar: CrossbarModel) -> None:
    """Drive thermo_adc0/1 reactively from the CrossbarModel.

    Produces 8-bit thermometer codes that the Verilog encoder converts to
    3-bit binary per column. Runs at RisingEdge so the encoder output
    commits before the controller's negedge accumulator NBA reads it.
    """
    while True:
        await RisingEdge(dut.clk)

        wl_dacs = [
            int(dut.WL_DAC0.value), int(dut.WL_DAC1.value),
            int(dut.WL_DAC2.value), int(dut.WL_DAC3.value),
            int(dut.WL_DAC4.value), int(dut.WL_DAC5.value),
            int(dut.WL_DAC6.value), int(dut.WL_DAC7.value),
        ]
        subset_row = int(dut.subset_row.value)
        subset_col = int(dut.subset_col.value)

        if any(d != 0 for d in wl_dacs):
            thermo0, thermo1 = xbar.compute_thermometer(
                wl_dacs, subset_row, subset_col,
            )
            dut.thermo_adc0.value = thermo0
            dut.thermo_adc1.value = thermo1


# -- Reset ---------------------------------------------------------------------

async def do_reset(dut) -> None:
    dut.reset_n.value = 1
    dut.i_Rx_Serial.value = 1
    dut.thermo_adc0.value = 0
    dut.thermo_adc1.value = 0
    await ClockCycles(dut.clk, 2)
    dut.reset_n.value = 0
    await ClockCycles(dut.clk, 20)
    dut.reset_n.value = 1
    await ClockCycles(dut.clk, 10)


# -- Shared MVM golden helper --------------------------------------------------

async def run_mvm_golden(dut, xbar: CrossbarModel, input_words: list[list[int]],
                         label: str) -> None:
    """Load input_words (8 x [b0,b1,b2,b3]), trigger MVM, verify DFFRAM
    against the numpy golden computed from inputs alone."""
    cocotb.start_soon(analog_bridge(dut, xbar))

    # Optional SPICE stimulus capture: started here (before UART writes) so
    # the wait-for-WL-activity gate fires whenever the controller actually
    # drives the WL DACs -- which empirically happens DURING the last UART
    # input writes, not after the MVM_OP0 trigger.
    sampler_task = None
    if os.environ.get("SPICE_CAPTURE"):
        start_ns = int(get_sim_time(unit="ns"))
        out_path = f"sim_build/spice_capture_{label}.json"
        sampler_task = cocotb.start_soon(
            digital_sampler(
                dut, out_path, start_ns, SPICE_CAPTURE_NS,
                wait_for_wl_activity=not SPICE_NO_WAIT,
                wait_timeout_ns=2_500_000,
            )
        )
        cocotb.log.info(
            f"[{label}] SPICE_CAPTURE active: armed={start_ns} ns, "
            f"window={SPICE_CAPTURE_NS} ns, wait={not SPICE_NO_WAIT} -> {out_path}"
        )

    for addr, data in zip(ADDR_MVM_IN, input_words):
        await uart_write_reg(dut, addr, data)

    await uart_write_reg(dut, ADDR_MVM_OP0, [0x00, 0x00, 0x00, 0x00])
    cocotb.log.info(f"[{label}] MVM triggered")

    await Timer(BIT_PERIOD_NS * 2000, unit="ns")

    if sampler_task is not None:
        await sampler_task

    # Golden: computed from inputs alone (G + input_words), independent of
    # the DUT. Any mismatch with DFFRAM points unambiguously at controller RTL.
    expected = numpy_golden_mvm(
        xbar.G, input_words, vwl=xbar.vwl, adc_full_scale=xbar.adc_full_scale,
    )

    actual = []
    for i in range(16):
        try:
            val = int(dut.u_ram.RAM[0x10 + i].value)
        except ValueError:
            val = 0
        actual.append(val)

    cocotb.log.info(f"[{label}] Numpy golden:  {[hex(w) for w in expected]}")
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
    """MVM with numpy golden: sequential byte pattern."""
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

    dut.thermo_adc0.value = 0
    dut.thermo_adc1.value = 0
    await uart_write_reg(dut, ADDR_MVM_IN[0], [0xAA, 0x55, 0x12, 0x34])
    await Timer(BIT_PERIOD_NS * 10, unit="ns")

    val = int(dut.u_ram.RAM[0].value)
    expected = 0xAA | (0x55 << 8) | (0x12 << 16) | (0x34 << 24)
    cocotb.log.info(f"DFFRAM[0] = {hex(val)}, expected {hex(expected)}")
    assert val == expected, f"DFFRAM write mismatch: {hex(val)} != {hex(expected)}"
