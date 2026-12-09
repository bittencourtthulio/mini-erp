#!/bin/bash
# Compila a API com fpc (console, sem LCL) e sobe o servidor na porta 8090.
#   ./api/rodar.sh        compila e sobe (fica em primeiro plano; Ctrl+C para parar)
#   ./api/rodar.sh build  so compila
cd "$(dirname "$0")"
mkdir -p lib
OPCOES=(-Mobjfpc -Sh -Fu../src/vendas -FUlib)
case "$(uname -s)" in
  Darwin)
    OPCOES+=(-FD"$HOME/lazarus/ld-classic-shim" -XR"$(xcrun --sdk macosx --show-sdk-path)")
    FPC=${FPC:-$(command -v fpc || echo /opt/homebrew/bin/fpc)} ;;
  MINGW*|MSYS*|CYGWIN*)
    FPC=${FPC:-/c/Lazarus/fpc/3.2.2/bin/x86_64-win64/fpc.exe} ;;
  *)
    FPC=${FPC:-fpc} ;;
esac
"$FPC" "${OPCOES[@]}" api.lpr > build.log 2>&1 || { echo "NAO COMPILOU:"; grep -E "Error|Fatal" build.log | head -12; exit 1; }
echo "compilado"
[ "$1" = "build" ] && exit 0
exec ./api
