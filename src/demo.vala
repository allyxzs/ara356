// demo.vala — demonstração determinística do ARA 356.

namespace Ara356 {

public string demo_texto () {
    var sb = new StringBuilder ();
    sb.append ("ARA 356 — Teoria de Matroides em Vala\n");
    sb.append ("\"Independência, axiomatizada.\"\n");
    sb.append ("\n");

    var u24 = uniforme (2, 4);
    sb.append ("== Uniforme U_{2,4} ==\n");
    sb.append_printf ("  posto = %d, bases = %d (todas de tamanho %d)\n",
        u24.posto_total (), u24.bases ().length, u24.posto_total ());
    sb.append_printf ("  circuitos = %d (os trios), flats = %d, hiperplanos = %d\n",
        u24.circuitos ().length, u24.flats ().length, u24.hiperplanos ().length);
    sb.append_printf ("  axiomas (hereditariedade + aumento): %s\n",
        (u24.axioma_hereditariedade () && u24.axioma_aumento ()) ? "ok" : "FALHOU");
    sb.append_printf ("  fecho de {0} = %s; fecho de {0, 1} = %s\n",
        mascara_texto (u24.fecho (1), 4), mascara_texto (u24.fecho (3), 4));
    sb.append ("\n");

    var k4 = matroide_k4 ();
    int[] pesos = k4_pesos ();
    int arvore = k4.ganancioso (pesos);
    sb.append ("== Gráfico de K4 (independentes = florestas) ==\n");
    sb.append_printf ("  posto = %d, bases = %d (árvores geradoras), circuitos = %d\n",
        k4.posto_total (), k4.bases ().length, k4.circuitos ().length);
    sb.append_printf ("  pesos {5, 1, 4, 2, 6, 3}: ganancioso escolhe %s, peso %d\n",
        mascara_texto (arvore, 6), k4.peso_total (arvore, pesos));
    sb.append_printf ("  ótimo por força bruta = %d (ganancioso é ótimo num matroide)\n",
        k4.otimo_forca_bruta (pesos));
    sb.append ("\n");

    var dual = k4.dual ();
    sb.append ("== Dualidade ==\n");
    sb.append_printf ("  dual de K4: posto = %d, bases = %d (complementos das árvores)\n",
        dual.posto_total (), dual.bases ().length);
    sb.append_printf ("  dual de U_{2,4} é U_{2,4}: bases = %d, posto = %d\n",
        u24.dual ().bases ().length, u24.dual ().posto_total ());
    sb.append ("\n");

    var tk4 = tutte (grafo_k4 ());
    var tc5 = tutte (grafo_c5 ());
    sb.append ("== Polinômio de Tutte (deleção-contração) ==\n");
    sb.append_printf ("  T_K4(x,y) = %s\n", tk4.texto ());
    sb.append_printf ("  T_K4(1,1) = %d árvores geradoras; T_K4(2,2) = %d = 2^6\n",
        tk4.avaliar (1, 1), tk4.avaliar (2, 2));
    sb.append_printf ("  T_C5(x,y) = %s; T_C5(1,1) = %d\n",
        tc5.texto (), tc5.avaliar (1, 1));
    sb.append_printf ("  T_árvore(x,y) = %s (3 pontes)\n",
        tutte (grafo_arvore ()).texto ());
    sb.append ("\n");

    var f = fano ();
    var nf = nao_fano ();
    sb.append ("== Fano x não-Fano (mesma matriz 0-1) ==\n");
    sb.append_printf ("  Fano sobre GF(2): posto = %d, bases = %d, circuitos = %d\n",
        f.posto_total (), f.bases ().length, f.circuitos ().length);
    sb.append_printf ("  não-Fano sobre GF(3): posto = %d, bases = %d, circuitos = %d\n",
        nf.posto_total (), nf.bases ().length, nf.circuitos ().length);
    sb.append ("  a reta {3, 4, 5} é circuito em GF(2) e base em GF(3)\n");
    sb.append ("\n");

    int emp = intersecao_maxima (particao_esquerda (), particao_direita ());
    sb.append ("== Interseção de partições (emparelhamento) ==\n");
    sb.append_printf ("  emparelhamento máximo = %s, tamanho %d\n",
        mascara_texto (emp, 6), popcount (emp));
    return sb.str;
}

}
