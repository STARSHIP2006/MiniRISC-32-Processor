module mux2to1(
    input wire [7:0] in,
    input wire sel,
    output reg [3:0] out
);
    always @(*) begin
        case(sel)
            1'b0: out = in[7:4];
            1'b1: out = in[3:0];
            default: out = 4'b0;
        endcase
    end
endmodule
