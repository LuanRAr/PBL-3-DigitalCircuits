// REGISTRADOR DE ROLHAS

module registrador_rolhas (
    input wire clk,
    input wire reset,
    input wire consumir_rolha,
    input wire sw7_add_rolha,
    output reg [6:0] contador_armazem,
    output reg [6:0] contador_dispensador,
    output wire tem_rolhas
);

    parameter ARMAZEM_INICIAL = 7'd31;
    parameter DISPENSADOR_INICIAL = 7'd15;

    initial begin
        contador_armazem = 7'd0;
        contador_dispensador = 7'd0;
    end

    // Sincronização dos sinais assíncronos (2 FFs)
    reg sw7_s1, sw7_s2;
    reg cons_s1, cons_s2;
    
    always @(posedge clk, posedge reset) begin
        if (reset) begin
            sw7_s1 <= 0; sw7_s2 <= 0;
            cons_s1 <= 0; cons_s2 <= 0;
        end
        else begin
            sw7_s1 <= sw7_add_rolha;
            sw7_s2 <= sw7_s1;
            cons_s1 <= consumir_rolha;
            cons_s2 <= cons_s1;
        end
    end

    // Detector de borda para consumir_rolha
    wire cons_pulso = cons_s1 & ~cons_s2;

    assign tem_rolhas = (contador_dispensador > 0);

     reg [6:0] prox_disp, prox_arm;
    always @(*) begin
        prox_disp = contador_dispensador;
        prox_arm = contador_armazem;

        if (sw7_s2 && contador_dispensador < 99)
            prox_disp = contador_dispensador + 1;
        else if (cons_pulso && contador_dispensador > 0)
            prox_disp = contador_dispensador - 1;

        // Se chegar a 5 rolhas e tiver pelo menos 15 no armazém
        if (prox_disp == 5 && contador_armazem >= 15) begin
            prox_disp = prox_disp + 15; // 
            prox_arm = contador_armazem - 15;
        end
    end

    // Flip-flops
    always @(posedge clk, posedge reset) begin
        if (reset) begin
            contador_armazem <= ARMAZEM_INICIAL;
            contador_dispensador <= DISPENSADOR_INICIAL;
        end
        else begin
            contador_armazem <= prox_arm;
            contador_dispensador <= prox_disp;
        end
    end

endmodule
