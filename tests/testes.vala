// testes.vala — harness próprio do ARA 356 (sem framework externo).
// Rode com `make test`. Sai com 0 se tudo passar, 1 se algo falhar.

using Ara356;

int total = 0;
int falhas = 0;

void verifica (string descricao, bool condicao) {
    total++;
    if (!condicao) {
        falhas++;
        print ("FALHOU: %s\n", descricao);
    }
}

void igual (string descricao, int obtido, int esperado) {
    verifica ("%s (obtido=%d, esperado=%d)".printf (descricao, obtido, esperado),
        obtido == esperado);
}

int combinacao (int n, int k) {
    if (k < 0 || k > n) return 0;
    int r = 1;
    for (int i = 0; i < k; i++) r = r * (n - i) / (i + 1);
    return r;
}

void bases_mesmo_tamanho (string nome, Matroide m) {
    bool ok = true;
    foreach (int b in m.bases ())
        if (popcount (b) != m.posto_total ()) ok = false;
    verifica (nome + ": bases todas do tamanho do posto", ok);
}

int main () {
    if (Intl.setlocale (LocaleCategory.ALL, "C.UTF-8") == null)
        Intl.setlocale (LocaleCategory.ALL, "C.utf8");
    // uniforme U_{2,4}
    var u24 = uniforme (2, 4);
    igual ("U24 posto", u24.posto_total (), 2);
    igual ("U24 bases = C(4,2)", u24.bases ().length, 6);
    igual ("U24 circuitos = C(4,3)", u24.circuitos ().length, 4);
    // flats: vazio, 4 singletons, E
    igual ("U24 flats", u24.flats ().length, 6);
    igual ("U24 hiperplanos", u24.hiperplanos ().length, 4);
    igual ("U24 fecho {0}", u24.fecho (1), 1);
    igual ("U24 fecho {0,1} = E", u24.fecho (3), 15);
    verifica ("U24 hereditariedade", u24.axioma_hereditariedade ());
    verifica ("U24 aumento", u24.axioma_aumento ());
    bases_mesmo_tamanho ("U24", u24);
    // ganancioso no uniforme pega os k maiores
    int[] pesos_u = {3, 9, 1, 7};
    igual ("U24 ganancioso peso", u24.peso_total (u24.ganancioso (pesos_u), pesos_u), 16);
    igual ("U24 ótimo", u24.otimo_forca_bruta (pesos_u), 16);

    // uniforme U_{3,5} e casos extremos
    var u35 = uniforme (3, 5);
    igual ("U35 bases = C(5,3)", u35.bases ().length, combinacao (5, 3));
    igual ("U35 circuitos = C(5,4)", u35.circuitos ().length, 5);
    igual ("U05 posto 0, 1 base", uniforme (0, 5).bases ().length, 1);
    igual ("U55 posto 5", uniforme (5, 5).posto_total (), 5);
    igual ("U55 sem circuitos", uniforme (5, 5).circuitos ().length, 0);

    // gráfico de K4
    var k4 = matroide_k4 ();
    igual ("K4 posto", k4.posto_total (), 3);
    igual ("K4 bases = 16 árvores", k4.bases ().length, 16);
    // circuitos: 4 triângulos + 3 quadrados (ciclos de 4 arestas)
    igual ("K4 circuitos", k4.circuitos ().length, 7);
    verifica ("K4 hereditariedade", k4.axioma_hereditariedade ());
    verifica ("K4 aumento", k4.axioma_aumento ());
    bases_mesmo_tamanho ("K4", k4);
    int[] pesos = k4_pesos ();
    int arvore = k4.ganancioso (pesos);
    igual ("K4 ganancioso peso", k4.peso_total (arvore, pesos), 14);
    igual ("K4 ótimo força bruta", k4.otimo_forca_bruta (pesos), 14);
    verifica ("K4 ganancioso é base", k4.independente (arvore)
        && popcount (arvore) == 3);
    // fecho de uma aresta é ela mesma; de um caminho de 2 arestas
    // que forma triângulo com outra, o fecho inclui a terceira
    igual ("K4 fecho {0}", k4.fecho (1), 1);
    // arestas 0=(0,1), 1=(0,2): fecho inclui 3=(1,2)
    igual ("K4 fecho {0,1} inclui 3", k4.fecho (3), 3 | (1 << 3));

    // gráfico de C5
    var c5 = matroide_c5 ();
    igual ("C5 posto", c5.posto_total (), 4);
    igual ("C5 bases = 5", c5.bases ().length, 5);
    igual ("C5 circuitos = 1 (o ciclo)", c5.circuitos ().length, 1);
    verifica ("C5 aumento", c5.axioma_aumento ());

    // dualidade
    var k4d = k4.dual ();
    igual ("dual K4 posto = 6-3", k4d.posto_total (), 3);
    igual ("dual K4 bases = 16", k4d.bases ().length, 16);
    verifica ("dual K4 aumento", k4d.axioma_aumento ());
    // bases do dual são complementos das bases
    bool complementos = true;
    foreach (int b in k4.bases ())
        if (!k4d.independente (63 & ~b)) complementos = false;
    verifica ("dual K4: complementos são bases", complementos);
    // fórmula do posto dual em todos os subconjuntos
    bool formula = true;
    for (int a = 0; a < 64; a++) {
        int esperado = popcount (a) + k4.posto (63 & ~a) - k4.posto_total ();
        if (k4d.posto (a) != esperado) formula = false;
    }
    verifica ("dual K4: r*(A) = |A| + r(E\\A) - r(E)", formula);
    igual ("dual U24 posto", u24.dual ().posto_total (), 2);
    igual ("dual U24 bases", u24.dual ().bases ().length, 6);
    igual ("dual do dual = original (bases)",
        k4d.dual ().bases ().length, k4.bases ().length);

    // Fano x não-Fano
    var f = fano ();
    var nf = nao_fano ();
    igual ("Fano posto", f.posto_total (), 3);
    igual ("Fano bases = 35-7", f.bases ().length, 28);
    igual ("não-Fano posto", nf.posto_total (), 3);
    igual ("não-Fano bases = 35-6", nf.bases ().length, 29);
    verifica ("Fano aumento", f.axioma_aumento ());
    verifica ("não-Fano aumento", nf.axioma_aumento ());
    bases_mesmo_tamanho ("Fano", f);
    // {3,4,5} = colunas 110,101,011: circuito em GF(2), base em GF(3)
    verifica ("{3,4,5} dependente em GF(2)", !f.independente (0x38));
    verifica ("{3,4,5} independente em GF(3)", nf.independente (0x38));
    // as 7 retas de Fano são circuitos de tamanho 3
    int retas = 0;
    foreach (int c in f.circuitos ())
        if (popcount (c) == 3) retas++;
    igual ("Fano: 7 circuitos de tamanho 3 (retas)", retas, 7);
    int retas_nf = 0;
    foreach (int c in nf.circuitos ())
        if (popcount (c) == 3) retas_nf++;
    igual ("não-Fano: 6 circuitos de tamanho 3", retas_nf, 6);

    // partição e interseção (emparelhamento)
    var pe = particao_esquerda ();
    igual ("partição esquerda posto", pe.posto_total (), 3);
    verifica ("partição aumento", pe.axioma_aumento ());
    int emp = intersecao_maxima (pe, particao_direita ());
    igual ("emparelhamento máximo tamanho", popcount (emp), 3);
    verifica ("emparelhamento válido nos dois",
        pe.independente (emp) && particao_direita ().independente (emp));

    // Tutte
    var tk4 = tutte (grafo_k4 ());
    verifica ("T_K4 texto",
        tk4.texto () == "x^3 + 3x^2 + 2x + 4xy + 2y + 3y^2 + y^3");
    igual ("T_K4(1,1) = 16", tk4.avaliar (1, 1), 16);
    igual ("T_K4(2,2) = 64", tk4.avaliar (2, 2), 64);
    igual ("T_K4(2,1)", tk4.avaliar (2, 1), 38);
    igual ("T_K4(1,2) = T_K4(2,1) (dual planar)", tk4.avaliar (1, 2), 38);
    var tc5 = tutte (grafo_c5 ());
    verifica ("T_C5 texto", tc5.texto () == "x^4 + x^3 + x^2 + x + y");
    igual ("T_C5(1,1) = 5", tc5.avaliar (1, 1), 5);
    igual ("T_C5(2,2) = 32", tc5.avaliar (2, 2), 32);
    var tarv = tutte (grafo_arvore ());
    verifica ("T_árvore = x^3", tarv.texto () == "x^3");
    igual ("T_árvore(1,1) = 1", tarv.avaliar (1, 1), 1);
    // um laço contribui y; uma ponte contribui x
    var tlaco = tutte (new Grafo (1, {0}, {0}));
    verifica ("T_laço = y", tlaco.texto () == "y");
    var tponte = tutte (new Grafo (2, {0}, {1}));
    verifica ("T_ponte = x", tponte.texto () == "x");

    // grafico e demo determinísticos
    string g1 = grafico_svg ();
    verifica ("grafico começa com <svg", g1.has_prefix ("<svg"));
    verifica ("grafico termina com </svg> e quebra de linha",
        g1.has_suffix ("</svg>\n"));
    verifica ("grafico determinístico", g1 == grafico_svg ());
    string commitado = "";
    try {
        FileUtils.get_contents ("assets/grafico.svg", out commitado);
    } catch (Error e) {
        commitado = "";
    }
    verifica ("assets/grafico.svg é byte a byte o gerador", commitado == g1);
    string d = demo_texto ();
    verifica ("demo menciona ARA 356", d.contains ("ARA 356"));
    verifica ("demo menciona Fano", d.contains ("Fano"));
    verifica ("demo determinístico", d == demo_texto ());

    print ("%d/%d testes passaram\n", total - falhas, total);
    if (falhas > 0) {
        print ("%d falha(s)!\n", falhas);
        return 1;
    }
    return 0;
}
