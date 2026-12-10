module mux2to1_32bit(
    input wire [63:0] in,
    input wire sel,
    output reg [31:0] out
);
    always @(*) begin
        case(sel)
            1'b0: out = in[63:32];
            1'b1: out = in[31:0];
            default: out = 32'h0;
        endcase
    end
endmodule
