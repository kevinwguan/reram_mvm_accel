`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/07/08 16:02:25
// Design Name: 
// Module Name: tb_controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_controller();

// setting(10 MHz clock, 115200 baud)
//  parameter CLKS_PER_BIT = 87;
//  parameter BIT_PERIOD = 8700; // ns (1 / 115200) * 1e93
// setting(100 MHz clock, 115200 baud)
  parameter CLKS_PER_BIT = 868;
  parameter BIT_PERIOD = 8680; // ns (1 / 115200) * 1e9

    localparam BUSY = 7'h09;
    localparam ADDR_ROW = 7'h10;
	localparam ADDR_COL = 7'h11;
	localparam ADDR_PULWID = 7'h12;
	localparam ADDR_PULWID2 = 7'h08;
	localparam ADDR_SREAD_OP = 7'h13;
	localparam ADDR_SWRITE_OP = 7'h14;
	localparam ADDR_MVM_OP0 = 7'h15;
	localparam ADDR_MVM_in0 = 7'h16;
	localparam ADDR_MVM_in1 = 7'h17;
	localparam ADDR_MVM_in2 = 7'h18;
	localparam ADDR_MVM_in3 = 7'h19;
	localparam ADDR_MVM_in4 = 7'h1A;
	localparam ADDR_MVM_in5 = 7'h1B;
	localparam ADDR_MVM_in6 = 7'h1C;
	localparam ADDR_MVM_in7 = 7'h1D;
	localparam ADDR_MVM_out0 = 7'h20;
	localparam ADDR_MVM_out1 = 7'h21;
	localparam ADDR_MVM_out2 = 7'h22;
	localparam ADDR_MVM_out3 = 7'h23;
	localparam ADDR_MVM_out4 = 7'h24;
	localparam ADDR_MVM_out5 = 7'h25;
	localparam ADDR_MVM_out6 = 7'h26;
	localparam ADDR_MVM_out7 = 7'h27;
	localparam ADDR_MVM_out8 = 7'h28;
	localparam ADDR_MVM_out9 = 7'h29;
	localparam ADDR_MVM_out10 = 7'h2A;
	localparam ADDR_MVM_out11 = 7'h2B;
	localparam ADDR_MVM_out12 = 7'h2C;
	localparam ADDR_MVM_out13 = 7'h2D;
	localparam ADDR_MVM_out14 = 7'h2E;
	localparam ADDR_MVM_out15 = 7'h2F;
	
	//////////////////////////////////////////////lines below are updated for DFFRAM
	localparam ADDR_MVM_OP1 = 7'h35;
	localparam ADDR_MVM_in1_0 = 7'h36;
	localparam ADDR_MVM_in1_1 = 7'h37;
	localparam ADDR_MVM_in1_2 = 7'h38;
	localparam ADDR_MVM_in1_3 = 7'h39;
	localparam ADDR_MVM_in1_4 = 7'h3A;
	localparam ADDR_MVM_in1_5 = 7'h3B;
	localparam ADDR_MVM_in1_6 = 7'h3C;
	localparam ADDR_MVM_in1_7 = 7'h3D;
	localparam ADDR_MVM_out1_0 = 7'h40;
	localparam ADDR_MVM_out1_1 = 7'h41;
	localparam ADDR_MVM_out1_2 = 7'h42;
	localparam ADDR_MVM_out1_3 = 7'h43;
	localparam ADDR_MVM_out1_4 = 7'h44;
	localparam ADDR_MVM_out1_5 = 7'h45;
	localparam ADDR_MVM_out1_6 = 7'h46;
	localparam ADDR_MVM_out1_7 = 7'h47;
	localparam ADDR_MVM_out1_8 = 7'h48;
	localparam ADDR_MVM_out1_9 = 7'h49;
	localparam ADDR_MVM_out1_10 = 7'h4A;
	localparam ADDR_MVM_out1_11 = 7'h4B;
	localparam ADDR_MVM_out1_12 = 7'h4C;
	localparam ADDR_MVM_out1_13 = 7'h4D;
	localparam ADDR_MVM_out1_14 = 7'h4E;
	localparam ADDR_MVM_out1_15 = 7'h4F;
	
	localparam ADDR_MVM_OP2 = 7'h55;
	localparam ADDR_MVM_in2_0 = 7'h56;
	localparam ADDR_MVM_in2_1 = 7'h57;
	localparam ADDR_MVM_in2_2 = 7'h58;
	localparam ADDR_MVM_in2_3 = 7'h59;
	localparam ADDR_MVM_in2_4 = 7'h5A;
	localparam ADDR_MVM_in2_5 = 7'h5B;
	localparam ADDR_MVM_in2_6 = 7'h5C;
	localparam ADDR_MVM_in2_7 = 7'h5D;
	localparam ADDR_MVM_out2_0 = 7'h60;
	localparam ADDR_MVM_out2_1 = 7'h61;
	localparam ADDR_MVM_out2_2 = 7'h62;
	localparam ADDR_MVM_out2_3 = 7'h63;
	localparam ADDR_MVM_out2_4 = 7'h64;
	localparam ADDR_MVM_out2_5 = 7'h65;
	localparam ADDR_MVM_out2_6 = 7'h66;
	localparam ADDR_MVM_out2_7 = 7'h67;
	localparam ADDR_MVM_out2_8 = 7'h68;
	localparam ADDR_MVM_out2_9 = 7'h69;
	localparam ADDR_MVM_out2_10 = 7'h6A;
	localparam ADDR_MVM_out2_11 = 7'h6B;
	localparam ADDR_MVM_out2_12 = 7'h6C;
	localparam ADDR_MVM_out2_13 = 7'h6D;
	localparam ADDR_MVM_out2_14 = 7'h6E;
	localparam ADDR_MVM_out2_15 = 7'h6F;
	
	localparam ADDR_MVM_OP3 = 7'h0C;
	localparam ADDR_MVM_in3_0 = 7'h0D;
	localparam ADDR_MVM_in3_1 = 7'h0E;
	localparam ADDR_MVM_in3_2 = 7'h0F;
	localparam ADDR_MVM_in3_3 = 7'h30;
	localparam ADDR_MVM_in3_4 = 7'h31;
	localparam ADDR_MVM_in3_5 = 7'h32;
	localparam ADDR_MVM_in3_6 = 7'h33;
	localparam ADDR_MVM_in3_7 = 7'h34;
	localparam ADDR_MVM_out3_0 = 7'h70;
	localparam ADDR_MVM_out3_1 = 7'h71;
	localparam ADDR_MVM_out3_2 = 7'h72;
	localparam ADDR_MVM_out3_3 = 7'h73;
	localparam ADDR_MVM_out3_4 = 7'h74;
	localparam ADDR_MVM_out3_5 = 7'h75;
	localparam ADDR_MVM_out3_6 = 7'h76;
	localparam ADDR_MVM_out3_7 = 7'h77;
	localparam ADDR_MVM_out3_8 = 7'h78;
	localparam ADDR_MVM_out3_9 = 7'h79;
	localparam ADDR_MVM_out3_10 = 7'h7A;
	localparam ADDR_MVM_out3_11 = 7'h7B;
	localparam ADDR_MVM_out3_12 = 7'h7C;
	localparam ADDR_MVM_out3_13 = 7'h7D;
	localparam ADDR_MVM_out3_14 = 7'h7E;
	localparam ADDR_MVM_out3_15 = 7'h7F;
	//uart read/write signal
	localparam uart_write = 1'b0;
	localparam uart_read = 1'b1;

reg clk_t;
reg reset_n_t;
reg [5:0] reading_result_t;

wire [4:0] subset_row_t;
wire RW_t;
wire [4:0] subset_col_t;

wire sclk_t;
wire [6:0] s_addr_t;
wire s_EN_t;
wire [3:0] s_WE_t;
wire [31:0] s_DIN_t;
wire [31:0] s_DOUT_t;

//reg [6:0] addr;
//reg [31:0] data_in;
//reg enable;
//reg rw;
//reg lang; // it is for 32-bit transmission

//wire [7:0] data_out;
//wire ready;

reg i_Rx_Serial = 1;
wire o_Tx_Serial;


wishbone_slave #(.CLKS_PER_BIT(CLKS_PER_BIT)) h1 (.clk (clk_t), 
    .reset_n (reset_n_t), 
    .reading_result (reading_result_t), // this signal will be connected to the ADC

    .subset_row (subset_row_t),         // This signal is for WL MUX
    .RW (RW_t),                         // It is for SL SW
    .subset_col (subset_col_t),         // This is for SL MUX
    .sclk (sclk_t),                     // for DFFRAM
    .s_addr (s_addr_t),                 // for DFFRAM
    .s_EN (s_EN_t),                     // for DFFRAM
    .s_WE (s_WE_t),                     // for DFFRAM
    .s_DIN (s_DIN_t),                   // for DFFRAM
    .s_DOUT (s_DOUT_t),                 // for DFFRAM
    .i_Rx_Serial(i_Rx_Serial),          // UART
    .o_Tx_Serial(o_Tx_Serial)           // UART
);

DFFRAM128x32 h2 (.CLK (sclk_t), .WE0 (s_WE_t), .EN0 (s_EN_t), .A0 (s_addr_t), .Di0 (s_DIN_t), .Do0 (s_DOUT_t));

// clock source 10 MHz (period: 100ns)
//always #(50) clk_t <= ~clk_t;

always #(5) clk_t <= ~clk_t;

// this block is for UART testing
integer i;

  task UART_WRITE_BYTE(input [7:0] i_Data);
    begin
      // Start bit (0)
      i_Rx_Serial <= 0;
      #(BIT_PERIOD);

      // Data bits (LSB first)
      for (i = 0; i < 8; i = i + 1) begin
        i_Rx_Serial <= i_Data[i];
        #(BIT_PERIOD);
      end

      // Stop bit (1)
      i_Rx_Serial <= 1;
      #(BIT_PERIOD);
    end
  endtask
  
    task UART_WRITE_ADDR(input [7:1] i_Data, input i_RW);
    begin
      // Start bit (0)
      i_Rx_Serial <= 0;
      #(BIT_PERIOD);

      // Data bits (LSB first)
      for (i = 0; i < 8; i = i + 1) begin
        if (i == 0)
            i_Rx_Serial <= i_RW;
        else
            i_Rx_Serial <= i_Data[i];
        #(BIT_PERIOD);
      end

      // Stop bit (1)
      i_Rx_Serial <= 1;
      #(BIT_PERIOD);
    end
  endtask
    
initial begin

    clk_t = 0;
    i_Rx_Serial <= 1;
    reset_n_t = 1;
    reading_result_t = 6'b11;
    #20 reset_n_t = 0;
    
    #1000;
    
    reset_n_t = 1;

    UART_WRITE_ADDR(ADDR_ROW, uart_write); // ROW
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'ha); // DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_COL, uart_write); // COL
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h4a); // DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_ROW, uart_read); // ROW READ
    #(BIT_PERIOD * 12);     // HOLD    
//    UART_WRITE_BYTE(8'h26);// DATA
//    #(BIT_PERIOD * 10);     // HOLD

    UART_WRITE_ADDR(ADDR_PULWID, uart_write); // PUL_WID
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h10); // DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_PULWID2, uart_write); // PUL_WID
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h27); // DATA
    #(BIT_PERIOD * 10);     // HOLD

    UART_WRITE_ADDR(ADDR_SWRITE_OP, uart_write); // SWRITE_sig
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // Single WRITE!!!!!!!!!!!!!!!!
    #(BIT_PERIOD * 110);     // HOLD
    UART_WRITE_ADDR(ADDR_SWRITE_OP, uart_read); // SWRITE_data
    #(BIT_PERIOD * 10);     // HOLD   

    //DFFRAM_WRITE
    UART_WRITE_ADDR(ADDR_MVM_in0, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in4, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in5, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in6, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in7, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b11001011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b00110011);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b10001100);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    //DFFRAM_READ
    UART_WRITE_ADDR(ADDR_MVM_in6, uart_read);
    #(BIT_PERIOD * 100);     // HOLD
    
    UART_WRITE_ADDR(ADDR_SREAD_OP, uart_write); // SREAD_sig
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // 
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_ADDR(ADDR_SREAD_OP, uart_read); // SREAD_data
    #(BIT_PERIOD * 10);     // HOLD    
    
    UART_WRITE_ADDR(ADDR_SWRITE_OP, uart_write); // SWRITE_sig
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // Single WRITE!!!!!!!!!!!!!!!!
    #(BIT_PERIOD * 110);     // HOLD
    UART_WRITE_ADDR(ADDR_SWRITE_OP, uart_read); // SWRITE_data
    #(BIT_PERIOD * 10);     // HOLD   
    
    UART_WRITE_ADDR(ADDR_SWRITE_OP, uart_write); // SWRITE_sig
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b10); // Single FORMing!!!!!!!!!!!!!!!!!!!!!!
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_OP0, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // 
    #(BIT_PERIOD * 10);     // HOLD

#1000000
reading_result_t = 6'b001001;
    //DFFRAM_WRITE
    UART_WRITE_ADDR(ADDR_MVM_in1_0, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'b1);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd2);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd3);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd4);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_1, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd5);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd6);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd7);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd8);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_2, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd9);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd10);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd11);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd12);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_3, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd13);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd14);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd15);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd16);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_4, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd17);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd18);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd19);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd20);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_5, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd21);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd22);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd23);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd24);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_6, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd25);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b01011010);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd26);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd27);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in1_7, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd28);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd29);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd30);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd31);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_OP1, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // 
    #(BIT_PERIOD * 10);     // HOLD
    #1000000
    
    reading_result_t = 6'b000001;
    //DFFRAM_WRITE
    UART_WRITE_ADDR(ADDR_MVM_in3_0, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd1);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_1, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd2);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_2, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd3);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_3, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd4);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_4, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd5);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_5, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd6);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_6, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd7);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in3_7, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd8);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_OP3, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // 
    #(BIT_PERIOD * 10);     // HOLD
    #1000000
    
    reading_result_t = 6'b001000;
    //DFFRAM_WRITE
    UART_WRITE_ADDR(ADDR_MVM_in2_0, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd1);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_1, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd2);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_2, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd3);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_3, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd4);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_4, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd5);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_5, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd6);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_6, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd7);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'b0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_in2_7, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'd8);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 10);     // HOLD
    UART_WRITE_BYTE(8'd0);// DATA
    #(BIT_PERIOD * 11);     // HOLD
    
    UART_WRITE_ADDR(ADDR_MVM_OP2, uart_write);
    #(BIT_PERIOD * 10);     // HOLD    
    UART_WRITE_BYTE(8'h0); // 
    #(BIT_PERIOD * 10);     // HOLD
    #1000000
    
    UART_WRITE_ADDR(7'h7F, uart_read);
    #(BIT_PERIOD * 100);     // HOLD
    
    $finish;
end
endmodule
