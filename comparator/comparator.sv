module comparator #(
    parameter WIDTH = 64
)(
    input  wire             clk,
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    output reg              greater,
    output reg              equal
);

    always @(posedge clk) begin
        greater <= (a > b);
        equal   <= (a == b);
    end

endmodule
