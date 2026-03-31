`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/09/2026 05:37:14 PM
// Design Name: 
// Module Name: control_fsm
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


module control_fsm(
    input  wire        clk,
    input  wire        rst,

    input  wire        image_ready,    
    output reg  [9:0]  buf_rd_addr,     
    input  wire [7:0]  buf_rd_data, 

    output reg  [13:0] weight_addr,
    output reg         weight_layer_sel, 
    input  wire [31:0] weight_data,      
    output reg  [5:0]  bias_addr,
    output reg         bias_layer_sel, 
    input  wire [31:0] bias_data,
    output reg  [31:0] array_a_flat,    
    output reg  [31:0] array_w_flat,    
    output reg         array_en,
    output reg         array_clear,
    input  wire [(16*32)-1:0] array_acc,
    output reg         inter_wr_en,
    output reg  [5:0]  inter_wr_addr,
    output reg  [7:0]  inter_wr_data,
    output reg  [5:0]  inter_rd_addr,
    input  wire [7:0]  inter_rd_data,
    output reg [3:0]  digit, 
    output reg        digit_valid,
    output reg buf_reset
);
    
    localparam IDLE        = 4'd0;
    localparam FC1_CLEAR   = 4'd1;
    localparam FC1_COMPUTE = 4'd2;
    localparam FC1_STORE   = 4'd3;
    localparam FC2_CLEAR   = 4'd4;
    localparam FC2_COMPUTE = 4'd5;
    localparam FC2_STORE   = 4'd6;
    localparam ARGMAX      = 4'd7;
    localparam RESULT   = 4'd8;
    localparam BRAM_WAIT = 4'd9;
    
    localparam FC1_INPUTS   = 784;
    localparam FC1_OUTPUTS  = 64;
    localparam FC2_INPUTS   = 64;
    localparam FC2_OUTPUTS  = 10;
    localparam ARRAY_COLS   = 4;
    localparam FC1_PASSES   = 16;  
    localparam FC2_PASSES   = 3;  
    localparam SHIFT1       = 10; 
    
    
    reg [3:0] state;
    reg [4:0] neuron_pass;
    reg [9:0] counter;
    reg [2:0] col;
    reg signed [31:0] max_val;
    reg [3:0] max_idx; 
    reg signed [31:0] fc2_results [0:9];

    genvar i;
    
    
    always @(posedge clk) begin
        if(rst) begin
            state <= IDLE;
            neuron_pass <= 0;
            counter <= 0;
            col <= 0;
            max_val <= 0;
            max_idx <= 0;
            inter_rd_addr <= 0;
            inter_wr_addr <= 0;
            inter_wr_data <= 0;
            array_a_flat <= 0;
            array_w_flat <= 0;
            array_en <= 0;
            array_clear <= 0;
            weight_addr <= 0;
            weight_layer_sel <= 0;
            bias_addr <= 0;
            bias_layer_sel <= 0;
            buf_rd_addr <= 0;
            digit <= 0;
            buf_reset <= 0;
            digit_valid <= 0;
            fc2_results[0] <= 0;
            fc2_results[1] <= 0;
            fc2_results[2] <= 0;
            fc2_results[3] <= 0;
            fc2_results[4] <= 0;
            fc2_results[5] <= 0;
            fc2_results[6] <= 0;
            fc2_results[7] <= 0;
            fc2_results[8] <= 0;
            fc2_results[9] <= 0;
        end else begin
            array_clear <= 0;
            array_en <= 0;
            inter_wr_en <= 0;
            digit_valid <= 0;
            array_a_flat <= 0;  
            array_w_flat <= 0;
            buf_reset <= 0;
            case(state)
                IDLE: begin
                    if(image_ready) begin 
                        state <= FC1_CLEAR;
                    end
                end
                FC1_CLEAR: begin
                    array_clear <= 1;
                    counter <= 0;
                    state <= FC1_COMPUTE;
                    weight_layer_sel <= 0;
                end

                FC1_COMPUTE: begin
                    array_clear <= 0;
                    if(counter > 0) begin
                        array_a_flat <= {buf_rd_data, buf_rd_data, buf_rd_data, buf_rd_data};
                        array_w_flat <= weight_data;
                    end
                    weight_layer_sel <= 0;

                    if (counter <= 786) begin
                        buf_rd_addr <= (counter <= 783) ? counter : 10'd0;
                        weight_addr <= (counter <= 783) ? (neuron_pass * 784 + counter) : 14'd0;
                    end

                    if (counter > 0 && counter <= 787)
                        array_en <= 1;
                    else
                        array_en <= 0;

                    if (counter == 788) begin
                        state <= FC1_STORE;
                        col <= 0;
                        bias_addr <= neuron_pass * 4;  
                        bias_layer_sel <= 0;
                    end else begin
                        counter <= counter + 1;
                    end
                end
                FC1_STORE: begin
                    array_en <= 0;

                    case (col)
                        0: begin
                            bias_addr <= neuron_pass * 4;
                            bias_layer_sel <= 0;
                            col <= 1;
                        end
                        1: begin
                            // wait cycle — bias ROM is reading
                            bias_addr <= neuron_pass * 4 + 1;  // prefetch next
                            col <= 2;
                        end
                        2: begin
                            // bias[0] is now valid on bias_data
                            inter_wr_en <= 1;
                            inter_wr_addr <= neuron_pass * 4;
                            inter_wr_data <= relu_requant(array_acc[31:0], bias_data);
                            bias_addr <= neuron_pass * 4 + 2;
                            col <= 3;
                        end
                        3: begin
                            inter_wr_en <= 1;
                            inter_wr_addr <= neuron_pass * 4 + 1;
                            inter_wr_data <= relu_requant(array_acc[63:32], bias_data);
                            bias_addr <= neuron_pass * 4 + 3;
                            col <= 4;
                        end
                        4: begin
                            inter_wr_en <= 1;
                            inter_wr_addr <= neuron_pass * 4 + 2;
                            inter_wr_data <= relu_requant(array_acc[95:64], bias_data);
                            col <= 5;
                        end
                        5: begin
                            inter_wr_en <= 1;
                            inter_wr_addr <= neuron_pass * 4 + 3;
                            inter_wr_data <= relu_requant(array_acc[127:96], bias_data);
                            col <= 0;

                            if (neuron_pass == FC1_PASSES - 1) begin
                                state <= FC2_CLEAR;
                                neuron_pass <= 0;
                            end else begin
                                state <= FC1_CLEAR;
                                neuron_pass <= neuron_pass + 1;
                            end
                        end
                    endcase
                end
                
                FC2_CLEAR: begin
                    array_clear <= 1;
                    counter <= 0;
                    state <= FC2_COMPUTE;
                    weight_layer_sel <= 1;
                    bias_layer_sel <= 1;  
                    weight_addr <= 0; 
                    bias_addr <= neuron_pass * 4;  
                end
                FC2_COMPUTE: begin
                    array_clear <= 0;
                    if(counter > 0) begin
                        array_a_flat <= {inter_rd_data, inter_rd_data, inter_rd_data, inter_rd_data};
                        array_w_flat <= weight_data;
                    end
                    weight_layer_sel <= 1;

                    if (counter <= 66) begin
                        inter_rd_addr <= (counter <= 63) ? counter : 6'd0;
                        weight_addr <= (counter <= 63) ? (neuron_pass * 64 + counter) : 14'd0;
                    end

                    if (counter > 0 && counter <= 67)
                        array_en <= 1;
                    else
                        array_en <= 0;

                    if (counter == 68) begin
                        state <= FC2_STORE;
                        col <= 0;
                        bias_addr <= neuron_pass * 4;
                        bias_layer_sel <= 1;
                    end else begin
                        counter <= counter + 1;
                    end
                end
                FC2_STORE: begin
                    case (col)
                        0: begin
                            bias_addr <= neuron_pass * 4;
                            bias_layer_sel <= 1;
                            col <= 1;
                        end
                        1: begin
                            // wait cycle — bias ROM reading
                            bias_addr <= neuron_pass * 4 + 1;
                            col <= 2;
                        end
                        2: begin
                            fc2_results[neuron_pass * 4] <= array_acc[31:0] + bias_data;
                            bias_addr <= neuron_pass * 4 + 2;
                            col <= 3;
                        end
                        3: begin
                            fc2_results[neuron_pass * 4 + 1] <= array_acc[63:32] + bias_data;
                            bias_addr <= neuron_pass * 4 + 3;
                            col <= 4;
                        end
                        4: begin
                            if (neuron_pass < FC2_PASSES - 1)
                                fc2_results[neuron_pass * 4 + 2] <= array_acc[95:64] + bias_data;
                            col <= 5;
                        end
                        5: begin
                            if (neuron_pass < FC2_PASSES - 1)
                                fc2_results[neuron_pass * 4 + 3] <= array_acc[127:96] + bias_data;
                            col <= 0;

                            if (neuron_pass == FC2_PASSES - 1) begin
                                state <= ARGMAX;
                                counter <= 0;
                            end else begin
                                state <= FC2_CLEAR;
                                neuron_pass <= neuron_pass + 1;
                            end
                        end
                    endcase
                end            

                        
                
                ARGMAX: begin
                    if (counter < 10) begin
                        if (counter == 0 || fc2_results[counter] > max_val) begin
                            max_val <= fc2_results[counter];
                            max_idx <= counter[3:0];
                        end
                        counter <= counter + 1;
                    end else begin
                        state <= RESULT;
                    end
                end

                RESULT: begin
                    digit <= max_idx;
                    digit_valid <= 1;
                    state <= IDLE;
                    buf_reset <= 1;
                end

            endcase



        end
    end


    function [7:0] relu_requant;
        input signed [31:0] acc;
        input signed [31:0] bias;
        reg signed [31:0] sum;
        begin
            sum = acc + bias;
            if (sum < 0)
                relu_requant = 0;
            else if ((sum >>> SHIFT1) > 127)
                relu_requant = 127;
            else
                relu_requant = sum >> SHIFT1;
        end
    endfunction
endmodule
