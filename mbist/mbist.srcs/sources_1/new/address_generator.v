module address_generator #(
    parameter ADDR_WIDTH = 8        
)(
    input wire clk,                 
    input wire reset,               
    input wire en,                  
    input wire dir,                
    input wire load,   
    input wire [4:0]opcode,             
    input wire [ADDR_WIDTH-1:0] start_addr, 
    input wire [ADDR_WIDTH-1:0] max_addr,   
    output reg [ADDR_WIDTH-1:0] addr,      
    output reg done                         
);


    always @(posedge clk) begin
        if (reset) begin
            addr <= 0;
            done <= 0;
        end
        else if (load) begin
            addr <= start_addr;
            done <= 0;
        end
        else if (en && !done) begin
            if (dir) begin
                if (opcode == 5'b00000) begin
                    if (addr < max_addr)
                        addr <= addr + 1;
                    else
                        done <= 1;
                 end else if (opcode == 5'b00001 || opcode == 5'b11111)
                    addr <= 0;
            end
            else if (~dir) begin     
                if (addr > 0)
                    addr <= addr - 1;
                else
                    done <= 1;
            end
         else 
            addr <= 0;
        end
    end

endmodule