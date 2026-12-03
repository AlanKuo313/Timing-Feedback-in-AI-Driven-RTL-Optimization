module priority_encoder#(
	WIDTH=64
)(
input logic[WIDTH-1:0] in,
output logic [$clog2(WIDTH)-1:0] out
);

localparam OUT_WIDTH = $clog2(WIDTH);

always_comb begin
	out ='0;
	for(int i=0; i<WIDTH;i++) begin
		if(in[i])
			out = OUT_WIDTH'(i);
	end
end
endmodule
