#!/bin/bash
# Windows (Git Bash): compila e roda os testes de caracterização. Saída 0 = nada mudou.
# Os arquivos originais (testes.lpr, testes.lpi, rodar.sh) ficam intactos. Aqui geramos uma cópia
# adaptada ao Windows: sem cthreads/cwstring (só Unix) e sem as opções do macOS no .lpi.
LAZ="${LAZARUS_DIR:-/c/Lazarus}"
cd "$(dirname "$0")"
sed 's/cthreads, cwstring, //' testes.lpr > testes_win.lpr
sed '/<Other><CustomOptions/d' testes.lpi > testes_win.lpi
sed -i 's|Value="testes.lpr"|Value="testes_win.lpr"|' testes_win.lpi
[ -f sqlite3.dll ] || cp ../sqlite3.dll . 2>/dev/null
"$LAZ/lazbuild.exe" --lazarusdir="$(cygpath -w "$LAZ")" --ws=win32 testes_win.lpi > build.log 2>&1 || {
  echo "NAO COMPILOU:"; grep -E "Error|Fatal" build.log | head -12; exit 1; }
timeout 60 ./testes.exe
