module sistema_vinhovasf_top (
    // Entradas da placa
    input  wire CLOCK_50,        // Clock principal da FPGA (50MHz)
    input  wire reset,            // Botão de reset
    input  wire entrada,          // Entrada do botão (KEY0 ou outro)
    input  wire sensor_garrafa,   // SW0 - Sensor de garrafa presente
    input wire adicionar_rolha,   // SW7 - Adicionar rolha manualmente
    input wire sensor_nivel,      // SW1 - Sensor de nível completo
    input wire sensor_cq,          // SW2 - Sensor de controle de qualidade
    output wire LED_Pulse,        // Botão limpo (pulso da MEF Mealy) - start para MEF1
    output wire LED_Div,          // LED mostrando clock dividido
    output wire iniciar_vedacao_debug, //Iniciar vedação
    output wire [9:0] LEDR,        // LEDs de debug da MEF1
	 output wire [6:0] segments_dispensador_unidade, // Display Unidade 
    output wire [6:0] segments_dispensador_dezena,  // Display Dezena 
	 output wire [6:0] segments_duzias_unidade       // Display Duzias 0 a 9
);

    // DIVISOR DE FREQUÊNCIA
    wire slow_clk;  // Clock dividido (~1Hz)
    
    // Instancia o divisor de frequência COM RESET
    DivisorFreq div (
        .clk(CLOCK_50),
        .reset(1'b0),      // Reset conectado
        .slow_clk(slow_clk)
    );

    // LED auxiliar pra visualizar o clock dividido
    assign LED_Div = slow_clk;
    
    // BOTÃO LIMPO (start/reset) - MEF Mealy
    // Instancia a máquina de estados Mealy
    level_to_pulse_mealy mef (
        .clk(slow_clk),
        .reset(1'b0),
        .entrada(~entrada),
        .pulso(LED_Pulse)  // Saída: pulso limpo (usado como start da MEF1)
    );

    // SINAIS PARA O GERENCIADOR DE ROLHAS
    wire [6:0] contador_armazem, contador_dispensador;
    wire tem_rolhas;

    
    
    // SINAIS PARA MEF4 - controle de qualidade
    wire cq_ok;              // Sinal de saída da MEF4 indicando que CQ foi concluído
    wire motor_cq_ligado;    // Controle do motor pela MEF4
    wire led_descarte;       // LED de descarte (sensor_cq = 0)
    wire led_aprovado;       // LED de aprovado (sensor_cq = 1)


    // Sinal combinado: processo_pronto
    wire processo_pronto;
    assign processo_pronto = enchimento_ok & vedacao_ok; //enchimento_ok vem da MEF2 e vedacao_ok vem da MEF3
    // SINAIS DE SAÍDA DA MEF1
    wire motor_ligado;
    wire iniciar_enchimento;
    wire iniciar_vedacao;
    wire iniciar_cq;
    wire [1:0] estado_mef1;  // Estado atual da MEF1 (debug)
	 

    
    // SINAIS PARA MEF2 - enchimento
    wire enchimento_ok; //sinal de saida da MEF2 indiciando que encheu a garrafa

    // SINAIS PARA MEF3 - vedação
    wire vedacao_ok; //sinal de saida da MEF3 indiciando que vedo a garrafa
    wire consumir_rolha_mef3; //sinal de saida da MEF3 indiciando que devemos consumir uma rolha
    
    // Sinal combinado: consumir_rolha da MEF3
    wire consumir_rolha;
    assign consumir_rolha = consumir_rolha_mef3; 

    // REGISTRADOR DE ROLHAS (Flip-flop tipo D) 
    registrador_rolhas reg_rolhas (
        .clk(slow_clk),
        .reset(LED_Pulse),
        .consumir_rolha(consumir_rolha),
        .sw7_add_rolha(~adicionar_rolha),
        .contador_armazem(contador_armazem),
        .contador_dispensador(contador_dispensador),
        .tem_rolhas(tem_rolhas)
    );

	rolhasBcd rolhas_disp_conv (
        // Conecta os 5 bits menos significativos do contador (0 a 31)
        .B(contador_dispensador[4:0]), 
        
        // Saídas para os displays de 7-segmentos
        .segments_unidade(segments_dispensador_unidade),
        .segments_dezena(segments_dispensador_dezena)
    );

	 wire reset0;
	 assign reset0 = 1'b0;
    
    // MEF1 - COORDENADORA PRINCIPAL
    mef1_coordenadora mef1 (
        .clk(slow_clk),
        .reset(reset),
        .start(LED_Pulse),  // Usa o pulso limpo da MEF Mealy
        .tem_rolhas(tem_rolhas),
        .garrafa_presente(sensor_garrafa),
        .processo_pronto(processo_pronto),
        .cq_ok(cq_ok),
        .motor_ligado(motor_ligado),
        .iniciar_enchimento(iniciar_enchimento),
        .iniciar_vedacao(iniciar_vedacao),
        .iniciar_cq(iniciar_cq),
        .estado_debug(estado_mef1)  // Debug: estado atual
    );
    assign iniciar_vedacao_debug = tem_rolhas; //PRINTANDO O TEM ROLHAS LEDR6
	 //LEDR0 TA COM START DO PULSE
	 

    // MEF2 - ENCHIMENTO
    mef2_enchimento mef2 (
        .clk(slow_clk),
        .reset(LED_Pulse),
        .iniciar_enchimento(iniciar_enchimento),
        .sensor_nivel(sensor_nivel),
        .valvula_enchimento(LEDR[8]),
        .enchimento_concluido(enchimento_ok)
    );

    // MEF3 - VEDAÇÃO
    mef3_vedacao mef3 (
        .clk(slow_clk),
        .reset(LED_Pulse),
        .iniciar_vedacao(iniciar_vedacao),
        .enchimento_ok(enchimento_ok),
        .tem_rolhas(tem_rolhas),          // Verifica se há rolhas antes de vedar
        .vedacao_led(LEDR[7]),
        .vedacao_concluida(vedacao_ok),
        .consumir_rolha(consumir_rolha_mef3)  // Pulso para consumir 1 rolha
    );

    // MEF4 - CONTROLE DE QUALIDADE
    mef4_controle_qualidade mef4 (
        .clk(slow_clk),
        .reset(LED_Pulse),
        .iniciar_cq(iniciar_cq),
        .sensor_cq(sensor_cq),
        .motor_cq_ligado(motor_cq_ligado),
        .led_descarte(led_descarte),
        .led_aprovado(led_aprovado),
        .cq_ok(cq_ok)
    );
	 
	 	 
    // SINAIS PARA CONTADORES DE PRODUÇÃO (Garrafas e Dúzias)
    wire carry_garrafas;             // Pulso do contador de garrafas (a cada 12)
    wire carry_duzias;               // Pulso do contador de dúzias (a cada 10)
    wire [4:0] cont_garrafas_valor;  // Valor do contador de garrafas (0-11)
    wire [3:0] cont_duzias_valor;    // Valor do contador de dúzias (0-9)

    // CONTADOR DE GARRAFAS (0-11)
    contadorGarrafas c_garrafas (
        .clk(slow_clk),
        .reset(LED_Pulse),              // Reseta/inicia com o pulso de start
        .incG(led_aprovado),            // Incrementa a cada garrafa finalizada pelo CQ
        .Q(cont_garrafas_valor),
        .carry_out(carry_garrafas)      // Pulso para incrementar o contador de dúzias
    );
	 
    // CONTADOR DE DÚZIAS (0-9)
    contadorDuzias c_duzias (
        .clk(slow_clk),
        .reset(LED_Pulse),              // Reseta/inicia com o pulso de start
        .incD(carry_garrafas),          // Incrementa a cada 12 garrafas (pulso do carry)
        .Q(cont_duzias_valor),
        .carry_out(carry_duzias)        // Carry-out das dúzias (pode ser ignorado se não for usado)
    );
	 
	 decoder decoderDuzias (
        // O valor de cont_duzias_valor (4 bits, 0 a 9) já é BCD
        .S(cont_duzias_valor),             
        .segments(segments_duzias_unidade)  // Saída para o display de unidades de dúzias
    );

    // CONEXÃO DOS LEDs E MOTOR
    
    // LEDR[9] = Motor ligado (combinado: MEF1 OU MEF4)
    assign LEDR[9] = motor_ligado | motor_cq_ligado;
    
    // LEDR[8] = Válvula de enchimento (já conectado na MEF2)
    //assign LEDR[] = ~tem_rolhas;
    
    // LEDR[6] = Iniciar CQ (debug)
    assign LEDR[6] = iniciar_cq;
    
    // LEDR[5] = Descarte (sensor_cq = 0)
    assign LEDR[1] = ~tem_rolhas;
    
    // LEDR[4] = Aprovado (sensor_cq = 1)
    assign LEDR[0] = led_aprovado;
    
    assign LEDR[5] = (estado_mef1 == 2'b00);  // IDLE
    assign LEDR[4] = (estado_mef1 == 2'b01);  // AGUARDANDO_GARRAFA


    // LEDR[3:2] = Estados da MEF1 (debug)
    assign LEDR[3] = (estado_mef1 == 2'b10);  // PROCESSANDO_GARRAFA
    assign LEDR[2] = (estado_mef1 == 2'b11);  // CONTROLE_QUALIDADE


endmodule