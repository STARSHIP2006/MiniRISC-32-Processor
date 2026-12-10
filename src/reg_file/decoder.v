module decoder(
    input wire [3:0] addr,
    input wire regwrite,
    output reg [15:0] decode_out
);
    always @(*) begin
        if(regwrite) begin
            case(addr) 
                4'b0000: decode_out = 16'b0000_0000_0000_0001;
                4'b0001: decode_out = 16'b0000_0000_0000_0010;
                4'b0010: decode_out = 16'b0000_0000_0000_0100;
                4'b0011: decode_out = 16'b0000_0000_0000_1000;
                4'b0100: decode_out = 16'b0000_0000_0001_0000;
                4'b0101: decode_out = 16'b0000_0000_0010_0000;
                4'b0110: decode_out = 16'b0000_0000_0100_0000;
                4'b0111: decode_out = 16'b0000_0000_1000_0000;
                4'b1000: decode_out = 16'b0000_0001_0000_0000;
                4'b1001: decode_out = 16'b0000_0010_0000_0000;
                4'b1010: decode_out = 16'b0000_0100_0000_0000;
                4'b1011: decode_out = 16'b0000_1000_0000_0000;
                4'b1100: decode_out = 16'b0001_0000_0000_0000;
                4'b1101: decode_out = 16'b0010_0000_0000_0000;
                4'b1110: decode_out = 16'b0100_0000_0000_0000;
                4'b1111: decode_out = 16'b1000_0000_0000_0000;
                default: decode_out = 16'b0000_0000_0000_0000;
            endcase
        end
        else begin
            decode_out = 16'b0000_0000_0000_0000;
        end
    end
endmodule
