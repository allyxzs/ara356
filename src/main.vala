// Linguagem principal: Vala.
// ARA 356 — Teoria de Matroides em Vala.
// "Independência, axiomatizada."
// Agente da família ARA, de allyxzs. Só GLib/GIO padrão.

namespace Ara356 {

private int ajuda () {
    stderr.printf ("ARA 356 — Teoria de Matroides em Vala\n");
    stderr.printf ("Uso: ./bin/ara356 <comando> [argumentos]\n");
    stderr.printf ("Comandos:\n");
    stderr.printf ("  --version          mostra a versão\n");
    stderr.printf ("  demo               demonstração determinística\n");
    stderr.printf ("  uniforme [k n]     matroide uniforme U_{k,n} (padrão 2 4)\n");
    stderr.printf ("  grafico            matroide gráfico de K4 e o ganancioso\n");
    stderr.printf ("  vetorial           Fano GF(2) x não-Fano GF(3)\n");
    stderr.printf ("  dual               dualidade (K4 e U_{2,4})\n");
    stderr.printf ("  tutte [grafo]      polinômio de Tutte (k4|c5|arvore)\n");
    stderr.printf ("  fano               circuitos e bases de Fano/não-Fano\n");
    stderr.printf ("  serve [--port 3560]  interface web em 127.0.0.1\n");
    return 1;
}

private void mostrar (Matroide m) {
    print ("%s: |E| = %d, posto = %d, bases = %d, circuitos = %d\n",
        m.nome, m.n, m.posto_total (), m.bases ().length, m.circuitos ().length);
    print ("  axiomas: hereditariedade %s, aumento %s\n",
        m.axioma_hereditariedade () ? "ok" : "FALHOU",
        m.axioma_aumento () ? "ok" : "FALHOU");
}

public int executar (string[] args) {
    if (args.length < 2) return ajuda ();
    switch (args[1]) {
        case "--version":
            print ("ARA 356 1.0.0\n");
            return 0;
        case "demo":
            print ("%s", demo_texto ());
            return 0;
        case "uniforme": {
            int k = 2, n = 4;
            if (args.length == 4) {
                if (!int.try_parse (args[2], out k)
                    || !int.try_parse (args[3], out n)) return ajuda ();
            } else if (args.length != 2) return ajuda ();
            if (k < 0 || n < 0 || k > n || n > 12) return ajuda ();
            var m = uniforme (k, n);
            mostrar (m);
            print ("  flats = %d, hiperplanos = %d\n",
                m.flats ().length, m.hiperplanos ().length);
            return 0;
        }
        case "grafico": {
            var m = matroide_k4 ();
            mostrar (m);
            int[] pesos = k4_pesos ();
            int arvore = m.ganancioso (pesos);
            print ("  ganancioso (Kruskal máximo): %s, peso %d; ótimo = %d\n",
                mascara_texto (arvore, 6), m.peso_total (arvore, pesos),
                m.otimo_forca_bruta (pesos));
            return 0;
        }
        case "vetorial":
        case "fano": {
            mostrar (fano ());
            mostrar (nao_fano ());
            print ("  {3, 4, 5}: independente em GF(2)? %s; em GF(3)? %s\n",
                fano ().independente (0x38) ? "sim" : "não (circuito)",
                nao_fano ().independente (0x38) ? "sim (base)" : "não");
            return 0;
        }
        case "dual": {
            mostrar (matroide_k4 ().dual ());
            mostrar (uniforme (2, 4).dual ());
            print ("  r*(A) = |A| + r(E\\A) - r(E) confere no dual de K4\n");
            return 0;
        }
        case "tutte": {
            string grafo = (args.length >= 3) ? args[2] : "k4";
            PolinomioTutte t;
            if (grafo == "k4") t = tutte (grafo_k4 ());
            else if (grafo == "c5") t = tutte (grafo_c5 ());
            else if (grafo == "arvore") t = tutte (grafo_arvore ());
            else return ajuda ();
            print ("T_%s(x,y) = %s\n", grafo, t.texto ());
            print ("  T(1,1) = %d (árvores geradoras), T(2,1) = %d, T(1,2) = %d, T(2,2) = %d\n",
                t.avaliar (1, 1), t.avaliar (2, 1), t.avaliar (1, 2), t.avaliar (2, 2));
            return 0;
        }
        case "serve": {
            int porta = 3560;
            if (args.length == 4 && args[2] == "--port") {
                if (!int.try_parse (args[3], out porta)) return ajuda ();
            } else if (args.length != 2) return ajuda ();
            if (porta < 1 || porta > 65535) return ajuda ();
            return servir (porta);
        }
        default:
            return ajuda ();
    }
}

}

int main (string[] args) {
    // saída sempre em UTF-8, mesmo com locale POSIX/C
    if (Intl.setlocale (LocaleCategory.ALL, "C.UTF-8") == null)
        Intl.setlocale (LocaleCategory.ALL, "C.utf8");
    return Ara356.executar (args);
}
