// exemplos.vala — exemplos clássicos do ARA 356.

namespace Ara356 {

// K4: vértices 0..3, arestas em ordem lexicográfica.
public int[] k4_u () { return {0, 0, 0, 1, 1, 2}; }
public int[] k4_v () { return {1, 2, 3, 2, 3, 3}; }
public Matroide matroide_k4 () {
    return grafico ("gráfico de K4", 4, k4_u (), k4_v ());
}
// Pesos das arestas de K4 para o ganancioso (= Kruskal máximo).
public int[] k4_pesos () { return {5, 1, 4, 2, 6, 3}; }

// Ciclo C5 como matroide gráfico.
public Matroide matroide_c5 () {
    return grafico ("gráfico de C5", 5,
        {0, 1, 2, 3, 4}, {1, 2, 3, 4, 0});
}

// Colunas de Fano: os 7 vetores não nulos de GF(2)^3.
// Sobre GF(2) é o matroide de Fano; a mesma matriz 0-1 sobre
// GF(3) é o não-Fano (representável só fora da característica 2).
public int[] fano_colunas () {
    // colunas: 100 010 001 110 101 011 111 (dimensão 3)
    return {
        1, 0, 0,
        0, 1, 0,
        0, 0, 1,
        1, 1, 0,
        1, 0, 1,
        0, 1, 1,
        1, 1, 1
    };
}
public Matroide fano () {
    return vetorial ("Fano (GF(2))", 2, 3, fano_colunas ());
}
public Matroide nao_fano () {
    return vetorial ("não-Fano (GF(3))", 3, 3, fano_colunas ());
}

// Emparelhamento bipartido como interseção de duas partições:
// arestas de um grafo bipartido 3+3; independente na partição da
// esquerda sse nenhum vértice esquerdo se repete (limite 1), idem
// à direita. A interseção máxima é um emparelhamento máximo.
public int[] bip_esq () { return {0, 0, 1, 1, 2, 2}; }
public int[] bip_dir () { return {0, 1, 1, 2, 0, 2}; }
public Matroide particao_esquerda () {
    return particao ("partição esquerda", bip_esq (), {1, 1, 1});
}
public Matroide particao_direita () {
    return particao ("partição direita", bip_dir (), {1, 1, 1});
}

}
