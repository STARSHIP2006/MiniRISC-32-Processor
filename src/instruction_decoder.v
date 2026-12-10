module instruction_decoder(
    input wire [31:0] instruction,
    output wire [5:0] opcode,
    output wire [3:0] rd,
    output wire [3:0] rs1,
    output wire [3:0] rs2,
    output wire [5:0] funct,
    output wire [7:0] shamt,
    output wire [17:0] imm,
    output wire [17:0] offset
);
    assign opcode = instruction[31:26];
    assign rd = instruction[25:22];
    assign rs1 = instruction[21:18];
    assign rs2 = instruction[17:14];
    assign imm = instruction[17:0];
    assign offset = instruction[17:0];
    assign funct = instruction[13:8];
    assign shamt = instruction[7:0];
endmodule
