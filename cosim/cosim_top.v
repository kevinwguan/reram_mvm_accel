// cosim_top -- wrapper that instantiates wishbone_slave + DFFRAM128x32
// Mirrors the testbench hierarchy from tb_controller_simple_MVM.v

`timescale 1ns / 1ps

module cosim_top
  #(parameter CLKS_PER_BIT = 100)
  (
    input wire clk,
    input wire reset_n,
    input wire i_Rx_Serial,
    output wire o_Tx_Serial,

    // Thermometer-coded ADC inputs (8 comparator outputs per column)
    input wire [7:0] thermo_adc0,
    input wire [7:0] thermo_adc1,

    // Exposed for cocotb analog bridge
    output wire [3:0] WL_DAC0, WL_DAC1, WL_DAC2, WL_DAC3,
    output wire [3:0] WL_DAC4, WL_DAC5, WL_DAC6, WL_DAC7,
    output wire [3:0] BL_DAC0, BL_DAC1,
    output wire SL_DAC0, SL_DAC1,
    output wire [4:0] subset_row,
    output wire RW,
    output wire RW_b,
    output wire [4:0] subset_col
  );

  // Encoder: thermometer -> 3-bit binary per column
  wire [2:0] enc_y1, enc_y2;
  wire [5:0] reading_result;

  assign reading_result = {enc_y2, enc_y1};

  encoder u_enc (
    .i1 (thermo_adc0),
    .y1 (enc_y1),
    .i2 (thermo_adc1),
    .y2 (enc_y2)
  );

  // Internal DFFRAM wires
  wire        sclk;
  wire [6:0]  s_addr;
  wire        s_EN;
  wire [3:0]  s_WE;
  wire [31:0] s_DIN;
  wire [31:0] s_DOUT;

  wishbone_slave #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_ctrl (
    .clk            (clk),
    .reset_n        (reset_n),
    .reading_result (reading_result),
    .WL_DAC0(WL_DAC0), .WL_DAC1(WL_DAC1), .WL_DAC2(WL_DAC2), .WL_DAC3(WL_DAC3),
    .WL_DAC4(WL_DAC4), .WL_DAC5(WL_DAC5), .WL_DAC6(WL_DAC6), .WL_DAC7(WL_DAC7),
    .BL_DAC0(BL_DAC0), .BL_DAC1(BL_DAC1),
    .SL_DAC0(SL_DAC0), .SL_DAC1(SL_DAC1),
    .subset_row     (subset_row),
    .RW             (RW),
    .RW_b           (RW_b),
    .subset_col     (subset_col),
    .sclk           (sclk),
    .s_addr         (s_addr),
    .s_EN           (s_EN),
    .s_WE           (s_WE),
    .s_DIN          (s_DIN),
    .s_DOUT         (s_DOUT),
    .i_Rx_Serial    (i_Rx_Serial),
    .o_Tx_Serial    (o_Tx_Serial)
  );

  DFFRAM128x32 u_ram (
    .CLK (sclk),
    .WE0 (s_WE),
    .EN0 (s_EN),
    .A0  (s_addr),
    .Di0 (s_DIN),
    .Do0 (s_DOUT)
  );

endmodule
