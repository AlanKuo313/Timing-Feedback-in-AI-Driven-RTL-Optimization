
`timescale 1ns/1ps

module tb_adder;

    localparam WIDTH = 16;

    logic clk = 0;
    logic [WIDTH-1:0] a, b;
    logic [WIDTH:0] sum;

    int passed = 0;
    int failed = 0;

    adder #(
        .WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .a(a),
        .b(b),
        .sum(sum)
    );

    always #5 clk = ~clk;

    task automatic check(
        input logic [WIDTH-1:0] test_a,
        input logic [WIDTH-1:0] test_b,
        input logic [WIDTH:0] expected
    );
        @(negedge clk);
        a = test_a;
        b = test_b;

        @(posedge clk);
        #1;

        if (sum === expected) begin
            passed++;
            $display("PASS: a=%h b=%h sum=%h",
                     a, b, sum);
        end
        else begin
            failed++;
            $error("FAIL: a=%h b=%h sum=%h expected=%h",
                   a, b, sum, expected);
        end
    endtask

    initial begin
        a = '0;
        b = '0;

        check(16'h0000, 16'h0000, 17'h00000);
        check(16'h0001, 16'h0001, 17'h00002);
        check(16'h1234, 16'h4321, 17'h05555);
        check(16'hFFFF, 16'h0000, 17'h0FFFF);
        check(16'hFFFF, 16'h0001, 17'h10000);
        check(16'hFFFF, 16'hFFFF, 17'h1FFFE);
        check(16'hAAAA, 16'h5555, 17'h0FFFF);
        check(16'h8000, 16'h8000, 17'h10000);
        check(16'h7FFF, 16'h0001, 17'h08000);
        check(16'hABCD, 16'h1234, 17'h0BE01);

        $display("-----------------------------");
        $display("ADDER: Passed=%0d Failed=%0d",
                 passed, failed);

        if (failed != 0)
            $fatal(1, "ADDER TEST FAILED");

        $display("ALL ADDER TESTS PASSED");
        $finish;
    end

endmodule

