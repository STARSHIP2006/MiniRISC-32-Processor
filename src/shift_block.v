module shift_block(
    input wire [31:0] A,
    input wire [4:0] amt,
    input wire [1:0] shift_func,
    output reg [31:0] out
);
    always @(*) begin
        case(shift_func)
            2'b00: out = A << amt;
            2'b01: out = A >> amt;
            2'b10: out = $unsigned($signed(A) >>> amt);
            default: out = 32'd0;
        endcase 
    end
endmodule
