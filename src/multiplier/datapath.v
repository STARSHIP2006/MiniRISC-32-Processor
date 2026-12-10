module datapath_mul(
    input wire clk,
    input wire loadM,
    input wire loadQ,
    input wire load_stage1,
    input wire load_stage2,
    input wire loadP,
    input wire rstM,
    input wire rstQ,
    input wire rstP,
    input wire signed [31:0] multiplicand,
    input wire signed [31:0] multiplier,
    output wire [63:0] outP
);
    wire signed [63:0] M64 = {{32{multiplicand[31]}}, multiplicand};
    wire signed [63:0] outM;
    wire signed [31:0] outQ;
    register #(64) M(.clk(clk), .load(loadM), .reset(rstM), .data_in(M64), .data_out(outM));
    register #(32) Q(.clk(clk), .load(loadQ), .reset(rstQ), .data_in(multiplier), .data_out(outQ));
    wire signed [63:0] p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16;
    booth_encoder x1(outM, {outQ[1:0], 1'b0}, 5'b0, p1);
    booth_encoder x2(outM, outQ[3:1], 5'b1, p2);
    booth_encoder x3(outM, outQ[5:3], 5'd2, p3);
    booth_encoder x4(outM, outQ[7:5], 5'd3, p4);
    booth_encoder x5(outM, outQ[9:7], 5'd4, p5);
    booth_encoder x6(outM, outQ[11:9], 5'd5, p6);
    booth_encoder x7(outM, outQ[13:11], 5'd6, p7);
    booth_encoder x8(outM, outQ[15:13], 5'd7, p8);
    booth_encoder x9(outM, outQ[17:15], 5'd8, p9);
    booth_encoder x10(outM, outQ[19:17], 5'd9, p10);
    booth_encoder x11(outM, outQ[21:19], 5'd10, p11);
    booth_encoder x12(outM, outQ[23:21], 5'd11, p12);
    booth_encoder x13(outM, outQ[25:23], 5'd12, p13);
    booth_encoder x14(outM, outQ[27:25], 5'd13, p14);
    booth_encoder x15(outM, outQ[29:27], 5'd14, p15);
    booth_encoder x16(outM, outQ[31:29], 5'd15, p16);

    wire signed [63:0] p1_r, p2_r, p3_r, p4_r, p5_r, p6_r, p7_r, p8_r;
    wire signed [63:0] p9_r, p10_r, p11_r, p12_r, p13_r, p14_r, p15_r, p16_r;
    register #(64) reg_p1 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p1),  .data_out(p1_r));
    register #(64) reg_p2 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p2),  .data_out(p2_r));
    register #(64) reg_p3 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p3),  .data_out(p3_r));
    register #(64) reg_p4 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p4),  .data_out(p4_r));
    register #(64) reg_p5 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p5),  .data_out(p5_r));
    register #(64) reg_p6 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p6),  .data_out(p6_r));
    register #(64) reg_p7 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p7),  .data_out(p7_r));
    register #(64) reg_p8 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p8),  .data_out(p8_r));
    register #(64) reg_p9 (.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p9),  .data_out(p9_r));
    register #(64) reg_p10(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p10), .data_out(p10_r));
    register #(64) reg_p11(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p11), .data_out(p11_r));
    register #(64) reg_p12(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p12), .data_out(p12_r));
    register #(64) reg_p13(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p13), .data_out(p13_r));
    register #(64) reg_p14(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p14), .data_out(p14_r));
    register #(64) reg_p15(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p15), .data_out(p15_r));
    register #(64) reg_p16(.clk(clk), .load(load_stage1), .reset(rstP), .data_in(p16), .data_out(p16_r));

    wire signed [63:0] s1, s2;
    carry_save_reduction csr(
        p1_r, p2_r, p3_r, p4_r, p5_r, p6_r, p7_r, p8_r,
        p9_r, p10_r, p11_r, p12_r, p13_r, p14_r, p15_r, p16_r,
        s1, s2
    );

    wire signed [63:0] s1_r, s2_r;
    register #(64) reg_s1(.clk(clk), .load(load_stage2), .reset(rstP), .data_in(s1), .data_out(s1_r));
    register #(64) reg_s2(.clk(clk), .load(load_stage2), .reset(rstP), .data_in(s2), .data_out(s2_r));

    wire signed [63:0] outp;
    cla_64bit fin(.a(s1_r), .b(s2_r), .cin(1'b0), .s(outp));
    register #(64) P(.clk(clk), .load(loadP), .reset(rstP), .data_in(outp), .data_out(outP));
endmodule

