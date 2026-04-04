module encoder(
	input wire [7:0] i1,
	output wire [2:0] y1,
	input wire [7:0] i2,
	output wire [2:0] y2
);
	encoder_subckt encoder_INST0(
		.i(i1),
		.out(y1)
	);
	encoder_subckt encoder_INST1(
		.i(i2),
		.out(y2)
	);
endmodule

module encoder_subckt (
	input wire [7:0] i,
	output reg [2:0] out
);

	always @(*) begin
		// Priority encoder logic
		if (i[7] == 1'b1)  out = 3'b111;
		else if (i[6] == 1'b1)  out = 3'b110;
		else if (i[5] == 1'b1)  out = 3'b101;
		else if (i[4] == 1'b1)  out = 3'b100;
		else if (i[3] == 1'b1)  out = 3'b011;
		else if (i[2] == 1'b1)  out = 3'b010;
		else if (i[1] == 1'b1)  out = 3'b001;
		else if (i[0] == 1'b1)  out = 3'b000;
		else  out = 3'b000;  // No input is active
	end
endmodule