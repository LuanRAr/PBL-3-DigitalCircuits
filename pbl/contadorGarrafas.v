module contadorGarrafas(
    input clk,
    input reset,
    input incG,              // pulso do sensor da garrafa
    output [4:0] Q,          // valor atual (0–11)
    output carry_out         // pulso para a próxima dúzia
);

    wire [4:0] d;            // entradas dos FFs
    wire [4:0] q;            // saídas dos FFs

    assign Q = q;

    // Detecta quando chegou em 12 (01100b)
    // Lembrando: 0 a 11 são válidos, 12 deve gerar carry_out
    assign carry_out =
        (q == 5'b01100);  // valor 12

    // Incremento síncrono
    wire [4:0] sum;
    assign sum = q + (incG ? 1 : 0);

    // Travamento:
    // Se chegar em 12 → volta a 0
    assign d = (carry_out) ? 5'b00000 : sum;

    // Flip-flops estruturais
    DFF_simples_reset ff0(q[0], d[0], clk, reset);
    DFF_simples_reset ff1(q[1], d[1], clk, reset);
    DFF_simples_reset ff2(q[2], d[2], clk, reset);
    DFF_simples_reset ff3(q[3], d[3], clk, reset);
    DFF_simples_reset ff4(q[4], d[4], clk, reset);

endmodule
