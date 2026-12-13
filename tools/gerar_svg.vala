// gerar_svg.vala — regenera assets/grafico.svg a partir do código.
// Rode com `make grafico`; o CI regenera e confere com git diff.

int main () {
    try {
        FileUtils.set_contents ("assets/grafico.svg", Ara356.grafico_svg ());
    } catch (Error e) {
        stderr.printf ("erro: %s\n", e.message);
        return 1;
    }
    print ("assets/grafico.svg regenerado.\n");
    return 0;
}
