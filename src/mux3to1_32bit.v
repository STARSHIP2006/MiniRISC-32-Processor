module mux3to1_32bit(
    input wire [95:0] in,
    input wire [1:0] sel,
    output reg [31:0] out
);
    always @(*) begin
        case(sel)
            2'b00: out = in[95:64];
            2'b01: out = in[63:32];
            2'b10: out = in[31:0];
            default: out = 32'h0;
        endcase
    end
endmodule
