`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/09/2026 05:08:41 PM
// Design Name: 
// Module Name: weight_rom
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


module weight_rom(
    input wire clk,
    input wire rst,
    input wire [13:0] addr,
    input wire layer_sel,
    output wire [31:0] dout
    );
    
    
    (* ram_style = "block" *)
    reg [31:0] fc1_mem [0:12543];
    (* ram_style = "block" *)
    reg [31:0] fc2_mem [0:191];
    
    initial begin
        $readmemh("fc1_weights.mem", fc1_mem);
        $readmemh("fc2_weights.mem", fc2_mem);
    end
    
    reg [31:0] w_out;
    assign dout = w_out;
    
    always @(posedge clk) begin
        if(rst) begin 
            w_out <= 0;
        end else if (layer_sel == 0)
            w_out <= fc1_mem[addr];
        else
            w_out <= fc2_mem[addr];
    end
    
endmodule
