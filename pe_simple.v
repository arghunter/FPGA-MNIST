`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/09/2026 04:04:53 PM
// Design Name: 
// Module Name: pe_simple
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


(* use_dsp = "yes" *) module pe_simple(
    input wire clk,
    input wire rst,
    input wire en,
    input wire clear,
    input wire signed [7:0] a_in,
    input wire signed [7:0] w_in,
    output reg signed [31:0] out,
    output reg signed [7:0] a_out,
    output reg signed [7:0] w_out
    );

    
always @(posedge clk) begin
    if(rst) begin 
        out <= 0;
        a_out <= 0;
        w_out <= 0;
    end else begin 
        a_out <= a_in;
        w_out <= w_in;

        if(clear)
            out <= 0;
        else if(en)
            out <= out + (a_in * w_in);
    end
end
endmodule
