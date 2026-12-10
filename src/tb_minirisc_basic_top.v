`timescale 1ns/1ps
module tb_minirisc_image;
    reg clk = 0, reset = 1;
    reg [7:0] rd_addr = 64;
    wire done;
    wire [31:0] rd_data;
    reg [31:0] expected [0:35];
    integer i, errors;

    minirisc32_top dut(.clk(clk), .reset(reset), .done(done), .rd_addr(rd_addr), .rd_data(rd_data));

    always #5 clk = ~clk;

    initial begin
        expected[0]=16;  expected[1]=21;  expected[2]=22;  expected[3]=22;  expected[4]=21;  expected[5]=16;
        expected[6]=21;  expected[7]=33;  expected[8]=42;  expected[9]=42;  expected[10]=33; expected[11]=21;
        expected[12]=22; expected[13]=42; expected[14]=62; expected[15]=62; expected[16]=42; expected[17]=22;
        expected[18]=22; expected[19]=42; expected[20]=62; expected[21]=62; expected[22]=42; expected[23]=22;
        expected[24]=21; expected[25]=33; expected[26]=42; expected[27]=42; expected[28]=33; expected[29]=21;
        expected[30]=16; expected[31]=21; expected[32]=22; expected[33]=22; expected[34]=21; expected[35]=16;

        errors = 0;
        #50 reset = 0;
        wait (done == 1);

        for (i = 0; i < 36; i = i + 1) begin
            rd_addr = 64 + i;
            #40;
            if (rd_data !== expected[i]) begin
                errors = errors + 1;
                $display("FAIL: Mem[%0d] = %0d, expected %0d", 64 + i, rd_data, expected[i]);
            end
        end

        if (errors == 0) $display("PASS: all 36 pixels correct");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule