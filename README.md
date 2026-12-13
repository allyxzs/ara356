<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 356" width="180">
</p>

<h1 align="center">ARA 356 — Teoria de Matroides em Vala</h1>

<p align="center"><em>"Independência, axiomatizada."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Terminal executando o demo do ARA 356" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 356" width="820">
</p>

Agente de **teoria de matroides** da família ARA, de **allyxzs**,
escrito em **Vala** usando só a **GLib/GIO padrão** — sem
bibliotecas externas, com harness de testes próprio.

Um matroide é a abstração comum por trás de "independência
linear" e de "floresta num grafo": um conjunto finito `E` e uma
família de subconjuntos independentes satisfazendo
hereditariedade (subconjunto de independente é independente) e
aumento (se `|A| < |B|`, algum elemento de `B\A` pode ser
acrescentado a `A`). É exatamente essa estrutura que faz o
algoritmo ganancioso — Kruskal, por exemplo — ser ótimo.

## O que ele calcula

- **Construtores**: uniforme `U_{k,n}`, gráfico (florestas de um
  grafo), vetorial sobre `GF(p)` (colunas de uma matriz, eliminação
  gaussiana modular), partição (grupos com limites) e o **dual**
  `M*`.
- **Axiomas por força bruta**: hereditariedade e aumento
  verificados em todos os subconjuntos dos exemplos.
- **Bases, circuitos, posto, fecho, flats e hiperplanos**:
  `U_{2,4}` tem 6 bases, 4 circuitos e 6 flats; o gráfico de K4
  tem **16 bases** (as árvores geradoras) e 7 circuitos
  (4 triângulos + 3 quadrados).
- **Ganancioso ótimo**: com pesos `{5, 1, 4, 2, 6, 3}` nas arestas
  de K4, o ganancioso (= Kruskal máximo) escolhe peso **14**,
  conferido contra o ótimo por força bruta; no uniforme, pega os
  `k` maiores.
- **Dualidade**: bases do dual são complementos das bases;
  `r*(A) = |A| + r(E\A) - r(E)` conferida em todos os
  subconjuntos de K4; o dual de `U_{2,4}` é ele mesmo.
- **Polinômio de Tutte** por deleção-contração:
  `T_K4(x,y) = x^3 + 3x^2 + 2x + 4xy + 2y + 3y^2 + y^3`, com
  `T_K4(1,1) = 16` (árvores geradoras) e `T_K4(2,2) = 64 = 2^6`;
  `T_C5 = x^4 + x^3 + x^2 + x + y`; árvore vira `x^{n-1}`.
- **Fano x não-Fano**: a mesma matriz 0-1 dos 7 vetores não nulos
  de `GF(2)^3` dá o matroide de Fano sobre `GF(2)` (28 bases) e o
  não-Fano sobre `GF(3)` (29 bases) — a reta `{3, 4, 5}` é
  circuito numa característica e base na outra.
- **Interseção de matroides**: emparelhamento bipartido máximo
  como interseção de duas partições (força bruta nos exemplos
  pequenos).

Tudo é **exato e determinístico**: combinatória com inteiros,
conjuntos como máscaras de bits, nenhum ponto flutuante.

<p align="center">
  <img src="assets/grafico.svg" alt="K4 com árvore geradora máxima e resumo de Tutte" width="760">
</p>

## Demonstração

