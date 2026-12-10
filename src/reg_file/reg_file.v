module reg_file(
    input clk,
    input reset,
    input [3:0] r1,
    input [3:0] r2,
    input reg_write,
    input [31:0] write_data,
    input [3:0] write_addr,
    output [31:0] rout1,
    output [31:0] rout2
);
    wire [31:0] rout [0:15];
    wire [511:0] routn;
    wire [15:0] en;

    decoder x(
        .addr(write_addr),
        .regwrite(reg_write),
        .decode_out(en)
    );

    mux16to1 mux1(
        .in(routn),
        .sel(r1),
        .out(rout1)
    );

    mux16to1 mux2(
        .in(routn),
        .sel(r2),
        .out(rout2)
    );

    register #(32) x0(
        .clk(clk),
        .reset(reset),
        .data_in(32'd0),
        .load(1'b1),
        .data_out(rout[0])
    );

    genvar i;
    generate
        for(i = 0; i < 16; i = i + 1) begin : loop2
            assign routn[(i+1)*32-1 : i*32] = rout[i];
        end
    endgenerate
    generate
        for(i = 1; i < 16; i = i + 1) begin : reg_loop
            register #(32) re(
                .clk(clk),
                .reset(reset),
                .data_in(write_data),
                .load(en[i]),
                .data_out(rout[i])
            );
        end
    endgenerate
endmodule
