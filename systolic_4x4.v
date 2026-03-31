//`timescale 1ns / 1ps


//module systolic_4x4(
//    input wire clk,
//    input wire rst,
//    input wire en,
//    input wire clear,
//    input wire signed [31:0] a_in_flat,
//    input wire signed [31:0] w_in_flat,
//    output wire signed [(16*32)-1:0] acc_out
//    );
    
//    genvar r,c;
     
//    wire signed [7:0] h [0:3][0:4];
//    wire signed [7:0] v [0:4][0:3];
//    wire signed [31:0] acc [0:3][0:3];
    
//    wire signed [7:0] a_in[0:3];
//    wire signed [7:0] w_in[0:3];
    
//    assign a_in[0] = a_in_flat[7:0];
//    assign a_in[1] = a_in_flat[15:8];
//    assign a_in[2] = a_in_flat[23:16];
//    assign a_in[3] = a_in_flat[31:24];
    
//    assign w_in[0] = w_in_flat[7:0];
//    assign w_in[1] = w_in_flat[15:8];
//    assign w_in[2] = w_in_flat[23:16];
//    assign w_in[3] = w_in_flat[31:24];
    
    
//    generate
//        for( r= 0; r < 4; r = r+1) begin 
//            for( c = 0; c < 4; c = c +1) begin 
//                pe_simple pe (
//                    .clk(clk),
//                    .rst(rst),
//                    .en(en),
//                    .clear(clear),
//                    .a_in(h[r][c]),
//                    .w_in(v[r][c]),
//                    .a_out(h[r][c+1]),
//                    .w_out(v[r+1][c]),
//                    .out(acc[r][c])
//               );
//            end
//        end
//        for( r= 0; r < 4; r = r+1) begin 
//            assign h[r][0] = a_in[r];
//        end
//        for( c = 0; c < 4; c = c +1) begin 
//            assign v[0][c] = w_in[c];
//        end
        
//        for (r = 0; r < 4; r = r + 1) begin
//            for (c = 0; c < 4; c = c + 1) begin
//                assign acc_out[(r*4+c)*32 +: 32] = acc[r][c];
//            end
//        end

//    endgenerate
    
//endmodule

`timescale 1ns / 1ps

module systolic_4x4(
    input wire clk,
    input wire rst,
    input wire en,
    input wire clear,
    input wire signed [31:0] a_in_flat,
    input wire signed [31:0] w_in_flat,
    output wire signed [(16*32)-1:0] acc_out
    );
    
    genvar r,c;
     
    wire signed [7:0] v [0:4][0:3];
    wire signed [31:0] acc [0:3][0:3];
    
    wire signed [7:0] a_in[0:3];
    wire signed [7:0] w_in[0:3];
    
    assign a_in[0] = a_in_flat[7:0];
    assign a_in[1] = a_in_flat[15:8];
    assign a_in[2] = a_in_flat[23:16];
    assign a_in[3] = a_in_flat[31:24];
    
    assign w_in[0] = w_in_flat[7:0];
    assign w_in[1] = w_in_flat[15:8];
    assign w_in[2] = w_in_flat[23:16];
    assign w_in[3] = w_in_flat[31:24];
    
    generate
        for (r = 0; r < 4; r = r + 1) begin : row
            for (c = 0; c < 4; c = c + 1) begin : col
                // each PE gets a_in directly (no horizontal passthrough)
                // weights still flow vertically from north
                wire signed [7:0] a_out_unused;
                
                pe_simple pe (
                    .clk(clk),
                    .rst(rst),
                    .en(en),
                    .clear(clear),
                    .a_in(a_in[r]),          // direct feed, same to all columns
                    .w_in(v[r][c]),
                    .a_out(a_out_unused),    // horizontal passthrough unused
                    .w_out(v[r+1][c]),
                    .out(acc[r][c])
                );
            end
        end

        // north edge: weights feed into row 0
        for (c = 0; c < 4; c = c + 1) begin : north
            assign v[0][c] = w_in[c];
        end
        
        // pack accumulators into flat output
        for (r = 0; r < 4; r = r + 1) begin : acc_r
            for (c = 0; c < 4; c = c + 1) begin : acc_c
                assign acc_out[(r*4+c)*32 +: 32] = acc[r][c];
            end
        end
    endgenerate
    
endmodule
