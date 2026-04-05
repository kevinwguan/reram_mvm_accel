module dump;
    initial begin
        $dumpfile("cosim_top.vcd");
        $dumpvars(0, cosim_top);
    end
endmodule
