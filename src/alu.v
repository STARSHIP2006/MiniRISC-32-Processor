module alu(
    input wire clk,
    input wire [31:0] A,
    input wire [31:0] B,
    input wire sub,
    input wire [2:0] logic_func,
    input wire [1:0] shift_func,
    input wire mul_reset,
    input wire mul_start,
    input wire [2:0] func,
    output reg [31:0] out,
    output wire muldone,
    output wire sign,
    output wire zero
);
    wire [31:0] binv;
    wire [31:0] out1, out2, out3;
    wire signed [31:0] out4;

    assign zero = (A == B);
    assign sign = ($signed(A) < $signed(B));

    xor_32bit x0(
        .A(B),
        .B({32{sub}}),
        .out(binv)
    );
    
    wire is_mac = (func == 3'b110);
    wire [31:0] adder_b = is_mac ? out4 : binv;
    wire adder_cin = is_mac ? 1'b0 : sub;

    cla_32bit x1(
        .a(A),
        .b(adder_b),
        .cin(adder_cin),
        .s(out1)
    );

    logic_block x2(
        .A(A),
        .B(B),
        .logic_func(logic_func),
        .out(out2)
    );

    shift_block x3(
        .A(A),
        .amt(B[4:0]),
        .shift_func(shift_func),
        .out(out3)
    );

    wire busy;

    fast_booth_multiplier_32 x4(
        .clk(clk),
        .reset(mul_reset), 
        .start(mul_start),
        .multiplicand($signed(A)),
        .multiplier($signed(B)),
        .product(out4),
        .done(muldone),
        .busy(busy)
    );

    always @(*) begin
        case(func)
            3'b000: out = {31'd0, sign};
            3'b001: out = out1;
            3'b010: out = out2;
            3'b011: out = out3;
            3'b100: out = $unsigned(out4);
            3'b101: out = {31'd0, (~sign & ~zero)};
            3'b110: out = out1;
            default: out = 32'd0;
        endcase 
    end
endmodule