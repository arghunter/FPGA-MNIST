`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/24/2026 08:16:45 PM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx(
    input wire clk,
    input wire rst_n,
    input wire [7:0] data_in,
    input wire enable,
    output reg ready,
    output reg tx
    );

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [7:0] data_packet = 0;
    reg [2:0] bit_idx = 0;
    reg [1:0] state = 0;
    reg [9:0] counter = 0;

    always @(posedge clk) begin 
        if(!rst_n) begin 
            data_packet <= 0;
            bit_idx <= 0;
            state <= 0;
            counter <= 0;
            tx <= 1;
            ready <= 1;
        end else begin
            case (state) 
            IDLE: begin
                tx <= 1;
                ready <= 1;
                if(enable) begin
                    state <= START;
                    counter <= 1;
                    ready<=0;
                    data_packet <= data_in;
                end
            end
            START: begin
                counter <= counter + 1;
                ready <= 0;
                tx <= 0;
                if(counter == 867) begin 
                    counter <= 0;
                    state <= DATA;
                end
            end
            DATA: begin
                counter <= counter + 1;
                tx<=data_packet[bit_idx];
                if(counter == 867) begin 
                    if(bit_idx == 7) begin 
                        state <= STOP;
                        bit_idx <= 0;
                    end else begin 
                        bit_idx <= bit_idx+1;
                    end
                    counter <= 0;

                end

            end
            STOP: begin
                counter <= counter + 1;
                tx <= 1;
                if(counter == 867) begin 
                    counter <= 0;
                    ready<=1;
                    state <= IDLE;
                end
            end

            endcase
        
        end
    end



endmodule