```
$ ./bin/ara356 demo
ARA 356 — Teoria de Matroides em Vala
"Independência, axiomatizada."

== Uniforme U_{2,4} ==
  posto = 2, bases = 6 (todas de tamanho 2)
  circuitos = 4 (os trios), flats = 6, hiperplanos = 4
  axiomas (hereditariedade + aumento): ok
  fecho de {0} = {0}; fecho de {0, 1} = {0, 1, 2, 3}

== Gráfico de K4 (independentes = florestas) ==
  posto = 3, bases = 16 (árvores geradoras), circuitos = 7
  pesos {5, 1, 4, 2, 6, 3}: ganancioso escolhe {0, 4, 5}, peso 14
  ótimo por força bruta = 14 (ganancioso é ótimo num matroide)

== Dualidade ==
  dual de K4: posto = 3, bases = 16 (complementos das árvores)
  dual de U_{2,4} é U_{2,4}: bases = 6, posto = 2

== Polinômio de Tutte (deleção-contração) ==
  T_K4(x,y) = x^3 + 3x^2 + 2x + 4xy + 2y + 3y^2 + y^3
  T_K4(1,1) = 16 árvores geradoras; T_K4(2,2) = 64 = 2^6
  T_C5(x,y) = x^4 + x^3 + x^2 + x + y; T_C5(1,1) = 5
  T_árvore(x,y) = x^3 (3 pontes)

== Fano x não-Fano (mesma matriz 0-1) ==
  Fano sobre GF(2): posto = 3, bases = 28, circuitos = 14
  não-Fano sobre GF(3): posto = 3, bases = 29, circuitos = 17
  a reta {3, 4, 5} é circuito em GF(2) e base em GF(3)

== Interseção de partições (emparelhamento) ==
  emparelhamento máximo = {1, 3, 4}, tamanho 3
```

## Comandos

```
./bin/ara356 --version        # ARA 356 1.0.0
./bin/ara356 demo             # demonstração completa
./bin/ara356 uniforme 2 4     # matroide uniforme U_{k,n}
./bin/ara356 grafico          # gráfico de K4 e o ganancioso
./bin/ara356 vetorial         # Fano GF(2) x não-Fano GF(3)
./bin/ara356 dual             # dualidade
./bin/ara356 tutte k4         # polinômio de Tutte (k4|c5|arvore)
./bin/ara356 fano             # circuitos e bases de Fano/não-Fano
./bin/ara356 serve            # web local em http://127.0.0.1:3560/
```

## Interface web

`./bin/ara356 serve [--port 3560]` sobe um servidor mínimo
(Gio) ouvindo **só em 127.0.0.1**:

- `/` — página inicial com o gráfico;
- `/api/uniforme?k=2&n=4` — posto, bases, circuitos e flats;
- `/api/tutte?grafo=k4` — polinômio de Tutte e avaliações
  (também `c5` e `arvore`);
- `/api/fano` — Fano x não-Fano;
- `/api/grafico.svg` — o gráfico acima.

Parâmetros inválidos respondem **400**, rotas desconhecidas **404**
e métodos diferentes de GET **405**.

## Como rodar

Requer o **valac** (compilador Vala) e a GLib/GIO:

```
sudo apt-get install -y valac libglib2.0-dev
./bin/ara356 demo
make test      # roda os testes
make grafico   # regenera assets/grafico.svg
```

O lançador compila na primeira execução (via `tools/build.sh`,
que acha o valac em `$VALAC`, em `~/vala` ou no PATH) e reutiliza
`build/ara356` enquanto as fontes não mudarem.

## Estrutura

```
bin/ara356            lançador (compila na 1ª execução)
src/main.vala         ponto de entrada e CLI
src/matroide.vala     núcleo: oráculos, bases, circuitos, dual
src/exemplos.vala     K4, C5, Fano/não-Fano, emparelhamento
src/tutte.vala        polinômio de Tutte (deleção-contração)
src/demo.vala         demonstração determinística
src/web.vala          servidor local e API JSON
src/svg.vala          grafico.svg gerado à mão pelo código
tests/testes.vala     harness próprio de testes
tools/build.sh        compila app/testes/gerador com o valac
tools/gerar_svg.vala  regenera assets/grafico.svg
tools/make_gifs.py    gera assets/demo.gif e assets/print.png
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

## Licença

MIT — veja [LICENSE](LICENSE). Projeto de **allyxzs**, família ARA.
