`timescale 1ns / 1ps
module nexys4ddr_minirisc_top(
    input  wire CLK100MHZ,
    input  wire CPU_RESETN,
    output wire UART_RXD_OUT,
    output wire [0:0] LED
);
    (* ASYNC_REG = "TRUE" *) reg [2:0] reset_pipe = 3'b000;
    always @(posedge CLK100MHZ or negedge CPU_RESETN)
        if (!CPU_RESETN) reset_pipe <= 3'b000; else reset_pipe <= {reset_pipe[1:0], 1'b1};
    wire rst = !reset_pipe[2];

    wire done; wire [7:0] rd_addr; wire [31:0] rd_data;
    minirisc32_top cpu(.clk(CLK100MHZ), .reset(rst), .done(done), .rd_addr(rd_addr), .rd_data(rd_data));

    wire tx_busy, tx_start, tx_done; wire [7:0] tx_data;
    uart_tx #(.CLKS_PER_BIT(868)) u_tx(.clk(CLK100MHZ), .rst(rst), .start(tx_start),
        .data_in(tx_data), .tx_pin(UART_RXD_OUT), .busy(tx_busy), .tx_done(tx_done));
    uart_frame_tx #(.PAUSE_CLKS(50_000_000)) fr(.clk(CLK100MHZ), .rst(rst), .done(done),
        .rd_addr(rd_addr), .rd_data(rd_data), .tx_busy(tx_busy), .tx_start(tx_start), .tx_data(tx_data));
    assign LED[0] = done;
endmodule
