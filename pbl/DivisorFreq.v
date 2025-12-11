module DivisorFreq (
    input clk,
    input reset,      // Reset assíncrono
    output slow_clk
);
    wire [25:0] Q;

    // Usando DFF com reset para todos os flip-flops
    DFF_simples_reset ff0 (Q[0], ~Q[0], clk, reset);
    DFF_simples_reset ff1 (Q[1], ~Q[1], Q[0], reset);
    DFF_simples_reset ff2 (Q[2], ~Q[2], Q[1], reset);
    DFF_simples_reset ff3 (Q[3], ~Q[3], Q[2], reset);
    DFF_simples_reset ff4 (Q[4], ~Q[4], Q[3], reset);
    DFF_simples_reset ff5 (Q[5], ~Q[5], Q[4], reset);
    DFF_simples_reset ff6 (Q[6], ~Q[6], Q[5], reset);
    DFF_simples_reset ff7 (Q[7], ~Q[7], Q[6], reset);
    DFF_simples_reset ff8 (Q[8], ~Q[8], Q[7], reset);
    DFF_simples_reset ff9 (Q[9], ~Q[9], Q[8], reset);
    DFF_simples_reset ff10 (Q[10], ~Q[10], Q[9], reset);
    DFF_simples_reset ff11 (Q[11], ~Q[11], Q[10], reset);
    DFF_simples_reset ff12 (Q[12], ~Q[12], Q[11], reset);
    DFF_simples_reset ff13 (Q[13], ~Q[13], Q[12], reset);
    DFF_simples_reset ff14 (Q[14], ~Q[14], Q[13], reset);
    DFF_simples_reset ff15 (Q[15], ~Q[15], Q[14], reset);
    DFF_simples_reset ff16 (Q[16], ~Q[16], Q[15], reset);
    DFF_simples_reset ff17 (Q[17], ~Q[17], Q[16], reset);
    DFF_simples_reset ff18 (Q[18], ~Q[18], Q[17], reset);
    DFF_simples_reset ff19 (Q[19], ~Q[19], Q[18], reset);
    DFF_simples_reset ff20 (Q[20], ~Q[20], Q[19], reset);
    DFF_simples_reset ff21 (Q[21], ~Q[21], Q[20], reset);
    DFF_simples_reset ff22 (Q[22], ~Q[22], Q[21], reset);
    DFF_simples_reset ff23 (Q[23], ~Q[23], Q[22], reset);
    DFF_simples_reset ff24 (Q[24], ~Q[24], Q[23], reset);
    DFF_simples_reset ff25 (Q[25], ~Q[25], Q[24], reset);

    // Saída do divisor
    assign slow_clk = Q[19];
endmodule