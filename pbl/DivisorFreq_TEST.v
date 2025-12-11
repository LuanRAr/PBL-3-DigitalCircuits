// DIVISOR DE FREQUÊNCIA - VERSÃO TESTE (para simulação)

module DivisorFreq_TEST (
    input wire clk,
    input wire reset,
    output reg slow_clk
);

    // Contador de 4 bits (0-15)
    reg [3:0] contador;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            contador <= 4'b0;
            slow_clk <= 1'b0;
        end
        else begin
            contador <= contador + 1;
            
            // A cada 16 ciclos, alterna o slow_clk
            if (contador == 4'b1111) begin
                slow_clk <= ~slow_clk;  // Toggle
                contador <= 4'b0;
            end
        end
    end

endmodule

