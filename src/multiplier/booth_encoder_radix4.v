module booth_encoder(
    input wire signed [63:0] M,
    input [2:0] Q,
    input wire [4:0] shift,
    output reg signed [63:0] outM
);
    wire [5:0] shift2 = shift << 1;
    wire signed [33:0] m_ext = {{2{M[31]}}, M[31:0]};
    reg  signed [33:0] bv;

    always @(*) begin
        case (Q)
            3'b000, 3'b111: bv = 34'sd0;
            3'b001, 3'b010: bv = m_ext;
            3'b011        : bv = m_ext <<< 1;
            3'b100        : bv = -(m_ext <<< 1);
            3'b101, 3'b110: bv = -m_ext;
            default       : bv = 34'sd0;
        endcase
        outM = $signed({{30{bv[33]}}, bv}) <<< shift2;
    end
endmodule
