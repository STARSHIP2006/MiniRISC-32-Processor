module xor_32bit(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] out
);
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : xor_loop
            xor x(out[i], A[i], B[i]);
        end
    endgenerate
endmodule

module and_32bit(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] out
);
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : and_loop
            and x(out[i], A[i], B[i]);
        end
    endgenerate
endmodule

module or_32bit(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] out
);
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : or_loop
            or x(out[i], A[i], B[i]);
        end
    endgenerate
endmodule

module nor_32bit(
    input wire [31:0] A,
    input wire [31:0] B,
    output wire [31:0] out
);
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : nor_loop
            nor x(out[i], A[i], B[i]);
        end
    endgenerate
endmodule

module not_32bit(
    input wire [31:0] A,
    output wire [31:0] out
);
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : xor_loop
            not x(out[i], A[i]);
        end
    endgenerate
endmodule
