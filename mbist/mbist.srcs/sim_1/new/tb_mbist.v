`timescale 1ns / 1ps

module tb_mbist();

reg clk;
reg reset;
reg start;
wire pass;
localparam CLK_PERIOD = 100;

mbist mbist_inst(.clk(clk), .reset(reset), .start(start), .pass(pass));
initial begin
    clk = 0;
    forever #(CLK_PERIOD/2) clk = ~clk;
end

initial begin
    reset = 0;
    #500
    reset = 1;
    #200
    reset = 0;
    #100
    start = 1;
    #(CLK_PERIOD/2)
    start = 0;
end
endmodule
