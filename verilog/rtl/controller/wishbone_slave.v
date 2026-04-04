`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/07/05 00:20:12
// Design Name: 
// Module Name: wishbone_slave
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


module wishbone_slave
  #(parameter CLKS_PER_BIT = 1085)  // ��: 125 MHz clock, 115200 baud
    (
    input wire clk,
    input wire reset_n,
    
    //////////////////////////////////////////////////wishbone bus's ports (not for use)
//    input wire [31:0] wb_adr_i,    // �ּ�
//    input wire [31:0] wb_dat_i,    // ������ �Է�
//    output reg [31:0] wb_dat_o,    // ������ ���?
//    input wire wb_we_i,            // ���� Ȱ��ȭ
//    input wire wb_stb_i,           // ���� ��ȣ
//    input wire wb_cyc_i,           // �ֱ� ��ȣ
//    output reg wb_ack_o,           // ���� ��ȣ
//    output reg [7:0] row_input,     //macro�� row control
//    output reg [1:0] col_input_s,    //macro�� col control
//    output reg [1:0] col_input_r,    //macro�� col control
//    output reg [3:0] WL_DAC_control, //macro�� WL voltage level control
//    output reg [3:0] BL_DAC_control, //macro�� BL voltage level control
//    output reg SL_DAC_control,  //macro�� SL voltage level control
    
    ///////////////////////////////////////////////////Macro's input ports
    output reg [3:0] WL_DAC0,
    output reg [3:0] WL_DAC1,
    output reg [3:0] WL_DAC2,
    output reg [3:0] WL_DAC3,
    output reg [3:0] WL_DAC4,
    output reg [3:0] WL_DAC5,
    output reg [3:0] WL_DAC6,
    output reg [3:0] WL_DAC7,
    output reg [3:0] BL_DAC0,
    output reg [3:0] BL_DAC1,
    output reg SL_DAC0,
    output reg SL_DAC1,
    output reg [4:0] subset_row,    //macro�� subset row MUX control
    output reg RW,                  //macro�� TIA, DAC switch control
    output wire RW_b,
    output reg [4:0] subset_col,     //macro�� col MUX control
    /////////////////////////////////////////////////Macro's output port
    input wire [5:0] reading_result,//macro���� �д� signal
    /////////////////////////////////////////////////DFFRAM control ports
    output reg sclk,
    output reg [6:0] s_addr,
    output reg s_EN,
    output reg [3:0] s_WE,
    output reg [31:0] s_DIN,
    input wire [31:0] s_DOUT,
    input wire i_Rx_Serial,
    output wire o_Tx_Serial
    );
    // �������� ����
    reg [7:0] row_adr;
    reg [7:0] col_adr;
    reg [7:0] w_pulse_width, w_pulse_width2;
    wire [15:0] w_pulse_width_16b;
    reg [31:0] reg_func1;
    reg [31:0] reg_func2;
    reg busy_signal;
    
    parameter [2:0] INIT = 3'd0, SREAD = 3'd1, SWRITE = 3'd2, MVM = 3'd3, ADC_READ = 3'd4, inter_SREAD = 3'd5, inter_SWRITE = 3'd6, inter_MVM = 3'd7;
    reg [2:0] state, next;
    reg op_done;
    reg ADC_READ_done;
    reg pulse_module_en;
    reg pulse_done;
    reg write_pulse;
    reg [15:0] counter, counter2;
//    reg [9:0] adjust_sram_addr;
    reg sram_write_en, sram_out_read;
    reg sram_write_done;
//    reg sram_write_counter;
    reg [31:0] MVM_input;
    reg MVM_read_en;
    reg MVM_read_start;
    reg sram_read_pause;
//    reg sram_MVM_done;
    reg [4:0] MVM_counter;
    reg [4:0] MVM_counter2;
    reg [31:0] meantime_result;
    reg [6:0] s_addr_middle, s_addr_result;
    reg [6:0] mvm_addr_saver;
    reg sram_read_flag;
    reg [4:0] i, j, k, x, y;
    reg k_iter_start, k_iter_done, j_iter_start, j_iter_done;
    reg sram_result_write, sram_result_write_done;
    reg MVM_done, MVM_op_done;
    reg wait_signal;
    reg FORM_en, FORM_done;
    reg z_iter_done, z_iter_start, y_iter_done, y_iter_start;
    reg [4:0] subset_row_M;    //macro�� subset row MUX control
    reg [4:0] subset_col_M;    //macro�� subset row MUX control
    reg [7:0] row_input_M;
    reg op_on;
    wire [6:0] addr_i2c;
    wire [31:0] din;
    reg [31:0] dout;
    wire active;
    reg [31:0] wb_dat_i;
    reg [6:0] wb_adr_i;
    reg [31:0] wb_dat_o;
    reg wb_we_i;
    reg wb_ack_o;
    wire RW_val;
    reg [3:0] BL_vol, WL_vol;
    ////////////////////////////////////////////////////////////////////////////////////FORMIng add
//i2c_slave_fix h1 (
//    .sda (sda),
//    .scl (scl),
//    .addr_i2c (addr_i2c),
//    .active_signal (active),
//    .full_dout (wb_dat_o),
//    .full_DATA (din),
//    .RW_val (RW_val),
//    .clk (clk)
//    );
    
uart_module #(.CLKS_PER_BIT(CLKS_PER_BIT)) h1 (
    .i_Rx_Serial (i_Rx_Serial),
    .o_Tx_Serial (o_Tx_Serial),
    .control_addr (addr_i2c),
    .active_signal (active),
    .DATA_out (wb_dat_o),
    .DATA_in (din),
    .RW_val (RW_val),
    .i_Clock (clk),
    .reset_n (reset_n),
    .sram_reading (sram_out_read),
    .op_done (op_done)
    );

    assign w_pulse_width_16b[15:8] = w_pulse_width2;
    assign w_pulse_width_16b[7:0]  = w_pulse_width;
    assign RW_b = ~RW;
always @(negedge reset_n or posedge active or posedge wb_ack_o) begin
    if (!reset_n) begin
        op_on <= 0;
//        wb_adr_i <= 7'b0;
    end
    else begin
        if (wb_ack_o == 1) begin
            op_on <= 0;
        end
        else if (active) begin
            op_on <= 1;
            wb_dat_i <= din;
            wb_we_i <= ~RW_val;
//            if (sram_write_done) begin
//                wb_adr_i <= 7'b0;
//            end
//            else
//                wb_adr_i <= addr_i2c;
        end
//        else wb_adr_i <= 7'b0;
    end
end

always @(negedge clk or negedge reset_n) begin
    if (!reset_n) begin
        wb_adr_i <= 7'b0;
    end
    else begin
        if (active) begin
            if (sram_write_done)
                wb_adr_i <= 7'b0;
            else
                wb_adr_i <= addr_i2c;
        end
        else
            wb_adr_i <= 7'b0;
    end
end
    
   always @(*) begin
    if (!reset_n) begin
        z_iter_done = 0;
    end
    else begin
        if (counter2 == w_pulse_width_16b) begin
            z_iter_done = 1;
        end
        else
            z_iter_done = 0;
    end
    end 
    
    
    always @(negedge clk or negedge reset_n) begin
        if (!reset_n) begin
            counter2 <= 0;
        end
        else begin
            if (!FORM_en) begin
                counter2 <= 0;
            end
            else if (z_iter_start == 1) begin
                if (counter2 == 0) begin
                    counter2 <= counter2 + 1;
                end
                else if (counter2 == w_pulse_width_16b) begin
                    counter2 <= 0;
                end
                else begin
                    counter2 <= counter2 + 1;
                end
            end
        end
    end
    
        always @(*) begin
        if (!reset_n) begin
            z_iter_start = 0;
            y_iter_done = 0;
        end
        else begin
            if (y == 6 && z_iter_done == 1) begin
                y_iter_done = 1;
                if (FORM_done)
                    z_iter_start = 0;//mod needed
                else
                    z_iter_start = 1;//mod needed
            end
            else if (y_iter_start) begin
                z_iter_start = 1;
                y_iter_done = 0;
            end
            else begin
                z_iter_start = 0;
                y_iter_done = 0;
            end
        end
    end
    
        
    always @(negedge clk or negedge reset_n) begin
        if (!reset_n) begin
                y <= 0;
        end
        else begin
            if (!FORM_en) begin
                    y <= 0;
            end
            else if (y_iter_start && FORM_en) begin
                if (y == 6 && counter2 == w_pulse_width_16b) begin
                    y <= 0;
                end
                else begin
                    if (z_iter_done == 1) begin
                        y <= y + 1;
                    end
                end
            end
        end
    end
    
        always @(*) begin
        if (!reset_n) begin
            y_iter_start = 0;
            FORM_done = 0;
        end
        else begin
            if (x == 5 && y_iter_done == 1) begin
                FORM_done = 1;
                y_iter_start = 0;
            end
            else if (FORM_en) begin
                y_iter_start = 1;
                FORM_done = 0;
            end
            else begin
                y_iter_start = 0;
                FORM_done = 0;
            end
        end
    end
    
    always @(negedge clk or negedge reset_n) begin
        if (!reset_n) begin
            x <= 0;
        end
        else begin
            if (!FORM_en&&(state != SWRITE)) begin
                x <= 0;
            end
            else if (FORM_en) begin
                if (x == 5 && y_iter_done) begin
                    x <= 0;
                end
                else begin
                    if (y_iter_done) begin
                        x <= x + 1;
                    end
                end
            end
        end
    end
    
    //////////////////////////////////////////////////////////////////////////////////////FORMIng add
    
    
    
    
    ///////////////////////////////////////////////////////////////////////////// for SRAM clock
    always @(*) begin
        sclk = ~clk;
    end
//    always @(negedge clk or negedge reset_n) begin
//        if (~reset_n || ~MVM_read_en) begin
//        end
//        else if (sram_read_flag) begin
//            subset_row <= 0;
//            subset_col <= 0;
//            for (i = 0; i < 32; i = i + 1) begin
//                for (j = 0; j < 8; j = j + 1) begin
//                    sram_read_pause <= 1;
//                    for (k = 0; k < 4; k = k + 1) begin
//                        case (k)
//                            0: row_input <= MVM_input[7:0];
//                            1: row_input <= MVM_input[15:8];
//                            2: row_input <= MVM_input[23:16];
//                            3: row_input <= MVM_input[31:24];
//                        endcase 
//                        subset_row <= subset_row + 1;
//                        meantime_result[15:0] <= meantime_result[15:0] + reading_result[2:0];
//                        meantime_result[31:16] <= meantime_result[31:16] + reading_result[5:3];
//                    end
//                end
//                subset_col <= subset_col + 1;
//            end
//        end
//    end


    always @(negedge clk or negedge reset_n) begin
    if (!reset_n) begin
            k <= 0;
            k_iter_done <= 0;
            meantime_result <= 0;
            sram_result_write <= 0; 
            subset_row_M <= 0;           
    end
    else begin
        if (!MVM_read_en) begin
            k <= 0;
            k_iter_done <= 0;
            meantime_result <= 0;
            sram_result_write <= 0; 
        end
        else if (sram_read_flag && k==5) begin
            k_iter_done <= k_iter_done;
            if (sram_result_write_done) begin
                sram_result_write <= 0;
                k <= 0;
                meantime_result <= 0;
            end
            else begin
                k <= k;
            end
        end
        else if (k_iter_start && sram_read_flag) begin
            if (k == 4) begin
                if (k_iter_done == 1) begin
                    if (i % 2 != 0 && j == 7) begin
                        k_iter_done <= 0;
                        k <= k + 1;
//                        s_DIN <= meantime_result;
                        sram_result_write <= 1;
                    end
                    else begin
                        k <= 0;
                        k_iter_done <= 0;
                    end
                end
                else begin
                    k <= k;
                    k_iter_done <= 1;
                end
            end
            else begin
                    k_iter_done <= 0;
                    subset_row_M <= subset_row_M + 1;
                    k <= k + 1;
                    if (i % 2 == 0) begin
                        meantime_result[23:16] <= meantime_result[23:16] + reading_result[2:0];
                        meantime_result[31:24] <= meantime_result[31:24] + reading_result[5:3];
                    end
                    else begin
                        meantime_result[7:0] <= meantime_result[7:0] + reading_result[2:0];
                        meantime_result[15:8] <= meantime_result[15:8] + reading_result[5:3];
                    end
                end
            end
        end
    end

    always @(negedge clk or negedge reset_n) begin
        if (!reset_n) begin
                j <= 0;
                k_iter_start <= 0;
                j_iter_done <= 0;
                sram_read_pause <= 0;
        end
        else begin
            if (!MVM_read_en) begin
                    j <= 0;
                    k_iter_start <= 0;
                    j_iter_done <= 0;
                    sram_read_pause <= 0;
            end
            else if (j_iter_start && sram_read_flag) begin
                if (j == 8) begin
                    j <= 0;
                    j_iter_done <= 1;
                    sram_read_pause <= 0;
                end
                else begin
                    j_iter_done <= 0;
                    if (k_iter_done == 1) begin
                        k_iter_start <= 0;
                        j <= j + 1;
                        sram_read_pause <= 0;
                    end
                    else begin
                        sram_read_pause <= 1;
                        k_iter_start <= 1;
                    end
                end
            end
        end
    end
    
    always @(negedge clk or negedge reset_n) begin
        if (!reset_n) begin
            i <= 0;
            j_iter_start <= 0;
            MVM_done <= 0;
            subset_col_M <= 0;
        end
        else begin
            if (!MVM_read_en&&(state != MVM)) begin
                i <= 0;
                j_iter_start <= 0;
                MVM_done <= 0;
                subset_col_M <= 0;
            end
            else if (sram_read_flag) begin
                if (i == 31 && j_iter_done) begin
                    MVM_done <= 1;
                    i <= 0;
                end
                else begin
                    if (j_iter_done) begin
                        j_iter_start <= 0;
                        subset_col_M <= subset_col_M + 1;
                        i <= i + 1;
                    end
                    else begin
                        j_iter_start <= 1;
                    end
                end
            end
        end
    end
    
                        
//    always @(*) begin
//        if (MVM_read_en) begin
//            col_input_s = 2'b11;
//            col_input_r = 2'b00;
//            RW = 1'b0;
//            BL_DAC_control = 4'b1;
//            WL_DAC_control = 4'b1000;
//            SL_DAC_control = 1'b0;
//        end
//    end
    ///////////////////////////////////////////////////////////////////////////// SRAM read for MVM
    always @(negedge clk or negedge reset_n) begin
    if (!reset_n) begin
        MVM_counter <= 0;
        MVM_input <= 0;
        MVM_read_start <= 0; 
        sram_read_flag <= 0;
    end
    else begin
        if (!MVM_read_en) begin
            MVM_counter <= 0;
            MVM_input <= 0;
            MVM_read_start <= 0; 
            sram_read_flag <= 0;
        end
        else if (MVM_counter == 1) begin
            MVM_read_start <= 1;
            MVM_counter <= MVM_counter + 1;
        end
        else if (MVM_counter == 2) begin
            MVM_read_start <= 0;
            MVM_counter <= MVM_counter + 1;
        end
        else if (MVM_counter == 3) begin
            MVM_input <= s_DOUT;
            sram_read_flag <= 1;
            MVM_counter <= MVM_counter + 1;
        end
        else if (MVM_counter == 6) begin
            if (~sram_read_pause) begin
                MVM_counter <= 0;
                sram_read_flag <= 0;
            end
            else
                MVM_counter <= MVM_counter;
        end
        else
            MVM_counter <= MVM_counter + 1; 
    end
end
    ///////////////////////////////////////////////////////////////////////////// SRAM read for MVM
    ///////////////////////////////////////////////////////////////////////////// SRAM write for MVM
    //////////////////////////////////////////////lines below are updated for DFFRAM
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            s_addr <= 0;
//            sram_write_counter <= 0;
            sram_result_write_done <= 0;
            MVM_counter2 <= 0;
        end
        else begin
            if (~sram_write_en && ~MVM_read_start && ~sram_result_write && ~sram_out_read) begin
                s_addr <= 0;
//                sram_write_counter <= 0;
                sram_result_write_done <= 0;
            end
            else if (MVM_read_start) begin
                if (MVM_counter2 == 0) begin
                    if (mvm_addr_saver == 7'h15) begin
                        s_addr <= 7'h0;
                        s_addr_middle <= 7'h0;
                    end
                    else if (mvm_addr_saver == 7'h35) begin
                        s_addr <= 7'h8;
                        s_addr_middle <= 7'h8;
                    end
                    else if (mvm_addr_saver == 7'h55) begin
                        s_addr <= 7'h30;
                        s_addr_middle <= 7'h30;
                    end
                    else if (mvm_addr_saver == 7'h0C) begin
                        s_addr <= 7'h38;
                        s_addr_middle <= 7'h38;
                    end
                    MVM_counter2 <= MVM_counter2 + 1;
                end
                else if (MVM_counter2 == 8) begin
                    MVM_counter2 <= 1;
                    if (mvm_addr_saver == 7'h15) begin
                        s_addr <= 7'h0;
                        s_addr_middle <= 7'h0;
                    end
                    else if (mvm_addr_saver == 7'h35) begin
                        s_addr <= 7'h8;
                        s_addr_middle <= 7'h8;
                    end
                    else if (mvm_addr_saver == 7'h55) begin
                        s_addr <= 7'h30;
                        s_addr_middle <= 7'h30;
                    end
                    else if (mvm_addr_saver == 7'h0C) begin
                        s_addr <= 7'h38;
                        s_addr_middle <= 7'h38;
                    end
                end
                else begin
                    s_addr <= s_addr_middle + 7'h1;
                    s_addr_middle <= s_addr_middle + 7'h1;
                    MVM_counter2 <= MVM_counter2 + 1;
                end
            end
            else if (sram_result_write) begin
                if (i == 1) begin
                    if (mvm_addr_saver == 7'h15) begin
                        s_addr <= 7'h10;
                        s_addr_result <= 7'h10;
                    end
                    else if (mvm_addr_saver == 7'h35) begin
                        s_addr <= 7'h40;
                        s_addr_result <= 7'h40;
                    end
                    else if (mvm_addr_saver == 7'h55) begin
                        s_addr <= 7'h50;
                        s_addr_result <= 7'h50;
                    end
                    else if (mvm_addr_saver == 7'h0C) begin
                        s_addr <= 7'h60;
                        s_addr_result <= 7'h60;
                    end
                    sram_result_write_done <= 1;
                end
                else begin
                    s_addr <= s_addr_result + 7'h1;
                    s_addr_result <= s_addr_result + 7'h1;
                    sram_result_write_done <= 1;
                end
            end
            else if (sram_write_en) begin
                case (wb_adr_i[6:0])
                    7'h16: s_addr <= 7'h0;
                    7'h17: s_addr <= 7'h1;
                    7'h18: s_addr <= 7'h2;
                    7'h19: s_addr <= 7'h3;
                    7'h1A: s_addr <= 7'h4;
                    7'h1B: s_addr <= 7'h5;
                    7'h1C: s_addr <= 7'h6;
                    7'h1D: s_addr <= 7'h7;
                    
                    7'h36: s_addr <= 7'h8; 
                    7'h37: s_addr <= 7'h9;
                    7'h38: s_addr <= 7'hA;
                    7'h39: s_addr <= 7'hB;
                    7'h3A: s_addr <= 7'hC;
                    7'h3B: s_addr <= 7'hD;
                    7'h3C: s_addr <= 7'hE;
                    7'h3D: s_addr <= 7'hF;
                    
                    7'h56: s_addr <= 7'h30;
                    7'h57: s_addr <= 7'h31;
                    7'h58: s_addr <= 7'h32;
                    7'h59: s_addr <= 7'h33;
                    7'h5A: s_addr <= 7'h34;
                    7'h5B: s_addr <= 7'h35;
                    7'h5C: s_addr <= 7'h36;
                    7'h5D: s_addr <= 7'h37;
                    7'h0D: s_addr <= 7'h38;
                    7'h0E: s_addr <= 7'h39;
                    7'h0F: s_addr <= 7'h3A;
                    7'h30: s_addr <= 7'h3B;
                    7'h31: s_addr <= 7'h3C;
                    7'h32: s_addr <= 7'h3D;
                    7'h33: s_addr <= 7'h3E;
                    7'h34: s_addr <= 7'h3F;
                endcase
            end
            else if (sram_out_read && state != MVM) begin
                case (wb_adr_i[6:0])
                    7'h16: s_addr <= 7'h0;
                    7'h17: s_addr <= 7'h1;
                    7'h18: s_addr <= 7'h2;
                    7'h19: s_addr <= 7'h3;
                    7'h1A: s_addr <= 7'h4;
                    7'h1B: s_addr <= 7'h5;
                    7'h1C: s_addr <= 7'h6;
                    7'h1D: s_addr <= 7'h7;
                    7'h20: s_addr <= 7'h10;
                    7'h21: s_addr <= 7'h11;
                    7'h22: s_addr <= 7'h12;
                    7'h23: s_addr <= 7'h13;
                    7'h24: s_addr <= 7'h14;
                    7'h25: s_addr <= 7'h15;
                    7'h26: s_addr <= 7'h16;
                    7'h27: s_addr <= 7'h17;
                    7'h28: s_addr <= 7'h18;
                    7'h29: s_addr <= 7'h19;
                    7'h2A: s_addr <= 7'h1A;
                    7'h2B: s_addr <= 7'h1B;
                    7'h2C: s_addr <= 7'h1C;
                    7'h2D: s_addr <= 7'h1D;
                    7'h2E: s_addr <= 7'h1E;
                    7'h2F: s_addr <= 7'h1F;
                    
                    7'h36: s_addr <= 7'h8; 
                    7'h37: s_addr <= 7'h9;
                    7'h38: s_addr <= 7'hA;
                    7'h39: s_addr <= 7'hB;
                    7'h3A: s_addr <= 7'hC;
                    7'h3B: s_addr <= 7'hD;
                    7'h3C: s_addr <= 7'hE;
                    7'h3D: s_addr <= 7'hF;
                    
                    7'h56: s_addr <= 7'h30;
                    7'h57: s_addr <= 7'h31;
                    7'h58: s_addr <= 7'h32;
                    7'h59: s_addr <= 7'h33;
                    7'h5A: s_addr <= 7'h34;
                    7'h5B: s_addr <= 7'h35;
                    7'h5C: s_addr <= 7'h36;
                    7'h5D: s_addr <= 7'h37;
                    7'h0D: s_addr <= 7'h38;
                    7'h0E: s_addr <= 7'h39;
                    7'h0F: s_addr <= 7'h3A;
                    7'h30: s_addr <= 7'h3B;
                    7'h31: s_addr <= 7'h3C;
                    7'h32: s_addr <= 7'h3D;
                    7'h33: s_addr <= 7'h3E;
                    7'h34: s_addr <= 7'h3F;
                    
                    7'h40: s_addr <= 7'h40;
                    7'h41: s_addr <= 7'h41;
                    7'h42: s_addr <= 7'h42;
                    7'h43: s_addr <= 7'h43;
                    7'h44: s_addr <= 7'h44;
                    7'h45: s_addr <= 7'h45;
                    7'h46: s_addr <= 7'h46;
                    7'h47: s_addr <= 7'h47;
                    7'h48: s_addr <= 7'h48;
                    7'h49: s_addr <= 7'h49;
                    7'h4A: s_addr <= 7'h4A;
                    7'h4B: s_addr <= 7'h4B;
                    7'h4C: s_addr <= 7'h4C;
                    7'h4D: s_addr <= 7'h4D;
                    7'h4E: s_addr <= 7'h4E;
                    7'h4F: s_addr <= 7'h4F;
                    
                    7'h60: s_addr <= 7'h50;
                    7'h61: s_addr <= 7'h51;
                    7'h62: s_addr <= 7'h52;
                    7'h63: s_addr <= 7'h53;
                    7'h64: s_addr <= 7'h54;
                    7'h65: s_addr <= 7'h55;
                    7'h66: s_addr <= 7'h56;
                    7'h67: s_addr <= 7'h57;
                    7'h68: s_addr <= 7'h58;
                    7'h69: s_addr <= 7'h59;
                    7'h6A: s_addr <= 7'h5A;
                    7'h6B: s_addr <= 7'h5B;
                    7'h6C: s_addr <= 7'h5C;
                    7'h6D: s_addr <= 7'h5D;
                    7'h6E: s_addr <= 7'h5E;
                    7'h6F: s_addr <= 7'h5F;
                    
                    7'h70: s_addr <= 7'h60;
                    7'h71: s_addr <= 7'h61;
                    7'h72: s_addr <= 7'h62;
                    7'h73: s_addr <= 7'h63;
                    7'h74: s_addr <= 7'h64;
                    7'h75: s_addr <= 7'h65;
                    7'h76: s_addr <= 7'h66;
                    7'h77: s_addr <= 7'h67;
                    7'h78: s_addr <= 7'h68;
                    7'h79: s_addr <= 7'h69;
                    7'h7A: s_addr <= 7'h6A;
                    7'h7B: s_addr <= 7'h6B;
                    7'h7C: s_addr <= 7'h6C;
                    7'h7D: s_addr <= 7'h6D;
                    7'h7E: s_addr <= 7'h6E;
                    7'h7F: s_addr <= 7'h6F;
                    
                    //////////////////////////////////////////////above lines are updated for DFFRAM
                endcase
            end
            else
                sram_result_write_done <= 0;
        end
    end
            ////////////////////////////////////////////////////////
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            s_EN <= 0;
            s_WE <= 0;
        end
        else begin
            if (!sram_write_en && !MVM_read_start && !sram_result_write && !sram_out_read) begin
                s_EN <= 0;
                s_WE <= 0;
            end
            else if (MVM_read_start || sram_out_read) begin
                s_EN <= 1;
                s_WE <= 0;
            end
            else if (!sram_write_done || sram_write_en) begin
                s_EN <= 1;
                s_WE <= 4'b1111;
            end
            else begin
                s_EN <= 0;
                s_WE <= 0;
            end
        end
    end
    //////////////////////////////////////////////////////////////// SRAM read,write control
always @(posedge sclk or negedge reset_n) begin
    if (!reset_n) begin
        sram_write_done <= 0;
    end
    else begin
        if (!sram_write_en && !sram_result_write) begin
            sram_write_done <= 0;
        end
        else if (s_EN == 1 && s_WE == 4'hF) begin
            sram_write_done <= 1;
        end
        else begin
            sram_write_done <= 0;
        end
    end
end
/////////////////////////////////////////////////// SRAM write for MVM

///////////////////////////////////////////////////
//    always @(negedge  clk or negedge reset_n) begin
//        if (~reset_n || ~MVM_read_start) begin
//            adjust_sram_addr <= 0;
//            sram_MVM_done <= 0;
//        end
//        else if (adjust_sram_addr == 0 && MVM_read_start)
//            adjust_sram_addr <= 10'h100;
//        else if ((adjust_sram_addr == 10'h100 || adjust_sram_addr == 10'h120 || adjust_sram_addr == 10'h140 || adjust_sram_addr == 10'h160 || adjust_sram_addr == 10'h180 || adjust_sram_addr == 10'h1A0 || adjust_sram_addr == 10'h1C0 || adjust_sram_addr == 10'h1E0) && sram_read_pause == 1)
//            adjust_sram_addr <= adjust_sram_addr;
//        else if ((adjust_sram_addr == 10'h100 || adjust_sram_addr == 10'h120 || adjust_sram_addr == 10'h140 || adjust_sram_addr == 10'h160 || adjust_sram_addr == 10'h180 || adjust_sram_addr == 10'h1A0 || adjust_sram_addr == 10'h1C0 || adjust_sram_addr == 10'h1E0) && sram_read_pause == 0) begin
//            adjust_sram_addr <= adjust_sram_addr + 10'h20;
//        end
//        else if (adjust_sram_addr == 10'h1E0) begin
//            adjust_sram_addr <= 0;
//            sram_MVM_done <= 1;
//        end
//        else
//            adjust_sram_addr <= adjust_sram_addr + 10'h20;
//    end
/////////////////////////////////////////////////////read�� �� �κ�
//    always @(posedge clk or negedge clk or negedge reset_n) begin
//        if (~reset_n || ~MVM_read_start) begin
//            s_CSb <= 1;
//            s_WEb <= 1;
//        end
//        else if (~clk && ~sram_read_pause) begin
//            s_CSb <= 0;
//            s_WEb <= 1;
//            reg_func3 <= s_DOUT;
//        end
//        else if (clk && ~sram_read_pause) begin
//            s_CSb <= 1;
//            s_WEb <= 1;
//        end
//    end
    /////////////////////////////////////////////////////////////////////////////////////////Multi-read part
//    always @(posedge clk or negedge reset_n) begin
//        if (~reset_n || ~MVM_read_start) begin
//            MVM_counter <= 0;
//        end
//        else if (MVM_counter == 1) begin
//            sram_read_pause <= 1;
//        end
//        else begin
//            MVM_counter <= MVM_counter + 1;
//        end
//    end
//    always @(*) begin
//        if (MVM_counter == 1) begin
//            row_input = reg_func3[31:24];
//            col_input_s = 2'b11;
//            subset_row = 5'b0;
//            subset_col = 5'b0;
//            BL_DAC_control = 4'b1;
//            WL_DAC_control = 4'b1000;
//            SL_DAC_control = 1'b0;
//        end
//        else if (MVM_counter == 2) begin
//            meantime_result[31:26] = reading_result;
//        end
//        else if (MVM_counter == 3) begin
//            row_input = reg_func3[23:16];
//            col_input_s = 2'b11;
//            subset_row = 5'b1;
//            subset_col = 5'b0;
//            BL_DAC_control = 4'b1;
//            WL_DAC_control = 4'b1000;
//            SL_DAC_control = 1'b0;
//        end
//        else if (MVM_counter == 4) begin
//            meantime_result[25:20] = reading_result;
//        end
//        else if (MVM_counter == 5) begin
//            row_input = reg_func3[15:8];
//            col_input_s = 2'b11;
//            subset_row = 5'b10;
//            subset_col = 5'b0;
//            BL_DAC_control = 4'b1;
//            WL_DAC_control = 4'b1000;
//            SL_DAC_control = 1'b0;
//        end
//        else if (MVM_counter == 6) begin
//            meantime_result[19:14] = reading_result;
//        end
//        else if (MVM_counter == 7) begin
//            row_input = reg_func3[7:0];
//            col_input_s = 2'b11;
//            subset_row = 5'b11;
//            subset_col = 5'b0;
//            BL_DAC_control = 4'b1;
//            WL_DAC_control = 4'b1000;
//            SL_DAC_control = 1'b0;
//        end
//        else if (MVM_counter == 8) begin
//            meantime_result[13:8] = reading_result;
//        end
//    end
    /////////////////////////////////////////////////////////////////////////////
    ///////////////////////////////////////////////////////////////////////////// write pulse �����?
    always @(negedge  clk or negedge reset_n) begin
    if (!reset_n) begin
        counter = 0;
        write_pulse = 0;
        pulse_done = 0;
    end
    else begin
        if (!pulse_module_en) begin
            counter = 0;
            write_pulse = 0;
            pulse_done = 0;
        end
        else begin
            if (counter == 0) begin
                write_pulse = 1;
                counter = counter + 1;
            end
            else if (counter == w_pulse_width_16b) begin
                write_pulse = ~write_pulse;
                pulse_done = 1;
                counter = 0;
            end
            else
                counter = counter + 1;
        end
    end
end
    ////////////////////////////////////////////////////////////////////////////wishbone ports
    //////////////////////////////////////////////lines below are updated for DFFRAM
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            // ���� �� �������� �ʱ�ȭ
            row_adr <= 8'b0;
            col_adr <= 8'b0;
            w_pulse_width <= 8'd255; // initial pulse_width
            w_pulse_width2 <= 8'd0;
            mvm_addr_saver <= 7'h0;
            //reg_func1 <= 32'b0;
            //reg_func2 <= 32'b0;
            //reg_func3 <= 32'b0;
            wb_ack_o <= 1'b0;
        end else begin
            if (op_on) begin
                // ���� ����
                if (wb_we_i) begin
                    case (wb_adr_i[6:0])
                        7'h08: w_pulse_width2 <= wb_dat_i[7:0];
                        7'h10: row_adr <= wb_dat_i[7:0];
                        7'h11: col_adr <= wb_dat_i[7:0];
                        7'h12: w_pulse_width <= wb_dat_i[7:0];
                        7'h13: begin wb_dat_o <= reg_func1; mvm_addr_saver <= wb_adr_i; end//?
                        7'h14: begin wb_dat_o <= reg_func2; mvm_addr_saver <= wb_adr_i; end//?
                        7'h15, 7'h35, 7'h55, 7'h0C: mvm_addr_saver <= wb_adr_i; //this line is for mvm_op
                        7'h16: s_DIN <= wb_dat_i;
                        7'h17: s_DIN <= wb_dat_i;
                        7'h18: s_DIN <= wb_dat_i;
                        7'h19: s_DIN <= wb_dat_i;
                        7'h1A: s_DIN <= wb_dat_i;
                        7'h1B: s_DIN <= wb_dat_i;
                        7'h1C: s_DIN <= wb_dat_i;
                        7'h1D: s_DIN <= wb_dat_i;
                        7'h36,7'h37,7'h38,7'h39,7'h3A,7'h3B,7'h3C,7'h3D,
                        7'h56,7'h57,7'h58,7'h59,7'h5A,7'h5B,7'h5C,7'h5D,
                        7'h0D,7'h0E,7'h0F,7'h30,7'h31,7'h32,7'h33,7'h34: s_DIN <= wb_dat_i;
                    endcase
                end
                // �б� ����
                else begin
                    if (state == MVM) begin
                        case (wb_adr_i[6:0])
                        7'h09: wb_dat_o <= busy_signal;
                        7'h10: begin wb_dat_o[7:0] <= row_adr; wb_dat_o[31:8] <= 24'b0; end
                        7'h11: begin wb_dat_o[7:0] <= col_adr; wb_dat_o[31:8] <= 24'b0; end
                        7'h12: begin wb_dat_o[7:0] <= w_pulse_width; wb_dat_o[31:8] <= 24'b0; end
                        7'h08: begin wb_dat_o[7:0] <= w_pulse_width2; wb_dat_o[31:8] <= 24'b0; end
                        7'h13: wb_dat_o <= reg_func1;
                        7'h14: wb_dat_o <= reg_func2;
                        7'h16: wb_dat_o <= 1;
                        7'h17: wb_dat_o <= 1;
                        7'h18: wb_dat_o <= 1;
                        7'h19: wb_dat_o <= 1;
                        7'h1A: wb_dat_o <= 1;
                        7'h1B: wb_dat_o <= 1;
                        7'h1C: wb_dat_o <= 1;
                        7'h1D: wb_dat_o <= 1;
                        7'h20: wb_dat_o <= 1;
                        7'h21: wb_dat_o <= 1;
                        7'h22: wb_dat_o <= 1;
                        7'h23: wb_dat_o <= 1;
                        7'h24: wb_dat_o <= 1;
                        7'h25: wb_dat_o <= 1;
                        7'h26: wb_dat_o <= 1;
                        7'h27: wb_dat_o <= 1;
                        7'h28: wb_dat_o <= 1;
                        7'h29: wb_dat_o <= 1;
                        7'h2A: wb_dat_o <= 1;
                        7'h2B: wb_dat_o <= 1;
                        7'h2C: wb_dat_o <= 1;
                        7'h2D: wb_dat_o <= 1;
                        7'h2E: wb_dat_o <= 1;
                        7'h2F: wb_dat_o <= 1; //busy signal
                    endcase
                    if (k == 5)
                        s_DIN <= meantime_result;
                    end
                    else
                    case (wb_adr_i[6:0])
                        7'h09: wb_dat_o <= busy_signal;
                        7'h10: wb_dat_o <= row_adr;
                        7'h11: wb_dat_o <= col_adr;
                        7'h12: wb_dat_o <= w_pulse_width;
                        7'h08: wb_dat_o <= w_pulse_width2;
                        7'h13: wb_dat_o <= reg_func1;
                        7'h14: wb_dat_o <= reg_func2;
//                        7'h8: wb_dat_o <= reg_func3;
                        7'h16: wb_dat_o <= s_DOUT;
                        7'h17: wb_dat_o <= s_DOUT;
                        7'h18: wb_dat_o <= s_DOUT;
                        7'h19: wb_dat_o <= s_DOUT;
                        7'h1A: wb_dat_o <= s_DOUT;
                        7'h1B: wb_dat_o <= s_DOUT;
                        7'h1C: wb_dat_o <= s_DOUT;
                        7'h1D: wb_dat_o <= s_DOUT;
                        7'h20: wb_dat_o <= s_DOUT;
                        7'h21: wb_dat_o <= s_DOUT;
                        7'h22: wb_dat_o <= s_DOUT;
                        7'h23: wb_dat_o <= s_DOUT;
                        7'h24: wb_dat_o <= s_DOUT;
                        7'h25: wb_dat_o <= s_DOUT;
                        7'h26: wb_dat_o <= s_DOUT;
                        7'h27: wb_dat_o <= s_DOUT;
                        7'h28: wb_dat_o <= s_DOUT;
                        7'h29: wb_dat_o <= s_DOUT;
                        7'h2A: wb_dat_o <= s_DOUT;
                        7'h2B: wb_dat_o <= s_DOUT;
                        7'h2C: wb_dat_o <= s_DOUT;
                        7'h2D: wb_dat_o <= s_DOUT;
                        7'h2E: wb_dat_o <= s_DOUT;
                        7'h2F: wb_dat_o <= s_DOUT;
                        
                        7'h36,7'h37,7'h38,7'h39,7'h3A,7'h3B,7'h3C,7'h3D,
                        
                        7'h56,7'h57,7'h58,7'h59,7'h5A,7'h5B,7'h5C,7'h5D,
                        7'h0D,7'h0E,7'h0F,
                        7'h30,7'h31,7'h32, 7'h33, 7'h34,
                        7'h40, 7'h41, 7'h42, 7'h43, 7'h44, 7'h45, 7'h46, 7'h47, 7'h48, 7'h49, 7'h4A, 7'h4B, 7'h4C, 7'h4D, 7'h4E, 7'h4F, 
                        7'h60, 7'h61, 7'h62, 7'h63, 7'h64, 7'h65, 7'h66, 7'h67, 7'h68, 7'h69, 7'h6A, 7'h6B, 7'h6C, 7'h6D, 7'h6E, 7'h6F, 
                        7'h70, 7'h71, 7'h72, 7'h73, 7'h74, 7'h75, 7'h76, 7'h77, 7'h78, 7'h79, 7'h7A, 7'h7B, 7'h7C, 7'h7D, 7'h7E, 7'h7F: wb_dat_o <= s_DOUT;
                    endcase
                end
                if (state == MVM) begin
                case (wb_adr_i[6:0])
                    7'h16, 7'h17, 7'h18, 7'h19, 7'h1A, 7'h1B, 7'h1C, 7'h1D, 7'h20, 7'h21, 7'h22, 7'h23, 7'h24, 7'h25, 7'h26, 7'h27, 7'h28, 7'h29, 7'h2A, 7'h2B, 7'h2C, 7'h2D, 7'h2E, 7'h2F,
                    7'h36,7'h37,7'h38,7'h39,7'h3A,7'h3B,7'h3C,7'h3D,
                    7'h56,7'h57,7'h58,7'h59,7'h5A,7'h5B,7'h5C,7'h5D,
                    7'h0D,7'h0E,7'h0F,
                    7'h30,7'h31,7'h32, 7'h33, 7'h34,
                    7'h40, 7'h41, 7'h42, 7'h43, 7'h44, 7'h45, 7'h46, 7'h47, 7'h48, 7'h49, 7'h4A, 7'h4B, 7'h4C, 7'h4D, 7'h4E, 7'h4F, 
                    7'h60, 7'h61, 7'h62, 7'h63, 7'h64, 7'h65, 7'h66, 7'h67, 7'h68, 7'h69, 7'h6A, 7'h6B, 7'h6C, 7'h6D, 7'h6E, 7'h6F, 
                    7'h70, 7'h71, 7'h72, 7'h73, 7'h74, 7'h75, 7'h76, 7'h77, 7'h78, 7'h79, 7'h7A, 7'h7B, 7'h7C, 7'h7D, 7'h7E, 7'h7F: wb_ack_o <= 1'b1;
                endcase
                    if (k == 5)
                        s_DIN <= meantime_result;
                end else if (~wb_we_i && op_on && state != MVM) begin
                case (wb_adr_i[6:0])
                    7'h16, 7'h17, 7'h18, 7'h19, 7'h1A, 7'h1B, 7'h1C, 7'h1D, 7'h20, 7'h21, 7'h22, 7'h23, 7'h24, 7'h25, 7'h26, 7'h27, 7'h28, 7'h29, 7'h2A, 7'h2B, 7'h2C, 7'h2D, 7'h2E, 7'h2F,
                    7'h36,7'h37,7'h38,7'h39,7'h3A,7'h3B,7'h3C,7'h3D,
                    7'h56,7'h57,7'h58,7'h59,7'h5A,7'h5B,7'h5C,7'h5D,
                    7'h0D,7'h0E,7'h0F,
                    7'h30,7'h31,7'h32, 7'h33, 7'h34,
                    7'h40, 7'h41, 7'h42, 7'h43, 7'h44, 7'h45, 7'h46, 7'h47, 7'h48, 7'h49, 7'h4A, 7'h4B, 7'h4C, 7'h4D, 7'h4E, 7'h4F, 
                    7'h60, 7'h61, 7'h62, 7'h63, 7'h64, 7'h65, 7'h66, 7'h67, 7'h68, 7'h69, 7'h6A, 7'h6B, 7'h6C, 7'h6D, 7'h6E, 7'h6F, 
                    7'h70, 7'h71, 7'h72, 7'h73, 7'h74, 7'h75, 7'h76, 7'h77, 7'h78, 7'h79, 7'h7A, 7'h7B, 7'h7C, 7'h7D, 7'h7E, 7'h7F: begin wb_ack_o <= wait_signal; wait_signal <= 1'b1; end
                endcase
                    if (k == 5)
                        s_DIN <= meantime_result;
                end
                if (ADC_READ_done || wb_adr_i == 7'h11 || wb_adr_i == 7'h10 || wb_adr_i == 7'h12 || sram_write_done || (MVM_read_start && i ==0))
                    wb_ack_o <= 1'b1; // ���� ��ȣ ����
                    if (k == 5)
                        s_DIN <= meantime_result;
                end
                else begin 
                    wb_ack_o <= 1'b0; // ���� ��ȣ ��Ȱ��ȭ
                    wait_signal <= 1'b0;
                    if (k == 5)
                        s_DIN <= meantime_result;
                end
            end
        end
        //////////////////////////////////////////////above lines are updated for DFFRAM

////////////////////////////////////
//always @(*) begin
//    if (!reset_n) begin
//        result_from_sram = 0;
//    end
//end
/////////////////////////////////////���� �ʿ�


////////////////////////Upper codes: for slave ports below codes: op_done signals

always @(*) begin
    if (!reset_n) begin
        op_done = 1'b0;
     end
    else if (state == INIT)
        op_done = 0;
    else if (state == SREAD)
        op_done = 1;
    else if (state == SWRITE)
        op_done = 1;
    else if (state == MVM)
        op_done = 1;
    else if (state == ADC_READ) begin
        op_done = 1;
    end
    else
        op_done = 0;
end
///////////////////////////////////////for states
always @(posedge clk or negedge reset_n)
    if (!reset_n)
        state <= INIT;
    else
        state <= next;
/////////////////////////////////////state control code
always @(*) begin
    next = 3'bxxx;
    case (state)
    INIT: begin
        if (wb_adr_i[6:0] == 7'h13 && (wb_we_i && op_on))
            next = SREAD;
        else if (wb_adr_i[6:0] == 7'h13 && (~wb_we_i && op_on))
            next = ADC_READ;
        else if (wb_adr_i[6:0] == 7'h14 && (wb_we_i && op_on))
            next = SWRITE;
        else if (wb_adr_i[6:0] == 7'h14 && (~wb_we_i && op_on))
            next = ADC_READ;
        //////////////////////////////////////////////lines below are updated for DFFRAM
        else if ((wb_adr_i[6:0] == 7'h15 || wb_adr_i[6:0] == 7'h35 || wb_adr_i[6:0] == 7'h55 || wb_adr_i[6:0] == 7'h0C) && (wb_we_i && op_on))
        //////////////////////////////////////////////above lines are updated for DFFRAM
            next = MVM;
        else
            next = INIT;
        end
    SREAD: begin
        if (op_done)
            next = inter_SREAD;
        else
            next = SREAD;
        end
    SWRITE: begin 
        if (op_done && (pulse_done || wb_dat_i[1] && FORM_done)) //FORMing add
            next = inter_SWRITE;
        else
            next = SWRITE;
        end
    MVM: begin
        if (op_done && MVM_done)
            next = inter_MVM;
        else
            next = MVM;
        end
    ADC_READ: begin
        if (op_done)
            next = INIT;
        else
            next = ADC_READ;
        end
    inter_SREAD:
        next = ADC_READ;
    inter_SWRITE:
        next = ADC_READ;
    inter_MVM:
        next = INIT;
    endcase 
end

//////////////////////////////////output signal code of each state 
//////////////////////////////////////////////lines below are updated for DFFRAM
always @(*) begin
    //reg_func1 = 32'bx;
    //reg_func2 = 32'bx;
    //reg_func3 = 32'bx;
    //row_input = 8'bx;
    //col_input = 2'bx;
    //subset_row = 5'bx;
    //RW = 1'bx;
    //subset_col = 5'bx;
    FORM_en = 0;
    pulse_module_en = 1'b0;
    ADC_READ_done = 1'b0;
    MVM_read_en = 1'b0;
    busy_signal = 32'b0;
    WL_vol = 4'b0;
    BL_vol = 4'b0;
    case (state)
    INIT: begin
//        row_input = 8'b0;
//        col_input_s = 2'b0;
//        col_input_r = 2'b0;
        busy_signal = 32'b0;
        subset_row = 5'b0;
        MVM_read_en = 1'b0;
        RW = 1'b0;
        subset_col = 5'b0;
        ADC_READ_done = 1'b0;
//        BL_DAC_control = 4'b0;
//        WL_DAC_control = 4'b0;
//        SL_DAC_control = 1'b0;
        WL_DAC0 = 4'b0;
        WL_DAC1 = 4'b0;
        WL_DAC2 = 4'b0;
        WL_DAC3 = 4'b0;
        WL_DAC4 = 4'b0;
        WL_DAC5 = 4'b0;
        WL_DAC6 = 4'b0;
        WL_DAC7 = 4'b0;
        BL_DAC0 = 4'b0;
        BL_DAC1 = 4'b0;
        SL_DAC0 = 1'b0;
        SL_DAC1 = 1'b0;
        if (~wb_we_i) begin
            sram_write_en = 1'b0;
            if (op_on) begin
            case (wb_adr_i[6:0])
                7'h16, 7'h17, 7'h18, 7'h19, 7'h1A, 7'h1B, 7'h1C, 7'h1D, 7'h20, 7'h21, 7'h22, 7'h23, 7'h24, 7'h25, 7'h26, 7'h27, 7'h28, 7'h29, 7'h2A, 7'h2B, 7'h2C, 7'h2D, 7'h2E, 7'h2F,
                7'h36,7'h37,7'h38,7'h39,7'h3A,7'h3B,7'h3C,7'h3D,
                7'h56,7'h57,7'h58,7'h59,7'h5A,7'h5B,7'h5C,7'h5D,
                7'h0D,7'h0E,7'h0F,
                7'h30,7'h31,7'h32, 7'h33, 7'h34,
                7'h40, 7'h41, 7'h42, 7'h43, 7'h44, 7'h45, 7'h46, 7'h47, 7'h48, 7'h49, 7'h4A, 7'h4B, 7'h4C, 7'h4D, 7'h4E, 7'h4F, 
                7'h60, 7'h61, 7'h62, 7'h63, 7'h64, 7'h65, 7'h66, 7'h67, 7'h68, 7'h69, 7'h6A, 7'h6B, 7'h6C, 7'h6D, 7'h6E, 7'h6F, 
                7'h70, 7'h71, 7'h72, 7'h73, 7'h74, 7'h75, 7'h76, 7'h77, 7'h78, 7'h79, 7'h7A, 7'h7B, 7'h7C, 7'h7D, 7'h7E, 7'h7F: sram_out_read = 1'b1;
                default: sram_out_read = 1'b0;
            endcase
            end
            else
                sram_out_read = 1'b0;
        end
        else begin
            sram_out_read = 1'b0;
            if (sram_write_done) begin
                sram_write_en = 1'b0;
            end
            case (wb_adr_i[6:0])
                7'h16,7'h17,7'h18,7'h19,7'h1A,7'h1B,7'h1C,7'h1D,
                7'h36,7'h37,7'h38,7'h39,7'h3A,7'h3B,7'h3C,7'h3D,
                7'h56,7'h57,7'h58,7'h59,7'h5A,7'h5B,7'h5C,7'h5D,
                7'h0D,7'h0E,7'h0F,7'h30,7'h31,7'h32,7'h33,7'h34: sram_write_en = 1'b1;
                default: sram_write_en = 1'b0;
            endcase
        end
    end//////////////////////////////////////////////above lines are updated for DFFRAM
    SREAD: begin
        busy_signal = 32'b0;
        if (row_adr[7:0] > 8'd223) begin
//            row_input = 8'b10000000;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0100;//1.7
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd191) begin
//            row_input = 8'b01000000;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0100;//1.7
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd159) begin
//            row_input = 8'b00100000;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0100;//1.7
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd127) begin
//            row_input = 8'b00010000;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0100;//1.7
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd95) begin
//            row_input = 8'b00001000;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0100;//1.7
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd63) begin
//            row_input = 8'b00000100;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0100;//1.7
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd31) begin
//            row_input = 8'b01000010;
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0100;//1.7
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else begin
//            row_input = 8'b00000001;
            WL_DAC0 = 4'b0100;//1.7
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        if (col_adr[7:0] > 8'd31) begin
            subset_col = col_adr[4:0];
//            col_input_s = 2'b10;
            BL_DAC1 = 4'b1;
            BL_DAC0 = 4'b0;
            SL_DAC1 = 1'b0;
            SL_DAC0 = 1'b0;
        end
        else begin
            subset_col = col_adr[4:0];
//            col_input_s = 2'b01;
            BL_DAC1 = 4'b0;
            BL_DAC0 = 4'b1;
            SL_DAC1 = 1'b0;
            SL_DAC0 = 1'b0;
        end
        RW = 1'b0;
//        BL_DAC_control = 4'b1;
//        WL_DAC_control = 4'b1000;
//        SL_DAC_control = 1'b0;
    end
    SWRITE: begin //FORMIng add
        busy_signal = 32'b1;
        RW = 1'b1;
        if (wb_dat_i[1]) begin //FORMIng add
            FORM_en = 1;
//            SL_DAC_control = 1'b0; //0
            case (x)
                0: begin
                    if (col_adr[7:0] > 8'd31) begin
                        BL_DAC1 = 4'b0011; //2.6
                        BL_DAC0 = 4'b0;
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                    else begin
                        BL_DAC1 = 4'b0;
                        BL_DAC0 = 4'b0011; //2.6
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                end
                1: begin
                    if (col_adr[7:0] > 8'd31) begin
                        BL_DAC1 = 4'b0100; //2.7
                        BL_DAC0 = 4'b0;
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                    else begin
                        BL_DAC1 = 4'b0;
                        BL_DAC0 = 4'b0100; //2.7
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                end
                2: begin
                    if (col_adr[7:0] > 8'd31) begin
                        BL_DAC1 = 4'b0101; //2.8
                        BL_DAC0 = 4'b0;
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                    else begin
                        BL_DAC1 = 4'b0;
                        BL_DAC0 = 4'b0101; //2.8
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                end
                3: begin
                    if (col_adr[7:0] > 8'd31) begin
                        BL_DAC1 = 4'b0110; //2.9
                        BL_DAC0 = 4'b0;
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                    else begin
                        BL_DAC1 = 4'b0;
                        BL_DAC0 = 4'b0110; //2.9
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                end
                4: begin
                    if (col_adr[7:0] > 8'd31) begin
                        BL_DAC1 = 4'b0111; //3.0
                        BL_DAC0 = 4'b0;
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                    else begin
                        BL_DAC1 = 4'b0;
                        BL_DAC0 = 4'b0111; //3.0
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                end
                5: begin
                    if (col_adr[7:0] > 8'd31) begin
                        BL_DAC1 = 4'b1000; //3.1
                        BL_DAC0 = 4'b0;
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                    else begin
                        BL_DAC1 = 4'b0;
                        BL_DAC0 = 4'b1000; //3.1
                        SL_DAC1 = 0;
                        SL_DAC0 = 0;
                    end
                end
            endcase
            case (y)
                0:begin
                    if (row_adr[7:0] > 32'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0001; //1.4
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0001; //1.4
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0001; //1.4
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0001; //1.4
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0001; //1.4
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0001; //1.4
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0001; //1.4
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0001; //1.4
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end
                1:begin
                    if (row_adr[7:0] > 8'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0010; //1.5
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0010; //1.5
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0010; //1.5
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0010; //1.5
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0010; //1.5
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0010; //1.5
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0010; //1.5
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0010; //1.5
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end
                2:begin
                    if (row_adr[7:0] > 8'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0011; //1.6
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0011; //1.6
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0011; //1.6
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0011; //1.6
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0011; //1.6
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0011; //1.6
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0011; //1.6
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0011; //1.6
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end
                3:begin
                    if (row_adr[7:0] > 8'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0100; //1.7
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0100; //1.7
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0100; //1.7
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0100; //1.7
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0100; //1.7
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0100; //1.7
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0100; //1.7
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0100; //1.7
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end 
                4:begin
                    if (row_adr[7:0] > 8'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0101; //1.8
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0101; //1.8
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0101; //1.8
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0101; //1.8
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0101; //1.8
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0101; //1.8
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0101; //1.8
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0101; //1.8
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end 
                5:begin
                    if (row_adr[7:0] > 8'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0110; //1.9
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0110; //1.9
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0110; //1.9
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0110; //1.9
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0110; //1.9
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0110; //1.9
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0110; //1.9
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0110; //1.9
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end 
                6:begin
                    if (row_adr[7:0] > 8'd223) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0111; //2.0
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd191) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0111; //2.0
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd159) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0111; //2.0
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd127) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0111; //2.0
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd95) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0111; //2.0
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd63) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0111; //2.0
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else if (row_adr[7:0] > 8'd31) begin
                        WL_DAC0 = 4'b0;
                        WL_DAC1 = 4'b0111; //2.0
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    else begin
                        WL_DAC0 = 4'b0111; //2.0
                        WL_DAC1 = 4'b0;
                        WL_DAC2 = 4'b0;
                        WL_DAC3 = 4'b0;
                        WL_DAC4 = 4'b0;
                        WL_DAC5 = 4'b0;
                        WL_DAC6 = 4'b0;
                        WL_DAC7 = 4'b0;
                        subset_row = row_adr[4:0];
                    end
                    end 
            endcase 
        end
        else begin
        if (wb_dat_i[0]) begin //FORMIng add
            case (wb_dat_i[7:5])
                3'b000: WL_vol = 4'b0001; //1.4
                3'b001: WL_vol = 4'b0010; //1.5
                3'b010: WL_vol = 4'b0011; //1.6
                3'b011: WL_vol = 4'b0100; //1.7
                3'b100: WL_vol = 4'b0101; //1.8
                3'b101: WL_vol = 4'b0110; //1.9
                3'b110: WL_vol = 4'b0111; //2.0
                default: WL_vol = 4'b0000;
            endcase 
            case (wb_dat_i[4:2])
                3'b000: begin 
                            BL_vol[3] = 0;
                            BL_vol[2] = 0;
                            BL_vol[1] = write_pulse;
                            BL_vol[0] = 0;
                        end//2.4
                3'b001: begin 
                            BL_vol[3] = 0;
                            BL_vol[2] = 0;
                            BL_vol[1] = write_pulse;
                            BL_vol[0] = write_pulse;
                        end//2.6
                3'b010: begin 
                            BL_vol[3] = 0;
                            BL_vol[2] = write_pulse;
                            BL_vol[1] = 0;
                            BL_vol[0] = 0;
                        end//2.7
                3'b011:begin 
                            BL_vol[3] = 0;
                            BL_vol[2] = write_pulse;
                            BL_vol[1] = 0;
                            BL_vol[0] = write_pulse;
                        end//2.8
                3'b100: begin 
                            BL_vol[3] = 0;
                            BL_vol[2] = write_pulse;
                            BL_vol[1] = write_pulse;
                            BL_vol[0] = 0;
                        end//2.9
                3'b101:begin 
                            BL_vol[3] = 0;
                            BL_vol[2] = write_pulse;
                            BL_vol[1] = write_pulse;
                            BL_vol[0] = write_pulse;
                        end//3.0
                3'b110: begin 
                            BL_vol[3] = write_pulse;
                            BL_vol[2] = 0;
                            BL_vol[1] = 0;
                            BL_vol[0] = 0;
                        end//3.1
                default: BL_vol = 4'b0000;
            endcase
            if (row_adr[7:0] > 8'd223) begin
//                row_input = 8'b10000000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = WL_vol; //1.7
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd191) begin
//                row_input = 8'b01000000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = WL_vol; //1.7
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd159) begin
//                row_input = 8'b00100000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = WL_vol; //1.7
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd127) begin
//                row_input = 8'b00010000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = WL_vol; //1.7
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd95) begin
//                row_input = 8'b00001000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = WL_vol; //1.7
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd63) begin
//                row_input = 8'b00000100;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = WL_vol; //1.7
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd31) begin
//                row_input = 8'b01000010;
                WL_DAC0 = 4'b0;
                WL_DAC1 = WL_vol; //1.7
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else begin
//                row_input = 8'b00000001;
                WL_DAC0 = WL_vol; //1.7
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            pulse_module_en = 1;
            if (col_adr[7:0] > 8'd31) begin
//                col_input_s[1] = write_pulse;
                BL_DAC1 = BL_vol;
                BL_DAC0 = 0;
                SL_DAC1 = 0;
                SL_DAC0 = 0;
            end
            else begin
                BL_DAC1 = 0;
                BL_DAC0 = BL_vol;
                SL_DAC1 = 0;
                SL_DAC0 = 0;
            end
//            BL_DAC_control = 4'b0010; //2.4
//            WL_DAC_control = 4'b0100; //1.7
//            SL_DAC_control = 1'b0; //0
        end
        else if (~wb_dat_i[0]) begin
        if (row_adr[7:0] > 8'd223) begin
//                row_input = 8'b10000000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b1000; //2.5
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd191) begin
//                row_input = 8'b01000000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b1000; //2.5
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd159) begin
//                row_input = 8'b00100000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b1000; //2.5
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd127) begin
//                row_input = 8'b00010000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b1000; //2.5
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd95) begin
//                row_input = 8'b00001000;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b1000; //2.5
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd63) begin
//                row_input = 8'b00000100;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b1000; //2.5
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else if (row_adr[7:0] > 8'd31) begin
//                row_input = 8'b01000010;
                WL_DAC0 = 4'b0;
                WL_DAC1 = 4'b1000; //2.5
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            else begin
//                row_input = 8'b00000001;
                WL_DAC0 = 4'b1000; //2.5
                WL_DAC1 = 4'b0;
                WL_DAC2 = 4'b0;
                WL_DAC3 = 4'b0;
                WL_DAC4 = 4'b0;
                WL_DAC5 = 4'b0;
                WL_DAC6 = 4'b0;
                WL_DAC7 = 4'b0;
                subset_row = row_adr[4:0];
            end
            pulse_module_en = 1;
            if (col_adr[7:0] > 8'd31) begin
//                col_input_s[1] = write_pulse;
                BL_DAC1 = 4'b0;
                BL_DAC0 = 4'b0;
                SL_DAC1 = write_pulse;
                SL_DAC0 = 0;
            end
            else begin
                BL_DAC1 = 4'b0;
                BL_DAC0 = 4'b0;
                SL_DAC1 = 0;
                SL_DAC0 = write_pulse;
            end
//            BL_DAC_control = 4'b0000; //0
//            WL_DAC_control = 4'b1000; //2.5
//            SL_DAC_control = 1'b1; //2.6
        end
        end
    end
    MVM: begin
        busy_signal = 32'b1;
        MVM_read_en =1'b1;
//        col_input_s = 2'b11;
//        col_input_r = 2'b00;
        BL_DAC1 = 4'b1;
        BL_DAC0 = 4'b1;
        SL_DAC1 = 0;
        SL_DAC0 = 0;
        RW = 1'b0;
//        BL_DAC_control = 4'b1;
//        WL_DAC_control = 4'b0100;
//        SL_DAC_control = 1'b0;
//        row_input = MVM_input;
//        row_input = row_input_M;
        if (row_input_M[7])
            WL_DAC7 = 4'b0100; //1.7
        else
            WL_DAC7 = 4'b0;
        if (row_input_M[6])
            WL_DAC6 = 4'b0100; //1.7
        else
            WL_DAC6 = 4'b0;
        if (row_input_M[5])
            WL_DAC5 = 4'b0100; //1.7
        else
            WL_DAC5 = 4'b0;
        if (row_input_M[4])
            WL_DAC4 = 4'b0100; //1.7
        else
            WL_DAC4 = 4'b0;
        if (row_input_M[3])
            WL_DAC3 = 4'b0100; //1.7
        else
            WL_DAC3 = 4'b0;
        if (row_input_M[2])
            WL_DAC2 = 4'b0100; //1.7
        else
            WL_DAC2 = 4'b0;
        if (row_input_M[1])
            WL_DAC1 = 4'b0100; //1.7
        else
            WL_DAC1 = 4'b0;
        if (row_input_M[0])
            WL_DAC0 = 4'b0100; //1.7
        else
            WL_DAC0 = 4'b0;
        subset_row = subset_row_M;
        subset_col = subset_col_M;
        case (k)
            0: row_input_M <= MVM_input[7:0];
            1: row_input_M <= MVM_input[15:8];
            2: row_input_M <= MVM_input[23:16];
            3: row_input_M <= MVM_input[31:24];
            default:row_input_M <= row_input_M; 
        endcase 
    end
    ADC_READ: begin
        busy_signal = 32'b1;
        pulse_module_en = 1'b0;
        if (mvm_addr_saver == 7'h13)
            reg_func1 = reading_result;
        else if (mvm_addr_saver == 7'h14)
            reg_func2 = reading_result;
        RW = 1'b0;
//        col_input_s = 2'b11;
        BL_DAC1 = 4'b1;
        BL_DAC0 = 4'b1;
        SL_DAC1 = 0;
        SL_DAC0 = 0;
        ADC_READ_done = 1'b1;
//        BL_DAC_control = 4'b1;
//        WL_DAC_control = 4'b0100;
//        SL_DAC_control = 1'b0;
        if (row_adr[7:0] > 8'd223) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0100; //1.7
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd191) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0100; //1.7
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd159) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0100; //1.7
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd127) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0100; //1.7
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd95) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0100; //1.7
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd63) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0100; //1.7
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else if (row_adr[7:0] > 8'd31) begin
            WL_DAC0 = 4'b0;
            WL_DAC1 = 4'b0100; //1.7
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        else begin
            WL_DAC0 = 4'b0100; //1.7
            WL_DAC1 = 4'b0;
            WL_DAC2 = 4'b0;
            WL_DAC3 = 4'b0;
            WL_DAC4 = 4'b0;
            WL_DAC5 = 4'b0;
            WL_DAC6 = 4'b0;
            WL_DAC7 = 4'b0;
            subset_row = row_adr[4:0];
        end
        end
    inter_SREAD: begin
//        col_input_s = 2'b0;
//        col_input_r = 2'b0;
        BL_DAC1 = 4'b0;
        BL_DAC0 = 4'b0;
        SL_DAC1 = 0;
        SL_DAC0 = 0;
    end
    inter_SWRITE: begin
        busy_signal = 32'b1;
//        col_input_s = 2'b0;
//        col_input_r = 2'b0;
        BL_DAC1 = 4'b0;
        BL_DAC0 = 4'b0;
        SL_DAC1 = 0;
        SL_DAC0 = 0;
    end
    inter_MVM: begin
        busy_signal = 32'b1;
//        col_input_s = 2'b0;
//        col_input_r = 2'b0;
        BL_DAC1 = 4'b0;
        BL_DAC0 = 4'b0;
        SL_DAC1 = 0;
        SL_DAC0 = 0;
        MVM_read_en = 1'b0;
    end
    endcase
end

endmodule
