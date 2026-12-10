module register #(
    parameter width = 32
)
(
    input wire clk,
    input wire reset,
    input wire [width - 1: 0] data_in,
    input wire load,
    (* max_fanout = 16 *) output reg [width - 1: 0] data_out
);
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            data_out <= 0;
        end
        else if(load) begin
            data_out <= data_in;
        end
    end
endmodule
