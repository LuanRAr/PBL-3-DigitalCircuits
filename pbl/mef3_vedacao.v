// MEF3 - CONTROLE DE VEDAÇÃO

module mef3_vedacao (
    input wire clk,
    input wire reset,
    input wire iniciar_vedacao,        // Sinal da MEF1
    input wire enchimento_ok,          // Da MEF2 - enchimento concluído
    input wire tem_rolhas,             // Indica se há rolhas disponíveis
    output reg vedacao_led,            // LEDR[7]
    output reg vedacao_concluida,      // Sinal para MEF1
    output reg consumir_rolha          // Pulso para consumir 1 rolha
);

    // Código dos estados
    parameter IDLE     = 2'b00;
    parameter VEDANDO  = 2'b01;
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
                // Só veda se: enchimento concluído, iniciar_vedacao ativo E tem rolhas
                if (iniciar_vedacao & enchimento_ok & tem_rolhas)
                    proximo_estado = VEDANDO;
                else
                    proximo_estado = IDLE;

            VEDANDO:
                // Vai direto para COMPLETO no próximo clock (vedação instantânea)
                // Não verifica tem_rolhas aqui para evitar dependência circular
                proximo_estado = COMPLETO;

            COMPLETO:
                // Volta para IDLE apenas quando iniciar_vedacao voltar para 0
                // Isso evita que reinicie imediatamente
                if (~iniciar_vedacao)
                    proximo_estado = IDLE;
                else
                    proximo_estado = COMPLETO;  // Fica em COMPLETO até iniciar_vedacao = 0

            default:
                proximo_estado = IDLE;
        endcase
    end

    // Lógica de saída (combinacional - Moore)
    always @(*) begin
        // Default: tudo desligado
        vedacao_led = 1'b0;
        vedacao_concluida = 1'b0;
        consumir_rolha = 1'b0;

        case (estado_atual)
            VEDANDO: begin
                vedacao_led = 1'b1;      // Liga atuador
                consumir_rolha = 1'b1;    // Consome rolha (pulso de 1 ciclo)
            end

            COMPLETO: begin
                vedacao_concluida = 1'b1;  // Sinaliza conclusão
            end
        endcase
    end

endmodule



