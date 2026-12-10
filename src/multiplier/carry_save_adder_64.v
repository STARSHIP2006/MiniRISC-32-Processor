module carry_save_adder(
    input wire [63:0] X,
    input wire [63:0] Y,
    input wire [63:0] Z,
    output wire [63:0] S,
    output wire [63:0] C
);
    genvar i;
    wire [63:0] Ct;
    generate
        for(i = 0; i <= 63; i = i + 1) begin : gen_adder
            full_adder f1(.A(X[i]), .B(Y[i]), .Cin(Z[i]), .Sum(S[i]), .Cout(Ct[i]));
        end
    endgenerate
    assign C = (Ct << 1);
endmodule
