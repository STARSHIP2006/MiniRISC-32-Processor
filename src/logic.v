module logic_block(
    input wire [31:0] A,
    input wire [31:0] B,
    input wire [2:0] logic_func,
    output reg [31:0] out
);
    wire [31:0] out1, out2, out3, out4, out5;
    and_32bit x1(.A(A), .B(B), .out(out1));
    or_32bit x2(.A(A), .B(B), .out(out2));
    xor_32bit x3(.A(A), .B(B), .out(out3));
    nor_32bit x4(.A(A), .B(B), .out(out4));
    not_32bit x5(.A(A), .out(out5));
    always @(*) begin
        case(logic_func)
            3'b011: out = out1;
            3'b100: out = out2;
            3'b101: out = out3;
            3'b110: out = out4;
            3'b111: out = out5;
            default: out = 31'd0;
        endcase
    end
endmodule
