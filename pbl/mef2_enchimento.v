// MEF2 - CONTROLE DE ENCHIMENTO

module mef2_enchimento (
    input wire clk,
    input wire reset,
    input wire iniciar_enchimento,     // Sinal da MEF1
    input wire sensor_nivel,           // SW1 - Nível completo
    output reg valvula_enchimento,     // LEDR[8]
    output reg enchimento_concluido    // Sinal para MEF1
);

    // Código dos estados
    parameter IDLE     = 2'b00;
    parameter ENCHENDO = 2'b01;
    parameter COMPLETO = 2'b10;

    // Registrador de estado (Flip-flop tipo D)
    reg [1:0] estado_atual, proximo_estado;

    // Atualização de estado (Flip-flop tipo D)
    always @(posedge clk, posedge reset)
        if (reset)
            estado_atual <= IDLE;
        else
            estado_atual <= proximo_estado;

    // Próximo estado
    always @(*) begin
        case (estado_atual)
            IDLE:
                // Só vai para ENCHENDO se iniciar_enchimento estiver ativo não estiver em COMPLETO (evita loop)
                if (iniciar_enchimento)
                    proximo_estado = ENCHENDO;
                else
                    proximo_estado = IDLE;

            ENCHENDO:
                if (sensor_nivel)
                    proximo_estado = COMPLETO;
                else
                    proximo_estado = ENCHENDO;

            COMPLETO:
                // Volta para IDLE apenas quando iniciar_enchimento voltar para 0
                // Isso evita que reinicie imediatamente // SEM ISSO QND EU ATIVAVA O SENSOR DE NIVEL E DEPOIS DESATIVAVA ELE, O CODIGO VOLTAVA PRO ESTADO DE ENCHENDO 
                if (~iniciar_enchimento)
                    proximo_estado = IDLE;
                else
                    proximo_estado = COMPLETO;  // Fica em COMPLETO até iniciar_enchimento = 0

            default:
                proximo_estado = IDLE;
        endcase
    end

    // Lógica de saída (combinacional - Moore)
    always @(*) begin
        // Default: tudo desligado
        valvula_enchimento = 1'b0;
        enchimento_concluido = 1'b0;

        case (estado_atual)
            ENCHENDO: begin
                valvula_enchimento = 1'b1;  // Liga válvula
            end

            COMPLETO: begin
                enchimento_concluido = 1'b1;  // Sinaliza conclusão
            end
        endcase
    end

endmodule



