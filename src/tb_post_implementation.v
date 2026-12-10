`timescale 1ns/1ps
module tb_minirisc_board;
    reg clk = 0, rstn = 0;
    wire uart_pin;
    wire [0:0] led;
    reg [7:0] expected [0:35];
    reg [7:0] data;
    integer i, errors;

    nexys4ddr_minirisc_top dut(.CLK100MHZ(clk), .CPU_RESETN(rstn), .UART_RXD_OUT(uart_pin), .LED(led));

    always #5 clk = ~clk;

    task receive_byte;
        integer k;
        begin
            @(negedge uart_pin);
            #4340;
            for (k = 0; k < 8; k = k + 1) begin
                #8680;
                data[k] = uart_pin;
            end
            #8680;
        end
    endtask

    initial begin
        expected[0]=16;  expected[1]=21;  expected[2]=22;  expected[3]=22;  expected[4]=21;  expected[5]=16;
        expected[6]=21;  expected[7]=33;  expected[8]=42;  expected[9]=42;  expected[10]=33; expected[11]=21;
        expected[12]=22; expected[13]=42; expected[14]=62; expected[15]=62; expected[16]=42; expected[17]=22;
        expected[18]=22; expected[19]=42; expected[20]=62; expected[21]=62; expected[22]=42; expected[23]=22;
        expected[24]=21; expected[25]=33; expected[26]=42; expected[27]=42; expected[28]=33; expected[29]=21;
        expected[30]=16; expected[31]=21; expected[32]=22; expected[33]=22; expected[34]=21; expected[35]=16;

        errors = 0;
        #1000 rstn = 1;

        receive_byte; if (data !== 8'hAA) errors = errors + 1;
        receive_byte; if (data !== 8'h55) errors = errors + 1;

        for (i = 0; i < 36; i = i + 1) begin
            receive_byte;
            $display("pixel %0d = %0d", i, data);
            if (data !== expected[i]) errors = errors + 1;
        end

        if (errors == 0) $display("PASS: all 36 pixels received over UART");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin
        #20000000;
        $display("TIMEOUT");
        $finish;
    end
endmodule