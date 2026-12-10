module sign_extender(
    input wire [17:0] imm,
    output wire [31:0] out
);
    assign out = {{14{imm[17]}}, imm};
endmodule
