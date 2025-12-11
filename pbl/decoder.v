module decoder(
    input [3:0] S,         
    output [6:0] segments    
);

    // Mapeamento das entradas
    wire a = S[3];
    wire b = S[2];
    wire c = S[1];
    wire d = S[0];

    // Fios internos para as entradas negadas
    wire nota, notb, notc, notd;

    // Inversores (Portas NOT)
    not (nota, a);
    not (notb, b);
    not (notc, c);
    not (notd, d);

    // Segmento A
    wire A_term1, A_term2;
    // Segmento B
    wire B_term1, B_term2;
    // Segmento C
    wire C_term1;
    // Segmento D
    wire D_term1, D_term2, D_term3;
    // Segmento E
    wire E_term1, E_term2, E_term3;
    // Segmento F
    wire F_term1, F_term2, F_term3;
    // Segmento G
    wire G_term1, G_term2;

    //A = (~a & ~b & ~c & d) | (~a & b & ~c & ~d)
    and (A_term1, nota, notb, notc, d);
    and (A_term2, nota, b, notc, notd);
    or (segments[0], A_term1, A_term2); // segments[0] = A

    //B = (~a & b & ~c & d) | (~a & b & c & ~d)
    and (B_term1, nota, b, notc, d);
    and (B_term2, nota, b, c, notd);
    or (segments[1], B_term1, B_term2); // segments[1] = B

    //C = (~a & ~b & c & ~d)
    and (C_term1, nota, notb, c, notd);
    and (segments[2], nota, notb, c, notd);

    //D = (~b & ~c & d) | (~a & b & ~c & ~d) | (~a & b & c & d)
    and (D_term1, notb, notc, d);
    and (D_term2, nota, b, notc, notd);
    and (D_term3, nota, b, c, d);
    or (segments[3], D_term1, D_term2, D_term3); // segments[3] = D

    // E = (~a & d) | (~a & b & ~c) | (~b & ~c & d)
    and (E_term1, nota, d);
    and (E_term2, nota, b, notc);
    and (E_term3, notb, notc, d);
    or (segments[4], E_term1, E_term2, E_term3); // segments[4] = E

    // F = (~a & ~b & d) | (~a & ~b & c) | (~a & c & d)
    and (F_term1, nota, notb, d);
    and (F_term2, nota, notb, c);
    and (F_term3, nota, c, d);
    or (segments[5], F_term1, F_term2, F_term3); // segments[5] = F

    // G = (~a & ~b & ~c) | (~a & b & c & d)
    and (G_term1, nota, notb, notc);
    and (G_term2, nota, b, c, d);
    or (segments[6], G_term1, G_term2); // segments[6] = G

endmodule