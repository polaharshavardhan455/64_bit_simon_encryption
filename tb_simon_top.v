// -----------------------------------------------------------------------------
// tb_simon_top.v : self-checking testbench with the published SIMON 64/128 vector
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_simon_top;
    reg          clk = 0;
    reg          rst_n = 0;
    reg          start = 0;
    reg  [127:0] key;
    reg  [63:0]  plaintext;
    wire [63:0]  ciphertext;
    wire         done;

    localparam [127:0] KEY      = 128'h1b1a1918_13121110_0b0a0908_03020100;
    localparam [63:0]  PLAIN    = 64'h656b696c_20646e75;
    localparam [63:0]  EXPECTED = 64'h44c8fc20_b9dfa07a;

    simon_top dut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .key(key), .plaintext(plaintext),
        .ciphertext(ciphertext), .done(done)
    );

    always #5 clk = ~clk;   // 100 MHz

    initial begin
        $dumpfile("sim/simon_tb.vcd");
        $dumpvars(0, tb_simon_top);

        key = KEY;
        plaintext = PLAIN;

        #20 rst_n = 1;
        #10 start = 1;
        #10 start = 0;

        // wait for done, with a timeout
        fork : wait_block
            begin wait (done); disable wait_block; end
            begin #10000; $display("TIMEOUT: done never asserted"); disable wait_block; end
        join

        #10;
        if (ciphertext === EXPECTED)
            $display("PASS: ciphertext = %h", ciphertext);
        else
            $display("FAIL: got %h, expected %h", ciphertext, EXPECTED);

        $finish;
    end
endmodule
