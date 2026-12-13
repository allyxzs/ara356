// tutte.vala — polinômio de Tutte por deleção-contração (ARA 356).
// T_G(x,y): ponte contribui x, laço contribui y, aresta comum
// T(G) = T(G\e) + T(G/e). Coeficientes inteiros exatos.

namespace Ara356 {

// Polinômio em duas variáveis: coef[i,j] = coeficiente de x^i y^j.
public class PolinomioTutte {
    public int[,] coef;
    public int grau;

    public PolinomioTutte (int grau) {
        this.grau = grau;
        coef = new int[grau + 1, grau + 1];
    }

    public int avaliar (int x, int y) {
        int s = 0;
        for (int i = 0; i <= grau; i++) {
            int px = 1;
            for (int t = 0; t < i; t++) px *= x;
            for (int j = 0; j <= grau; j++) {
                if (coef[i, j] == 0) continue;
                int py = 1;
                for (int t = 0; t < j; t++) py *= y;
                s += coef[i, j] * px * py;
            }
        }
        return s;
    }

    // Texto determinístico: termos em ordem decrescente de grau em x,
    // depois em y. Ex.: "x^3 + 3x^2 + 2x + 4xy + 2y + 3y^2 + y^3".
    public string texto () {
        var sb = new StringBuilder ();
        bool primeiro = true;
        for (int i = grau; i >= 0; i--) {
            for (int j = 0; j <= grau; j++) {
                int c = coef[i, j];
                if (c == 0) continue;
                if (!primeiro) sb.append (" + ");
                primeiro = false;
                if (i == 0 && j == 0) {
                    sb.append_printf ("%d", c);
                    continue;
                }
                if (c != 1) sb.append_printf ("%d", c);
                if (i == 1) sb.append ("x");
                else if (i > 1) sb.append_printf ("x^%d", i);
                if (j == 1) sb.append ("y");
                else if (j > 1) sb.append_printf ("y^%d", j);
            }
        }
        if (primeiro) return "0";
        return sb.str;
    }
}

// Grafo (multi) com vértices 0..nvertices-1 e arestas (u[i], v[i]).
public class Grafo {
    public int nvertices;
    public int[] u;
    public int[] v;

    public Grafo (int nvertices, int[] u, int[] v) {
        this.nvertices = nvertices;
        this.u = u;
        this.v = v;
    }

    public int narestas () { return u.length; }

    public Grafo sem_aresta (int e) {
        int[] nu = {}, nv = {};
        for (int i = 0; i < u.length; i++) {
            if (i == e) continue;
            nu += u[i]; nv += v[i];
        }
        return new Grafo (nvertices, nu, nv);
    }

    // Contrai a aresta e: funde v[e] em u[e] e renumera.
    public Grafo contrai (int e) {
        int a = u[e], b = v[e];
        int[] mapa = new int[nvertices];
        int prox = 0;
        for (int i = 0; i < nvertices; i++) {
            if (i == b) mapa[i] = -1;
            else mapa[i] = prox++;
        }
        mapa[b] = mapa[a];
        int[] nu = {}, nv = {};
        for (int i = 0; i < u.length; i++) {
            if (i == e) continue;
            nu += mapa[u[i]]; nv += mapa[v[i]];
        }
        return new Grafo (nvertices - 1, nu, nv);
    }

    // A aresta e é ponte? (u e v desconectam sem ela; laço nunca é.)
    public bool eh_ponte (int e) {
        if (u[e] == v[e]) return false;
        bool[] visto = new bool[nvertices];
        int[] pilha = {u[e]};
        visto[u[e]] = true;
        while (pilha.length > 0) {
            int atual = pilha[pilha.length - 1];
            pilha.resize (pilha.length - 1);
            for (int i = 0; i < u.length; i++) {
                if (i == e) continue;
                int viz = -1;
                if (u[i] == atual) viz = v[i];
                else if (v[i] == atual) viz = u[i];
                if (viz >= 0 && !visto[viz]) {
                    visto[viz] = true;
                    pilha += viz;
                }
            }
        }
        return !visto[v[e]];
    }
}

public PolinomioTutte tutte (Grafo g) {
    int grau = g.narestas ();
    var resultado = new PolinomioTutte (grau);
    if (g.narestas () == 0) {
        resultado.coef[0, 0] = 1;
        return resultado;
    }
    int e = 0;
    if (g.u[e] == g.v[e]) {
        // laço: T = y * T(G\e)
        var sub = tutte (g.sem_aresta (e));
        for (int i = 0; i <= sub.grau; i++)
            for (int j = 0; j <= sub.grau; j++)
                resultado.coef[i, j + 1] += sub.coef[i, j];
        return resultado;
    }
    if (g.eh_ponte (e)) {
        // ponte: T = x * T(G/e)
        var sub = tutte (g.contrai (e));
        for (int i = 0; i <= sub.grau; i++)
            for (int j = 0; j <= sub.grau; j++)
                resultado.coef[i + 1, j] += sub.coef[i, j];
        return resultado;
    }
    var delecao = tutte (g.sem_aresta (e));
    var contracao = tutte (g.contrai (e));
    for (int i = 0; i <= delecao.grau; i++)
        for (int j = 0; j <= delecao.grau; j++)
            resultado.coef[i, j] += delecao.coef[i, j];
    for (int i = 0; i <= contracao.grau; i++)
        for (int j = 0; j <= contracao.grau; j++)
            resultado.coef[i, j] += contracao.coef[i, j];
    return resultado;
}

public Grafo grafo_k4 () { return new Grafo (4, k4_u (), k4_v ()); }
public Grafo grafo_c5 () {
    return new Grafo (5, {0, 1, 2, 3, 4}, {1, 2, 3, 4, 0});
}
public Grafo grafo_arvore () {
    return new Grafo (4, {0, 1, 2}, {1, 2, 3});
}

}
