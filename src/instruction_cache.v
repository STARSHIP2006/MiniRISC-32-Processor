module instruction_cache(
    input wire clk,
    input wire [31:0] PC,
    input wire IRenable,
    output wire [31:0] instruction
);

    wire [31:0] irin;

    inst_rom rom_inst(
        .clka(clk),
        .ena(1'b1),
        .addra(PC),
        .douta(irin)
    );
    
    register #(32) IR(
        .clk(clk),
        .reset(1'b0),
        .data_in(irin),
        .data_out(instruction),
        .load(IRenable)
    );
endmodule
