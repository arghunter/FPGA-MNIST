`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/09/2026 05:24:19 PM
// Design Name: 
// Module Name: bias_rom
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


module bias_rom(
    input wire clk,
    input wire rst,
    input wire layer_sel,
    input wire [5:0] addr,
    output wire [31:0] dout
    );
    
    reg [31:0] fc1_bias [0:63];
    reg [31:0] fc2_bias [0:9];
    
    initial begin
        $readmemh("fc1_bias.mem", fc1_bias);
        $readmemh("fc2_bias.mem", fc2_bias);
    end
    
    reg [31:0] w_out;
    assign dout = w_out;
    
    always @(posedge clk) begin
        if(rst) begin 
            w_out <= 0;
        end else if (layer_sel == 0)
            w_out <= fc1_bias[addr];
        else
            w_out <= fc2_bias[addr];
    end
    
endmodule
