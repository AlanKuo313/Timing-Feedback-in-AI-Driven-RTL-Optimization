`timescale 1ns/1ps

module tb_popcount;

localparam WIDTH = 16;
    localparam COUNT_WIDTH = $clog2(WIDTH + 1);

logic clk = 0;
    logic [WIDTH-1:0] bits;
    logic [COUNT_WIDTH-1:0] count;

int passed = 0;
    int failed = 0;

popcount #(
        .WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .bits(bits),
        .count(count)
    );

    always #5 clk = ~clk;

task automatic check(
        input logic [WIDTH-1:0] test_bits,
        input logic [COUNT_WIDTH-1:0] expected
    );
        @(negedge clk);
        bits = test_bits;

@(posedge clk);
        #1;

if (count === expected) begin
            passed++;
            $display("PASS: bits=%h count=%0d",
                     bits, count);
        end
        else begin
            failed++;
            $error("FAIL: bits=%h count=%0d expected=%0d",
                   bits, count, expected);
        end
    endtask

initial begin
        bits = '0;

check(16'h0000, 5'd0);
        check(16'hFFFF, 5'd16);
        check(16'h0001, 5'd1);
        check(16'h8000, 5'd1);
        check(16'hAAAA, 5'd8);
        check(16'h5555, 5'd8);
        check(16'h00FF, 5'd8);
        check(16'hF000, 5'd4);
        check(16'hFFFE, 5'd15);
        check(16'hA5F3, 5'd10);

$display("-----------------------------");
        $display("POPCOUNT: Passed=%0d Failed=%0d",
                 passed, failed);

if (failed != 0)
            $fatal(1, "POPCOUNT TEST FAILED");

$display("ALL POPCOUNT TESTS PASSED");
        $finish;
    end

endmodule
