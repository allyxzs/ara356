#!/bin/sh
# build.sh — compila o ARA 356 (app, testes ou gerador de SVG).
# Acha o valac via $VALAC, PATH ou ~/vala (instalação em home);
# no CI usa o valac do sistema (apt). Só GLib/GIO padrão.
# Uso: sh tools/build.sh [app|testes|grafico]
set -eu
MODO="${1:-app}"
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR"

# candidatos a home: $HOME e dois níveis acima do projeto
# (projeto em ~/workspace/ara356 -> home é ../..)
HOME_CANDIDATOS=""
[ -n "${HOME:-}" ] && HOME_CANDIDATOS="$HOME"
HOME_CANDIDATOS="$HOME_CANDIDATOS $(CDPATH= cd -- "$DIR/../.." && pwd)"

VALAC_BIN=""
VAPI_DIR=""
if [ -n "${VALAC:-}" ] && [ -x "$VALAC" ]; then
  VALAC_BIN="$VALAC"
fi
if [ -z "$VALAC_BIN" ]; then
  for h in $HOME_CANDIDATOS; do
    if [ -x "$h/vala/root/usr/bin/valac" ]; then
      VALAC_BIN="$h/vala/root/usr/bin/valac"
      LD_LIBRARY_PATH="$h/vala/root/usr/lib/x86_64-linux-gnu:$h/vala/root/usr/lib/x86_64-linux-gnu/vala-0.56${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      export LD_LIBRARY_PATH
      [ -d "$h/vala/vapi356" ] && VAPI_DIR="$h/vala/vapi356"
      break
    fi
  done
fi
if [ -z "$VALAC_BIN" ] && command -v valac >/dev/null 2>&1; then
  VALAC_BIN=$(command -v valac)
fi
if [ -z "$VALAC_BIN" ]; then
  echo "Erro: valac não encontrado (procurei \$VALAC, ~/vala e PATH)." >&2
  echo "Instale com: sudo apt-get install -y valac libglib2.0-dev" >&2
  exit 1
fi

mkdir -p build
FONTES_NUCLEO="src/matroide.vala src/exemplos.vala src/tutte.vala src/svg.vala src/demo.vala"
case "$MODO" in
  app)
    FONTES="$FONTES_NUCLEO src/web.vala src/main.vala"
    SAIDA="build/ara356"
    ;;
  testes)
    FONTES="$FONTES_NUCLEO tests/testes.vala"
    SAIDA="build/testes"
    ;;
  grafico)
    FONTES="$FONTES_NUCLEO tools/gerar_svg.vala"
    SAIDA="build/gerar_svg"
    ;;
  *)
    echo "Uso: sh tools/build.sh [app|testes|grafico]" >&2
    exit 1
    ;;
esac

if [ -n "$VAPI_DIR" ]; then
  "$VALAC_BIN" --vapidir="$VAPI_DIR" --pkg gio-2.0 -X -w -o "$SAIDA" $FONTES
else
  "$VALAC_BIN" --pkg gio-2.0 -X -w -o "$SAIDA" $FONTES
fi
