module level_to_pulse_mealy (
    input  wire clk,
    input  wire reset,
    input  wire entrada, // botão
    output wire pulso    // saída: pulso
);

	assign d = entrada; 
	assign pulso = entrada && ~q1;
	DFF_simples (
		 q1, d,  clk
	);
endmodule