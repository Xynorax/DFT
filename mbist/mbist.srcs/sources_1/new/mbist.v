module mbist #(parameter ADDR_WIDTH = 8, DATA_WIDTH = 8) (
    input clk,
    input reset,
    input start,
    output pass
);

wire [DATA_WIDTH-1:0] din;
wire [ADDR_WIDTH-1:0] addr, start_addr;
wire [DATA_WIDTH-1:0] sram_dout, data_to_mem;
wire [ADDR_WIDTH-1:0] max_addr = 8'd127;
wire dir, load, pattern_sel, we, en, done;
wire [DATA_WIDTH-1:0]actual_din, expected_din;
wire [4:0] opcode;
sram sram_inst (.clk(clk), .we(we),.addr(addr) ,.din(din), .dout(sram_dout) );

instruction_sequencer instruction_sequencer_inst(.clk(clk), .reset(reset), .start(start), .en(en),
    .dir(dir), .load(load), .start_addr(start_addr), .pattern_sel(pattern_sel), .we(we), .done(done), .opcode(opcode));

data_generator data_generator_inst ( .clk(clk), .reset(reset), .we(we), .pattern_sel(pattern_sel), .data_out(din));

address_generator address_generator_inst (.clk(clk), .reset(reset), .en(en), .dir(dir), .load(1'b0), .start_addr(start_addr),
    .max_addr(max_addr), .addr(addr), .opcode(opcode));
    
comparator comparator_inst(.clk(clk), .actual_din(sram_dout), .pattern_sel(pattern_sel), .we(we),.en(en), .pass(pass));
endmodule     