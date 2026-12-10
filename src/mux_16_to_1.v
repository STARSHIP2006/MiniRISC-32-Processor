module mux16to1 (
    input  wire [511:0] in,
    input  wire [3:0]  sel,
    output reg [31:0] out
);
    always @(*) begin
        case (sel)
            4'h0: out = in[31:0];
            4'h1: out = in[63:32];
            4'h2: out = in[95:64];
            4'h3: out = in[127:96];
            4'h4: out = in[159:128];
            4'h5: out = in[191:160];
            4'h6: out = in[223:192];
            4'h7: out = in[255:224];
            4'h8: out = in[287:256];
            4'h9: out = in[319:288];
            4'hA: out = in[351:320];
            4'hB: out = in[383:352];
            4'hC: out = in[415:384];
            4'hD: out = in[447:416];
            4'hE: out = in[479:448];
            4'hF: out = in[511:480];
            default: out = 32'd0;
        endcase
    end
endmodule
