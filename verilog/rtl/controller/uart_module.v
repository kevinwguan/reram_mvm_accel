`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/12 15:35:31
// Design Name: 
// Module Name: uart_module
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


module uart_module
  #(parameter CLKS_PER_BIT = 1085)  // 예: 125 MHz clock, 115200 baud
  (
   input wire    i_Clock,
   input wire    i_Rx_Serial,
   input wire    reset_n,
   output wire   o_Tx_Serial,
   output reg [6:0]  control_addr,
   output reg        active_signal,
   output reg        RW_val, //=0 WRITE, =1 READ
   output reg [31:0] DATA_in,
   input wire [31:0] DATA_out,
   input wire sram_reading,
   input wire op_done
  );
  
    localparam BUSY = 7'h09;
    localparam ADDR_ROW = 7'h10;
	localparam ADDR_COL = 7'h11;
	localparam ADDR_PULWID = 7'h12;
	localparam ADDR_PULWID2 = 7'h08;
	localparam ADDR_SREAD_OP = 7'h13;
	localparam ADDR_SWRITE_OP = 7'h14;
	localparam ADDR_MVM_OP = 7'h15;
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
	//////////////////////////////////////////////above lines are updated for DFFRAM
  
  
  wire        w_Rx_DV;
  wire [7:0]  w_Rx_Byte;
  wire        w_Tx_Active;
  wire        w_Tx_Done;

  reg         r_Tx_DV = 0;
  reg [7:0]   r_Tx_Byte = 0;
  reg [4:0]   state;
  reg [31:0] reg_for_output = 0;
  reg        DV_signal_sended = 0, detect_Tx_done = 0, rx_data_load = 0;
  
  parameter IDLE                = 5'd0;
  parameter UART_ADDR_READ_S_W  = 5'd1;
  parameter UART_DATA_SINGLE_W  = 5'd2;
  parameter UART_ADDR_READ_M_W  = 5'd3;
  parameter UART_DATA_MULTI_W0  = 5'd4;
  parameter UART_DATA_MULTI_W1  = 5'd5;
  parameter UART_DATA_MULTI_W2  = 5'd6;
  parameter UART_DATA_MULTI_W3  = 5'd7;
  parameter UART_ADDR_READ_S_R  = 5'd8;
  parameter UART_ADDR_READ_M_R  = 5'd9;
  parameter UART_DATA_TX_S      = 5'd10;
  parameter UART_DATA_TX_M0     = 5'd11;
  parameter UART_DATA_TX_M1     = 5'd12;
  parameter UART_DATA_TX_M2     = 5'd13;
  parameter UART_DATA_TX_M3     = 5'd14;
  parameter TX_to_controller_W  = 5'd15;
  parameter RX_from_controller_S= 5'd16;
  parameter RX_from_controller_M= 5'd17;
  parameter TX_to_controller_S_R = 5'd18;
  parameter TX_to_controller_M_R = 5'd19;
  
  
    // UART 수신기 인스턴스
  uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) UART_RX_INST (
    .i_Clock(i_Clock),
    .i_Rx_Serial(i_Rx_Serial),
    .o_Rx_DV(w_Rx_DV),
    .o_Rx_Byte(w_Rx_Byte)
  );

  // UART 송신기 인스턴스
  uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) UART_TX_INST (
    .i_Clock(i_Clock),
    .i_Tx_DV(r_Tx_DV),
    .i_Tx_Byte(r_Tx_Byte),
    .o_Tx_Active(w_Tx_Active),
    .o_Tx_Serial(o_Tx_Serial),
    .o_Tx_Done(w_Tx_Done)
  );
  
  
  
  
  //////////////////////////////////////////////the block below is updated for DFFRAM
  always @(posedge i_Clock) begin
    if (~reset_n) begin
        active_signal <= 0;
        RW_val <= 0;
        control_addr <= 0;
        DATA_in <= 32'd0;
        r_Tx_DV <= 0;
        state<= IDLE;
    end
    else begin 
    case (state)
        IDLE: 
            begin
                active_signal <= 0;
                RW_val <= 0;
                control_addr <= 0;
                DATA_in <= 32'd0;
                r_Tx_DV <= 0;
                if (w_Rx_DV)
                begin
                //////////////////////////////////////////////lines below are updated for DFFRAM
                    control_addr[6:0] <= w_Rx_Byte[7:1];
                    if (w_Rx_Byte[0] == 0)
                        begin
                            if ((w_Rx_Byte[7:1] >= 7'h10)&&(w_Rx_Byte[7:1] <= 7'h15) || w_Rx_Byte[7:1] == ADDR_MVM_OP1 || w_Rx_Byte[7:1] == ADDR_MVM_OP2 || w_Rx_Byte[7:1] == ADDR_MVM_OP3 || w_Rx_Byte[7:1] == BUSY || w_Rx_Byte[7:1] == ADDR_PULWID2)
                                begin
                                    state <= UART_ADDR_READ_S_W;
                                end
                            else if ((w_Rx_Byte[7:1] >= 7'h16)&&(w_Rx_Byte[7:1] <= 7'h34)||(w_Rx_Byte[7:1] >= 7'h36)&&(w_Rx_Byte[7:1] <= 7'h4F)||(w_Rx_Byte[7:1] >= 7'h56)&&(w_Rx_Byte[7:1] <= 7'h7F)||(w_Rx_Byte[7:1] >= 7'h0D)&&(w_Rx_Byte[7:1] <= 7'h0F))
                                begin
                                    state <= UART_ADDR_READ_M_W;
                                end
                        end
                     else if (w_Rx_Byte[0] == 1)
                        begin
                            if ((w_Rx_Byte[7:1] >= 7'h10)&&(w_Rx_Byte[7:1] <= 7'h15) || w_Rx_Byte[7:1] == ADDR_MVM_OP1 || w_Rx_Byte[7:1] == ADDR_MVM_OP2 || w_Rx_Byte[7:1] == ADDR_MVM_OP3 || w_Rx_Byte[7:1] == BUSY || w_Rx_Byte[7:1] == ADDR_PULWID2)
                                begin
                                    state <= UART_ADDR_READ_S_R;
                                end
                            else if ((w_Rx_Byte[7:1] >= 7'h16)&&(w_Rx_Byte[7:1] <= 7'h34)||(w_Rx_Byte[7:1] >= 7'h36)&&(w_Rx_Byte[7:1] <= 7'h4F)||(w_Rx_Byte[7:1] >= 7'h56)&&(w_Rx_Byte[7:1] <= 7'h7F)||(w_Rx_Byte[7:1] >= 7'h0D)&&(w_Rx_Byte[7:1] <= 7'h0F))
                                begin
                                    state <= UART_ADDR_READ_M_R;
                                end
                        end
                end
                //////////////////////////////////////////////above lines are updated for DFFRAM
            end
        UART_ADDR_READ_S_W:
            begin
                active_signal <= 0;
                RW_val <= 0;
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_SINGLE_W;
                end
            end
        UART_DATA_SINGLE_W:
            begin
                DATA_in[7:0] <= w_Rx_Byte[7:0];
                DATA_in[31:8] <= 24'd0;
                active_signal <= 0;
                RW_val <= RW_val;
                control_addr <= control_addr;
                state <= TX_to_controller_W;
            end
        UART_ADDR_READ_M_W:
            begin
                active_signal <= 0;
                RW_val <= 0;
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_MULTI_W0;
                end
            end
        UART_DATA_MULTI_W0:
            begin
                active_signal <= 0;
                RW_val <= RW_val;
                if (~rx_data_load)
                begin
                    DATA_in[7:0] <= w_Rx_Byte[7:0];
                    rx_data_load <= 1;
                end
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_MULTI_W1;
                    rx_data_load <= 0;
                end
            end
        UART_DATA_MULTI_W1:
            begin
                active_signal <= 0;
                RW_val <= RW_val;
                if (~rx_data_load)
                begin
                    DATA_in[15:8] <= w_Rx_Byte[7:0];
                    rx_data_load <= 1;
                end
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_MULTI_W1;
                    rx_data_load <= 0;
                end
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_MULTI_W2;
                end
            end
        UART_DATA_MULTI_W2:
            begin
                active_signal <= 0;
                RW_val <= RW_val;
                if (~rx_data_load)
                begin
                    DATA_in[23:16] <= w_Rx_Byte[7:0];
                    rx_data_load <= 1;
                end
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_MULTI_W1;
                    rx_data_load <= 0;
                end
                if (w_Rx_DV)
                begin
                    state <= UART_DATA_MULTI_W3;
                end
            end
        UART_DATA_MULTI_W3:
            begin
                DATA_in[31:24] <= w_Rx_Byte[7:0];
                active_signal <= 0;
                RW_val <= RW_val;
                state <= TX_to_controller_W;
//                active_signal <= 1;
            end
            
        TX_to_controller_W:
            begin
                active_signal <= 1;
                //////////////////////////////////////////////lines below are updated for DFFRAM
                if ((control_addr == ADDR_SWRITE_OP)&&(DATA_in==8'b10)||control_addr == ADDR_MVM_OP||control_addr == ADDR_MVM_OP1||control_addr == ADDR_MVM_OP2||control_addr == ADDR_MVM_OP3) begin
                    if (~op_done)
                        state <= IDLE;
                    else
                        state <= state;
                end else
                    state <= IDLE;
                    //////////////////////////////////////////////above lines are updated for DFFRAM
            end
        UART_ADDR_READ_S_R:
            begin
                active_signal <= 0;
                RW_val <= 1;
                state <= TX_to_controller_S_R;
            end
        UART_ADDR_READ_M_R:
            begin
                active_signal <= 1;
                RW_val <= 1;
                if (sram_reading)
                begin
                    state <= RX_from_controller_M;
                end else begin
                    state <= state;
                end
            end
        TX_to_controller_S_R:
            begin
                active_signal <= 1;
                if ((control_addr!=ADDR_SREAD_OP)&&(control_addr!=ADDR_SWRITE_OP))
                begin
                    state <= RX_from_controller_S;
                end else begin
                    if (op_done)
                        state <= RX_from_controller_S;
                end
            end
        RX_from_controller_S:
            begin
                reg_for_output[31:0] <= DATA_out[31:0];
                state <= UART_DATA_TX_S;
            end
        UART_DATA_TX_S:
            begin
                r_Tx_Byte[7:0] <= DATA_out[7:0];
                r_Tx_DV <= 1;
                state <= IDLE;
            end
        RX_from_controller_M:
            begin
                reg_for_output[31:0] <= DATA_out[31:0];
                active_signal <= 0;
                if (~sram_reading) begin
                    state <= UART_DATA_TX_M0;
                end else begin
                    state <= state;
                end
            end
        UART_DATA_TX_M0:
            begin
                r_Tx_Byte <= reg_for_output[7:0];
                if (~DV_signal_sended)
                begin
                    r_Tx_DV <= 1;
                end
                else begin
                    r_Tx_DV <= 0;
                end
                if (r_Tx_DV)
                begin
                    DV_signal_sended <= 1;
                end
                if (w_Tx_Done)
                begin
                    detect_Tx_done <= 1;
                end
                if (~w_Tx_Done && detect_Tx_done)
                begin
                    state <= UART_DATA_TX_M1;
                    DV_signal_sended <= 0;
                    detect_Tx_done <= 0;
                end
            end
        UART_DATA_TX_M1:
            begin
                r_Tx_Byte <= reg_for_output[15:8];
                if (~DV_signal_sended)
                begin
                    r_Tx_DV <= 1;
                end
                else begin
                    r_Tx_DV <= 0;
                end
                if (r_Tx_DV)
                begin
                    DV_signal_sended <= 1;
                end
                if (w_Tx_Done)
                begin
                    detect_Tx_done <= 1;
                end
                if (~w_Tx_Done && detect_Tx_done)
                begin
                    state <= UART_DATA_TX_M2;
                    DV_signal_sended <= 0;
                    detect_Tx_done <= 0;
                end
            end
        UART_DATA_TX_M2:
            begin
                r_Tx_Byte <= reg_for_output[23:16];
                if (~DV_signal_sended)
                begin
                    r_Tx_DV <= 1;
                end
                else begin
                    r_Tx_DV <= 0;
                end
                if (r_Tx_DV)
                begin
                    DV_signal_sended <= 1;
                end
                if (w_Tx_Done)
                begin
                    detect_Tx_done <= 1;
                end
                if (~w_Tx_Done && detect_Tx_done)
                begin
                    state <= UART_DATA_TX_M3;
                    DV_signal_sended <= 0;
                    detect_Tx_done <= 0;
                end
            end
        UART_DATA_TX_M3:
            begin
                r_Tx_Byte <= reg_for_output[31:24];
                if (~DV_signal_sended)
                begin
                    r_Tx_DV <= 1;
                end
                else begin
                    r_Tx_DV <= 0;
                end
                if (r_Tx_DV)
                begin
                    DV_signal_sended <= 1;
                end
                if (w_Tx_Done)
                begin
                    detect_Tx_done <= 1;
                end
                if (~w_Tx_Done && detect_Tx_done)
                begin
                    state <= IDLE;
                    DV_signal_sended <= 0;
                    detect_Tx_done <= 0;
                end
            end
     endcase
     end
  end
  //////////////////////////////////////////////above lines are updated for DFFRAM
endmodule
