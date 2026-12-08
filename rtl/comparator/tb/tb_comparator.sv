`timescale 1ns/1ps

module tb_comparator;

    localparam WIDTH = 16;

logic clk = 0;
    logic [WIDTH-1:0] a, b;
    logic greater, equal;

int passed = 0;
    int failed = 0;

comparator #(
        .WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .a(a),
        .b(b),
        .greater(greater),
        .equal(equal)
    );

    always #5 clk = ~clk;

task automatic check(
        input logic [WIDTH-1:0] test_a,
        input logic [WIDTH-1:0] test_b,
        input logic expected_greater,
        input logic expected_equal
    );
        @(negedge clk);
        a = test_a;
        b = test_b;

@(posedge clk);
        #1;

if ((greater === expected_greater) &&
            (equal   === expected_equal)) begin

passed++;
            $display("PASS: a=%h b=%h greater=%b equal=%b",
                     a, b, greater, equal);
        end
        else begin
            failed++;
            $error("FAIL: a=%h b=%h greater=%b expected=%b equal=%b expected=%b",
                   a, b, greater, expected_greater,
                   equal, expected_equal);
        end
    endtask

initial begin
        a = '0;
        b = '0;

//    A         B         Greater Equal
        check(16'h0000, 16'h0000, 1'b0, 1'b1);
        check(16'h0001, 16'h0000, 1'b1, 1'b0);
        check(16'h0000, 16'h0001, 1'b0, 1'b0);
        check(16'hFFFF, 16'hFFFF, 1'b0, 1'b1);
        check(16'hFFFF, 16'h0000, 1'b1, 1'b0);
        check(16'h0000, 16'hFFFF, 1'b0, 1'b0);
        check(16'h8000, 16'h7FFF, 1'b1, 1'b0);
        check(16'hAAAA, 16'h5555, 1'b1, 1'b0);
        check(16'h1234, 16'h1234, 1'b0, 1'b1);
        check(16'h1234, 16'h1235, 1'b0, 1'b0);

$display("-----------------------------");
        $display("COMPARATOR: Passed=%0d Failed=%0d",
                 passed, failed);

if (failed != 0)
            $fatal(1, "COMPARATOR TEST FAILED");

$display("ALL COMPARATOR TESTS PASSED");
        $finish;
    end

endmodule
