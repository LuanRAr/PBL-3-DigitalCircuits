// MEF1 - COORDENADORA PRINCIPAL

module mef1_coordenadora (
    input wire clk,                    // Clock 50MHz
    input wire reset,                  // Reset - KEY0
    input wire start,                  // Pulso de início - KEY0
    input wire tem_rolhas,             // Indica se há rolhas disponíveis
    input wire garrafa_presente,       // SW0 - garrafa na posição
    input wire processo_pronto,        // enchimento_ok & vedacao_ok
    input wire cq_ok,                  // CQ concluído
    output reg motor_ligado,           // Controle do motor
    output reg iniciar_enchimento,     // Sinal para MEF2
    output reg iniciar_vedacao,        // Sinal para MEF3
    output reg iniciar_cq,             // Sinal para MEF4
    output wire [1:0] estado_debug     // Saída de debug: estado atual
);

    // Código dos estados
    parameter IDLE                = 2'b00;
    parameter AGUARDANDO_GARRAFA  = 2'b01;
    parameter PROCESSANDO_GARRAFA = 2'b10;
    parameter CONTROLE_QUALIDADE  = 2'b11;
	 

    // Registrador de estado (Flip-flop tipo D)
    reg [1:0] estado_atual, proximo_estado;
    
    // Saída de debug: expõe o estado atual
    assign estado_debug = estado_atual;

    // Atualização de estado (Flip-flop tipo D)
    always @(posedge clk or posedge reset)
        if (reset)
            estado_atual <= IDLE;
        else
            estado_atual <= proximo_estado;

    // Lógica de próximo estado (combinacional)
    always @(*) begin
        case (estado_atual)
            IDLE:
                if (start & tem_rolhas)
                    proximo_estado = AGUARDANDO_GARRAFA;
                else
                    proximo_estado = IDLE;

            AGUARDANDO_GARRAFA:
                if (garrafa_presente & tem_rolhas)
                    proximo_estado = PROCESSANDO_GARRAFA;
                else
                    proximo_estado = AGUARDANDO_GARRAFA;

            PROCESSANDO_GARRAFA:
                if (processo_pronto)
                    proximo_estado = CONTROLE_QUALIDADE;
                else
                    proximo_estado = PROCESSANDO_GARRAFA;

            CONTROLE_QUALIDADE:
                if (cq_ok)
                    proximo_estado = AGUARDANDO_GARRAFA;
                else
                    proximo_estado = CONTROLE_QUALIDADE;

            default:
                proximo_estado = IDLE;
        endcase
    end

    // Lógica de saída (combinacional - Moore)
    always @(*) begin
        // Default: tudo desligado
        motor_ligado = 1'b0;
        iniciar_enchimento = 1'b0;
        iniciar_vedacao = 1'b0;
        iniciar_cq = 1'b0;

        case (estado_atual)
            AGUARDANDO_GARRAFA: begin
                motor_ligado = 1'b1;  // Motor ligado procurando garrafa
            end

            PROCESSANDO_GARRAFA: begin
                iniciar_enchimento = 1'b1;  // Ativa enchimento
                iniciar_vedacao = 1'b1;      // Ativa vedação
            end

            CONTROLE_QUALIDADE: begin
                iniciar_cq = 1'b1;  // Ativa CQ
            end
        endcase
    end

endmodule

