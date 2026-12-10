module carry_save_reduction(
    input wire signed [63:0] P1,
    input wire signed [63:0] P2,
    input wire signed [63:0] P3,
    input wire signed [63:0] P4,
    input wire signed [63:0] P5,
    input wire signed [63:0] P6,
    input wire signed [63:0] P7,
    input wire signed [63:0] P8,
    input wire signed [63:0] P9,
    input wire signed [63:0] P10,
    input wire signed [63:0] P11,
    input wire signed [63:0] P12,
    input wire signed [63:0] P13,
    input wire signed [63:0] P14,
    input wire signed [63:0] P15,
    input wire signed [63:0] P16,
    output wire signed [63:0] S1,
    output wire signed [63:0] S2
);
    wire signed [63:0] out10, out11, out20, out21, out30, out31, out40, out41, out50, out51, out60, out61, out70, out71, out80, out81, out90, out91, out100, out101, out110, out111, out120, out121, out130, out131, out140, out141;
    carry_save_adder x1(.X(P1), .Y(P2), .Z(P3), .S(out10), .C(out11));
    carry_save_adder x2(.X(P4), .Y(P5), .Z(P6), .S(out20), .C(out21));
    carry_save_adder x3(.X(P7), .Y(P8), .Z(P9), .S(out30), .C(out31));
    carry_save_adder x4(.X(P10), .Y(P11), .Z(P12), .S(out40), .C(out41));
    carry_save_adder x5(.X(P13), .Y(P14), .Z(P15), .S(out50), .C(out51));
    carry_save_adder x6(.X(out10), .Y(out11), .Z(out20), .S(out60), .C(out61));
    carry_save_adder x7(.X(out21), .Y(out30), .Z(out31), .S(out70), .C(out71));
    carry_save_adder x8(.X(out40), .Y(out41), .Z(out50), .S(out80), .C(out81));
    carry_save_adder x9(.X(out60), .Y(out61), .Z(out70), .S(out90), .C(out91));
    carry_save_adder x10(.X(out71), .Y(out80), .Z(out81), .S(out100), .C(out101));
    carry_save_adder x11(.X(out90), .Y(out91), .Z(out100), .S(out110), .C(out111));
    carry_save_adder x12(.X(out101), .Y(out51), .Z(P16), .S(out120), .C(out121));
    carry_save_adder x13(.X(out110), .Y(out111), .Z(out120), .S(out130), .C(out131));
    carry_save_adder x14(.X(out130), .Y(out131), .Z(out121), .S(S1), .C(S2));
endmodule