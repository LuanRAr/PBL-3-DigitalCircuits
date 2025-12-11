module contadorDuzias(
    input clk,
    input reset,
    input incD,               // pulso de incrementar dúzia
    output [3:0] Q,           // valor atual (0–9)
    output carry_out          // 1 quando chega a 10
);

    wire [3:0] d;             // entradas dos FFs
    wire [3:0] q;             // saídas dos FFs

    assign Q = q;

    // Detecta quando chegou em 10 (1010b)
    assign carry_out = (q == 4'b1010);

    // Lógica de incremento síncrono
    wire [3:0] sum;
    assign sum = q + (incD ? 1 : 0);

    // Se chegar em 10, trava em 0
    assign d = (carry_out) ? 4'b0000 : sum;

    // Flip-flops
    DFF_simples_reset ff0(q[0], d[0], clk, reset);
    DFF_simples_reset ff1(q[1], d[1], clk, reset);
    DFF_simples_reset ff2(q[2], d[2], clk, reset);
    DFF_simples_reset ff3(q[3], d[3], clk, reset);

endmodule
