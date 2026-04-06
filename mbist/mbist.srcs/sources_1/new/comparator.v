module  comparator #(parameter DATA_WIDTH = 8)(
    input clk,
    input [DATA_WIDTH-1:0]actual_din,
    input pattern_sel,
    input we,
    input en,
    output reg pass
    );

    reg [DATA_WIDTH-1:0] expected_din;
    reg we_t;
    
    always @(posedge clk) begin
        we_t <= we;
        if (pattern_sel)
            expected_din <= 8'hff;
        else
            expected_din <= 8'h00;
            
        if(we_t)
            pass = 1;
        else begin
            if((expected_din == actual_din)) begin
                pass = 1;
            end
            else
                pass = 0;
        end
    end
endmodule
