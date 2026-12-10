module next_addr(
    input wire [31:0] PC,
    input wire [17:0] offset,
    input wire [31:0] rs,
    input wire [1:0] PCmuxsel,
    output reg [31:0] nextPC,
    output wire [31:0] incrPC
);
    wire [31:0] extended_offset, out1, out2;
    
    sign_extender x(
        .imm(offset),
        .out(extended_offset)
    );

    cla_32bit x1(
        .a(PC),
        .b(32'd1),
        .cin(1'b0),
        .s(out1)
    );

    cla_32bit x2(
        .a(PC),
        .b(extended_offset),
        .cin(1'b0),
        .s(out2)
    );

    always @(*) begin
        case(PCmuxsel)
            2'b00: nextPC = out1;
            2'b01: nextPC = out2;
            2'b10: nextPC = rs;
            default: nextPC = 32'd0;
        endcase
    end

    assign incrPC = out1;
    
endmodule
