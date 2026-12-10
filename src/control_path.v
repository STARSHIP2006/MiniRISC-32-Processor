module control_path (
    input  wire clk,
    input  wire reset,
    input  wire [5:0] opcode,
    input  wire [5:0] funct,
    input  wire muldone,
    input  wire sign,
    input  wire zero,
    output reg PCenable,
    output reg [1:0] PCmuxsel,
    output reg DataRead,
    output reg DataWrite,
    output reg regread1,
    output reg regread2,
    output reg regwrite,
    output reg store_sel,
    output reg ALUSel1,
    output reg ALUSel2,
    output reg sub,
    output reg mul_reset,
    output reg mul_start,
    output reg [2:0] ALUfunc,
    output reg [1:0] RegInSrc,
    output reg IRenable,
    output reg [2:0] state
);

    localparam S_FETCH_ADDR = 3'b000;
    localparam S_FETCH_WAIT = 3'b001;
    localparam S_DECODE = 3'b010;
    localparam S_EXECUTE = 3'b011;
    localparam S_MEM_WAIT = 3'b100;
    localparam S_MUL_STALL = 3'b101;
    localparam S_WRITEBACK = 3'b110;
    localparam S_HALT = 3'b111;

    localparam OP_R_TYPE = 6'b000000;

    localparam OP_ADDI = 6'b000001;
    localparam OP_SUBI = 6'b000010;
    localparam OP_LI = 6'b000011;
    localparam OP_LD = 6'b000100;
    localparam OP_ST = 6'b000101;
    localparam OP_SLLI = 6'b001100;
    localparam OP_SRLI = 6'b001101;
    localparam OP_SRAI = 6'b001110;

    localparam OP_BEQ = 6'b000110;
    localparam OP_BNE = 6'b000111;
    localparam OP_BLT = 6'b001000;
    localparam OP_JMP = 6'b001001;
    localparam OP_JAL = 6'b001010;
    localparam OP_JR = 6'b001011;
    localparam OP_NOP = 6'b111110;
    localparam OP_HALT = 6'b111111;

    localparam FN_ADD = 6'b000001;
    localparam FN_SUB = 6'b000010;
    localparam FN_AND = 6'b000011;
    localparam FN_OR = 6'b000100;
    localparam FN_XOR = 6'b000101;
    localparam FN_NOR = 6'b000110;
    localparam FN_NOT = 6'b000111;
    localparam FN_SLL = 6'b001000;
    localparam FN_SRL = 6'b001001;
    localparam FN_SRA = 6'b001010;
    localparam FN_SLT = 6'b001011;
    localparam FN_SGT = 6'b001100;
    localparam FN_MUL = 6'b001101;
    localparam FN_MAC = 6'b001110;

    wire is_r_type = (opcode == OP_R_TYPE);
    wire is_mul = is_r_type && (funct == FN_MUL);
    wire is_mac = is_r_type && (funct == FN_MAC);
    wire is_load = (opcode == OP_LD);
    wire is_store = (opcode == OP_ST);
    wire is_beq = (opcode == OP_BEQ);
    wire is_bne = (opcode == OP_BNE);
    wire is_blt = (opcode == OP_BLT);
    wire is_jmp = (opcode == OP_JMP);
    wire is_jal = (opcode == OP_JAL);
    wire is_jr = (opcode == OP_JR);
    wire is_nop = (opcode == OP_NOP);
    wire is_halt = (opcode == OP_HALT);
    wire is_branch = is_beq || is_bne || is_blt;

    wire is_i_type_alu = (opcode == OP_ADDI) || (opcode == OP_SUBI) || (opcode == OP_LI) || (opcode == OP_SLLI) || (opcode == OP_SRLI) || (opcode == OP_SRAI);

    reg br_q;
    reg st_q;
    reg mac_q;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            br_q <= 1'b0; st_q <= 1'b0; mac_q <= 1'b0;
        end else if (state == S_DECODE) begin
            br_q <= is_branch || is_jr;
            st_q <= is_store;
            mac_q <= is_mac;
        end
    end

    reg [2:0] next_state;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S_FETCH_ADDR;
        end else begin
            state <= next_state;
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            mul_reset <= 1'b1;
        end else if (state == S_DECODE && (is_mul || is_mac)) begin
            mul_reset <= 1'b0;
        end else if (state == S_WRITEBACK) begin
            mul_reset <= 1'b1;
        end
    end

    always @(*) begin
        case (state)
            S_FETCH_ADDR: begin
                next_state = S_FETCH_WAIT;
            end

            S_FETCH_WAIT: begin
                next_state = S_DECODE;
            end

            S_DECODE: begin
                next_state = S_EXECUTE;
            end

            S_EXECUTE: begin
                if (is_halt) begin
                    next_state = S_HALT;
                end else if (is_mul || is_mac) begin
                    next_state = S_MUL_STALL;
                end else if (is_load || is_store) begin
                    next_state = S_MEM_WAIT;
                end else if ((is_r_type && !is_mul && !is_mac) || is_i_type_alu || is_jal) begin
                    next_state = S_WRITEBACK;
                end else if (is_branch || is_jmp || is_jr || is_nop) begin
                    next_state = S_FETCH_ADDR;
                end else begin
                    next_state = S_FETCH_ADDR;
                end
            end

            S_MEM_WAIT: begin
                if (is_load) begin
                    next_state = S_WRITEBACK;
                end else begin
                    next_state = S_FETCH_ADDR;
                end
            end

            S_MUL_STALL: begin
                if (muldone) begin
                    next_state = S_WRITEBACK;
                end else begin
                    next_state = S_MUL_STALL;
                end
            end

            S_WRITEBACK: begin
                next_state = S_FETCH_ADDR;
            end

            S_HALT: begin
                next_state = S_HALT;
            end

            default: begin
                next_state = S_FETCH_ADDR;
            end
        endcase
    end

    always @(*) begin
        PCenable = 1'b0;
        PCmuxsel = 2'b00;
        DataRead = 1'b0;
        DataWrite = 1'b0;
        regread1 = 1'b0;
        regread2 = 1'b0;
        regwrite = 1'b0;
        ALUSel1 = 1'b0;
        ALUSel2 = 1'b0;
        sub = 1'b0;
        mul_start = 1'b0;
        ALUfunc = 3'b001;
        RegInSrc = 2'b01;
        IRenable = 1'b0;

        regread1 = br_q | (mac_q & (state == S_MUL_STALL || state == S_WRITEBACK));
        regread2 = br_q | st_q;
        store_sel = st_q;

        if (opcode == OP_LI) begin
            ALUSel1 = 1'b1;
        end else begin
            ALUSel1 = 1'b0;
        end

        if (is_i_type_alu || is_load || is_store) begin
            ALUSel2 = 1'b1;
        end else begin
            ALUSel2 = 1'b0;
        end

        if ((is_r_type && (funct == FN_SUB || funct == FN_SLT || funct == FN_SGT)) || (opcode == OP_SUBI) || is_branch) begin
            sub = 1'b1;
        end else begin
            sub = 1'b0;
        end

        if (is_r_type) begin
            case (funct)
                FN_ADD, FN_SUB: ALUfunc = 3'b001;
                FN_AND, FN_OR, FN_XOR, FN_NOR, FN_NOT: ALUfunc = 3'b010;
                FN_SLL, FN_SRL, FN_SRA: ALUfunc = 3'b011;
                FN_SLT: ALUfunc = 3'b000;
                FN_SGT: ALUfunc = 3'b101;
                FN_MUL: ALUfunc = 3'b100;
                FN_MAC: ALUfunc = 3'b110;
                default: ALUfunc = 3'b001;
            endcase
        end else if (is_i_type_alu) begin
            case (opcode)
                OP_ADDI, OP_SUBI, OP_LI: ALUfunc = 3'b001;
                OP_SLLI, OP_SRLI, OP_SRAI: ALUfunc = 3'b011;
                default: ALUfunc = 3'b001;
            endcase
        end else if (is_load || is_store) begin
            ALUfunc = 3'b001;
        end else if (is_branch) begin
            ALUfunc = 3'b001;
        end else begin
            ALUfunc = 3'b001;
        end

        if (state == S_EXECUTE && (is_mul || is_mac)) begin
            mul_start = 1'b1;
        end else begin
            mul_start = 1'b0;
        end

        case (state)
            S_FETCH_ADDR: begin
                PCenable = 1'b0;
                IRenable = 1'b0;
            end

            S_FETCH_WAIT: begin
                IRenable = 1'b1;
                PCenable = 1'b0;
            end

            S_DECODE: begin
                PCenable = 1'b0;
                IRenable = 1'b0;
            end

            S_EXECUTE: begin
                IRenable = 1'b0;
                if (is_beq) begin
                    PCenable = 1'b1;
                    PCmuxsel = (zero == 1'b1) ? 2'b01 : 2'b00;
                end else if (is_bne) begin
                    PCenable = 1'b1;
                    PCmuxsel = (zero == 1'b0) ? 2'b01 : 2'b00;
                end else if (is_blt) begin
                    PCenable = 1'b1;
                    PCmuxsel = (sign == 1'b1) ? 2'b01 : 2'b00;
                end else if (is_jmp) begin
                    PCenable = 1'b1;
                    PCmuxsel = 2'b01;
                end else if (is_jr) begin
                    PCenable = 1'b1;
                    PCmuxsel = 2'b10;
                end else if (is_nop) begin
                    PCenable = 1'b1;
                    PCmuxsel = 2'b00;
                end else begin
                    PCenable = 1'b0;
                    PCmuxsel = 2'b00;
                end
            end

            S_MEM_WAIT: begin
                IRenable = 1'b0;
                if (is_load) begin
                    DataRead = 1'b1;
                    DataWrite = 1'b0;
                    PCenable = 1'b0;
                end else if (is_store) begin
                    DataRead = 1'b1;
                    DataWrite = 1'b1;
                    PCenable = 1'b1;
                    PCmuxsel = 2'b00;
                end
            end

            S_MUL_STALL: begin
                IRenable = 1'b0;
                PCenable = 1'b0;
            end

            S_WRITEBACK: begin
                IRenable = 1'b0;
                PCenable = 1'b1;
                if (is_jal) begin
                    RegInSrc = 2'b10;
                    regwrite = 1'b1;
                    PCmuxsel = 2'b01;
                end else if (is_load) begin
                    RegInSrc = 2'b00;
                    regwrite = 1'b1;
                    PCmuxsel = 2'b00;
                end else begin
                    RegInSrc = 2'b01;
                    regwrite = 1'b1;
                    PCmuxsel = 2'b00;
                end
            end

            S_HALT: begin
                IRenable = 1'b0;
                PCenable = 1'b0;
                regwrite = 1'b0;
                DataRead = 1'b0;
                DataWrite = 1'b0;
            end

            default: begin
                PCenable = 1'b0;
            end
        endcase
    end

endmodule