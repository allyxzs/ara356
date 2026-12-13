// matroide.vala — núcleo do ARA 356 (teoria de matroides).
// Conjuntos são máscaras de bits (int); tudo é combinatória exata.

namespace Ara356 {

public int popcount (int mascara) {
    int c = 0;
    int m = mascara;
    while (m != 0) { c += m & 1; m >>= 1; }
    return c;
}

// Lista de índices presentes na máscara, em ordem crescente.
public int[] elementos (int mascara, int n) {
    int[] r = {};
    for (int i = 0; i < n; i++)
        if ((mascara & (1 << i)) != 0) r += i;
    return r;
}

public string mascara_texto (int mascara, int n) {
    var sb = new StringBuilder ("{");
    bool primeiro = true;
    for (int i = 0; i < n; i++) {
        if ((mascara & (1 << i)) != 0) {
            if (!primeiro) sb.append (", ");
            sb.append_printf ("%d", i);
            primeiro = false;
        }
    }
    sb.append ("}");
    return sb.str;
}

public class Matroide {
    public string nome;
    public int n;               // |E|, conjunto base = {0, ..., n-1}
    // dados do oráculo, conforme o tipo (sem closures sobre arrays)
    public string tipo = "";
    public int k;               // uniforme
    public int nvertices;       // gráfico
    public int[] u;
    public int[] v;
    public int p;               // vetorial GF(p)
    public int dim;
    public int[] colunas;
    public int[] grupo;         // partição
    public int[] limites;
    public Matroide? origem;      // dual

    public Matroide (string nome, int n) {
        this.nome = nome;
        this.n = n;
        this.u = {};
        this.v = {};
        this.colunas = {};
        this.grupo = {};
        this.limites = {};
    }

    public bool independente (int mascara) {
        switch (tipo) {
            case "uniforme":
                return popcount (mascara) <= k;
            case "grafico": {
                int[] pai = new int[nvertices];
                for (int i = 0; i < nvertices; i++) pai[i] = i;
                for (int e = 0; e < n; e++) {
                    if ((mascara & (1 << e)) == 0) continue;
                    int a = u[e], b = v[e];
                    while (pai[a] != a) a = pai[a];
                    while (pai[b] != b) b = pai[b];
                    if (a == b) return false;
                    pai[a] = b;
                }
                return true;
            }
            case "vetorial": {
                int[] idx = elementos (mascara, n);
                int kk = idx.length;
                if (kk == 0) return true;
                if (kk > dim) return false;
                int[,] a = new int[dim, kk];
                for (int j = 0; j < kk; j++)
                    for (int i = 0; i < dim; i++)
                        a[i, j] = ((colunas[idx[j] * dim + i] % p) + p) % p;
                int posto = 0;
                for (int col = 0; col < kk && posto < dim; col++) {
                    int piv = -1;
                    for (int lin = posto; lin < dim; lin++)
                        if (a[lin, col] % p != 0) { piv = lin; break; }
                    if (piv < 0) continue;
                    for (int j = 0; j < kk; j++) {
                        int tmp = a[posto, j]; a[posto, j] = a[piv, j]; a[piv, j] = tmp;
                    }
                    int inv = 1;
                    for (int t = 1; t < p; t++)
                        if ((a[posto, col] * t) % p == 1) { inv = t; break; }
                    for (int lin = 0; lin < dim; lin++) {
                        if (lin == posto || a[lin, col] == 0) continue;
                        int fator = (a[lin, col] * inv) % p;
                        for (int j = col; j < kk; j++)
                            a[lin, j] = ((a[lin, j] - fator * a[posto, j]) % p + p) % p;
                    }
                    posto++;
                }
                return posto == kk;
            }
            case "particao": {
                int[] conta = new int[limites.length];
                for (int i = 0; i < n; i++) {
                    if ((mascara & (1 << i)) != 0) {
                        conta[grupo[i]]++;
                        if (conta[grupo[i]] > limites[grupo[i]]) return false;
                    }
                }
                return true;
            }
            case "dual": {
                int complemento = ((1 << n) - 1) & ~mascara;
                return origem.posto (complemento) == origem.posto_total ();
            }
            default:
                return false;
        }
    }

    // Posto r(A): tamanho do maior subconjunto independente de A.
    public int posto (int mascara) {
        int melhor = 0;
        int total = 1 << n;
        for (int sub = 0; sub < total; sub++) {
            if ((sub & ~mascara) != 0) continue;
            int t = popcount (sub);
            if (t > melhor && independente (sub)) melhor = t;
        }
        return melhor;
    }

    public int posto_total () { return posto ((1 << n) - 1); }

    // Bases: independentes maximais (todas do mesmo tamanho = posto).
    public int[] bases () {
        int[] r = {};
        int total = 1 << n;
        int p = posto_total ();
        for (int m = 0; m < total; m++)
            if (popcount (m) == p && independente (m)) r += m;
        return r;
    }

    // Circuitos: dependentes minimais.
    public int[] circuitos () {
        int[] r = {};
        int total = 1 << n;
        for (int m = 1; m < total; m++) {
            if (independente (m)) continue;
            bool minimal = true;
            for (int i = 0; i < n; i++) {
                if ((m & (1 << i)) != 0 && !independente (m & ~(1 << i))) {
                    minimal = false;
                    break;
                }
            }
            if (minimal) r += m;
        }
        return r;
    }

