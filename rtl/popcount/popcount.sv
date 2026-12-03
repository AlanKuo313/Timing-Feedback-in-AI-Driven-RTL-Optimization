module popcount #(
    parameter WIDTH = 64,
    localparam COUNT_WIDTH = $clog2(WIDTH + 1)
)(
    input  logic                   clk,
    input  logic [WIDTH-1:0]       bits,
    output logic [COUNT_WIDTH-1:0] count
);

    logic [COUNT_WIDTH-1:0] count_comb;

    always_comb begin
        count_comb = '0;
        for (int i = 0; i < WIDTH; i++) begin
            count_comb = count_comb + COUNT_WIDTH'(bits[i]);
        end
    end

    always_ff @(posedge clk) begin
        count <= count_comb;
    end

endmodule
