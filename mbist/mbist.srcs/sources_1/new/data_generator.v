`timescale 1ns / 1ps

module data_generator #(
    parameter DATA_WIDTH = 8
)(
    input wire clk,
    input wire reset,
    input wire we,
    input wire pattern_sel,
    output reg [DATA_WIDTH-1:0] data_out
);

    always @(*) begin
        if (we) begin
            case(pattern_sel)
                1'b0: data_out <= 0;
                1'b1: data_out <= {DATA_WIDTH{1'b1}};
            endcase
        end
        else
            data_out <= 0;
    end

endmodule