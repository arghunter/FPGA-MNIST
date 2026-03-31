`timescale 1ns / 1ps


module input_buf(
    input wire clk,
    input wire rst,
    input wire [7:0] wr_data,
    input wire wr_en,
    input wire buf_reset, 
    input wire [9:0] rd_addr,
    output wire [7:0] rd_data,
    output reg full
    );
    
    
    reg [7:0] mem [0:783];
    reg [7:0] rd_data_reg;
    reg [9:0] wr_addr;
    integer j;
    initial begin
        for (j = 0; j < 784; j = j + 1)
            mem[j] = 8'd0;
    end
    assign rd_data = rd_data_reg;
    always @(posedge clk) begin
        if(rst || buf_reset) begin 
            wr_addr <= 0;
            full <= 0;
        end else begin
            if (wr_en) begin
                mem[wr_addr] <= wr_data;
                wr_addr <= wr_addr +1;
                if(wr_addr == 783) begin 
                    full <= 1;
                end
            end
            rd_data_reg <= mem[rd_addr];
        end
    end
        
endmodule
