`timescale 1ns / 1ps

module instruction_sequencer #(
    parameter ADDR_WIDTH = 8
)(
    input wire clk,
    input wire reset,
    input wire start,
    input wire addr_done,

    output reg en,
    output reg dir,
    output reg load,
    output wire [4:0] opcode,
    output reg [ADDR_WIDTH-1:0] start_addr,
    output reg pattern_sel,
    output reg we,
    output reg done
);

    reg [9:0] pc;

    reg [7:0] instr_mem [0:1023];

    wire dir_i;
    wire we_i;
    wire pattern_i;
    wire [4:0] op_i;

    assign dir_i = instr_mem[pc][7];
    assign we_i = instr_mem[pc][6];
    assign pattern_i = instr_mem[pc][5];
    assign op_i = instr_mem[pc][4:0];
    assign opcode = instr_mem[pc][4:0];
    
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam PROCESS_INSTR = 2'b10;
    localparam DONE = 2'b11;
    reg [1:0]state, next_state;
    
    initial begin
        // Instruction format: direction_writeEn_pattern_opcode
        //instr_mem[0] = 8'b1_1_0_00000; // Write 0 & increase addr
        //instr_mem[1] = 8'b1_1_1_00000; // Write 1 & increase addr
        //instr_mem[2] = 8'b1_1_0_00001; // Write 0 & Stop increasing address
        //instr_mem[3] = 8'b0_0_0_00000; // Read 0 & decrease addr 
        //instr_mem[4] = 8'b0_0_1_11111; // Read 0 & decrease addr & Stop
        $readmemb("D:/Youssef/Projects/DFT/mbist/mbist.srcs/sim_1/new/instructions.mem", instr_mem);
    end
    
    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end
    // Next state logic
    always @(*) begin
        next_state <= state;
        case(state)
            IDLE: begin
                if(start)
                    next_state <= PROCESS_INSTR;
            end
            PROCESS_INSTR: begin
                if (op_i == 5'b11111)
                    next_state <= DONE;
            end
            
            DONE: begin
                next_state <= IDLE;
            end
        endcase
            
    end
    always@(*) begin
        case(state) 
            IDLE: begin
                en <= 0;
            end
            PROCESS_INSTR: begin
                en <= 1;
            end
            DONE: begin
                en <= 0;
            end
            
        endcase
        
    end
    always@(posedge clk) begin
        case(state) 
            IDLE: begin
                pc <= 0;
                en <= 0;
            end
            PROCESS_INSTR: begin
                if (op_i != 5'b11111)
                    pc <= pc + 1;
                else
                    pc <= pc;
                en <= 1;
            end
            DONE: begin
                pc <= 0;
                en <= 0;
            end
            
        endcase
        
    end


    always @(*) begin
        dir = dir_i;
        pattern_sel = pattern_i;
        we = we_i;
        done = 0;

        if (dir_i)
            start_addr = 0;
        else
            start_addr = {ADDR_WIDTH{1'b1}};

        if (op_i == 5'b11111) begin
        end
    end

endmodule