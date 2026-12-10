module datapath(
    input wire clk,
    input wire reset,
    input wire PCreset,
    input wire DataRead,
    input wire DataWrite,
    input wire PCenable,
    input wire IRenable,
    input wire regread1,
    input wire regread2,
    input wire regwrite,
    input wire store_sel,
    input wire ALUSel1,
    input wire ALUSel2,
    input wire sub,
    input wire mul_reset,
    input wire mul_start,
    input wire [2:0] ALUfunc,
    input wire [1:0] PCmuxsel,
    input wire [1:0] RegInSrc,
    output wire [5:0] opcode,
    output wire [5:0] funct,
    output wire muldone,
    output wire sign,
    output wire zero,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    input wire ext_sel,
    input wire [31:0] ext_addr,
    output wire [31:0] ram_dout
);
    wire [31:0] ALUin1, ALUin2, ALUout;
    wire [31:0] PCout, nextPC, incrPC, instr, ram_data_out;

    register #(32) PC(
        .clk(clk),
        .reset(PCreset),
        .data_in(nextPC),
        .data_out(PCout),
        .load(PCenable)
    );

    instruction_cache istcache(
        .clk(clk),
        .PC(PCout),
        .IRenable(IRenable),
        .instruction(instr)
    );

    wire [3:0] rd;
    wire [3:0] rs1;
    wire [3:0] rs2;
    wire [7:0] shamt;
    wire [17:0] imm;
    wire [17:0] offset;

    instruction_decoder instdecoder(
        .instruction(instr),
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct(funct),
        .shamt(shamt),
        .imm(imm),
        .offset(offset)
    );
    wire [3:0] reg1, reg2;
    wire [3:0] reg2_in1 = store_sel ? rd : rs1;
    mux2to1 mux1(
        .in({rs1, rd}),
        .sel(regread1),
        .out(reg1)
    );
    mux2to1 mux2(
        .in({rs2, reg2_in1}),
        .sel(regread2),
        .out(reg2)
    );
    wire [31:0] rs1data, rs2data, writedata;
    next_addr nxtaddr(
        .PC(PCout),
        .offset(offset),
        .rs(rs1data),
        .PCmuxsel(PCmuxsel),
        .nextPC(nextPC),
        .incrPC(incrPC)
    );
    wire [31:0] extended_imm;
    sign_extender sext(
        .imm(imm),
        .out(extended_imm)
    );
    reg_file regfile_inst(
        .clk(clk),
        .reset(reset),
        .reg_write(regwrite),
        .write_addr(rd),
        .r1(reg1),
        .r2(reg2),
        .write_data(writedata),
        .rout1(rs1data),
        .rout2(rs2data)
    );
    
    mux2to1_32bit mux3(
        .in({rs1data, 32'h0}),
        .sel(ALUSel1),
        .out(ALUin1)
    );
    mux2to1_32bit mux4(
        .in({rs2data, extended_imm}),
        .sel(ALUSel2),
        .out(ALUin2)
    );
    wire [1:0] shift_func_sel = (opcode == 6'b000000) ? funct[1:0] : opcode[1:0];
    alu alu_inst(
        .clk(clk),
        .A(ALUin1),
        .B(ALUin2),
        .sub(sub),
        .logic_func(funct[2:0]),
        .shift_func(shift_func_sel),
        .mul_reset(mul_reset),
        .mul_start(mul_start),
        .func(ALUfunc),
        .out(ALUout),
        .muldone(muldone),
        .sign(sign),
        .zero(zero)
    );
    reg [31:0] ALUreg;
    always @(posedge clk or posedge reset) begin
        if (reset) ALUreg <= 32'd0;
        else       ALUreg <= ALUout;
    end

    data_ram ram_inst (
        .clka(clk),
        .ena(ext_sel | DataRead),
        .wea(ext_sel ? 1'b0 : DataWrite),
        .addra(ext_sel ? ext_addr : ALUreg),
        .dina(rs2data),
        .douta(ram_data_out)
    );

    assign ram_dout  = ram_data_out;
    assign mem_addr  = ALUreg;
    assign mem_wdata = rs2data;

    mux3to1_32bit mux5(
        .in({ram_data_out, ALUreg, incrPC}),
        .sel(RegInSrc),
        .out(writedata)
    );
endmodule