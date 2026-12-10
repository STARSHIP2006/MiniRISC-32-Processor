`timescale 1ns / 1ps
module uart_frame_tx #(parameter integer PAUSE_CLKS = 50_000_000)(
    input  wire clk, input wire rst, input wire done,
    output reg  [7:0] rd_addr, input wire [31:0] rd_data,
    input  wire tx_busy, output reg tx_start, output reg [7:0] tx_data
);
    localparam W=0, PREP=1, L1=2, L2=3, SEND=4, BUSY=5, PAUSE=6;
    reg [2:0] st; reg [5:0] idx; reg [31:0] cnt;
    wire [7:0] cur = (idx == 0) ? 8'hAA : (idx == 1) ? 8'h55 : rd_data[7:0];
    always @(posedge clk) begin
        if (rst) begin st <= W; idx <= 0; rd_addr <= 8'd64; tx_start <= 0; tx_data <= 0; cnt <= 0; end
        else begin
            tx_start <= 1'b0;
            case (st)
                W:    if (done) begin idx <= 0; st <= PREP; end
                PREP: begin if (idx >= 2) begin rd_addr <= 8'd62 + idx; st <= L1; end else st <= SEND; end
                L1:   st <= L2;
                L2:   st <= SEND;
                SEND: if (!tx_busy) begin tx_data <= cur; tx_start <= 1'b1; st <= BUSY; end
                BUSY: if (tx_busy) begin
                          if (idx == 6'd37) begin cnt <= 0; st <= PAUSE; end
                          else begin idx <= idx + 1'b1; st <= PREP; end
                      end
                PAUSE: begin cnt <= cnt + 1'b1; if (cnt == PAUSE_CLKS) begin idx <= 0; st <= PREP; end end
                default: st <= W;
            endcase
        end
    end
endmodule
