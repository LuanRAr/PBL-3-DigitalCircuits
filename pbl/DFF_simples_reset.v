// ============================================================================
// FLIP-FLOP TIPO D SIMPLES COM RESET
// ============================================================================
// Descrição: Flip-flop tipo D com reset assíncrono
//            Reset ativo alto (quando reset=1, Q=0)
// ============================================================================

module DFF_simples_reset (
    output reg Q,
    input D,
    input clk,
    input reset
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            Q <= 1'b0;  // Reset: Q vai para 0
        else
            Q <= D;      // Normal: Q recebe D
    end

endmodule

