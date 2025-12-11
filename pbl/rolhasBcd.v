module rolhasBcd(
    input [4:0] B,
    output [6:0] segments_unidade,
    output [6:0] segments_dezena
);

	 // Mapeamento das entradas
    wire a = B[4];
    wire b = B[3];
    wire c = B[2];
    wire d = B[1];
    wire e = B[0];

    wire U0, U1, U2, U3;
    wire D0, D1;

    //Not
    wire na, nb, nc, nd;
    not (na, a);
    not (nb, b);
    not (nc, c);
    not (nd, d);


    //UNIDADES
    assign U0 = e;

    //assign U1 = (~a & ~b & d) | (~a & b & c & ~d) | (a & ~b & ~c & ~d) | (~b & c & d) | (a & b & ~c & d);
    wire t11, t12, t13, t14, t15;
    and (t11, na, nb, d);
    and (t12, na, b, c, nd);
    and (t13, a, nb, nc, nd);
    and (t14, nb, c, d);
    and (t15, a, b, nc, d);
    or  (U1, t11, t12, t13, t14, t15);

    //assign U2 = (~a & ~b & c) | (~a & c & d) | (a & ~c & ~d) | (a & b & ~c);
    wire t21, t22, t23, t24;
    and (t21, na, nb, c);
    and (t22, na, c, d);
    and (t23, a, nc, nd);
    and (t24, a, b, nc);
    or  (U2, t21, t22, t23, t24);
	 
	 //assign U3 = (~a & b & ~c & ~d) | (a & ~b & ~c & d) | (a & b & c & ~d);	 
    wire t31, t32, t33;
    and (t31, na, b, nc, nd);
    and (t32, a, nb, nc, d);
    and (t33, a, b, c, nd);
    or  (U3, t31, t32, t33);
	 
	 //bcd unidade 
    wire [3:0] bcd_unidade = {U3, U2, U1, U0};

    // DECODER — UNIDADE
    decoder dec_uni (
        .S(bcd_unidade),
        .segments(segments_unidade)
    );
 
    //DEZENAS 
	
	 //assign D0 = (~a & b & d) | (~a & b & c) | (a & ~b & ~c) | (b & c & d);

    wire t41, t42, t43;
    and (t41, na, b, d);
    and (t42, na, b, c);
    and (t43, a, nb, nc);
    and (t44, b, c, d);
    or  (D0, t41, t42, t43, t44);

    //	assign D1 = (a & c) | (a & b);
    wire t51, t52;
    and (t51, a, c);
    and (t52, a, b);
    or  (D1, t51, t52);

    // BCD das dezenas (0–3)
    wire [3:0] bcd_dezena = {2'b00, D1, D0};

    // DECODER DEZENA
    decoder dec_dz (
        .S(bcd_dezena),
        .segments(segments_dezena)
    );

endmodule
