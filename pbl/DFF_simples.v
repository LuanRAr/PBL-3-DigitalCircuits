module DFF_simples (output reg Q, input D, input clk);
    initial Q = 1'b0;
    always @(posedge clk)
        Q <= D;
endmodule