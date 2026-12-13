// web.vala — servidor HTTP mínimo (Gio), só em 127.0.0.1.

namespace Ara356 {

private void responder (OutputStream saida, int codigo, string tipo, string corpo) throws Error {
    string status = "OK";
    if (codigo == 400) status = "Bad Request";
    else if (codigo == 404) status = "Not Found";
    else if (codigo == 405) status = "Method Not Allowed";
    string cabecalho = "HTTP/1.1 %d %s\r\nContent-Type: %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n".printf (
        codigo, status, tipo, corpo.length);
    saida.write_all (cabecalho.data, null);
    saida.write_all (corpo.data, null);
    saida.flush ();
}

private string pagina_inicial () {
    return "<!DOCTYPE html>\n"
        + "<html lang=\"pt-BR\">\n"
        + "<head><meta charset=\"utf-8\"><title>ARA 356 — Teoria de Matroides</title></head>\n"
        + "<body style=\"background:#0d1117;color:#e6edf3;font-family:monospace;text-align:center\">\n"
        + "<h1>ARA 356 — Teoria de Matroides em Vala</h1>\n"
        + "<p><em>\"Independência, axiomatizada.\"</em></p>\n"
        + "<img src=\"/api/grafico.svg\" alt=\"K4 e Tutte\" width=\"760\">\n"
        + "<p>API: /api/uniforme?k=2&amp;n=4 · /api/tutte?grafo=k4 · /api/fano</p>\n"
        + "</body></html>\n";
}

// Extrai parâmetro inteiro da query; devolve false se ausente/inválido.
private bool parametro (string query, string nome, out int valor) {
    valor = 0;
    foreach (string par in query.split ("&")) {
        string[] kv = par.split ("=", 2);
        if (kv.length == 2 && kv[0] == nome) {
            int v;
            if (!int.try_parse (kv[1], out v)) return false;
            valor = v;
            return true;
        }
    }
    return false;
}

private string parametro_texto (string query, string nome) {
    foreach (string par in query.split ("&")) {
        string[] kv = par.split ("=", 2);
        if (kv.length == 2 && kv[0] == nome) return kv[1];
    }
    return "";
}

private void atender (SocketConnection conexao) throws Error {
    var entrada = new DataInputStream (conexao.input_stream);
    string? linha = entrada.read_line (null);
    if (linha == null) return;
    // consome os demais cabeçalhos
    string? h;
    while ((h = entrada.read_line (null)) != null && h.strip ().length > 0) { }

    string[] partes = linha.split (" ");
    var saida = conexao.output_stream;
    if (partes.length < 2) {
        responder (saida, 400, "application/json; charset=utf-8",
            "{\"erro\":\"requisição inválida\"}\n");
        return;
    }
    if (partes[0] != "GET") {
        responder (saida, 405, "application/json; charset=utf-8",
            "{\"erro\":\"método não permitido\"}\n");
        return;
    }
    string alvo = partes[1];
    string caminho = alvo;
    string query = "";
    int interrogacao = alvo.index_of ("?");
    if (interrogacao >= 0) {
        caminho = alvo.substring (0, interrogacao);
        query = alvo.substring (interrogacao + 1);
    }

    switch (caminho) {
        case "/":
            responder (saida, 200, "text/html; charset=utf-8", pagina_inicial ());
            break;
        case "/api/grafico.svg":
            responder (saida, 200, "image/svg+xml; charset=utf-8", grafico_svg ());
            break;
        case "/api/uniforme": {
            int k = 0, n = 0;
            if (!parametro (query, "k", out k) || !parametro (query, "n", out n)
                || k < 0 || n < 0 || k > n || n > 12) {
                responder (saida, 400, "application/json; charset=utf-8",
                    "{\"erro\":\"use ?k=<0..n>&n=<0..12>\"}\n");
                break;
            }
            var m = uniforme (k, n);
            responder (saida, 200, "application/json; charset=utf-8",
                "{\"k\":%d,\"n\":%d,\"posto\":%d,\"bases\":%d,\"circuitos\":%d,\"flats\":%d}\n".printf (
                    k, n, m.posto_total (), m.bases ().length,
                    m.circuitos ().length, m.flats ().length));
            break;
        }
        case "/api/tutte": {
            string grafo = parametro_texto (query, "grafo");
            PolinomioTutte t;
            if (grafo == "k4") t = tutte (grafo_k4 ());
            else if (grafo == "c5") t = tutte (grafo_c5 ());
            else if (grafo == "arvore") t = tutte (grafo_arvore ());
            else {
                responder (saida, 400, "application/json; charset=utf-8",
                    "{\"erro\":\"use ?grafo=k4|c5|arvore\"}\n");
                break;
            }
            responder (saida, 200, "application/json; charset=utf-8",
                "{\"grafo\":\"%s\",\"tutte\":\"%s\",\"t11\":%d,\"t22\":%d}\n".printf (
                    grafo, t.texto (), t.avaliar (1, 1), t.avaliar (2, 2)));
            break;
        }
        case "/api/fano": {
            var f = fano ();
            var nf = nao_fano ();
            responder (saida, 200, "application/json; charset=utf-8",
                "{\"fano\":{\"posto\":%d,\"bases\":%d,\"circuitos\":%d},\"nao_fano\":{\"posto\":%d,\"bases\":%d,\"circuitos\":%d}}\n".printf (
                    f.posto_total (), f.bases ().length, f.circuitos ().length,
                    nf.posto_total (), nf.bases ().length, nf.circuitos ().length));
            break;
        }
        default:
            responder (saida, 404, "application/json; charset=utf-8",
                "{\"erro\":\"rota não encontrada: %s\"}\n".printf (caminho));
            break;
    }
}

public int servir (int porta) {
    try {
        var ouvinte = new SocketListener ();
        var endereco = new InetSocketAddress (
            new InetAddress.loopback (SocketFamily.IPV4), (uint16) porta);
        ouvinte.add_address (endereco, SocketType.STREAM, SocketProtocol.TCP, null, null);
        print ("ARA 356 ouvindo em http://127.0.0.1:%d/ (Ctrl+C para parar)\n", porta);
        while (true) {
            var conexao = ouvinte.accept (null, null);
            try {
                atender (conexao);
            } catch (Error e) {
                stderr.printf ("erro ao atender: %s\n", e.message);
            }
            try { conexao.close (); } catch (Error e) { }
        }
    } catch (Error e) {
        stderr.printf ("erro ao servir: %s\n", e.message);
        return 1;
    }
}

}
