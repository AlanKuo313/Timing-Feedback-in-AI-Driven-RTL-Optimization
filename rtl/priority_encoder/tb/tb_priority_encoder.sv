
`timescale 1ns/1ps

module tb_priority_encoder;

    localparam WIDTH = 64;
    localparam OUT_WIDTH = $clog2(WIDTH);

    logic [WIDTH-1:0] in;
    logic [OUT_WIDTH-1:0] out;

    int passed = 0;
    int failed = 0;

    priority_encoder #(
        .WIDTH(WIDTH)
    ) dut (
        .in(in),
        .out(out)
    );

    task automatic check(
        input logic [WIDTH-1:0] test_in,
        input logic [OUT_WIDTH-1:0] expected
    );
        in = test_in;
        #10;

        if (out === expected) begin
            passed++;
            $display("PASS: in=%h out=%0d",
                     in, out);
        end
        else begin
            failed++;
            $error("FAIL: in=%h out=%0d expected=%0d",
                   in, out, expected);
        end
    endtask

    initial begin
        in = '0;

        check(64'h0000_0000_0000_0000, 6'd0);
        check(64'h0000_0000_0000_0001, 6'd0);
        check(64'h8000_0000_0000_0000, 6'd63);
        check(64'hFFFF_FFFF_FFFF_FFFF, 6'd63);
        check(64'h0000_0000_0000_0005, 6'd2);
        check(64'hAAAA_AAAA_AAAA_AAAA, 6'd63);
        check(64'h5555_5555_5555_5555, 6'd62);
        check(64'h0000_0000_8000_0000, 6'd31);
        check(64'h0000_0001_0000_0000, 6'd32);
        check(64'h4000_0000_0000_0001, 6'd62);

        $display("-----------------------------");
        $display("PRIORITY ENCODER: Passed=%0d Failed=%0d",
                 passed, failed);

        if (failed != 0)
            $fatal(1, "PRIORITY ENCODER TEST FAILED");

        $display("ALL PRIORITY ENCODER TESTS PASSED");
        $finish;
    end

endmodule

