module fast_booth_multiplier_32(
    input wire clk,
    input wire reset, 
    input wire start,
    input wire signed [31:0] multiplicand,
    input wire signed [31:0] multiplier,
    output wire signed [31:0] product,
    output wire done,
    output wire busy
);

    wire loadM, loadQ, load_stage1, load_stage2, loadP, rstM, rstQ, rstP;

    control_multiplier ctrl(
        .clk(clk),
        .reset(reset),
        .start(start),
        .loadM(loadM),
        .loadQ(loadQ),
        .load_stage1(load_stage1),
        .load_stage2(load_stage2),
        .loadP(loadP),
        .rstM(rstM),
        .rstQ(rstQ),
        .rstP(rstP),
        .busy(busy),
        .done(done)
    );
    wire [63:0] prod;
    datapath_mul dp(
        .clk(clk),
        .loadM(loadM),
        .loadQ(loadQ),
        .load_stage1(load_stage1),
        .load_stage2(load_stage2),
        .loadP(loadP),
        .rstM(rstM),
        .rstQ(rstQ),
        .rstP(rstP),
        .multiplicand(multiplicand),
        .multiplier(multiplier),
        .outP(prod)
    );
    assign product = $signed(prod[31:0]);
    
endmodule
