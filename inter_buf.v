module inter_buf(
    input  wire        clk,
    input  wire        rst,
    input  wire        wr_en,
    input  wire [5:0]  wr_addr,
    input  wire [7:0]  wr_data,
    input  wire [5:0]  rd_addr,
    output wire [7:0]  rd_data
);

    reg [7:0] mem [0:63];
    reg [7:0] rd_data_reg;

    assign rd_data = rd_data_reg;

    // in inter_buf.v
    integer j;
    initial begin
        for (j = 0; j < 64; j = j + 1)
            mem[j] = 8'd0;
    end
    always @(posedge clk) begin
        if (wr_en)
            mem[wr_addr] <= wr_data;
        rd_data_reg <= mem[rd_addr];
    end

endmodule