    // Fecho cl(A) = { e : r(A + e) = r(A) }.
    public int fecho (int mascara) {
        int p = posto (mascara);
        int r = mascara;
        for (int i = 0; i < n; i++)
            if (posto (mascara | (1 << i)) == p) r |= (1 << i);
        return r;
    }

    // Flats: conjuntos fechados (cl(F) = F).
    public int[] flats () {
        int[] r = {};
        int total = 1 << n;
        for (int m = 0; m < total; m++)
            if (fecho (m) == m) r += m;
        return r;
    }

    // Hiperplanos: flats de posto r(E) - 1.
    public int[] hiperplanos () {
        int[] r = {};
        int p = posto_total ();
        foreach (int f in flats ())
            if (posto (f) == p - 1) r += f;
        return r;
    }

    // Axiomas por força bruta: hereditariedade e aumento.
    public bool axioma_hereditariedade () {
        int total = 1 << n;
        for (int m = 0; m < total; m++) {
            if (!independente (m)) continue;
            for (int sub = 0; sub < total; sub++)
                if ((sub & ~m) == 0 && !independente (sub)) return false;
        }
        return true;
    }

    public bool axioma_aumento () {
        int total = 1 << n;
        for (int a = 0; a < total; a++) {
            if (!independente (a)) continue;
            for (int b = 0; b < total; b++) {
                if (!independente (b)) continue;
                if (popcount (a) >= popcount (b)) continue;
                bool ok = false;
                for (int i = 0; i < n; i++) {
                    if ((b & (1 << i)) != 0 && (a & (1 << i)) == 0
                        && independente (a | (1 << i))) { ok = true; break; }
                }
                if (!ok) return false;
            }
        }
        return true;
    }

    // Ganancioso: ordena por peso decrescente e aceita se mantiver
    // independência. Num matroide, devolve base de peso máximo.
    public int ganancioso (int[] pesos) {
        int[] ordem = {};
        for (int i = 0; i < n; i++) ordem += i;
        // ordenação por inserção (n pequeno), desempate pelo índice
        for (int i = 1; i < ordem.length; i++) {
            int chave = ordem[i];
            int j = i - 1;
            while (j >= 0 && (pesos[ordem[j]] < pesos[chave]
                   || (pesos[ordem[j]] == pesos[chave] && ordem[j] > chave))) {
                ordem[j + 1] = ordem[j];
                j--;
            }
            ordem[j + 1] = chave;
        }
        int escolhido = 0;
        foreach (int i in ordem)
            if (independente (escolhido | (1 << i))) escolhido |= (1 << i);
        return escolhido;
    }

    public int peso_total (int mascara, int[] pesos) {
        int s = 0;
        for (int i = 0; i < n; i++)
            if ((mascara & (1 << i)) != 0) s += pesos[i];
        return s;
    }

    // Ótimo por força bruta (para conferir o ganancioso).
    public int otimo_forca_bruta (int[] pesos) {
        int melhor = int.MIN;
        foreach (int b in bases ()) {
            int p = peso_total (b, pesos);
            if (p > melhor) melhor = p;
        }
        return melhor;
    }

    // Dual M*: I independente sse E\I contém uma base de M.
    public Matroide dual () {
        var d = new Matroide (nome + "*", n);
        d.tipo = "dual";
        d.origem = this;
        return d;
    }
}

// ---------- construtores ----------

// Uniforme U_{k,n}: independentes = conjuntos com até k elementos.
public Matroide uniforme (int k, int n) {
    var m = new Matroide ("U_{%d,%d}".printf (k, n), n);
    m.tipo = "uniforme";
    m.k = k;
    return m;
}

// Gráfico: independentes = florestas (sem ciclos) do grafo.
// Arestas dadas por pares (u[i], v[i]).
public Matroide grafico (string nome, int nvertices, int[] u, int[] v) {
    var m = new Matroide (nome, u.length);
    m.tipo = "grafico";
    m.nvertices = nvertices;
    m.u = u;
    m.v = v;
    return m;
}

// Vetorial sobre GF(p): colunas de uma matriz (coluna j = vetor de
// dimensão dim, achatado em colunas[j*dim + i]). Independente sse as
// colunas são linearmente independentes sobre GF(p).
public Matroide vetorial (string nome, int p, int dim, int[] colunas) {
    var m = new Matroide (nome, colunas.length / dim);
    m.tipo = "vetorial";
    m.p = p;
    m.dim = dim;
    m.colunas = colunas;
    return m;
}

// Partição: grupos disjuntos com limites; independente sse nenhum
// grupo estoura o seu limite. grupo[i] = grupo do elemento i.
public Matroide particao (string nome, int[] grupo, int[] limites) {
    var m = new Matroide (nome, grupo.length);
    m.tipo = "particao";
    m.grupo = grupo;
    m.limites = limites;
    return m;
}

// Interseção de dois matroides sobre o mesmo E: maior conjunto
// independente nos dois (força bruta; em geral é polinomial, mas
// aqui os exemplos são pequenos).
public int intersecao_maxima (Matroide a, Matroide b) {
    int melhor = 0;
    int total = 1 << a.n;
    for (int m = 0; m < total; m++) {
        if (popcount (m) > popcount (melhor)
            && a.independente (m) && b.independente (m))
            melhor = m;
    }
    return melhor;
}

}
