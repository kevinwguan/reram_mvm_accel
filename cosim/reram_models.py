# Behavioral models for ReRAM MVM analog components.
#
# Two interfaces:
#   1. CrossbarModel -- direct-call model for signal-level cosimulation with the
#      real controller RTL (wishbone_slave). Called synchronously from the analog bridge.
#   2. DAC / ReRAMCrossbar / ADC / MVMAnalogFrontEnd -- cocotb queue-based models
#      following the analog_model pattern, for standalone datapath testing.

from __future__ import annotations

import numpy as np

import cocotb
from cocotb.queue import Queue
from cocotb.triggers import Timer


# ---------------------------------------------------------------------------
# Signal-level crossbar model (for cosim with real controller)
# ---------------------------------------------------------------------------

class CrossbarModel:
    """Direct-call crossbar model for signal-level cosimulation.

    The real controller drives 8 WL DACs as binary on/off (0=off, 4=1.7V)
    and reads back 6-bit reading_result = {adc2[2:0], adc1[2:0]} from a
    flash ADC (priority encoder on thermometer-coded comparator outputs).

    During MVM the controller sweeps:
      - i (0..31): column pairs via subset_col
      - j (0..7): row groups, reading 32-bit words from DFFRAM
      - k (0..3): bytes within each word, each byte activates 8 WLs

    subset_row increments each k step (0..31 across full j*k sweep).
    Each subset_row value selects a group of 8 physical rows.
    Total addressable rows: 32 * 8 = 256.

    The flash ADC quantizes the column current to 3 bits (0-7).
    """

    def __init__(
        self,
        conductances: np.ndarray,
        vwl: float = 1.7,
        adc_full_scale: float | None = None,
    ) -> None:
        self.G = conductances.astype(float)
        self.vwl = vwl  # binary WL voltage when active
        self.adc_max = 7  # 3-bit flash ADC
        if adc_full_scale is None:
            # Worst case: all 8 WLs on, max conductance per cell
            self.adc_full_scale = self.G.max() * vwl * 8 * 1.2
        else:
            self.adc_full_scale = adc_full_scale

    def compute(self, wl_dacs: list[int], subset_row: int, subset_col: int) -> int:
        """Compute reading_result[5:0] from current controller state.

        Args:
            wl_dacs: list of 8 WL DAC codes. Binary: 0=off, nonzero=on at vwl.
            subset_row: 5-bit MUX select for which 8-row group is connected.
            subset_col: 5-bit MUX select for which column pair to read.

        Returns:
            6-bit reading_result: {adc2[2:0], adc1[2:0]}
        """
        rows, cols = self.G.shape

        # Binary activation: WL is either at vwl or 0
        active = np.array([self.vwl if code != 0 else 0.0 for code in wl_dacs])

        # Map subset_row to physical row indices (each select = 8 rows)
        base_row = (subset_row * 8) % rows

        # Two column outputs per subset_col
        col1 = (subset_col * 2) % cols
        col2 = (subset_col * 2 + 1) % cols

        # I = G * V for each active WL in this 8-row group
        current1 = 0.0
        current2 = 0.0
        for wl in range(8):
            row = (base_row + wl) % rows
            if active[wl] > 0:
                current1 += self.G[row, col1] * active[wl]
                current2 += self.G[row, col2] * active[wl]

        # Flash ADC quantization: linear 3-bit (0-7)
        adc1 = int(np.clip(current1 / self.adc_full_scale * self.adc_max, 0, self.adc_max))
        adc2 = int(np.clip(current2 / self.adc_full_scale * self.adc_max, 0, self.adc_max))

        return (adc2 << 3) | adc1

    def compute_thermometer(
        self, wl_dacs: list[int], subset_row: int, subset_col: int
    ) -> tuple[int, int]:
        """Like compute(), but returns (thermo0, thermo1) as 8-bit thermometer codes.

        Thermometer(N) = (1 << (N+1)) - 1 for binary code N in 0..7.
        The Verilog priority encoder recovers N from the highest set bit.
        """
        rows, cols = self.G.shape
        active = np.array([self.vwl if code != 0 else 0.0 for code in wl_dacs])

        base_row = (subset_row * 8) % rows
        col1 = (subset_col * 2) % cols
        col2 = (subset_col * 2 + 1) % cols

        current1 = 0.0
        current2 = 0.0
        for wl in range(8):
            row = (base_row + wl) % rows
            if active[wl] > 0:
                current1 += self.G[row, col1] * active[wl]
                current2 += self.G[row, col2] * active[wl]

        adc1 = int(np.clip(current1 / self.adc_full_scale * self.adc_max, 0, self.adc_max))
        adc2 = int(np.clip(current2 / self.adc_full_scale * self.adc_max, 0, self.adc_max))

        thermo1 = (1 << (adc1 + 1)) - 1
        thermo2 = (1 << (adc2 + 1)) - 1
        return thermo1, thermo2


