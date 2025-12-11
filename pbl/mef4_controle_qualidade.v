// MEF4 - CONTROLE DE QUALIDADE


module mef4_controle_qualidade (
    input wire clk,
    input wire reset,
    input wire iniciar_cq,          // Sinal da MEF1
    input wire sensor_cq,           // SW2 - Sensor de controle de qualidade
    output reg motor_cq_ligado,     // Controle do motor (combinado com MEF1)
    output reg led_descarte,        // LEDR[5] - Descarte (sensor_cq = 0)
    output reg led_aprovado,        // LEDR[4] - Aprovado (sensor_cq = 1)
    output reg cq_ok                // Sinal para MEF1 (CQ concluído)
);

    // Código dos estados
    parameter IDLE            = 2'b00;
    parameter MOVENDO_PARA_CQ = 2'b01;
    parameter VERIFICANDO_CQ  = 2'b10;
    parameter FINALIZANDO     = 2'b11;

    // Registrador de estado (Flip-flop tipo D)
    reg [1:0] estado_atual, proximo_estado;

    // Atualização de estado (Flip-flop tipo D)
    always @(posedge clk, posedge reset)
        if (reset)
            estado_atual <= IDLE;
        else
            estado_atual <= proximo_estado;

    // Lógica de próximo estado (combinacional)
    always @(*) begin
        case (estado_atual)
            IDLE:
                if (iniciar_cq)
                    proximo_estado = MOVENDO_PARA_CQ;
                else
                    proximo_estado = IDLE;

            MOVENDO_PARA_CQ:
                // Vai direto para VERIFICANDO no próximo clock (motor ligado por 1 ciclo)
                proximo_estado = VERIFICANDO_CQ;

            VERIFICANDO_CQ:
                // Aguarda sensor_cq e depois vai para FINALIZANDO
                if (sensor_cq == 1'b0)
                    proximo_estado = FINALIZANDO;  // Descarte
                else if (sensor_cq == 1'b1)
                    proximo_estado = FINALIZANDO;  // Aprovado
                else
                    proximo_estado = VERIFICANDO_CQ;

            FINALIZANDO:
                // Volta para IDLE apenas quando iniciar_cq voltar para 0
                // Isso evita que reinicie imediatamente
                if (~iniciar_cq)
                    proximo_estado = IDLE;
                else
                    proximo_estado = FINALIZANDO;  // Fica em FINALIZANDO até iniciar_cq = 0

            default:
                proximo_estado = IDLE;
        endcase
    end

    // Lógica de saída
    always @(*) begin
        // Default: tudo desligado
        motor_cq_ligado = 1'b0;
        led_descarte = 1'b0;
        led_aprovado = 1'b0;
        cq_ok = 1'b0;

        case (estado_atual)
            MOVENDO_PARA_CQ: begin
                motor_cq_ligado = 1'b1;  // Liga motor por 1 ciclo para mover até CQ
            end

            VERIFICANDO_CQ: begin
                // Motor desligado (garrafa parada para análise)
                // LEDs acendem baseado no sensor_cq (combinacional)
                if (sensor_cq == 1'b0)
                    led_descarte = 1'b1;   // Descarte
                else
                    led_aprovado = 1'b1;  // Aprovado
            end

            FINALIZANDO: begin
                motor_cq_ligado = 1'b1;  // Liga motor para mover até final
                cq_ok = 1'b1;           // Sinaliza conclusão
            end
        endcase
    end

endmodule

