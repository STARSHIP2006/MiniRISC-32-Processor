module minirisc32_top (
    input  wire clk,
    input  wire reset,
    output wire done,
    input  wire [7:0] rd_addr,
    output wire [31:0] rd_data
);
    wire PCenable, DataRead, DataWrite, regread1, regread2, regwrite;
    wire store_sel, ALUSel1, ALUSel2, sub, mul_reset, mul_start, IRenable;
    wire [1:0] PCmuxsel, RegInSrc;
    wire [2:0] ALUfunc, state;
    wire [5:0] opcode, funct;
    wire muldone, sign, zero;
    wire [31:0] mem_addr, mem_wdata;
    reg done_r;

    control_path ctrl_inst (
        .clk(clk), .reset(reset),
        .opcode(opcode), .funct(funct), .muldone(muldone), .sign(sign), .zero(zero),
        .PCenable(PCenable), .PCmuxsel(PCmuxsel),
        .DataRead(DataRead), .DataWrite(DataWrite),
        .regread1(regread1), .regread2(regread2), .regwrite(regwrite),
        .store_sel(store_sel), .ALUSel1(ALUSel1), .ALUSel2(ALUSel2), .sub(sub),
        .mul_reset(mul_reset), .mul_start(mul_start),
        .ALUfunc(ALUfunc), .RegInSrc(RegInSrc), .IRenable(IRenable), .state(state)
    );
    datapath dp_inst (
        .clk(clk), .reset(reset), .PCreset(reset),
        .DataRead(DataRead), .DataWrite(DataWrite),
        .PCenable(PCenable), .IRenable(IRenable),
        .regread1(regread1), .regread2(regread2), .regwrite(regwrite),
        .store_sel(store_sel), .ALUSel1(ALUSel1), .ALUSel2(ALUSel2), .sub(sub),
        .mul_reset(mul_reset), .mul_start(mul_start),
        .ALUfunc(ALUfunc), .PCmuxsel(PCmuxsel), .RegInSrc(RegInSrc),
        .opcode(opcode), .funct(funct), .muldone(muldone), .sign(sign), .zero(zero),
        .mem_addr(mem_addr), .mem_wdata(mem_wdata),
        .ext_sel(done_r), .ext_addr({24'd0, rd_addr}), .ram_dout(rd_data)
    );
    always @(posedge clk or posedge reset) begin
        if (reset) done_r <= 1'b0;
        else if (state == 3'b111) done_r <= 1'b1;
    end
    assign done = done_r;
endmodule
