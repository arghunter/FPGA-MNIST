`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 12:04:11 AM
// Design Name: 
// Module Name: uart_tx_loader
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


module uart_tx_loader(
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  din,
    input  wire        wr_en,
    output wire        full,
    output wire        tx
);

    wire [7:0] fifo_dout;
    wire       fifo_empty;
    wire       fire;
    wire       ready;
    reg        sent = 0;

    always @(posedge clk) begin
        if (!rst_n)
            sent <= 0;
        else if (fire)
            sent <= 1;
        else if (!ready)
            sent <= 0;
    end

    assign fire = !fifo_empty && ready && !sent;

    fifo_generator_0 inst (
        .clk  (clk),
        .srst (!rst_n),
        .din  (din),
        .wr_en(wr_en),
        .rd_en(fire),
        .dout (fifo_dout),
        .full (full),
        .empty(fifo_empty)
    );

    uart_tx uut (
        .clk    (clk),
        .rst_n  (rst_n),
        .data_in(fifo_dout),
        .enable (fire),
        .ready  (ready),
        .tx     (tx)
    );

endmodule