class DAC:
    """N-bit Digital-to-Analog Converter.

    Converts integer codes [0, 2^bits - 1] to voltages [0, vref].
    """

    def __init__(
        self,
        bits: int = 8,
        vref: float = 1.8,
        t_settle_ns: float = 1.0,
        in_queue: Queue | None = None,
        out_queue: Queue | None = None,
    ) -> None:
        self.bits = bits
        self.vref = vref
        self.max_code = (1 << bits) - 1
        self.t_settle_ns = t_settle_ns
        self.in_queue = in_queue
        self.out_queue = out_queue

        cocotb.start_soon(self._run())

    async def _run(self) -> None:
        while True:
            codes = await self.in_queue.get()  # np.ndarray of int codes
            await Timer(self.t_settle_ns, "ns")
            voltages = (codes.astype(float) / self.max_code) * self.vref
            await self.out_queue.put(voltages)


class ReRAMCrossbar:
    """Behavioral model of a ReRAM crossbar array.

    Computes matrix-vector multiply: I_out = G @ V_in
    where G is the conductance matrix (siemens) and V_in are wordline voltages.
    Output is column currents.

    For Tier 1, this is an ideal model -- no parasitics, no variability.
    Non-ideal effects can be added incrementally.
    """

    def __init__(
        self,
        conductances: np.ndarray,
        t_compute_ns: float = 10.0,
        in_queue: Queue | None = None,
        out_queue: Queue | None = None,
    ) -> None:
        self.conductances = conductances.astype(float)  # shape: (rows, cols)
        self.rows, self.cols = conductances.shape
        self.t_compute_ns = t_compute_ns
        self.in_queue = in_queue
        self.out_queue = out_queue

        cocotb.start_soon(self._run())

    async def _run(self) -> None:
        while True:
            voltages = await self.in_queue.get()  # shape: (rows,)
            await Timer(self.t_compute_ns, "ns")
            # I = G^T @ V  (each column sums currents from all rows)
            currents = self.conductances.T @ voltages
            await self.out_queue.put(currents)


class ADC:
    """N-bit Analog-to-Digital Converter.

    Converts analog values (currents or voltages) in [0, full_scale] to
    integer codes [0, 2^bits - 1]. Values outside range are saturated.
    """

    def __init__(
        self,
        bits: int = 8,
        full_scale: float = 1.0,
        t_convert_ns: float = 5.0,
        in_queue: Queue | None = None,
        out_queue: Queue | None = None,
    ) -> None:
        self.bits = bits
        self.full_scale = full_scale
        self.max_code = (1 << bits) - 1
        self.t_convert_ns = t_convert_ns
        self.in_queue = in_queue
        self.out_queue = out_queue

        cocotb.start_soon(self._run())

    async def _run(self) -> None:
        while True:
            analog_vals = await self.in_queue.get()  # np.ndarray of floats
            await Timer(self.t_convert_ns, "ns")
            normalized = analog_vals / self.full_scale
            codes = np.clip(np.round(normalized * self.max_code), 0, self.max_code)
            await self.out_queue.put(codes.astype(int))


class MVMAnalogFrontEnd:
    """Complete analog front-end: DAC -> ReRAM Crossbar -> ADC.

    Chains the three models via internal queues.
    """

    def __init__(
        self,
        conductances: np.ndarray,
        dac_bits: int = 8,
        adc_bits: int = 8,
        dac_vref: float = 1.8,
        adc_full_scale: float | None = None,
        in_queue: Queue | None = None,
        out_queue: Queue | None = None,
    ) -> None:
        self.in_queue = in_queue
        self.out_queue = out_queue

        # Compute ADC full-scale from worst-case: all wordlines at vref,
        # max conductance in every cell of one column.
        if adc_full_scale is None:
            max_col_current = conductances.max() * dac_vref * conductances.shape[0]
            adc_full_scale = max_col_current * 1.1  # 10% headroom

        dac_to_xbar = Queue()
        xbar_to_adc = Queue()

        self.dac = DAC(
            bits=dac_bits, vref=dac_vref,
            in_queue=self.in_queue, out_queue=dac_to_xbar,
        )
        self.crossbar = ReRAMCrossbar(
            conductances=conductances,
            in_queue=dac_to_xbar, out_queue=xbar_to_adc,
        )
        self.adc = ADC(
            bits=adc_bits, full_scale=adc_full_scale,
            in_queue=xbar_to_adc, out_queue=self.out_queue,
        )
