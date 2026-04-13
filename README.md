# ReRAM Matrix-Vector Multiply Accelerator

A compute-in-memory accelerator that performs matrix-vector multiplication (MVM) using a ReRAM crossbar array. Built as a [Caravel User Project](https://github.com/efabless/caravel_user_project) targeting the Efabless/ChipFoundry open shuttle program for ASIC tapeout on the **sky130A** PDK.

## How It Works

### The Analog Computing Principle

ReRAM (Resistive RAM) cells store analog conductance values. When arranged in a crossbar array, they can perform matrix-vector multiplication in a single step using Ohm's law and Kirchhoff's current law:

1. **Conductances as weights**: Each ReRAM cell at row *r*, column *c* stores a conductance G[r,c] representing one matrix element.
2. **Voltages as inputs**: The input vector is encoded as voltages applied to the word lines (rows).
3. **Currents as outputs**: By Ohm's law, each cell produces current I = V x G. Kirchhoff's current law sums all currents along each column (bit line), giving: `I_col[c] = sum_r(V[r] * G[r,c])` -- exactly one element of the output vector.
4. **ADC digitization**: A flash ADC at each column converts the analog current sum back to a digital code.

This replaces O(n^2) multiply-accumulate operations with a single analog settling step.

```
Input voltages (from DACs)
     V0   V1   V2  ...  V7
      |    |    |        |
WL0 --G00--G01--G02------G0,63--
      |    |    |        |
WL1 --G10--G11--G12------G1,63--
      |    |    |        |
 ...  |    |    |        |
      |    |    |        |
WL7 --G70--G71--G72------G7,63--
      |    |    |        |
      v    v    v        v
    I_c0  I_c1 I_c2    I_c63    Column currents (summed by KCL)
      |    |    |        |
    [ADC] [ADC] [ADC]  [ADC]    3-bit flash ADCs
```

### Crossbar Specifications

| Parameter | Value |
|-----------|-------|
| Array size | **256 rows x 64 columns** |
| Row groups | 32 groups of 8 rows each (selected by `subset_row[4:0]`) |
| Column pairs | 32 pairs of 2 columns each (selected by `subset_col[4:0]`) |
| Word line DACs | 8 x 4-bit (`WL_DAC0`..`WL_DAC7`), binary on/off (0x0=off, 0x4=1.7V) |
| Bit line DACs | 2 x 4-bit (`BL_DAC0`, `BL_DAC1`) |
| Source lines | 2 x 1-bit (`SL_DAC0`, `SL_DAC1`) |
| ADC output | 6-bit: `reading_result[5:0]` = `{adc2[2:0], adc1[2:0]}` (two 3-bit flash ADCs, one per column in pair) |
| Read voltage | 1.7V (DAC code 0x4) |

### Mathematical Model

The hardware does **not** perform a conventional multi-bit matrix-vector multiply. It performs a **block-quantized binary MVM**.

#### Equivalent Equation

Partition the conductance matrix **G** (256x64) into 32 blocks of 8 rows, and the binary input vector **x** (256x1) into 32 groups of 8:

```
G₀  = G[0:7,    :]   (8x64)       x₀  = x[0:7]     (8x1)
G₁  = G[8:15,   :]   (8x64)       x₁  = x[8:15]    (8x1)
G₂  = G[16:23,  :]   (8x64)       x₂  = x[16:23]   (8x1)
...                                ...
G₃₁ = G[248:255, :]  (8x64)       x₃₁ = x[248:255] (8x1)
```

The output vector **y** (64x1) is:

```
                 31
y  =  Σ   Q₃( Gᵍᵀ · xᵍ · 1.7V )
      (64x1)  g=0   (64x8)(8x1)
                     ^^^^^^^^^^^^
                     partial dot product
                     (analog current sum)
                ^^
                3-bit flash ADC quantization
                (applied per-block, not at the end)
```

where:
- **x** ∈ {0, 1}^256 -- binary input (1-bit per element)
- **G** ∈ ℝ^(256x64) -- analog conductance matrix (continuous)
- **Q₃** -- element-wise 3-bit flash ADC: maps analog current to integer 0..7
- **y** ∈ ℤ^64 -- output, each element is 8-bit (accumulated from 32 x 3-bit codes, max 32 x 7 = 224)

#### Shape Summary

```
Input:   x ∈ {0,1}^256    stored as 8 x 32-bit SRAM words (256 bits)
Weights: G ∈ ℝ^(256x64)   stored as analog conductances in the crossbar
Output:  y ∈ [0,224]^64    stored as 16 x 32-bit SRAM words (64 x 8-bit values)
```

#### Why Block Quantization Matters

Without intermediate quantization, the operation would be a clean MVM:

```
y_ideal = G^T · x · 1.7V       quantize once at the end
              (64x256)(256x1)
```

But the hardware quantizes **inside** the summation at every 8-row group boundary. This is a consequence of the physical ADC sitting between the crossbar and the digital accumulator -- the analog domain can only sum 8 rows at a time (one WL group), and the ADC must convert before the next group is applied.

```
y_ideal  = Q( G^T · x )                       ← 1 quantization per output
y_actual = Σ_{g} Q₃( Gᵍᵀ · xᵍ )              ← 32 quantizations per output
```

The block quantization introduces more total quantization noise than a single end-to-end quantization would.

#### Mapping Multi-Bit Inputs

To perform a conventional MVM with B-bit input precision, the host must:

1. Bit-decompose each input element into B binary vectors
2. Run B separate MVM operations (one per bit significance)
3. Shift-and-accumulate externally: `result = Σ_{b=0}^{B-1} (y_b << b)`

For example, with 8-bit inputs and a 32x64 weight matrix:
- Each input element uses 8 rows (one per bit) -> 32 elements x 8 bits = 256 rows (full array)
- 1 MVM operation needed, but the input is bit-decomposed across rows
- External shift-accumulate reconstructs the multi-bit dot product

## Architecture

### Module Hierarchy

```
user_project_wrapper          (Caravel fixed interface)
  └── user_proj_example       (top-level user design)
        └── wishbone_slave    (main controller, 2598 lines)
              ├── uart_module (UART protocol handler)
              │     ├── uart_rx  (receiver)
              │     └── uart_tx  (transmitter)
              ├── DFFRAM128x32   (128x32-bit on-chip SRAM)
              └── encoder        (priority encoder for row selection)
```

### System Block Diagram

```
                  Caravel Management SoC
                   (RISC-V + Wishbone)
                          |
         +----------------+----------------+
         |                |                |
    Wishbone Bus     Logic Analyzer      GPIO
    (32-bit slave)   (128-bit probe)    (38 pads)
         |                |                |
         +--------+-------+-------+--------+
                  |               |
              UART Module    wishbone_slave
            (115200 baud)     (controller FSM)
                  |               |
                  +-------+-------+
                          |
                    DFFRAM128x32
                    (input/output
                      buffer)
                          |
              +-----------+-----------+
              |                       |
        WL_DAC[0:7]            reading_result[5:0]
        subset_row[4:0]        (from sense amps)
        subset_col[4:0]
        BL_DAC[0:1]
        SL_DAC[0:1]
        RW / RW_b
              |                       |
              +-----ReRAM Macro-------+
              (256x64 crossbar array)
```

### Data Flow: End-to-End MVM

This section traces the complete path of data through the system for one MVM operation, from the host loading inputs to reading results.

```
Shape summary at each phase:

Phase 1: Load x (256x1 binary) as 8 x 32-bit words into SRAM
Phase 2: Trigger MVM -- FSM enters MVM state
Phase 3: Read one SRAM word (32-bit) into MVM_input register
Phase 4: For each of 32 column pairs:
           For each of 8 SRAM words (j) and 4 bytes (k):
             Extract 1 byte (8x1 binary) -> drive 8 WL DACs
             Crossbar: Gᵍ (8x64) x xᵍ (8x1) -> I (2x1 analog currents)
             ADC: Q₃(I) -> reading_result (2x 3-bit codes)
             Accumulate into meantime_result (4x 8-bit)
Phase 5: Write meantime_result (32-bit = 4 columns) to SRAM every 2 column pairs
Phase 6: Read y (64x1, 8-bit each) as 16 x 32-bit words from SRAM
```

#### Phase 1: Input Loading (Host -> UART -> SRAM)

The host loads the 256-element binary input vector **x** (256x1) into SRAM as 8 x 32-bit words via UART:

```
Host                    UART Module              Controller               DFFRAM
  |                         |                        |                       |
  |--[addr=0x16, 4 bytes]-->|                        |                       |
  |                         |--addr_i2c=0x16-------->|                       |
  |                         |--din=32'hXXXXXXXX----->|                       |
  |                         |--active=1------------->|                       |
  |                         |                        |--s_addr=0x00--------->|
  |                         |                        |--s_DIN=wb_dat_i------>|
  |                         |                        |--s_WE=4'b1111-------->|
  |                         |                        |--s_EN=1-------------->|
  |                         |                        |                 [WRITE]
  |--[addr=0x17, 4 bytes]-->|  ...                   |--s_addr=0x01--------->|
  |         ...             |                        |         ...           |
  |--[addr=0x1D, 4 bytes]-->|                        |--s_addr=0x07--------->|
```

Each UART write frame is 5 bytes: `[addr<<1 | 0] [b0] [b1] [b2] [b3]`. The `uart_module` assembles the 4 data bytes into a 32-bit word (`din`), decodes the address (`addr_i2c`), and pulses `active`.

The controller maps UART addresses to SRAM addresses:
- `0x16..0x1D` -> SRAM `0x00..0x07` (Op0 inputs)
- `0x36..0x3D` -> SRAM `0x08..0x0F` (Op1 inputs)
- `0x56..0x5D` -> SRAM `0x30..0x37` (Op2 inputs)
- `0x0D..0x0F, 0x30..0x34` -> SRAM `0x38..0x3F` (Op3 inputs)

The SRAM write path: `wb_dat_i` -> `s_DIN`, address mapping sets `s_addr`, `sram_write_en` asserts `s_EN` and `s_WE=4'hF`. The write completes on the inverted clock edge (`sclk = ~clk`), then `sram_write_done` is raised to acknowledge.

#### Phase 2: MVM Trigger (Host -> FSM State Transition)

```
Host                    UART Module              Controller FSM
  |                         |                        |
  |--[addr=0x15, 4 bytes]-->|                        | state = INIT
  |                         |--addr_i2c=0x15-------->|
  |                         |--active=1------------->| op_on = 1
  |                         |                        | wb_adr_i = 0x15, wb_we_i = 1
  |                         |                        | mvm_addr_saver = 0x15
  |                         |                        |
  |                         |                        | next = MVM (state transition)
  |                         |                        | state = MVM
  |                         |                        | MVM_read_en = 1
  |                         |                        | busy_signal = 1
```

Writing to `0x15` (or `0x35`/`0x55`/`0x0C` for other ops) transitions the FSM from INIT to MVM. The `mvm_addr_saver` register latches which op was triggered -- this determines which SRAM regions are used for input reads and output writes.

#### Phase 3: SRAM Read Pipeline (SRAM -> MVM_input Register)

Before the nested loops can compute, each iteration of `j` needs to fetch a 32-bit word from SRAM. This uses a 7-cycle pipeline controlled by `MVM_counter`:

```
MVM_counter   Action                          Signals
-----------   ------                          -------
    0         Reset, begin cycle              MVM_read_start=0
    1         Assert SRAM read                MVM_read_start=1, s_EN=1, s_WE=0
                                              s_addr = base + j (e.g. 0x00 for Op0, j=0)
    2         Deassert read start             MVM_read_start=0
    3         Latch SRAM output               MVM_input <= s_DOUT, sram_read_flag=1
    4         (compute k=0)                   k loop runs while sram_read_flag=1
    5         (compute k=1..3)
    6         Wait for k loop to finish       if (~sram_read_pause): restart at 0
                                              else: hold at 6
```

The SRAM address for input reads cycles through 8 addresses per op:
- Op0 (`mvm_addr_saver=0x15`): reads SRAM `0x00..0x07`
- Op1 (`0x35`): reads `0x08..0x0F`
- Op2 (`0x55`): reads `0x30..0x37`
- Op3 (`0x0C`): reads `0x38..0x3F`

`MVM_counter2` tracks the current word index (0..7) and resets `s_addr` to the base when it wraps around to 8.

#### Phase 4: The Compute Loop (Controller -> Crossbar -> Accumulator)

Three nested loops sweep the entire crossbar. Each runs in its own `always @(negedge clk)` block with handshake signals:

```
i loop (columns)         j loop (SRAM words)       k loop (bytes)
-------------------      -------------------       -------------------
always @(negedge clk)    always @(negedge clk)     always @(negedge clk)

i: 0..31                 j: 0..7                   k: 0..3
subset_col_M = i         triggers SRAM read        subset_row_M++
                         for word j                row_input_M = MVM_input[8k+:8]
                                                   accumulate reading_result

Handshake:               Handshake:                Handshake:
  j_iter_done=1            k_iter_done=1             k_iter_done=1
  -> i++, subset_col++     -> j++, new SRAM read     -> j loop advances
  j_iter_start=1           k_iter_start=1
  -> begin j loop          -> begin k loop
  sram_read_flag           sram_read_pause
  gates all loops          gates SRAM pipeline
```

**Within each k iteration**, the crossbar interaction happens in the combinational MVM state output logic:

```
Step 1: Extract byte from SRAM word
  case (k)
    0: row_input_M <= MVM_input[7:0]     // byte 0
    1: row_input_M <= MVM_input[15:8]    // byte 1
    2: row_input_M <= MVM_input[23:16]   // byte 2
    3: row_input_M <= MVM_input[31:24]   // byte 3

Step 2: Drive 8 WL DACs based on byte bits (combinational, every cycle)
  WL_DAC7 = row_input_M[7] ? 4'b0100 : 4'b0   // 1.7V or 0V
  WL_DAC6 = row_input_M[6] ? 4'b0100 : 4'b0
  ...
  WL_DAC0 = row_input_M[0] ? 4'b0100 : 4'b0

Step 3: Set row/column mux selects
  subset_row = subset_row_M   // current row group (0..31)
  subset_col = subset_col_M   // current column pair (0..31)

Step 4: Bit line and source line configuration (held constant during MVM)
  BL_DAC0 = 4'b1, BL_DAC1 = 4'b1   // both bit lines active
  SL_DAC0 = 0, SL_DAC1 = 0          // source lines grounded
  RW = 0                              // read mode
```

**The analog crossbar** responds to these signals. For one k step with `subset_row=g` and `subset_col=i`:

```
                          col 2i    col 2i+1
                            |         |
row g*8+0  --[WL_DAC0]-- G[g*8+0, 2i] G[g*8+0, 2i+1]     xᵍ[0] ∈ {0,1}
row g*8+1  --[WL_DAC1]-- G[g*8+1, 2i] G[g*8+1, 2i+1]     xᵍ[1]
  ...                       ...       ...
row g*8+7  --[WL_DAC7]-- G[g*8+7, 2i] G[g*8+7, 2i+1]     xᵍ[7]
                            |         |
                         I_col1    I_col2                   (analog sums)
                          (8x1)^T   (8x1)^T
                        Gᵍ[:,2i]·xᵍ Gᵍ[:,2i+1]·xᵍ
                            |         |
                         [Q₃ ADC]  [Q₃ ADC]                3-bit quantize
                            |         |
                         adc1[2:0] adc2[2:0]  = reading_result[5:0]
```

- `subset_row` connects one group of 8 physical rows to the 8 WL DACs
- `subset_col` connects one pair of columns to the two ADC channels
- Current flows through cells where WL voltage is nonzero: `I = G[row,col] * 1.7V`
- Column currents are summed by KCL and quantized by the 3-bit flash ADC
- Result appears on `reading_result[5:0]` = `{adc2[2:0], adc1[2:0]}`

**Step 5: Accumulate ADC codes** into `meantime_result[31:0]`:

```
On each k step (k < 4), when k_iter_start=1 and sram_read_flag=1:

  if (i % 2 == 0):                        // even column pair
    meantime_result[23:16] += reading_result[2:0]   // adc1 (col 2i)
    meantime_result[31:24] += reading_result[5:3]   // adc2 (col 2i+1)
  else:                                    // odd column pair
    meantime_result[7:0]   += reading_result[2:0]   // adc1 (col 2i)
    meantime_result[15:8]  += reading_result[5:3]   // adc2 (col 2i+1)
```

This means two consecutive column-pair iterations (one even `i`, one odd `i`) fill all four bytes of `meantime_result` before it's written to SRAM.

#### Phase 5: Result Write-Back (Accumulator -> SRAM)

After processing an odd `i` with `j=7` and `k=4` (all input bytes consumed for two column pairs), the accumulated result is written back:

```
Trigger: i % 2 != 0 && j == 7 && k == 4 && k_iter_done == 1

  k <= 5                    // special state: result write pending
  sram_result_write <= 1    // signal SRAM write logic

SRAM write logic (posedge clk):
  s_DIN <= meantime_result  // accumulated 32-bit result
  s_addr <= s_addr_result   // output address, auto-increments
  s_EN <= 1, s_WE <= 4'hF  // full 32-bit write

  sram_result_write_done <= 1  // acknowledge to k loop

After write:
  sram_result_write <= 0
  k <= 0                    // restart k loop
  meantime_result <= 0      // clear accumulator for next pair
```

Output SRAM base addresses depend on `mvm_addr_saver`:
- Op0 (`0x15`): first write to SRAM `0x10`, increments to `0x1F` (16 words)
- Op1 (`0x35`): `0x40..0x4F`
- Op2 (`0x55`): `0x50..0x5F`
- Op3 (`0x0C`): `0x60..0x6F`

The first write happens when `i=1` (first odd), which sets `s_addr_result` to the base. Subsequent writes increment `s_addr_result`.

#### Phase 6: Completion and Result Readback

```
Completion:
  When i=31 and j_iter_done=1:
    MVM_done <= 1
    FSM: MVM -> inter_MVM -> INIT
    MVM_read_en <= 0, busy_signal <= 0

Result readback (host reads SRAM via UART):
  Host sends read to addr 0x20:
    -> sram_out_read = 1
    -> s_addr = 0x10 (mapped from 0x20)
    -> s_EN = 1, s_WE = 0
    -> wb_dat_o <= s_DOUT
    -> UART transmits 4 bytes back to host
```

#### Putting It All Together: Timing Diagram

```
clk     __|~~|__|~~|__|~~|__|~~|__|~~|__|~~|__|~~|__|~~|__|~~|__|~~|__
         c0   c1   c2   c3   c4   c5   c6   c7   c8   c9  ...

MVM_counter:  0    1    2    3    4    5    6    0    1   ...
              |    |    |    |         |         |
              |   SRAM  |  latch     compute    restart
              |   read  | s_DOUT    (k loop)    next j
              |         |    |
              |         | MVM_input = s_DOUT
              |         | sram_read_flag = 1

k:                           0    1    2    3    4(done)
                             |    |    |    |    |
                            byte0 byte1 byte2 byte3
                             |    |    |    |
                     WL_DACs driven from row_input_M
                     reading_result sampled
                     meantime_result accumulated
                     subset_row_M incremented

j:            0 -----(k=0..4)----> 1 -----(k=0..4)----> ... -> 7 -> 8(done)
              |                    |                              |
          SRAM[base+0]        SRAM[base+1]                  SRAM[base+7]

i:        0 ----------(j=0..7)---------> 1 -----(j=0..7,write)-----> 2 ...
          |    (even: fill [31:16])       |  (odd: fill [15:0])
          |                               |  meantime_result -> SRAM
          |                               |  meantime_result = 0
```

Total iterations: 32 (i) x 8 (j) x 4 (k) = 1024 crossbar reads per MVM operation.
Each read: 8-row group (8x1 binary input) x 2 columns -> 2 x 3-bit ADC codes.
Full operation: x (256x1 binary) x G (256x64 analog) -> y (64x1, 8-bit accumulated).

## Controller FSM

The controller (`wishbone_slave`) has 8 states:

```
State           Code   Description
-----           ----   -----------
INIT            0x0    Idle. Decode incoming commands.
SREAD           0x1    Single-cell read (apply voltage, wait for ADC).
SWRITE          0x2    Single-cell write with configurable pulse width.
MVM             0x3    Matrix-vector multiply (nested loop computation).
ADC_READ        0x4    Sample sense amplifier output.
inter_SREAD     0x5    Intermediate: deassert bit lines after SREAD.
inter_SWRITE    0x6    Intermediate: deassert bit lines after SWRITE.
inter_MVM       0x7    Intermediate: deassert after MVM completes.
```

### State Transitions

```
          write to 0x13
INIT ─────────────────────> SREAD ──> inter_SREAD ──> ADC_READ ──> INIT
  |
  |       write to 0x14
  +───────────────────────> SWRITE ──> inter_SWRITE ──> ADC_READ ──> INIT
  |
  |   write to 0x15/0x35/0x55/0x0C
  +───────────────────────> MVM ──> inter_MVM ──> INIT
  |
  |   read from 0x13/0x14
  +───────────────────────> ADC_READ ──> INIT
```

### Result Packing (64 x 8-bit -> 16 x 32-bit words)

Each output column's accumulated value is 8 bits (max 32 x 7 = 224). Two consecutive column-pair iterations (4 columns) are packed into one 32-bit word:

```
Word layout (even column pair i, odd column pair i+1):
  [31:24] = y[2i+1]    accumulated adc2 for even i   (8-bit)
  [23:16] = y[2i]      accumulated adc1 for even i   (8-bit)
  [15:8]  = y[2(i+1)+1] accumulated adc2 for odd i   (8-bit)
  [7:0]   = y[2(i+1)]   accumulated adc1 for odd i   (8-bit)

Word 0:  y[1]  | y[0]  | y[3]  | y[2]       columns 0-3
Word 1:  y[5]  | y[4]  | y[7]  | y[6]       columns 4-7
...
Word 15: y[61] | y[60] | y[63] | y[62]      columns 60-63
```

16 output words x 4 columns/word = **64 output values** (the full y vector).

### Accumulator Bit-Width Sizing

Each column's output is the sum of 32 partial ADC readings (one per row-group), where each ADC produces a 3-bit code (0–7). The accumulator fields in `meantime_result` are 8 bits wide. This is exactly the minimum width needed:

```
Additions   Max value   Bits required
---------   ---------   -------------
     1           7       3
     2          14       4  (3-bit + 3-bit -> need 4)
     4          28       5
     8          56       6
    16         112       7
    32         224       8  <- final accumulation, fits in [0, 255]
```

General rule: adding N values of width w requires `w + ceil(log2(N))` = `3 + 5` = **8 bits**. The design uses 8-bit fields, so there is zero overflow risk (max 224 < 256) and no wasted bits. Early iterations underutilize the upper bits, but dynamically narrowing the datapath would add complexity with no area savings in a fixed register.

## Register Map

All registers are accessed via 7-bit addresses through UART or Wishbone.

### Control Registers

| Address | R/W | Name | Description |
|---------|-----|------|-------------|
| 0x08 | W | `w_pulse_width2` | Pulse width upper byte |
| 0x09 | R | `busy_signal` | Controller busy status |
| 0x10 | W | `row_adr` | Row address for SREAD/SWRITE |
| 0x11 | W | `col_adr` | Column address for SREAD/SWRITE |
| 0x12 | W | `w_pulse_width` | Write pulse width (lower byte) |
| 0x13 | W/R | SREAD trigger | Write: start single read. Read: get `reg_func1` |
| 0x14 | W/R | SWRITE trigger | Write: start single write. Read: get `reg_func2` |

### MVM Triggers

| Address | Description |
|---------|-------------|
| 0x15 | Trigger MVM operation 0 |
| 0x35 | Trigger MVM operation 1 |
| 0x55 | Trigger MVM operation 2 |
| 0x0C | Trigger MVM operation 3 |

### MVM Input Vectors (8 x 32-bit words each)

| Op | Addresses | SRAM region |
|----|-----------|-------------|
| Op0 | 0x16 - 0x1D | 0x00 - 0x07 |
| Op1 | 0x36 - 0x3D | 0x08 - 0x0F |
| Op2 | 0x56 - 0x5D | 0x30 - 0x37 |
| Op3 | 0x0D-0x0F, 0x30-0x34 | 0x38 - 0x3F |

### MVM Output Results (16 x 32-bit words each)

| Op | Addresses | SRAM region |
|----|-----------|-------------|
| Op0 | 0x20 - 0x2F | 0x10 - 0x1F |
| Op1 | 0x40 - 0x4F | 0x40 - 0x4F |
| Op2 | 0x60 - 0x6F | 0x50 - 0x5F |
| Op3 | 0x70 - 0x7F | 0x60 - 0x6F |

## SRAM Layout (DFFRAM128x32)

128 entries x 32 bits = 512 bytes, partitioned for 4 independent MVM operations:

```
Address    Usage
-------    -----
0x00-0x07  MVM Op0 input vector (8 words)
0x08-0x0F  MVM Op1 input vector (8 words)
0x10-0x1F  MVM Op0 output results (16 words)
0x20-0x2F  [reserved]
0x30-0x37  MVM Op2 input vector (8 words)
0x38-0x3F  MVM Op3 input vector (8 words)
0x40-0x4F  MVM Op1 output results (16 words)
0x50-0x5F  MVM Op2 output results (16 words)
0x60-0x6F  MVM Op3 output results (16 words)
0x70-0x7F  [reserved]
```

## UART Protocol

- **Baud rate**: 115,200 (configurable via `CLKS_PER_BIT` parameter, default 1085 for 125 MHz clock)
- **Frame format**: 8N1 (8 data bits, no parity, 1 stop bit)

### Packet Format

```
Write: [addr << 1 | 0] [byte0] [byte1] [byte2] [byte3]
Read:  [addr << 1 | 1] --> returns 4 bytes
```

The address byte's LSB is the R/W flag (0 = write, 1 = read). The upper 7 bits are the register address.

## Single-Cell Operations

### SREAD (Single Read)

Reads one ReRAM cell at the specified row/column address:
1. Set `row_adr` (0x10) and `col_adr` (0x11)
2. Write to 0x13 to trigger
3. Controller activates one WL DAC at 1.7V based on `row_adr[7:5]` (selects which of 8 WLs), sets `subset_row = row_adr[4:0]`
4. Activates one BL DAC based on `col_adr[5]`, sets `subset_col = col_adr[4:0]`
5. Reads `reading_result[5:0]` in ADC_READ state
6. Result stored in `reg_func1`, readable at address 0x13

### SWRITE (Single Write)

Programs one ReRAM cell with a voltage pulse:
1. Set `row_adr`, `col_adr`, and `w_pulse_width` (0x12) / `w_pulse_width2` (0x08)
2. Write to 0x14 to trigger
3. Controller generates a write pulse of configurable width (16-bit counter)
4. Supports FORMING mode (`wb_dat_i[1]` flag) with nested loops for multi-pulse conditioning

## Caravel Integration

The accelerator connects to the Caravel SoC through `user_project_wrapper`:

| Interface | Width | Usage |
|-----------|-------|-------|
| Wishbone slave (`wbs_*`) | 32-bit | Register access from management RISC-V core |
| Logic Analyzer (`la_*`) | 128-bit | Bidirectional probe (clock/reset override via LA[64:65]) |
| GPIO (`io_in/io_out/io_oeb`) | 38 pads | Counter output on GPIO[0:15] (example design) |
| IRQ (`user_irq`) | 3 lines | Maskable interrupts to management SoC |

## Simulation

### Co-Simulation (cosim/)

The primary test infrastructure for the MVM controller. Uses cocotb with a Python behavioral model of the ReRAM crossbar.

```
cosim/
  cosim_top.v       -- Verilog wrapper (wishbone_slave + DFFRAM)
  test_mvm_wb.py    -- MVM functional tests
  reram_models.py   -- Behavioral crossbar model (CrossbarModel)
  Makefile           -- cocotb build (Icarus Verilog)
```

**MVM stress tests in `test_mvm_wb.py`** (6 input patterns + 1 UART test):

| Test | Input Pattern | Description |
|------|--------------|-------------|
| `test_mvm_golden` | `[0x01,0x02,..]` ascending | Sequential byte pattern |
| `test_mvm_all_ones` | `0xFF` x 32 bytes | Every WL active, maximum current |
| `test_mvm_all_zeros` | `0x00` x 32 bytes | No WL active, verify zero output |
| `test_mvm_random` | Random bytes (seed=123) | Uniform random input vector |
| `test_mvm_single_bit` | 1 bit set per word | Sparse activation |
| `test_mvm_alternating` | `0xAA`/`0x55` checkerboard | Alternating bit pattern |
| `test_uart_write` | `[0xAA,0x55,0x12,0x34]` | UART-to-DFFRAM write path |

Each MVM test uses replay-based golden verification: the analog bridge logs all 1024 `reading_result` values, replays the controller's accumulation logic, and compares all 16 output words against DFFRAM contents. Each test uses a different random 256x64 conductance matrix.

**Sample outputs** (golden vs DFFRAM, all exact match):

```
[sequential]  Golden: 0x140e1212 0x11111112 0x14161313 ... 0x11131115 0x12151413
              DFFRAM: 0x140e1212 0x11111112 0x14161313 ... 0x11131115 0x12151413

[all-ones]    Golden: 0x5b5d5654 0x56565d59 0x5d58535d ... 0x55535857 0x545c5c58
              DFFRAM: 0x5b5d5654 0x56565d59 0x5d58535d ... 0x55535857 0x545c5c58

[all-zeros]   Golden: 0x00000000 0x00000000 0x00000000 ... 0x00000000 0x00000000
              DFFRAM: 0x00000000 0x00000000 0x00000000 ... 0x00000000 0x00000000

[random]      Golden: 0x201e2021 0x24201f25 0x201e2425 ... 0x22241d1e 0x19222120
              DFFRAM: 0x201e2021 0x24201f25 0x201e2425 ... 0x22241d1e 0x19222120

[single-bit]  Golden: 0x00000000 x 16  (current below ADC threshold)
              DFFRAM: 0x00000000 x 16

[alternating] Golden: 0x24252924 0x25252522 0x25242125 ... 0x27232323 0x20212322
              DFFRAM: 0x24252924 0x25252522 0x25242125 ... 0x27232323 0x20212322
```

**Behavioral model** (`CrossbarModel`):
- Accepts `wl_dacs[0:7]`, `subset_row`, `subset_col`
- Computes `I = G * V` for each active word line in the selected 8-row group
- Quantizes to 3-bit flash ADC per column
- Returns `reading_result[5:0]`

```bash
cd cosim
make                  # Run all tests
WAVES=1 make          # Run with VCD waveform dump
```

### Cocotb Integration Tests (verilog/dv/cocotb/)

Tests for the full Caravel chip (management core + user project):
- `counter_wb` -- Wishbone register write
- `counter_la` -- Logic Analyzer data path
- `counter_la_clk` -- LA-supplied clock
- `counter_la_reset` -- LA-supplied reset
- `gpio_test` -- GPIO configuration

### Controller Unit Tests (verilog/rtl/controller/)

Verilog testbenches for isolated controller verification:
- `tb_controller_simple_MVM.v` -- Basic MVM operations
- `tb_controller.v` -- Full controller test
- `tb_read.v` / `tb_write.v` -- Single-cell operations
- `tb_FORMing.v` -- Forming/conditioning sequence

## Analog Sub-Block Regression Tests (spice/tests/)

Automated regression suite for all analog blocks, covering both pre-layout (schematic) and post-layout (RCX parasitic-extracted) netlists. 27 testbenches, 600+ measurements, 29/29 MVM specs passing.

### Running Tests

```bash
cd spice/tests

python3 run_tests.py                          # Check all tests against golden.json
python3 run_tests.py --check-specs --report   # Also check MVM spec compliance
python3 run_tests.py --use-cache              # Skip unchanged sims (SHA-256 file hashing)
python3 run_tests.py --bless                  # Update golden.json after intentional changes
python3 run_tests.py --filter dac             # Run only tests matching substring
python3 run_tests.py --exclude _rcx           # Skip RCX tests (faster)
python3 run_tests.py --timeout 900            # Increase per-test timeout (bimux RCX needs ~600s)

python3 compare_rcx_delta.py --report         # Source vs RCX measurement comparison
```

### Testbenches

#### Source (pre-layout schematic, 13 tests)

| Testbench | Block | Type | Measurements | Key Specs |
|-----------|-------|------|-------------|-----------|
| `tb_opamp.sp` | opamp | DC sweep | 5 | Follower error < 50 mV at 1.0V, 2.0V |
| `tb_opamp_settle.sp` | opamp | Transient | 3 | 1% settling < 100 ns into 100 pF |
| `tb_opamp_sky130.sp` | opamp_sky130 | DC sweep | 5 | 1.8V follower error < 50 mV at 0.6V |
| `tb_opamp_adc.sp` | opamp_adc | DC sweep | 8 | Trip offset < 30 mV, swing > 2.5V |
| `tb_dac_wl.sp` | dac_wl | 16-code stair | 25 | Code 4 = 1.6-1.8V, monotonic steps > 50 mV |
| `tb_dac_bl.sp` | dac_bl | 16-code stair | 16 | Off state < 50 mV, max code 2.5-3.5V |
| `tb_dac_sl.sp` | dac_sl | Toggle | 4 | Low < 50 mV, swing > 0.5V |
| `tb_bimux_5bit.sp` | bimux_5bit | 32-code walk | 38 | Selection error < 50 mV |
| `tb_bimux_5bit_ron.sp` | bimux_5bit | On-resistance | 5 | Ron < 5 kOhm |
| `tb_tia.sp` | TIA | DC sweep | 16 | Gain >= 6 V/V, offset < 30 mV |
| `tb_flash_adc_3bit.sp` | flash_adc_3bit | DC sweep | 17 | Comparator thresholds trip above 1.5V |
| `tb_encoder.sp` | encoder | Truth table | 36 | Correct binary encoding for all 9 thermometer patterns |
| `tb_tia_adc_chain.sp` | TIA+ADC+encoder | Composite | 42 | Code span >= 5, code 0 at 0.4V, code 7 at 0.8V |

#### RCX (post-layout parasitic-extracted, 9 tests)

Each `tb_*_rcx.sp` swaps the `.include` path from `spice/src/` to `rcx/<block>/base/mag/<block>_rcx.spice` and changes the instantiation to use the `_rcx` subcircuit name. Port ordering is identical across all pairs.

| Testbench | RCX Netlist | Lines | Parasitic R | Parasitic C |
|-----------|-------------|-------|-------------|-------------|
| `tb_opamp_rcx.sp` | `opamp_rcx.spice` | 4,830 | 4,493 | 290 |
| `tb_opamp_settle_rcx.sp` | `opamp_rcx.spice` | 4,830 | 4,493 | 290 |
| `tb_dac_wl_rcx.sp` | `dac_wl_rcx.spice` | 21,155 | 20,418 | 579 |
| `tb_dac_bl_rcx.sp` | `dac_bl_rcx.spice` | 21,212 | 20,480 | 574 |
| `tb_dac_sl_rcx.sp` | `dac_sl_rcx.spice` | 4,307 | 4,164 | 97 |
| `tb_bimux_5bit_rcx.sp` | `bimux_rcx.spice` | 183,074 | 168,081 | 11,726 |
| `tb_bimux_5bit_ron_rcx.sp` | `bimux_rcx.spice` | 183,074 | 168,081 | 11,726 |
| `tb_tia_rcx.sp` | `TIA_rcx.spice` | 49,053 | 43,953 | 3,446 |
| `tb_flash_adc_3bit_rcx.sp` | `flash_adc_3bit_rcx.spice` | 93,047 | 86,182 | 4,835 |

#### Chain Debug/Fix Variants (5 tests)

| Testbench | Purpose |
|-----------|---------|
| `tb_chain_debug.sp` | Probes individual ADC comparator outputs at transition point |
| `tb_chain_debug2.sp` | Probes encoder y/r outputs to isolate wiring bug |
| `tb_chain_fixed.sp` | Reversed encoder wiring + vtop=1.10/vbot=0.82 -- all 8 codes visible |
| `tb_tia_adc_chain_recentered.sp` | Re-centered vtop/vbot (without wiring fix) |
| `tb_tia_adc_chain_sweep_vtop.sp` | Tightened ADC window exploration |

### RCX Delta Summary

129 measurements compared across 9 blocks. All blocks remain within spec post-layout.

| Block | Key Delta | Impact |
|-------|-----------|--------|
| **Opamp** | < 0.3 mV DC, +3.7 ns settling (+4.3%) | Negligible |
| **DAC WL** | Active codes < 10 mV, span improved +27 mV | Negligible |
| **DAC BL** | Active codes < 10 mV | Negligible |
| **DAC SL** | High output -36 mV (-1.4%) | Still 5x above swing spec |
| **Bimux select** | Max error 0.97 -> 0.21 mV (improved) | Better than source |
| **Bimux Ron** | +25 Ohm (+5.5%): 475 -> 501 Ohm | Still 10x under 5 kOhm spec |
| **TIA** | Gain 8.78 -> 8.45 V/V (-3.8%) | Resolves all 8 codes with re-centered window |
| **Flash ADC** | Output HIGH 2.07 -> 1.79 V (-13.6%) | Still above 1.50 V threshold |

### Known Issues and Fixes

#### Encoder Wiring Bug (critical, in top_full.sp)

The ADC-to-encoder bit ordering is inverted. ADC `out7` (lowest threshold, trips first as input increases) connects to encoder `i_7_` (highest thermometer bit), but should connect to `i_0_`. This causes the TIA-ADC-encoder chain to only produce code 0 and code 7 with no intermediate codes.

**Fix:** Reverse the 8-bit connection in `top_full.sp`:
```spice
* Before (broken):  XENC en adc_o0 adc_o1 adc_o2 adc_o3 adc_o4 adc_o5 adc_o6 adc_o7
* After (fixed):    XENC en adc_o7 adc_o6 adc_o5 adc_o4 adc_o3 adc_o2 adc_o1 adc_o0
```

**Verified:** `tb_chain_fixed.sp` confirms all 8 codes resolve in a ~30 mV input window with ~4 mV/code steps.

#### ADC Window Misalignment (high priority, top_full.sp)

The original ADC references (vtop=1.61V, vbot=0.82V, center=1.215V) are misaligned with the TIA output center (0.607V). The comparator input pair (`nfet_g5v0d10v5`, Vt~0.65V) requires inputs above ~0.8V, so vbot cannot be lowered.

**Fix:** Set vtop=1.10V, keep vbot=0.82V. This narrows the ADC window to 0.28V (tap spacing = 35 mV) centered closer to the TIA output range. With the encoder wiring fix, all 8 ADC codes are visible.

#### Comparator Offset Compensation (low priority)

The `opamp_adc` comparator has a systematic -24.4 mV offset from structural diff-pair asymmetry. This can be compensated by shifting vtop/vbot up by 24 mV (vtop=1.124, vbot=0.844).

## Build Commands

All commands run from the repo root:

```bash
# Environment setup
make setup                    # Install caravel, PDK, OpenLane, cocotb
make setup-cocotb             # Install cocotb simulation only

# Hardening (synthesis + place & route)
make user_proj_example        # Harden the user macro
make user_project_wrapper     # Harden the wrapper (after macro)
make harden                   # Harden all blocks

# Simulation
make cocotb-verify-all-rtl    # Run all RTL tests
make cocotb-verify-all-gl     # Run all gate-level tests

# Timing and precheck
make extract-parasitics
make create-spef-mapping
make caravel-sta
make run-precheck             # Shuttle submission validation
```

## File Structure

```
verilog/rtl/
  user_project_wrapper.v     -- Caravel top-level interface
  user_proj_example.v        -- User design (counter + MVM hooks)
  user_defines.v             -- GPIO mode configuration
  controller/
    wishbone_slave.v          -- Main controller FSM (2598 lines)
    DFFRAM128x32.v            -- 128x32-bit on-chip SRAM
    uart_module.v             -- UART protocol handler
    uart_rx.v                 -- UART receiver
    uart_tx.v                 -- UART transmitter
    encoder.v                 -- Priority encoder
    tb_*.v                    -- Unit testbenches

cosim/
  cosim_top.v                -- Simulation wrapper
  test_mvm_wb.py             -- MVM functional tests
  reram_models.py            -- Behavioral analog models

spice/
  src/                        -- Source (schematic) SPICE netlists
    opamp.sp, dacv3.sp, bimux.sp, tia_adc_v7.sp, top_full.sp
  tests/                      -- Regression test suite (27 testbenches)
    run_tests.py              -- Test runner (golden check + spec compliance)
    compare_rcx_delta.py      -- Source vs RCX delta comparison
    golden.json               -- Baseline measurements
    specs.json                -- MVM spec limits (29 specs)
    sim_cache.json            -- Result cache (SHA-256 hashed)
    tb_*.sp                   -- Testbenches (source, RCX, chain variants)

rcx/                          -- Post-layout RC-extracted netlists (from Magic ext2spice)
  opamp/, dac_wl/, dac_bl/, dac_sl/, bimux/, bimux_wl/,
  TIA/, flash_adc_3bit/, sw_bidir/

openlane/
  user_proj_example/          -- Macro hardening config
  user_project_wrapper/       -- Wrapper config (macro placement)
```

## License

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
