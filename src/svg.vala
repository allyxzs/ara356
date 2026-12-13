// svg.vala — grafico.svg gerado à mão pelo código (determinístico).
// K4 com a árvore geradora máxima do ganancioso destacada e o
// resumo do polinômio de Tutte.

namespace Ara356 {

public string grafico_svg () {
    var sb = new StringBuilder ();
    sb.append ("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"760\" height=\"420\" viewBox=\"0 0 760 420\">\n");
    sb.append ("  <rect width=\"760\" height=\"420\" fill=\"#0d1117\"/>\n");
    sb.append ("  <text x=\"380\" y=\"34\" fill=\"#e6edf3\" font-family=\"monospace\" font-size=\"20\" font-weight=\"bold\" text-anchor=\"middle\">Independência, axiomatizada</text>\n");
    sb.append ("  <text x=\"225\" y=\"62\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"14\" text-anchor=\"middle\">K4: árvore geradora máxima (ganancioso)</text>\n");

    // vértices do K4 (losango)
    int[] xs = {225, 90, 360, 225};
    int[] ys = {95, 230, 230, 365};
    int[] u = k4_u ();
    int[] v = k4_v ();
    int[] pesos = k4_pesos ();
    int arvore = matroide_k4 ().ganancioso (pesos);

    // arestas fora da árvore primeiro (cinza tracejado)
    for (int e = 0; e < 6; e++) {
        if ((arvore & (1 << e)) != 0) continue;
        sb.append_printf ("  <line x1=\"%d\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"#30363d\" stroke-width=\"2\" stroke-dasharray=\"6 5\"/>\n",
            xs[u[e]], ys[u[e]], xs[v[e]], ys[v[e]]);
    }
    // arestas da árvore (verde)
    for (int e = 0; e < 6; e++) {
        if ((arvore & (1 << e)) == 0) continue;
        sb.append_printf ("  <line x1=\"%d\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"#3fb950\" stroke-width=\"4\"/>\n",
            xs[u[e]], ys[u[e]], xs[v[e]], ys[v[e]]);
    }
    // pesos nos pontos médios
    for (int e = 0; e < 6; e++) {
        int mx = (xs[u[e]] + xs[v[e]]) / 2;
        int my = (ys[u[e]] + ys[v[e]]) / 2;
        string cor = ((arvore & (1 << e)) != 0) ? "#3fb950" : "#8b949e";
        sb.append_printf ("  <text x=\"%d\" y=\"%d\" fill=\"%s\" font-family=\"monospace\" font-size=\"15\" font-weight=\"bold\" text-anchor=\"middle\">%d</text>\n",
            mx, my - 6, cor, pesos[e]);
    }
    // vértices
    for (int i = 0; i < 4; i++) {
        sb.append_printf ("  <circle cx=\"%d\" cy=\"%d\" r=\"17\" fill=\"#161b22\" stroke=\"#58a6ff\" stroke-width=\"3\"/>\n", xs[i], ys[i]);
        sb.append_printf ("  <text x=\"%d\" y=\"%d\" fill=\"#e6edf3\" font-family=\"monospace\" font-size=\"16\" font-weight=\"bold\" text-anchor=\"middle\">%d</text>\n", xs[i], ys[i] + 6, i);
    }

    // painel direito: Tutte de K4
    var t = tutte (grafo_k4 ());
    sb.append ("  <rect x=\"450\" y=\"80\" width=\"280\" height=\"112\" rx=\"10\" fill=\"#161b22\" stroke=\"#58a6ff\" stroke-width=\"2\"/>\n");
    sb.append ("  <text x=\"466\" y=\"108\" fill=\"#e6edf3\" font-family=\"monospace\" font-size=\"15\" font-weight=\"bold\">Tutte de K4</text>\n");
    sb.append ("  <text x=\"466\" y=\"132\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\">T(x,y) = x^3 + 3x^2 + 2x + 4xy</text>\n");
    sb.append ("  <text x=\"466\" y=\"152\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\">       + 2y + 3y^2 + y^3</text>\n");
    sb.append_printf ("  <text x=\"466\" y=\"176\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\">T(1,1) = %d árvores · T(2,2) = %d</text>\n",
        t.avaliar (1, 1), t.avaliar (2, 2));

    sb.append ("  <rect x=\"450\" y=\"208\" width=\"280\" height=\"86\" rx=\"10\" fill=\"#161b22\" stroke=\"#3fb950\" stroke-width=\"2\"/>\n");
    sb.append ("  <text x=\"466\" y=\"236\" fill=\"#e6edf3\" font-family=\"monospace\" font-size=\"15\" font-weight=\"bold\">Bases de K4</text>\n");
    sb.append_printf ("  <text x=\"466\" y=\"262\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\">%d bases, todas de tamanho %d</text>\n",
        matroide_k4 ().bases ().length, matroide_k4 ().posto_total ());
    sb.append_printf ("  <text x=\"466\" y=\"284\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\">ganancioso: peso %d (ótimo)</text>\n",
        matroide_k4 ().peso_total (arvore, pesos));

    sb.append ("  <rect x=\"450\" y=\"310\" width=\"280\" height=\"64\" rx=\"10\" fill=\"#161b22\" stroke=\"#d29922\" stroke-width=\"2\"/>\n");
    sb.append ("  <text x=\"466\" y=\"338\" fill=\"#e6edf3\" font-family=\"monospace\" font-size=\"15\" font-weight=\"bold\">Fano x não-Fano</text>\n");
    sb.append_printf ("  <text x=\"466\" y=\"362\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\">bases: %d (GF(2)) x %d (GF(3))</text>\n",
        fano ().bases ().length, nao_fano ().bases ().length);

    sb.append ("  <text x=\"380\" y=\"408\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\" text-anchor=\"middle\">ARA 356 — Teoria de Matroides em Vala</text>\n");
    sb.append ("</svg>\n");
    return sb.str;
}

}
